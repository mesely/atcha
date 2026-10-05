import 'package:flutter/foundation.dart';

/// Mirrors the `date_kind` enum in SQL.
enum DateKind {
  anniversary,
  birthday,
  custom;

  static DateKind parse(Object? v) =>
      values.firstWhere((k) => k.name == v, orElse: () => DateKind.custom);
}

/// Limits the server enforces (`important_dates` checks).
abstract final class ImportantDateRules {
  static const titleMax = 60;
  static final earliest = DateTime(1900);
}

/// A day that matters to the couple. Recurring dates come back every year;
/// a one-off date is passed once it has happened.
@immutable
class ImportantDate {
  const ImportantDate({
    required this.id,
    required this.title,
    required this.date,
    this.kind = DateKind.custom,
    this.recurring = true,
  });

  factory ImportantDate.fromJson(Map<String, Object?> json) => ImportantDate(
    id: json['id']! as String,
    title: (json['title'] as String?) ?? '',
    date: DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime(1970),
    kind: DateKind.parse(json['kind']),
    recurring: json['recurring'] != false,
  );

  /// The couple's own anniversary, derived from the shared
  /// `couples.relationship_start` (never a stored row). Its title is the
  /// screen's ("Yıldönümünüz"); it is edited in Settings, not deleted here.
  factory ImportantDate.relationship(DateTime start) => ImportantDate(
    id: relationshipId,
    title: '',
    date: DateTime(start.year, start.month, start.day),
    kind: DateKind.anniversary,
  );

  /// Id of the derived anniversary; stored rows are uuids, so it never
  /// collides with one.
  static const relationshipId = 'relationship-start';

  final String id;
  final String title;
  final DateTime date;
  final DateKind kind;
  final bool recurring;

  /// The built-in anniversary (see [ImportantDate.relationship]).
  bool get isRelationship => id == relationshipId;

  /// The next day this falls on, from [today] on (today included); null for
  /// a one-off date that has passed.
  DateTime? nextOccurrence(DateTime today) {
    // The day you started is not its own anniversary: the first one is a
    // year later.
    final from = isRelationship && !today.isAfter(date)
        ? date.add(const Duration(days: 1))
        : today;
    return nextOccurrenceOf(date, from, recurring: recurring);
  }

  ImportantDateDraft toDraft() => ImportantDateDraft(
    title: title,
    date: date,
    kind: kind,
    recurring: recurring,
  );
}

/// See [ImportantDate.nextOccurrence]. A 29 February falls on 28 February
/// in other years.
DateTime? nextOccurrenceOf(
  DateTime date,
  DateTime today, {
  required bool recurring,
}) {
  final day = DateTime(today.year, today.month, today.day);
  if (!recurring) {
    final d = DateTime(date.year, date.month, date.day);
    return d.isBefore(day) ? null : d;
  }
  DateTime inYear(int year) {
    final lastDay = DateTime(year, date.month + 1, 0).day;
    return DateTime(year, date.month, date.day > lastDay ? lastDay : date.day);
  }

  final thisYear = inYear(day.year);
  return thisYear.isBefore(day) ? inYear(day.year + 1) : thisYear;
}

/// Whole days from [today] to [day] (calendar days, DST-safe).
int daysBetween(DateTime today, DateTime day) => DateTime.utc(
  day.year,
  day.month,
  day.day,
).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

/// How far away a day is, as the horizon copy names it.
sealed class Distance {
  const Distance();

  /// Today, tomorrow, then days up to two weeks, weeks up to two months,
  /// months after that. Never a countdown to the hour.
  factory Distance.of(int days) {
    if (days <= 0) return const DistanceToday();
    if (days == 1) return const DistanceTomorrow();
    if (days < 14) return DistanceDays(days);
    if (days < 60) return DistanceWeeks((days / 7).round());
    return DistanceMonths((days / 30.4).round());
  }
}

final class DistanceToday extends Distance {
  const DistanceToday();
}

final class DistanceTomorrow extends Distance {
  const DistanceTomorrow();
}

final class DistanceDays extends Distance {
  const DistanceDays(this.count);
  final int count;
}

final class DistanceWeeks extends Distance {
  const DistanceWeeks(this.count);
  final int count;
}

final class DistanceMonths extends Distance {
  const DistanceMonths(this.count);
  final int count;
}

@immutable
class ImportantDateDraft {
  const ImportantDateDraft({
    required this.title,
    required this.date,
    this.kind = DateKind.custom,
    this.recurring = true,
  });

  final String title;
  final DateTime date;
  final DateKind kind;
  final bool recurring;

  bool get isValid {
    final t = title.trim();
    return t.isNotEmpty &&
        t.length <= ImportantDateRules.titleMax &&
        !date.isBefore(ImportantDateRules.earliest);
  }

  Map<String, Object?> toRow() => {
    'title': title.trim(),
    'date':
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}',
    'kind': kind.name,
    'recurring': recurring,
  };

  ImportantDateDraft copyWith({
    String? title,
    DateTime? date,
    DateKind? kind,
    bool? recurring,
  }) => ImportantDateDraft(
    title: title ?? this.title,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    recurring: recurring ?? this.recurring,
  );
}

