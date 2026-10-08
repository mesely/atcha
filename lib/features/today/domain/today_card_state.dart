import 'package:flutter/foundation.dart';

import '../../../core/offline/outbox.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/pending_answer.dart';
import '../../session/domain/session_snapshot.dart';

/// The seven states of Today's single hero card (synthesis §4).
enum TodayStage {
  /// 0. No partner yet: you can still answer; it opens once they join.
  partnerNotLinked,

  /// 1. Neither of you has answered.
  neitherAnswered,

  /// 2. You answered (or your answer is on its way); your partner hasn't.
  youAnswered,

  /// 3. Your partner answered; you haven't.
  partnerAnswered,

  /// 4. Both answered; the answers are ready to open together.
  bothAnswered,

  /// 5. Opened: both answers, reactions and the conversation.
  revealed,

  /// 6. You reacted. Same page as [revealed].
  reacted,
}

/// How an answer that left this device is doing, as Today shows it.
enum TodayDelivery {
  /// Nothing to report (no pending answer, or it arrived).
  none,

  /// Queued or in flight.
  sending,

  /// Kept on the device until a connection comes back.
  waiting,

  /// The server refused it; a retry is offered.
  failed,
}

/// Everything the hero card needs to render one state.
@immutable
class TodayCardState {
  const TodayCardState({
    required this.stage,
    required this.myAnswered,
    required this.partnerAnswered,
    this.delivery = TodayDelivery.none,
    this.pending,
  });

  final TodayStage stage;

  /// You answered, counting an answer that is still on its way.
  final bool myAnswered;
  final bool partnerAnswered;
  final TodayDelivery delivery;

  /// The outbox entry behind [delivery], for retry.
  final PendingAnswer? pending;

  /// Your answer has not reached the server yet.
  bool get optimistic => pending != null && pending!.inFlight;

  @override
  bool operator ==(Object other) =>
      other is TodayCardState &&
      other.stage == stage &&
      other.myAnswered == myAnswered &&
      other.partnerAnswered == partnerAnswered &&
      other.delivery == delivery &&
      other.pending == pending;

  @override
  int get hashCode => Object.hash(
    stage,
    myAnswered,
    partnerAnswered,
    delivery,
    pending,
  );

  @override
  String toString() =>
      'TodayCardState(${stage.name}, me: $myAnswered, '
      'partner: $partnerAnswered, ${delivery.name})';
}

/// The Today state machine. Pure: same inputs, same card.
///
/// * [item] is today's question (null when there is none yet).
/// * [pending] is the newest outbox entry for it: an answer that left the
///   composer counts as answered right away (optimistic), and its delivery
///   is reported honestly.
/// * [myReacted] is true once you left a reaction after the reveal.
///
/// Visibility of your partner's answer is never decided here: the server
/// returns their row only after both answered (RLS). The card just follows
/// the status booleans.
TodayCardState? todayCardState(
  ActivityItem? item,
  SessionSnapshot session,
  PendingAnswer? pending, {
  bool myReacted = false,
}) {
  if (item == null) return null;
  final status = item.status;
  // Only an entry still on its way has a delivery status to report.
  final live = pending != null && !pending.delivered ? pending : null;
  // A delivered entry is on the server, even when [item] was read before
  // it landed (the refresh that delivery triggers is still in flight).
  // Trusting only the status here flashed "Cevapla" back for a moment.
  final myAnswered = status.myAnswered || pending != null;
  final delivery = switch (live?.status) {
    null || OutboxStatus.sent => TodayDelivery.none,
    OutboxStatus.queued || OutboxStatus.sending => TodayDelivery.sending,
    OutboxStatus.waiting => TodayDelivery.waiting,
    OutboxStatus.failed => TodayDelivery.failed,
  };
  TodayCardState card(TodayStage stage) => TodayCardState(
    stage: stage,
    myAnswered: myAnswered,
    partnerAnswered: status.partnerAnswered,
    delivery: delivery,
    pending: live,
  );

  if (!session.isConnected) return card(TodayStage.partnerNotLinked);
  if (status.revealed || status.bothAnswered) {
    if (!status.myOpened) return card(TodayStage.bothAnswered);
    return card(myReacted ? TodayStage.reacted : TodayStage.revealed);
  }
  if (myAnswered) return card(TodayStage.youAnswered);
  if (status.partnerAnswered) return card(TodayStage.partnerAnswered);
  return card(TodayStage.neitherAnswered);
}
