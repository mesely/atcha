import 'package:flutter/widgets.dart';

import '../../../core/text/tr_case.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../question/domain/activity_item.dart';
import '../../question/domain/answer_rules.dart';
import '../../question/presentation/widgets/hearts_rank.dart';

/// The register of play a family belongs to, for eyebrows.
String playModeLabel(AppLocalizations l10n, CompareMode mode) => switch (mode) {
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
    ScaleAnswer(value: final v) =>
      item.hearts
          ? '${heartsGlyphs(v)}  ${heartsLabel(context, v)}'
          : _scaleText(l10n, item, v, lang),
    WhoAnswer(:final pick) => pick == WhoPick.me ? answererName : otherName,
    RankAnswer(:final order) => rankText(item, order, lang),
  };
}

/// The wording about the partner with their name in place of "partnerin",
/// in the right Turkish case ("Bora'nın", "Ada'ya"…). Other languages and
/// a missing name keep the wording as it is.
String personalizePrompt(String text, String partnerName, String lang) {
  final name = partnerName.trim();
  if (lang != 'tr' || name.isEmpty) return text;
  var out = text;
  // Longest first: "partnerinden" before "partnerinde", every case before the
  // bare "partnerin" (which would otherwise leave "Hilalle", "Hilalde").
  for (final (word, form) in [
    ('artnerinden', turkishCase(name, TurkishCase.ablative)),
    ('artnerinin', turkishCase(name, TurkishCase.genitive)),
    ('artnerinle', turkishCase(name, TurkishCase.comitative)),
    ('artnerinde', turkishCase(name, TurkishCase.locative)),
    ('artnerine', turkishCase(name, TurkishCase.dative)),
    ('artnerini', turkishCase(name, TurkishCase.accusative)),
    ('artnerin', name),
  ]) {
    out = out.replaceAll('P$word', form).replaceAll('p$word', form);
  }
  return out;
}

enum TurkishCase {
  genitive,
  dative,
  accusative,

  /// "ile" as a suffix: Hilal'le, Emre'yle.
  comitative,

  /// "-de": Hilal'de, Selman'da, Ahmet'te.
  locative,

  /// "-den": Hilal'den, Selman'dan, Ahmet'ten.
  ablative,
}

/// Names whose last syllable takes front endings despite a back vowel
/// (a soft, palatal l): Hilal'i, Kemal'e, Celal'in.
const _palatalNames = {
  'hilal',
  'kemal',
  'celal',
  'cemal',
  'bilal',
  'nihal',
  'visal',
  'iclal',
  'ikbal',
  'hayal',
  'resul',
  'rasul',
};

/// A name with its case ending after an apostrophe, by vowel harmony.
String turkishCase(String name, TurkishCase c) {
  if (name.isEmpty) return name;
  const vowels = 'aıoueiöüAIOUEİÖÜ';
  final lower = name.toLowerCase();
  String last = 'e';
  for (var i = lower.length - 1; i >= 0; i--) {
    if (vowels.contains(lower[i])) {
      last = lower[i];
      break;
    }
  }
  final endsWithVowel = vowels.contains(lower[lower.length - 1]);
  final palatal = _palatalNames.contains(trLower(name));
  final back = !palatal && 'aıou'.contains(last);
  final round = 'ouöü'.contains(last);
  // After a voiceless consonant the d of -de/-den hardens: Ahmet'te, Burak'tan.
  final hard = 'fstkçşhp'.contains(lower[lower.length - 1]);
  final suffix = switch (c) {
    TurkishCase.genitive =>
      '${endsWithVowel ? 'n' : ''}${round ? (back ? 'u' : 'ü') : (back ? 'ı' : 'i')}n',
    TurkishCase.dative => '${endsWithVowel ? 'y' : ''}${back ? 'a' : 'e'}',
    TurkishCase.accusative =>
      '${endsWithVowel ? 'y' : ''}${round ? (back ? 'u' : 'ü') : (back ? 'ı' : 'i')}',
    TurkishCase.comitative => '${endsWithVowel ? 'y' : ''}l${back ? 'a' : 'e'}',
    TurkishCase.locative => '${hard ? 't' : 'd'}${back ? 'a' : 'e'}',
    TurkishCase.ablative => '${hard ? 't' : 'd'}${back ? 'a' : 'e'}n',
  };
  return "$name'$suffix";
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
