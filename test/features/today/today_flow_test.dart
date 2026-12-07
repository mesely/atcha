// Bugün 1.3: the day is one card on one topic: a warm-up game, then the day's
// question (opened inside the card), the journey step at the card's foot as
// something to talk about. No counts, no durations, no "acele yok".
import 'package:atcha/design/design.dart';
import 'package:atcha/features/monthly_review/presentation/review_entry.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_flow.dart';
import 'package:atcha/features/today/presentation/widgets/today_loop.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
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

Map<String, Object?> _openItem() => Fixtures.itemJson(
  status: Fixtures.status(
    my: true,
    partner: true,
    revealed: true,
    myOpened: true,
    partnerOpened: true,
  ),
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
  });

  group('the day\'s card', () {
    testWidgets('a fresh day: the warm-up game first, the question, the '
        'journey at the foot of the same card', (tester) async {
      final raw = _day(Fixtures.todayPayload(), rounds()).toJson();
      (raw['today']! as Map)['journey'] = journey();
      (raw['today']! as Map)['topic'] = topic();
      final env = await _env(TodayPayload.fromJson(raw));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      final card = tester.widget<TodayFlowCard>(find.byType(TodayFlowCard));
      expect(card.steps.map((s) => s.kind), [
        TodayFlowKind.warmup,
        TodayFlowKind.question,
      ]);
      expect(_path(tester), [RailState.current, RailState.upcoming]);
      // The warm-up is a game, by its name.
      expect(find.text('Isınma · Hızlı Tur'), findsOne);
      expect(find.text('Isınmayla başla'), findsOne);
      // The question is what comes after the warm-up, and says so.
      expect(find.text('Isınmadan sonra'), findsOne);
      // The journey step is inside the card, a way into its guide session.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-flow')),
          matching: find.byKey(const ValueKey('today-journey')),
        ),
        findsOne,
      );
      expect(find.text('İlk buluşmanın bir ayrıntısı'), findsOne);
      expect(find.text('Birlikte yap'), findsOne);
      // What the day is about, in its own words, on one line.
      expect(find.text('Birlikte biriktirdiklerimiz'), findsOne);
      expect(
        find.bySemanticsLabel('Bugünün konusu: Birlikte biriktirdiklerimiz'),
        findsOne,
      );
      expect(find.textContaining('Bugünün konusu'), findsNothing);
      // No counts, durations or reassurance.
      for (final s in ['adım', 'acele', 'kart', ' dk', 'mühür', 'bekleniyor']) {
        expect(find.textContaining(s), findsNothing, reason: s);
      }
    });

    testWidgets('my whole part is done: no button, no waiting line', (
      tester,
    ) async {
      final env = await _env(_day(_questionDone(), rounds(quizMine: 5)));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(_path(tester), [RailState.mine, RailState.mine]);
      expect(find.byKey(const ValueKey('today-flow-cta')), findsNothing);
      expect(find.byKey(const ValueKey('today-flow-status')), findsNothing);
    });

    testWidgets('the question in, the warm-up not: the warm-up is the action', (
      tester,
    ) async {
      final env = await _env(_day(_questionDone(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Isınmayı bitir'), findsOne);
    });

    testWidgets('the whole day: both answers inside the card, a full day', (
      tester,
    ) async {
      final finished = rounds();
      for (final slot in ['quiz', 'game']) {
        (finished[slot]! as Map<String, Object?>)
          ..['my_answered'] = 5
          ..['partner_answered'] = 5
          ..['revealed'] = 5;
      }
      final raw = _day(
        Fixtures.todayPayload(
          item: _openItem(),
          answers: [
            Fixtures.myTextAnswerJson(),
            Fixtures.partnerTextAnswerJson(),
          ],
        ),
        finished,
      ).toJson();
      // The journey step left untouched: the day is full all the same.
      (raw['today']! as Map)['journey'] = journey();
      final env = await _env(TodayPayload.fromJson(raw));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-flow')),
          matching: find.byKey(const ValueKey('today-reveal')),
        ),
        findsOne,
      );
      expect(_path(tester), everyElement(RailState.both));
      expect(find.text('Bugün ikiniz de anlattınız.'), findsOne);
      expect(find.byKey(const ValueKey('today-flow-cta')), findsNothing);
      expect(find.byKey(const ValueKey('today-tomorrow')), findsOne);
      expect(find.byType(MonthlyReviewTodayLine), findsOne);
    });
  });

  group('the week', () {
    testWidgets('a felt dot for each day you both took part', (tester) async {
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
    });

    testWidgets('an older server without the week: no strip', (tester) async {
      final env = await _env(_day(Fixtures.todayPayload(), rounds()));
      await pumpScreen(tester, env.scope(const TodayScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TodayWeekStrip), findsNothing);
    });

    test('the payload reads the week', () {
      final w = TodayWeek.fromJson(const {
        'start': '2026-11-09',
        'days': [true, false, false, false, false, false, false],
      });
      expect(w.start, DateTime(2026, 11, 9));
      expect(w.days.first, isTrue);
    });

    test('the payload reads the journey step and the topic', () {
      final raw = _day(Fixtures.todayPayload(), rounds()).toJson();
      (raw['today']! as Map)['journey'] = journey(mine: 1, partner: 1);
      (raw['today']! as Map)['topic'] = topic();
      final p = TodayPayload.fromJson(raw);
      expect(p.journey!.title.resolve('tr'), 'İlk buluşmanın bir ayrıntısı');
      expect(p.topic!.title.resolve('tr'), 'Anılar');
      expect(p.topic!.describe('tr'), 'Birlikte biriktirdiklerimiz');
      expect(p.topic!.game, 'hizli_tur');
    });
  });

  test('a folded answer is cut between words', () {
    const text =
        'Geçen kış elektrikler kesildiğinde mum ışığında makarna '
        'yaptığımız akşam.';
    InlineSpan span(String t) =>
        TextSpan(text: t, style: const TextStyle(fontSize: 14));
    expect(wordClip('Kısa.', span, maxWidth: 300, maxLines: 1), 'Kısa.');
    final cut = wordClip(text, span, maxWidth: 160, maxLines: 1);
    expect(cut, endsWith('…'));
    final kept = cut.substring(0, cut.length - 1).split(' ');
    expect(text.split(' ').take(kept.length).toList(), kept);
  });
}
