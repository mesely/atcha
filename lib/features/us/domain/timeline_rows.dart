import 'package:flutter/foundation.dart';

import 'calendar.dart';
import 'insight_facts.dart';
import 'milestones.dart';
import 'timeline_entry.dart';

/// One row of the Biz timeline, in display order.
@immutable
sealed class UsRow {
  const UsRow();

  /// Stable identity for list diffing and keys.
  String get key;
}

/// "EKİM 2026": opens a month.
final class MonthHeaderRow extends UsRow {
  const MonthHeaderRow(this.month);

  /// First day of the month (UTC midnight).
  final DateTime month;

  @override
  String get key => 'month:${month.year}-${month.month}';
}

/// The "Bu ay" paragraph under the current month's header.
final class InsightsRow extends UsRow {
  const InsightsRow(this.facts);
  final List<InsightFact> facts;

  @override
  String get key => 'insights';
}

final class EntryRow extends UsRow {
  const EntryRow(this.entry, {required this.showDate});

  final TimelineEntry entry;

  /// False for the second and later entries of a day: the date gutter is
  /// printed once per day, like a diary.
  final bool showDate;

  @override
  String get key => entry.key;
}

final class MilestoneRow extends UsRow {
  const MilestoneRow(
    this.milestone, {
    required this.accent,
    this.followsMilestone = false,
  });

  final Milestone milestone;

  /// Only the newest milestone carries the accent.
  final bool accent;

  /// Directly under another milestone: the two share one hairline.
  final bool followsMilestone;

  @override
  String get key => 'milestone:${milestone.key}';
}

/// Within one day: what the day *is* (a count, an anniversary, a quote from
/// the past) reads first, then what the couple did, then the beginnings
/// (connecting, the start of the story), which are the oldest thing that day.
int _rank(Object item) => switch (item) {
  Milestone(kind: MilestoneKind.connected || MilestoneKind.storyStart) => 2,
  Milestone() => 0,
  _ => 1,
};

/// Merges entries (newest first, as the server orders them) and milestones
/// into month-grouped rows. The current month gets the "Bu ay" block when
/// [facts] is not empty, even before anything is logged in it.
List<UsRow> buildTimelineRows({
  required List<TimelineEntry> entries,
  required List<Milestone> milestones,
  required DateTime today,
  List<InsightFact> facts = const [],
}) {
  // A milestone quoting an answer from its own day (the first answer) is
  // that answer's entry: printing both would say the same line twice.
  final quotedSameDay = {
    for (final m in milestones)
      if (m.itemId != null && m.quoteDay != null && m.quoteDay == m.date)
        m.itemId,
  };
  final items = <({DateTime day, int rank, int order, Object item})>[
    for (final (i, e) in entries.indexed)
      if (!(e is AnswerEntry && quotedSameDay.contains(e.id)))
        (day: e.day, rank: _rank(e), order: i, item: e),
    for (final (i, m) in milestones.indexed)
      (day: m.date, rank: _rank(m), order: i, item: m),
  ];
  items.sort((a, b) {
    final byDay = b.day.compareTo(a.day);
    if (byDay != 0) return byDay;
    final byRank = a.rank.compareTo(b.rank);
    return byRank != 0 ? byRank : a.order.compareTo(b.order);
  });

  final thisMonth = monthOf(today);
  final rows = <UsRow>[];
  DateTime? month;
  var accentUsed = false;
  void openMonth(DateTime m) {
    month = m;
    rows.add(MonthHeaderRow(m));
    if (m == thisMonth && facts.isNotEmpty) rows.add(InsightsRow(facts));
  }

  if (facts.isNotEmpty &&
      (items.isEmpty || monthOf(items.first.day).isBefore(thisMonth))) {
    openMonth(thisMonth);
  }
  for (final it in items) {
    final m = monthOf(it.day);
    if (m != month) openMonth(m);
    switch (it.item) {
      case final TimelineEntry e:
        final previous = rows.last;
        final continues =
            previous is EntryRow && isSameDay(previous.entry.day, e.day);
        rows.add(EntryRow(e, showDate: !continues));
      case final Milestone ms:
        rows.add(
          MilestoneRow(
            ms,
            accent: !accentUsed,
            followsMilestone: rows.last is MilestoneRow,
          ),
        );
        accentUsed = true;
    }
  }
  return rows;
}
