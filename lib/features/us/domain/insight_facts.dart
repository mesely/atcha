import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import 'month_insights.dart';

/// The daily-question pool (`content_packs.id = 'gunluk'`). It holds every
/// day's question rather than a topic, so "you talked most about Daily"
/// would say nothing; the top-pack fact skips it.
const dailyPoolPackId = 'gunluk';

/// One descriptive sentence for the "Bu ay" block. Each fact is a count of
/// something the couple did; none of them rates the relationship.
@immutable
sealed class InsightFact {
  const InsightFact();
}

final class AnsweredTogetherFact extends InsightFact {
  const AnsweredTogetherFact(this.count);
  final int count;

  @override
  bool operator ==(Object other) =>
      other is AnsweredTogetherFact && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

final class TopPackFact extends InsightFact {
  const TopPackFact(this.title);
  final LocalizedText title;

  @override
  bool operator ==(Object other) =>
      other is TopPackFact && other.title == title;

  @override
  int get hashCode => title.hashCode;
}

final class SameChoiceFact extends InsightFact {
  const SameChoiceFact(this.same, this.total);
  final int same;
  final int total;

  @override
  bool operator ==(Object other) =>
      other is SameChoiceFact && other.same == same && other.total == total;

  @override
  int get hashCode => Object.hash(same, total);
}

final class MemoriesAddedFact extends InsightFact {
  const MemoriesAddedFact(this.count);
  final int count;

  @override
  bool operator ==(Object other) =>
      other is MemoriesAddedFact && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

final class GamesCompletedFact extends InsightFact {
  const GamesCompletedFact(this.count);
  final int count;

  @override
  bool operator ==(Object other) =>
      other is GamesCompletedFact && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// Prediction misses, framed as what you learned ("Keşifler").
final class DiscoveriesFact extends InsightFact {
  const DiscoveriesFact(this.count);
  final int count;

  @override
  bool operator ==(Object other) =>
      other is DiscoveriesFact && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// Same-choice needs a few questions before a ratio means anything.
const minSameChoiceQuestions = 3;

/// At most this many sentences: a short paragraph, never a dashboard.
const maxInsightFacts = 4;

/// The month's facts in reading order, skipping anything that is zero.
///
/// [packTitles] resolves `top_pack`; an unknown or inactive pack is skipped
/// rather than shown as a raw id.
List<InsightFact> insightFacts(
  MonthInsights insights, {
  Map<String, LocalizedText> packTitles = const {},
}) {
  final top = insights.topPack;
  final topTitle = top == null || top == dailyPoolPackId
      ? null
      : packTitles[top];
  final facts = <InsightFact>[
    if (insights.answeredTogether > 0)
      AnsweredTogetherFact(insights.answeredTogether),
    if (topTitle != null) TopPackFact(topTitle),
    if (insights.sameChoiceTotal >= minSameChoiceQuestions &&
        insights.sameChoice > 0)
      SameChoiceFact(insights.sameChoice, insights.sameChoiceTotal),
    if (insights.memoriesAdded > 0) MemoriesAddedFact(insights.memoriesAdded),
    if (insights.gamesCompleted > 0)
      GamesCompletedFact(insights.gamesCompleted),
    if (insights.predictionSurprises > 0)
      DiscoveriesFact(insights.predictionSurprises),
  ];
  return facts.length <= maxInsightFacts
      ? facts
      : facts.sublist(0, maxInsightFacts);
}
