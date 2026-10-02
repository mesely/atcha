import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import 'calendar.dart';

/// What a memory is about. Mirrors the `memory_category` enum in SQL.
enum MemoryCategory {
  moment,
  trip,
  date,
  home,
  milestone,
  other;

  static MemoryCategory parse(Object? v) =>
      values.firstWhere((c) => c.name == v, orElse: () => MemoryCategory.other);
}

/// Every row type this build renders, passed as `p_types` (a server called
/// without it returns only the original four, so older builds never see a
/// type they would drop).
const timelineTypes = [
  'answer',
  'game',
  'guide',
  'ask',
  'memory',
  'idea',
  'saved',
];

/// One row of the `timeline(p_before, p_limit)` RPC: something the couple
/// made together, placed on the day it belongs to.
///
/// [at] is the server's ordering key (an instant) and the pagination cursor.
/// [day] is the calendar day the entry is shown under: the question's day for
/// answers, the day it happened for memories, the local completion day for
/// games.
@immutable
sealed class TimelineEntry {
  const TimelineEntry({
    required this.id,
    required this.at,
    required this.day,
    required this.raw,
  });

  /// Parses one row; returns null for malformed rows and entry types this
  /// build doesn't know yet, so a newer server never breaks the list.
  static TimelineEntry? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final at = json['at'] is String
        ? DateTime.tryParse(json['at']! as String)
        : null;
    final data = json['data'];
    if (id is! String || at == null || data is! Map) return null;
    final d = data.cast<String, Object?>();
    final instant = at.toUtc();
    switch (json['type']) {
      case 'answer':
        final day = _date(d['day']) ?? at.toLocal();
        return AnswerEntry(
          id: id,
          at: instant,
          day: calendarDay(day),
          raw: json,
          prompt: LocalizedText.fromJson(d['prompt']),
          tone: Tone.parse(d['tone']),
          format: AnswerFormat.parse(d['format']),
          packId: d['pack_id'] as String?,
          activityId: d['activity_id'] as String?,
        );
      case 'game':
        return GameEntry(
          id: id,
          at: instant,
          day: calendarDay(at.toLocal()),
          raw: json,
          gameTypeId: (d['game_type_id'] as String?) ?? '',
          packId: d['pack_id'] as String?,
          total: (d['total'] as num?)?.toInt() ?? 0,
        );
      case 'memory':
        final happened = _date(d['happened_on']) ?? at.toLocal();
        return MemoryEntry(
          id: id,
          at: instant,
          day: calendarDay(happened),
          raw: json,
          title: (d['title'] as String?) ?? '',
          body: _nonEmpty(d['body']),
          locationLabel: _nonEmpty(d['location_label']),
          category: MemoryCategory.parse(d['category']),
          createdByMe: d['created_by_me'] == true,
          coverPath: d['cover_path'] as String?,
          photoCount: (d['photo_count'] as num?)?.toInt() ?? 0,
        );
      case 'idea':
        final ideaId = d['idea_id'];
        if (ideaId is! String) return null;
        return IdeaEntry(
          id: id,
          at: instant,
          day: calendarDay(at.toLocal()),
          raw: json,
          ideaId: ideaId,
          title: LocalizedText.fromJson(d['title']),
          savedByMe: d['saved_by_me'] == true,
        );
      case 'guide':
        return GuideEntry(
          id: id,
          at: instant,
          day: calendarDay(at.toLocal()),
          raw: json,
          guideId: (d['guide_id'] as String?) ?? '',
          title: LocalizedText.fromJson(d['title']),
          art: d['art'] as String?,
          category: d['category'] as String?,
          total: (d['total'] as num?)?.toInt() ?? 0,
        );
      case 'ask':
        return AskEntry(
          id: id,
          at: instant,
          day: calendarDay(at.toLocal()),
          raw: json,
          prompt: LocalizedText.fromJson(d['prompt']),
          format: AnswerFormat.parse(d['format']),
          activityId: d['activity_id'] as String?,
          askedByMe: d['asked_by_me'] == true,
        );
      case 'saved':
        final itemId = d['item_id'];
        if (itemId is! String) return null;
        return SavedEntry(
          id: id,
          at: instant,
          day: calendarDay(at.toLocal()),
          raw: json,
          itemId: itemId,
          activityId: d['activity_id'] as String?,
          kind: (d['kind'] as String?) ?? 'daily',
          prompt: LocalizedText.fromJson(d['prompt']),
          savedByMe: d['saved_by_me'] == true,
        );
    }
    return null;
  }

  final String id;
  final DateTime at;
  final DateTime day;

  /// The row exactly as the server sent it, for the offline cache.
  final Map<String, Object?> raw;

  /// Unique across entry types (an answer and a game may share an id space).
  String get key;

  /// How many questions this entry adds to "answered together".
  int get questionCount;

  @override
  bool operator ==(Object other) =>
      other is TimelineEntry && other.key == key && other.at == at;

  @override
  int get hashCode => Object.hash(key, at);
}

