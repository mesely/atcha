import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import '../../session/domain/session_snapshot.dart';

/// Everything Today renders, fetched in one pass: `get_today`, plus the
/// rows of `answers` and `reactions` the server lets this user read (your
/// own answer always; your partner's and the reactions only after both
/// answered — RLS decides, not this class).
@immutable
class TodayPayload {
  const TodayPayload({
    required this.raw,
    required this.item,
    required this.openCount,
    required this.answers,
    required this.reactions,
    this.day,
    this.partner,
    this.followUp,
  });

  /// Parses the cache/transport document produced by [toJson].
  factory TodayPayload.fromJson(Map<String, Object?> json) {
    final today = (json['today']! as Map).cast<String, Object?>();
    final itemJson = (today['item'] as Map?)?.cast<String, Object?>();
    final couple = (today['couple'] as Map?)?.cast<String, Object?>();
    final partner = (today['partner'] as Map?)?.cast<String, Object?>();
    List<Map<String, Object?>> rows(String key) => [
      for (final r in (json[key] as List?) ?? const [])
        (r as Map).cast<String, Object?>(),
    ];
    final dayRaw = couple?['day'];
    return TodayPayload(
      raw: json,
      item: itemJson == null
          ? null
          : ActivityItem.fromJson({...itemJson, 'day': ?dayRaw}),
      openCount: (today['open_count'] as num?)?.toInt() ?? 0,
      day: dayRaw is String ? DateTime.tryParse(dayRaw) : null,
      partner: partner == null ? null : Person.fromJson(partner),
      answers: [for (final r in rows('answers')) AnswerRecord.fromJson(r)],
      reactions: [
        for (final r in rows('reactions')) ReactionRecord.fromJson(r),
      ],
      followUp: itemJson?['follow_up'] is Map
          ? LocalizedText.fromJson(itemJson!['follow_up'])
          : null,
    );
  }

  /// Builds the document from the three server responses.
  static Map<String, Object?> document({
    required Map<String, Object?> today,
    List<Map<String, Object?>> answers = const [],
    List<Map<String, Object?>> reactions = const [],
  }) => {'today': today, 'answers': answers, 'reactions': reactions};

  /// The JSON document this payload was parsed from (what gets cached).
  final Map<String, Object?> raw;

  /// Today's question; null when none could be picked.
  final ActivityItem? item;

  /// Unrevealed daily questions from the last 30 days, excluding today.
  final int openCount;

  /// The couple's calendar day (couple timezone), from the server.
  final DateTime? day;
  final Person? partner;
  final List<AnswerRecord> answers;
  final List<ReactionRecord> reactions;

  /// The "talk about it" prompt for today's question. The server sends it
  /// only once the item is revealed; null before that and for most items.
  final LocalizedText? followUp;

  Map<String, Object?> toJson() => raw;

  AnswerRecord? answerOf(String userId) {
    for (final a in answers) {
      if (a.userId == userId) return a;
    }
    return null;
  }

  ReactionRecord? reactionOf(String userId) {
    for (final r in reactions) {
      if (r.userId == userId) return r;
    }
    return null;
  }
}
