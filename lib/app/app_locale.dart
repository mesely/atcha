import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/preferences.dart';
import '../l10n/locale_registry.dart';

/// Where an explicit language choice is kept: on the device, outside the
/// session, so signing out or in never switches the language.
const appLocaleKey = 'app.locale';

/// The language chosen in Ayarlar, or null to follow the phone.
final appLocaleProvider = NotifierProvider<AppLocaleController, Locale?>(
  AppLocaleController.new,
);

class AppLocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => atchaLocaleForTag(
    ref.read(sharedPreferencesProvider).getString(appLocaleKey),
  )?.locale;

  /// Pins [locale] (null: follow the phone again).
  Future<void> set(Locale? locale) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final chosen = atchaLocaleFor(locale)?.locale;
    state = chosen;
    if (chosen == null) {
      await prefs.remove(appLocaleKey);
    } else {
      await prefs.setString(appLocaleKey, chosen.toLanguageTag());
    }
  }
}

/// The language the app shows right now: the explicit choice, else the
/// phone's language when Atcha speaks it, else English.
final effectiveLocaleProvider = Provider<Locale>(
  (ref) =>
      ref.watch(appLocaleProvider) ??
      resolveAtchaLocale(PlatformDispatcher.instance.locale),
);

/// The content language tag for the server (`tr`, `pt-BR`, …).
final contentLanguageProvider = Provider<String>(
  (ref) => contentLanguage(ref.watch(effectiveLocaleProvider)),
);
