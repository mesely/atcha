import 'package:flutter/foundation.dart';

/// All-time counts from `insights().totals`.
@immutable
class InsightTotals {
  const InsightTotals({
    this.answeredTogether = 0,
    this.gamesCompleted = 0,
    this.memories = 0,
    this.photos = 0,
  });

  factory InsightTotals.fromJson(Object? json) {
    final m = json is Map ? json.cast<String, Object?>() : const {};
    return InsightTotals(
      answeredTogether: _int(m['answered_together']),
      gamesCompleted: _int(m['games_completed']),
      memories: _int(m['memories']),
      photos: _int(m['photos']),
    );
  }

  final int answeredTogether;
  final int gamesCompleted;
  final int memories;
  final int photos;
}

/// One month of `insights(p_month)`. Every field is a plain count of
/// something the couple did in the app; nothing here rates the relationship.
/// (The payload's `predictions` block, partner guessing removed in 1.1, is
/// kept in [raw] for the offline cache and read by nothing.)
@immutable
class MonthInsights {
  const MonthInsights({
    required this.month,
    this.answeredTogether = 0,
    this.dailyAnsweredTogether = 0,
    this.gamesCompleted = 0,
    this.memoriesAdded = 0,
    this.topPack,
    this.sameChoice = 0,
    this.sameChoiceTotal = 0,
    this.totals = const InsightTotals(),
    this.raw = const {},
  });

  factory MonthInsights.fromJson(Map<String, Object?> json) {
    Map<String, Object?> obj(String key) =>
        json[key] is Map ? (json[key]! as Map).cast<String, Object?>() : {};
    final same = obj('same_choice');
    final month = json['month'] is String
        ? DateTime.tryParse(json['month']! as String)
        : null;
    return MonthInsights(
      month: month == null
          ? DateTime.utc(1970)
          : DateTime.utc(month.year, month.month),
      answeredTogether: _int(json['answered_together']),
      dailyAnsweredTogether: _int(json['daily_answered_together']),
      gamesCompleted: _int(json['games_completed']),
      memoriesAdded: _int(json['memories_added']),
      topPack: json['top_pack'] as String?,
      sameChoice: _int(same['same']),
      sameChoiceTotal: _int(same['total']),
      totals: InsightTotals.fromJson(json['totals']),
      raw: json,
    );
  }

  /// First day of the month these counts cover (UTC midnight).
  final DateTime month;
  final int answeredTogether;
  final int dailyAnsweredTogether;
  final int gamesCompleted;
  final int memoriesAdded;
  final String? topPack;
  final int sameChoice;
  final int sameChoiceTotal;
  final InsightTotals totals;

  /// The payload as received, for the offline cache.
  final Map<String, Object?> raw;
}

int _int(Object? v) => v is num ? v.toInt() : 0;
