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
  group('Keşfet ideas shelf never shows a header over nothing', () {
    testWidgets('loading: a skeleton in the shelf, then the ideas', (
      tester,
    ) async {
      final ideas = FakeDateIdeasRepository()..gate = Completer<void>();
      await pumpPlay(tester, PlayKit(ideas: ideas), const PlayScreen());
      await _scrollTo(tester, find.text('Buluşma fikirleri'), 300);
      expect(find.bySemanticsLabel('Yükleniyor'), findsWidgets);
      expect(find.byType(IdeaTeaserCard), findsNothing);

      ideas.gate!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byType(IdeaTeaserCard), findsWidgets);
    });

    testWidgets('error: a sentence and a retry that recovers', (tester) async {
      final ideas = FakeDateIdeasRepository()
        ..fetchFailure = const OfflineFailure();
      await pumpPlay(tester, PlayKit(ideas: ideas), const PlayScreen());
      // Two quick automatic retries, then the error shows.
      await tester.pump(const Duration(seconds: 3));
      await _scrollTo(tester, find.text('Buluşma fikirleri yüklenemedi.'), 300);
      expect(find.byType(IdeaTeaserCard), findsNothing);

      ideas.fetchFailure = null;
      await tester.ensureVisible(find.text('Tekrar dene'));
      await tester.pump();
      await tester.tap(find.text('Tekrar dene'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Buluşma fikirleri yüklenemedi.'), findsNothing);
      expect(find.byType(IdeaTeaserCard), findsWidgets);
    });

    testWidgets('genuinely empty: says so', (tester) async {
      await pumpPlay(
        tester,
        PlayKit(ideas: FakeDateIdeasRepository(ideas: [])),
        const PlayScreen(),
      );
      await _scrollTo(
        tester,
        find.text('Şu an gösterilecek buluşma fikri yok.'),
        300,
      );
    });

    testWidgets('a failed load retries when the app comes back', (
      tester,
    ) async {
      final ideas = FakeDateIdeasRepository()
        ..fetchFailure = const OfflineFailure();
      await pumpPlay(tester, PlayKit(ideas: ideas), const PlayScreen());
      await tester.pump(const Duration(seconds: 3));
      ideas.fetchFailure = null;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      // The shelf sits below Düello and Bizim Quizimiz: scroll to build it.
      for (
        var i = 0;
        i < 20 && find.byType(IdeaTeaserCard).evaluate().isEmpty;
        i++
      ) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pump();
      }
      expect(find.byType(IdeaTeaserCard), findsWidgets);
    });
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
