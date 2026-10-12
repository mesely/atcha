import 'package:flutter/foundation.dart';

import '../../us/domain/timeline_entry.dart';

export '../../us/domain/timeline_entry.dart' show MemoryCategory;

/// Limits the server enforces (`memories` checks, `check_memory_media`).
abstract final class MemoryRules {
  static const titleMax = 80;
  static const bodyMax = 2000;
  static const locationMax = 80;
  static const photosPerMemory = 10;
  static final earliest = DateTime(1940);
}

/// A photo of a memory. [storagePath] names an object in the private
/// `couple-media` bucket; it is shown through a short-lived signed URL.
@immutable
class MemoryPhoto {
  const MemoryPhoto({
    required this.id,
    required this.storagePath,
    this.width,
    this.height,
    this.position = 0,
  });

  factory MemoryPhoto.fromJson(Map<String, Object?> json) => MemoryPhoto(
    id: json['id']! as String,
    storagePath: json['storage_path']! as String,
    width: (json['width'] as num?)?.toInt(),
    height: (json['height'] as num?)?.toInt(),
    position: (json['position'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String storagePath;
  final int? width;
  final int? height;
  final int position;

  /// Width / height, or square when unknown.
  double get aspectRatio =>
      width != null && height != null && height! > 0 ? width! / height! : 1;
}

/// A memory as the detail screen shows it.
@immutable
class Memory {
  const Memory({
    required this.id,
    required this.title,
    required this.happenedOn,
    required this.category,
    required this.photos,
    this.body,
    this.locationLabel,
    this.createdBy,
    this.editedBy,
  });

  factory Memory.fromJson(Map<String, Object?> json) => Memory(
    id: json['id']! as String,
    title: (json['title'] as String?) ?? '',
    body: _nonEmpty(json['body']),
    happenedOn:
        DateTime.tryParse((json['happened_on'] as String?) ?? '') ??
        DateTime(1970),
    locationLabel: _nonEmpty(json['location_label']),
    category: MemoryCategory.parse(json['category']),
    createdBy: json['created_by'] as String?,
    editedBy: json['edited_by'] as String?,
    photos: [
      for (final p in (json['memory_media'] as List?) ?? const [])
        MemoryPhoto.fromJson((p as Map).cast<String, Object?>()),
    ]..sort((a, b) => a.position.compareTo(b.position)),
  );

  final String id;
  final String title;
  final String? body;
  final DateTime happenedOn;
  final String? locationLabel;
  final MemoryCategory category;
  final String? createdBy;

  /// The partner who last changed it, when that is not [createdBy] (the
  /// creator stays the creator).
  final String? editedBy;
  final List<MemoryPhoto> photos;

  MemoryDraft toDraft() => MemoryDraft(
    title: title,
    body: body ?? '',
    happenedOn: happenedOn,
    locationLabel: locationLabel ?? '',
    category: category,
  );
}

/// What the editor holds: text fields untrimmed, exactly as typed.
@immutable
class MemoryDraft {
  const MemoryDraft({
    required this.title,
    required this.happenedOn,
    this.body = '',
    this.locationLabel = '',
    this.category = MemoryCategory.moment,
  });

  final String title;
  final String body;
  final DateTime happenedOn;
  final String locationLabel;
  final MemoryCategory category;

  /// Title present and every field within the server's limits.
  bool get isValid {
    final t = title.trim();
    return t.isNotEmpty &&
        t.length <= MemoryRules.titleMax &&
        body.trim().length <= MemoryRules.bodyMax &&
        locationLabel.trim().length <= MemoryRules.locationMax &&
        !happenedOn.isBefore(MemoryRules.earliest);
  }

  /// The row as `memories` takes it (trimmed; blanks become null).
  Map<String, Object?> toRow() => {
    'title': title.trim(),
    'body': body.trim().isEmpty ? null : body.trim(),
    'happened_on': _isoDate(happenedOn),
    'location_label': locationLabel.trim().isEmpty
        ? null
        : locationLabel.trim(),
    'category': category.name,
  };

  MemoryDraft copyWith({
    String? title,
    String? body,
    DateTime? happenedOn,
    String? locationLabel,
    MemoryCategory? category,
  }) => MemoryDraft(
    title: title ?? this.title,
    body: body ?? this.body,
    happenedOn: happenedOn ?? this.happenedOn,
    locationLabel: locationLabel ?? this.locationLabel,
    category: category ?? this.category,
  );

  @override
  bool operator ==(Object other) =>
      other is MemoryDraft &&
      other.title == title &&
      other.body == body &&
      other.happenedOn == happenedOn &&
      other.locationLabel == locationLabel &&
      other.category == category;

  @override
  int get hashCode =>
      Object.hash(title, body, happenedOn, locationLabel, category);
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String? _nonEmpty(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;
