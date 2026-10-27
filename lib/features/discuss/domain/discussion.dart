import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import '../../together/domain/together.dart';

/// What a couple did together, as the product names it (not the storage):
/// a question (daily, your own, a guide), a quiz or a game.
enum DiscussionCategory {
  question('question'),
  quiz('quiz'),
  game('game');

  const DiscussionCategory(this.wire);

  final String wire;

  static DiscussionCategory parse(Object? v) => switch (v) {
    'quiz' => quiz,
    'game' => game,
    _ => question,
  };
}

/// The Konuş filter: everything, or one category.
enum DiscussionFilter {
  all('all'),

  /// Threads with a message from your partner you have not read (1.0.9).
  unread('unread'),
  questions('question'),
  quizzes('quiz'),
  games('game');

  const DiscussionFilter(this.wire);

  final String wire;
}

/// One emoji on an activity: how many of you chose it, whether you did.
@immutable
class ReactionSummary {
  const ReactionSummary({
    required this.emoji,
    required this.count,
    required this.mine,
    this.userIds = const [],
  });

  factory ReactionSummary.fromJson(Map<String, Object?> json) =>
      ReactionSummary(
        emoji: json['emoji']! as String,
        count: (json['count'] as num?)?.toInt() ?? 1,
        mine: json['mine'] == true,
        // Activities say `users`, messages `user_ids`.
        userIds: [
          for (final u
              in (json['users'] ?? json['user_ids'] ?? const <Object?>[])
                  as List)
            u as String,
        ],
      );

  final String emoji;
  final int count;
  final bool mine;
  final List<String> userIds;

  static List<ReactionSummary> listFromJson(Object? json) => [
    for (final r in (json as List?) ?? const [])
      ReactionSummary.fromJson((r as Map).cast<String, Object?>()),
  ];

  @override
  bool operator ==(Object other) =>
      other is ReactionSummary &&
      other.emoji == emoji &&
      other.count == count &&
      other.mine == mine &&
      listEquals(other.userIds, userIds);

  @override
  int get hashCode => Object.hash(emoji, count, mine, Object.hashAll(userIds));
}

/// [reactions] with [emoji] turned on or off for [userId] (an optimistic
/// copy of what `toggle_reaction` will return).
List<ReactionSummary> toggledReactions(
  List<ReactionSummary> reactions,
  String emoji, {
  required bool on,
  required String userId,
}) {
  final out = <ReactionSummary>[];
  var found = false;
  for (final r in reactions) {
    if (r.emoji != emoji) {
      out.add(r);
      continue;
    }
    found = true;
    if (on == r.mine) {
      out.add(r);
      continue;
    }
    final users = on
        ? [...r.userIds, userId]
        : [
            for (final u in r.userIds)
              if (u != userId) u,
          ];
    final count = on ? r.count + 1 : r.count - 1;
    if (count > 0) {
      out.add(
        ReactionSummary(emoji: emoji, count: count, mine: on, userIds: users),
      );
    }
  }
  if (!found && on) {
    out.add(
      ReactionSummary(emoji: emoji, count: 1, mine: true, userIds: [userId]),
    );
  }
  return out;
}

/// Where a message is on its way to the server.
enum MessageStatus { sending, failed, sent }

/// The message a reply answers, as the server quotes it (first 140
/// characters). Shown above the reply; the original stays where it was.
@immutable
class MessageQuote {
  const MessageQuote({
    required this.id,
    required this.userId,
    required this.body,
    this.hasPhoto = false,
  });

  static MessageQuote? fromJson(Object? json) => json is Map
      ? MessageQuote(
          id: json['id']! as String,
          userId: json['user_id'] as String? ?? '',
          body: json['body'] as String? ?? '',
          hasPhoto: json['has_photo'] == true,
        )
      : null;

  final String id;
  final String userId;
  final String body;
  final bool hasPhoto;
}

