import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/dates/presentation/ideas/date_ideas_controller.dart';
import 'package:atcha/features/dates/presentation/ideas/idea_cards.dart';
import 'package:atcha/features/play/presentation/hub/hub_sections.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../play/play_test_harness.dart';

/// A catalog the size of production's free set (66 ideas).
List<DateIdea> _catalog(int n) => [
  for (var i = 0; i < n; i++)
    DateIdea.fromJson({
      'id': 'di_$i',
      'title': {'tr': 'Fikir $i'},
      'body': {'tr': 'Birlikte yapılacak küçük bir şey $i.'},
      'tags': i.isEven ? ['evde', 'kisa'] : ['disarida', 'ucretsiz'],
      'budget': i % 3,
      'art': 'coffee',
      'minutes': 30 + i,
    }),
];

/// Scrolls the page (the outer, vertical scrollable) until [finder] shows.
Future<void> _scrollTo(WidgetTester tester, Finder finder, double delta) =>
    tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );

void main() {
  group('Keşfet does not serve date ideas', () {
    testWidgets(
      'a button to the page, and no shelf that can show a header over nothing',
      (tester) async {
        // Even when the catalog is slow or fails, Keşfet has nothing to wait
        // for: the page shows the one button to Yolculuklar ve buluşma
        // fikirleri.
        final ideas = FakeDateIdeasRepository()..gate = Completer<void>();
        await pumpPlay(tester, PlayKit(ideas: ideas), const PlayScreen());
        expect(find.byKey(const ValueKey('explore-places')), findsOneWidget);
        expect(find.byType(IdeaTeaserCard), findsNothing);
        expect(find.bySemanticsLabel('Yükleniyor'), findsNothing);
        ideas.gate!.complete();
        await tester.pump();
        expect(find.byType(IdeaTeaserCard), findsNothing);
      },
    );
  });

  group('Buluşma fikirleri page', () {
    testWidgets('error then retry; never a blank page', (tester) async {
      final ideas = FakeDateIdeasRepository()
        ..fetchFailure = const OfflineFailure();
      await pumpPlay(tester, PlayKit(ideas: ideas), const DateIdeasScreen());
      await tester.pump(const Duration(seconds: 3));
      await _scrollTo(tester, find.text('Fikirler yüklenemedi.'), 300);
      ideas.fetchFailure = null;
      await tester.ensureVisible(find.text('Tekrar dene'));
      await tester.tap(find.text('Tekrar dene'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(IdeaFeatureCard), findsOneWidget);
    });

    testWidgets('an empty catalog is an empty state, not a blank page', (
      tester,
    ) async {
      await pumpPlay(
        tester,
        PlayKit(ideas: FakeDateIdeasRepository(ideas: [])),
        const DateIdeasScreen(),
      );
      await _scrollTo(tester, find.text('Şu an gösterilecek fikir yok.'), 300);
    });

    testWidgets('66 ideas: the catalog is built as it scrolls, not at once', (
      tester,
    ) async {
      await pumpPlay(
        tester,
        PlayKit(ideas: FakeDateIdeasRepository(ideas: _catalog(66))),
        const DateIdeasScreen(),
      );
      final built = find.byType(IdeaTile, skipOffstage: false);
      expect(built.evaluate().length, lessThan(30));
      // The last idea is still reachable by scrolling.
      await _scrollTo(tester, find.text('Fikir 65'), 600);
    });
  });

  group('mosaic plan', () {
    test('phones: pair, pair, wide; the invitation lands after 4', () {
      expect(ideaMosaicPlan(7, columns: 2, phone: true, lockedAt: 4), [
        [0, 1],
        [2, 3],
        'locked',
        'wide:4',
        [5, 6],
      ]);
    });

    test('wide: rows of columns stop at the invitation', () {
      expect(ideaMosaicPlan(7, columns: 3, phone: false, lockedAt: 4), [
        [0, 1, 2],
        [3],
        'locked',
        [4, 5, 6],
      ]);
    });

    test('without an invitation every idea is placed once', () {
      final plan = ideaMosaicPlan(66, columns: 2, phone: true);
      final placed = [
        for (final r in plan)
          if (r is List<int>) ...r else int.parse((r as String).substring(5)),
      ];
      expect(placed, List<int>.generate(66, (i) => i));
    });
  });

  test('retry is short: two quick tries, then the error shows', () {
    expect(dateIdeasRetry(0, const OfflineFailure()), isNotNull);
    expect(dateIdeasRetry(1, const OfflineFailure()), isNotNull);
    expect(dateIdeasRetry(2, const OfflineFailure()), isNull);
  });
}
