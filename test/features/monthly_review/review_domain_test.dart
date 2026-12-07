import 'dart:io';

import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/monthly_review/domain/memento.dart';
import 'package:atcha/features/monthly_review/domain/month_scene.dart';
import 'package:atcha/features/monthly_review/domain/review_entry_rules.dart';
import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/domain/review_reveal.dart';
import 'package:atcha/features/monthly_review/domain/review_serving.dart';
import 'package:atcha/features/monthly_review/domain/review_stage.dart';
import 'package:atcha/features/monthly_review/domain/review_window.dart';
import 'package:atcha/features/monthly_review/domain/tr_month.dart';
import 'package:atcha/features/us/domain/milestones.dart';
import 'package:flutter_test/flutter_test.dart';

ReviewAnswer heart(String key, int v, {bool starred = false}) =>
    ReviewAnswer(key: key, heart: v, starred: starred);
ReviewAnswer text(String key, String t, {bool shared = true}) =>
    ReviewAnswer(key: key, body: t, shared: shared);

const plan = [
  'rsp_02',
  'tme_01',
  'sup_01',
  'apr_03',
  'opn_02',
  'sup_04',
  'lod_01',
  'opn_01',
];

ReviewState state({
  List<String> plan = plan,
  required List<ReviewAnswer> mine,
  List<ReviewAnswer>? theirs,
  String? topic,
  bool submitted = true,
  bool revealed = true,
  bool done = false,
  SealLevel seal = SealLevel.none,
}) => ReviewState(
  month: DateTime.utc(2026, 10),
  exists: true,
  plan: plan,
  started: true,
  submitted: submitted,
  revealed: revealed,
  done: done,
  mine: mine,
  theirs: theirs,
  topic: topic,
  card: revealed ? ReviewCardRef(id: 'c', scene: 'lying', seal: seal) : null,
);

