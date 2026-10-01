import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/us/domain/insight_facts.dart';
import 'package:atcha/features/us/domain/milestones.dart';
import 'package:atcha/features/us/domain/month_insights.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';
import 'package:atcha/features/us/domain/timeline_rows.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_us_repository.dart';

void main() {
  group('MonthInsights', () {
    test('parses the RPC payload', () {
      final i = MonthInsights.fromJson(UsFixtures.insights());
      expect(i.month, DateTime.utc(2026, 10));
      expect(i.answeredTogether, 21);
      expect(i.topPack, 'gelecek');
      expect((i.sameChoice, i.sameChoiceTotal), (7, 10));
      expect(i.predictionSurprises, 4);
      expect(i.totals.answeredTogether, 512);
    });

    test('tolerates missing objects', () {
      final i = MonthInsights.fromJson(const {'month': '2026-10-01'});
      expect(i.answeredTogether, 0);
      expect(i.sameChoiceTotal, 0);
      expect(i.totals.answeredTogether, 0);
    });
  });

  group('insightFacts', () {
    const packs = {'gelecek': LocalizedTextFixture.gelecek};

    test('describes the month in reading order, at most four', () {
      final facts = insightFacts(
        MonthInsights.fromJson(UsFixtures.insights()),
        packTitles: packs,
      );
      expect(facts, const [
        AnsweredTogetherFact(21),
        TopPackFact(LocalizedTextFixture.gelecek),
        SameChoiceFact(7, 10),
        MemoriesAddedFact(1),
      ]);
    });

    test('skips zeros', () {
      final facts = insightFacts(
        MonthInsights.fromJson(
          UsFixtures.insights(
            answered: 0,
            topPack: null,
            sameTotal: 0,
            same: 0,
            memories: 0,
          ),
        ),
      );
      expect(facts, const [GamesCompletedFact(3), DiscoveriesFact(4)]);
    });

    test('an empty month says nothing', () {
      expect(
        insightFacts(MonthInsights.fromJson(UsFixtures.emptyInsights())),
        isEmpty,
      );
    });

    test('never names the daily pool or an unknown pack', () {
      for (final pack in [dailyPoolPackId, 'unknown']) {
        final facts = insightFacts(
          MonthInsights.fromJson(UsFixtures.insights(topPack: pack)),
          packTitles: {...packs, dailyPoolPackId: LocalizedTextFixture.gunluk},
        );
        expect(facts.whereType<TopPackFact>(), isEmpty, reason: pack);
      }
    });

    test('same choice needs a few questions and at least one match', () {
      MonthInsights m(int same, int total) => MonthInsights.fromJson(
        UsFixtures.insights(same: same, sameTotal: total),
      );
      expect(insightFacts(m(1, 2)).whereType<SameChoiceFact>(), isEmpty);
      expect(insightFacts(m(0, 6)).whereType<SameChoiceFact>(), isEmpty);
      expect(insightFacts(m(2, 3)).whereType<SameChoiceFact>(), hasLength(1));
    });
  });

  group('TimelineEntry.fromJson', () {
    test('answer: shown on its question day', () {
      final e =
          parseTimelinePage([
                {
                  'type': 'answer',
                  'id': 'i1',
                  'at': '2026-10-02T00:30:00+00:00',
                  'data': {
                    'prompt': {'tr': 'Soru?', 'en': 'Q?'},
                    'pack_id': 'gunluk',
                    'tone': 'deep',
                    'format': 'choice',
                    'day': '2026-10-01',
                    'activity_id': 'a1',
                  },
                },
              ]).single
              as AnswerEntry;
      expect(e.day, DateTime.utc(2026, 10));
      expect(e.at, DateTime.utc(2026, 10, 2, 0, 30));
      expect(e.tone, Tone.deep);
      expect(e.format, AnswerFormat.choice);
      expect(e.prompt.resolve('en'), 'Q?');
      expect(e.key, 'answer:i1');
      expect(e.questionCount, 1);
    });

    test('game and memory', () {
      final page = parseTimelinePage([
        UsFixtures.game('g1', DateTime(2026, 10, 3), total: 8),
        UsFixtures.memory(
          'm1',
          DateTime(2026, 9),
          title: 'Kaş',
          body: '  ',
          category: 'trip',
          photos: 2,
        ),
      ]);
      final game = page[0] as GameEntry;
      expect(game.questionCount, 8);
      expect(game.gameTypeId, 'predict');
      final memory = page[1] as MemoryEntry;
      expect(memory.day, DateTime.utc(2026, 9));
      expect(memory.body, isNull);
      expect(memory.category, MemoryCategory.trip);
      expect(memory.photoCount, 2);
      expect(memory.questionCount, 0);
    });

    test('drops unknown types and malformed rows', () {
      final page = parseTimelinePage([
        {
          'type': 'date_idea',
          'id': 'x',
          'at': '2026-10-01T00:00:00Z',
          'data': {},
        },
        {'type': 'answer', 'id': 'y', 'at': 'nope', 'data': {}},
        {'type': 'answer', 'at': '2026-10-01T00:00:00Z', 'data': {}},
        'garbage',
        UsFixtures.game('ok', DateTime(2026, 10)),
      ]);
      expect(page.map((e) => e.id), ['ok']);
      expect(parseTimelinePage(null), isEmpty);
    });
  });

  group('buildTimelineRows', () {
    final today = DateTime(2026, 10, 24);
    List<TimelineEntry> entries(List<Map<String, Object?>> rows) =>
        parseTimelinePage(rows)..sort((a, b) => b.at.compareTo(a.at));

    test('months, date gutter once per day, insights under this month', () {
      final rows = buildTimelineRows(
        entries: entries([
          UsFixtures.answer('a', DateTime(2026, 10, 20)),
          UsFixtures.game('g', DateTime(2026, 10, 20)),
          UsFixtures.answer('b', DateTime(2026, 9, 30)),
        ]),
        milestones: const [],
        today: today,
        facts: const [AnsweredTogetherFact(2)],
      );
      expect(rows.map((r) => r.runtimeType), [
        MonthHeaderRow,
        InsightsRow,
        EntryRow,
        EntryRow,
        MonthHeaderRow,
        EntryRow,
      ]);
      final shown = [
        for (final r in rows)
          if (r is EntryRow) (r.entry.id, r.showDate),
      ];
      expect(shown, [('a', true), ('g', false), ('b', true)]);
      expect((rows[4] as MonthHeaderRow).month, DateTime.utc(2026, 9));
    });

    test('insights open this month even before anything is in it', () {
      final rows = buildTimelineRows(
        entries: entries([UsFixtures.answer('b', DateTime(2026, 9, 30))]),
        milestones: const [],
        today: today,
        facts: const [MemoriesAddedFact(1)],
      );
      expect(rows.map((r) => r.key), [
        'month:2026-10',
        'insights',
        'month:2026-9',
        'answer:b',
      ]);
    });

    test('no insights row without facts', () {
      final rows = buildTimelineRows(
        entries: entries([UsFixtures.answer('a', DateTime(2026, 10))]),
        milestones: const [],
        today: today,
      );
      expect(rows.whereType<InsightsRow>(), isEmpty);
    });

    test('milestones interleave by date; only the newest carries accent', () {
      final rows = buildTimelineRows(
        entries: entries([
          UsFixtures.answer('a', DateTime(2026, 10, 20)),
          UsFixtures.answer('b', DateTime(2026, 10, 10)),
        ]),
        milestones: [
          Milestone(
            kind: MilestoneKind.dayCount,
            date: DateTime.utc(2026, 10, 15),
            value: 100,
          ),
          Milestone(
            kind: MilestoneKind.connected,
            date: DateTime.utc(2026, 10, 10),
            value: 1,
          ),
        ],
        today: today,
      );
      final order = [
        for (final r in rows)
          switch (r) {
            EntryRow(:final entry) => entry.id,
            MilestoneRow(:final milestone, :final accent) =>
              '${milestone.kind.name}${accent ? '*' : ''}',
            _ => '|',
          },
      ];
      // Beginnings read below the entries of their day.
      expect(order, ['|', 'a', 'dayCount*', 'b', 'connected']);
    });

    test('a day milestone reads above the entries of its day', () {
      final rows = buildTimelineRows(
        entries: entries([UsFixtures.answer('a', DateTime(2026, 10, 15))]),
        milestones: [
          Milestone(
            kind: MilestoneKind.answersTogether,
            date: DateTime.utc(2026, 10, 15),
            value: 50,
          ),
        ],
        today: today,
      );
      expect(rows[1], isA<MilestoneRow>());
      expect((rows[2] as EntryRow).showDate, isTrue);
    });

    test('the first answer is not printed twice', () {
      final first = entries([
        UsFixtures.answer('first', DateTime(2026, 9), prompt: 'İlk'),
      ]);
      final rows = buildTimelineRows(
        entries: [
          ...entries([UsFixtures.answer('a', DateTime(2026, 9, 5))]),
          ...first,
        ],
        milestones: [
          Milestone(
            kind: MilestoneKind.firstAnswer,
            date: DateTime.utc(2026, 9),
            quote: const LocalizedText({'tr': 'İlk'}),
            quoteDay: DateTime.utc(2026, 9),
            itemId: 'first',
          ),
        ],
        today: today,
      );
      expect(rows.map((r) => r.key), [
        'month:2026-9',
        'answer:a',
        startsWith('milestone:firstAnswer'),
      ]);
    });
  });
}
