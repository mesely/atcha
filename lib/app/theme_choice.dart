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
