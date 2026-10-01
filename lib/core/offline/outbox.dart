import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../supabase/failure.dart';
import '../time/clock.dart';

/// Where a queued write stands.
enum OutboxStatus {
  /// Waiting for the next flush.
  queued,

  /// In flight.
  sending,

  /// A transient failure (offline, timeout, throttled); retried with backoff.
  waiting,

  /// The server rejected it for good (e.g. `already_revealed`). Stays until
  /// [Outbox.retry] or [Outbox.discard]; never retried automatically.
  failed,

  /// Delivered. Emitted once on [Outbox.watch]; the item then leaves the
  /// queue.
  sent,
}

/// A write that must reach the server exactly once, keyed by the client
/// generated [id] that the RPC also receives as its idempotency key
/// (`p_client_id`).
@immutable
class OutboxItem {
  const OutboxItem({
    required this.id,
    required this.rpc,
    required this.params,
    required this.createdAt,
    this.status = OutboxStatus.queued,
    this.attempts = 0,
    this.nextAttemptAt,
    this.failure,
  });

  factory OutboxItem.fromJson(Map<String, Object?> json) {
    final status = OutboxStatus.values.byName(json['status']! as String);
    final failureCode = json['failure'] as String?;
    final backend = failureCode == null ? null : BackendCode.find(failureCode);
    return OutboxItem(
      id: json['id']! as String,
      rpc: json['rpc']! as String,
      params: (json['params']! as Map).cast<String, Object?>(),
      createdAt: DateTime.parse(json['createdAt']! as String),
      // A send interrupted by the app being killed is simply queued again;
      // the idempotency key makes the repeat harmless.
      status: status == OutboxStatus.sending ? OutboxStatus.queued : status,
      attempts: json['attempts']! as int,
      nextAttemptAt: switch (json['nextAttemptAt']) {
        final String s => DateTime.parse(s),
        _ => null,
      },
      failure: status == OutboxStatus.failed
          ? (backend == null ? const UnknownFailure() : BackendFailure(backend))
          : null,
    );
  }

  final String id;
  final String rpc;
  final Map<String, Object?> params;
  final DateTime createdAt;
  final OutboxStatus status;
  final int attempts;
  final DateTime? nextAttemptAt;

  /// Why the last attempt failed, for [OutboxStatus.waiting] and
  /// [OutboxStatus.failed].
  final AppFailure? failure;

  OutboxItem copyWith({
    Map<String, Object?>? params,
    OutboxStatus? status,
    int? attempts,
    DateTime? Function()? nextAttemptAt,
    AppFailure? Function()? failure,
  }) => OutboxItem(
    id: id,
    rpc: rpc,
    params: params ?? this.params,
    createdAt: createdAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt == null ? this.nextAttemptAt : nextAttemptAt(),
    failure: failure == null ? this.failure : failure(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'rpc': rpc,
    'params': params,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'attempts': attempts,
    'nextAttemptAt': nextAttemptAt?.toIso8601String(),
    'failure': switch (failure) {
      BackendFailure(:final code) => code.wire,
      null => null,
      _ => 'unknown',
    },
  };
}

/// Persistence for the queue. One JSON document; the queue is small.
abstract interface class OutboxStore {
  Future<List<OutboxItem>> load();
  Future<void> save(List<OutboxItem> items);
}

class SharedPreferencesOutboxStore implements OutboxStore {
  SharedPreferencesOutboxStore(this._prefs);

  static const storageKey = 'atcha.outbox.v1';

  final SharedPreferences _prefs;

  @override
  Future<List<OutboxItem>> load() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<Object?>;
      return [
        for (final e in list)
          OutboxItem.fromJson((e! as Map).cast<String, Object?>()),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      // A corrupt document must not brick the app; start empty.
      return const [];
    }
  }

  @override
  Future<void> save(List<OutboxItem> items) => _prefs.setString(
    storageKey,
    jsonEncode([for (final i in items) i.toJson()]),
  );
}

/// Exponential backoff: [base] × 2^(attempts − 1), capped at [max].
@immutable
class OutboxBackoff {
  const OutboxBackoff({
    this.base = const Duration(seconds: 2),
    this.max = const Duration(minutes: 5),
  });

