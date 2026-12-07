import 'package:flutter/foundation.dart';

/// The couple's weekly memory streak (`memory_week_streak`): the weeks in a
/// row, Monday to Sunday on the couple's calendar, in which one of you added
/// a memory. An empty week so far does not break it; only a whole week
/// passing empty does.
@immutable
class MemoryStreak {
  const MemoryStreak({
    required this.weeks,
    required this.thisWeek,
    required this.weekStart,
    this.recent = const [],
  });

  factory MemoryStreak.fromJson(Map<String, Object?> json) => MemoryStreak(
    weeks: (json['weeks'] as num?)?.toInt() ?? 0,
    thisWeek: json['this_week'] == true,
    weekStart: DateTime.parse(json['week_start']! as String),
    recent: [
      for (final d in (json['recent'] as List?) ?? const []) d == true,
    ],
  );

  /// Weeks in a row with a memory (this one included once it has one).
  final int weeks;

  /// This week already has a memory.
  final bool thisWeek;

  /// Monday of this week.
  final DateTime weekStart;

  /// The last weeks, oldest first, this week last: whether each had one.
  final List<bool> recent;

  /// Remembers which week a celebration was for.
  String get weekKey =>
      'memory-week:${weekStart.toIso8601String().substring(0, 10)}';
}
