import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';

/// Descriptive insights (`insights_overview`), computed on the server from
/// revealed items only. Plain counts of things the couple did together:
/// no scores, no streaks, never one partner against the other.
@immutable
class InsightsOverview {
  const InsightsOverview({
    required this.totals,
    required this.thisMonth,
    required this.packs,
    required this.themesThisMonth,
    required this.themesOverall,
    required this.learned,
    this.firstAnswer,
  });

  factory InsightsOverview.fromJson(Map<String, Object?> json) {
    final themes = _map(json['themes']);
    return InsightsOverview(
      firstAnswer: json['first_answer'] is Map
          ? FirstAnswer.fromJson(_map(json['first_answer']))
          : null,
      totals: InsightTotals.fromJson(_map(json['totals'])),
      thisMonth: MonthTogether.fromJson(_map(json['this_month'])),
      packs: [
        for (final p in (json['packs'] as List?) ?? const [])
          if (p is Map) PackInsight.fromJson(p.cast<String, Object?>()),
      ],
      themesThisMonth: _themes(themes['this_month']),
      themesOverall: _themes(themes['overall']),
      learned: LearnedTogether.fromJson(_map(json['learned'])),
    );
  }

  static const empty = InsightsOverview(
    totals: InsightTotals(),
    thisMonth: MonthTogether(),
    packs: [],
    themesThisMonth: [],
    themesOverall: [],
    learned: LearnedTogether(),
  );

  /// The first item you both answered; null before that.
  final FirstAnswer? firstAnswer;
  final InsightTotals totals;
  final MonthTogether thisMonth;

  /// Per theme (content pack), most revealed first.
  final List<PackInsight> packs;

  /// Up to three themes, most talked about this month.
  final List<ThemeCount> themesThisMonth;

  /// Up to three themes, most talked about overall.
  final List<ThemeCount> themesOverall;
  final LearnedTogether learned;

  bool get isEmpty => totals.answeredTogether == 0;
}

@immutable
class FirstAnswer {
  const FirstAnswer({
    required this.itemId,
    required this.prompt,
    required this.at,
    this.day,
  });

  factory FirstAnswer.fromJson(Map<String, Object?> json) => FirstAnswer(
    itemId: (json['item_id'] as String?) ?? '',
    prompt: LocalizedText.fromJson(json['prompt']),
    at: _date(json['at']) ?? DateTime.now(),
    day: _date(json['day']),
  );

  final String itemId;
  final LocalizedText prompt;
  final DateTime at;

  /// The couple's calendar day of that answer.
  final DateTime? day;
}

@immutable
class InsightTotals {
  const InsightTotals({
    this.answeredTogether = 0,
    this.daily = 0,
    this.custom = 0,
    this.games = 0,
    this.guides = 0,
    this.memories = 0,
    this.photos = 0,
    this.saved = 0,
  });

  factory InsightTotals.fromJson(Map<String, Object?> json) => InsightTotals(
    answeredTogether: _int(json['answered_together']),
    daily: _int(json['daily']),
    custom: _int(json['custom']),
    games: _int(json['games']),
    guides: _int(json['guides']),
    memories: _int(json['memories']),
    photos: _int(json['photos']),
    saved: _int(json['saved']),
  );

  /// Every item both of you answered (daily, games, guides, your questions).
  final int answeredTogether;
  final int daily;
  final int custom;

  /// Finished game rounds.
  final int games;

  /// Finished guides.
  final int guides;
  final int memories;
  final int photos;
  final int saved;
}

/// This month, in the couple's timezone.
@immutable
class MonthTogether {
  const MonthTogether({
    this.month,
    this.answeredTogether = 0,
    this.togetherDays = const [],
    this.games = 0,
    this.guides = 0,
    this.memories = 0,
  });

  factory MonthTogether.fromJson(Map<String, Object?> json) => MonthTogether(
    month: _date(json['month']),
    answeredTogether: _int(json['answered_together']),
    togetherDays: [
      for (final d in (json['together_days'] as List?) ?? const []) ?_date(d),
    ],
    games: _int(json['games']),
    guides: _int(json['guides']),
    memories: _int(json['memories']),
  );