  final Duration base;
  final Duration max;

  Duration after(int attempts) {
    final factor = math.pow(2, math.max(0, attempts - 1)).toInt();
    final ms = math.min(base.inMilliseconds * factor, max.inMilliseconds);
    return Duration(milliseconds: ms);
  }
}

/// Performs the RPC. Throws on failure; errors go through [mapError].
typedef OutboxSend = Future<void> Function(
  String rpc,
  Map<String, Object?> params,
);

/// Schedules the next automatic flush. Injected so tests control time.
typedef OutboxScheduler = Timer Function(Duration delay, void Function() run);

/// Persistent, idempotent queue for writes that must not be lost (answer
/// submissions). Survives restarts; flushes on demand, when connectivity
/// returns, when the app resumes, and on a backoff timer.
///
/// ```dart
/// await outbox.enqueue(id: clientId, rpc: 'submit_answer', params: {...});
/// outbox.watch(clientId).listen((item) => ...); // status for the UI
/// ```
class Outbox {
  Outbox({
    required this._store,
    required this._send,
    this._clock = DateTime.now,
    this._backoff = const OutboxBackoff(),
    this._isOnline = _alwaysOnline,
    this._schedule = Timer.new,
  }) {
    ready = _restore();
  }

  static bool _alwaysOnline() => true;

  final OutboxStore _store;
  final OutboxSend _send;
  final Clock _clock;
  final OutboxBackoff _backoff;
  final bool Function() _isOnline;
  final OutboxScheduler _schedule;

  /// Completes once the persisted queue has been loaded.
  late final Future<void> ready;

  final List<OutboxItem> _items = [];
  final Set<String> _changedWhileSending = {};
  final StreamController<OutboxItem> _updates =
      StreamController<OutboxItem>.broadcast();
  Timer? _timer;
  Future<void>? _flushing;
  bool _flushAgain = false;
  bool _disposed = false;

  Future<void> _restore() async {
    final loaded = await _store.load();
    // Anything enqueued before the load finished wins over its stored copy.
    final known = {for (final i in _items) i.id};
    _items.insertAll(0, loaded.where((i) => !known.contains(i.id)));
    _scheduleNext();
  }

  /// Pending items, oldest first.
  List<OutboxItem> get items => List.unmodifiable(_items);

