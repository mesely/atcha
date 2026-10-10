import 'package:flutter/foundation.dart';

import '../../notifications/domain/push_route.dart';

/// Which part of the inbox an event belongs to (`inbox_section`).
enum InboxSection {
  messages,
  activity,
  dates;

  static InboxSection parse(Object? v) => switch (v) {
    'messages' => messages,
    'dates' => dates,
    _ => activity,
  };
}

/// One collapsed inbox row (`my_inbox`): the newest event of a conversation
/// or an activity, with how many it stands for.
@immutable
class InboxEntry {
  const InboxEntry({
    required this.id,
    required this.kind,
    required this.section,
    required this.createdAt,
    this.targetType,
    this.targetId,
    this.actorName,
    this.count = 1,
    this.unread = false,
    this.available = true,
  });

  factory InboxEntry.fromJson(Map<String, Object?> json) => InboxEntry(
    id: (json['id']! as num).toInt(),
    kind: json['kind']! as String,
    section: InboxSection.parse(json['section']),
    createdAt: DateTime.parse(json['created_at']! as String).toLocal(),
    targetType: json['target_type'] as String?,
    targetId: json['target_id'] as String?,
    actorName: json['actor_name'] as String?,
    count: (json['count'] as num?)?.toInt() ?? 1,
    unread: json['unread'] == true,
    available: json['available'] != false,
  );

  final int id;
  final String kind;
  final InboxSection section;
  final DateTime createdAt;
  final String? targetType;
  final String? targetId;
  final String? actorName;
  final int count;
  final bool unread;

  /// False when the exact destination no longer exists: the tap opens its
  /// parent section instead.
  final bool available;

  /// The same exact-target table as a tapped push (never parsed from text).
  String get route => pushRoute(
    PushTap(
      kind: kind,
      targetType: targetType,
      targetId: available ? targetId : null,
    ),
  );
}
