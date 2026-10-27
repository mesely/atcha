import 'package:flutter/foundation.dart';

import 'activity_item.dart';

/// Result of a revealed item relative to the caller (`item_outcome`).
///
/// The server's payload also carries the scores of the partner guessing that
/// was removed in 1.1 (`my_prediction`, `partner_prediction`, …). Nothing
/// reads them any more; they are simply not parsed, so a row from before the
/// removal reads exactly like a new one.
@immutable
class ItemOutcome {
  const ItemOutcome({this.same, this.followUp});

  factory ItemOutcome.fromJson(Map<String, Object?> json) => ItemOutcome(
    same: json['same'] as bool?,
    followUp: json['follow_up'] is Map
        ? LocalizedText.fromJson(json['follow_up'])
        : null,
  );

  /// Both picked the same thing (structured formats only; null for text).
  final bool? same;

  /// A curated "talk about it" prompt for this question, handed out only
  /// after the reveal; null for most items.
  final LocalizedText? followUp;

  @override
  bool operator ==(Object other) =>
      other is ItemOutcome && other.same == same && other.followUp == followUp;

  @override
  int get hashCode => Object.hash(same, followUp);
}
