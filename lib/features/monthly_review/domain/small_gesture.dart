import 'package:flutter/foundation.dart';

import 'review_items.dart';
import 'review_models.dart';

/// One small thing the partner asked for or offered, in their own words
/// ("küçük jest"). Nothing here is inferred: an idea exists only because the
/// partner wrote it themselves after the talk (`opn_12`, a small wish, or
/// `opn_13`, a small intention) and chose to put it on the postcard, which is
/// the only way the server lets it reach you.
@immutable
class GestureIdea {
  const GestureIdea({
    required this.monthKey,
    required this.key,
    required this.text,
  });

  /// `2026-10`: the month of the review the words were written in.
  final String monthKey;

  /// `opn_12` or `opn_13`.
  final String key;

  /// The partner's words, as written.
  final String text;

  /// Stable, for remembering that it was done.
  String get id => '$monthKey:$key';

  /// A wish addressed to you (a request) rather than a thing they meant to
  /// do for you.
  bool get isWish => key == afterItemKeys.first;
}

/// The ideas the partner left on the postcards of the month before [today]'s
/// (the wishes are "for next month"), a wish first and then an intention.
/// Only the partner's own words, only when they are on a card you can see.
List<GestureIdea> gestureIdeas(List<MonthlyCard> cards, DateTime today) {
  final out = <GestureIdea>[];
  for (final card in cards) {
    final age =
        (today.year - card.month.year) * 12 + today.month - card.month.month;
    if (age != 1) continue;
    for (final key in afterItemKeys) {
      for (final p in card.promises) {
        if (!p.mine && p.key == key && p.text.trim().isNotEmpty) {
          out.add(
            GestureIdea(monthKey: card.monthKey, key: key, text: p.text.trim()),
          );
        }
      }
    }
  }
  return out;
}
