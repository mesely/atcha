import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/preferences.dart';
import '../design/tokens.dart';

/// Where the chosen theme is kept on the device.
const themeChoiceKey = 'design.theme';

/// The theme this device shows: red (night wine, the default) or yellow
/// (golden hour). A personal display choice: stored on the device only,
/// never sent to the server or shown to the partner.
final themeChoiceProvider =
    NotifierProvider<ThemeChoiceController, AtchaThemeVariant>(
      ThemeChoiceController.new,
    );

class ThemeChoiceController extends Notifier<AtchaThemeVariant> {
  @override
  AtchaThemeVariant build() => AtchaThemeVariant.fromKey(
    ref.read(sharedPreferencesProvider).getString(themeChoiceKey),
  );

  void choose(AtchaThemeVariant variant) {
    if (variant == state) return;
    state = variant;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(themeChoiceKey, variant.key),
    );
  }
}

/// Where "Sahnelerde Hilo & Selo" is kept on the device.
const sceneFiguresKey = 'design.scene_figures';

/// Scenes with the Hilo & Selo pair (the default) or without figures: the
/// same places drawn with the board's paper objects, for couples who would
/// rather not see a pair standing in for them. Device only, like the theme.
final sceneFiguresProvider = NotifierProvider<SceneFiguresController, bool>(
  SceneFiguresController.new,
);

class SceneFiguresController extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(sceneFiguresKey) ?? true;

  void set(bool figures) {
    if (figures == state) return;
    state = figures;
    unawaited(
      ref.read(sharedPreferencesProvider).setBool(sceneFiguresKey, figures),
    );
  }
}
