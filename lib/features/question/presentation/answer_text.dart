import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../play/presentation/play_format.dart' show TurkishCase, turkishCase;
import '../domain/activity_item.dart';
import '../domain/answer_rules.dart';
import 'widgets/hearts_rank.dart';

/// Register label for a tone: HAFİF / DERİN / FLÖRTÖZ (natural case here;
/// `Eyebrow` uppercases with Turkish rules).
String toneLabel(AppLocalizations l10n, Tone tone) => switch (tone) {
  Tone.light => l10n.answerToneLight,
  Tone.deep => l10n.answerToneDeep,
  Tone.flirty => l10n.answerToneFlirty,
};

/// Eyebrow parts for an item: `Bugün · Derin` for today's question, the
/// date (`28 Eylül · Derin`) for an earlier one.
List<String> itemEyebrow(
  BuildContext context,
  ActivityItem item, {
  required DateTime today,
}) {
  final l10n = context.l10n;
  final day = item.day;
  final isToday =
      day == null ||
      (day.year == today.year &&
          day.month == today.month &&
          day.day == today.day);
  final when = isToday
      ? l10n.todayEyebrowToday
      : DateFormat.MMMMd(Localizations.localeOf(context).toLanguageTag())
            .format(day);
  return [when, toneLabel(l10n, item.tone)];
}

/// The words an answer is shown as, wherever it is quoted.
///
/// * text: as written
/// * choice / binary: the option's label
/// * scale: `4/5 · Çok`, naming the nearer end of the scale
/// * who: the person picked, by name
///
/// [answererName] wrote [value]; [otherName] is the other partner.
String answerText(
  BuildContext context,
  ActivityItem item,
  AnswerValue value, {
  required String answererName,
  required String otherName,
}) {
  final l10n = context.l10n;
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
  // The middle of a scale with named ends is a place of its own.
  final named =
      (item.scaleMin?.resolve(lang) ?? '').isNotEmpty ||
      (item.scaleMax?.resolve(lang) ?? '').isNotEmpty;
  if (value == mid && named) {
    return l10n.answerScaleWithLabel(value, steps, l10n.answerScaleMiddle);
  }
  if (label == null || label.isEmpty) return l10n.answerScale(value, steps);
  return l10n.answerScaleWithLabel(value, steps, label);
}

/// "de" or "da" after [name] ("Hilal de", "Selman da"), by the same harmony
/// as its case endings.
String turkishToo(String name) =>
    turkishCase(name, TurkishCase.locative).endsWith('a') ? 'da' : 'de';
