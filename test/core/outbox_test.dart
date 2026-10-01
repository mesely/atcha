import 'dart:async';
import 'dart:io';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// In-memory persistence; `saved` is what a restarted app would load.
class _MemoryStore implements OutboxStore {
  List<OutboxItem> saved = [];

  @override
  Future<List<OutboxItem>> load() async =>
      // Round-trip through JSON like the real store does.
      [for (final i in saved) OutboxItem.fromJson(i.toJson())];

  @override
  Future<void> save(List<OutboxItem> items) async => saved = List.of(items);
}

/// Records calls; each call consumes the next scripted outcome (default: ok).
class _FakeServer {
  final calls = <(String, Map<String, Object?>)>[];
  final outcomes = <Object>[];
  Completer<void>? gate;

  Future<void> send(String rpc, Map<String, Object?> params) async {
    calls.add((rpc, params));
    final g = gate;
    if (g != null) await g.future;
    if (outcomes.isNotEmpty) {
      final outcome = outcomes.removeAt(0);
      if (outcome is! bool) throw outcome;
    }
  }
}

class _Timers {
  final scheduled = <(Duration, void Function())>[];

  Timer schedule(Duration delay, void Function() run) {
    scheduled.add((delay, run));
    return _NoopTimer();
  }
}

class _NoopTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => false;

  @override
  int get tick => 0;
}

const _submit = 'submit_answer';
Map<String, Object?> _answer(String text, String id) => {
  'p_item': 'item-1',
  'p_value': {'text': text},
  'p_client_id': id,
};

