// Bugün 1.1: the day's steps on one accumulating rail (the open step is the
// card, the others are rows with a node at their trailing edge), a topic on
// every round before it opens, no checkmark or arrow feel, a light tick only
// when a step completes in front of you.
import 'package:atcha/design/design.dart';
import 'package:atcha/features/monthly_review/presentation/review_entry.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_controller.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_loop.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
import 'package:atcha/features/today/presentation/widgets/today_rail.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';
import 'today_menu_test.dart' show rounds;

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

  group('the day on the rail', () {
    testWidgets('a fresh day: the question is the card, the line is empty', (
      tester,
    ) async {
      final env = await _env(_day(Fixtures.todayPayload(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(_rail(tester), [RailState.upcoming, RailState.upcoming]);
      // The day keeps its order on the rail: question, quiz, game.
      final y = [
        for (final k in ['focus-question', 'row-quiz', 'row-game'])
          tester.getTopLeft(find.byKey(ValueKey('today-$k'))).dy,
      ];
      expect(y, [...y]..sort());
    });

    testWidgets('my part of the question is done: the line starts to fill', (
      tester,
    ) async {
      final env = await _env(_day(_questionDone(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      // The question's node is half full; the game waits.
      expect(_rail(tester), [RailState.mine, RailState.upcoming]);
      // The quiz is the open card now; the question is a quiet row.
      expect(find.byKey(const ValueKey('today-focus-quiz')), findsOne);
      expect(find.byKey(const ValueKey('today-row-question')), findsOne);
    });

    testWidgets('the whole day: a full line under the closure', (tester) async {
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
      expect(_rail(tester), everyElement(RailState.both));
      expect(find.byKey(const ValueKey('today-closure')), findsOne);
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
        find.byWidgetPredicate(
          (w) =>
              w is AtIcon &&
              (w.name == AtIcons.check || w.name == AtIcons.chevR),
        ),
        findsNothing,
      );
      expect(find.textContaining('ahmin'), findsNothing);
    });

    testWidgets('a waiting row says it plainly, with no button of its own', (
      tester,
    ) async {
      final env = await _env(_day(_questionDone(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      // The question waits on Hilal: a row, never the card with an action.
      expect(find.byKey(const ValueKey('today-focus-question')), findsNothing);
      expect(
        find.byKey(const ValueKey('today-focus-cta-question')),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-row-question')),
          matching: find.text('Hilal bekleniyor'),
        ),
        findsOneWidget,
      );
    });
  });

  group('free plan', () {
    testWidgets('the open one leads the rail, what is closed follows it', (
      tester,
    ) async {
      final raw = Fixtures.todayPayload().toJson();
      final payload = TodayPayload.fromJson({
        ...raw,
        'today': {
          ...(raw['today'] as Map),
          'rounds': rounds(),
          'access': const {
            'state': 'free',
            'order': ['game', 'question', 'quiz'],
            'free_slot': 'game',
            'locked': ['question', 'quiz'],
          },
        },
      });
      final env = await _env(payload);
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(_rail(tester), [RailState.upcoming, RailState.upcoming]);
      final y = [
        for (final k in ['focus-game', 'row-question', 'row-quiz'])
          tester.getTopLeft(find.byKey(ValueKey('today-$k'))).dy,
      ];
      expect(y, [...y]..sort());
      // A closed round still says its topic, and why it is closed.
      final quiz = find.byKey(const ValueKey('today-row-quiz'));
      expect(
        find.descendant(of: quiz, matching: find.textContaining('Romantik')),
        findsOne,
      );
      expect(find.textContaining('Atcha+ ile açılır'), findsNWidgets(2));
    });
  });

  group('topic labels', () {
    testWidgets('both rounds say their topic before they open', (tester) async {
      final env = await _env(_day(Fixtures.todayPayload(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      // The fixture's topic is Romantik; the family names are the titles.
      expect(find.text('Romantik · 5 soru'), findsNWidgets(2));
      expect(find.text('Birbirimizi tanıyalım'), findsOneWidget);
      expect(find.text('Bu mu, o mu?'), findsOneWidget);
      // Never the question itself, and the effort in a fixed slot.
      expect(find.textContaining('5 soru'), findsNWidgets(2));
    });

    testWidgets('the focus card carries the topic too', (tester) async {
      final env = await _env(
        _day(Fixtures.todayPayload(), rounds(gamePartner: 3)),
      );
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      final focus = find.byKey(const ValueKey('today-focus-game'));
      expect(focus, findsOne);
      expect(
        find.descendant(of: focus, matching: find.textContaining('Romantik')),
        findsOne,
      );
    });

    testWidgets('a title that already says the topic is not labelled twice', (
      tester,
    ) async {
      final r = rounds();
      (r['quiz']! as Map<String, Object?>)['title'] = {'tr': 'Romantik tur'};
      final env = await _env(_day(Fixtures.todayPayload(), r));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      final quiz = find.byKey(const ValueKey('today-row-quiz'));
      expect(
        find.descendant(of: quiz, matching: find.text('5 soru')),
        findsOne,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-row-game')),
          matching: find.text('Romantik · 5 soru'),
        ),
        findsOne,
      );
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

  group('haptics', () {
    testWidgets('one light tick when a step completes in front of you', (
      tester,
    ) async {
      var light = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate' &&
              call.arguments == 'HapticFeedbackType.lightImpact') {
            light++;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final env = await _env(_day(Fixtures.todayPayload(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(light, 0, reason: 'the first read is silent');

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TodayScreen)),
      );
      await container.read(todayControllerProvider.notifier).refresh();
      await tester.pump(const Duration(seconds: 1));
      expect(light, 0, reason: 'a refresh that changes nothing is silent');

      env.today.payload = _day(_questionDone(), rounds());
      await container.read(todayControllerProvider.notifier).refresh();
      await tester.pump(const Duration(seconds: 1));
      expect(light, 1, reason: 'my part of the question is done');
      expect(_rail(tester).first, RailState.mine);
    });
  });
}