  final DateTime? month;
  final int answeredTogether;

  /// Days this month on which you both answered something. A plain list:
  /// no streak, nothing to lose.
  final List<DateTime> togetherDays;
  final int games;
  final int guides;
  final int memories;
}

/// One theme (content pack) of revealed items.
@immutable
class PackInsight {
  const PackInsight({
    required this.packId,
    required this.title,
    required this.itemsRevealed,
    this.art,
    this.same = 0,
    this.sameTotal = 0,
    this.hits = 0,
    this.close = 0,
    this.misses = 0,
  });

  factory PackInsight.fromJson(Map<String, Object?> json) {
    final same = _map(json['same']);
    final predictions = _map(json['predictions']);
    return PackInsight(
      packId: (json['pack_id'] as String?) ?? '',
      title: LocalizedText.fromJson(json['title']),
      art: json['art'] as String?,
      itemsRevealed: _int(json['items_revealed']),
      same: _int(same['same']),
      sameTotal: _int(same['total']),
      hits: _int(predictions['hit']),
      close: _int(predictions['close']),
      misses: _int(predictions['miss']),
    );
  }

  final String packId;
  final LocalizedText title;
  final String? art;
  final int itemsRevealed;

  /// Structured "match" items where you picked the same thing, of [sameTotal].
  final int same;
  final int sameTotal;

  /// Prediction results, pooled for the two of you.
  final int hits;
  final int close;
  final int misses;

  int get predictions => hits + close + misses;
}

@immutable
class ThemeCount {
  const ThemeCount({
    required this.packId,
    required this.title,
    required this.count,
  });

  factory ThemeCount.fromJson(Map<String, Object?> json) => ThemeCount(
    packId: (json['pack_id'] as String?) ?? '',
    title: LocalizedText.fromJson(json['title']),
    count: _int(json['count']),
  );

  final String packId;
  final LocalizedText title;
  final int count;
}

/// Where a "learned" moment came from.
enum LearnedSource {
  /// A guess that missed: one of you found out something new.
  prediction,

  /// A "bunu bilmiyordum" reaction.
  reaction;

  static LearnedSource parse(Object? v) =>
      v == 'reaction' ? reaction : prediction;
}

@immutable
class LearnedItem {
  const LearnedItem({
    required this.itemId,
    required this.prompt,
    required this.at,
    required this.source,
  });

  factory LearnedItem.fromJson(Map<String, Object?> json) => LearnedItem(
    itemId: (json['item_id'] as String?) ?? '',
    prompt: LocalizedText.fromJson(json['prompt']),
    at: _date(json['at']) ?? DateTime.now(),
    source: LearnedSource.parse(json['source']),
  );

  final String itemId;
  final LocalizedText prompt;
  final DateTime at;
  final LearnedSource source;
}

/// "Things you learned about each other": missed guesses and "bunu
/// bilmiyordum" reactions on revealed items.
@immutable
class LearnedTogether {
  const LearnedTogether({
    this.count = 0,
    this.predictionMisses = 0,
    this.didntKnow = 0,
    this.recent = const [],
  });

  factory LearnedTogether.fromJson(Map<String, Object?> json) =>
      LearnedTogether(
        count: _int(json['count']),
        predictionMisses: _int(json['prediction_misses']),
        didntKnow: _int(json['didnt_know']),
        recent: [
          for (final r in (json['recent'] as List?) ?? const [])
            if (r is Map) LearnedItem.fromJson(r.cast<String, Object?>()),
        ],
      );

  /// Distinct items with a miss or a "bunu bilmiyordum".
  final int count;
  final int predictionMisses;
  final int didntKnow;

  /// Up to five, newest first.
  final List<LearnedItem> recent;
}

List<ThemeCount> _themes(Object? json) => [
  for (final t in (json as List?) ?? const [])
    if (t is Map) ThemeCount.fromJson(t.cast<String, Object?>()),
];

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const {};

int _int(Object? v) => (v as num?)?.toInt() ?? 0;

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
