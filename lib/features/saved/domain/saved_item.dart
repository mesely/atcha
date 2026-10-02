import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import '../../question/domain/item_outcome.dart';

/// One partner's answer to a saved item.
@immutable
class SavedAnswer {
  const SavedAnswer({required this.value, this.prediction});

  static SavedAnswer? fromJson(Object? json) {
    if (json is! Map) return null;
    final value = AnswerValue.fromJson(json['value']);
    if (value == null) return null;
    return SavedAnswer(
      value: value,
      prediction: AnswerValue.fromJson(json['prediction']),
    );
  }

  final AnswerValue value;
  final AnswerValue? prediction;
}

/// A reveal the couple kept (`list_saved_items`). Only revealed items can
/// be saved, so both answers are present; the server re-checks the reveal
/// for every row.
@immutable
class SavedItem {
  const SavedItem({
    required this.id,
    required this.kind,
    required this.item,
    required this.savedAt,
    required this.savedByMe,
    this.day,
    this.gameTypeId,
    this.guideId,
    this.revealedAt,
    this.mine,
    this.partner,
    this.outcome,
  });

  factory SavedItem.fromJson(Map<String, Object?> json) {
    final outcome = json['outcome'];
    return SavedItem(
      id: json['id']! as String,
      kind: ActivityKind.parse(json['kind']),
      item: ActivityItem.fromJson({
        ...json,
        'id': json['item_id'],
        'my_answered': true,
        'partner_answered': true,
        'revealed': true,
      }),
      day: _date(json['day']),
      gameTypeId: json['game_type_id'] as String?,
      guideId: json['guide_id'] as String?,
      revealedAt: _date(json['revealed_at']),
      savedAt: _date(json['saved_at']) ?? DateTime.now(),
      savedByMe: json['saved_by_me'] == true,
      mine: SavedAnswer.fromJson(json['mine']),
      partner: SavedAnswer.fromJson(json['partner']),
      outcome: outcome is Map
          ? ItemOutcome.fromJson(outcome.cast<String, Object?>())
          : null,
    );
  }

  /// The saved_items row id (also the pagination tie-breaker).
  final String id;
  final ActivityKind kind;

  /// The prompt, format and options, as both of you answered it.
  final ActivityItem item;

  /// The daily question's day, for daily items.
  final DateTime? day;
  final String? gameTypeId;
  final String? guideId;
  final DateTime? revealedAt;
  final DateTime savedAt;
  final bool savedByMe;
  final SavedAnswer? mine;
  final SavedAnswer? partner;
  final ItemOutcome? outcome;

  String get itemId => item.id;
}

/// Where the next page of saved items starts: the last row's
/// `(saved_at, id)`.
@immutable
class SavedCursor {
  const SavedCursor({required this.before, required this.beforeId});

  final DateTime before;
  final String beforeId;

  static SavedCursor? after(List<SavedItem> page) => page.isEmpty
      ? null
      : SavedCursor(before: page.last.savedAt, beforeId: page.last.id);
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
