@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/theme_screen.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import 'play_test_harness.dart';

/// The pages around Keşfet in the new language: the topics, one topic, a game
/// with its topic choice (the journeys have their own: `journey_*` in
/// test/features/guides). Output:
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
    await shot(tester, 'themes', const ThemesScreen());
  });

  testWidgets('topics small', (tester) async {
    await shot(
      tester,
      'themes',
      const ThemesScreen(),
      device: AtchaDevice.small,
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
    await shot(
      tester,
      'theme',
      const ThemeScreen(packId: 'iletisim'),
      height: 1350,
    );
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

  testWidgets('a game with its topic choice', (tester) async {
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      const GameScreen(gameTypeId: 'predict'),
      device: AtchaDevice.standard.withHeight(1250),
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
