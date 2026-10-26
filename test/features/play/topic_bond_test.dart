import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/domain/topic_bond.dart';
import 'package:atcha/features/play/presentation/hub/theme_providers.dart';
import 'package:flutter_test/flutter_test.dart';

ThemePack _pack(
  String id, {
  int questions = 80,
  bool locked = false,
  bool fullRound = true,
  List<String> games = const ['predict', 'who_more'],
}) => ThemePack.fromJson({
  'id': id,
  'title': {'tr': id},
  'description': {'tr': id},
  'tone': 'light',
  'is_premium': locked,
  'locked': locked,
  'question_count': questions,
  'guide_count': 0,
  'games': [
    for (final g in games)
      {
        'id': g,
        'title': {'tr': g},
        'mode': 'match',
        'round_size': 5,
        'question_count': 10,
        'full_round': fullRound,
      },
  ],
});

void main() {
  group('stages', () {
    test('a big topic asks 6, 16, 32 and 60 questions together', () {
      expect(TopicBond.thresholdsFor(146), [0, 6, 16, 32, 60]);
    });

    test('a small topic scales down, and every stage stays reachable', () {
      for (final total in [12, 18, 30, 54, 80, 146]) {
        final t = TopicBond.thresholdsFor(total);
        for (var i = 1; i < t.length; i++) {
          expect(t[i], greaterThanOrEqualTo(t[i - 1] + 2), reason: '$total');
        }
        expect(t.last, lessThanOrEqualTo(total), reason: '$total');
      }
    });

    test('the stage, what is left, and how far through it you are', () {
      const none = TopicBond(together: 0, total: 146);
      expect(none.stage, BondStage.curiosity);
      expect(none.nextStage, BondStage.closeness);
      expect(none.remaining, 6);
      expect(none.progress, 0);
      expect(none.started, isFalse);

      const mid = TopicBond(together: 11, total: 146);
      expect(mid.stage, BondStage.closeness);
      expect(mid.remaining, 5);
      expect(mid.progress, closeTo(0.5, 0.001));

      const edge = TopicBond(together: 16, total: 146);
      expect(edge.stage, BondStage.trust);

      const top = TopicBond(together: 99, total: 146);
      expect(top.stage, BondStage.deepBond);
      expect(top.nextStage, isNull);
      expect(top.remaining, 0);
      expect(top.progress, 1);
    });
  });

  group('suggestBond', () {
    final packs = [
      _pack('romantik'),
      _pack('yakinlik'),
      _pack('para', locked: true),
      _pack('derin'),
      _pack('kayin_aile', fullRound: false),
    ];
    final noon = DateTime.utc(2026, 11, 3, 12);

    test('holds still inside a block, and never offers a locked topic', () {
      final first = suggestBond(packs: packs, together: const {}, now: noon);
      expect(first, isNotNull);
      for (final minutes in [0, 30, 239]) {
        final again = suggestBond(
          packs: packs,
          together: const {},
          now: noon.add(Duration(minutes: minutes)),
        );
        expect(again!.pack.id, first!.pack.id);
        expect(again.game.id, first.game.id);
      }
      expect(first!.pack.locked, isFalse);
      expect(first.pack.id, isNot('kayin_aile'), reason: 'no full round');
    });

    test('the second button suggests another topic', () {
      final seen = {
        for (var n = 0; n < 12; n++)
          suggestBond(
            packs: packs,
            together: const {},
            now: noon,
            nudge: n,
          )!.pack.id,
      };
      expect(seen.length, greaterThan(1));
      expect(seen, isNot(contains('para')));
    });

    test('after a topic, a kindred one comes first, never the same', () {
      final next = suggestBond(
        packs: packs,
        together: const {},
        now: noon,
        after: 'romantik',
        excluding: 'romantik',
      );
      expect(next!.pack.id, 'yakinlik');
    });

    test('the stage and the game come with it', () {
      final s = suggestBond(
        packs: [_pack('romantik', questions: 146)],
        together: const {'romantik': 11},
        now: noon,
      );
      expect(s!.bond.stage, BondStage.closeness);
      expect(s.bond.remaining, 5);
      expect(['predict', 'who_more'], contains(s.game.id));
    });

    test('nothing playable is no suggestion', () {
      expect(
        suggestBond(packs: const [], together: const {}, now: noon),
        isNull,
      );
      expect(
        suggestBond(
          packs: [_pack('para', locked: true)],
          together: const {},
          now: noon,
        ),
        isNull,
      );
    });
  });

  group('the topics page order', () {
    final packs = [_pack('a'), _pack('b'), _pack('c'), _pack('d')];

    test('most stars first, then most answered, then the given order', () {
      final order = sortedByStars(packs, const {'b': 20, 'c': 7, 'd': 9});
      // b: trust (3 stars... stage 2), c and d: closeness, d has more.
      expect([for (final p in order) p.id], ['b', 'd', 'c', 'a']);
    });

    test('nothing answered keeps the given order', () {
      expect(
        [for (final p in sortedByStars(packs, const {})) p.id],
        ['a', 'b', 'c', 'd'],
      );
    });
  });
}
