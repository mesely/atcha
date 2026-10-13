import 'package:flutter/foundation.dart';

import 'memory.dart';

/// A simple album: memories gathered by what they already say about
/// themselves (the relationship year they fall in, or their category).
///
/// Albums are views, not storage: nothing is copied or moved, so both
/// partners keep editing the same memory, creator/editor attribution stays,
/// and couple isolation is the memories' own.
@immutable
class MemoryAlbum {
  const MemoryAlbum.year(int this.year) : category = null;
  const MemoryAlbum.category(MemoryCategory this.category) : year = null;

  /// 1 = the first year together (from the relationship start).
  final int? year;
  final MemoryCategory? category;

  String get key => year != null ? 'year:$year' : 'category:${category!.name}';

  bool contains(Memory m, DateTime? start) {
    if (category != null) return m.category == category;
    if (start == null) return false;
    final from = anniversary(start, year! - 1);
    final to = anniversary(start, year!);
    final day = DateTime(
      m.happenedOn.year,
      m.happenedOn.month,
      m.happenedOn.day,
    );
    return !day.isBefore(from) && day.isBefore(to);
  }

  @override
  bool operator ==(Object other) => other is MemoryAlbum && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

/// The [n]th anniversary of [start] (n = 0 is the start itself).
DateTime anniversary(DateTime start, int n) =>
    DateTime(start.year + n, start.month, start.day);

/// The categories worth an album, in the order they are shown.
const albumCategories = [
  MemoryCategory.trip,
  MemoryCategory.date,
  MemoryCategory.home,
  MemoryCategory.milestone,
  MemoryCategory.moment,
];

/// Albums that have at least one memory: relationship years first (oldest
/// first, "our first year" leading), then categories.
List<MemoryAlbum> albumsFor(List<Memory> memories, DateTime? start) {
  final years = <int>{};
  if (start != null) {
    for (final m in memories) {
      final y = relationshipYear(start, m.happenedOn);
      if (y != null) years.add(y);
    }
  }
  return [
    for (final y in years.toList()..sort()) MemoryAlbum.year(y),
    for (final c in albumCategories)
      if (memories.any((m) => m.category == c)) MemoryAlbum.category(c),
  ];
}

/// Which year together [day] falls in (1-based), or null before the start.
int? relationshipYear(DateTime start, DateTime day) {
  final d = DateTime(day.year, day.month, day.day);
  if (d.isBefore(DateTime(start.year, start.month, start.day))) return null;
  var n = 1;
  while (!d.isBefore(anniversary(start, n))) {
    n++;
  }
  return n;
}

/// Years completed when [today] is an anniversary or up to six days after
/// one (the rewind stays a week); null otherwise or before the first one.
int? rewindYears(DateTime? start, DateTime today) {
  if (start == null) return null;
  // UTC calendar days: a daylight-saving night must not shorten a day.
  final t = DateTime.utc(today.year, today.month, today.day);
  for (var n = 1; n <= 120; n++) {
    final a = DateTime.utc(start.year + n, start.month, start.day);
    if (a.isAfter(t)) return null;
    final since = t.difference(a).inDays;
    if (since <= 6) return n;
  }
  return null;
}
