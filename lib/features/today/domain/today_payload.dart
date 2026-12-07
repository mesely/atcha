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
    this.talkTopics = const [],
    this.habitHour,
    this.week,
    this.rhythm,
    this.monthDays,
    this.together,
    this.journey,
    this.topic,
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
      talkTopics: TalkTopic.listFromJson(today['talk_topics']),
      habitHour: (today['habit_hour'] as num?)?.toInt(),
      week: today['week'] is Map
          ? TodayWeek.fromJson((today['week']! as Map).cast())
          : null,
      rhythm: (today['rhythm'] as num?)?.toInt(),
      monthDays: (today['month_days'] as num?)?.toInt(),
      together: today['together'] is Map
          ? TodayTogether.fromJson((today['together']! as Map).cast())
          : null,
      journey: today['journey'] is Map
          ? TodayJourney.fromJson((today['journey']! as Map).cast())
          : null,
      topic: today['topic'] is Map
          ? TodayTopic.fromJson((today['topic']! as Map).cast())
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

  /// Bu akşam konuşalım: open topics first, then recently talked ones.
  final List<TalkTopic> talkTopics;

  /// The hour you usually answer (couple time zone), once there is a habit.
  final int? habitHour;

  /// This week, Monday first: the days the two of you both took part in
  /// something. Null from an older server or cache (the strip is hidden).
  final TodayWeek? week;

  /// Days in a row the two of you did something together (one quiet day in
  /// between is forgiven). Null from an older server.
  final int? rhythm;

  /// Days this month you did something together: a number that only grows,
  /// shown while the rhythm is short. Null from an older server.
  final int? monthDays;

  /// Tonight's small thing to do together. Null from an older server or
  /// before the partner joined.
  final TodayTogether? together;

  /// Neşter IV: the day's journey step (one question of a journey on the
  /// day's topic). Null from an older server or before it is made.
  final TodayJourney? journey;

  /// Neşter IV: the day's topic (the warm-up, the question and the journey
  /// step share it). Null from an older server.
  final TodayTopic? topic;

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

/// The week strip's data: Monday's date and, for each of the seven days,
/// whether the two of you both took part in something that day. There is no
/// count and no "missed" state: an empty day is just an empty day.
@immutable
class TodayWeek {
  const TodayWeek({
    required this.start,
    required this.days,
    this.full = const [],
  });

  factory TodayWeek.fromJson(Map<String, Object?> json) => TodayWeek(
    start: DateTime.tryParse('${json['start']}'),
    days: [for (final d in (json['days'] as List?) ?? const []) d == true],
    full: [for (final d in (json['full'] as List?) ?? const []) d == true],
  );

  final DateTime? start;
  final List<bool> days;

  /// The days you did all three (warm-up, question, the evening's thing).
  final List<bool> full;

  bool fullOn(int i) => i < full.length && full[i];
}

/// "Bu akşam birlikte": one small thing to do together tonight (1.2,
/// `together_json`). Either of you marks it done; it is done for both.
@immutable
class TodayTogether {
  const TodayTogether({
    required this.id,
    required this.title,
    required this.body,
    required this.minutes,
    required this.setting,
    this.photo = false,
    this.remote = false,
    this.done = false,
    this.doneByMe = false,
    this.swapsLeft = 0,
  });

  factory TodayTogether.fromJson(Map<String, Object?> json) => TodayTogether(
    id: '${json['id']}',
    title: LocalizedText.fromJson(json['title']),
    body: LocalizedText.fromJson(json['body']),
    minutes: (json['minutes'] as num?)?.toInt() ?? 20,
    setting: (json['setting'] as String?) ?? 'her_yerde',
    photo: json['photo'] == true,
    remote: json['remote'] == true,
    done: json['done'] == true,
    doneByMe: json['done_by_me'] == true,
    swapsLeft: (json['swaps_left'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final LocalizedText title;
  final LocalizedText body;
  final int minutes;

  /// `evde`, `disarida`, `uzaktan` or `her_yerde`.
  final String setting;

  /// It tends to end in something worth a photo.
  final bool photo;

  /// It works on a call, as written (a long-distance couple only gets these).
  final bool remote;
  final bool done;
  final bool doneByMe;
  final int swapsLeft;
}

/// The day's topic (`daily_topics`): what the warm-up, the question and the
/// journey step are about, and the warm-up game drawn for the day.
@immutable
class TodayTopic {
  const TodayTopic({
    required this.id,
    required this.title,
    this.line,
    this.game,
  });

  factory TodayTopic.fromJson(Map<String, Object?> json) => TodayTopic(
    id: '${json['id']}',
    title: LocalizedText.fromJson(json['title']),
    line: json['line'] is Map ? LocalizedText.fromJson(json['line']) : null,
    game: json['game'] as String?,
  );

  final String id;
  final LocalizedText title;

  /// What the day is about, in one short line ("Zor günde yan yana olmak");
  /// null from an older server.
  final LocalizedText? line;
  final String? game;

  /// The line, or the topic's name when there is no line.
  String describe(String languageCode) {
    final said = line?.resolve(languageCode).trim() ?? '';
    return said.isEmpty ? title.resolve(languageCode) : said;
  }
}

/// One step of a journey for the day (`daily_journey_json`): a single
/// question, opened together like the day's question, played in the guide
/// session screen.
@immutable
class TodayJourney {
  const TodayJourney({
    required this.activityId,
    required this.title,
    this.parentTitle,
    this.minutes = 5,
    this.total = 0,
    this.myAnswered = 0,
    this.partnerAnswered = 0,
    this.revealed = 0,
  });

  factory TodayJourney.fromJson(Map<String, Object?> json) => TodayJourney(
    activityId: '${json['activity_id']}',
    title: LocalizedText.fromJson(json['title']),
    parentTitle: json['parent_title'] == null
        ? null
        : LocalizedText.fromJson(json['parent_title']),
    minutes: (json['minutes'] as num?)?.toInt() ?? 5,
    total: (json['total'] as num?)?.toInt() ?? 0,
    myAnswered: (json['my_answered'] as num?)?.toInt() ?? 0,
    partnerAnswered: (json['partner_answered'] as num?)?.toInt() ?? 0,
    revealed: (json['revealed'] as num?)?.toInt() ?? 0,
  );

  final String activityId;
  final LocalizedText title;

  /// The journey it comes from, when it comes from one.
  final LocalizedText? parentTitle;
  final int minutes;
  final int total;
  final int myAnswered;
  final int partnerAnswered;
  final int revealed;

  bool get mineDone => total > 0 && myAnswered >= total;
  bool get bothDone => mineDone && partnerAnswered >= total;
  bool get opened => total > 0 && revealed >= total;
}
