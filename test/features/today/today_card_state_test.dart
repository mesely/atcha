import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/pending_answer.dart';
import 'package:atcha/features/today/domain/today_card_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/fake_session_repository.dart';

PendingAnswer pending(
  OutboxStatus status, {
  AnswerValue? prediction,
  AppFailure? failure,
}) => PendingAnswer(
  outboxId: 'ob-1',
  itemId: 'item-1',
  status: status,
  value: const TextAnswer(Fixtures.myText),
  prediction: prediction,
  failure: failure,
);

void main() {
  final connected = TestSessions.connected();
  final solo = TestSessions.solo();

  ActivityItem item({
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool allowPrediction = true,
  }) => Fixtures.text(
    allowPrediction: allowPrediction,
    status: Fixtures.status(
      my: my,
      partner: partner,
      revealed: revealed,
      myOpened: myOpened,
    ),
  );

  group('the seven states', () {
    test('no item: no card', () {
      expect(todayCardState(null, connected, null), isNull);
    });

    test('0 · partner not linked, not answered', () {
      final card = todayCardState(item(), solo, null)!;
      expect(card.stage, TodayStage.partnerNotLinked);
      expect(card.myAnswered, isFalse);
    });

    test('0 · partner not linked, answered (stays 0, shows your answer)', () {
      final card = todayCardState(item(my: true), solo, null)!;
      expect(card.stage, TodayStage.partnerNotLinked);
      expect(card.myAnswered, isTrue);
      expect(card.canPredict, isFalse, reason: 'nobody to predict yet');
    });

    test('1 · neither answered', () {
      final card = todayCardState(item(), connected, null)!;
      expect(card.stage, TodayStage.neitherAnswered);
      expect(card.delivery, TodayDelivery.none);
    });

    test('2 · you answered, partner not: prediction offered', () {
      final card = todayCardState(item(my: true), connected, null)!;
      expect(card.stage, TodayStage.youAnswered);
      expect(card.partnerAnswered, isFalse);
      expect(card.canPredict, isTrue);
    });

    test('2 · no prediction offer once a guess exists', () {
      final mine = Fixtures.myText1(guess: true);
      final card = todayCardState(
        item(my: true),
        connected,
        null,
        myAnswer: mine,
      )!;
      expect(card.canPredict, isFalse);
    });

    test('2 · no prediction offer when the item does not allow it', () {
      final card = todayCardState(
        item(my: true, allowPrediction: false),
        connected,
        null,
      )!;
      expect(card.canPredict, isFalse);
    });

    test('3 · partner answered, you not', () {
      final card = todayCardState(item(partner: true), connected, null)!;
      expect(card.stage, TodayStage.partnerAnswered);
      expect(card.myAnswered, isFalse);
    });

    test('4 · both answered, not opened yet', () {
      final card = todayCardState(
        item(my: true, partner: true, revealed: true),
        connected,
        null,
      )!;
      expect(card.stage, TodayStage.bothAnswered);
    });

    test('4 · both answered even if `revealed` lags the booleans', () {
      final card = todayCardState(
        item(my: true, partner: true),
        connected,
        null,
      )!;
      expect(card.stage, TodayStage.bothAnswered);
    });

    test('5 · opened, no reaction yet', () {
      final card = todayCardState(
        item(my: true, partner: true, revealed: true, myOpened: true),
        connected,
        null,
      )!;
      expect(card.stage, TodayStage.revealed);
    });

    test('6 · opened and reacted', () {
      final card = todayCardState(
        item(my: true, partner: true, revealed: true, myOpened: true),
        connected,
        null,
        myReacted: true,
      )!;
      expect(card.stage, TodayStage.reacted);
    });
  });

  group('pending (optimistic, offline, after restart)', () {
    test('a queued answer moves 1 → 2 before the server knows', () {
      final card = todayCardState(
        item(),
        connected,
        pending(OutboxStatus.queued),
      )!;
      expect(card.stage, TodayStage.youAnswered);
      expect(card.myAnswered, isTrue);
      expect(card.delivery, TodayDelivery.sending);
      expect(card.optimistic, isTrue);
    });

    test('in flight reads as sending', () {
      final card = todayCardState(
        item(),
        connected,
        pending(OutboxStatus.sending),
      )!;
      expect(card.delivery, TodayDelivery.sending);
    });

    test('offline: waiting, still answered', () {
      final card = todayCardState(
        item(),
        connected,
        pending(OutboxStatus.waiting, failure: const OfflineFailure()),
      )!;
      expect(card.stage, TodayStage.youAnswered);
      expect(card.delivery, TodayDelivery.waiting);
    });

    test('failed: stays answered on screen with a retry', () {
      final card = todayCardState(
        item(),
        connected,
        pending(
          OutboxStatus.failed,
          failure: const BackendFailure(BackendCode.invalidAnswer),
        ),
      )!;
      expect(card.stage, TodayStage.youAnswered);
      expect(card.delivery, TodayDelivery.failed);
      expect(card.pending, isNotNull);
    });

    test('3 + pending answer: still 2 (with partner answered), no guess', () {
      final card = todayCardState(
        item(partner: true),
        connected,
        pending(OutboxStatus.waiting),
      )!;
      expect(card.stage, TodayStage.youAnswered);
      expect(card.partnerAnswered, isTrue);
      expect(
        card.canPredict,
        isFalse,
        reason: 'the reveal is immediate once the answer lands',
      );
    });

    // Found by the real-backend E2E run (test_e2e/adversary_test.dart,
    // back gesture right after "Gönder"): Today's payload was read before
    // the answer landed, and the moment the outbox reported delivery the
    // card fell back to state 1 ("Cevapla") until the next refresh.
    test('a delivered entry counts as answered even if the status lags', () {
      final card = todayCardState(
        item(),
        connected,
        pending(OutboxStatus.sent),
      )!;
      expect(card.stage, TodayStage.youAnswered);
      expect(card.myAnswered, isTrue);
      expect(card.delivery, TodayDelivery.none);
      expect(card.pending, isNull, reason: 'nothing left to report');
    });

    test('a delivered entry with a fresh status changes nothing', () {
      final card = todayCardState(
        item(my: true, partner: true),
        connected,
        pending(OutboxStatus.sent),
      )!;
      expect(card.stage, TodayStage.bothAnswered);
      expect(card.delivery, TodayDelivery.none);
    });

    test('a pending guess hides the prediction offer', () {
      final card = todayCardState(
        item(my: true),
        connected,
        pending(
          OutboxStatus.queued,
          prediction: const TextAnswer(Fixtures.myGuess),
        ),
      )!;
      expect(card.canPredict, isFalse);
    });

    test('solo + pending: state 0 with delivery status', () {
      final card = todayCardState(item(), solo, pending(OutboxStatus.waiting))!;
      expect(card.stage, TodayStage.partnerNotLinked);
      expect(card.myAnswered, isTrue);
      expect(card.delivery, TodayDelivery.waiting);
    });

    test('revealed wins over a stale pending entry', () {
      final card = todayCardState(
        item(my: true, partner: true, revealed: true),
        connected,
        pending(
          OutboxStatus.failed,
          failure: const BackendFailure(BackendCode.alreadyRevealed),
        ),
      )!;
      expect(card.stage, TodayStage.bothAnswered);
    });
  });
}
