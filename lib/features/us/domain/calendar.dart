/// Calendar-day arithmetic for the couple space.
///
/// Every function reads only the year, month and day fields of its inputs
/// and works on UTC midnights internally, so results never depend on the
/// device time zone, daylight-saving jumps or the time of day a date was
/// stored with. Callers convert instants (`revealed_at`) to the local day
/// first; date-only values (`relationship_start`, `day`) pass through as-is.
library;

/// The calendar day of [d] as a UTC midnight.
DateTime calendarDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Whole calendar days from [from] to [to] (negative when [to] is earlier).
int daysBetween(DateTime from, DateTime to) =>
    calendarDay(to).difference(calendarDay(from)).inDays;

/// [d] moved by [days] calendar days.
DateTime addDays(DateTime d, int days) =>
    DateTime.utc(d.year, d.month, d.day + days);

bool isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// The [years]th anniversary of [start]. A 29 February start is celebrated
/// on 28 February in common years, so the day never slips into March.
DateTime anniversary(DateTime start, int years) {
  final year = start.year + years;
  final day = start.month == 2 && start.day == 29 && !isLeapYear(year)
      ? 28
      : start.day;
  return DateTime.utc(year, start.month, day);
}

/// Whether [a] and [b] fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The first day of [d]'s month.
DateTime monthOf(DateTime d) => DateTime.utc(d.year, d.month);
