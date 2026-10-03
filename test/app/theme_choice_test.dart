import 'package:atcha/app/theme_choice.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/design/design.dart';
import 'package:flutter/widgets.dart' show Brightness;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<(ProviderContainer, SharedPreferences)> container([
    Map<String, Object> stored = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    return (c, prefs);
  }

  test('red by default; an unknown stored value falls back to red', () async {
    final (c, _) = await container();
    expect(c.read(themeChoiceProvider), AtchaThemeVariant.red);
    final (c2, _) = await container({themeChoiceKey: 'purple'});
    expect(c2.read(themeChoiceProvider), AtchaThemeVariant.red);
  });

  test('choosing yellow applies at once and is kept on the device', () async {
    final (c, prefs) = await container();
    c.read(themeChoiceProvider.notifier).choose(AtchaThemeVariant.yellow);
    expect(c.read(themeChoiceProvider), AtchaThemeVariant.yellow);
    expect(prefs.getString(themeChoiceKey), 'yellow');

    final (next, _) = await container({themeChoiceKey: 'yellow'});
    expect(next.read(themeChoiceProvider), AtchaThemeVariant.yellow);
  });

  test('each theme builds its own roles: red is a deep world with light '
      'words, yellow a light world with deep words', () {
    final red = buildAtchaTheme().extension<AtchaColors>()!;
    final yellow = buildAtchaTheme(AtchaThemeVariant.yellow)
        .extension<AtchaColors>()!;
    expect(red.isLight, isFalse);
    expect(yellow.isLight, isTrue);
    expect(
      red.textPrimary.computeLuminance(),
      greaterThan(red.backgroundPrimary.computeLuminance()),
    );
    expect(
      yellow.textPrimary.computeLuminance(),
      lessThan(yellow.backgroundPrimary.computeLuminance()),
    );
    expect(
      buildAtchaTheme(AtchaThemeVariant.yellow).brightness,
      Brightness.light,
    );
  });
}