/// One line of a couple's conversation about an activity.
@immutable
class DiscussionMessage {
  const DiscussionMessage({
    required this.id,
    required this.activityId,
    required this.userId,
    required this.body,
    required this.clientId,
    required this.createdAt,
    required this.mine,
    this.status = MessageStatus.sent,
    this.replyTo,
    this.editedAt,
    this.reactions = const [],
  });

  factory DiscussionMessage.fromJson(Map<String, Object?> json) =>
      DiscussionMessage(
        id: json['id']! as String,
        // A memory's comments have no activity: they belong to the memory.
        activityId:
            json['activity_id'] as String? ??
            (json['memory_id'] is String ? 'memory:${json['memory_id']}' : ''),
        userId: json['user_id']! as String,
        body: json['body']! as String,
        clientId: json['client_id']! as String,
        createdAt:
            DateTime.tryParse(json['created_at'] as String? ?? '') ??
            DateTime.now(),
        mine: json['mine'] == true,
        replyTo: MessageQuote.fromJson(json['reply_to']),
        editedAt: DateTime.tryParse(json['edited_at'] as String? ?? ''),
        reactions: ReactionSummary.listFromJson(json['reactions']),
      );

  final String id;
  final String activityId;
  final String userId;
  final String body;
  final String clientId;
  final DateTime createdAt;
  final bool mine;
  final MessageStatus status;

  /// The message this one answers, if any.
  final MessageQuote? replyTo;

  /// When its author last changed the text; null if never.
  final DateTime? editedAt;

  /// The emoji either of you put on this message.
  final List<ReactionSummary> reactions;

  /// The same message with these reactions.
  DiscussionMessage withReactions(List<ReactionSummary> reactions) =>
      _copy(reactions: reactions);

  DiscussionMessage withStatus(MessageStatus status) => _copy(status: status);

  /// The same message with new text, marked edited.
  DiscussionMessage edited(String body, {DateTime? at}) =>
      _copy(body: body, editedAt: at ?? DateTime.now());

  /// Without its quote (the quoted message was deleted).
  DiscussionMessage withoutQuote() => _copy(dropQuote: true);

  DiscussionMessage _copy({
    MessageStatus? status,
    String? body,
    DateTime? editedAt,
    List<ReactionSummary>? reactions,
    bool dropQuote = false,
  }) => DiscussionMessage(
    id: id,
    activityId: activityId,
    userId: userId,
    body: body ?? this.body,
    clientId: clientId,
    createdAt: createdAt,
    mine: mine,
    status: status ?? this.status,
    replyTo: dropQuote ? null : replyTo,
    editedAt: editedAt ?? this.editedAt,
    reactions: reactions ?? this.reactions,
  );
}

/// How alike the two of you answered (structured items only).
@immutable
class SameCount {
  const SameCount({required this.same, required this.total});

  final int same;
  final int total;
}

/// One item of an activity with both answers as far as the reveal rule
/// allows: always yours, your partner's once both answered.
@immutable
class DiscussionItem {
  const DiscussionItem({
    required this.item,
    this.mine,
    this.partner,
    this.mineNote,
    this.partnerNote,
  });

  factory DiscussionItem.fromJson(Map<String, Object?> json) => DiscussionItem(
    item: ActivityItem.fromJson({
      ...json,
      'my_answered': json['mine'] != null,
      'revealed': json['revealed'] == true,
    }),
    mine: AnswerValue.fromJson(json['mine']),
    partner: AnswerValue.fromJson(json['partner']),
    mineNote: json['mine_note'] as String?,
    partnerNote: json['partner_note'] as String?,
  );

  final ActivityItem item;
  final AnswerValue? mine;
  final AnswerValue? partner;

  /// The notes on the two answers (the partner's only after the reveal).
  final String? mineNote;
  final String? partnerNote;

  bool get revealed => item.status.revealed;

  /// Both chose the same (structured items once revealed), else null.
  bool? get same {
    final a = mine;
    final b = partner;
    if (a == null || b == null || item.format == AnswerFormat.text) return null;
    if (a is WhoAnswer && b is WhoAnswer) return a.pick != b.pick;
    return a == b;
  }
}

