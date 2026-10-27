import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/question/data/question_trust_repository.dart';
import 'package:atcha/features/question/presentation/widgets/reveal_reactions.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_today_repository.dart';

void main() {
  const s = Fixtures.status;

  Map<String, Object?> round(String slot, {required int partner}) => {
    'slot': slot,
    'activity_id': 'a-$slot',
    'game_type_id': slot == 'quiz' ? 'who_more' : 'this_or_that',
    'category': slot,
    'title': {'tr': slot == 'quiz' ? 'Hangimiz Daha…?' : 'Bu mu, O mu?'},
    'subtitle': {'tr': ''},
    'pack': {
      'id': 'aile',
      'title': {'tr': 'Aile'},
    },
    'total': 5,
    'my_completed': 5,
    'partner_completed': partner,
  };

  Future<RitualEnv> doneDay({required bool partnerDone}) async {
    final payload = Fixtures.todayPayload(
      item: Fixtures.itemJson(
        status: Fixtures.status(
          my: true,
          partner: true,
          revealed: true,
          myOpened: true,
        ),
      ),
      answers: [Fixtures.myTextAnswerJson(), Fixtures.partnerTextAnswerJson()],
    );
    final raw = Map<String, Object?>.of(payload.raw);
    raw['today'] = {
      ...(raw['today']! as Map).cast<String, Object?>(),
      'rounds': {
        'quiz': round('quiz', partner: 5),
        'game': round('game', partner: partnerDone ? 5 : 2),
      },
    };
    final env = RitualEnv(
      today: FakeTodayRepository(payload: TodayPayload.fromJson(raw)),
      answers: FakeAnswerRepository(items: {'item-1': Fixtures.text()}),
    );
    await env.init();
    return env;
  }

  testWidgets('done only on my side: no "tamamladınız", no Keşfet link', (
    tester,
  ) async {
    await pumpRitualApp(tester, await doneDay(partnerDone: false));
    expect(find.byKey(const ValueKey('today-closure')), findsNothing);
    expect(find.text('Bugünün sohbeti'), findsNothing);
    // The game waits on Hilal, who has done two of five: a row, no card.
    expect(find.textContaining('Hilal 2/5 cevapladı'), findsOneWidget);
    expect(find.byKey(const ValueKey('today-row-game')), findsOne);
    expect(find.byKey(const ValueKey('today-focus-game')), findsNothing);
    expect(find.byKey(const ValueKey('today-explore-cta')), findsNothing);
  });

  testWidgets(
    'both done: "tamamladınız" and the day closes on a conversation',
    (tester) async {
      await pumpRitualApp(tester, await doneDay(partnerDone: true));
      // No focus card is left: the closure invites the conversation instead.
      expect(find.byKey(const ValueKey('today-closure')), findsOneWidget);
      expect(find.text('Bugünün sohbeti'), findsOneWidget);
      expect(find.byKey(const ValueKey('today-focus-quiz')), findsNothing);
      // The three steps are rows on the rail, all done: no arrows, no ticks.
      expect(find.byKey(const ValueKey('today-row-question')), findsOne);
      expect(find.byKey(const ValueKey('today-row-quiz')), findsOne);
      expect(find.byKey(const ValueKey('today-row-game')), findsOne);
      // The revealed question is the day's conversation: a tap on the paper
      // opens it.
      await tester.tap(find.byKey(const ValueKey('today-closure')));
      await tester.pumpAndSettle();
      expect(find.textContaining('discussion'), findsOneWidget);
    },
  );

  testWidgets('state 1: one action; tapping it opens the answer screen', (
    tester,
  ) async {
    final env = RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload()),
      answers: FakeAnswerRepository(items: {'item-1': Fixtures.text()}),
    );
    await env.init();
    await pumpRitualApp(tester, env);

    expect(find.text(Fixtures.textPrompt), findsOneWidget);
    expect(find.text('Cevapla'), findsOneWidget);
    // The question is the focus (this fixture has no rounds: no empty
    // placeholders compete with it).
    expect(find.byKey(const ValueKey('today-focus-question')), findsOne);
    expect(find.byKey(const ValueKey('today-row-quiz')), findsNothing);
    expect(env.today.lastTimezone, 'Europe/Istanbul');

    await tester.tap(find.text('Cevapla'));
    await tester.pumpAndSettle();
    expect(find.text('Gönder'), findsOneWidget);
    final (event, props) = env.analytics.events.firstWhere(
      (e) => e.$1 == AnalyticsEvent.todayQuestionOpened,
    );
    expect(event, AnalyticsEvent.todayQuestionOpened);
    expect(props, {
      AnalyticsProp.source: 'today',
      AnalyticsProp.format: 'text',
    });
  });

  testWidgets('nobody answered yet: the question can be skipped, once', (
    tester,
  ) async {
    final env = RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload()),
      answers: FakeAnswerRepository(items: {'item-1': Fixtures.text()}),
    );
    await env.init();
    await pumpRitualApp(tester, env);
    final fetches = env.today.fetchCount;

    await tester.ensureVisible(find.text('Bu soruyu geç'));
    await tester.tap(find.text('Bu soruyu geç'));
    await tester.pumpAndSettle();
    expect(find.text('Bu soruyu geçelim mi?'), findsOneWidget);
    await tester.tap(find.text('Bize göre değil'));
    await tester.pumpAndSettle();
    expect(env.trust.skips, [('item-1', SkipReason.notForUs)]);
    expect(env.today.fetchCount, greaterThan(fetches));

    // A second skip the same day is refused in words.
    env.trust.skipError = BackendCode.skipLimit;
    await tester.ensureVisible(find.text('Bu soruyu geç'));
    await tester.tap(find.text('Bu soruyu geç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başka bir soru göster'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Bugün bir soruyu zaten geçtiniz. Yarın yeni bir soru gelecek.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('once someone answered, there is no skip', (tester) async {
    final env = RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(status: s(partner: true)),
        ),
      ),
    );
    await env.init();
    await pumpRitualApp(tester, env);
    expect(find.text('Bu soruyu geç'), findsNothing);
  });

  testWidgets('offline: the cached page stays, with the offline banner', (
    tester,
  ) async {
    final env = RitualEnv(
      online: false,
      today: FakeTodayRepository(
        cache: Fixtures.todayPayload(
          item: Fixtures.itemJson(status: s(partner: true)),
        ),
        error: const OfflineFailure(),
      ),
    );
    await env.init();
    await pumpRitualApp(tester, env);

    expect(find.text('Hilal cevapladı'), findsOneWidget);
    expect(find.text('Sıra sende. İstediğin zaman.'), findsOneWidget);
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.textContaining('Çevrimdışısın'), findsOneWidget);
    expect(env.today.fetchCount, greaterThanOrEqualTo(1));
  });

  testWidgets('a failed first load shows an error with a working retry', (
    tester,
  ) async {
    final repo = FakeTodayRepository(error: const UnknownFailure());
    final env = RitualEnv(today: repo);
    await env.init();
    await pumpRitualApp(tester, env);
    expect(find.text('Beklenmedik bir şey oldu. Tekrar dene.'), findsOneWidget);

    repo
      ..error = null
      ..payload = Fixtures.todayPayload();
    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cevapla'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('waiting on the partner: re-checks every 30 s while visible', (
    tester,
  ) async {
    final repo = FakeTodayRepository(
      payload: Fixtures.todayPayload(
        item: Fixtures.itemJson(status: s(my: true)),
        answers: [Fixtures.myTextAnswerJson()],
      ),
    );
    final env = RitualEnv(today: repo);
    await env.init();
    await pumpRitualApp(tester, env);
    final before = repo.fetchCount;
    expect(find.text('Senin cevabın mühürlendi'), findsOneWidget);

    await tester.pump(todayPollInterval);
    await tester.pump();
    expect(repo.fetchCount, before + 1);
  });

  testWidgets('no polling once nothing is pending (state 1)', (tester) async {
    final repo = FakeTodayRepository(payload: Fixtures.todayPayload());
    final env = RitualEnv(today: repo);
    await env.init();
    await pumpRitualApp(tester, env);
    final before = repo.fetchCount;
    await tester.pump(todayPollInterval * 2);
    expect(repo.fetchCount, before);
  });

  testWidgets('state 4: "Cevapları aç" plays the reveal in one tap', (
    tester,
  ) async {
    final revealed = Fixtures.text(
      status: s(my: true, partner: true, revealed: true),
    );
    final env = RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(
            status: s(my: true, partner: true, revealed: true),
          ),
        ),
      ),
      answers: FakeAnswerRepository(
        items: {'item-1': revealed},
        answers: [Fixtures.myText1(), Fixtures.partnerText1()],
      ),
    );
    await env.init();
    await pumpRitualApp(tester, env);

    await tester.tap(find.text('Cevapları aç'));
    // The reveal is a 2.6 s ceremony: pump through it.
    for (var i = 0; i < 34; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text(Fixtures.partnerText), findsOneWidget);
    expect(env.answers.calls, contains(('markOpened', 'item-1')));
    expect(env.analytics.names, contains(AnalyticsEvent.revealCompleted));
    expect(find.byType(RevealReactions), findsOneWidget);
  });

  testWidgets(
    'answering offline: back on Today the card is state 2, honestly waiting',
    (tester) async {
      final env = RitualEnv(
        online: false,
        today: FakeTodayRepository(payload: Fixtures.todayPayload()),
        answers: FakeAnswerRepository(items: {'item-1': Fixtures.text()}),
      );
      await env.init();
      await pumpRitualApp(tester, env);

      await tester.tap(find.text('Cevapla'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), Fixtures.myText);
      await tester.pump();
      await tester.tap(find.text('Gönder'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('Kapat'));
      // Waiting breathes forever: pump fixed frames, never settle.
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }

      expect(find.text('Cevapla'), findsNothing);
      expect(find.text('Senin cevabın mühürlendi'), findsOneWidget);
      expect(env.server.calls, isEmpty, reason: 'nothing leaves while offline');
    },
  );

  testWidgets(
    'state 0 is a waiting room: own answer first, then three small things',
    (tester) async {
      final env = RitualEnv(
        session: TestSessions.solo(),
        today: FakeTodayRepository(payload: Fixtures.todayPayload(solo: true)),
      );
      await env.init();
      await pumpRitualApp(tester, env);
      expect(find.text('Cevapla'), findsOneWidget);
      expect(
        find.text(
          'Önce bugünün sorusuna kendi cevabını bırak; partnerin gelince ikinizinki birlikte açılır.',
        ),
        findsOneWidget,
      );
      expect(find.text('Bir buluşma fikri kaydet'), findsOneWidget);
      expect(
        find.text('Başlangıç tarihinizi ya da özel bir günü ekle'),
        findsOneWidget,
      );
      // No guilt copy while the partner has not joined.
      expect(find.textContaining('bekliyor'), findsNothing);
      await tester.ensureVisible(find.text('Davetini paylaş'));
      await tester.tap(find.text('Davetini paylaş'));
      await tester.pumpAndSettle();
      expect(find.text('connect'), findsOneWidget);
    },
  );
}
