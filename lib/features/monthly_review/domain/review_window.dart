import 'package:flutter/foundation.dart';

/// When "Bu Ay Biz" (the monthly review) is offered.
///
/// The review belongs to a calendar month and is offered in that month's
/// **last five days**, in Turkey's civil time (UTC+3 all year since 2016, so
/// no daylight-saving rules are needed). For two days after the month ends the
/// previous month's review stays reachable but quiet (never promoted). The
/// rule is pure: a [DateTime] in, a [ReviewWindow] out, so it is tested for
/// 28/29/30/31-day months, the year change and the time zone.
@immutable
class ReviewWindow {
  const ReviewWindow._(this.phase, this.month, this.daysLeft);

  /// Not in a window: the entry does not appear in Keşfet.
  static const none = ReviewWindow._(ReviewPhase.none, null, 0);

  /// The phase of the offer.
  final ReviewPhase phase;

  /// The month being reviewed (the year and month; the day is 1).
  final DateTime? month;

  /// Days left including today while [phase] is [ReviewPhase.open] (5…1);
  /// days left in the quiet tail while [ReviewPhase.grace] (2…1).
  final int daysLeft;

  bool get isOpen => phase == ReviewPhase.open;
  bool get isGrace => phase == ReviewPhase.grace;
  bool get isNone => phase == ReviewPhase.none;

  /// A stable key for the reviewed month: `2026-10`.
  String get monthKey => month == null ? '' : monthKeyOf(month!);

  /// `2026-10` for any date in October 2026.
  static String monthKeyOf(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

  /// Turkey's civil time for an instant (UTC+3, no daylight saving).
  static DateTime inTurkey(DateTime instant) =>
      instant.toUtc().add(const Duration(hours: 3));

  /// The last day number of [year]-[month].
  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  /// How many days at the end of a month the review is offered.
  static const openDays = 5;

  /// How many days after a month ends its review is still reachable, quietly.
  static const graceDays = 2;

  /// The window for the instant [now] (any time zone; read in Turkey's).
  static ReviewWindow of(DateTime now) {
    final t = inTurkey(now);
    final last = daysInMonth(t.year, t.month);
    final left = last - t.day + 1; // today counts
    if (left <= openDays) {
      return ReviewWindow._(
        ReviewPhase.open,
        DateTime.utc(t.year, t.month),
        left,
      );
    }
    if (t.day <= graceDays) {
      final prev = DateTime.utc(t.year, t.month - 1);
      return ReviewWindow._(ReviewPhase.grace, prev, graceDays - t.day + 1);
    }
    return none;
  }

  @override
  bool operator ==(Object other) =>
      other is ReviewWindow &&
      other.phase == phase &&
      other.month == month &&
      other.daysLeft == daysLeft;

  @override
  int get hashCode => Object.hash(phase, month, daysLeft);

  @override
  String toString() => 'ReviewWindow($phase, $monthKey, $daysLeft)';
}

enum ReviewPhase {
  /// Outside any window.
  none,

  /// The last five days of the month: promoted near the top of Keşfet.
  open,

  /// The first two days of the next month: reachable, never promoted.
  grace,
}