/// The newest message of a thread, for the Konuş row preview.
@immutable
class LastMessage {
  const LastMessage({required this.body, required this.mine, this.at});

  final String body;
  final bool mine;
  final DateTime? at;
}

/// One activity in the couple's history (`discussion_history`), and the
/// head of its conversation (`get_discussion`).
@immutable
class DiscussionSummary {
  const DiscussionSummary({
    required this.id,
    required this.kind,
    required this.category,
    required this.total,
    required this.myAnswered,
    required this.partnerAnswered,
    required this.revealedCount,
    required this.reactions,
    required this.messageCount,
    this.day,
    this.at,
    this.title,
    this.packTitle,
    this.packId,
    this.packArt,
    this.prompt,
    this.gameTypeId,
    this.dailySlot,
    this.item,
    this.same,
    this.lastMessage,
    this.unread = false,
    this.unreadCount = 0,
    this.partnerActionAt,
    this.partnerAction,
    this.talkTopic,
  });

  factory DiscussionSummary.fromJson(Map<String, Object?> json) {
    final pack = (json['pack'] as Map?)?.cast<String, Object?>();
    final last = (json['last_message'] as Map?)?.cast<String, Object?>();
    final item = (json['item'] as Map?)?.cast<String, Object?>();
    final same = (json['same'] as Map?)?.cast<String, Object?>();
    return DiscussionSummary(
      id: json['id']! as String,
      kind: ActivityKind.parse(json['kind']),
      category: DiscussionCategory.parse(json['category']),
      day: DateTime.tryParse(json['day'] as String? ?? ''),
      at: DateTime.tryParse(json['at'] as String? ?? ''),
      title: json['title'] == null
          ? null
          : LocalizedText.fromJson(json['title']),
      packId: pack?['id'] as String?,
      packTitle: pack == null ? null : LocalizedText.fromJson(pack['title']),
      packArt: pack?['art'] as String?,
      prompt: json['prompt'] == null
          ? null
          : LocalizedText.fromJson(json['prompt']),
      gameTypeId: json['game_type_id'] as String?,
      dailySlot: json['daily_slot'] as String?,
      total: (json['total'] as num?)?.toInt() ?? 0,
      myAnswered: (json['my_answered'] as num?)?.toInt() ?? 0,
      partnerAnswered: (json['partner_answered'] as num?)?.toInt() ?? 0,
      revealedCount: (json['revealed'] as num?)?.toInt() ?? 0,
      item: item == null ? null : DiscussionItem.fromJson(item),
      same: same == null || (same['total'] as num? ?? 0) == 0
          ? null
          : SameCount(
              same: (same['same'] as num).toInt(),
              total: (same['total'] as num).toInt(),
            ),
      reactions: ReactionSummary.listFromJson(json['reactions']),
      messageCount: (json['message_count'] as num?)?.toInt() ?? 0,
      lastMessage: last == null || last['body'] is! String
          ? null
          : LastMessage(
              body: last['body']! as String,
              mine: last['mine'] == true,
              at: DateTime.tryParse(last['at'] as String? ?? ''),
            ),
      unread: json['unread'] == true,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      partnerActionAt: DateTime.tryParse(
        json['latest_partner_action_at'] as String? ?? '',
      ),
      partnerAction: json['latest_partner_action'] as String?,
      talkTopic: TalkTopicRef.fromJson(json['talk_topic']),
    );
  }

  /// Tonight's open topic on this thread (1.0.9), if one of you saved it.
  final TalkTopicRef? talkTopic;

  /// The newest message in the thread (a one-line, in-app preview).
  final LastMessage? lastMessage;

  /// Your partner wrote since you last opened the thread.
  final bool unread;
  final int unreadCount;
  final DateTime? partnerActionAt;
  final String? partnerAction;

  final String id;
  final ActivityKind kind;
  final DiscussionCategory category;
  final DateTime? day;

  /// When it last moved (your answer, the reveal, the last message): the
  /// history's order and cursor.
  final DateTime? at;

