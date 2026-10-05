@Tags(['golden'])
library;

import 'dart:async';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_menu_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_today_menu_repository.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';

/// Today, every state of the card machine, rendered with real fonts.
/// Output: test/features/today/goldens/today_*.png
void main() {
  const s = Fixtures.status;
  final scenarios = <String, RitualEnv Function()>{
    'today_s0_solo': () => RitualEnv(
      session: TestSessions.solo(),
      today: FakeTodayRepository(payload: Fixtures.todayPayload(solo: true)),
    ),
    'today_s1_neither': () => RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload(openCount: 2)),
    ),
    'today_s2_you': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(status: s(my: true)),
          answers: [Fixtures.myTextAnswerJson()],
        ),
      ),
    ),
    'today_s2_sending': () {
      final env = RitualEnv(
        today: FakeTodayRepository(payload: Fixtures.todayPayload()),
        store: MemoryOutboxStore([queuedAnswer()]),
      );
      env.server.gate = Completer<void>();
      return env;
    },
    'today_s2_failed': () => RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload()),
      store: MemoryOutboxStore([
        queuedAnswer(status: OutboxStatus.failed, failure: 'invalid_answer'),
      ]),
    ),
    'today_offline_cached': () => RitualEnv(
      online: false,
      today: FakeTodayRepository(
        cache: Fixtures.todayPayload(openCount: 1),
        error: const OfflineFailure(),
      ),
      store: MemoryOutboxStore([queuedAnswer()]),
    ),
    'today_s3_partner': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(status: s(partner: true)),
        ),
      ),
    ),
    'today_s4_both': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(
            status: s(my: true, partner: true, revealed: true),
          ),
          answers: [
            Fixtures.myTextAnswerJson(),
            Fixtures.partnerTextAnswerJson(),
          ],
        ),
      ),
    ),
    'today_s5_revealed': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(
            status: s(my: true, partner: true, revealed: true, myOpened: true),
          ),
          answers: [
            Fixtures.myTextAnswerJson(),
            Fixtures.partnerTextAnswerJson(),
          ],
        ),
      ),
    ),
    'today_s6_reacted': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(
            status: s(
              my: true,
              partner: true,
              revealed: true,
              myOpened: true,
              partnerOpened: true,
            ),
          ),
          answers: [
            Fixtures.myTextAnswerJson(),
            Fixtures.partnerTextAnswerJson(),
          ],
          reactions: [
            Fixtures.reactionJson(TestSessions.me, kind: 'heart'),
            Fixtures.reactionJson(TestSessions.partnerId, kind: 'didnt_know'),
          ],
        ),
      ),
    ),
    'today_loading': () =>
        RitualEnv(today: FakeTodayRepository()..gate = Completer<void>()),
    'today_error': () =>
        RitualEnv(today: FakeTodayRepository(error: const UnknownFailure())),
    'today_empty': () => RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload(noItem: true)),
    ),
  };

  Future<void> render(
    WidgetTester tester,
    String name, {
    AtchaDevice device = AtchaDevice.standard,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    String? goldenName,
  }) async {
    final env = scenarios[name]!();
    await env.init();
    await pumpScreen(
      tester,
      env.scope(const ShellFrame(child: TodayScreen())),
      device: device,
      brightness: brightness,
      textScale: textScale,
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await expectRitualGolden(goldenName ?? name, device, tester: tester);
    // Let entrance and pop timers started by late state changes run out.
    await tester.pump(const Duration(seconds: 1));
  }

  for (final name in scenarios.keys) {
    testWidgets('Today $name', (tester) => render(tester, name));
  }

  for (final device in [AtchaDevice.small, AtchaDevice.large]) {
    for (final name in [
      'today_s1_neither',
      'today_s4_both',
      'today_s5_revealed',
    ]) {
      testWidgets('Today $name on ${device.name}', (tester) async {
        await render(tester, name, device: device);
      });
    }
  }

  for (final name in [
    'today_s1_neither',
    'today_s4_both',
    'today_s5_revealed',
  ]) {
    testWidgets('Today $name dark', (tester) async {
      await render(
        tester,
        name,
        brightness: Brightness.dark,
        goldenName: '${name}_dark',
      );
    });
  }

  // The day's menu ("Bugün sizin için", "Bugünün rehberi") on its own,
  // in both themes and at 2× text: on Today it sits below the fold.
  Future<void> renderMenu(
    WidgetTester tester,
    String name,
    Map<String, Object?> menu, {
    bool solo = false,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
  }) async {
    final env = RitualEnv(
      session: solo ? TestSessions.solo() : TestSessions.connected(),
      today: FakeTodayRepository(payload: Fixtures.todayPayload()),
      menu: FakeTodayMenuRepository(menu: menu),
    );
    await env.init();
    await pumpScreen(
      tester,
      env.scope(
        Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AtchaSpace.gutter,
                vertical: AtchaSpace.x2l,
              ),
              children: const [TodayMenuSection()],
            ),
          ),
        ),
      ),
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    // The menu arrives after the device's timezone is read; let its cards
    // finish their entrance (frames, so the tickers actually advance).
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(tester.takeException(), isNull);
    await expectRitualGolden(name, device, tester: tester);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('Today menu, BORDO', (tester) async {
    await renderMenu(tester, 'today_menu', MenuFixtures.connected());
  });

  testWidgets('Today menu, GÜNEŞ', (tester) async {
    await renderMenu(
      tester,
      'today_menu_sun',
      MenuFixtures.connected(),
      variant: AtchaThemeVariant.yellow,
    );
  });

  testWidgets('Today menu, solo', (tester) async {
    await renderMenu(
      tester,
      'today_menu_solo',
      MenuFixtures.solo(),
      solo: true,
    );
  });

  testWidgets('Today menu at 2.0× text', (tester) async {
    await renderMenu(
      tester,
      'today_menu',
      MenuFixtures.connected(),
      textScale: 2,
      device: AtchaDevice.standard.withHeight(1300, name: 'text2x'),
    );
  });

  testWidgets('Today state 1 at 2.0× text', (tester) async {
    final device = AtchaDevice.standard.withHeight(1300, name: 'text2x');
    await render(tester, 'today_s1_neither', device: device, textScale: 2);
  });
}
