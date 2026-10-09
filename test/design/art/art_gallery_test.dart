@Tags(['golden'])
library;

import 'package:atcha/design/art/art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Visual review of the art library on the app's wine background. No text,
/// so the goldens don't depend on fonts.
void main() {
  const width = 400.0;

  Future<void> pumpGallery(
    WidgetTester tester,
    Widget child, {
    required double height,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = Size(width * 2, height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, height),
          devicePixelRatio: 2,
          disableAnimations: reduceMotion,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: ArtPalette.wine900,
            child: SizedBox(width: width, height: height, child: child),
          ),
        ),
      ),
    );
    // Assets and SVGs load through real async IO.
    await tester.runAsync(() async {
      for (final s in AtchaIllustration.values) {
        await AtchaScene.precache(s);
      }
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
      await precacheImage(
        const AssetImage(AtchaGrain.assetPath),
        tester.element(find.byType(ColoredBox).first),
      );
    });
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  testWidgets('objects: treatment and the whole library', (tester) async {
    const treated = [
      AtchaObject.hotBeverage,
      AtchaObject.redFlag,
      AtchaObject.birthdayCake,
      AtchaObject.camera,
    ];
    await pumpGallery(
      tester,
      height: 690,
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (i, o) in treated.indexed)
                  ArtObject(
                    o,
                    size: 88,
                    tilt: i.isEven ? -6 : 5,
                    glowColor: i == 1
                        ? ArtPalette.terracotta
                        : ArtPalette.rose300,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ArtObject(
                  AtchaObject.crown,
                  size: 64,
                  glowColor: ArtPalette.champagne,
                ),
                ArtObject(
                  AtchaObject.greenFlag,
                  size: 64,
                  tilt: 4,
                  glowColor: ArtPalette.sage,
                ),
                ArtObject(AtchaObject.envelope, size: 64, glow: false),
                ArtObject(AtchaObject.hourglass, size: 64, shadow: false),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              children: [
                for (final o in AtchaObject.values)
                  SizedBox.square(
                    dimension: 376 / 9,
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Image.asset(o.assetPath),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/art_objects.png'),
    );
  });

  testWidgets('scenes, reveal motif and reduced-motion Lottie fallbacks', (
    tester,
  ) async {
    Widget row(List<Widget> children) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: children,
    );
    const third = (width - 24 - 8) / 3;
    const half = (width - 24 - 6) / 2;
    await pumpGallery(
      tester,
      height: 1150,
      reduceMotion: true,
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row([
              for (final s in AtchaIllustration.onboarding.take(2))
                AtchaScene(s, width: half),
            ]),
            row([
              for (final s in AtchaIllustration.onboarding.skip(2))
                AtchaScene(s, width: half),
            ]),
            row([
              for (final s in const [
                AtchaIllustration.connect,
                AtchaIllustration.connected,
                AtchaIllustration.paywallHero,
              ])
                AtchaScene(s, width: third),
            ]),
            const SizedBox(height: 8),
            for (var r = 0; r < 3; r++)
              row([
                for (final s in const [
                  AtchaIllustration.emptyMemories,
                  AtchaIllustration.emptyDates,
                  AtchaIllustration.emptySavedIdeas,
                  AtchaIllustration.emptySavedAnswers,
                  AtchaIllustration.emptyHistory,
                  AtchaIllustration.emptyGames,
                  AtchaIllustration.offline,
                  AtchaIllustration.error,
                  AtchaIllustration.noResults,
                ].skip(r * 3).take(3))
                  AtchaScene(s, width: third),
              ]),
            const SizedBox(height: 8),
            row([
              for (final t in const [0.0, 0.55, 1.0])
                AtchaRevealMotif(progress: t, size: const Size(third, 76)),
            ]),
            row([
              AtchaMotifLayers.stack(
                width: third,
                youOffset: const Offset(-40, 0),
                partnerOffset: const Offset(40, 0),
                lensOpacity: 0,
                glowOpacity: 0.3,
              ),
              AtchaMotifLayers.stack(width: third),
              const Column(
                children: [
                  AtchaScene(AtchaIllustration.markIvory, width: 60),
                  AtchaScene(AtchaIllustration.markRose, width: 60),
                ],
              ),
              const SizedBox(width: 24),
            ]),
            const SizedBox(height: 8),
            row([
              for (final s in const [
                AtchaIllustration.bgOrbits,
                AtchaIllustration.bgLensGlow,
              ])
                AtchaScene(s, width: third, height: 110, fit: BoxFit.cover),
              const SizedBox(
                width: third,
                height: 110,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AtchaScene(
                      AtchaIllustration.bgHeroGlow,
                      fit: BoxFit.cover,
                      width: third,
                      height: 110,
                    ),
                    AtchaGrain(opacity: 0.3),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 8,
              children: [
                for (final a in AtchaAnimation.values) AtchaLottie(a, size: 44),
              ],
            ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/art_scenes.png'),
    );
  });

  testWidgets('animated emoji render mid-animation', (tester) async {
    await pumpGallery(
      tester,
      height: 140,
      Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 8,
          children: [
            for (final a in AtchaAnimation.values)
              AtchaLottie(
                a,
                size: 44,
                controller: const AlwaysStoppedAnimation(0.5),
              ),
          ],
        ),
      ),
    );
    expect(find.byType(Image), findsNothing);
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/art_lottie.png'),
    );
  });
}
