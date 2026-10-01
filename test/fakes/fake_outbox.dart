import 'dart:async';

import 'package:atcha/core/offline/outbox.dart';

/// In-memory outbox persistence; [saved] is what a restarted app loads.
class MemoryOutboxStore implements OutboxStore {
  MemoryOutboxStore([List<OutboxItem>? saved]) : saved = saved ?? [];

  List<OutboxItem> saved;

  @override
  Future<List<OutboxItem>> load() async => [
    for (final i in saved) OutboxItem.fromJson(i.toJson()),
  ];

  @override
  Future<void> save(List<OutboxItem> items) async => saved = List.of(items);
}

/// Scripted RPC endpoint for the outbox: records calls, then succeeds,
/// throws the next scripted error, or holds until [gate] completes.
class FakeRpcServer {
  final calls = <(String, Map<String, Object?>)>[];
  final errors = <Object>[];
  Completer<void>? gate;

  Future<void> send(String rpc, Map<String, Object?> params) async {
    calls.add((rpc, params));
    final g = gate;
    if (g != null) await g.future;
    if (errors.isNotEmpty) throw errors.removeAt(0);
  }
}

/// An [Outbox] wired to [FakeRpcServer] with no real timers, so widget
/// tests never leave a pending timer behind.
Outbox testOutbox({
  required FakeRpcServer server,
  MemoryOutboxStore? store,
  bool Function()? isOnline,
  DateTime Function()? clock,
}) => Outbox(
  store: store ?? MemoryOutboxStore(),
  send: server.send,
  isOnline: isOnline ?? () => true,
  clock: clock ?? DateTime.now,
  schedule: (delay, run) => _NoopTimer(),
);

class _NoopTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => false;

  @override
  int get tick => 0;
}
