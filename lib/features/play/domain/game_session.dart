import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import '../../question/domain/item_outcome.dart';

/// One round of a game as `get_session` reports it: the items with their
/// status, and outcomes once an item is revealed. Partner content is never
/// part of this payload; revealed answers are read from `answers` (RLS).
@immutable
class GameSession {
  const GameSession({
    required this.id,
    required this.gameTypeId,
    required this.items,
    required this.outcomes,
    required this.createdAt,
    this.packId,
    this.completedAt,
    this.createdByMe = false,
    this.dailySlot,
  });

  factory GameSession.fromJson(Map<String, Object?> json) {
    final id = json['id']! as String;
    final items = <ActivityItem>[];
    final outcomes = <String, ItemOutcome>{};
    for (final raw in (json['items'] as List?) ?? const []) {
      final map = (raw as Map).cast<String, Object?>();
      final item = ActivityItem.fromJson({
        ...map,
        'activity_id': id,
        'my_answered': map['my_answered'] == true || map['my_skipped'] == true,
      });
      items.add(item);
      final outcome = map['outcome'];
      if (outcome is Map) {
        outcomes[item.id] = ItemOutcome.fromJson(outcome.cast());
      }
    }
    items.sort((a, b) => a.position.compareTo(b.position));
    return GameSession(
      id: id,
      gameTypeId: (json['game_type_id'] as String?) ?? '',
      packId: json['pack_id'] as String?,
      items: items,
      outcomes: outcomes,
      createdAt: _date(json['created_at']) ?? DateTime.now(),
      completedAt: _date(json['completed_at']),
      createdByMe: json['created_by_me'] == true,
      dailySlot: json['daily_slot'] as String?,
    );
  }

  final String id;
  final String gameTypeId;
  final String? packId;
  final List<ActivityItem> items;

  /// Revealed items only, keyed by item id.
  final Map<String, ItemOutcome> outcomes;
  final DateTime createdAt;
  final DateTime? completedAt;
  final bool createdByMe;

  /// `quiz` / `game` for one of Today's rounds; null for a round started
  /// in Keşfet.
  final String? dailySlot;

  CompareMode get mode => items.isEmpty ? CompareMode.match : items.first.mode;

  /// Every item is open for both of you.
  bool get allRevealed =>
      items.isNotEmpty &&
      items.every((i) => i.status.revealed || i.status.bothAnswered);

  /// How many items your partner has answered (status booleans only).
  int get partnerAnsweredCount =>
      items.where((i) => i.status.partnerAnswered).length;

  GameSession withItems(List<ActivityItem> next) => GameSession(
    id: id,
    gameTypeId: gameTypeId,
    packId: packId,
    items: next,
    outcomes: outcomes,
    createdAt: createdAt,
    completedAt: completedAt,
    createdByMe: createdByMe,
    dailySlot: dailySlot,
  );
}

/// A row of `list_sessions`: a round on the Play tab.
@immutable
class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.gameTypeId,
    required this.total,
    required this.myAnswered,
    required this.partnerAnswered,
    required this.createdAt,
    this.lastMeaningfulAt,
    this.partnerActionAt,
    this.packId,
    this.completedAt,
    this.createdByMe = false,
  });

  factory SessionSummary.fromJson(Map<String, Object?> json) => SessionSummary(
    id: json['id']! as String,
    gameTypeId: (json['game_type_id'] as String?) ?? '',
    packId: json['pack_id'] as String?,
    total: (json['total'] as num?)?.toInt() ?? 0,
    myAnswered: (json['my_answered'] as num?)?.toInt() ?? 0,
    partnerAnswered: (json['partner_answered'] as num?)?.toInt() ?? 0,
    createdAt: _date(json['created_at']) ?? DateTime.now(),
    lastMeaningfulAt: _date(json['last_meaningful_activity_at']),
    partnerActionAt: _date(json['latest_partner_action_at']),
    completedAt: _date(json['completed_at']),
    createdByMe: json['created_by_me'] == true,
  );

  final String id;
  final String gameTypeId;
  final String? packId;
  final int total;
  final int myAnswered;
  final int partnerAnswered;
  final DateTime createdAt;
  final DateTime? lastMeaningfulAt;
  final DateTime? partnerActionAt;
  final DateTime? completedAt;
  final bool createdByMe;

  bool get completed => completedAt != null;

  /// Your turn: something here still needs your answer.
  bool get yourTurn => !completed && myAnswered < total;
}

/// Where a round stands for you.
///
///   play     at least one item still needs your answer
///   waiting  you answered everything; your partner hasn't yet
///   results  every item is open for both of you
enum SessionPhase { play, waiting, results }

/// Pure decision for the round screen. [sentItemIds] are items whose answer
/// left this device (queued in the outbox or delivered): they count as
/// answered, so the round moves on instantly, offline and after a restart.
SessionPhase sessionPhase(GameSession session, Set<String> sentItemIds) {
  if (session.allRevealed) return SessionPhase.results;
  final open = session.items.any(
    (i) => !i.status.myAnswered && !sentItemIds.contains(i.id),
  );
  return open ? SessionPhase.play : SessionPhase.waiting;
}

/// The first item still waiting for your answer, or null.
ActivityItem? nextItem(GameSession session, Set<String> sentItemIds) {
  for (final i in session.items) {
    if (!i.status.myAnswered && !sentItemIds.contains(i.id)) return i;
  }
  return null;
}

/// How many items you have answered (on the server or on their way).
int answeredByMe(GameSession session, Set<String> sentItemIds) => session.items
    .where((i) => i.status.myAnswered || sentItemIds.contains(i.id))
    .length;

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
