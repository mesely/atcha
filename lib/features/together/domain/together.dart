import 'package:flutter/foundation.dart';

import '../../discuss/domain/discussion.dart';
import '../../question/domain/activity_item.dart';
import 'talk_clock.dart';

/// "Konuşalım mı?": something one of you would like to talk about, shared by
/// the couple. A topic in your own words, a time, or the result it came from
/// (any one is enough). Never carries an answer, only where it came from.
@immutable
class TalkTopic {
  const TalkTopic({
    required this.id,
    required this.createdByMe,
    this.activityId,
    this.category,
    this.topicText,
    this.atTime,
    this.itemId,
    this.kind,
    this.gameTypeId,
    this.title,
    this.prompt,
    this.packId,
    this.packTitle,
    this.packArt,
    this.createdAt,
    this.talkedAt,
  });

  factory TalkTopic.fromJson(Map<String, Object?> json) {
    final pack = (json['pack'] as Map?)?.cast<String, Object?>();
    return TalkTopic(
      id: json['id']! as String,
      activityId: json['activity_id'] as String?,
      itemId: json['item_id'] as String?,
      createdByMe: json['created_by_me'] == true,
      topicText: _cleanTopic(json['topic_text']),
      atTime: DateTime.tryParse(json['at_time'] as String? ?? '')?.toLocal(),
      kind: json['kind'] as String?,
      category: json['category'] == null
          ? null
          : DiscussionCategory.parse(json['category']),
      gameTypeId: json['game_type_id'] as String?,
      title: json['title'] == null
          ? null
          : LocalizedText.fromJson(json['title']),
      prompt: json['prompt'] == null
          ? null
          : LocalizedText.fromJson(json['prompt']),
      packId: pack?['id'] as String?,
      packTitle: pack == null ? null : LocalizedText.fromJson(pack['title']),
      packArt: pack?['art'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      talkedAt: DateTime.tryParse(json['talked_at'] as String? ?? ''),
    );
  }

  static List<TalkTopic> listFromJson(Object? json) => [
    for (final t in (json as List?) ?? const [])
      if (t is Map) TalkTopic.fromJson(t.cast<String, Object?>()),
  ];

  static String? _cleanTopic(Object? v) {
    final s = v is String ? v.trim() : '';
    return s.isEmpty ? null : s;
  }

  final String id;

  /// The result it came from; null for a topic that stands on its own.
  final String? activityId;
  final String? itemId;
  final bool createdByMe;

  /// What you wrote you would like to talk about ("Hafta sonunu konuşalım").
  final String? topicText;

  /// The time you both could sit down (local), if one was chosen.
  final DateTime? atTime;
  final String? kind;
  final DiscussionCategory? category;
  final String? gameTypeId;

  /// The family or guide name; null for a single question.
  final LocalizedText? title;

  /// The item it started from (or the activity's first item).
  final LocalizedText? prompt;
  final String? packId;
  final LocalizedText? packTitle;
  final String? packArt;
  final DateTime? createdAt;

  /// Set once one of you tapped "Konuştuk".
  final DateTime? talkedAt;

  bool get open => talkedAt == null;

  /// It started from a result (its thread is one tap away).
  bool get hasContext => activityId != null;

  /// A topic with nothing of its own to say: only the result it came from.
  bool get contextOnly => topicText == null && atTime == null;

  /// How [atTime] sits against [now]: tonight (from 17:00), later today,
  /// tomorrow, or another day. [TalkWhen.none] without a time.
  TalkWhen whenAt(DateTime now) => talkWhen(atTime, now);
}

/// The open topic on a conversation row (`discussion_row.talk_topic`).
@immutable
class TalkTopicRef {
  const TalkTopicRef({required this.id, required this.createdByMe});

  static TalkTopicRef? fromJson(Object? json) => json is Map
      ? TalkTopicRef(
          id: json['id']! as String,
          createdByMe: json['created_by_me'] == true,
        )
      : null;

  final String id;
  final bool createdByMe;
}

/// What Konuş pins above the history (`konus_pins`).
@immutable
class KonusPins {
  const KonusPins({this.turn = const [], this.tonight = const []});

  factory KonusPins.fromJson(Object? json) {
    if (json is! Map) return const KonusPins();
    return KonusPins(
      turn: [
        for (final r in (json['turn'] as List?) ?? const [])
          if (r is Map) DiscussionSummary.fromJson(r.cast<String, Object?>()),
      ],
      tonight: TalkTopic.listFromJson(json['tonight']),
    );
  }

  /// Rounds and questions waiting only for you.
  final List<DiscussionSummary> turn;

  /// Tonight's topics (open first, then recently talked).
  final List<TalkTopic> tonight;

  bool get isEmpty => turn.isEmpty && tonight.where((t) => t.open).isEmpty;
}
