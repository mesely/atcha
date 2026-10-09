import 'dart:async';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/data/answer_outbox.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/answer_phase.dart';
import 'package:atcha/features/question/domain/answer_rules.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:atcha/features/question/domain/pending_answer.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_session_repository.dart';

void main() {
  group('answerPhase', () {
    ItemStatus s({
      bool my = false,
      bool partner = false,
      bool revealed = false,
      bool opened = false,
    }) => ItemStatus(
      myAnswered: my,
      partnerAnswered: partner,
      revealed: revealed,
      myOpened: opened,
      partnerOpened: false,
    );
    const p = PendingAnswer(
      outboxId: 'x',
      itemId: 'i',
      status: OutboxStatus.waiting,
      value: TextAnswer('a'),
    );

    test('compose → locked → reveal-ready → revealed', () {
      expect(answerPhase(status: s()), AnswerPhase.compose);
      expect(answerPhase(status: s(partner: true)), AnswerPhase.compose);
      expect(answerPhase(status: s(my: true)), AnswerPhase.locked);
      expect(answerPhase(status: s(), pending: p), AnswerPhase.locked);
      expect(
        answerPhase(status: s(my: true, partner: true, revealed: true)),
        AnswerPhase.revealReady,
      );
      expect(
        answerPhase(
          status: s(my: true, partner: true, revealed: true),
          openedHere: true,
        ),
        AnswerPhase.revealed,
      );
      expect(
        answerPhase(
          status: s(my: true, partner: true, revealed: true, opened: true),
        ),
        AnswerPhase.revealed,
        reason: 'opened earlier (history): straight to the settled state',
      );
    });
  });

  group('AnswerRules', () {
    test('text: trimmed, 1…1000', () {
      final item = Fixtures.text();
      expect(AnswerRules.isValid(item, const TextAnswer('   ')), isFalse);
      expect(AnswerRules.isValid(item, const TextAnswer(' a ')), isTrue);
      expect(AnswerRules.isValid(item, TextAnswer('x' * 1001)), isFalse);
      expect(AnswerRules.isValid(item, null), isFalse);
      expect(
        AnswerRules.normalize(const TextAnswer('  merhaba \n')),
        const TextAnswer('merhaba'),
      );
    });

    test('choice: only known options; formats must match', () {
      final item = Fixtures.choice();
      expect(AnswerRules.isValid(item, const ChoiceAnswer('a')), isTrue);
      expect(AnswerRules.isValid(item, const ChoiceAnswer('zzz')), isFalse);
      expect(AnswerRules.isValid(item, const TextAnswer('a')), isFalse);
      expect(
        AnswerRules.isValid(Fixtures.scale(), const ScaleAnswer(5)),
        isTrue,
      );
      expect(
        AnswerRules.isValid(Fixtures.who(), const WhoAnswer(WhoPick.me)),
        isTrue,
      );
    });
  });

  group('ItemOutcome', () {
    test('parses item_outcome', () {
      final o = ItemOutcome.fromJson(const {
        'same': null,
        'my_prediction': 'pending',
        'partner_prediction': 'miss',
        'my_prediction_similarity': 0.42,
        'partner_prediction_similarity': 0.17,
      });
      expect(o.myPrediction, PredictionResult.pending);
      expect(o.partnerPrediction, PredictionResult.miss);
      expect(o.myPredictionSimilarity, closeTo(0.42, 1e-9));
      expect(o.partnerPredictionSimilarity, closeTo(0.17, 1e-9));
      expect(o.hasPredictions, isTrue);
      expect(const ItemOutcome().hasPredictions, isFalse);
    });
  });

  group('AnswerOutbox', () {
    late FakeRpcServer server;
    late MemoryOutboxStore store;
    var ids = 0;

    AnswerOutbox build({bool online = true}) {
      final outbox = testOutbox(
        server: server,
        store: store,
        isOnline: () => online,
      );
      addTearDown(outbox.dispose);
      return AnswerOutbox(outbox, newId: () => 'cid-${++ids}');
    }

    setUp(() {
      server = FakeRpcServer();
      store = MemoryOutboxStore();
      ids = 0;
    });

    test('client id doubles as the outbox id; text is trimmed', () async {
      final answers = build();
      final id = await answers.submit(
        itemId: 'item-1',
        value: const TextAnswer('  merhaba  '),
      );
      await pumpEventQueue();
      expect(server.calls.single.$1, submitAnswerRpc);
      expect(server.calls.single.$2, {
        'p_item': 'item-1',
        'p_value': {'text': 'merhaba'},
        'p_prediction': null,
        'p_client_id': id,
      });
    });

    test('the answered question rides along, so a skipped question is not '
        'answered by mistake', () async {
      final answers = build();
      await answers.submit(
        itemId: 'item-1',
        value: const ChoiceAnswer('a'),
        questionId: 'd_042',
      );
      await pumpEventQueue();
      expect(server.calls.single.$2['p_question'], 'd_042');
    });

    test('an edit after delivery gets a NEW client id (server would ignore a '
        'repeated one)', () async {
      final answers = build();
      final first = await answers.submit(
        itemId: 'item-1',
        value: const TextAnswer('ilk'),
      );
      await pumpEventQueue();
      final second = await answers.submit(
        itemId: 'item-1',
        value: const TextAnswer('ikinci'),
      );
      await pumpEventQueue();
      expect(first, isNot(second));
      expect(server.calls.map((c) => c.$2['p_client_id']), [first, second]);
      expect(server.calls.last.$2['p_value'], {'text': 'ikinci'});
    });

    test('an edit while still queued supersedes the queued entry', () async {
      final answers = build(online: false);
      await answers.submit(itemId: 'item-1', value: const TextAnswer('ilk'));
      final second = await answers.submit(
        itemId: 'item-1',
        value: const TextAnswer('ikinci'),
      );
      await pumpEventQueue();
      expect(server.calls, isEmpty, reason: 'offline: nothing sent');
      expect(store.saved.map((i) => i.id), [second]);
      expect(store.saved.single.params['p_value'], {'text': 'ikinci'});
    });

    test('an entry in flight is left alone; the edit goes after it', () async {
      final answers = build();
      final gate = server.gate = Completer<void>();
      final first = await answers.submit(
        itemId: 'item-1',
        value: const TextAnswer('ilk'),
      );
      await pumpEventQueue();
      final second = await answers.submit(
        itemId: 'item-1',
        value: const TextAnswer('ikinci'),
      );
      server.gate = null;
      gate.complete();
      await pumpEventQueue();
      expect(server.calls.map((c) => c.$2['p_client_id']), [first, second]);
    });

    test('pending answer survives a restart and is found by item', () async {
      await build(online: false).submit(
        itemId: 'item-1',
        value: const TextAnswer('saklı'),
        prediction: const TextAnswer('tahmin'),
      );
      await pumpEventQueue();
      // A new app process: same store, fresh outbox.
      final restarted = build(online: false);
      final emitted = await restarted.watch('item-1').first;
      expect(emitted, isNotNull);
      expect(emitted!.value, const TextAnswer('saklı'));
      expect(emitted.prediction, const TextAnswer('tahmin'));
      expect(emitted.status, OutboxStatus.waiting);
      expect(restarted.pendingFor('other'), isNull);
    });

    test('watch follows delivery: sending → sent', () async {
      final answers = build();
      final gate = server.gate = Completer<void>();
      final seen = <OutboxStatus?>[];
      final sub = answers.watch('item-1').listen((p) => seen.add(p?.status));
      await pumpEventQueue();
      await answers.submit(itemId: 'item-1', value: const TextAnswer('a'));
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.first, isNull);
      expect(seen, contains(OutboxStatus.sending));
      expect(seen.last, OutboxStatus.sent);
    });

    test('a rejection for an opened item is recognised', () async {
      server.errors.add(const BackendFailure(BackendCode.alreadyRevealed));
      final answers = build();
      await answers.submit(itemId: 'item-1', value: const TextAnswer('a'));
      await pumpEventQueue();
      final p = answers.pendingFor('item-1')!;
      expect(p.failed, isTrue);
      expect(p.rejectedAsRevealed, isTrue);
      await answers.discard(p);
      expect(answers.pendingFor('item-1'), isNull);
    });
  });

  group('AnswerDraftStore', () {
    test('per user and item; cleared on demand', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AnswerDraftStore(await SharedPreferences.getInstance());
      await store.write(
        TestSessions.me,
        'item-1',
        const AnswerDraft(value: TextAnswer('yarım kalan')),
      );
      expect(
        store.read(TestSessions.me, 'item-1')!.value,
        const TextAnswer('yarım kalan'),
      );
      expect(store.read(TestSessions.partnerId, 'item-1'), isNull);
      await store.clear(TestSessions.me, 'item-1');
      expect(store.read(TestSessions.me, 'item-1'), isNull);
    });
  });

  group('TodayPayload', () {
    test('round-trips through its cache document', () {
      final payload = Fixtures.todayPayload(
        item: Fixtures.itemJson(status: Fixtures.status(my: true)),
        answers: [Fixtures.myTextAnswerJson(guess: true)],
        openCount: 2,
      );
      final again = TodayPayload.fromJson(payload.toJson());
      expect(again.item!.id, 'item-1');
      expect(again.item!.status.myAnswered, isTrue);
      expect(again.openCount, 2);
      expect(again.day, DateTime(2026, 10));
      expect(
        again.answerOf(TestSessions.me)!.prediction,
        const TextAnswer(Fixtures.myGuess),
      );
      expect(again.partner!.firstName, 'Hilal');
    });
  });
}