  OutboxItem? itemById(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  /// The item's current state, then every change. Emits an item with
  /// [OutboxStatus.sent] when delivered, and `null` if it isn't queued.
  Stream<OutboxItem?> watch(String id) {
    late final StreamController<OutboxItem?> controller;
    StreamSubscription<OutboxItem>? sub;
    controller = StreamController<OutboxItem?>(
      onListen: () {
        controller.add(itemById(id));
        sub = _updates.stream.where((i) => i.id == id).listen(controller.add);
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  /// Queues a write and tries to send it right away. Enqueuing an [id] that
  /// is already queued replaces its params (an edited answer) and keeps one
  /// entry; the server sees the same idempotency key.
  Future<void> enqueue({
    required String id,
    required String rpc,
    required Map<String, Object?> params,
  }) async {
    await ready;
    final existing = itemById(id);
    if (existing == null) {
      _put(OutboxItem(id: id, rpc: rpc, params: params, createdAt: _clock()));
    } else {
      if (existing.status == OutboxStatus.sending) _changedWhileSending.add(id);
      _put(
        existing.copyWith(
          params: params,
          status: existing.status == OutboxStatus.sending
              ? OutboxStatus.sending
              : OutboxStatus.queued,
          attempts: 0,
          nextAttemptAt: () => null,
          failure: () => null,
        ),
      );
    }
    await _persist();
    unawaited(flush());
  }

  /// Manual retry of one item, including a permanently failed one.
  Future<void> retry(String id) async {
    await ready;
    final item = itemById(id);
    if (item == null) return;
    _put(
      item.copyWith(
        status: OutboxStatus.queued,
        nextAttemptAt: () => null,
        failure: () => null,
      ),
    );
    await _persist();
    await flush(ignoreBackoff: true);
  }

  /// Drops an item without sending it.
  Future<void> discard(String id) async {
    await ready;
    _items.removeWhere((i) => i.id == id);
    _changedWhileSending.remove(id);
    await _persist();
  }

  /// Sends every due item. [ignoreBackoff] sends waiting items now
  /// (connectivity regained, app resumed, user tapped retry). Concurrent
  /// calls coalesce into one pass plus one follow-up.
  Future<void> flush({bool ignoreBackoff = false}) {
    if (_flushing != null) {
      _flushAgain = true;
      return _flushing!;
    }
    return _flushing = _runFlush(ignoreBackoff).whenComplete(() {
      _flushing = null;
      _scheduleNext();
    });
  }

  Future<void> _runFlush(bool ignoreBackoff) async {
    await ready;
    do {
      _flushAgain = false;
      await _drain(ignoreBackoff);
    } while (_flushAgain && !_disposed);
  }

  Future<void> _drain(bool ignoreBackoff) async {
    if (!_isOnline()) {
      for (final item in _items.toList()) {
        if (item.status == OutboxStatus.queued) {
          _put(
            item.copyWith(
              status: OutboxStatus.waiting,
              failure: () => const OfflineFailure(),
            ),
          );
        }
      }
      await _persist();
      return;
    }

    for (final id in [for (final i in _items) i.id]) {
      if (_disposed) return;
      final item = itemById(id);
      if (item == null || !_isDue(item, ignoreBackoff)) continue;

      _put(item.copyWith(status: OutboxStatus.sending));
      try {
        await _send(item.rpc, item.params);
        if (_changedWhileSending.remove(id)) {
          // Edited mid-flight: the newer params still have to go out.
          _put(itemById(id)!.copyWith(status: OutboxStatus.queued));
          _flushAgain = true;
        } else {
          _items.removeWhere((i) => i.id == id);
          _emit(item.copyWith(status: OutboxStatus.sent, failure: () => null));
        }
        await _persist();
      } on Object catch (error) {
        _changedWhileSending.remove(id);
        final failure = mapError(error);
        final current = itemById(id) ?? item;
        final retryable =
            failure.isTransient ||
            failure == const AuthFailure(AuthFailureKind.sessionExpired);
        if (retryable) {
          final attempts = current.attempts + 1;
          _put(
            current.copyWith(
              status: OutboxStatus.waiting,
              attempts: attempts,
              nextAttemptAt: () => _clock().add(_backoff.after(attempts)),
              failure: () => failure,
            ),
          );
        } else {
          _put(
            current.copyWith(
              status: OutboxStatus.failed,
              failure: () => failure,
            ),
          );
        }
        await _persist();
        // No point hammering the rest of the queue through a dead link.
        if (failure is OfflineFailure || failure is TimeoutFailure) return;
      }
    }
  }

  bool _isDue(OutboxItem item, bool ignoreBackoff) {
    switch (item.status) {
      case OutboxStatus.queued:
        return true;
      case OutboxStatus.waiting:
        final at = item.nextAttemptAt;
        return ignoreBackoff || at == null || !_clock().isBefore(at);
      case OutboxStatus.sending:
      case OutboxStatus.failed:
      case OutboxStatus.sent:
        return false;
    }
  }

  void _scheduleNext() {
    _timer?.cancel();
    _timer = null;
    if (_disposed) return;
    DateTime? next;
    for (final i in _items) {
      final at = i.nextAttemptAt;
      if (i.status == OutboxStatus.waiting &&
          at != null &&
          (next == null || at.isBefore(next))) {
        next = at;
      }
    }
    if (next == null) return;
    final delay = next.difference(_clock());
    _timer = _schedule(delay.isNegative ? Duration.zero : delay, flush);
  }

  void _put(OutboxItem item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index == -1) {
      _items.add(item);
    } else {
      _items[index] = item;
    }
    _emit(item);
  }

  void _emit(OutboxItem item) {
    if (!_updates.isClosed) _updates.add(item);
  }

  Future<void> _persist() => _store.save(List.of(_items));

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _updates.close();
  }
}
