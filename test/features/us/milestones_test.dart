import 'package:atcha/features/us/domain/milestones.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_us_repository.dart';

List<TimelineEntry> _entries(List<Map<String, Object?>> rows) {
  final parsed = parseTimelinePage(rows)..sort((a, b) => b.at.compareTo(a.at));
  return parsed;
}

Iterable<(MilestoneKind, int, DateTime)> _summary(List<Milestone> ms) =>
    ms.map((m) => (m.kind, m.value, m.date));

void main() {
  final today = DateTime(2026, 10, 24, 10, 30);

  group('coupleClock', () {
    test('the start date is day 1', () {
      final clock = coupleClock(
        today: DateTime(2026, 10, 24),
        relationshipStart: DateTime(2026, 10, 24),
      );
      expect(clock.dayNumber, 1);
      expect(clock.origin, DateTime.utc(2026, 10, 24));
    });

    test('counts days from the relationship start', () {
      final clock = coupleClock(
        today: today,
        relationshipStart: DateTime(2023, 11, 12),
        connectedAt: DateTime(2025, 4, 19),
      );
      expect(clock.dayNumber, 1078);
    });

    test('falls back to the connection date without a start date', () {
      final clock = coupleClock(
        today: today,
        connectedAt: DateTime(2026, 9, 2),
      );
      expect(clock.dayNumber, 53);
    });

    test('ignores a start date in the future', () {
      final clock = coupleClock(
        today: today,
        relationshipStart: DateTime(2027),
        connectedAt: DateTime(2026, 10, 20),
      );
      expect(clock.dayNumber, 5);
      expect(clock.origin, DateTime.utc(2026, 10, 20));
    });

    test('has nothing to count without either date', () {
      final clock = coupleClock(today: today);
      expect(clock.dayNumber, isNull);
      expect(clock.next, isNull);
    });

    test('next is the nearest day milestone', () {
      final clock = coupleClock(
        today: today,
        connectedAt: DateTime(2026, 9, 2),
      );
      expect(clock.next!.kind, MilestoneKind.dayCount);
      expect(clock.next!.value, 100);
      expect(clock.next!.date, DateTime.utc(2026, 12, 10));
      expect(clock.daysUntilNext, 47);
    });

    test('next is the anniversary when it comes first', () {
      final clock = coupleClock(
        today: today,
        relationshipStart: DateTime(2023, 11, 12),
      );
      expect(clock.next!.kind, MilestoneKind.anniversary);
      expect(clock.next!.value, 3);
      expect(clock.daysUntilNext, 19);
    });

    test('a milestone today is past, not next', () {
      // Day 100 is today: the horizon moves on (the first anniversary,
      // 2 Sep 2027, comes before day 500).
      final clock = coupleClock(
        today: DateTime(2026, 12, 10),
        connectedAt: DateTime(2026, 9, 2),
      );
      expect(clock.dayNumber, 100);
      expect(clock.next!.kind, MilestoneKind.anniversary);
      expect(clock.next!.date, DateTime.utc(2027, 9, 2));
    });

    test('after day 1000, every thousand days', () {
      final clock = coupleClock(
        today: DateTime(2026, 10, 24),
        relationshipStart: DateTime(2023),
      );
      expect(clock.dayNumber, 1393);
      // Day 2000 is in 2028; the 4th anniversary (1 Jan 2027) comes first.
      expect(clock.next!.kind, MilestoneKind.anniversary);
      expect(clock.next!.value, 4);
      final later = coupleClock(
        today: DateTime(2028, 6),
        relationshipStart: DateTime(2023),
      );
      expect(later.next!.kind, MilestoneKind.dayCount);
      expect(later.next!.value, 2000);
    });

    test('a 29 February start celebrates on 28 February', () {
      final clock = coupleClock(
        today: DateTime(2027, 2),
        relationshipStart: DateTime(2024, 2, 29),
      );
      expect(clock.next!.kind, MilestoneKind.anniversary);
      expect(clock.next!.date, DateTime.utc(2027, 2, 28));
    });
  });

  group('pastMilestones: dates', () {
    test('lists days, anniversaries, start and connection, newest first', () {
      final ms = pastMilestones(
        today: today,
        relationshipStart: DateTime(2023, 11, 12),
        connectedAt: DateTime(2025, 4, 19),
      );
      expect(_summary(ms), [
        (MilestoneKind.dayCount, 1000, DateTime.utc(2026, 8, 7)),
        (MilestoneKind.anniversary, 2, DateTime.utc(2025, 11, 12)),
        (MilestoneKind.connected, 525, DateTime.utc(2025, 4, 19)),
        (MilestoneKind.dayCount, 500, DateTime.utc(2025, 3, 25)),
        (MilestoneKind.anniversary, 1, DateTime.utc(2024, 11, 12)),
        (MilestoneKind.dayCount, 100, DateTime.utc(2024, 2, 19)),
        (MilestoneKind.storyStart, 1, DateTime.utc(2023, 11, 12)),
      ]);
    });

    test('includes a milestone that falls today', () {
      final ms = pastMilestones(
        today: DateTime(2026, 11, 12),
        relationshipStart: DateTime(2023, 11, 12),
      );
      expect(ms.first.kind, MilestoneKind.anniversary);
      expect(ms.first.value, 3);
    });

    test('connecting on the start day is one milestone, not two', () {
      final ms = pastMilestones(
        today: today,
        relationshipStart: DateTime(2026, 10, 24),
        connectedAt: DateTime(2026, 10, 24),
      );
      expect(_summary(ms), [
        (MilestoneKind.storyStart, 1, DateTime.utc(2026, 10, 24)),
      ]);
    });

    test('without a start date the connection is day 1', () {
      final ms = pastMilestones(
        today: today,
        connectedAt: DateTime(2026, 10, 24),
      );
      expect(_summary(ms), [
        (MilestoneKind.connected, 1, DateTime.utc(2026, 10, 24)),
      ]);
    });

    test('a connection before the start date has no day number', () {
      final ms = pastMilestones(
        today: today,
        relationshipStart: DateTime(2026, 10),
        connectedAt: DateTime(2026, 9),
      );
      final connected = ms.firstWhere((m) => m.kind == MilestoneKind.connected);
      expect(connected.value, 0);
    });

    test('leap-day start: anniversaries on 28 February in common years', () {
      final ms = pastMilestones(
        today: DateTime(2029, 3),
        relationshipStart: DateTime(2024, 2, 29),
      );
      final years = [
        for (final m in ms)
          if (m.kind == MilestoneKind.anniversary) m.date,
      ];
      expect(years, [
        DateTime.utc(2029, 2, 28),
        DateTime.utc(2028, 2, 29),
        DateTime.utc(2027, 2, 28),
        DateTime.utc(2026, 2, 28),
        DateTime.utc(2025, 2, 28),
      ]);
    });

    test('nothing without dates or entries', () {
      expect(pastMilestones(today: today), isEmpty);
    });
  });

  group('pastMilestones: answered together', () {
    // Twelve daily answers, one a day from 1 Oct, and an 8-question game on
    // 6 Oct: 20 questions.
    final rows = [
      for (var i = 0; i < 12; i++)
        UsFixtures.answer('q$i', DateTime(2026, 10, 1 + i), prompt: 'P$i'),
      UsFixtures.game('g', DateTime(2026, 10, 6), total: 8),
    ];
    final entries = _entries(rows);

    test('with the whole history, counts from the first entry', () {
      final ms = pastMilestones(today: today, entries: entries);
      final counts = [
        for (final m in ms)
          if (m.kind == MilestoneKind.answersTogether) (m.value, m.date),
      ];
      // 1–5 Oct: 5 answers. The 8-question game on 6 Oct (12:00, before
      // that day's answer) takes the count from 5 to 13: it crosses 10.
      expect(counts, [(10, DateTime.utc(2026, 10, 6))]);
    });

    test('first answer is quoted once the whole history is loaded', () {
      final ms = pastMilestones(today: today, entries: entries);
      final first = ms.singleWhere((m) => m.kind == MilestoneKind.firstAnswer);
      expect(first.date, DateTime.utc(2026, 10));
      expect(first.quote!.resolve('tr'), 'P0');
      expect(first.itemId, 'q0');
    });

    test('before the end, counts back from the all-time total', () {
      // Only the newest 6 answers are loaded; the server says 30 in total.
      final newest = entries.take(6).toList();
      final ms = pastMilestones(
        today: today,
        entries: newest,
        complete: false,
        answeredTogetherTotal: 30,
      );
      final counts = [
        for (final m in ms)
          if (m.kind == MilestoneKind.answersTogether) (m.value, m.date),
      ];
      // 12 Oct = 30th, 11 Oct = 29th … 7 Oct = 25th.
      expect(counts, [(25, DateTime.utc(2026, 10, 7))]);
      expect(ms.where((m) => m.kind == MilestoneKind.firstAnswer), isEmpty);
    });

    test('before the end, without a total, places no counts', () {
      final ms = pastMilestones(
        today: today,
        entries: entries.take(6).toList(),
        complete: false,
      );
      expect(ms.where((m) => m.kind == MilestoneKind.answersTogether), isEmpty);
    });

    test('a total lower than what is loaded is not trusted', () {
      final ms = pastMilestones(
        today: today,
        entries: entries,
        complete: false,
        answeredTogetherTotal: 3,
      );
      final counts = [
        for (final m in ms)
          if (m.kind == MilestoneKind.answersTogether) m.value,
      ];
      expect(counts, [10]);
    });

    test('memories do not count as questions', () {
      final ms = pastMilestones(
        today: today,
        entries: _entries([
          for (var i = 0; i < 10; i++)
            UsFixtures.memory('m$i', DateTime(2026, 10, 1 + i), title: 'M'),
        ]),
      );
      expect(ms.where((m) => m.kind == MilestoneKind.answersTogether), isEmpty);
    });
  });

  group('pastMilestones: placement window', () {
    test('until the end is loaded, only milestones newer than the oldest '
        'loaded day show', () {
      final entries = _entries([
        UsFixtures.answer('a', DateTime(2026, 10, 20)),
        UsFixtures.answer('b', DateTime(2026, 8)),
      ]);
      final ms = pastMilestones(
        today: today,
        relationshipStart: DateTime(2023, 11, 12),
        entries: entries,
        complete: false,
      );
      expect(_summary(ms), [
        (MilestoneKind.dayCount, 1000, DateTime.utc(2026, 8, 7)),
      ]);
    });

    test('"a year ago today" always shows, at today', () {
      final yearAgo =
          parseTimelinePage([
                UsFixtures.answer(
                  'old',
                  DateTime(2025, 10, 24),
                  prompt: 'Eski soru',
                ),
              ]).single
              as AnswerEntry;
      final ms = pastMilestones(
        today: today,
        entries: _entries([UsFixtures.answer('a', DateTime(2026, 10, 20))]),
        complete: false,
        onThisDay: yearAgo,
      );
      expect(ms.single.kind, MilestoneKind.onThisDay);
      expect(ms.single.date, DateTime.utc(2026, 10, 24));
      expect(ms.single.value, 1);
      expect(ms.single.quote!.resolve('tr'), 'Eski soru');
      expect(ms.single.quoteDay, DateTime.utc(2025, 10, 24));
      expect(ms.single.itemId, 'old');
    });
  });

  group('on this day', () {
    test('cursor is two days past the date a year ago', () {
      expect(onThisDayCursor(today), DateTime.utc(2025, 10, 26));
      expect(onThisDayCursor(DateTime(2028, 2, 29)), DateTime.utc(2027, 3, 2));
    });

    test('finds the answer from exactly a year ago', () {
      final page = parseTimelinePage([
        UsFixtures.answer('d', DateTime(2025, 10, 25)),
        UsFixtures.answer('c', DateTime(2025, 10, 24)),
        UsFixtures.answer('b', DateTime(2025, 10, 23)),
      ]);
      expect(findOnThisDay(page, today)!.id, 'c');
    });

    test('nothing when that day had no answer', () {
      final page = parseTimelinePage([
        UsFixtures.answer('b', DateTime(2025, 10, 23)),
        UsFixtures.game('g', DateTime(2025, 10, 24)),
      ]);
      expect(findOnThisDay(page, today), isNull);
    });

    test('two years ago is not "a year ago"', () {
      final page = parseTimelinePage([
        UsFixtures.answer('b', DateTime(2024, 10, 24)),
      ]);
      expect(findOnThisDay(page, today), isNull);
    });

    test('a 29 February answer returns on 28 February, an exact date wins', () {
      final leap = parseTimelinePage([
        UsFixtures.answer('leap', DateTime(2028, 2, 29)),
      ]);
      expect(findOnThisDay(leap, DateTime(2029, 2, 28))!.id, 'leap');
      final both = parseTimelinePage([
        UsFixtures.answer('leap', DateTime(2028, 2, 29)),
        UsFixtures.answer('exact', DateTime(2028, 2, 28)),
      ]);
      expect(findOnThisDay(both, DateTime(2029, 2, 28))!.id, 'exact');
    });
  });
}
