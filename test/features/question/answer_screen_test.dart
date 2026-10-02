import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:atcha/features/question/presentation/widgets/envelope.dart';
import 'package:atcha/features/question/presentation/widgets/reveal_ceremony.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/pump.dart';

/// The page breathes while waiting and the reveal is a 2.6 s ceremony:
/// pump fixed frames instead of settling.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 34; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  const s = Fixtures.status;
  const answerPath = '/answer/item-1';

  RitualEnv envFor(
    ActivityItem item, {
    List<AnswerRecord> answers = const [],
    List<ReactionRecord> reactions = const [],
    bool online = true,
    MemoryOutboxStore? store,
  }) => RitualEnv(
    online: online,
    store: store,
    answers: FakeAnswerRepository(
      items: {item.id: item},
      answers: [...answers],
      reactions: [...reactions],
    ),
  );

  AtchaButton button(WidgetTester tester, String label) =>
      tester.widget<AtchaButton>(find.widgetWithText(AtchaButton, label).first);

  testWidgets('send is disabled until valid; submit is instant and '
      'idempotent', (tester) async {
    final env = envFor(Fixtures.text());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);

    expect(button(tester, 'Mühürle ve gönder').onPressed, isNull);
    await tester.enterText(find.byType(EditableText), '   ');
    await tester.pump();
    expect(
      button(tester, 'Mühürle ve gönder').onPressed,
      isNull,
      reason: 'blank',
    );

    await tester.enterText(find.byType(EditableText), '  ${Fixtures.myText} ');
    await tester.pump();
    await tester.tap(find.text('Mühürle ve gönder'));
    await tester.pump(); // one frame: the locked state is already up
    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text(Fixtures.myText), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    final (rpc, params) = env.server.calls.single;
    expect(rpc, 'submit_answer');
    expect(params['p_item'], 'item-1');
    expect(params['p_value'], {'text': Fixtures.myText});
    expect(params['p_client_id'], isA<String>());
    expect(find.text('Gönderildi'), findsOneWidget);

    final (event, props) = env.analytics.events.single;
    expect(event, AnalyticsEvent.activityAnswered);
    expect(props, {AnalyticsProp.format: 'text'}, reason: 'never content');
  });

  // Found by the real-backend E2E run (test_e2e/adversary_test.dart): two
  // taps in one frame, or a tap on the composer while it fades out, queued
  // the answer twice (two requests, two `activity_answered` events).
  testWidgets('a double tap on "Gönder" submits once', (tester) async {
    final env = envFor(Fixtures.text());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.enterText(find.byType(EditableText), Fixtures.myText);
    await tester.pump();

    await tester.tap(find.text('Mühürle ve gönder'));
    await tester.tap(find.text('Mühürle ve gönder'), warnIfMissed: false);
    await tester.pump();
    // The composer is still fading out; its button must be inert.
    if (find.text('Mühürle ve gönder').evaluate().isNotEmpty) {
      await tester.tap(
        find.text('Mühürle ve gönder').first,
        warnIfMissed: false,
      );
    }
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      env.server.calls.where((c) => c.$1 == 'submit_answer'),
      hasLength(1),
    );
    expect(
      env.analytics.events.where(
        (e) => e.$1 == AnalyticsEvent.activityAnswered,
      ),
      hasLength(1),
    );
  });

  testWidgets('offline: the answer waits on the device, visibly', (
    tester,
  ) async {
    final env = envFor(Fixtures.text(), online: false);
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.enterText(find.byType(EditableText), Fixtures.myText);
    await tester.pump();
    await tester.tap(find.text('Mühürle ve gönder'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Çevrimdışı, cevabın cihazında saklı'), findsOneWidget);
    expect(env.server.calls, isEmpty);
    expect(env.store.saved.single.params['p_value'], {'text': Fixtures.myText});
  });

  testWidgets('leaving mid-compose keeps the draft', (tester) async {
    final env = envFor(Fixtures.text());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.enterText(find.byType(EditableText), 'Yarım kalan');
    await tester.pump();

    final draft = AnswerDraftStore(env.prefs).read(TestSessions.me, 'item-1');
    expect(draft!.value, const TextAnswer('Yarım kalan'));

    // A fresh screen (or app) restores it.
    await tester.pumpWidget(const SizedBox());
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    expect(find.text('Yarım kalan'), findsOneWidget);
    expect(button(tester, 'Mühürle ve gönder').onPressed, isNotNull);
  });

  testWidgets('choice: an option label is the answer; one tap selects', (
    tester,
  ) async {
    final env = envFor(Fixtures.choice());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: '/answer/item-choice');
    await tester.tap(find.text('Erken bir yürüyüş'));
    await tester.pump();
    await tester.tap(find.text('Mühürle ve gönder'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(env.server.calls.single.$2['p_value'], {'choice': 'b'});
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Erken bir yürüyüş'), findsOneWidget, reason: 'quoted');
  });

  testWidgets('editing: cancelling a changed edit asks first', (tester) async {
    final env = envFor(
      Fixtures.text(status: s(my: true)),
      answers: [Fixtures.myText1()],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);

    await tester.tap(find.text('Düzenle'));
    await settle(tester);
    expect(find.text('Kaydet'), findsOneWidget);
    expect(
      button(tester, 'Kaydet').onPressed,
      isNull,
      reason: 'nothing changed',
    );

    await tester.enterText(find.byType(EditableText), 'Başka bir akşam.');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Vazgeç').first);
    await settle(tester);
    expect(find.text('Değişiklikler silinsin mi?'), findsOneWidget);
    await tester.tap(find.text('Değişiklikleri sil'));
    await settle(tester);
    expect(find.text(Fixtures.myText), findsOneWidget);
    expect(env.server.calls, isEmpty);
  });

  testWidgets('an edit after delivery is sent under a new client id', (
    tester,
  ) async {
    final env = envFor(
      Fixtures.text(status: s(my: true)),
      answers: [Fixtures.myText1(guess: true)],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.tap(find.text('Düzenle').first);
    await settle(tester);
    await tester.enterText(find.byType(EditableText), 'Başka bir akşam.');
    await tester.pump();
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final params = env.server.calls.single.$2;
    expect(params['p_value'], {'text': 'Başka bir akşam.'});
    expect(params['p_prediction'], {
      'text': Fixtures.myGuess,
    }, reason: 'an edit keeps the existing guess');
    expect(
      env.analytics.names,
      isNot(contains(AnalyticsEvent.activityAnswered)),
    );
  });

  testWidgets('locked: the partner answer is never on screen', (tester) async {
    final env = envFor(
      Fixtures.text(status: s(my: true)),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    expect(find.text(Fixtures.myText), findsOneWidget);
    expect(find.text(Fixtures.partnerText), findsNothing);
    expect(find.byType(EnvelopeSlot), findsOneWidget);
  });

  testWidgets('locked: while waiting, a game or a memory is one tap away; '
      'gone once theirs is in', (tester) async {
    final env = envFor(
      Fixtures.text(status: s(my: true)),
      answers: [Fixtures.myText1()],
    );
    await env.init();
    final router = await pumpRitualApp(
      tester,
      env,
      initialLocation: answerPath,
    );
    expect(find.text('Birlikte bir oyun'), findsOneWidget);
    await tester.ensureVisible(find.text('Bir anı ekle'));
    await tester.pump();
    await tester.tap(find.text('Bir anı ekle'));
    await settle(tester);
    expect(router.state.uri.path, '/memories/new');
    router.pop();
    await settle(tester);
    await tester.ensureVisible(find.text('Birlikte bir oyun'));
    await tester.pump();
    await tester.tap(find.text('Birlikte bir oyun'));
    await settle(tester);
    expect(router.state.uri.path, '/play');

    final answered = envFor(
      Fixtures.text(status: s(my: true, partner: true)),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    await answered.init();
    await pumpRitualApp(tester, answered, initialLocation: answerPath);
    expect(find.text('Birlikte bir oyun'), findsNothing);
    expect(find.text('Bir anı ekle'), findsNothing);
  });

  testWidgets('prediction is saved by resubmitting value + guess', (
    tester,
  ) async {
    final env = envFor(
      Fixtures.text(status: s(my: true)),
      answers: [Fixtures.myText1()],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.tap(find.text('Hilal ne yazdı, tahmin et'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText), Fixtures.myGuess);
    await tester.pump();
    await tester.tap(find.text('Tahmini mühürle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final params = env.server.calls.single.$2;
    expect(params['p_value'], {'text': Fixtures.myText});
    expect(params['p_prediction'], {'text': Fixtures.myGuess});
    expect(find.text('Tahminin'), findsOneWidget);
  });

  testWidgets('reveal: both answers, opened once, with the closing beats', (
    tester,
  ) async {
    final env = envFor(
      Fixtures.text(status: s(my: true, partner: true, revealed: true)),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    expect(find.text(Fixtures.partnerText), findsNothing);

    await tester.tap(find.text('Cevapları aç'));
    await settle(tester);
    expect(find.text(Fixtures.myText), findsOneWidget);
    expect(find.text(Fixtures.partnerText), findsOneWidget);
    expect(env.answers.calls.where((c) => c.$1 == 'markOpened'), hasLength(1));
    expect(env.analytics.names, contains(AnalyticsEvent.revealCompleted));
    expect(find.byType(VoiceCard), findsNWidgets(2));

    // React: optimistic, and the reaction takes over the accent.
    await tester.tap(find.text('Sevdim'));
    await tester.pump();
    await settle(tester);
    expect(env.answers.calls, contains(('react', 'item-1')));
    expect(env.analytics.names, contains(AnalyticsEvent.reactionAdded));
    expect(
      find.text('Bugünün sayfası tamam. Yarın yeni bir soru.'),
      findsOneWidget,
    );
  });

  testWidgets('reduced motion: the reveal still lands', (tester) async {
    final env = envFor(
      Fixtures.text(status: s(my: true, partner: true, revealed: true)),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    await env.init();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.tap(find.text('Cevapları aç'));
    await settle(tester);
    expect(find.text(Fixtures.partnerText), findsOneWidget);
    expect(env.answers.calls, contains(('markOpened', 'item-1')));
  });

  testWidgets('opened earlier (history): settled, no replay, no re-open', (
    tester,
  ) async {
    final env = envFor(
      Fixtures.text(
        status: s(my: true, partner: true, revealed: true, myOpened: true),
      ),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
      reactions: const [
        ReactionRecord(
          itemId: 'item-1',
          userId: TestSessions.partnerId,
          kind: ReactionKind.meToo,
        ),
      ],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    expect(find.text('Cevapları aç'), findsNothing);
    expect(
      tester.widget<RevealCeremony>(find.byType(RevealCeremony)).animate,
      isFalse,
    );
    expect(find.text('Hilal “Ben de” dedi.'), findsOneWidget);
    expect(env.answers.calls.where((c) => c.$1 == 'markOpened'), isEmpty);
  });

  testWidgets('a failed reaction rolls back and says so', (tester) async {
    final env = envFor(
      Fixtures.text(
        status: s(my: true, partner: true, revealed: true, myOpened: true),
      ),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    env.answers.reactError = const OfflineFailure();
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.tap(find.text('Sevdim'));
    await settle(tester);
    expect(
      find.text('Bağlantı yok. İnternete bağlanınca tekrar dene.'),
      findsOne,
    );
    expect(
      find.text('Bir tepki bırak.'),
      findsOneWidget,
      reason: 'rolled back',
    );
  });

  testWidgets('a rejected edit (already revealed) gives way to the reveal', (
    tester,
  ) async {
    final env = envFor(
      Fixtures.text(status: s(my: true, partner: true, revealed: true)),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
      store: MemoryOutboxStore([
        queuedAnswer(status: OutboxStatus.failed, failure: 'already_revealed'),
      ]),
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await settle(tester);
    expect(find.text('Cevapları aç'), findsOneWidget);
    expect(find.text('Cevaplar açıldı, artık değiştirilemez.'), findsOneWidget);
    expect(env.store.saved, isEmpty, reason: 'the refused entry is dropped');
  });

  testWidgets('a failed load shows a retry, then recovers', (tester) async {
    final env = envFor(Fixtures.text());
    env.answers.error = const OfflineFailure();
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    expect(
      find.text('Bağlantı yok. İnternete bağlanınca tekrar dene.'),
      findsOneWidget,
    );
    env.answers.error = null;
    await tester.tap(find.text('Tekrar dene'));
    await settle(tester);
    expect(find.text('Mühürle ve gönder'), findsOneWidget);
  });

  // Found by the real-backend E2E run (test_e2e/adversary_test.dart): a
  // link to another couple's item (or a mangled id) said "Bir aksilik oldu"
  // and offered a retry that could never succeed.
  testWidgets('an item that is not there says so and leads back to Today', (
    tester,
  ) async {
    final env = envFor(Fixtures.text());
    env.answers.error = const BackendFailure(BackendCode.notFound);
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    expect(find.text('Bu soru açılamıyor.'), findsOneWidget);
    expect(find.text('Bir aksilik oldu'), findsNothing);
    expect(find.text('Tekrar dene'), findsNothing);
    await tester.tap(find.text("Bugün'e dön"));
    await settle(tester);
    expect(find.text('Bu soru açılamıyor.'), findsNothing);
  });

  testWidgets('who: names, not pronouns, are what gets quoted', (tester) async {
    final env = envFor(
      Fixtures.who(
        status: s(my: true, partner: true, revealed: true, myOpened: true),
      ),
      answers: [
        Fixtures.answer(
          'item-who',
          TestSessions.me,
          const WhoAnswer(WhoPick.me),
        ),
        Fixtures.answer(
          'item-who',
          TestSessions.partnerId,
          const WhoAnswer(WhoPick.partner),
        ),
      ],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: '/answer/item-who');
    // Both picked Selman: you said "me", Hilal said "partner".
    expect(find.text('Selman'), findsNWidgets(2));
  });

  testWidgets(
    'prediction at 360px and 2×: scroll to the fourth guess and seal both distinct answers',
    (tester) async {
      final item = ActivityItem.fromJson({
        ...Fixtures.itemJson(
          format: 'choice',
          prompt: 'Bugün en çok neye ihtiyacın var?',
          options: [
            Fixtures.option('a', 'Birlikte yürümek'),
            Fixtures.option('b', 'Sarılmak'),
            Fixtures.option('c', 'Her şeyi anlatmak'),
            Fixtures.option('d', 'Sessizce yan yana olmak'),
          ],
        ),
        'presentation': 'prediction',
      });
      final env = envFor(item);
      await env.init();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpRitualApp(
        tester,
        env,
        initialLocation: answerPath,
        device: AtchaDevice.small,
      );
      await tester.ensureVisible(find.text('Sarılmak'));
      await tester.tap(find.text('Sarılmak'));
      await tester.pump();
      await tester.tap(find.text('Devam: tahminin'));
      await settle(tester);
      expect(find.text('Senin cevabın'), findsOneWidget);
      expect(find.text('Sarılmak'), findsNWidgets(2));
      await tester.ensureVisible(find.text('Sessizce yan yana olmak'));
      await tester.pump();
      await tester.tap(find.text('Sessizce yan yana olmak'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Mühürle ve gönder'));
      await settle(tester);
      final params = env.server.calls.single.$2;
      expect(params['p_value'], {'choice': 'b'});
      expect(params['p_prediction'], {'choice': 'd'});
    },
  );

  testWidgets('accessibility: 2.0× text and a status live region', (
    tester,
  ) async {
    final env = envFor(Fixtures.text());
    await env.init();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.enterText(find.byType(EditableText), Fixtures.myText);
    await tester.pump();
    await tester.tap(find.text('Mühürle ve gönder'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Gönderildi'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Gönderildi'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      ),
      findsWidgets,
    );
    await tester.pump(const Duration(milliseconds: 300));
  });

  group('judging a partner\'s free-text guess about you', () {
    const hint = 'Otomatik karşılaştırma · yaklaşık';
    RitualEnv judgeEnv(ItemOutcome outcome) => RitualEnv(
      answers: FakeAnswerRepository(
        items: {
          'item-1': Fixtures.text(
            status: s(my: true, partner: true, revealed: true, myOpened: true),
          ),
        },
        answers: [
          Fixtures.myText1(),
          Fixtures.answer(
            'item-1',
            TestSessions.partnerId,
            const TextAnswer(Fixtures.partnerText),
            prediction: const TextAnswer(Fixtures.partnerGuess),
          ),
        ],
        outcomes: {'item-1': outcome},
      ),
    );

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('shows the approximate hint next to the verdict, never a '
        'number', (tester) async {
      final env = judgeEnv(
        const ItemOutcome(
          partnerPrediction: PredictionResult.pending,
          partnerPredictionSimilarity: 0.62,
        ),
      );
      await env.init();
      await pumpRitualApp(tester, env, initialLocation: answerPath);
      await settle(tester);

      expect(find.text('Ne kadar yakın?'), findsOneWidget);
      expect(find.text('$hint: Benzer görünüyor'), findsOneWidget);
      expect(find.textContaining('62'), findsNothing, reason: 'not a score');
      expect(find.textContaining('%'), findsNothing);

      await tester.ensureVisible(find.text('Tam isabet'));
      await tester.tap(find.text('Tam isabet'));
      await settle(tester);
      final repo = env.answers;
      expect(repo.calls, contains(('judge:exact', 'item-1')));
      expect(
        find.textContaining(hint),
        findsNothing,
        reason:
            'judged: the '
            'hint has done its job',
      );
    });

    testWidgets('a low similarity reads as "different", and no hint without '
        'one', (tester) async {
      var env = judgeEnv(
        const ItemOutcome(
          partnerPrediction: PredictionResult.pending,
          partnerPredictionSimilarity: 0.1,
        ),
      );
      await env.init();
      await pumpRitualApp(tester, env, initialLocation: answerPath);
      await settle(tester);
      expect(find.text('$hint: Farklı görünüyor'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      env = judgeEnv(
        const ItemOutcome(partnerPrediction: PredictionResult.pending),
      );
      await env.init();
      await pumpRitualApp(tester, env, initialLocation: answerPath);
      await settle(tester);
      expect(find.text('Ne kadar yakın?'), findsOneWidget);
      expect(find.textContaining(hint), findsNothing);
    });
  });
}
