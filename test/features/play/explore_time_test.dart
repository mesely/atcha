import 'package:atcha/features/play/domain/explore_time.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/play/domain/suggestion_reasons.dart';
import 'package:atcha/features/play/domain/topic_bond.dart';
import 'package:atcha/features/play/domain/tr_numbers.dart';
import 'package:atcha/features/play/presentation/hub/explore_blocks.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import 'play_test_harness.dart';

ThemePack _pack(String id, List<(String, CompareMode, int)> games) =>
    ThemePack.fromJson({
      'id': id,
      'title': {'tr': id},
      'description': {'tr': id},
      'tone': 'light',
      'is_premium': false,
      'locked': false,
      'question_count': 60,
      'guide_count': 0,
      'games': [
        for (final (g, mode, size) in games)
          {
            'id': g,
            'title': {'tr': g},
            'mode': mode.name,
            'round_size': size,
            'question_count': 20,
            'full_round': true,
          },
      ],
    });

void main() {
  group('the minutes of a round', () {
    test('five questions read "3 dk" or "2 dk", by the family', () {
      expect(roundMinutes(CompareMode.match, 5), 3);
      expect(roundMinutes(CompareMode.who, 5), 2);
      expect(roundMinutes(CompareMode.who, 1), 1);
    });
  });

  group('what fits the time', () {
    test('a choice takes what is within it; a free day takes everything', () {
      expect(ExploreTime.busy.fits(2), isTrue);
      expect(ExploreTime.busy.fits(3), isTrue);
      expect(ExploreTime.busy.fits(4), isFalse);
      expect(ExploreTime.balanced.fits(10), isTrue);
      expect(ExploreTime.balanced.fits(11), isFalse);
      expect(ExploreTime.free.fits(240), isTrue);
      // An item that does not say how long it is: only the balanced day and
      // the free one can hold it.
      expect(ExploreTime.busy.fits(null), isFalse);
      expect(ExploreTime.balanced.fits(null), isTrue);
      expect(ExploreTime.free.fits(null), isTrue);
    });

    test('what fits comes first, the longest of it; then the nearest', () {
      final minutes = {'a': 5, 'b': 12, 'c': 9, 'd': 30, 'e': 2};
      final shown = orderForTime<String>(
        minutes.keys.toList(),
        ExploreTime.balanced,
        (k) => minutes[k],
      );
      // 9, 5 and 2 fit ten minutes (the longest first, so the time is well
      // used); three fit, so the ones that do not are left out.
      expect(shown.take(3), ['c', 'a', 'e']);
      expect(shown, hasLength(3));
    });

    test('too little fits: the nearest ones fill the shelf', () {
      final minutes = {'a': 30, 'b': 45, 'c': 90};
      final shown = orderForTime<String>(
        minutes.keys.toList(),
        ExploreTime.busy,
        (k) => minutes[k],
      );
      expect(shown, ['a', 'b', 'c']);
    });

    test('a limit cuts the list; unknown minutes go last', () {
      final minutes = <String, int?>{'a': null, 'b': 20, 'c': 25};
      final shown = orderForTime<String>(
        minutes.keys.toList(),
        ExploreTime.free,
        (k) => minutes[k],
        limit: 2,
      );
      expect(shown, ['c', 'b']);
    });
  });

  group('the next step follows the time', () {
    // A ten-question "predict" round takes six minutes, a five-question
    // "who more" one two.
    final packs = [
      _pack('a', [('predict', CompareMode.match, 10)]),
      _pack('b', [
        ('predict', CompareMode.match, 10),
        ('who_more', CompareMode.who, 5),
      ]),
    ];

    test('on a busy day only the two-minute round is played', () {
      for (var nudge = 0; nudge < 6; nudge++) {
        final s = suggestBond(
          packs: packs,
          together: const {},
          now: DateTime(2026, 10, 24, 20),
          nudge: nudge,
          time: ExploreTime.busy,
        )!;
        expect(s.game.id, 'who_more');
        expect(s.pack.id, 'b');
        expect(s.fitsTime, isTrue);
        expect(s.minutes, 2);
      }
    });

    test(
      'when nothing fits, the suggestion is made as if no time was said',
      () {
        final only = [
          _pack('a', [('predict', CompareMode.match, 10)]),
        ];
        final s = suggestBond(
          packs: only,
          together: const {},
          now: DateTime(2026, 10, 24, 20),
          time: ExploreTime.busy,
        )!;
        expect(s.game.id, 'predict');
        expect(s.fitsTime, isFalse);
      },
    );

    test('"Neden bu?" says so when the time decided', () {
      final s = suggestBond(
        packs: packs,
        together: const {},
        now: DateTime(2026, 10, 24, 20),
        time: ExploreTime.balanced,
      )!;
      final reasons = explainSuggestion(s);
      expect(reasons.map((r) => r.signal), contains(SuggestionSignal.fitsTime));
      expect(
        reasons.map((r) => r.signal),
        isNot(contains(SuggestionSignal.variety)),
      );
    });
  });

  group('Turkish counts', () {
    test('"Beş sorunun dördünde": the number words and their endings', () {
      expect(TrNumbers.word(5, capital: true), 'Beş');
      expect(TrNumbers.shareIn(4), 'dördünde');
      expect(TrNumbers.shareIn(3), 'üçünde');
      expect(TrNumbers.shareIn(1), 'birinde');
      expect(TrNumbers.shareIn(12), '12 tanesinde');
      expect(TrNumbers.word(12), '12');
    });
  });

  group('the time rows on Keşfet', () {
    Future<void> pump(WidgetTester tester) async {
      await pumpPlay(
        tester,
        PlayKit.showcase(),
        const PlayScreen(),
        device: AtchaDevice.standard.withHeight(3200),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    List<String> rows(WidgetTester tester) => [
      for (final e in find.byType(FamilyRow).evaluate())
        (e.widget as FamilyRow).game.id,
    ];

    /// The minutes of every row built now, by game id. Read before a chip
    /// moves the rows: a row that moves far down leaves the built window.
    Map<String, int> minutes(WidgetTester tester) => {
      for (final e in find.byType(FamilyRow).evaluate())
        (e.widget as FamilyRow).game.id: gameFamilyMinutes(
          (e.widget as FamilyRow).game,
        ),
    };

    testWidgets('a balanced day is the default, and a row reorders the games', (
      tester,
    ) async {
      await pump(tester);
      final ten = rows(tester);
      final tenMinutes = minutes(tester);
      expect(ten, isNotEmpty);

      await tester.tap(find.byKey(const ValueKey('explore-time-busy')));
      await tester.pump(const Duration(milliseconds: 300));
      final two = rows(tester);
      expect(two, isNotEmpty);
      // A busy day is not a balanced one: the shortest round leads.
      expect(two.first, isNot(ten.first));
      expect(
        minutes(tester)[two.first],
        lessThanOrEqualTo(tenMinutes[ten.first]!),
      );

      // The choice is kept while the app is open.
      await tester.tap(find.byKey(const ValueKey('explore-time-free')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(rows(tester), isNotEmpty);
    });
  });
}