void main() {
  late _MemoryStore store;
  late _FakeServer server;
  late _Timers timers;
  late DateTime now;
  late bool online;

  Outbox build() => Outbox(
    store: store,
    send: server.send,
    clock: () => now,
    isOnline: () => online,
    schedule: timers.schedule,
  );

  setUp(() {
    store = _MemoryStore();
    server = _FakeServer();
    timers = _Timers();
    now = DateTime.utc(2026, 10, 1, 9);
    online = true;
  });

  test('enqueue sends right away and reports sending → sent', () async {
    final outbox = build();
    final statuses = <OutboxStatus?>[];
    final sub = outbox.watch('a').listen((i) => statuses.add(i?.status));
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('hi', 'a'));
    await outbox.flush();
    await pumpEventQueue();

    expect(server.calls.single.$1, _submit);
    expect(server.calls.single.$2, _answer('hi', 'a'));
    expect(statuses, [
      null,
      OutboxStatus.queued,
      OutboxStatus.sending,
      OutboxStatus.sent,
    ]);
    expect(outbox.items, isEmpty);
    expect(store.saved, isEmpty);
    await sub.cancel();
    outbox.dispose();
  });

  test(
    'offline: nothing is sent, item waits, then flushes when online',
    () async {
      online = false;
      final outbox = build();
      await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('hi', 'a'));
      await outbox.flush();

      expect(server.calls, isEmpty);
      expect(outbox.itemById('a')!.status, OutboxStatus.waiting);
      expect(outbox.itemById('a')!.failure, isA<OfflineFailure>());

      online = true;
      await outbox.flush(ignoreBackoff: true);
      expect(server.calls, hasLength(1));
      expect(outbox.items, isEmpty);
      outbox.dispose();
    },
  );

  test('transient failure backs off exponentially, then succeeds', () async {
    server.outcomes.addAll([
      const SocketException('down'),
      TimeoutException('slow'),
    ]);
    final outbox = build();
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('hi', 'a'));
    await outbox.flush();

    var item = outbox.itemById('a')!;
    expect(item.status, OutboxStatus.waiting);
    expect(item.attempts, 1);
    expect(item.nextAttemptAt, now.add(const Duration(seconds: 2)));
    expect(timers.scheduled.last.$1, const Duration(seconds: 2));

    // Not due yet: a plain flush leaves it alone.
    await outbox.flush();
    expect(server.calls, hasLength(1));

    now = now.add(const Duration(seconds: 2));
    timers.scheduled.last.$2(); // the backoff timer fires
    await outbox.flush();
    item = outbox.itemById('a')!;
    expect(item.attempts, 2);
    expect(item.nextAttemptAt, now.add(const Duration(seconds: 4)));

    now = now.add(const Duration(seconds: 4));
    await outbox.flush();
    expect(server.calls, hasLength(3));
    expect(outbox.items, isEmpty);
    outbox.dispose();
  });

  test('backoff doubles and caps at five minutes', () {
    const backoff = OutboxBackoff();
    expect(backoff.after(1), const Duration(seconds: 2));
    expect(backoff.after(2), const Duration(seconds: 4));
    expect(backoff.after(5), const Duration(seconds: 32));
    expect(backoff.after(20), const Duration(minutes: 5));
  });

  test('a business-rule rejection fails permanently until retried', () async {
    server.outcomes.add(
      const PostgrestException(message: 'already_revealed', code: 'P0001'),
    );
    final outbox = build();
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('hi', 'a'));
    await outbox.flush();

    final item = outbox.itemById('a')!;
    expect(item.status, OutboxStatus.failed);
    expect(item.failure, const BackendFailure(BackendCode.alreadyRevealed));

    await outbox.flush(ignoreBackoff: true);
    expect(server.calls, hasLength(1), reason: 'never retried automatically');

    await outbox.retry('a');
    expect(server.calls, hasLength(2));
    expect(outbox.items, isEmpty);
    outbox.dispose();
  });

  test('same client id twice keeps one entry with the latest params', () async {
    online = false;
    final outbox = build();
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('first', 'a'));
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('second', 'a'));
    expect(outbox.items, hasLength(1));

    online = true;
    await outbox.flush(ignoreBackoff: true);
    expect(server.calls.single.$2, _answer('second', 'a'));
    outbox.dispose();
  });

  test('an edit made while sending is sent after the first send', () async {
    server.gate = Completer<void>();
    final outbox = build();
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('first', 'a'));
    final inFlight = outbox.flush();
    await pumpEventQueue();
    expect(outbox.itemById('a')!.status, OutboxStatus.sending);

    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('edited', 'a'));
    server.gate!.complete();
    server.gate = null;
    await inFlight;
    await outbox.flush();

    expect(server.calls.map((c) => c.$2), [
      _answer('first', 'a'),
      _answer('edited', 'a'),
    ]);
    expect(outbox.items, isEmpty);
    outbox.dispose();
  });

  test('concurrent flushes send each item once', () async {
    online = false;
    final outbox = build();
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('1', 'a'));
    await outbox.enqueue(id: 'b', rpc: _submit, params: _answer('2', 'b'));
    online = true;
    await Future.wait([
      outbox.flush(ignoreBackoff: true),
      outbox.flush(ignoreBackoff: true),
      outbox.flush(ignoreBackoff: true),
    ]);
    expect(server.calls.map((c) => c.$2['p_client_id']), ['a', 'b']);
    outbox.dispose();
  });

  test('survives a restart; an interrupted send is queued again', () async {
    online = false;
    final first = build();
    await first.enqueue(id: 'a', rpc: _submit, params: _answer('kept', 'a'));
    first.dispose();
    // Simulate the app dying mid-send.
    store.saved = [store.saved.single.copyWith(status: OutboxStatus.sending)];

    online = true;
    final second = build();
    await second.ready;
    expect(second.itemById('a')!.status, OutboxStatus.queued);
    expect(second.itemById('a')!.params, _answer('kept', 'a'));

    await second.flush();
    expect(server.calls.single.$2, _answer('kept', 'a'));
    expect(store.saved, isEmpty);
    second.dispose();
  });

  test('a permanent failure is still failed after a restart', () async {
    server.outcomes.add(const PostgrestException(message: 'invalid_answer'));
    final first = build();
    await first.enqueue(id: 'a', rpc: _submit, params: _answer('x', 'a'));
    await first.flush();
    first.dispose();

    final second = build();
    await second.ready;
    final item = second.itemById('a')!;
    expect(item.status, OutboxStatus.failed);
    expect(item.failure, const BackendFailure(BackendCode.invalidAnswer));
    second.dispose();
  });

  test('discard drops an item without sending', () async {
    online = false;
    final outbox = build();
    await outbox.enqueue(id: 'a', rpc: _submit, params: _answer('x', 'a'));
    await outbox.discard('a');
    online = true;
    await outbox.flush(ignoreBackoff: true);
    expect(server.calls, isEmpty);
    expect(store.saved, isEmpty);
    outbox.dispose();
  });

  group('SharedPreferencesOutboxStore', () {
    test('round-trips items', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SharedPreferencesOutboxStore(prefs);
      final item = OutboxItem(
        id: 'a',
        rpc: _submit,
        params: _answer('çok güzel', 'a'),
        createdAt: DateTime.utc(2026, 10),
        status: OutboxStatus.waiting,
        attempts: 2,
        nextAttemptAt: DateTime.utc(2026, 10, 1, 0, 0, 4),
      );
      await store.save([item]);

      final loaded = (await SharedPreferencesOutboxStore(prefs).load()).single;
      expect(loaded.id, 'a');
      expect(loaded.params, _answer('çok güzel', 'a'));
      expect(loaded.status, OutboxStatus.waiting);
      expect(loaded.attempts, 2);
      expect(loaded.nextAttemptAt, item.nextAttemptAt);
    });

    test('a corrupt document loads as an empty queue', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesOutboxStore.storageKey: '{not json',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(await SharedPreferencesOutboxStore(prefs).load(), isEmpty);

      await prefs.setString(
        SharedPreferencesOutboxStore.storageKey,
        '[{"id":1}]',
      );
      expect(await SharedPreferencesOutboxStore(prefs).load(), isEmpty);
    });
  });
}
