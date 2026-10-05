// Today as a daily menu: one question per game family and one optional
// guide, as the server chose them (get_today_menu). The client never picks.
import 'package:atcha/features/today/domain/today_menu.dart';
import 'package:atcha/features/today/presentation/widgets/today_menu_section.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_today_menu_repository.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';

void main() {
  RitualEnv env0({Map<String, Object?>? menu, bool solo = false}) => RitualEnv(
    session: solo ? TestSessions.solo() : TestSessions.connected(),
    today: FakeTodayRepository(payload: Fixtures.todayPayload()),
    menu: FakeTodayMenuRepository(menu: menu),
    answers: FakeAnswerRepository(items: {'item-1': Fixtures.text()}),
  );

  Future<void> reveal(WidgetTester tester, Finder f) => tester
      .scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);

  Future<void> tapAndGo(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(f);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  test('the menu parses the server lineup and each pick\'s state', () {
    final m = TodayMenu.fromJson(MenuFixtures.connected());
    expect(m.picks.map((p) => p.gameTypeId), [
      'who_more',
      'would_you_rather',
      'this_or_that',
    ]);
    expect(m.picks.map((p) => p.state), [
      DailyPickState.revealed,
      DailyPickState.yourTurn,
      DailyPickState.partnerWaiting,
    ]);
    expect(m.picks.every((p) => p.item!.activityId == p.activityId), isTrue);
    expect(m.guide!.id, 'g_yeniden_mesaj');
    final solo = TodayMenu.fromJson(MenuFixtures.solo());
    expect(solo.partnerRequired, isTrue);
    expect(solo.picks.map((p) => p.state).toSet(), {
      DailyPickState.needsPartner,
    });
  });

  testWidgets('connected: the day\'s picks with their states, then the '
      'guide; a pick opens its one-question round', (tester) async {
    final env = env0(menu: MenuFixtures.connected());
    await env.init();
    await pumpRitualApp(tester, env);

    await reveal(tester, find.text('Bugün sizin için'));
    expect(
      find.text('Her oyundan bugüne tek soru. Yarın yenileri gelir.'),
      findsOneWidget,
    );
    expect(env.menu.lastTimezone, 'Europe/Istanbul');
    // Unfinished first: what waits on you, then what is open.
    final cards = tester
        .widgetList<DailyPickCard>(find.byType(DailyPickCard))
        .map((c) => c.pick.gameTypeId)
        .toList();
    expect(cards.first, 'would_you_rather');
    expect(find.text('Dağ mı deniz mi?'), findsOneWidget);
    expect(find.text('Hangisini Seçerdin · Tatil'), findsOneWidget);
    expect(find.text('Sıra sende'), findsWidgets);

    await reveal(tester, find.text('Bugünün rehberi'));
    expect(find.text('Yeniden mesajlaşmak'), findsOneWidget);
    expect(find.text('Canınız isterse · 10 dk'), findsOneWidget);

    await tapAndGo(tester, find.text('Dağ mı deniz mi?'));
    expect(find.text('session act-would_you_rather'), findsOneWidget);
  });

  testWidgets('the guide opens as an invitation, not a task', (tester) async {
    final env = env0(menu: MenuFixtures.connected());
    await env.init();
    await pumpRitualApp(tester, env);
    await reveal(tester, find.text('Yeniden mesajlaşmak'));
    await tapAndGo(tester, find.text('Yeniden mesajlaşmak'));
    expect(find.text('guide g_yeniden_mesaj'), findsOneWidget);
  });

  testWidgets('solo: the families wait for the partner and lead to connect', (
    tester,
  ) async {
    final env = env0(menu: MenuFixtures.solo(), solo: true);
    await env.init();
    await pumpRitualApp(tester, env);
    await reveal(tester, find.text('Bugün sizin için'));
    expect(find.text('Partnerin katılınca'), findsNWidgets(2));
    await tapAndGo(tester, find.text('Kim Daha üzerine'));
    expect(find.text('connect'), findsOneWidget);
  });

  testWidgets('no menu (an older backend, a failed read): Today stays as it '
      'was', (tester) async {
    final env = env0();
    await env.init();
    await pumpRitualApp(tester, env);
    expect(find.text('Cevapla'), findsOneWidget);
    expect(find.text('Bugün sizin için'), findsNothing);
    expect(find.text('Bugünün rehberi'), findsNothing);
  });

  testWidgets('a refresh reads the same menu again; nothing is chosen on '
      'the device', (tester) async {
    final env = env0(menu: MenuFixtures.connected());
    await env.init();
    await pumpRitualApp(tester, env);
    final before = env.menu.fetchCount;
    await reveal(tester, find.text('Dağ mı deniz mi?'));
    final first = tester
        .widgetList<DailyPickCard>(find.byType(DailyPickCard))
        .map((c) => c.pick.gameTypeId)
        .toList();
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 2000),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(env.menu.fetchCount, greaterThan(before));
    await reveal(tester, find.text('Dağ mı deniz mi?'));
    expect(
      tester
          .widgetList<DailyPickCard>(find.byType(DailyPickCard))
          .map((c) => c.pick.gameTypeId)
          .toList(),
      first,
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('text at ${scale}x: cards and guide lay out without '
        'overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final env = env0(menu: MenuFixtures.connected());
      await env.init();
      await pumpRitualApp(tester, env, device: AtchaDevice.small);
      await reveal(tester, find.text('Bugünün rehberi'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DailyGuideCard), findsOneWidget);
    });
  }
}
