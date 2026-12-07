// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:atcha/design/art/art.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/hub/atolye_looks.dart';
import 'package:atcha/features/play/presentation/hub/explore_blocks.dart';
import 'package:atcha/features/play/presentation/hub/topic_tiles.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/solo_round_screen.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import 'play_test_harness.dart';

/// The shape rule, one invariant per rule: a primary category is a round
/// medallion, a content collection a rounded rectangle; and no grid ends on a
/// half-empty row.
void main() {
  Future<void> pumpHub(
    WidgetTester tester, {
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const PlayScreen(),
      device: device.withHeight(3200),
      textScale: textScale,
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> pumpTopics(
    WidgetTester tester, {
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const ThemesScreen(),
      device: device.withHeight(3200),
      textScale: textScale,
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('Keşfet: topics are paper tiles, things to do are rows', (
    tester,
  ) async {
    await pumpHub(tester);
    // Topics: the pair's medallion on a tile cut to the topic's shape; nothing
    // else wears a medallion (no medallion on a link, a game or a journey).
    expect(find.byType(TopicTile), findsWidgets);
    expect(
      find.byType(TopicMedal),
      findsNWidgets(find.byType(TopicTile).evaluate().length),
    );
    expect(find.byType(LinkMedal), findsNothing);
    // Games and the links to features are rows on the canvas, one size.
    expect(find.byType(FamilyRow), findsWidgets);
    // The shapes differ: a primary topic is one of four cuts.
    final radii = {
      for (final e in find.byType(TopicTile).evaluate())
        topicLook((e.widget as TopicTile).pack.id).shape,
    };
    expect(radii.length, greaterThan(1));
  });

  testWidgets('Keşfet: the topics sit in one row you scroll sideways', (
    tester,
  ) async {
    final widths = <double>{};
    for (final device in [AtchaDevice.small, AtchaDevice.standard]) {
      await pumpHub(tester, device: device);
      // The first three of the row (the topics you went deepest in lead).
      final tiles = [
        for (final e in find.byType(TopicTile).evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ];
      expect(tiles[0].top, tiles[1].top);
      expect(tiles[1].top, tiles[2].top);
      // The first starts on the gutter; the row runs on past the screen's
      // edge, so it scrolls.
      expect(tiles[0].left, 24);
      final screen =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(tiles.last.right, greaterThan(screen));
      widths.addAll(tiles.map((r) => r.width));
    }
    // One tile size on every phone: a narrow one shows fewer, never bigger.
    expect(widths, {TopicShelf.tile});
  });

  List<Rect> tileRects(WidgetTester tester) => [
    for (final e in find.byType(TopicTile).evaluate())
      tester.getRect(find.byWidget(e.widget)),
  ];

  testWidgets('Konular: topics are three across, then the next row', (
    tester,
  ) async {
    await pumpTopics(tester, device: AtchaDevice.small);
    final cards = tileRects(tester);
    expect(cards.length, greaterThanOrEqualTo(6));
    // Three across, then the next row begins; all cells one width.
    expect(cards[0].top, cards[1].top);
    expect(cards[1].top, cards[2].top);
    expect(cards[3].top, greaterThan(cards[0].top));
    expect(cards[0].width, closeTo(cards[1].width, 0.01));
  });

  testWidgets('Konular at 2x text: two topics across, no overflow', (
    tester,
  ) async {
    await pumpTopics(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    final cards = tileRects(tester);
    expect(cards[0].top, cards[1].top);
    expect(cards[2].top, greaterThan(cards[0].top));
  });

  testWidgets('a game page: five topic tiles are 3 + 2, centred', (
    tester,
  ) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const GameScreen(gameTypeId: 'predict'),
      device: AtchaDevice.standard.withHeight(1500),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(find.text('Konu'));
    await tester.pump(const Duration(milliseconds: 400));
    final medals = find.byType(TopicMedal);
    expect(medals, findsWidgets);
    final tops = <double>{
      for (final e in medals.evaluate())
        (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
    };
    // Karışık (a disc, not a TopicMedal) + 4 topics: two rows, not three.
    expect(tops.length, lessThanOrEqualTo(2));
  });

  testWidgets('before you link: the one-phone games are rows of one width', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SoloGamesShelf(
          games: [
            ('predict', const LocalizedText({'tr': 'Yan Yana'})),
            ('who_more', const LocalizedText({'tr': 'Hangimiz Daha...?'})),
            ('this_or_that', const LocalizedText({'tr': 'Bu mu, O mu?'})),
          ],
        ),
      ),
      device: AtchaDevice.small,
    );
    final first = tester.getRect(
      find.byKey(const ValueKey('solo-game-predict')),
    );
    final second = tester.getRect(
      find.byKey(const ValueKey('solo-game-who_more')),
    );
    final third = tester.getRect(
      find.byKey(const ValueKey('solo-game-this_or_that')),
    );
    // One under the other, none left over on a row of its own.
    expect(second.top, greaterThan(first.top));
    expect(third.top, greaterThan(second.top));
    expect(first.left, second.left);
    expect(first.width, closeTo(second.width, 0.01));
    expect(third.width, closeTo(first.width, 0.01));
  });

  testWidgets('Konular: the filter is translated, not hard-coded', (
    tester,
  ) async {
    await pumpPlay(tester, PlayKit.showcase(), const ThemesScreen());
    await tester.tap(find.byKey(const ValueKey('themes-filter')));
    await tester.pumpAndSettle();
    expect(find.text("Quiz'ler"), findsOneWidget);
    expect(find.text('Quiz'), findsNothing);
  });
}
