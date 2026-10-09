import 'package:flutter/foundation.dart';

import '../../discuss/domain/discussion.dart';
import '../../question/domain/activity_item.dart';

/// Where the two of you are with one of Today's rounds.
enum DailyRoundState {
  /// You have items left (whatever your partner did).
  yourTurn,

  /// You answered all five; your partner hasn't finished.
  waitingForPartner,

  /// Both finished: the comparison and the conversation are open.
  done,
}

/// One of Today's two rounds (`get_today_all.rounds.quiz|game`): five items
/// of one family and one topic, the same for both partners all day.
@immutable
class DailyRound {
  const DailyRound({
    required this.slot,
    required this.activityId,
    required this.gameTypeId,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.total,
    required this.myAnswered,
    required this.partnerAnswered,
    required this.revealed,
    required this.messageCount,
    this.unreadCount = 0,
    this.actualMyAnswered,
    this.packId,
    this.packTitle,
    this.packArt,
    this.firstPrompt,
  });

  factory DailyRound.fromJson(Map<String, Object?> json) {
    final pack = (json['pack'] as Map?)?.cast<String, Object?>();
    int n(String key) => (json[key] as num?)?.toInt() ?? 0;
    return DailyRound(
      slot: json['slot'] as String? ?? 'quiz',
      activityId: json['activity_id']! as String,
      gameTypeId: json['game_type_id']! as String,
      category: DiscussionCategory.parse(json['category']),
      title: LocalizedText.fromJson(json['title']),
      subtitle: LocalizedText.fromJson(json['subtitle']),
      packId: pack?['id'] as String?,
      packTitle: pack == null ? null : LocalizedText.fromJson(pack['title']),
      packArt: pack?['art'] as String?,
      firstPrompt: json['first_prompt'] == null
          ? null
          : LocalizedText.fromJson(json['first_prompt']),
      total: n('total'),
      myAnswered: n(
        json.containsKey('my_completed') ? 'my_completed' : 'my_answered',
      ),
      partnerAnswered: n(
        json.containsKey('partner_completed')
            ? 'partner_completed'
            : 'partner_answered',
      ),
      revealed: n('revealed'),
      messageCount: n('message_count'),
      unreadCount: n('unread_count'),
      actualMyAnswered: n('my_answered'),
    );
  }

  /// `quiz` or `game`.
  final String slot;
  final String activityId;
  final String gameTypeId;
  final DiscussionCategory category;
  final LocalizedText title;
  final LocalizedText subtitle;
  final String? packId;
  final LocalizedText? packTitle;
  final String? packArt;
  final LocalizedText? firstPrompt;
  final int total;
  final int myAnswered;
  final int partnerAnswered;
  final int revealed;
  final int messageCount;
  final int unreadCount;
  final int? actualMyAnswered;
  bool get meaningfullyParticipated => (actualMyAnswered ?? myAnswered) > 0;

  DailyRoundState get state {
    if (total > 0 &&
        (revealed == total ||
            (myAnswered >= total && partnerAnswered >= total))) {
      return DailyRoundState.done;
    }
    if (total > 0 && myAnswered >= total) {
      return DailyRoundState.waitingForPartner;
    }
    return DailyRoundState.yourTurn;
  }
}

/// Today's rounds, or why there are none.
@immutable
class TodayRounds {
  const TodayRounds({required this.partnerRequired, this.quiz, this.game});

  factory TodayRounds.fromJson(Map<String, Object?> json) {
    DailyRound? round(String key) {
      final r = json[key];
      return r is Map ? DailyRound.fromJson(r.cast<String, Object?>()) : null;
    }

    return TodayRounds(
      partnerRequired: json['partner_required'] == true,
      quiz: round('quiz'),
      game: round('game'),
    );
  }

  /// A solo space: games need two.
  final bool partnerRequired;
  final DailyRound? quiz;
  final DailyRound? game;
}

/// Reactions and talk on today's question, once you may see them.
@immutable
class TodayDiscussion {
  const TodayDiscussion({
    required this.reactions,
    required this.messageCount,
    this.unreadCount = 0,
  });

  factory TodayDiscussion.fromJson(Map<String, Object?> json) =>
      TodayDiscussion(
        reactions: ReactionSummary.listFromJson(json['reactions']),
        messageCount: (json['message_count'] as num?)?.toInt() ?? 0,
        unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      );

  final List<ReactionSummary> reactions;
  final int messageCount;
  final int unreadCount;
}
