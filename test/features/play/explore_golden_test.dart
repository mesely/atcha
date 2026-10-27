@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/guides/presentation/guide_screen.dart';
import 'package:atcha/features/guides/presentation/guides_screen.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/theme_screen.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import 'play_test_harness.dart';

/// The pages around Keşfet in the new language: the topics, one topic, the
/// journeys (list and intro), a game with its topic choice. Output:
/// `test/features/play/goldens/explore_<name>_<device>.png`.
void main() {
  Future<void> golden(String name, AtchaDevice device) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/explore_${name}_${device.name}.png'),
  ).whenComplete(() => debugDisableShadows = true);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    AtchaDevice device = AtchaDevice.standard,
    double height = 1700,
    double textScale = 1,
    Brightness brightness = Brightness.light,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    PlayKit? kit,
  }) async {
    await pumpPlay(
      tester,
      kit ?? PlayKit.showcase(),
      screen,
      device: device.withHeight(height),
      textScale: textScale,
      brightness: brightness,
      variant: variant,
      forGolden: true,
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    await golden(name, device);
  }

  testWidgets('topics', (tester) async {
    await shot(tester, 'themes', const ThemesScreen(), height: 2600);
  });

  testWidgets('topics small', (tester) async {
    await shot(
      tester,
      'themes',
      const ThemesScreen(),
      device: AtchaDevice.small,
      height: 2600,
    );
  });

  testWidgets('topics text 2x', (tester) async {
    await shot(
      tester,
      'themes_text2x',
      const ThemesScreen(),
      height: 5200,
      textScale: 2,
    );
  });

  testWidgets('a topic', (tester) async {
    await shot(tester, 'theme', const ThemeScreen(packId: 'iletisim'));
  });

  testWidgets('a topic, the light theme', (tester) async {
    await shot(
      tester,
      'theme_sun',
      const ThemeScreen(packId: 'iletisim'),
      variant: AtchaThemeVariant.yellow,
    );
  });

  testWidgets('a topic text 2x', (tester) async {
    await shot(
      tester,
      'theme_text2x',
      const ThemeScreen(packId: 'iletisim'),
      height: 3200,
      textScale: 2,
    );
  });

  testWidgets('journeys', (tester) async {
    await shot(tester, 'guides', const GuidesScreen(), height: 2400);
  });

  testWidgets('journeys, the light theme', (tester) async {
    await shot(
      tester,
      'guides_sun',
      const GuidesScreen(),
      variant: AtchaThemeVariant.yellow,
      height: 2400,
    );
  });

  testWidgets('journeys small', (tester) async {
    await shot(
      tester,
      'guides',
      const GuidesScreen(),
      device: AtchaDevice.small,
      height: 2400,
    );
  });

  testWidgets('journeys text 2x', (tester) async {
    await shot(
      tester,
      'guides_text2x',
      const GuidesScreen(),
      height: 4800,
      textScale: 2,
    );
  });

  testWidgets('a journey: intro, one open', (tester) async {
    await shot(
      tester,
      'guide_open',
      const GuideScreen(guideId: 'g_gunun_sonunda'),
      height: 1900,
    );
  });

  testWidgets('a journey: intro, not begun', (tester) async {
    await shot(
      tester,
      'guide',
      const GuideScreen(guideId: 'g_kucuk_sozler'),
      height: 1900,
    );
  });

  testWidgets('a game with its topic choice', (tester) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const GameScreen(gameTypeId: 'predict'),
      device: AtchaDevice.standard.withHeight(1500),
      forGolden: true,
    );
    await settle(tester);
    await tester.tap(find.text('Konu'));
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await golden('game', AtchaDevice.standard);
  });

  testWidgets('"Neden bu?"', (tester) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const PlayScreen(),
      forGolden: true,
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('bond-why')));
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await golden('why', AtchaDevice.standard);
  });
}
