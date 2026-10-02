import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../question/domain/activity_item.dart';

/// The register of play a family belongs to, for eyebrows.
String playModeLabel(AppLocalizations l10n, CompareMode mode) => switch (mode) {
  CompareMode.predict => l10n.playModePredict,
  CompareMode.match => l10n.playModeMatch,
  CompareMode.who => l10n.playModeWho,
};

/// Catalog text in the app's language (Turkish fallback).
String localized(BuildContext context, LocalizedText text) =>
    text.resolve(Localizations.localeOf(context).languageCode);
