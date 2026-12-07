import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../question/domain/activity_item.dart';
import '../domain/insight_facts.dart';
import '../domain/milestones.dart';
import '../domain/timeline_entry.dart';

/// Distances up to this many days are said in days ("12 gün").
const _daysThreshold = 14;

/// Up to this many days, in weeks ("3 hafta"); beyond, in months.
const _weeksThreshold = 60;

const _daysPerWeek = 7;
const _daysPerMonth = 30.44;

/// The quiet horizon line under the day count: "2. yılınıza 3 hafta".
/// Invitation-framed, never a countdown alarm.
String? horizonText(AppLocalizations l10n, CoupleClock clock) {
  final next = clock.next;
  final days = clock.daysUntilNext;
  if (next == null || days == null || days < 1) return null;
  final isYear = next.kind == MilestoneKind.anniversary;
  if (days == 1) {
    return isYear
        ? l10n.usHorizonYearTomorrow(next.value)
        : l10n.usHorizonDayTomorrow(next.value);
  }
  final distance = days < _daysThreshold
      ? l10n.usDistanceDays(days)
      : days < _weeksThreshold
      ? l10n.usDistanceWeeks((days / _daysPerWeek).round())
      : l10n.usDistanceMonths((days / _daysPerMonth).round());
  return isYear
      ? l10n.usHorizonYear(next.value, distance)
      : l10n.usHorizonDay(next.value, distance);
}

/// Big numeral of a milestone entry.
String milestoneNumeral(AppLocalizations l10n, Milestone m) => switch (m.kind) {
  // The day you met on Atcha is stamped with its year: a day number beside
  // it would read as a count with no meaning.
  MilestoneKind.connected => '${m.date.year}',
  MilestoneKind.storyStart ||
  MilestoneKind.dayCount ||
  MilestoneKind.anniversary => l10n.milestoneOrdinal(m.value),
  MilestoneKind.answersTogether => '${m.value}',
  MilestoneKind.firstAnswer => l10n.milestoneFirstAnswerNumeral,
  MilestoneKind.onThisDay => l10n.milestoneOnThisDayNumeral(m.value),
};

/// What the day marks, as a whole sentence beside the stamp's numeral.
String milestoneTitle(AppLocalizations l10n, Milestone m) => switch (m.kind) {
  MilestoneKind.storyStart => l10n.milestoneStoryStartTitle,
  MilestoneKind.connected => l10n.milestoneConnectedTitle,
  MilestoneKind.dayCount => l10n.milestoneDayTitle(m.value),
  MilestoneKind.anniversary => l10n.milestoneYearTitle(m.value),
  MilestoneKind.answersTogether => l10n.milestoneAnswersTitle,
  MilestoneKind.firstAnswer => l10n.milestoneFirstAnswerTitle,
  MilestoneKind.onThisDay => l10n.milestoneOnThisDayTitle(m.value),
};

/// "24 Ekim 2025".
String longDate(String locale, DateTime day) =>
    DateFormat.yMMMMd(locale).format(day);

/// "Ekim 2026" (callers uppercase it with `trUpper` for display).
String monthTitle(String locale, DateTime month) =>
    DateFormat.yMMMM(locale).format(month);

/// "12 Ekim": the stacked date line used at large text sizes.
String dayMonth(String locale, DateTime day) =>
    DateFormat.MMMMd(locale).format(day);

String toneLabel(AppLocalizations l10n, Tone tone) => switch (tone) {
  Tone.light => l10n.timelineToneLight,
  Tone.deep => l10n.timelineToneDeep,
  Tone.flirty => l10n.timelineToneFlirty,
};

/// Category shown after "ANI"; null for the generic ones.
String? memoryCategoryLabel(AppLocalizations l10n, MemoryCategory c) =>
    switch (c) {
      MemoryCategory.trip => l10n.timelineMemoryTrip,
      MemoryCategory.date => l10n.timelineMemoryDate,
      MemoryCategory.home => l10n.timelineMemoryHome,
      MemoryCategory.milestone => l10n.timelineMemoryMilestone,
      MemoryCategory.moment || MemoryCategory.other => null,
    };

/// One sentence of the "Bu ay" block.
String insightSentence(
  AppLocalizations l10n,
  InsightFact fact,
  String languageCode,
) => switch (fact) {
  AnsweredTogetherFact(:final count) => l10n.insightAnsweredTogether(count),
  TopPackFact(:final title) => l10n.insightTopPack(title.resolve(languageCode)),
  SameChoiceFact(:final same, :final total) => l10n.insightSameChoice(
    same,
    total,
  ),
  MemoriesAddedFact(:final count) => l10n.insightMemoriesAdded(count),
  GamesCompletedFact(:final count) => l10n.insightGamesCompleted(count),
};

/// "Sohbet", "İletişim"… for a guide category; null when unknown.
String? guideCategoryLabel(AppLocalizations l10n, String? category) =>
    switch (category) {
      'conversation' => l10n.guideCategoryConversation,
      'appreciation' => l10n.guideCategoryAppreciation,
      'communication' => l10n.guideCategoryCommunication,
      'trust' => l10n.guideCategoryTrust,
      'repair' => l10n.guideCategoryRepair,
      'ritual' => l10n.guideCategoryRitual,
      _ => null,
    };
