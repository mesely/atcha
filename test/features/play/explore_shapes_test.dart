// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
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

  testWidgets('Keşfet: medallions are topics, rectangles are things to do', (
    tester,
  ) async {
    await pumpHub(tester);
    // Round: the hero's topic and the six topics of the grid; nothing else
    // (no medallion on a link, a game or a journey).
    expect(find.byType(TopicMedal), findsNWidgets(7));
    expect(find.byType(LinkMedal), findsNothing);
    // Rectangles: every quick game row and the links to features wear the
    // same editorial tile, the same size.
    final tiles = find.byType(EditorialTile);
    expect(tiles, findsWidgets);
    for (final e in tiles.evaluate()) {
      final tile = e.widget as EditorialTile;
      expect(
        Size(tile.width, tile.height),
        EditorialTile.rowSize,
        reason: 'a row tile is always the one row size',
      );
    }
  });

  testWidgets('Keşfet: six topics are two full rows of three, centred', (
    tester,
  ) async {
    await pumpHub(tester, device: AtchaDevice.small);
    final cards = [
      for (final id in ['derin', 'eglenceli', 'romantik', 'iletisim', 'anilar'])
        tester.getRect(find.byKey(ValueKey('topic-$id'))),
    ];
    // Three across, then the next row begins; all cells one width.
    expect(cards[0].top, cards[1].top);
    expect(cards[1].top, cards[2].top);
    expect(cards[3].top, greaterThan(cards[0].top));
    expect(cards[0].width, closeTo(cards[3].width, 0.01));
    // Each row is centred on the page.
    final page = tester.getRect(find.byType(PlayScreen));
    final row1 = cards[0].left + cards[2].right;
    expect(row1, closeTo(page.left + page.right, 1));
  });

  testWidgets('Keşfet at 2x text: two topics across, names never broken', (
    tester,
  ) async {
    await pumpHub(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    final a = tester.getRect(find.byKey(const ValueKey('topic-derin')));
    final b = tester.getRect(find.byKey(const ValueKey('topic-eglenceli')));
    final c = tester.getRect(find.byKey(const ValueKey('topic-romantik')));
    expect(a.top, b.top);
    expect(c.top, greaterThan(a.top));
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

  testWidgets('before you link: three one-phone games are 2 + a full row', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SoloGamesShelf(
          games: [
            ('predict', const LocalizedText({'tr': 'Ne Kadar Benziyoruz?'})),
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
    expect(first.top, second.top);
    expect(first.width, closeTo(second.width, 0.01));
    expect(third.top, greaterThan(first.top));
    expect(third.width, closeTo(first.width * 2 + 8, 0.5));
  });

  testWidgets('Konular: the filter segment is translated, not hard-coded', (
    tester,
  ) async {
    await pumpPlay(tester, PlayKit.showcase(), const ThemesScreen());
    expect(find.text("Quiz'ler"), findsOneWidget);
    expect(find.text('Quiz'), findsNothing);
  });
}
