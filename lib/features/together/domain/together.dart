import 'package:flutter/foundation.dart';

import '../../discuss/domain/discussion.dart';
import '../../question/domain/activity_item.dart';

/// Günün hâli: how one of you is today, in one tap. Five plain words, no
/// scale, no score: it is a cue for the other person, not a measurement.
enum Mood {
  bright('bright'),
  good('good'),
  calm('calm'),
  tired('tired'),
  heavy('heavy');

  const Mood(this.wire);

  final String wire;

  static Mood? parse(Object? v) {
    for (final m in values) {
      if (m.wire == v) return m;
    }
    return null;
  }
}

/// What would help today (optional, one).
enum MoodNeed {
  quiet('quiet'),
  hug('hug'),
  talk('talk'),
  help('help'),
  celebrate('celebrate');

  const MoodNeed(this.wire);

  final String wire;

  static MoodNeed? parse(Object? v) {
    for (final n in values) {
      if (n.wire == v) return n;
    }
    return null;
  }
}

/// The partner's one-tap answer to a state.
enum MoodReply {
  here('here'),
  tonight('tonight'),
  heart('heart');

  const MoodReply(this.wire);

  final String wire;

  static MoodReply? parse(Object? v) {
    for (final r in values) {
      if (r.wire == v) return r;
    }
    return null;
  }
}

/// One person's state for the couple's day.
@immutable
class DailyMood {
  const DailyMood({required this.mood, this.need, this.reply, this.at});

  static DailyMood? fromJson(Object? json) {
    if (json is! Map) return null;
    final mood = Mood.parse(json['mood']);
    if (mood == null) return null;
    return DailyMood(
      mood: mood,
      need: MoodNeed.parse(json['need']),
      reply: MoodReply.parse(json['reply']),
      at: DateTime.tryParse(json['at'] as String? ?? ''),
    );
  }

  final Mood mood;
  final MoodNeed? need;

  /// How the other person answered this state (null: not yet).
  final MoodReply? reply;
  final DateTime? at;

  @override
  bool operator ==(Object other) =>
      other is DailyMood &&
      other.mood == mood &&
      other.need == need &&
      other.reply == reply;

  @override
  int get hashCode => Object.hash(mood, need, reply);
}

/// Today's two states, as the server returns them (`get_today_all.moods`).
@immutable
class DailyMoods {
  const DailyMoods({this.mine, this.partner});

  factory DailyMoods.fromJson(Object? json) => json is Map
      ? DailyMoods(
          mine: DailyMood.fromJson(json['mine']),
          partner: DailyMood.fromJson(json['partner']),
        )
      : const DailyMoods();

  final DailyMood? mine;
  final DailyMood? partner;

  static const empty = DailyMoods();
}

/// "Bu akşam konuşalım": a revealed thread one of you carried to the
/// evening. Never carries an answer, only where it came from.
@immutable
class TalkTopic {
  const TalkTopic({
    required this.id,
    required this.activityId,
    required this.createdByMe,
    required this.category,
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
      activityId: json['activity_id']! as String,
      itemId: json['item_id'] as String?,
      createdByMe: json['created_by_me'] == true,
      kind: json['kind'] as String?,
      category: DiscussionCategory.parse(json['category']),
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

  final String id;
  final String activityId;
  final String? itemId;
  final bool createdByMe;
  final String? kind;
  final DiscussionCategory category;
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
