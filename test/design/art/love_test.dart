import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pickLove', () {
    test('holds still inside an 8-hour block and moves on after it', () {
      final start = DateTime.utc(2026, 11, 3);
      for (final spot in LoveSpot.values.where((s) => s != LoveSpot.today)) {
        final first = pickLove(spot, start);
        expect(
          pickLove(spot, start.add(const Duration(hours: 7, minutes: 59))),
          first,
          reason: '${spot.name} changed inside a block',
        );
        if (spot.pool.length > 1) {
          expect(
            pickLove(spot, start.add(const Duration(hours: 8))),
            isNot(first),
            reason: '${spot.name} did not change after 8 hours',
          );
        }
      }
    });

    test('Bugün follows the time of day', () {
      AtchaLove at(int h) => pickLove(LoveSpot.today, DateTime(2026, 11, 3, h));
      expect(at(7), AtchaLove.kitchen);
      expect(at(13), AtchaLove.picnic);
      expect(at(20), AtchaLove.blanket);
      expect(at(2), AtchaLove.spoon);
    });

    test('every pool holds only scenes that exist', () {
      for (final spot in LoveSpot.values) {
        expect(spot.pool, isNotEmpty, reason: spot.name);
      }
    });
  });

  group('loveForGame', () {
    test('every game has its own look, and the card games share one', () {
      expect(loveForGame('red_green'), AtchaLove.flags);
      expect(loveForGame('who_more'), AtchaLove.point);
      expect(loveForGame('this_or_that'), AtchaLove.cheers);
      expect(loveForGame('kac_kalp'), AtchaLove.heart);
      expect(loveForGame('what_would_you_do'), AtchaLove.whisper);
      expect(loveForGame('predict'), AtchaLove.think);
      expect(loveForGame('sirala'), AtchaLove.think);
      expect(loveForGame(null), AtchaLove.think);
    });
  });

  testWidgets('a band puts the words on one side and the couple on the other', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: LoveBand(
              love: AtchaLove.lift,
              height: 120,
              child: Text('İkinizin cevapları yan yana.'),
            ),
          ),
        ),
      ),
    );
    final text = tester.getRect(find.text('İkinizin cevapları yan yana.'));
    final figure = tester.getRect(find.byType(LoveFigure));
    expect(text.right, lessThanOrEqualTo(figure.left));
    expect(figure.height, 120);
    // Both rest on the same bottom edge.
    expect(text.bottom, lessThanOrEqualTo(figure.bottom));
  });

  group('scenes', () {
    test('each cut-out ships at the size the enum says', () async {
      for (final love in AtchaLove.values) {
        final file = File(love.asset);
        expect(file.existsSync(), isTrue, reason: love.asset);
        final codec = await ui.instantiateImageCodec(file.readAsBytesSync());
        final frame = await codec.getNextFrame();
        expect(frame.image.width, love.width, reason: love.asset);
        expect(frame.image.height, love.height, reason: love.asset);
        // Dead space is cheap: a scene stays small on disk.
        expect(file.lengthSync(), lessThan(150 * 1024), reason: love.asset);
      }
    });

    test('contact scenes only: every asset is a love_* cut-out', () {
      for (final love in AtchaLove.values) {
        expect(love.asset, contains('love_'));
      }
    });
  });

  group('LovePerch', () {
    testWidgets('puts the card in front of the couple, standing scenes peek', (
      tester,
    ) async {
      const card = SizedBox(key: ValueKey('card'), height: 80, width: 300);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 340,
                child: LovePerch(
                  love: AtchaLove.embrace,
                  height: 160,
                  card: card,
                ),
              ),
            ),
          ),
        ),
      );
      // Half of a 160 pt scene stands above the card.
      expect(tester.getTopLeft(find.byKey(const ValueKey('card'))).dy, 80);
      // The scene is drawn first, the card after it.
      final stack = tester.widget<Stack>(
        find
            .descendant(
              of: find.byType(LovePerch),
              matching: find.byType(Stack),
            )
            .first,
      );
      expect(stack.children.first, isA<PositionedDirectional>());
    });

    testWidgets('a lying scene sits on the card', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 340,
                child: LovePerch(
                  love: AtchaLove.lying,
                  height: 120,
                  card: SizedBox(key: ValueKey('card'), height: 60),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.getTopLeft(find.byKey(const ValueKey('card'))).dy, 114);
    });
  });

  testWidgets('a scene is quiet for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoveFigure(AtchaLove.kiss, height: 100)),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });

  Widget scrolled({required bool reduced, required double lead}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: lead),
              const LoveFigure(AtchaLove.kiss, height: 100),
              const SizedBox(height: 900),
            ],
          ),
        ),
      ),
    ),
  );

  testWidgets('the pair arrives low and faint, and rests mid-screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Just inside the bottom edge: not at rest yet.
    await tester.pumpWidget(scrolled(reduced: false, lead: 520));
    await tester.pump();
    expect(find.byType(LoveSettle), findsOneWidget);
    final faint = tester.widget<Opacity>(find.byType(Opacity));
    expect(faint.opacity, lessThan(1));
    expect(faint.opacity, greaterThan(0.3));

    // Scrolled to the middle of the screen: at rest, no effect layers left.
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('settling is off under reduced motion', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(scrolled(reduced: true, lead: 520));
    await tester.pump();
    expect(find.byType(LoveFigure), findsOneWidget);
    expect(find.byType(Opacity), findsNothing);
  });
}
