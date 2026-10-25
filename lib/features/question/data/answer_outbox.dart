import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/offline/outbox.dart';
import '../../../core/offline/outbox_provider.dart';
import '../domain/activity_item.dart';
import '../domain/answer_rules.dart';
import '../domain/pending_answer.dart';

/// Answer submission over the persistent outbox: answers survive offline,
/// restarts and flaky networks, and are sent exactly once.
///
/// Idempotency: `submit_answer` treats a repeated `p_client_id` as already
/// applied and returns unchanged. So every submission — first answer, edit,
/// or added prediction — gets a fresh client id. Older entries for the same
/// item that haven't left yet are dropped (the new one carries the whole
/// answer); one already in flight is left alone and the outbox, which sends
/// in order, delivers the newer entry after it, so the last write wins.
class AnswerOutbox {
  AnswerOutbox(this._outbox, {String Function()? newId})
    : _newId = newId ?? const Uuid().v4;

  final Outbox _outbox;
  final String Function() _newId;
  final StreamController<String> _changes = StreamController.broadcast();

  /// Queues [value] (and optional [prediction]) for [itemId] and starts
  /// sending. Returns the client id. With [questionId] the server refuses
  /// the answer if the item has since been swapped to another question.
  Future<String> submit({
    required String itemId,
    required AnswerValue value,
    AnswerValue? prediction,
    String? questionId,
    String? note,
  }) async {
    await _outbox.ready;
    for (final old in _outbox.items.toList()) {
      if (old.rpc == submitAnswerRpc &&
          old.params['p_item'] == itemId &&
          old.status != OutboxStatus.sending) {
        await _outbox.discard(old.id);
      }
    }
    final id = _newId();
    await _outbox.enqueue(
      id: id,
      rpc: submitAnswerRpc,
      params: {
        'p_item': itemId,
        'p_value': AnswerRules.normalize(value).toJson(),
        'p_prediction': prediction == null
            ? null
            : AnswerRules.normalize(prediction).toJson(),
        'p_client_id': id,
        'p_question': ?questionId,
        // 1.0.9: the optional context, sealed with the answer. Absent means
        // "keep what is there"; an empty string clears it.
        'p_note': ?note,
      },
    );
    _notify(itemId);
    return id;
  }

  /// Sends a failed or waiting entry again now.
  Future<void> retry(String outboxId) => _outbox.retry(outboxId);

  /// Drops an entry (e.g. one the server refused because the answers are
  /// already open).
  Future<void> discard(PendingAnswer pending) async {
    await _outbox.discard(pending.outboxId);
    _notify(pending.itemId);
  }

  /// The newest entry for [itemId] right now.
  PendingAnswer? pendingFor(String itemId) =>
      PendingAnswer.fromOutbox(latestSubmissionFor(_outbox.items, itemId));

  /// The newest entry for [itemId], then every change to it. Emits the
  /// `sent` state once delivered (and keeps it), null when nothing is queued.
  Stream<PendingAnswer?> watch(String itemId) {
    late final StreamController<PendingAnswer?> controller;
    StreamSubscription<OutboxItem?>? itemSub;
    StreamSubscription<String>? changeSub;
    String? followingId;
    var emitted = false;

    void emit(PendingAnswer? value) {
      if (controller.isClosed) return;
      emitted = true;
      controller.add(value);
    }

    void follow() {
      final latest = latestSubmissionFor(_outbox.items, itemId);
      if (latest == null) {
        // Delivered entries leave the queue; keep showing what we last knew.
        if (followingId == null || !emitted) emit(null);
        return;
      }
      if (latest.id == followingId) return;
      unawaited(itemSub?.cancel());
      followingId = latest.id;
      itemSub = _outbox.watch(latest.id).listen((item) {
        if (item != null) {
          emit(PendingAnswer.fromOutbox(item));
        } else if (!emitted) {
          emit(null);
        }
      });
    }

    controller = StreamController<PendingAnswer?>(
      onListen: () async {
        await _outbox.ready;
        if (controller.isClosed) return;
        follow();
        changeSub = _changes.stream
            .where((id) => id == itemId)
            .listen((_) => follow());
      },
      onCancel: () async {
        await itemSub?.cancel();
        await changeSub?.cancel();
      },
    );
    return controller.stream;
  }

  void _notify(String itemId) {
    if (!_changes.isClosed) _changes.add(itemId);
  }

  void dispose() => unawaited(_changes.close());
}

final answerOutboxProvider = Provider<AnswerOutbox>((ref) {
  final outbox = AnswerOutbox(ref.watch(outboxProvider));
  ref.onDispose(outbox.dispose);
  return outbox;
});

/// The answer for an item that is still (or was just) on its way.
final pendingAnswerProvider = StreamProvider.autoDispose
    .family<PendingAnswer?, String>(
      (ref, itemId) => ref.watch(answerOutboxProvider).watch(itemId),
      retry: (_, _) => null,
    );
