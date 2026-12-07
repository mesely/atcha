import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_today_repository.dart';
import 'today_menu_test.dart' show journey, rounds, topic;

/// A day with the warm-up, the week, the journey step and the topic:
/// [payload] plus [rounds].
TodayPayload todayDay(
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

/// The rounds, finished by both ([slots] only).
Map<String, Object?> finishedRounds({
  List<String> slots = const ['quiz', 'game'],
}) {
  final r = rounds();
  for (final slot in slots) {
    final total = (r[slot]! as Map<String, Object?>)['total'];
    (r[slot]! as Map<String, Object?>)
      ..['my_answered'] = total
      ..['partner_answered'] = total
      ..['revealed'] = total;
  }
  return r;
}

const _s = Fixtures.status;

/// The main states of the day, as the goldens and the fit test draw them.
final todayDays = <String, RitualEnv Function()>{
  'today_s0_solo': () => RitualEnv(
    session: TestSessions.solo(),
    today: FakeTodayRepository(payload: Fixtures.todayPayload(solo: true)),
  ),
  'today_day_fresh': () => RitualEnv(
    today: FakeTodayRepository(
      payload: todayDay(Fixtures.todayPayload(openCount: 2), rounds()),
    ),
  ),
  'today_day_waiting': () => RitualEnv(
    today: FakeTodayRepository(
      payload: todayDay(
        Fixtures.todayPayload(
          item: Fixtures.itemJson(status: _s(my: true)),
          answers: [Fixtures.myTextAnswerJson()],
        ),
        rounds(gamePartner: 3, quizMine: 2),
      ),
    ),
  ),
  // The warm-up done by both, the question still open.
  'today_day_warm': () => RitualEnv(
    today: FakeTodayRepository(
      payload: todayDay(
        Fixtures.todayPayload(openCount: 2),
        finishedRounds(slots: const ['quiz']),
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
      payload: todayDay(
        Fixtures.todayPayload(
          item: Fixtures.itemJson(
            status: _s(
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
        finishedRounds(),
        // All three: a full day (Neşter III).
        journeyDone: true,
      ),
    ),
  ),
};