/// The upcoming days a shelf shows: [stored] plus the couple's derived
/// anniversary when [relationshipStart] is set, soonest first; passed
/// one-off dates are left out. On a tie the anniversary comes first.
List<ImportantDate> upcomingWithAnniversary(
  List<ImportantDate> stored,
  DateTime today, {
  DateTime? relationshipStart,
}) {
  final all = [
    if (relationshipStart != null)
      ImportantDate.relationship(relationshipStart),
    for (final d in stored)
      if (!d.isRelationship) d,
  ];
  return [
    for (final d in sortByNext(all, today))
      if (d.nextOccurrence(today) != null) d,
  ];
}

/// Upcoming first (soonest on top), passed one-off dates last.
List<ImportantDate> sortByNext(List<ImportantDate> dates, DateTime today) {
  final upcoming =
      [
        for (final d in dates)
          if (d.nextOccurrence(today) != null) d,
      ]..sort(
        (a, b) => a.nextOccurrence(today)!.compareTo(b.nextOccurrence(today)!),
      );
  final past = [
    for (final d in dates)
      if (d.nextOccurrence(today) == null) d,
  ]..sort((a, b) => b.date.compareTo(a.date));
  return [...upcoming, ...past];
}

/// One upcoming day as the screen shows it: a stored date, or the
/// couple's own anniversary (from `couples.relationship_start`).
@immutable
class UpcomingDay {
  const UpcomingDay({
    required this.title,
    required this.kind,
    required this.next,
    required this.days,
    required this.recurring,
    this.date,
    this.years,
  });

  /// Null for the relationship anniversary.
  final ImportantDate? date;
  final String title;
  final DateKind kind;
  final DateTime next;

  /// Whole days from today ([next] − today), 0 on the day.
  final int days;
  final bool recurring;

  /// Which anniversary this is ("3. yıl"), for anniversaries whose first
  /// year is known; null otherwise.
  final int? years;

  bool get isRelationship => date == null;
}

/// The important-dates screen, planned: the next day as the hero, the rest
/// of this month, later, passed one-off dates, and the relationship
/// anniversary on its own row (unless it is the hero).
@immutable
class ImportantDatesPlan {
  const ImportantDatesPlan({
    this.hero,
    this.anniversary,
    this.thisMonth = const [],
    this.later = const [],
    this.past = const [],
  });

  final UpcomingDay? hero;

  /// The relationship anniversary when it is not the hero.
  final UpcomingDay? anniversary;
  final List<UpcomingDay> thisMonth;
  final List<UpcomingDay> later;
  final List<ImportantDate> past;
}

int? _yearsOf(DateTime first, DateTime next) {
  final n = next.year - first.year;
  return n > 0 ? n : null;
}

/// Plans [dates] for [today]. [relationshipStart] adds the couple's own
/// anniversary, titled [anniversaryTitle]. Ties keep the anniversary first,
/// then the stored dates soonest first.
ImportantDatesPlan planImportantDates(
  List<ImportantDate> dates,
  DateTime today, {
  DateTime? relationshipStart,
  String anniversaryTitle = '',
}) {
  final day = DateTime(today.year, today.month, today.day);
  final upcoming = <UpcomingDay>[];
  UpcomingDay? relationship;
  if (relationshipStart != null) {
    final next = nextOccurrenceOf(relationshipStart, day, recurring: true)!;
    relationship = UpcomingDay(
      title: anniversaryTitle,
      kind: DateKind.anniversary,
      next: next,
      days: daysBetween(day, next),
      recurring: true,
      years: _yearsOf(relationshipStart, next),
    );
    upcoming.add(relationship);
  }
  final past = <ImportantDate>[];
  for (final d in sortByNext(dates, day)) {
    final next = d.nextOccurrence(day);
    if (next == null) {
      past.add(d);
      continue;
    }
    upcoming.add(
      UpcomingDay(
        date: d,
        title: d.title,
        kind: d.kind,
        next: next,
        days: daysBetween(day, next),
        recurring: d.recurring,
        years: d.kind == DateKind.anniversary && d.recurring
            ? _yearsOf(d.date, next)
            : null,
      ),
    );
  }
  // Stable: equal days keep insertion order (the anniversary first).
  final ordered = [for (final (i, u) in upcoming.indexed) (i, u)]
    ..sort((a, b) {
      final c = a.$2.next.compareTo(b.$2.next);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  final sorted = [for (final e in ordered) e.$2];
  final hero = sorted.isEmpty ? null : sorted.first;
  final rest = [
    for (final u in sorted.skip(1))
      if (!u.isRelationship) u,
  ];
  bool sameMonth(DateTime d) => d.year == day.year && d.month == day.month;
  return ImportantDatesPlan(
    hero: hero,
    anniversary: identical(hero, relationship) ? null : relationship,
    thisMonth: [
      for (final u in rest)
        if (sameMonth(u.next)) u,
    ],
    later: [
      for (final u in rest)
        if (!sameMonth(u.next)) u,
    ],
    past: past,
  );
}
