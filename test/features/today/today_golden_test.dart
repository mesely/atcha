@Tags(['golden'])
library;

import 'dart:async';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/cast_faces.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/pump.dart';
import 'today_days.dart';
import 'today_frame.dart';

/// Today, every state of the card machine, rendered with real fonts inside
/// the shell's frame (the board's nav shelf).
/// Output: test/features/today/goldens/today_*.png
void main() {
  const s = Fixtures.status;
  final scenarios = <String, RitualEnv Function()>{
    ...todayDays,
    // Before the partner joins, with your own answer kept: a state, not a
    // button.
    'today_s0_solo_answered': () => RitualEnv(
      session: TestSessions.solo(),
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          solo: true,
          item: Fixtures.itemJson(status: s(my: true)),
          answers: [Fixtures.myTextAnswerJson()],
        ),
      ),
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
    // Both answered, not opened yet: the path keeps its three steps.
    'today_day_ready': () => RitualEnv(
      today: FakeTodayRepository(
        payload: todayDay(
          Fixtures.todayPayload(
            item: Fixtures.itemJson(status: s(my: true, partner: true)),
            answers: [Fixtures.myTextAnswerJson()],
          ),
          finishedRounds(),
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
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    String? goldenName,
  }) async {
    final env = scenarios[name]!();
    await env.init();
    await pumpScreen(
      tester,
      env.scope(const TabFrame(child: TodayScreen()), more: castFaces()),
      device: device,
      brightness: brightness,
      textScale: textScale,
      variant: variant,
      forGolden: true,
    );
    await precacheCastFaces(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'g-${goldenName ?? name}_${device.name}');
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
      'today_day_fresh',
      'today_day_done',
    ]) {
      testWidgets('Today $name on ${device.name}', (tester) async {
        await render(tester, name, device: device);
      });
    }
  }

  // The day on the rail, where it is tightest: a 360 pt phone and 2× text.
  testWidgets('Today today_day_waiting on small', (tester) async {
    await render(tester, 'today_day_waiting', device: AtchaDevice.small);
  });
  for (final name in [
    'today_day_fresh',
    'today_day_waiting',
    'today_day_done',
  ]) {
    testWidgets('Today $name at 2x text', (tester) async {
      await render(tester, name, textScale: 2, goldenName: '${name}_text2x');
    });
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

  // The second theme, golden hour: the rail and the topic lines on it.
  for (final name in [
    'today_day_fresh',
    'today_day_waiting',
    'today_day_done',
  ]) {
    testWidgets('Today $name yellow', (tester) async {
      await render(
        tester,
        name,
        variant: AtchaThemeVariant.yellow,
        goldenName: '${name}_yellow',
      );
    });
  }
}
