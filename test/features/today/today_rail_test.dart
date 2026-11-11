// Bugün 1.2: the day is one path on one card (warm-up → question → opening
// together), the encore a quiet row under it, the opened answers on Today
// itself, a topic on every round before it opens, no checkmark or arrow feel
// on the rows, a light tick only when a step completes in front of you.
import 'package:atcha/design/design.dart';
import 'package:atcha/features/monthly_review/presentation/review_entry.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_flow.dart';
import 'package:atcha/features/today/presentation/widgets/today_loop.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
import 'package:atcha/features/today/presentation/widgets/today_rail.dart';
import 'package:atcha/features/today/presentation/widgets/today_rows.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';
import 'today_menu_test.dart' show journey, rounds, topic;

TodayPayload _day(TodayPayload payload, Map<String, Object?> rounds) {
  final json = payload.toJson();
  final today = (json['today'] as Map).cast<String, Object?>();
  today['rounds'] = rounds;
  return TodayPayload.fromJson({...json, 'today': today});
}

/// The nodes of the rows, top to bottom.
List<RailState> _rail(WidgetTester tester) => [
  for (final c in tester.widgetList<TodayRailCell>(find.byType(TodayRailCell)))
    c.state,
];

/// The steps of the day's path on the card, in order.
List<RailState> _path(WidgetTester tester) => [
  for (final s
      in tester.widget<TodayFlowCard>(find.byType(TodayFlowCard)).steps)
    s.state,
];

Future<RitualEnv> _env(TodayPayload payload) async {
  final env = RitualEnv(today: FakeTodayRepository(payload: payload));
  await env.init();
  return env;
}

TodayPayload _questionDone({bool partner = false}) => Fixtures.todayPayload(
  item: Fixtures.itemJson(status: Fixtures.status(my: true, partner: partner)),
  answers: [Fixtures.myTextAnswerJson()],
);

