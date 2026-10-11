import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../couple/domain/connected_moment_rule.dart' show daysTogether;
import '../../question/domain/activity_item.dart';
import 'calendar.dart';
import 'timeline_entry.dart';

/// Kinds of moment the couple space marks on its own. All are derived from
/// dates and counts the couple already has; none asks them to do anything.
enum MilestoneKind {
  /// The relationship start date the couple gave ("Hikâyenizin ilk günü").
  storyStart,

  /// The day both partners were linked in ATCHA.
  connected,

  /// The 100th, 500th, 1000th… day together (the start date is day 1).
  dayCount,

  /// A calendar anniversary of the start.
  anniversary,

  /// 10, 25, 50… questions answered together.
  answersTogether,

  /// The first daily question both answered, quoted back.
  firstAnswer,

  /// "1 yıl önce bugün": a question answered exactly a year ago, quoted.
  onThisDay,
}

@immutable
class Milestone {
  const Milestone({
    required this.kind,
    required this.date,
    this.value = 0,
    this.quote,
    this.quoteDay,
    this.itemId,
  });

  final MilestoneKind kind;

  /// The calendar day it belongs to (UTC midnight).
  final DateTime date;

  /// Day number ([MilestoneKind.dayCount], [MilestoneKind.connected]), years
  /// ([MilestoneKind.anniversary], [MilestoneKind.onThisDay]) or count
  /// ([MilestoneKind.answersTogether]). 0 when the kind has no number.
  final int value;

  /// A prompt quoted back from that day, where one exists.
  final LocalizedText? quote;
  final DateTime? quoteDay;

  /// The revealed item the quote comes from (opens the answers).
  final String? itemId;

  String get key => '${kind.name}:$value:${date.toIso8601String()}';

  @override
  bool operator ==(Object other) =>
      other is Milestone &&
      other.kind == kind &&
      other.date == date &&
      other.value == value &&
      other.quote == quote &&
      other.quoteDay == quoteDay &&
      other.itemId == itemId;

  @override
  int get hashCode => Object.hash(kind, date, value, quote, quoteDay, itemId);

  @override
  String toString() => 'Milestone($key)';
}

/// Day numbers worth marking: 100, 500, 1000, then every thousand.
Iterable<int> dayMilestoneNumbers() sync* {
  yield 100;
  yield 500;
  for (var n = 1000; ; n += 1000) {
    yield n;
  }
}

/// Answered-together counts worth marking, then every thousand after 1000.
Iterable<int> answerMilestoneCounts() sync* {
  yield* const [10, 25, 50, 100, 250, 500];
  for (var n = 1000; ; n += 1000) {
    yield n;
  }
}

/// The couple's running day count and the next date on the horizon.
@immutable
class CoupleClock {
  const CoupleClock({
    this.origin,
    this.dayNumber,
    this.next,
    this.daysUntilNext,
  });

  static const none = CoupleClock();

  /// Day 1: the relationship start, or the day they connected without one.
  final DateTime? origin;

  /// Today's day number (the origin is day 1). Null without an origin.
  final int? dayNumber;

  /// The nearest upcoming day or anniversary milestone, strictly after today.
  final Milestone? next;
  final int? daysUntilNext;
}

/// Day 1 of the story: the relationship start when it is set and not in the
/// future, otherwise the day the couple connected. Null when neither exists.
DateTime? storyOrigin({
  required DateTime today,
  DateTime? relationshipStart,
  DateTime? connectedAt,
}) {
  for (final candidate in [relationshipStart, connectedAt]) {
    if (candidate != null && daysBetween(candidate, today) >= 0) {
      return calendarDay(candidate);
    }
  }
  return null;
}

/// Day count and next milestone for the Biz header.
CoupleClock coupleClock({
  required DateTime today,
  DateTime? relationshipStart,
  DateTime? connectedAt,
}) {
  final origin = storyOrigin(
    today: today,
    relationshipStart: relationshipStart,
    connectedAt: connectedAt,
  );
  if (origin == null) return CoupleClock.none;
  final dayNumber = daysTogether(origin, today);

  Milestone? nextDay;
  for (final n in dayMilestoneNumbers()) {
    if (n > dayNumber) {
      nextDay = Milestone(
        kind: MilestoneKind.dayCount,
        date: addDays(origin, n - 1),
        value: n,
      );
      break;
    }
  }
  var years = 1;
  while (daysBetween(today, anniversary(origin, years)) <= 0) {
    years++;
  }
  final nextYear = Milestone(
    kind: MilestoneKind.anniversary,
    date: anniversary(origin, years),
    value: years,
  );
  final next = nextDay != null && nextDay.date.isBefore(nextYear.date)
      ? nextDay
      : nextYear;
  return CoupleClock(
    origin: origin,
    dayNumber: dayNumber,
    next: next,
    daysUntilNext: daysBetween(today, next.date),
  );
}

