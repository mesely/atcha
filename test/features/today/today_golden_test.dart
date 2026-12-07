@Tags(['golden'])
library;

import 'dart:async';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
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
import 'today_frame.dart';
import 'today_menu_test.dart' show journey, rounds, topic;

/// Today, every state of the card machine, rendered with real fonts inside
/// the shell's frame (the board's nav shelf).
/// Output: test/features/today/goldens/today_*.png
/// A day with the quiz and the game: [payload] plus [rounds].
TodayPayload _day(
  TodayPayload payload,
  Map<String, Object?> rounds, {
  bool journeyDone = false,
}) {
  final json = payload.toJson();
  final today = (json['today'] as Map).cast<String, Object?>();
  today['rounds'] = rounds;
  today['week'] = const {
    'start': '2026-09-28',
    'days': [true, true, false, false, false, false, false],
    'full': [false, true, false, false, false, false, false],
  };
  today['rhythm'] = 2;
  today['month_days'] = 2;
  today['journey'] = journeyDone
      ? journey(mine: 1, partner: 1, revealed: 1)
      : journey();
  today['topic'] = topic();
  return TodayPayload.fromJson({...json, 'today': today});
}

Map<String, Object?> _finished() {
  final r = rounds();
  for (final slot in ['quiz', 'game']) {
    (r[slot]! as Map<String, Object?>)
      ..['my_answered'] = 5
      ..['partner_answered'] = 5
      ..['revealed'] = 5;
  }
  return r;
}

void main() {
  const s = Fixtures.status;
  final scenarios = <String, RitualEnv Function()>{
    'today_s0_solo': () => RitualEnv(
      session: TestSessions.solo(),
      today: FakeTodayRepository(payload: Fixtures.todayPayload(solo: true)),
    ),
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
    // The whole day: the focus plus the quiz and the game.
    'today_day_fresh': () => RitualEnv(
      today: FakeTodayRepository(
        payload: _day(Fixtures.todayPayload(openCount: 2), rounds()),
      ),
    ),
    'today_day_waiting': () => RitualEnv(
      today: FakeTodayRepository(
        payload: _day(
          Fixtures.todayPayload(
            item: Fixtures.itemJson(status: s(my: true)),
            answers: [Fixtures.myTextAnswerJson()],
          ),
          rounds(gamePartner: 3, quizMine: 2),
        ),
      ),
    ),
    // Both answered, not opened yet: the path keeps its three steps.
    'today_day_ready': () => RitualEnv(
      today: FakeTodayRepository(
        payload: _day(
          Fixtures.todayPayload(
            item: Fixtures.itemJson(status: s(my: true, partner: true)),
            answers: [Fixtures.myTextAnswerJson()],
          ),
          _finished(),
        ),
      ),
    ),
    'today_day_done': () => RitualEnv(
      extra: [
        weeklyOverviewProvider.overrideWith(
          (ref) async => WeeklyOverview({
            'current': {
              'week_start': '2026-09-28',
              'answered_together': 9,
              'games': 4,
              'journeys': 0,
              'days': [
                {'count': 3},
                {'count': 2},
                {'count': 0},
                {'count': 4},
                {'count': 0},
                {'count': 0},
                {'count': 0},
              ],
            },
            'history': [],
          }),
        ),
      ],
      today: FakeTodayRepository(
        payload: _day(
          Fixtures.todayPayload(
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
          ),
          _finished(),
          // All three: a full day (Neşter III).
          journeyDone: true,
        ),
      ),
    ),
    // The free plan (1.2): the path is open, the encore closed with Atcha+.
    'today_day_free': () {
      final raw = Fixtures.todayPayload(openCount: 2).toJson();
      final today = (raw['today'] as Map).cast<String, Object?>();
      return RitualEnv(
        today: FakeTodayRepository(
          payload: TodayPayload.fromJson({
            ...raw,
            'today': {
              ...today,
              'rounds': rounds(),
              'access': const {
                'state': 'free',
                'order': ['quiz', 'question', 'game'],
                'free_slot': 'question',
                'free_slots': ['quiz', 'question'],
                'locked': ['game'],
              },
            },
          }),
        ),
      );
    },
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
