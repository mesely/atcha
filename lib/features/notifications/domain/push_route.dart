import '../../question/data/answer_repository.dart' show isItemId;

/// Routing fields from the versioned resource/event payload.
/// Copy is rendered on the server; answer/message content never travels in data.
class PushTap {
  const PushTap({
    required this.kind,
    this.refId,
    this.nid,
    this.targetType,
    this.targetId,
  });

  factory PushTap.fromData(Map<String, Object?> data) => PushTap(
    kind: (data['kind'] as String?) ?? '',
    refId: _nonEmpty(data['ref_id']),
    nid: switch (data['nid']) {
      final String s => int.tryParse(s),
      final int n => n,
      _ => null,
    },
    targetType: _nonEmpty(data['target_type']),
    targetId: _nonEmpty(data['target_id']),
  );

  final String kind;
  final String? refId;

  /// The server's outbox row, so the open can be reported back.
  final int? nid;

  /// The destination the server named (1.0.3 routing contract): thread,
  /// memory_thread, memory, item, session, guide_session, plan,
  /// important_date, us, today or premium. Absent on older pushes.
  final String? targetType;
  final String? targetId;

  static String? _nonEmpty(Object? v) => v is String && v.isNotEmpty ? v : null;
}

/// Where a tapped notification opens. The server's target wins; older
/// pushes fall back to the kind. A target is only ever mapped through this
/// table (never a route from the payload), ids must look like ids, and the
/// opened screen re-checks access with the server: a stale or forged
/// payload shows nothing it shouldn't, and a missing resource falls back to
/// its parent section (Konuş, Anılar, Keşfet, Buluşma fikirleri).
String pushRoute(PushTap tap) {
  final target = tap.targetType;
  final targetId = tap.targetId != null && isItemId(tap.targetId!)
      ? tap.targetId
      : null;
  if (target != null) {
    final route = switch (target) {
      'thread' when targetId != null => '/discussion/$targetId',
      'memory_thread' when targetId != null => '/memories/$targetId/discussion',
      'memory' when targetId != null => '/memories/$targetId',
      'item' when targetId != null => '/answer/$targetId',
      'session' when targetId != null => '/play/session/$targetId',
      'guide_session' when targetId != null => '/guides/session/$targetId',
      'plan' when targetId != null => '/play/plans/$targetId',
      'important_date' when targetId != null => '/dates?focus=$targetId',
      'thread' || 'discuss' => '/discuss',
      'memory_thread' || 'memory' => '/memories',
      'session' || 'guide_session' => '/play',
      'plan' => '/play/ideas',
      'important_date' => '/dates',
      'weekly_report' when targetId != null => '/us/weeks/$targetId',
      'weekly_report' => '/us/week',
      'us' => '/us',
      'premium' => '/premium?source=push',
      'duel' => '/play/duel',
      'quiz' => '/play/quiz',
      'capsule' => '/us/capsule',
      'today' || 'item' => '/today',
      _ => null,
    };
    if (route != null) return route;
  }

  final ref = tap.refId;
  final id = ref != null && isItemId(ref) ? ref : null;
  return switch (tap.kind) {
    'discussion_message' when id != null => '/discussion/$id',
    'memory_message' when id != null => '/memories/$id/discussion',
    'memory_added' when id != null => '/memories/$id',
    'question_nudge' ||
    'partner_answered' ||
    'reveal_ready' ||
    'partner_reacted' ||
    'question_asked' ||
    'question_answered' when id != null => '/answer/$id',
    'guide_nudge' ||
    'guide_started' ||
    'guide_turn' ||
    'guide_results' when id != null => '/guides/session/$id',
    'game_nudge' ||
    'game_started' ||
    'game_turn' ||
    'game_results' when id != null => '/play/session/$id',
    'date_plan_reminder' when id != null => '/play/plans/$id',
    'important_date' when id != null => '/dates?focus=$id',
    'discussion_message' || 'talk_topic' || 'talk_reminder' => '/discuss',
    'memory_message' || 'memory_added' => '/memories',
    'game_nudge' || 'game_started' || 'game_turn' || 'game_results' => '/play',
    'guide_nudge' ||
    'guide_started' ||
    'guide_turn' ||
    'guide_results' => '/play',
    'date_plan_reminder' => '/play/ideas',
    'important_date' => '/dates',
    'weekly_report' when id != null => '/us/weeks/$id',
    'weekly_report' => '/us/week',
    'anniversary' || 'milestone' => '/us',
    'premium_shared' => '/premium?source=push',
    'duel_invite' => '/play/duel',
    'quiz_invite' => '/play/quiz',
    'capsule_ready' => '/us/capsule',
    _ => '/today',
  };
}
