import 'package:flutter/foundation.dart';

import '../../../core/offline/outbox.dart';
import '../../../core/supabase/failure.dart';
import 'activity_item.dart';

/// The outbox RPC that carries an answer.
const submitAnswerRpc = 'submit_answer';

/// An answer that left the composer but whose delivery the outbox still
/// tracks. It lets the UI show "you answered" optimistically — offline and
/// after a restart — together with an honest delivery status.
@immutable
class PendingAnswer {
  const PendingAnswer({
    required this.outboxId,
    required this.itemId,
    required this.status,
    required this.value,
    this.prediction,
    this.failure,
  });

  /// Reads a `submit_answer` outbox entry; null for anything else.
  static PendingAnswer? fromOutbox(OutboxItem? item) {
    if (item == null || item.rpc != submitAnswerRpc) return null;
    final itemId = item.params['p_item'];
    final value = AnswerValue.fromJson(item.params['p_value']);
    if (itemId is! String || value == null) return null;
    return PendingAnswer(
      outboxId: item.id,
      itemId: itemId,
      status: item.status,
      value: value,
      prediction: AnswerValue.fromJson(item.params['p_prediction']),
      failure: item.failure,
    );
  }

  /// The outbox id, which is also the `p_client_id` idempotency key.
  final String outboxId;
  final String itemId;
  final OutboxStatus status;
  final AnswerValue value;
  final AnswerValue? prediction;
  final AppFailure? failure;

  bool get delivered => status == OutboxStatus.sent;
  bool get failed => status == OutboxStatus.failed;

  /// Still on its way (queued, in flight, or waiting for a connection).
  bool get inFlight => !delivered && !failed;

  /// The server refused it for good because the reveal already happened.
  bool get rejectedAsRevealed =>
      failed && failure == const BackendFailure(BackendCode.alreadyRevealed);

  @override
  bool operator ==(Object other) =>
      other is PendingAnswer &&
      other.outboxId == outboxId &&
      other.itemId == itemId &&
      other.status == status &&
      other.value == value &&
      other.prediction == prediction &&
      other.failure == failure;

  @override
  int get hashCode =>
      Object.hash(outboxId, itemId, status, value, prediction, failure);
}

/// The newest `submit_answer` entry for [itemId] in [items], if any.
OutboxItem? latestSubmissionFor(Iterable<OutboxItem> items, String itemId) {
  OutboxItem? latest;
  for (final i in items) {
    if (i.rpc != submitAnswerRpc || i.params['p_item'] != itemId) continue;
    if (latest == null || !i.createdAt.isBefore(latest.createdAt)) latest = i;
  }
  return latest;
}
