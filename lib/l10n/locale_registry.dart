import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

/// How deep a language goes beyond the interface.
enum ContentDepth {
  /// The whole catalog, written (not translated) for this culture.
  full,

  /// The interface plus a curated core: the daily pool, the core games and
  /// quizzes, Kaç Kalp?, Sırala, date ideas. Grows release by release.
  core,
}

/// One language Atcha speaks. The single list of supported languages:
/// MaterialApp, the language picker, content selection and push copy all
/// read [atchaLocales]; adding a language is a row here plus its ARB file
/// and content.
@immutable
class AtchaLocale {
  const AtchaLocale({
    required this.locale,
    required this.nativeName,
    required this.englishName,
    required this.content,
  });

  final Locale locale;

  /// The name in its own language ("Türkçe", "Português (Brasil)").
  final String nativeName;
  final String englishName;
  final ContentDepth content;

  /// BCP 47 tag, also the key of localized content maps (`tr`, `pt-BR`).
  String get code => locale.toLanguageTag();
}

/// Every language Atcha has written, shelved or not. 1.1 ships Turkish only
/// (product decision); the other ARB files and content stay in the repo, and
/// bringing a language back is moving its row to [atchaLocales].
const shelvedAtchaLocales = <AtchaLocale>[
  AtchaLocale(
    locale: Locale('tr'),
    nativeName: 'Türkçe',
    englishName: 'Turkish',
    content: ContentDepth.full,
  ),
  AtchaLocale(
    locale: Locale('en'),
    nativeName: 'English',
    englishName: 'English',
    content: ContentDepth.full,
  ),
  AtchaLocale(
    locale: Locale('es'),
    nativeName: 'Español',
    englishName: 'Spanish',
    content: ContentDepth.full,
  ),
  AtchaLocale(
    locale: Locale('pt', 'BR'),
    nativeName: 'Português (Brasil)',
    englishName: 'Portuguese (Brazil)',
    content: ContentDepth.full,
  ),
  AtchaLocale(
    locale: Locale('de'),
    nativeName: 'Deutsch',
    englishName: 'German',
    content: ContentDepth.core,
  ),
  AtchaLocale(
    locale: Locale('fr'),
    nativeName: 'Français',
    englishName: 'French',
    content: ContentDepth.core,
  ),
  AtchaLocale(
    locale: Locale('uk'),
    nativeName: 'Українська',
    englishName: 'Ukrainian',
    content: ContentDepth.core,
  ),
];

/// The languages the interface exposes: Turkish only in 1.1.
final atchaLocales = <AtchaLocale>[
  for (final l in shelvedAtchaLocales)
    if (l.locale.languageCode == 'tr') l,
];

/// Turkish whatever the phone's language is (1.1 is Turkish only).
const fallbackLocale = Locale('tr');

/// The languages MaterialApp is told about, in registry order.
final supportedAtchaLocales = [for (final l in atchaLocales) l.locale];

/// The registry entry for [locale] (language match; any Portuguese is our
/// Brazilian Portuguese), or null when Atcha does not speak it.
AtchaLocale? atchaLocaleFor(Locale? locale) {
  if (locale == null) return null;
  for (final l in atchaLocales) {
    if (l.locale.languageCode == locale.languageCode) return l;
  }
  return null;
}

/// The registry entry for a stored tag (`tr`, `pt-BR`, `pt_BR`).
AtchaLocale? atchaLocaleForTag(String? tag) {
  if (tag == null || tag.isEmpty) return null;
  return atchaLocaleFor(Locale(tag.split(RegExp('[-_]')).first));
}

/// First run and "follow the phone": the device language when we speak it,
/// otherwise English.
Locale resolveAtchaLocale(Locale? device, [Iterable<Locale>? _]) =>
    atchaLocaleFor(device)?.locale ?? fallbackLocale;

/// The content key for [locale] (`tr` while Turkish is the only exposed language).
String contentLanguage(Locale locale) =>
    (atchaLocaleFor(locale)?.locale ?? fallbackLocale).toLanguageTag();

/// The interface strings of every language Atcha speaks. Layouts that keep
/// room for words measure against all of them, so a screen has one
/// geometry whatever language the reader picked.
final List<AppLocalizations> everyAtchaL10n = [
  for (final l in supportedAtchaLocales) lookupAppLocalizations(l),
];

/// Interface strings outside a widget tree (pure helpers, notifications).
AppLocalizations l10nForTag(String? tag) =>
    lookupAppLocalizations(atchaLocaleForTag(tag)?.locale ?? fallbackLocale);

/// Content fallback: the reader's language, then English, then Turkish
/// (Atcha's source language), then anything there is. Never a raw key and
/// never a mix of languages within one text.
String resolveContent(Map<String, String> values, String language) {
  if (values.isEmpty) return '';
  final base = language.split(RegExp('[-_]')).first;
  return values[language] ??
      values[base] ??
      (base == 'pt' ? values['pt-BR'] ?? values['pt'] : null) ??
      values['en'] ??
      values['tr'] ??
      values.values.first;
}
