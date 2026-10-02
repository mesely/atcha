import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';

/// The register of play a family belongs to, for eyebrows.
String playModeLabel(AppLocalizations l10n, CompareMode mode) => switch (mode) {
  CompareMode.predict => l10n.playModePredict,
  CompareMode.match => l10n.playModeMatch,
  CompareMode.who => l10n.playModeWho,
};

/// Catalog text in the app's language (Turkish fallback).
String localized(BuildContext context, LocalizedText text) =>
    text.resolve(Localizations.localeOf(context).languageCode);

/// The words a round answer is shown as.
///
/// * text: as written
/// * choice / binary: the option's label
/// * scale: `4/5 · Çok`, naming the nearer end of the scale
/// * who: the person picked, by name
///
/// [answererName] gave [value]; [otherName] is the other partner.
String roundAnswerText(
  BuildContext context,
  ActivityItem item,
  AnswerValue value, {
  required String answererName,
  required String otherName,
}) {
  final l10n = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  return switch (value) {
    TextAnswer(:final text) => text,
    ChoiceAnswer(:final optionId) =>
      item.option(optionId)?.label.resolve(lang) ?? '',
    ScaleAnswer(value: final v) => _scaleText(l10n, item, v, lang),
    WhoAnswer(:final pick) => pick == WhoPick.me ? answererName : otherName,
  };
}

String _scaleText(
  AppLocalizations l10n,
  ActivityItem item,
  int value,
  String lang,
) {
  const steps = AnswerRules.scaleSteps;
  const mid = (steps + 1) / 2;
  final label = value < mid
      ? item.scaleMin?.resolve(lang)
      : value > mid
      ? item.scaleMax?.resolve(lang)
      : null;
  if (label == null || label.isEmpty) return l10n.answerScale(value, steps);
  return l10n.answerScaleWithLabel(value, steps, label);
}

/// A scenario prompt split into its situation and its question:
/// ("Bir düğünde … düştün.", "Ne yaparsın?"). Without a closing question
/// the whole prompt is the situation.
(String, String?) splitScenario(String prompt) {
  final match = RegExp(
    r'^(.*[.!…:])\s+([^.!?…]+\?)\s*$',
    dotAll: true,
  ).firstMatch(prompt.trim());
  if (match == null) return (prompt.trim(), null);
  return (match.group(1)!.trim(), match.group(2)!.trim());
}
