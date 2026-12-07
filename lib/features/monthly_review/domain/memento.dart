import 'package:flutter/foundation.dart';

import '../../guides/domain/guide.dart';
import '../../us/domain/milestones.dart';
import 'review_models.dart';

/// What a keepsake is. Evidence-aligned only: something the two of you did
/// or reached together, never a count, a level or a reward for activity.
enum MementoKind {
  /// A month looked back on together: its postcard, sealed (or half sealed).
  monthlySeal,

  /// A Yolculuk (guide) you completed together.
  journeyCompleted,

  /// A meaningful moment in your shared history (a first day, an
  /// anniversary, a hundredth day).
  milestone,
}

/// One keepsake in the collection, on its own day.
@immutable
class Memento {
  const Memento._({
    required this.kind,
    required this.date,
    required this.id,
    this.card,
    this.journey,
    this.milestone,
  });

  /// A month's postcard, on the month's last day.
  factory Memento.card(MonthlyCard card) => Memento._(
    kind: MementoKind.monthlySeal,
    date: DateTime.utc(card.month.year, card.month.month + 1, 0),
    id: 'card:${card.id}',
    card: card,
  );

  factory Memento.journey(GuideSessionSummary session) => Memento._(
    kind: MementoKind.journeyCompleted,
    date: _day(session.completedAt!),
    id: 'journey:${session.id}',
    journey: session,
  );

  factory Memento.milestone(Milestone milestone) => Memento._(
    kind: MementoKind.milestone,
    date: _day(milestone.date),
    id: 'milestone:${milestone.key}',
    milestone: milestone,
  );

  final MementoKind kind;

  /// The calendar day it belongs to (UTC midnight).
  final DateTime date;

  /// Stable, for keys and de-duplication.
  final String id;
  final MonthlyCard? card;
  final GuideSessionSummary? journey;
  final Milestone? milestone;

  String get monthKey =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
}

DateTime _day(DateTime d) {
  final local = d.isUtc ? d : d.toUtc();
  return DateTime.utc(local.year, local.month, local.day);
}

/// The milestones worth keeping: dates the couple gave and the days that mark
/// a stretch of time together. Answer counts are left out on purpose: a count
/// is a score by another name.
const _keptMilestones = {
  MilestoneKind.storyStart,
  MilestoneKind.connected,
  MilestoneKind.dayCount,
  MilestoneKind.anniversary,
  MilestoneKind.firstAnswer,
};

/// The collection, newest first, from three sources the server already holds:
/// the monthly cards, the journeys finished together, and the milestones.
List<Memento> buildMementos({
  List<MonthlyCard> cards = const [],
  List<GuideSessionSummary> journeys = const [],
  List<Milestone> milestones = const [],
}) {
  final out = <Memento>[
    for (final c in cards) Memento.card(c),
    for (final j in journeys)
      if (j.completedAt != null) Memento.journey(j),
    for (final m in milestones)
      if (_keptMilestones.contains(m.kind)) Memento.milestone(m),
  ];
  // Newest first; a stable order for ties (cards, then journeys, then days).
  out.sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : a.kind.index.compareTo(b.kind.index);
  });
  return out;
}

/// Keepsakes under one heading: a month and year for postcards and
/// journeys, the year alone ([month] null) for a run of milestones.
@immutable
class MementoGroup {
  const MementoGroup({required this.year, this.month, required this.items});

  final int year;

  /// Null for a year's run of milestones: each carries its own date.
  final int? month;
  final List<Memento> items;
}

/// The collection under headings (newest first), so it reads as a
/// chronology and not as an inventory. Postcards and journeys sit under
/// their month; milestones gather in one tight run under their year, unless
/// they share a month that already has a heading.
List<MementoGroup> groupMementos(List<Memento> mementos) {
  final groups = <MementoGroup>[];
  for (final m in mementos) {
    final stamp = m.kind == MementoKind.milestone;
    final last = groups.isEmpty ? null : groups.last;
    final fits =
        last != null &&
        last.year == m.date.year &&
        (last.month == m.date.month || (stamp && last.month == null));
    if (fits) {
      last.items.add(m);
    } else {
      groups.add(
        MementoGroup(
          year: m.date.year,
          month: stamp ? null : m.date.month,
          items: [m],
        ),
      );
    }
  }
  return groups;
}
