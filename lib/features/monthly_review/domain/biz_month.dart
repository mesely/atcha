import 'package:flutter/foundation.dart';

import 'review_entry_rules.dart';
import 'review_models.dart';

/// What Biz's "Bu ay" card says.
enum BizMonthKind {
  /// A review is in reach for you (an invitation, one begun, one waiting,
  /// the answers open, the quiet two days).
  review,

  /// The latest postcard, as it stands (sealed, half sealed, or open).
  card,

  /// Nothing to report: say when the ritual comes round.
  idle,
}

@immutable
class BizMonth {
  const BizMonth(this.kind, {this.entry = ReviewEntryKind.none, this.card});

  final BizMonthKind kind;
  final ReviewEntryKind entry;
  final MonthlyCard? card;
}

/// How many calendar months back a postcard still counts as "this month's"
/// (the current month and the one before; after that it lives in the
/// collection and the card goes back to saying when the ritual comes round).
const _recentMonths = 1;

/// Decides what the "Bu ay" card shows from where the review stands now, and
/// the postcards the couple has. The review in reach wins; then the latest
/// recent postcard; otherwise the card says when the ritual comes round.
/// Never a zero, never a gap where a month was missed.
BizMonth bizMonth({
  required ReviewEntryKind entry,
  required List<MonthlyCard> cards,
  required DateTime today,
}) {
  if (entry != ReviewEntryKind.none) {
    return BizMonth(BizMonthKind.review, entry: entry);
  }
  if (cards.isNotEmpty) {
    final latest = ([
      ...cards,
    ]..sort((a, b) => b.month.compareTo(a.month))).first;
    final age =
        (today.year - latest.month.year) * 12 +
        (today.month - latest.month.month);
    if (age >= 0 && age <= _recentMonths) {
      return BizMonth(BizMonthKind.card, card: latest);
    }
  }
  return const BizMonth(BizMonthKind.idle);
}