void main() {
  group('rail states', () {
    const o = TodayStep.open;
    const m = TodayStep.mine;
    const b = TodayStep.both;

    test('the first open step is current, the rest wait', () {
      expect(todayRailStates([o, o, o]), [
        RailState.current,
        RailState.upcoming,
        RailState.upcoming,
      ]);
    });

    test('your part alone is half, the next open step is current', () {
      expect(todayRailStates([m, o, o]), [
        RailState.mine,
        RailState.current,
        RailState.upcoming,
      ]);
      expect(todayRailStates([b, m, o]), [
        RailState.both,
        RailState.mine,
        RailState.current,
      ]);
    });

    test('nothing is current once your parts are all done', () {
      expect(todayRailStates([m, m, b]), [
        RailState.mine,
        RailState.mine,
        RailState.both,
      ]);
      expect(todayRailStates([b, b, b]), everyElement(RailState.both));
    });

    test('the line runs out of your dot at once and reaches the next only '
        'when you are both done', () {
      expect(RailState.upcoming.lineBelow, 0);
      expect(RailState.current.lineBelow, 0);
      expect(RailState.mine.lineBelow, 1);
      expect(RailState.mine.lineAbove, 0);
      expect(RailState.both.lineBelow, 1);
      expect(RailState.both.lineAbove, 1);
    });

    test('a locked step never takes the current dot', () {
      expect(todayRailStates([o, o, o], locked: {0}), [
        RailState.upcoming,
        RailState.current,
        RailState.upcoming,
      ]);
    });
  });

  group('the day\'s path', () {
    testWidgets('a fresh day: one card on one topic, the warm-up first, the '
        'journey step under it', (tester) async {
      final raw = _day(Fixtures.todayPayload(), rounds()).toJson();
      (raw['today']! as Map)['journey'] = journey();
      (raw['today']! as Map)['topic'] = topic();
      final env = await _env(TodayPayload.fromJson(raw));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(_path(tester), [
        RailState.current,
        RailState.upcoming,
        RailState.upcoming,
      ]);
      expect(find.byKey(const ValueKey('today-flow-cta')), findsOne);
      expect(find.text('Isınmayla başla'), findsOne);
      final card = tester.getTopLeft(find.byKey(const ValueKey('today-flow')));
      final step = tester.getTopLeft(
        find.byKey(const ValueKey('today-journey')),
      );
      expect(card.dy, lessThan(step.dy));
      expect(find.text('İlk buluşmanın bir ayrıntısı'), findsOne);
      expect(find.text('Bugünün konusu: Anılar'), findsOne);
      // No task language, and nothing on the page is owed.
      expect(find.textContaining('GÖREV'), findsNothing);
      expect(find.textContaining('kaçır'), findsNothing);
      // Tonight's idea is off Today.
      expect(find.byKey(const ValueKey('today-together')), findsNothing);
    });

    testWidgets('the path\'s third step is the journey step', (tester) async {
      final raw = _day(Fixtures.todayPayload(), rounds()).toJson();
      (raw['today']! as Map)['journey'] = journey();
      final env = await _env(TodayPayload.fromJson(raw));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      final card = tester.widget<TodayFlowCard>(find.byType(TodayFlowCard));
      expect(card.steps.map((s) => s.kind), [
        TodayFlowKind.warmup,
        TodayFlowKind.question,
        TodayFlowKind.journey,
      ]);
      expect(card.meta, '3 adım · acele yok');
      expect(card.steps.last.status, '3 dk · tek soru');
      expect(find.text('Adıma geç'), findsOne);
    });

    testWidgets('my whole part is done: the sealed envelope, no button', (
      tester,
    ) async {
      final env = await _env(_day(_questionDone(), rounds(quizMine: 5)));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(_path(tester), [RailState.mine, RailState.mine]);
      expect(find.byKey(const ValueKey('today-flow-cta')), findsNothing);
      expect(find.byKey(const ValueKey('today-flow-sealed')), findsOne);
      // The step says plainly who it waits on.
      expect(find.textContaining('Hilal bekleniyor'), findsWidgets);
    });

    testWidgets('the whole day: both answers on Today, rows full, tomorrow', (
      tester,
    ) async {
      final finished = rounds();
      for (final slot in ['quiz', 'game']) {
        (finished[slot]! as Map<String, Object?>)
          ..['my_answered'] = 5
          ..['partner_answered'] = 5
          ..['revealed'] = 5;
      }
      final env = await _env(
        _day(
          Fixtures.todayPayload(
            item: Fixtures.itemJson(
              status: Fixtures.status(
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
          finished,
        ),
      );
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('today-reveal')), findsOne);
      expect(find.byKey(const ValueKey('today-flow')), findsNothing);
      expect(find.text('Bugün tam gün'), findsOne);
      expect(_rail(tester), everyElement(RailState.both));
      expect(find.byKey(const ValueKey('today-tomorrow')), findsOne);
      expect(find.byType(MonthlyReviewTodayLine), findsOne);
    });

    testWidgets('no arrows and no ticks as completion marks on the rows', (
      tester,
    ) async {
      final env = await _env(_day(_questionDone(), rounds(quizMine: 5)));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byIcon(AtchaIcons.forward), findsNothing);
      expect(find.byIcon(AtchaIcons.successFill), findsNothing);
      expect(
        find.descendant(
          of: find.byType(TodayRows),
          matching: find.byWidgetPredicate(
            (w) =>
                w is AtIcon &&
                (w.name == AtIcons.check || w.name == AtIcons.chevR),
          ),
        ),
        findsNothing,
      );
      expect(find.textContaining('ahmin'), findsNothing);
    });
  });

  group('free plan', () {
    testWidgets('everything on Today is open; nothing asks for Atcha+', (
      tester,
    ) async {
      final raw = Fixtures.todayPayload().toJson();
      final payload = TodayPayload.fromJson({
        ...raw,
        'today': {
          ...(raw['today'] as Map),
          'rounds': rounds(),
          'journey': journey(),
          'access': const {
            'state': 'free',
            'order': ['quiz', 'question', 'game'],
            'free_slot': 'question',
            'free_slots': ['quiz', 'question', 'journey'],
            'locked': <String>[],
          },
        },
      });
      final env = await _env(payload);
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(_path(tester).first, RailState.current);
      expect(find.text('Isınmayla başla'), findsOne);
      expect(find.text('Adıma geç'), findsOne);
      expect(find.textContaining('Atcha+ ile açılır'), findsNothing);
    });
  });

  group('topic labels', () {
    testWidgets('the warm-up says its topic before it opens', (tester) async {
      final env = await _env(_day(Fixtures.todayPayload(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      // The fixture's topic is Anılar; the family names are the titles.
      // Below a Pro Max the path is one line with the next step's words.
      expect(find.textContaining('Anılar · 4 kart'), findsOne);
      expect(find.text('Hızlı Tur · Anılar · 4 kart'), findsOneWidget);
      // The day's game is not on Today any more.
      expect(find.text('Bu mu, o mu?'), findsNothing);
    });

    testWidgets('a title that already says the topic is not labelled twice', (
      tester,
    ) async {
      final r = rounds();
      (r['quiz']! as Map<String, Object?>)['title'] = {'tr': 'Anılar turu'};
      final env = await _env(_day(Fixtures.todayPayload(), r));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Anılar turu · 4 kart'), findsOne);
    });

    testWidgets('the first prompt of a round is never shown', (tester) async {
      final r = rounds();
      (r['game']! as Map<String, Object?>)['first_prompt'] = {
        'tr': 'Hangi ilk öpücük daha tatlıydı?',
      };
      final env = await _env(_day(Fixtures.todayPayload(), r));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('ilk öpücük'), findsNothing);
    });
  });

  group('the week', () {
    testWidgets('a felt dot for each day you both took part; no number', (
      tester,
    ) async {
      final raw = _day(Fixtures.todayPayload(), rounds()).toJson();
      final today = (raw['today']! as Map).cast<String, Object?>();
      today['week'] = const {
        'start': '2026-09-28',
        'days': [true, false, true, false, false, false, false],
      };
      final env = await _env(TodayPayload.fromJson({...raw, 'today': today}));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      final strip = tester.widget<TodayWeekStrip>(find.byType(TodayWeekStrip));
      expect(strip.days, [true, false, true, false, false, false, false]);
      expect(strip.todayIndex, 3, reason: 'the fixtures\' day is a Thursday');
      expect(strip.semanticLabel, contains('Pazartesi, Çarşamba'));
      // The day says what it is about, never a count.
      expect(find.text('Bugün takdir günü.'), findsOne);
      expect(find.textContaining('gün üst üste'), findsNothing);
    });

    testWidgets('an older server without the week: no strip', (tester) async {
      final env = await _env(_day(Fixtures.todayPayload(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TodayWeekStrip), findsNothing);
    });

    test('the payload reads the week and the open slots of the free plan', () {
      final w = TodayWeek.fromJson(const {
        'start': '2026-11-09',
        'days': [true, false, false, false, false, false, false],
      });
      expect(w.start, DateTime(2026, 11, 9));
      expect(w.days.first, isTrue);
      final a = TodayAccess.fromJson(const {
        'state': 'free',
        'free_slots': ['quiz', 'question'],
        'locked': ['game'],
      });
      expect(a.freeSlots, {'quiz', 'question'});
      expect(a.locked, {'game'});
    });
  });

  group('the journey step', () {
    TodayPayload withJourney(Map<String, Object?> j, {bool revealed = false}) {
      final raw = _day(
        revealed
            ? Fixtures.todayPayload(
                item: Fixtures.itemJson(
                  status: Fixtures.status(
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
              )
            : Fixtures.todayPayload(),
        () {
          final r = rounds(quizMine: 5);
          (r['quiz']! as Map<String, Object?>)
            ..['partner_answered'] = 5
            ..['revealed'] = 5;
          return r;
        }(),
      ).toJson();
      (raw['today']! as Map)['journey'] = j;
      return TodayPayload.fromJson(raw);
    }

    testWidgets('your part sealed, then ready, then opened', (tester) async {
      final env = await _env(withJourney(journey(mine: 1)));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('today-journey-status')))
            .data,
        'Senin cevabın mühürlendi · Hilal bekleniyor',
      );
      expect(find.byKey(const ValueKey('today-journey-cta')), findsNothing);
    });

    testWidgets('all three done: a full day', (tester) async {
      final env = await _env(
        withJourney(journey(mine: 1, partner: 1, revealed: 1), revealed: true),
      );
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Birlikte açtınız'), findsOne);
      expect(find.textContaining('tam gün', findRichText: true), findsWidgets);
    });

    test('the payload reads the step and the topic', () {
      final raw = _day(Fixtures.todayPayload(), rounds()).toJson();
      (raw['today']! as Map)['journey'] = journey(mine: 1, partner: 1);
      (raw['today']! as Map)['topic'] = topic();
      final p = TodayPayload.fromJson(raw);
      expect(p.journey!.title.resolve('tr'), 'İlk buluşmanın bir ayrıntısı');
      expect(p.journey!.bothDone, isTrue);
      expect(p.journey!.opened, isFalse);
      expect(p.topic!.title.resolve('tr'), 'Anılar');
      expect(p.topic!.game, 'hizli_tur');
    });
  });
}
