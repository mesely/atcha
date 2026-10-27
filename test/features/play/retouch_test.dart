// Keşfet 1.1 retouch: the time question is three full-width rows, journeys and
// date ideas are quiet doors (not shelves served to you), the topics alternate
// oval and square with painted stars, and a topic's page is a few decks you
// start in one tap.
import 'package:atcha/design/design.dart';
import 'package:atcha/features/guides/presentation/guides_screen.dart';
import 'package:atcha/features/play/domain/explore_time.dart';
import 'package:atcha/features/play/presentation/hub/atolye_looks.dart';
import 'package:atcha/features/play/presentation/hub/explore_time_chips.dart';
import 'package:atcha/features/play/presentation/hub/hub_cards.dart';
import 'package:atcha/features/play/presentation/hub/hub_sections.dart';
import 'package:atcha/features/play/presentation/hub/topic_decks.dart';
import 'package:atcha/features/play/presentation/hub/topic_tiles.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/theme_screen.dart';
import 'package:atcha/features/play/presentation/together_places_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/board_shot.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> pumpHub(WidgetTester tester) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const PlayScreen(),
      device: AtchaDevice.standard.withHeight(3600),
    );
    await settle(tester);
  }

  group('the time question', () {
    testWidgets('is asked for the day and answered by three full-width rows', (
      tester,
    ) async {
      await pumpHub(tester);
      expect(
        find.text('Bugün birbiriniz için ne kadar vaktiniz var?'),
        findsOneWidget,
      );
      for (final t in ExploreTime.values) {
        expect(find.byKey(ValueKey('explore-time-${t.name}')), findsOneWidget);
      }
      expect(find.text('Bugün yoğunum'), findsOneWidget);
      expect(find.text('Dengeli bir gün'), findsOneWidget);
      expect(find.text('Bugün tamamen partnerimin olabilirim'), findsOneWidget);
      // Rows, not chips: each takes the width of the page between its gutters.
      final widths = {
        for (final t in ExploreTime.values)
          tester.getSize(find.byKey(ValueKey('explore-time-${t.name}'))).width,
      };
      expect(widths, hasLength(1));
      expect(widths.single, greaterThan(300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a row is chosen with one tap and stays chosen', (
      tester,
    ) async {
      await pumpHub(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PlayScreen)),
      );
      expect(container.read(exploreTimeProvider), ExploreTime.balanced);
      await tester.tap(find.byKey(const ValueKey('explore-time-free')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(container.read(exploreTimeProvider), ExploreTime.free);
      await tester.tap(find.byKey(const ValueKey('explore-time-busy')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(container.read(exploreTimeProvider), ExploreTime.busy);
    });
  });

  group('Keşfet shows the suggested thing, not shelves', () {
    testWidgets('one suggestion in full and one button to the page', (
      tester,
    ) async {
      await pumpHub(tester);
      // The suggestion is the page's own; every journey and idea is behind
      // the button.
      expect(find.byKey(const ValueKey('explore-suggestion')), findsOneWidget);
      expect(find.byKey(const ValueKey('explore-places')), findsOneWidget);
      expect(find.text('Yolculuklar ve buluşma fikirleri'), findsOneWidget);
      expect(find.byKey(const ValueKey('explore-journeys')), findsNothing);
      expect(find.byKey(const ValueKey('explore-ideas')), findsNothing);
      // No journey shelf, no idea plates.
      expect(find.byType(GuideCard), findsNothing);
      expect(find.byType(IdeaTeaserCard), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the whole page is built at once: nothing arrives late', (
      tester,
    ) async {
      await pumpHub(tester);
      // The last things on the page exist before anyone has scrolled.
      expect(
        find.byKey(const ValueKey('explore-capsule'), skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('explore-ask'), skipOffstage: false),
        findsOneWidget,
      );
    });
  });

  group('the topics', () {
    testWidgets('alternate oval and square, and the deepest come first', (
      tester,
    ) async {
      await pumpHub(tester);
      final tiles = [
        for (final e in find.byType(TopicTile).evaluate())
          e.widget as TopicTile,
      ];
      expect(tiles.length, greaterThan(4));
      for (final (i, t) in tiles.indexed) {
        expect(t.shape, i.isEven ? TopicShape.pill : TopicShape.rounded);
      }
      // The showcase's deepest bond is İletişim (40 answered together).
      expect(tiles.first.pack.id, 'iletisim');
    });

    test('the cut at an index is an oval, then a square, then an oval', () {
      expect(
        [for (var i = 0; i < 4; i++) TopicTile.shapeAt(i)],
        [
          TopicShape.pill,
          TopicShape.rounded,
          TopicShape.pill,
          TopicShape.rounded,
        ],
      );
    });

    testWidgets('every star is painted: five on each tile, lit or not', (
      tester,
    ) async {
      await pumpHub(tester);
      final tiles = find.byType(TopicTile).evaluate().length;
      expect(find.byType(PaintedStar), findsAtLeast(tiles * 5));
      final lit = [
        for (final e in find.byType(PaintedStar).evaluate())
          (e.widget as PaintedStar).lit,
      ];
      expect(lit, contains(true));
      expect(lit, contains(false));
    });
  });

  group('a topic is a few decks', () {
    Future<void> pumpTopic(WidgetTester tester) async {
      await pumpPlay(
        tester,
        PlayKit.showcase(),
        const ThemeScreen(packId: 'kayin_aile'),
        device: AtchaDevice.standard.withHeight(3600),
      );
      await settle(tester);
    }

    testWidgets('each deck has one start and a way to choose', (tester) async {
      await pumpTopic(tester);
      expect(find.byType(TopicDeck), findsAtLeast(1));
      expect(find.text('Rastgele başla'), findsAtLeast(1));
      expect(find.text('Kendim seçeyim'), findsAtLeast(1));
      // Not a long list of rows to choose among.
      expect(find.byType(DeckPickRow), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('quizzes and games are one deck, not two', (tester) async {
      await pumpTopic(tester);
      expect(find.byKey(const ValueKey('deck-games')), findsOneWidget);
      expect(find.byKey(const ValueKey('deck-quizzes')), findsNothing);
      expect(find.text('Quizler'), findsNothing);
    });

    testWidgets('"Kendim seçeyim" opens the deck to pick from', (tester) async {
      await pumpTopic(tester);
      await tester.tap(find.text('Kendim seçeyim').first);
      await settle(tester);
      expect(find.text('Hangisini oynayalım?'), findsOneWidget);
      expect(find.byType(DeckPickRow), findsAtLeast(2));
    });
  });

  group('Yolculuklar ve buluşma fikirleri', () {
    testWidgets('journeys first, the ideas behind a chip', (tester) async {
      await pumpPlay(tester, PlayKit.showcase(), const TogetherPlacesScreen());
      await settle(tester);
      expect(find.byKey(const ValueKey('places-tab-journeys')), findsOneWidget);
      expect(find.byKey(const ValueKey('places-tab-ideas')), findsOneWidget);
      // Two equal halves that fill the row, under a one-line title.
      final a = tester.getSize(
        find.byKey(const ValueKey('places-tab-journeys')),
      );
      final b = tester.getSize(find.byKey(const ValueKey('places-tab-ideas')));
      expect(a.width, closeTo(b.width, 1));
      expect(a.width + b.width, greaterThan(300));
      expect(find.text('Birlikte'), findsOneWidget);
      // The items are in classes, each with its own header.
      expect(find.byType(AtSectionHeader), findsAtLeast(1));
      final journeyRows = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('places-journey-'),
      );
      final ideaRows = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('places-idea-'),
      );
      expect(journeyRows, findsAtLeast(1));
      expect(ideaRows, findsNothing);
      await boardShot(tester, 'places-journeys');
      await tester.tap(find.byKey(const ValueKey('places-tab-ideas')));
      await settle(tester);
      await boardShot(tester, 'places-ideas');
      expect(ideaRows, findsAtLeast(1));
      expect(journeyRows, findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Yolculuklar', () {
    testWidgets('what you finished waits at the end, not among the rest', (
      tester,
    ) async {
      await pumpPlay(tester, PlayKit.showcase(), const GuidesScreen());
      await settle(tester);
      // The page is a long lazy list: walk down to the end of it.
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Tamamladıklarınız'),
        500,
        scrollable: scrollable,
      );
      expect(find.text('Tamamladıklarınız'), findsOneWidget);
      // "Üç güzel şey" was finished together: it is under that header.
      await tester.scrollUntilVisible(
        find.text('Üç güzel şey'),
        200,
        scrollable: scrollable,
      );
      final header = tester.getTopLeft(find.text('Tamamladıklarınız')).dy;
      final done = tester.getTopLeft(find.text('Üç güzel şey')).dy;
      expect(done, greaterThan(header));
    });
  });
}
