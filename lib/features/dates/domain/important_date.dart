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

  final String id;
  final String title;
  final DateTime date;
  final DateKind kind;
  final bool recurring;

  /// The next day this falls on, from [today] on (today included); null for
  /// a one-off date that has passed.
  DateTime? nextOccurrence(DateTime today) =>
      nextOccurrenceOf(date, today, recurring: recurring);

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