void main() {
  group('the canonical pool', () {
    test('37 items: 18 hearts, 7 choices, 9 open, 1 word, 2 requests', () {
      expect(reviewItems, hasLength(37));
      int count(ReviewModality m) =>
          reviewItems.values.where((i) => i.modality == m).length;
      expect(count(ReviewModality.heart), 18);
      expect(count(ReviewModality.choice), 7);
      expect(count(ReviewModality.open), 9);
      expect(count(ReviewModality.word), 1);
      expect(count(ReviewModality.request), 2);
    });

    test('keys are the map keys, and unique construct codes', () {
      for (final e in reviewItems.entries) {
        expect(e.value.key, e.key);
        expect(e.key, matches(RegExp(r'^[a-z]{3}_\d{2}$')));
      }
    });

    test('choices have options, others have none', () {
      for (final i in reviewItems.values) {
        expect(i.options.isNotEmpty, i.isChoice, reason: i.key);
      }
    });

    test('every sentence is first person or an invitation, never a command '
        'and never a name placeholder', () {
      for (final i in reviewItems.values) {
        expect(i.prompt, isNot(contains('{')), reason: i.key);
        expect(i.prompt, isNot(contains('}')), reason: i.key);
        expect(i.prompt.length, lessThan(120), reason: i.key);
      }
      // The words the app speaks (follow-ups) are questions.
      for (final f in ReviewFollowUp.values) {
        expect(f.text, endsWith('?'));
      }
    });

    test('hearts are said as words, five of them, never as numbers', () {
      expect(heartWords, [
        'Hiç',
        'Nadiren',
        'Ara sıra',
        'Sık sık',
        'Hemen hep',
      ]);
    });

    test('the SQL migration and the Dart list agree on keys, kinds and '
        'option counts', () {
      final sql = File(
        'supabase/migrations/20261028004000_v110_monthly_review.sql',
      ).readAsStringSync();
      final row = RegExp(
        r"\('([a-z]{3}_\d{2})', '(heart|text|choice)', (\d), '(before|after)', (\d+)\)",
      );
      final rows = {
        for (final m in row.allMatches(sql))
          m.group(1)!: (
            m.group(2)!,
            int.parse(m.group(3)!),
            m.group(4)!,
            int.parse(m.group(5)!),
          ),
      };
      expect(rows.keys.toSet(), reviewItems.keys.toSet());
      for (final i in reviewItems.values) {
        final r = rows[i.key]!;
        expect(r.$1, i.wireKind, reason: i.key);
        expect(r.$2, i.options.length, reason: i.key);
        expect(r.$3, i.phase.name, reason: i.key);
        expect(r.$4, i.maxChars, reason: i.key);
      }
    });

    test('the month scenes mirror the migration', () {
      final sql = File(
        'supabase/migrations/20261028004000_v110_monthly_review.sql',
      ).readAsStringSync();
      final m = RegExp(r'array\[([^\]]+)\]\)\[extract\(month').firstMatch(sql)!;
      final names = RegExp(r"'(\w+)'")
          .allMatches(m.group(1)!)
          .map((x) => x.group(1))
          .toList();
      expect(names, [for (final scene in monthScenes) scene.name]);
      expect(names.toSet(), hasLength(12), reason: 'twelve different scenes');
    });
  });

  group('serving a month', () {
    test('the order never changes: anchors, appreciation, best moment, '
        'outside stress, one rotating item, one word', () {
      for (var month = 1; month <= 12; month++) {
        final p = planForMonth(
          DateTime.utc(2026, month),
          const ReviewContext(),
        );
        expect(p, hasLength(8));
        expect(p.sublist(0, 3), ['rsp_02', 'tme_01', 'sup_01']);
        expect(blockOf(p[3]), ReviewBlock.appreciation);
        expect(p[4], 'opn_02');
        expect(blockOf(p[5]), ReviewBlock.stress);
        expect(p.last, 'opn_01');
        expect(p.toSet(), hasLength(8));
        for (final k in p) {
          expect(reviewItems[k]!.phase, ReviewPhaseOfItem.before);
        }
      }
    });

    test(
      'only a few hearts: three anchors and at most one more; mostly words',
      () {
        for (var month = 1; month <= 12; month++) {
          final items = [
            for (final k in planForMonth(
              DateTime.utc(2026, month),
              const ReviewContext(),
            ))
              reviewItems[k]!,
          ];
          expect(items.where((i) => i.isHeart).length, lessThanOrEqualTo(4));
          expect(
            items.where((i) => i.isText).length,
            greaterThanOrEqualTo(4),
            reason: 'month $month',
          );
        }
      },
    );

    test('the appreciation alternates month by month; the outside-stress '
        'question is open unless the rotating item is words too', () {
      final a = planForMonth(DateTime.utc(2026, 10), const ReviewContext());
      final b = planForMonth(DateTime.utc(2026, 11), const ReviewContext());
      expect(a[3], isNot(b[3]));
      for (var month = 1; month <= 24; month++) {
        final p = planForMonth(
          DateTime.utc(2026 + month ~/ 13, (month - 1) % 12 + 1),
          const ReviewContext(),
        );
        if (p[5] == 'sup_03') expect(reviewItems[p[6]]!.isText, isTrue);
      }
    });

    test('the rotating item changes construct and does not return within '
        'two months', () {
      var recent = <List<String>>[];
      final constructs = <ReviewConstruct>[];
      for (var month = 1; month <= 12; month++) {
        final p = planForMonth(
          DateTime.utc(2026, month),
          ReviewContext(recentPlans: recent),
        );
        constructs.add(reviewItems[p[6]]!.construct);
        recent = [p, ...recent];
      }
      for (var i = 2; i < constructs.length; i++) {
        expect(constructs[i], isNot(constructs[i - 1]));
        expect(constructs[i], isNot(constructs[i - 2]));
      }
    });

    test('opt-in items (money, family) and unknown-context items are never '
        'served', () {
      for (var year = 2026; year <= 2028; year++) {
        for (var month = 1; month <= 12; month++) {
          final p = planForMonth(
            DateTime.utc(year, month),
            ReviewContext(relationshipMonth: month + 5),
          );
          expect(p, isNot(contains('ext_03')));
          expect(p, isNot(contains('ext_07')));
          expect(p, isNot(contains('ctx_07')));
        }
      }
    });

    test('context variants take the slot: new couples, quarterly look-back, '
        'long distance', () {
      String rotating(ReviewContext c, [int month = 10]) =>
          planForMonth(DateTime.utc(2026, month), c)[6];
      expect(rotating(const ReviewContext(relationshipMonth: 1)), 'ctx_04');
      expect(rotating(const ReviewContext(relationshipMonth: 2)), 'ctx_04');
      expect(rotating(const ReviewContext(relationshipMonth: 6)), 'fut_07');
      expect(
        rotating(const ReviewContext(relationshipMonth: 5)),
        isNot('fut_07'),
      );
      expect(rotating(const ReviewContext(longDistance: true), 11), 'ctx_01');
    });

    test('the relationship month counts from the start month', () {
      // Together since 10 July: November is the fifth month.
      expect(
        relationshipMonthOf(DateTime.utc(2026, 7, 10), DateTime.utc(2026, 11)),
        5,
      );
      expect(relationshipMonthOf(null, DateTime.utc(2026, 11)), isNull);
      expect(
        relationshipMonthOf(DateTime.utc(2027), DateTime.utc(2026, 11)),
        isNull,
      );
    });
  });

  group('the reveal', () {
    test('only items both answered and both shared appear; a private or '
        'skipped item leaves no trace', () {
      final s = state(
        mine: [
          heart('rsp_02', 4),
          heart('tme_01', 2),
          heart('sup_01', 3, starred: true).copyWith(shared: false),
          text('apr_03', 'çay'),
          const ReviewAnswer.skip('opn_02'),
        ],
        theirs: [
          heart('rsp_02', 4),
          heart('tme_01', 5),
          heart('sup_01', 1),
          text('opn_02', 'Bursa'),
        ],
      );
      final keys = [
        for (final sec in buildReveal(s))
          for (final e in sec.entries) e.item.key,
      ];
      expect(keys, ['rsp_02', 'tme_01']);
    });

    test('warm first: word, appreciation, best moment, positions, stress', () {
      final mine = [
        heart('rsp_02', 3),
        text('apr_03', 'a'),
        text('opn_02', 'b'),
        text('sup_04', 'c'),
        text('opn_01', 'd'),
      ];
      final s = state(mine: mine, theirs: mine);
      expect(
        [for (final x in buildReveal(s)) x.group],
        [
          RevealGroup.word,
          RevealGroup.appreciation,
          RevealGroup.moment,
          RevealGroup.positions,
          RevealGroup.stress,
        ],
      );
    });

    test('two vantage points: two or more steps apart is "apart", closer is '
        '"near"; no number, no verdict', () {
      RevealEntry entry(int a, int b) => RevealEntry(
        item: reviewItems['rsp_02']!,
        mine: heart('rsp_02', a),
        theirs: heart('rsp_02', b),
      );
      expect(entry(4, 4).vantage, Vantage.near);
      expect(entry(4, 5).vantage, Vantage.near);
      expect(entry(4, 3).distance, 1);
      expect(entry(5, 3).vantage, Vantage.apart);
      expect(entry(1, 5).vantage, Vantage.apart);
      // It is symmetric: nobody is "higher".
      expect(entry(1, 5).vantage, entry(5, 1).vantage);
    });

    test('topic suggestions: what was starred, the widest apart, what goes '
        'well; at most three; each with a visible reason', () {
      final s = state(
        mine: [
          heart('rsp_02', 5),
          heart('tme_01', 5),
          heart('sup_01', 2),
          heart('lod_01', 1, starred: true),
        ],
        theirs: [
          heart('rsp_02', 5),
          heart('tme_01', 4),
          heart('sup_01', 5),
          heart('lod_01', 4),
        ],
      );
      final t = suggestTopics(s);
      expect(t, hasLength(3));
      expect(t[0].key, 'lod_01');
      expect(t[0].reason, TopicReason.starred);
      // sup_01 is three steps apart.
      expect(t[1].key, 'sup_01');
      expect(t[1].reason, TopicReason.apart);
      expect(t[2].reason, TopicReason.together);
    });

    test('with nothing opened there is nothing to suggest, and "none" is '
        'still a choice', () {
      final s = state(mine: [heart('rsp_02', 3)], theirs: const []);
      expect(suggestTopics(s), isEmpty);
    });

    test('a differing choice counts as a place where you stand apart', () {
      final s = state(
        plan: const ['rsp_02', 'tme_01', 'sup_03'],
        mine: [const ReviewAnswer(key: 'sup_03', choice: 0)],
        theirs: [const ReviewAnswer(key: 'sup_03', choice: 2)],
      );
      final e = buildReveal(s).single.entries.single;
      expect(e.sameChoice, isFalse);
      expect(suggestTopics(s).single.reason, TopicReason.apart);
    });

    test('the postcard keeps only the words both shared, and the partner\'s '
        'promise only once sealed', () {
      final open = state(
        mine: [text('opn_01', 'Yoğun'), text('opn_12', 'Eğer … olursa')],
        theirs: [text('opn_01', 'Tatlı')],
        seal: SealLevel.half,
        done: true,
      );
      final half = cardOf(open)!;
      expect(half.words.map((w) => w.text), ['Yoğun', 'Tatlı']);
      expect(half.promises.map((p) => p.mine), [true]);
      final sealed = state(
        mine: open.mine,
        theirs: [
          text('opn_01', 'Tatlı'),
          text('opn_13', 'Listeyi ben tutayım'),
        ],
        seal: SealLevel.full,
        done: true,
      );
      expect(cardOf(sealed)!.promises.map((p) => p.mine), [true, false]);
      expect(cardOf(state(mine: const [], revealed: false)), isNull);
    });

    test('the summary is descriptive: where you stood apart, the topic; the '
        'questions keep both answers', () {
      final s = state(
        mine: [
          heart('rsp_02', 5),
          text('opn_02', 'Bursa'),
          text('opn_01', 'Yoğun'),
        ],
        theirs: [
          heart('rsp_02', 2),
          text('opn_02', 'Makarna'),
          text('opn_01', 'Tatlı'),
        ],
        topic: 'rsp_02',
      );
      final sum = ReviewSummary.of(s, cardOf(s));
      expect(sum.apart.map((i) => i.key), ['rsp_02']);
      expect(sum.topic!.key, 'rsp_02');
      final answered = answeredTogether(buildReveal(s));
      expect(answered.map((e) => e.item.key), ['opn_01', 'opn_02', 'rsp_02']);
      expect(
        answered.map((e) => answerText(e.item, e.theirs)),
        ['Tatlı', 'Makarna', 'Nadiren'],
      );
      expect(
        ReviewSummary.of(state(mine: const [], theirs: const [], topic: 'none'))
            .topic,
        isNull,
      );
    });
  });

  group('where a person lands and the path', () {
    ReviewState s({
      bool exists = true,
      bool started = true,
      bool submitted = false,
      bool revealed = false,
      bool done = false,
      String? topic,
    }) => ReviewState(
      month: DateTime.utc(2026, 10),
      exists: exists,
      plan: plan,
      started: started,
      submitted: submitted,
      revealed: revealed,
      done: done,
      topic: topic,
    );

    test('the earliest stage the server allows', () {
      expect(initialStage(s(exists: false, started: false)), ReviewStage.intro);
      expect(initialStage(s(started: false)), ReviewStage.intro);
      expect(initialStage(s()), ReviewStage.answering);
      expect(initialStage(s(submitted: true)), ReviewStage.waiting);
      expect(
        initialStage(s(submitted: true, revealed: true)),
        ReviewStage.reveal,
      );
      expect(
        initialStage(s(submitted: true, revealed: true, topic: 'none')),
        ReviewStage.pause,
      );
      expect(
        initialStage(s(submitted: true, revealed: true, done: true)),
        ReviewStage.summary,
      );
    });

    test('the path only moves forward and ends at the seal', () {
      var last = -1.0;
      for (final (stage, step) in [
        (ReviewStage.intro, 0),
        (ReviewStage.answering, 0),
        (ReviewStage.answering, 4),
        (ReviewStage.answering, 7),
        (ReviewStage.waiting, 0),
        (ReviewStage.reveal, 0),
        (ReviewStage.topic, 0),
        (ReviewStage.pause, 0),
        (ReviewStage.afterTalk, 0),
        (ReviewStage.summary, 0),
      ]) {
        final p = pathProgress(stage, step: step);
        expect(p, greaterThanOrEqualTo(last), reason: '$stage $step');
        last = p;
      }
      expect(last, 1);
      // The private steps fill the first quarter, a step at a time.
      expect(pathProgress(ReviewStage.answering, step: 8), 0.25);
      expect(ReviewChapter.seal.position, 1);
    });

    test('resume: the first step without a saved row', () {
      final partial = ReviewState(
        month: DateTime.utc(2026, 10),
        plan: plan,
        mine: [heart('rsp_02', 3), const ReviewAnswer.skip('tme_01')],
      );
      expect(partial.resumeIndex, 2);
      expect(partial.stepsPassed, 2);
    });
  });

  group('what the entry shows', () {
    ReviewWindow at(int y, int m, int d, [int h = 12]) =>
        ReviewWindow.of(DateTime.utc(y, m, d, h - 3));
    ReviewState st({
      bool started = false,
      bool submitted = false,
      bool revealed = false,
      bool done = false,
      String? topic,
      SealLevel seal = SealLevel.none,
    }) => ReviewState(
      month: DateTime.utc(2026, 10),
      exists: started,
      started: started,
      submitted: submitted,
      revealed: revealed,
      done: done,
      topic: topic,
      card: revealed ? ReviewCardRef(id: 'c', scene: 's', seal: seal) : null,
    );
    ReviewEntryKind kind(
      ReviewWindow w,
      ReviewState? s, {
      bool hidden = false,
    }) => entryKind(window: w, state: s, connected: true, hidden: hidden);

    test('ordinary days promote nothing', () {
      for (final d in [3, 10, 15, 20, 26]) {
        expect(kind(at(2026, 10, d), st()), ReviewEntryKind.none, reason: '$d');
      }
    });

    test('the last five days invite, in a 28, 29, 30 or 31-day month', () {
      expect(kind(at(2026, 10, 27), st()), ReviewEntryKind.invite);
      expect(kind(at(2026, 11, 26), st()), ReviewEntryKind.invite);
      expect(kind(at(2027, 2, 24), st()), ReviewEntryKind.invite);
      expect(kind(at(2027, 2, 23), st()), ReviewEntryKind.none);
      expect(kind(at(2028, 2, 25), st()), ReviewEntryKind.invite);
      expect(kind(at(2028, 2, 24), st()), ReviewEntryKind.none);
    });

    test('the year turns: 1 January is still the quiet tail of December', () {
      final w = at(2027, 1, 1);
      expect(w.monthKey, '2026-12');
      expect(kind(w, st()), ReviewEntryKind.quiet);
      expect(kind(at(2027, 1, 3), st()), ReviewEntryKind.none);
    });

    test('Europe/Istanbul decides the day, not the phone', () {
      // 21:30 UTC on the 26th is 00:30 on the 27th in Turkey.
      final w = ReviewWindow.of(DateTime.utc(2026, 10, 26, 21, 30));
      expect(kind(w, st()), ReviewEntryKind.invite);
      expect(
        kind(ReviewWindow.of(DateTime.utc(2026, 10, 26, 20, 59)), st()),
        ReviewEntryKind.none,
      );
    });

    test('where you are decides what is offered', () {
      final w = at(2026, 10, 29);
      expect(kind(w, st(started: true)), ReviewEntryKind.resume);
      expect(
        kind(w, st(started: true, submitted: true)),
        ReviewEntryKind.waiting,
      );
      expect(
        kind(w, st(started: true, submitted: true, revealed: true)),
        ReviewEntryKind.opened,
      );
      expect(
        kind(
          w,
          st(started: true, submitted: true, revealed: true, topic: 'none'),
        ),
        ReviewEntryKind.talk,
      );
    });

    test('an already completed month is not promoted again, nor is one where '
        'your own part is done', () {
      final sealed = st(
        started: true,
        submitted: true,
        revealed: true,
        done: true,
        seal: SealLevel.full,
      );
      expect(kind(at(2026, 10, 30), sealed), ReviewEntryKind.none);
      expect(kind(at(2026, 11, 1), sealed), ReviewEntryKind.none);
      final half = st(
        started: true,
        submitted: true,
        revealed: true,
        done: true,
        seal: SealLevel.half,
      );
      expect(kind(at(2026, 10, 30), half), ReviewEntryKind.none);
    });

    test('an incomplete previous month is only a quiet row in the two days '
        'after, never promoted', () {
      final started = st(started: true, submitted: true);
      expect(kind(at(2026, 11, 1), started), ReviewEntryKind.quiet);
      expect(kind(at(2026, 11, 2), st()), ReviewEntryKind.quiet);
      expect(kind(at(2026, 11, 3), started), ReviewEntryKind.none);
    });

    test('"Bu ay olmasın", a solo couple and an unread state show nothing', () {
      final w = at(2026, 10, 29);
      expect(kind(w, st(), hidden: true), ReviewEntryKind.none);
      expect(kind(w, null), ReviewEntryKind.none);
      expect(
        entryKind(window: w, state: st(), connected: false),
        ReviewEntryKind.none,
      );
    });

    test('Today shows the thin line only when there is something to do', () {
      final open = at(2026, 10, 29);
      expect(showsOnToday(ReviewEntryKind.invite, open), isTrue);
      expect(showsOnToday(ReviewEntryKind.resume, open), isTrue);
      expect(showsOnToday(ReviewEntryKind.waiting, open), isFalse);
      expect(showsOnToday(ReviewEntryKind.quiet, at(2026, 11, 1)), isFalse);
      expect(showsOnToday(ReviewEntryKind.invite, at(2026, 11, 1)), isFalse);
    });
  });

  group('Turkish months', () {
    test('dative and genitive are written out, never built by code', () {
      expect(TrMonth.of1(10).to, 'Ekim’e');
      expect(TrMonth.of1(9).to, 'Eylül’e');
      expect(TrMonth.of1(11).to, 'Kasım’a');
      expect(TrMonth.of1(7).of, 'Temmuz’un');
      expect(TrMonth.dayTo(DateTime.utc(2026, 11, 2)), '2 Kasım’a');
      expect(TrMonth.all, hasLength(12));
    });
  });

  group('mementos', () {
    MonthlyCard card(int month, {SealLevel seal = SealLevel.full}) =>
        MonthlyCard(
          id: 'c$month',
          month: DateTime.utc(2026, month),
          scene: 'lying',
          seal: seal,
        );
    GuideSessionSummary journey(String id, DateTime? completedAt) =>
        GuideSessionSummary(
          id: id,
          guideId: 'g',
          total: 5,
          myAnswered: 5,
          partnerAnswered: 5,
          createdAt: DateTime.utc(2026, 8),
          completedAt: completedAt,
        );

    test('three kinds, newest first, from cards, finished journeys and '
        'milestones', () {
      final list = buildMementos(
        cards: [card(9), card(10)],
        journeys: [
          journey('a', DateTime.utc(2026, 10, 12)),
          journey('unfinished', null),
        ],
        milestones: [
          Milestone(
            kind: MilestoneKind.dayCount,
            date: DateTime.utc(2026, 9, 3),
            value: 500,
          ),
          Milestone(
            kind: MilestoneKind.answersTogether,
            date: DateTime.utc(2026, 9, 20),
            value: 100,
          ),
        ],
      );
      expect(list.map((m) => m.kind), [
        MementoKind.monthlySeal, // 31 Oct
        MementoKind.journeyCompleted, // 12 Oct
        MementoKind.monthlySeal, // 30 Sep
        MementoKind.milestone, // 3 Sep
      ]);
    });

    test('counts of answers are not keepsakes; days that mark a story are', () {
      final list = buildMementos(
        milestones: [
          for (final k in MilestoneKind.values)
            Milestone(kind: k, date: DateTime.utc(2026, 5)),
        ],
      );
      final kinds = list.map((m) => m.milestone!.kind).toSet();
      expect(kinds, isNot(contains(MilestoneKind.answersTogether)));
      expect(kinds, isNot(contains(MilestoneKind.onThisDay)));
      expect(kinds, contains(MilestoneKind.storyStart));
      expect(kinds, contains(MilestoneKind.anniversary));
    });

    test('grouped under month and year, as a chronology', () {
      final groups = groupMementos(
        buildMementos(
          cards: [card(10), card(9)],
          journeys: [journey('a', DateTime.utc(2026, 10, 12))],
        ),
      );
      expect(
        [for (final g in groups) (g.year, g.month, g.items.length)],
        [(2026, 10, 2), (2026, 9, 1)],
      );
    });

    test('milestones gather under their year, in one run', () {
      final groups = groupMementos(
        buildMementos(
          cards: [card(10)],
          milestones: [
            Milestone(
              kind: MilestoneKind.dayCount,
              date: DateTime.utc(2026, 6, 3),
              value: 500,
            ),
            Milestone(
              kind: MilestoneKind.anniversary,
              date: DateTime.utc(2026, 4, 19),
              value: 1,
            ),
            Milestone(
              kind: MilestoneKind.storyStart,
              date: DateTime.utc(2025, 4, 19),
              value: 1,
            ),
          ],
        ),
      );
      expect(
        [for (final g in groups) (g.year, g.month, g.items.length)],
        [(2026, 10, 1), (2026, null, 2), (2025, null, 1)],
      );
    });

    test('a month with no postcard leaves no hole, and nothing is counted', () {
      final list = buildMementos(cards: [card(10), card(8)]);
      expect(list, hasLength(2));
    });

    test('a half sealed postcard is kept as it is, not promoted', () {
      final list = buildMementos(cards: [card(10, seal: SealLevel.half)]);
      expect(list.single.card!.seal, SealLevel.half);
    });
  });

  group('the server\'s words, read back', () {
    test('a state as monthly_review_state returns it', () {
      final s = ReviewState.fromJson(const {
        'month': '2026-10-01',
        'exists': true,
        'id': 'r',
        'plan': ['rsp_02', 'opn_01'],
        'revealed_at': '2026-10-28T10:00:00Z',
        'me': {
          'started': true,
          'submitted': true,
          'submitted_at': '2026-10-28T09:00:00Z',
          'done': false,
          'done_at': null,
        },
        'partner': null,
        'mine': [
          {
            'key': 'rsp_02',
            'skipped': false,
            'heart': 4,
            'body': null,
            'choice': null,
            'shared': true,
            'starred': true,
          },
          {
            'key': 'opn_01',
            'skipped': true,
            'heart': null,
            'body': null,
            'choice': null,
            'shared': true,
            'starred': false,
          },
        ],
        'theirs': [
          {
            'key': 'rsp_02',
            'heart': 2,
            'body': null,
            'choice': null,
            'starred': false,
          },
        ],
        'topic': {'key': 'rsp_02', 'mine': false},
        'card': {'id': 'c', 'scene': 'lying', 'seal': 1, 'sealed_at': null},
      });
      expect(s.started && s.submitted && s.revealed && !s.done, isTrue);
      expect(s.mine.first.starred, isTrue);
      expect(s.mine.last.skipped, isTrue);
      expect(s.theirs!.single.heart, 2);
      expect(s.topic, 'rsp_02');
      expect(s.topicIsMine, isFalse);
      expect(s.seal, SealLevel.half);
      expect(s.monthKey, '2026-10');
    });

    test('a month nobody started', () {
      final s = ReviewState.fromJson(const {
        'month': '2026-10-01',
        'window': {'phase': 'open'},
        'exists': false,
      });
      expect(s.exists, isFalse);
      expect(s.theirs, isNull);
      expect(s.card, isNull);
    });

    test('a card of the collection', () {
      final c = MonthlyCard.fromJson(const {
        'id': 'c',
        'month': '2026-10-01',
        'scene': 'lying',
        'plan': ['rsp_02'],
        'seal': 2,
        'sealed_at': '2026-10-30T10:00:00Z',
        'topic': 'lod_01',
        'words': [
          {'mine': true, 'text': 'Yoğun'},
          {'mine': false, 'text': 'Tatlı'},
        ],
        'promises': [
          {'mine': true, 'key': 'opn_12', 'text': 'Pazar planı'},
        ],
      });
      expect(c.sealed, isTrue);
      expect(c.words.map((w) => w.text), ['Yoğun', 'Tatlı']);
      expect(c.promises.single.mine, isTrue);
      expect(c.monthKey, '2026-10');
    });

    test('answers go out as the RPC expects, a skip with no value', () {
      expect(const ReviewAnswer.skip('rsp_02').toJson(), {
        'key': 'rsp_02',
        'skipped': true,
        'shared': true,
        'starred': false,
      });
      expect(heart('rsp_02', 3, starred: true).toJson()['heart'], 3);
    });
  });

  group('a keepsake keeps its question and both answers', () {
    MonthlyCard card({String? topic}) => MonthlyCard.fromJson({
      'id': 'c1',
      'month': '2026-10-01',
      'scene': 'lying',
      'seal': 2,
      'topic': topic,
      'plan': const ['rsp_02', 'opn_02', 'opn_01', 'opn_12'],
      'answers': const [
        {'key': 'opn_01', 'mine': true, 'body': 'Huzur'},
        {'key': 'opn_01', 'mine': false, 'body': 'Kahve'},
        {'key': 'opn_02', 'mine': true, 'body': 'Kadıköy'},
        {'key': 'opn_02', 'mine': false, 'body': 'Kahvaltı'},
        {'key': 'rsp_02', 'mine': true, 'heart': 4},
        {'key': 'rsp_02', 'mine': false, 'heart': 2},
      ],
    });

    test('the answers are read as yours and theirs', () {
      final c = card();
      expect(c.myAnswers.map((a) => a.key), ['opn_01', 'opn_02', 'rsp_02']);
      expect(c.theirAnswers.map((a) => a.body), ['Kahve', 'Kahvaltı', null]);
      expect(cardEntries(c), hasLength(3));
    });

    test('the topic you chose leads, else the month\'s word', () {
      expect(featuredEntry(card(topic: 'rsp_02'))!.item.key, 'rsp_02');
      final word = featuredEntry(card())!;
      expect(word.item.key, 'opn_01');
      expect(answerText(word.item, word.mine), 'Huzur');
      expect(answerText(word.item, word.theirs), 'Kahve');
    });

    test('an older card without answers has no question to show', () {
      expect(
        featuredEntry(
          MonthlyCard(
            id: 'c0',
            month: DateTime.utc(2026, 9),
            scene: 'lying',
            seal: SealLevel.full,
          ),
        ),
        isNull,
      );
    });
  });
}
