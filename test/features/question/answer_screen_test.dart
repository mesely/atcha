import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/presentation/widgets/message_thread.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/answer_depth.dart';
import 'package:atcha/features/question/presentation/widgets/answer_depth_meter.dart';
import 'package:atcha/features/question/presentation/widgets/reveal_ceremony.dart';
import 'package:atcha/features/question/presentation/widgets/reveal_reactions.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_session_repository.dart';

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

  AtButton button(WidgetTester tester, String label) =>
      tester.widget<AtButton>(find.widgetWithText(AtButton, label).first);

  testWidgets('send is disabled until valid; submit is instant and '
      'idempotent', (tester) async {
    final env = envFor(Fixtures.text());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);

    expect(button(tester, 'Gönder').onPressed, isNull);
    await tester.enterText(find.byType(EditableText), '   ');
    await tester.pump();
    expect(button(tester, 'Gönder').onPressed, isNull, reason: 'blank');

    await tester.enterText(find.byType(EditableText), '  ${Fixtures.myText} ');
    await tester.pump();
    await tester.tap(find.text('Gönder'));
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
  testWidgets('the bar of stars fills as you write and never blocks sending', (
    tester,
  ) async {
    final env = envFor(Fixtures.text());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);

    // Nothing written: the invitation, not a score.
    expect(find.text('Yazdıkça yıldızlar dolar'), findsOneWidget);
    expect(find.textContaining('Birkaç cümle yeter'), findsNothing);

    Future<void> write(String text) async {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump(const Duration(milliseconds: 400));
    }

    await write('Kısa bir cümle.');
    expect(find.text('Yazdıkça yıldızlar dolar'), findsOneWidget);
    await write('Bir cümle ama biraz daha uzun, bir şeyi anlatıyor.');
    expect(find.text('1 yıldızlı cevap'), findsOneWidget);
    await write('x' * 100);
    expect(find.text('2 yıldızlı cevap'), findsOneWidget);
    await write('x' * 200);
    expect(find.text('3 yıldızlı cevap'), findsOneWidget);
    // One word is a fine answer: the button is live at any length.
    await write('Evet');
    expect(button(tester, 'Gönder').onPressed, isNotNull);
    expect(AnswerDepth.stars('Evet'), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with the keyboard up the stars stay in sight above "Gönder"', (
    tester,
  ) async {
    final env = envFor(Fixtures.text());
    await env.init();
    // An iPhone 12 (390 x 844) with its keyboard up: the bottom 336 points
    // are taken.
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.reset);
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await tester.pump(const Duration(milliseconds: 400));

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final keyboardTop = screen.height - 336;
    final meter = tester.getRect(find.byType(AnswerDepthMeter));
    final send = tester.getRect(find.widgetWithText(AtButton, 'Gönder'));
    expect(meter.bottom, lessThanOrEqualTo(keyboardTop));
    expect(meter.bottom, lessThanOrEqualTo(send.top));
    expect(send.bottom, lessThanOrEqualTo(keyboardTop));

    await tester.enterText(find.byType(EditableText), 'x' * 100);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2 yıldızlı cevap'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a double tap on "Gönder" submits once', (tester) async {
    final env = envFor(Fixtures.text());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await tester.enterText(find.byType(EditableText), Fixtures.myText);
    await tester.pump();

    await tester.tap(find.text('Gönder'));
    await tester.tap(find.text('Gönder'), warnIfMissed: false);
    await tester.pump();
    // The composer is still fading out; its button must be inert.
    if (find.text('Gönder').evaluate().isNotEmpty) {
      await tester.tap(find.text('Gönder').first, warnIfMissed: false);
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
    await tester.tap(find.text('Gönder'));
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
    expect(button(tester, 'Gönder').onPressed, isNotNull);
  });

  testWidgets('choice: an option label is the answer; one tap selects', (
    tester,
  ) async {
    final env = envFor(Fixtures.choice());
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: '/answer/item-choice');
    await tester.tap(find.text('Erken bir yürüyüş'));
    await tester.pump();
    await tester.tap(find.text('Gönder'));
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
      answers: [Fixtures.myText1()],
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
    expect(
      params.keys,
      isNot(contains('p_prediction')),
      reason: 'nothing about a guess is sent any more',
    );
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
    // Closed in its envelope: the sealed panel says so, and no word of
    // theirs is anywhere.
    expect(find.text('Senin cevabın mühürlendi'), findsOneWidget);
    expect(find.text('Yalnızca ikiniz açabilirsiniz'), findsOneWidget);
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

    // React: the round heart is a reaction, optimistic.
    final heart = find.byKey(const ValueKey('react-❤️'));
    await tester.ensureVisible(heart);
    await tester.tap(heart);
    await tester.pump();
    await settle(tester);
    expect(env.discussion.reactions.single.emoji, '❤️');
    expect(env.analytics.names, contains(AnalyticsEvent.reactionAdded));
    expect(find.byType(RevealReactions), findsOneWidget);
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
    expect(find.text(Fixtures.partnerText), findsOneWidget);
    expect(env.answers.calls.where((c) => c.$1 == 'markOpened'), isEmpty);
  });

  testWidgets('revealed: why this question, a bridge line, one-tap replies', (
    tester,
  ) async {
    final env = envFor(
      Fixtures.text(
        status: s(my: true, partner: true, revealed: true, myOpened: true),
      ),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await settle(tester);

    // The follow-up kind picks the line (capitalize in the fake context).
    expect(
      find.text('İyi haberi büyüt: en güzel kısmı neydi?'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Neden bunu seçtin?'));
    await tester.tap(find.text('Neden bunu seçtin?'));
    await settle(tester);
    expect(env.discussion.messages.map((m) => m.body), ['Neden bunu seçtin?']);
    expect(find.text('Sohbete gönderildi'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bu soru neden burada?'));
    await settle(tester);
    // Since 1.0.5 the sheet is the construct in plain words and its one
    // source; no title, no reviewer line.
    expect(find.textContaining('Gable'), findsOneWidget);
    // No reviewer was recorded, so none is claimed.
    expect(find.textContaining('İnceleyen'), findsNothing);
    expect(env.analytics.names, contains(AnalyticsEvent.whyThisQuestionOpened));
  });

  testWidgets('revealed: the message field is already on the page, and what '
      'you send stays in this activity\'s thread', (tester) async {
    final env = envFor(
      Fixtures.text(
        status: s(my: true, partner: true, revealed: true, myOpened: true),
      ),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    await settle(tester);

    // Pinned under the page: in view without scrolling to find it.
    final composer = find.byType(MessageComposer);
    expect(composer, findsOneWidget);
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getRect(composer).bottom, lessThanOrEqualTo(height));
    expect(tester.getRect(composer).top, greaterThan(height / 2));

    await tester.enterText(
      find.byType(EditableText).last,
      'Bunu akşam konuşalım',
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Gönder'));
    await settle(tester);
    final sent = env.discussion.messages.single;
    expect(sent.body, 'Bunu akşam konuşalım');
    expect(sent.activityId, 'act-item-1', reason: 'the activity\'s own thread');
    expect(find.text('Bunu akşam konuşalım'), findsOneWidget);
  });

  testWidgets('a failed reaction rolls back and says so', (tester) async {
    final env = envFor(
      Fixtures.text(
        status: s(my: true, partner: true, revealed: true, myOpened: true),
      ),
      answers: [Fixtures.myText1(), Fixtures.partnerText1()],
    );
    env.discussion.failReaction = true;
    await env.init();
    await pumpRitualApp(tester, env, initialLocation: answerPath);
    final heart = find.byKey(const ValueKey('react-❤️'));
    await tester.ensureVisible(heart);
    await tester.pumpAndSettle();
    await tester.tap(heart);
    await settle(tester);
    expect(find.text('Beklenmedik bir şey oldu. Tekrar dene.'), findsOne);
    final reaction = tester.widget<RevealReactions>(
      find.byType(RevealReactions),
    );
    expect(
      reaction.reactions.where((r) => r.mine),
      isEmpty,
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
    expect(find.text('Gönder'), findsOneWidget);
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
    // Both picked Selman: you said "me", Hilal said "partner" (and your own
    // voice is headed with your name, not "Sen").
    expect(find.text('Selman'), findsNWidgets(3));
  });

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
    // With no keyboard up the button waits under the paper (the board's
    // order); at 2x it is below the fold, so scroll to it first.
    await tester.ensureVisible(find.text('Gönder'));
    await tester.pump();
    await tester.tap(find.text('Gönder'));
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
}
