import 'package:flutter/foundation.dart';

/// When a plan happens. An exact day, or a broad window that is stored as
/// the window it meant on the day it was chosen — never as a fake date.
enum PlanWhen {
  date('date'),
  thisWeek('this_week'),
  thisWeekend('this_weekend'),
  nextWeek('next_week');

  const PlanWhen(this.wire);
  final String wire;

  static PlanWhen? parse(Object? v) {
    for (final w in values) {
      if (w.wire == v) return w;
    }
    return null;
  }

  bool get isBroad => this != PlanWhen.date;
}

/// A saved date idea as the couple's plan (`save_date_plan`, couple-shared).
/// Every field is optional: a plain save is a plan with nothing filled in.
@immutable
class DatePlan {
  const DatePlan({
    required this.planId,
    required this.ideaId,
    this.venue,
    this.photoPath,
    this.when,
    this.date,
    this.windowStart,
    this.windowEnd,
    this.remind = true,
    this.updatedAt,
  });

  /// Reads both the table row (`plan_when`, `plan_date`) and the RPC's
  /// shape (`when`, `date`).
  factory DatePlan.fromJson(Map<String, Object?> json) => DatePlan(
    planId: json['plan_id']! as String,
    ideaId: json['idea_id']! as String,
    venue: json['venue'] as String?,
    photoPath: json['photo_path'] as String?,
    when: PlanWhen.parse(json['plan_when'] ?? json['when']),
    date: _day(json['plan_date'] ?? json['date']),
    windowStart: _day(json['window_start']),
    windowEnd: _day(json['window_end']),
    remind: (json['remind'] as bool?) ?? true,
    updatedAt: DateTime.tryParse((json['updated_at'] as String?) ?? ''),
  );

  /// The table columns [DatePlan.fromJson] reads.
  static const columns =
      'idea_id, plan_id, venue, photo_path, plan_when, plan_date, '
      'window_start, window_end, remind, updated_at';

  final String planId;
  final String ideaId;
  final String? venue;
  final String? photoPath;
  final PlanWhen? when;

  /// Set only for [PlanWhen.date].
  final DateTime? date;

  /// Set only for the broad choices (inclusive days).
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final bool remind;
  final DateTime? updatedAt;

  /// Nothing added beyond the save itself.
  bool get isBare => venue == null && photoPath == null && when == null;

  /// A reminder goes out the day before an exact date.
  bool get remindsDayBefore => when == PlanWhen.date && remind;

  /// Whether the plan's time has passed on [today] (a day, no time).
  bool isPast(DateTime today) {
    final end = when == PlanWhen.date ? date : windowEnd;
    return end != null &&
        end.isBefore(DateTime(today.year, today.month, today.day));
  }

  static DateTime? _day(Object? v) {
    if (v is! String || v.length < 10) return null;
    final d = DateTime.tryParse(v.substring(0, 10));
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }
}

/// What the plan editor sends: the whole plan (null clears a field).
@immutable
class PlanDraft {
  const PlanDraft({
    this.venue,
    this.when,
    this.date,
    this.photoPath,
    this.remind = true,
  });

  factory PlanDraft.of(DatePlan? plan) => PlanDraft(
    venue: plan?.venue,
    when: plan?.when,
    date: plan?.date,
    photoPath: plan?.photoPath,
    remind: plan?.remind ?? true,
  );

  final String? venue;
  final PlanWhen? when;
  final DateTime? date;
  final String? photoPath;
  final bool remind;

  PlanDraft copyWith({
    String? venue,
    bool clearVenue = false,
    PlanWhen? when,
    bool clearWhen = false,
    DateTime? date,
    String? photoPath,
    bool clearPhoto = false,
    bool? remind,
  }) => PlanDraft(
    venue: clearVenue ? null : (venue ?? this.venue),
    when: clearWhen ? null : (when ?? this.when),
    date: clearWhen ? null : (date ?? this.date),
    photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    remind: remind ?? this.remind,
  );

  /// The editor can't send this yet: an exact day without a day.
  bool get incomplete => when == PlanWhen.date && date == null;

  Map<String, Object?> toParams(String ideaId) {
    final v = venue?.trim();
    return {
      'p_idea': ideaId,
      'p_venue': v == null || v.isEmpty ? null : v,
      'p_when': when?.wire,
      'p_date': when == PlanWhen.date && date != null
          ? '${date!.year.toString().padLeft(4, '0')}-'
                '${date!.month.toString().padLeft(2, '0')}-'
                '${date!.day.toString().padLeft(2, '0')}'
          : null,
      'p_photo_path': photoPath,
      'p_remind': remind,
    };
  }
}