  /// The family (quiz/game) or guide title; null for a single question.
  final LocalizedText? title;
  final String? packId;
  final LocalizedText? packTitle;
  final String? packArt;

  /// The first (or only) item's prompt.
  final LocalizedText? prompt;
  final String? gameTypeId;

  /// `quiz` / `game` for Today's rounds.
  final String? dailySlot;
  final int total;
  final int myAnswered;
  final int partnerAnswered;
  final int revealedCount;

  /// The only item, with both answers, for single-item activities.
  final DiscussionItem? item;
  final SameCount? same;
  final List<ReactionSummary> reactions;
  final int messageCount;

  bool get revealed => total > 0 && revealedCount == total;
  bool get partnerDone => total > 0 && partnerAnswered == total;
  bool get single => total == 1;

  /// When this conversation last moved for the list: the latest of your
  /// partner's last action, the last message (either of you) and your own
  /// last action (`at`). A row never shows an old partner action when you
  /// spoke after it.
  DateTime? get lastActivityAt {
    DateTime? latest;
    for (final t in [partnerActionAt, lastMessage?.at, at]) {
      if (t != null && (latest == null || t.isAfter(latest))) latest = t;
    }
    return latest ?? day;
  }

  /// The same conversation with what changed (a reaction, a message, a read,
  /// tonight's topic). [clearTalkTopic] takes the topic off the row.
  DiscussionSummary copyWith({
    List<ReactionSummary>? reactions,
    int? messageCount,
    LastMessage? lastMessage,
    bool? unread,
    int? unreadCount,
    TalkTopicRef? talkTopic,
    bool clearTalkTopic = false,
  }) => DiscussionSummary(
    id: id,
    kind: kind,
    category: category,
    day: day,
    at: at,
    title: title,
    packId: packId,
    packTitle: packTitle,
    packArt: packArt,
    prompt: prompt,
    gameTypeId: gameTypeId,
    dailySlot: dailySlot,
    total: total,
    myAnswered: myAnswered,
    partnerAnswered: partnerAnswered,
    revealedCount: revealedCount,
    item: item,
    same: same,
    reactions: reactions ?? this.reactions,
    messageCount: messageCount ?? this.messageCount,
    lastMessage: lastMessage ?? this.lastMessage,
    unread: unread ?? this.unread,
    unreadCount: unreadCount ?? this.unreadCount,
    partnerActionAt: partnerActionAt,
    partnerAction: partnerAction,
    talkTopic: clearTalkTopic ? null : (talkTopic ?? this.talkTopic),
  );
}

/// The `discussion_history` cursor: the last row's `(at, id)`.
@immutable
class DiscussionCursor {
  const DiscussionCursor(this.at, this.id);

  final DateTime at;
  final String id;
}

/// One activity's result and its conversation (`get_discussion`).
@immutable
class DiscussionDetail {
  const DiscussionDetail({
    required this.summary,
    required this.canDiscuss,
    required this.items,
    required this.messages,
  });

  factory DiscussionDetail.fromJson(Map<String, Object?> json) =>
      DiscussionDetail(
        summary: DiscussionSummary.fromJson(json),
        canDiscuss: json['can_discuss'] == true,
        items: [
          for (final i in (json['items'] as List?) ?? const [])
            DiscussionItem.fromJson((i as Map).cast<String, Object?>()),
        ],
        messages: [
          for (final m in (json['messages'] as List?) ?? const [])
            DiscussionMessage.fromJson((m as Map).cast<String, Object?>()),
        ],
      );

  final DiscussionSummary summary;

  /// You answered every item: the thread and reactions are open to you.
  final bool canDiscuss;
  final List<DiscussionItem> items;
  final List<DiscussionMessage> messages;

  DiscussionDetail copyWith({
    DiscussionSummary? summary,
    List<DiscussionMessage>? messages,
  }) => DiscussionDetail(
    summary: summary ?? this.summary,
    canDiscuss: canDiscuss,
    items: items,
    messages: messages ?? this.messages,
  );
}
