import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import '../../session/domain/session_snapshot.dart';
import '../../together/domain/together.dart';
import 'daily_round.dart';

/// Everything Today renders, fetched in one pass (`get_today_all`): the
/// daily question, the answer rows this user may read (your own always,
/// your partner's only after both answered — the server decides, not this
/// class), today's two rounds and the reactions and talk on the question.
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
    this.rounds,
    this.discussion,
    this.access,
    this.talkTopics = const [],
    this.habitHour,
    this.week,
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
      rounds: today['rounds'] is Map
          ? TodayRounds.fromJson((today['rounds']! as Map).cast())
          : null,
      discussion: today['discussion'] is Map
          ? TodayDiscussion.fromJson((today['discussion']! as Map).cast())
          : null,
      access: today['access'] is Map
          ? TodayAccess.fromJson((today['access']! as Map).cast())
          : null,
      talkTopics: TalkTopic.listFromJson(today['talk_topics']),
      habitHour: (today['habit_hour'] as num?)?.toInt(),
      week: today['week'] is Map
          ? TodayWeek.fromJson((today['week']! as Map).cast())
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

  /// Today's quiz and game; null from an older server or cache.
  final TodayRounds? rounds;

  /// Reactions and message count on today's question, once you answered.
  final TodayDiscussion? discussion;

  /// Which of today's three experiences are open (Atcha+ access); null
  /// from an older server or cache: nothing is locked then.
  final TodayAccess? access;

  /// Bu akşam konuşalım: open topics first, then recently talked ones.
  final List<TalkTopic> talkTopics;

  /// The hour you usually answer (couple time zone), once there is a habit.
  final int? habitHour;

  /// This week, Monday first: the days the two of you both took part in
  /// something. Null from an older server or cache (the strip is hidden).
  final TodayWeek? week;

  /// Whether Today's [slot] (`question`, `quiz`, `game`) is locked.
  bool locked(String slot) => access?.locked.contains(slot) ?? false;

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

/// Today's access, decided by the server for the couple and the couple-day
/// (`today_access`): the same for both partners.
@immutable
class TodayAccess {
  const TodayAccess({
    required this.state,
    required this.order,
    required this.locked,
    this.freeSlot,
    this.freeSlots = const {},
    this.previewExpiresAt,
  });

  factory TodayAccess.fromJson(Map<String, Object?> json) => TodayAccess(
    state: (json['state'] as String?) ?? 'paid',
    order: [for (final s in (json['order'] as List?) ?? const []) '$s'],
    locked: {for (final s in (json['locked'] as List?) ?? const []) '$s'},
    freeSlot: json['free_slot'] as String?,
    freeSlots: {
      for (final s in (json['free_slots'] as List?) ?? const []) '$s',
    },
    previewExpiresAt: json['preview_expires_at'] is String
        ? DateTime.tryParse(json['preview_expires_at']! as String)
        : null,
  );

  /// `paid`, `preview`, `free` or `solo`.
  final String state;

  /// Today's order of `question`, `quiz`, `game`.
  final List<String> order;

  /// The experiences the free plan keeps closed today.
  final Set<String> locked;

  /// The one that is open on the free plan (older servers).
  final String? freeSlot;

  /// The ones open on the free plan: the warm-up and the question (1.2).
  final Set<String> freeSlots;
  final DateTime? previewExpiresAt;

  bool get freePlan => state == 'free';
}

/// The week strip's data: Monday's date and, for each of the seven days,
/// whether the two of you both took part in something that day. There is no
/// count and no "missed" state: an empty day is just an empty day.
@immutable
class TodayWeek {
  const TodayWeek({required this.start, required this.days});

  factory TodayWeek.fromJson(Map<String, Object?> json) => TodayWeek(
    start: DateTime.tryParse('${json['start']}'),
    days: [for (final d in (json['days'] as List?) ?? const []) d == true],
  );

  final DateTime? start;
  final List<bool> days;
}
