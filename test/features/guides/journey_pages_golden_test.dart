@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/guides/presentation/guide_screen.dart';
import 'package:atcha/features/guides/presentation/guides_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// The journeys' pages in the board's language: the list (Yolculuklar) and a
/// journey's intro, in both looks, on a small phone and at 2x text. Output:
/// `test/features/guides/goldens/journey_<name>_<device>.png`.
void main() {
  Future<void> golden(String name, AtchaDevice device) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/journey_${name}_${device.name}.png'),
  ).whenComplete(() => debugDisableShadows = true);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    AtchaDevice device = AtchaDevice.standard,
    double height = 1700,
    double textScale = 1,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
  }) async {
    await pumpPlay(
      tester,
      PlayKit.showcase()..extra = castFaces(),
      screen,
      device: device.withHeight(height),
      textScale: textScale,
      variant: variant,
      forGolden: true,
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'journey_${name}_${device.name}');
    await golden(name, device);
  }

  testWidgets('journeys', (tester) async {
    await shot(tester, 'list', const GuidesScreen(), height: 2400);
  });

  testWidgets('journeys, the light theme', (tester) async {
    await shot(
      tester,
      'list_sun',
      const GuidesScreen(),
      variant: AtchaThemeVariant.yellow,
      height: 2400,
    );
  });

  testWidgets('journeys small', (tester) async {
    await shot(
      tester,
      'list',
      const GuidesScreen(),
      device: AtchaDevice.small,
      height: 2400,
    );
  });

  testWidgets('journeys text 2x', (tester) async {
    await shot(
      tester,
      'list_text2x',
      const GuidesScreen(),
      height: 4800,
      textScale: 2,
    );
  });

  testWidgets('a journey: intro, one open', (tester) async {
    await shot(
      tester,
      'intro_open',
      const GuideScreen(guideId: 'g_gunun_sonunda'),
      height: 1140,
    );
  });

  // A tall phone (932 pt): the steps end above the button with room to
  // spare, the intro paper being left out where it would repeat the promise.
  testWidgets('a journey: intro, not begun', (tester) async {
    await shot(
      tester,
      'intro',
      const GuideScreen(guideId: 'g_kucuk_sozler'),
      height: 940,
    );
  });

  testWidgets('a journey: intro, the light theme', (tester) async {
    await shot(
      tester,
      'intro_sun',
      const GuideScreen(guideId: 'g_kucuk_sozler'),
      variant: AtchaThemeVariant.yellow,
      height: 940,
    );
  });

  testWidgets('a journey: intro, locked', (tester) async {
    await shot(
      tester,
      'intro_locked',
      const GuideScreen(guideId: 'g_bes_yil_sonra'),
      height: 1500,
    );
  });

  testWidgets('a journey: intro text 2x on a small phone', (tester) async {
    await shot(
      tester,
      'intro_text2x',
      const GuideScreen(guideId: 'g_gunun_sonunda'),
      device: AtchaDevice.small,
      height: 4600,
      textScale: 2,
    );
  });
}