/// Every milestone that has happened (today included), newest first, limited
/// to what can sit correctly among the entries loaded so far.
///
/// [entries] is the loaded timeline, newest first. [complete] says the whole
/// timeline is loaded. Until it is, a milestone is only placed when it is
/// newer than the oldest loaded day, so nothing ever appears above entries
/// that are still to load.
///
/// Answered-together counts are placed on the entry where the count crosses
/// the threshold. With the full history loaded they are counted from the
/// first entry; before that they are counted back from
/// [answeredTogetherTotal] (all-time, from `insights().totals`). A daily
/// answer is one question, a game round is its question count.
List<Milestone> pastMilestones({
  required DateTime today,
  DateTime? relationshipStart,
  DateTime? connectedAt,
  List<TimelineEntry> entries = const [],
  bool complete = true,
  int? answeredTogetherTotal,
  AnswerEntry? onThisDay,
}) {
  final out = <Milestone>[];
  final start =
      relationshipStart != null && daysBetween(relationshipStart, today) >= 0
      ? calendarDay(relationshipStart)
      : null;
  final connected = connectedAt != null && daysBetween(connectedAt, today) >= 0
      ? calendarDay(connectedAt)
      : null;
  final origin = start ?? connected;

  if (origin != null) {
    final dayNumber = daysTogether(origin, today);
    for (final n in dayMilestoneNumbers()) {
      if (n > dayNumber) break;
      out.add(
        Milestone(
          kind: MilestoneKind.dayCount,
          date: addDays(origin, n - 1),
          value: n,
        ),
      );
    }
    for (var y = 1; daysBetween(anniversary(origin, y), today) >= 0; y++) {
      out.add(
        Milestone(
          kind: MilestoneKind.anniversary,
          date: anniversary(origin, y),
          value: y,
        ),
      );
    }
  }
  if (start != null) {
    out.add(Milestone(kind: MilestoneKind.storyStart, date: start, value: 1));
  }
  if (connected != null && (start == null || connected != start)) {
    final n = start == null ? 1 : daysTogether(start, connected);
    out.add(
      Milestone(
        kind: MilestoneKind.connected,
        date: connected,
        value: math.max(n, 0),
      ),
    );
  }

  out.addAll(
    _countMilestones(entries, complete: complete, total: answeredTogetherTotal),
  );

  if (complete) {
    final first = entries.whereType<AnswerEntry>().lastOrNull;
    if (first != null) {
      out.add(
        Milestone(
          kind: MilestoneKind.firstAnswer,
          date: first.day,
          quote: first.prompt,
          quoteDay: first.day,
          itemId: first.id,
        ),
      );
    }
  }

  if (onThisDay != null) {
    out.add(
      Milestone(
        kind: MilestoneKind.onThisDay,
        date: calendarDay(today),
        value: today.year - onThisDay.day.year,
        quote: onThisDay.prompt,
        quoteDay: onThisDay.day,
        itemId: onThisDay.id,
      ),
    );
  }

  final oldestLoaded = entries.isEmpty
      ? null
      : entries.map((e) => e.day).reduce((a, b) => a.isBefore(b) ? a : b);
  final visible = complete
      ? out
      : [
          for (final m in out)
            if (m.kind == MilestoneKind.onThisDay ||
                (oldestLoaded != null && _fitsAbove(m, oldestLoaded)))
              m,
        ];
  visible.sort((a, b) => b.date.compareTo(a.date));
  return visible;
}

/// Whether [m] can be shown while entries older than [oldestLoaded] may
/// still arrive. A milestone on that same day is fine when it reads above
/// the day's entries; beginnings read below them, so they wait.
bool _fitsAbove(Milestone m, DateTime oldestLoaded) =>
    m.date.isAfter(oldestLoaded) ||
    (m.date == oldestLoaded &&
        m.kind != MilestoneKind.connected &&
        m.kind != MilestoneKind.storyStart);

List<Milestone> _countMilestones(
  List<TimelineEntry> entries, {
  required bool complete,
  int? total,
}) {
  final weighted = [
    for (final e in entries)
      if (e.questionCount > 0) e,
  ];
  if (weighted.isEmpty) return const [];
  final out = <Milestone>[];
  void crossings(int before, int after, TimelineEntry at) {
    for (final t in answerMilestoneCounts()) {
      if (t > after) break;
      if (t > before) {
        out.add(
          Milestone(
            kind: MilestoneKind.answersTogether,
            date: at.day,
            value: t,
          ),
        );
      }
    }
  }

  if (complete) {
    var count = 0;
    for (final e in weighted.reversed) {
      final before = count;
      count += e.questionCount;
      crossings(before, count, e);
    }
  } else if (total != null) {
    final loaded = weighted.fold<int>(0, (sum, e) => sum + e.questionCount);
    var after = math.max(total, loaded);
    for (final e in weighted) {
      final before = after - e.questionCount;
      crossings(before, after, e);
      after = before;
    }
  }
  return out;
}

/// The `p_before` cursor for looking up "a year ago today": two days past
/// that date, so an answer revealed a day late is still in the page.
DateTime onThisDayCursor(DateTime today) =>
    addDays(anniversary(calendarDay(today), -1), 2);

/// The revealed daily question from exactly a year ago, if [candidates]
/// hold one. A 29 February answer comes back on 28 February in common years.
/// An answer from that exact calendar date wins over a clamped 29 February.
AnswerEntry? findOnThisDay(List<TimelineEntry> candidates, DateTime today) {
  final yearAgo = [
    for (final e in candidates.whereType<AnswerEntry>())
      if (today.year - e.day.year == 1 &&
          isSameDay(anniversary(e.day, 1), today))
        e,
  ];
  return yearAgo.where((e) => e.day.day == today.day).firstOrNull ??
      yearAgo.firstOrNull;
}
