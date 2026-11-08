import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/atolye/atolye.dart' show AtStage;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  loveInStageTests();
  group('pickLove', () {
    test('a game or a topic keeps its scene inside an 8-hour block', () {
      final start = DateTime.utc(2026, 11, 3);
      for (final spot in LoveSpot.values.where((s) => !s.random)) {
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

    test(
      'a decoration is rolled from every scene that fits, and holds still',
      () {
        final now = DateTime.utc(2026, 11, 3);
        for (final spot in LoveSpot.values.where((s) => s.random)) {
          final scene = pickLove(spot, now);
          expect(decorScenes(spot.fit), contains(scene), reason: spot.name);
          // The same scene however often it is asked and whatever the hour...
          expect(pickLove(spot, now), scene, reason: spot.name);
          expect(pickLove(spot, now.add(const Duration(days: 3))), scene);
        }
      },
    );

    test('rolled again, a place never shows the scene it showed last', () {
      final now = DateTime.utc(2026, 11, 3);
      for (final spot in [LoveSpot.today, LoveSpot.exploreEnd, LoveSpot.us]) {
        var last = pickLove(spot, now);
        final seen = <AtchaLove>{last};
        for (var i = 0; i < 40; i++) {
          loveReroll();
          final next = pickLove(spot, now);
          expect(next, isNot(last), reason: '${spot.name} repeated');
          seen.add(next);
          last = next;
        }
        // It wanders over the library (40 rolls of a pool of 40-odd scenes).
        expect(seen.length, greaterThan(15), reason: spot.name);
      }
    });

    test(
      'no two places show the same scene at once when they can avoid it',
      () {
        final now = DateTime.utc(2026, 11, 3);
        for (var i = 0; i < 30; i++) {
          loveReroll();
          final shown = [
            for (final spot in [
              LoveSpot.today,
              LoveSpot.exploreEnd,
              LoveSpot.us,
              LoveSpot.week,
            ])
              pickLove(spot, now),
          ];
          expect(shown.toSet().length, shown.length, reason: '$shown');
        }
      },
    );

    test('the slim places (the nav shelf) only get slim standing scenes', () {
      expect(LoveSpot.dayDone.fit, LoveFit.slim);
      for (final scene in decorScenes(LoveFit.slim)) {
        expect(scene.rests, isFalse, reason: scene.name);
        expect(scene.aspect, lessThanOrEqualTo(.6), reason: scene.name);
      }
      expect(decorScenes(LoveFit.slim).length, greaterThan(10));
    });

    test('the flags scene belongs to the flag game alone', () {
      for (final fit in LoveFit.values) {
        expect(decorScenes(fit), isNot(contains(AtchaLove.flags)));
      }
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

/// A scene of the dice, in an arch: every one of them fits the arch, whatever
/// its shape, and is never cut off by it.
void loveInStageTests() {
  group('LoveInStage', () {
    for (final (name, archWidth, height) in [
      ('the Biz arch on a phone', 202.0, 190.0),
      ('the Biz arch on the narrowest phone', 150.0, 190.0),
      ('the empty Konuş arch', 210.0, 250.0),
    ]) {
      testWidgets('every scene fits $name', (tester) async {
        for (final scene in decorScenes()) {
          loveRollOverride = (spot, pool) => scene;
          loveResetRolls();
          await tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: AtStage(
                  arch: true,
                  width: archWidth,
                  height: height,
                  sceneHeightFactor: .84,
                  scene: LoveInStage(
                    LoveSpot.us,
                    height: height * .84,
                    width: archWidth - 28,
                  ),
                ),
              ),
            ),
          );
          final stage = tester.getRect(find.byType(AtStage));
          final image = tester.getRect(find.byType(Image));
          expect(
            image.width,
            lessThanOrEqualTo(archWidth - 27),
            reason: '${scene.name} is wider than the arch',
          );
          expect(image.left, greaterThanOrEqualTo(stage.left));
          expect(image.right, lessThanOrEqualTo(stage.right));
          expect(image.height, lessThanOrEqualTo(height * .84 + .01));
        }
        loveRollOverride = null;
      });
    }
  });
}