/// A daily question both partners answered and opened.
final class AnswerEntry extends TimelineEntry {
  const AnswerEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.prompt,
    required this.tone,
    required this.format,
    this.packId,
    this.activityId,
  });

  final LocalizedText prompt;
  final Tone tone;
  final AnswerFormat format;
  final String? packId;
  final String? activityId;

  @override
  String get key => 'answer:$id';

  @override
  int get questionCount => 1;
}

/// A finished game round.
final class GameEntry extends TimelineEntry {
  const GameEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.gameTypeId,
    required this.total,
    this.packId,
  });

  final String gameTypeId;
  final String? packId;

  /// Questions in the round.
  final int total;

  @override
  String get key => 'game:$id';

  @override
  int get questionCount => total;
}

/// A memory the couple saved.
final class MemoryEntry extends TimelineEntry {
  const MemoryEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.title,
    required this.category,
    required this.createdByMe,
    required this.photoCount,
    this.body,
    this.locationLabel,
    this.coverPath,
  });

  final String title;
  final String? body;
  final String? locationLabel;
  final MemoryCategory category;
  final bool createdByMe;
  final String? coverPath;
  final int photoCount;

  @override
  String get key => 'memory:$id';

  @override
  int get questionCount => 0;
}

/// A date idea the couple saved for later.
final class IdeaEntry extends TimelineEntry {
  const IdeaEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.ideaId,
    required this.title,
    required this.savedByMe,
  });

  final String ideaId;
  final LocalizedText title;
  final bool savedByMe;

  @override
  String get key => 'idea:$id';

  @override
  int get questionCount => 0;
}

/// A guide the two of you finished (every answer step revealed). [id] is
/// the guide session's activity id.
final class GuideEntry extends TimelineEntry {
  const GuideEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.guideId,
    required this.title,
    required this.total,
    this.art,
    this.category,
  });

  final String guideId;
  final LocalizedText title;

  /// An art key from the shared vocabulary, or null.
  final String? art;

  /// `conversation`, `appreciation`, `communication`, `trust`, `repair`,
  /// `ritual`.
  final String? category;

  /// Answer steps both of you answered.
  final int total;

  @override
  String get key => 'guide:$id';

  @override
  int get questionCount => total;
}

/// A question one of you wrote for the other, answered and revealed. [id]
/// is the item id.
final class AskEntry extends TimelineEntry {
  const AskEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.prompt,
    required this.format,
    required this.askedByMe,
    this.activityId,
  });

  final LocalizedText prompt;
  final AnswerFormat format;
  final String? activityId;
  final bool askedByMe;

  @override
  String get key => 'ask:$id';

  @override
  int get questionCount => 1;
}

/// A reveal one of you kept. [id] is the saved row, [at] when it was saved.
final class SavedEntry extends TimelineEntry {
  const SavedEntry({
    required super.id,
    required super.at,
    required super.day,
    required super.raw,
    required this.itemId,
    required this.kind,
    required this.prompt,
    required this.savedByMe,
    this.activityId,
  });

  final String itemId;
  final String? activityId;

  /// The activity kind of the saved item: `daily`, `game`, `guide`, `custom`.
  final String kind;
  final LocalizedText prompt;
  final bool savedByMe;

  @override
  String get key => 'saved:$id';

  /// Saving adds nothing to "answered together": the answer is counted
  /// where it was given.
  @override
  int get questionCount => 0;
}

/// Parses a page of the `timeline` RPC, dropping rows it can't read.
List<TimelineEntry> parseTimelinePage(Object? json) => [
  if (json is List)
    for (final row in json)
      if (row is Map) ?TimelineEntry.fromJson(row.cast<String, Object?>()),
];

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

String? _nonEmpty(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;
