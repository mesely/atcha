import '../../question/data/answer_repository.dart' show isItemId;

/// A tapped notification's data payload (`{kind, ref_id, nid}`), nothing
/// else: copy is rendered on the server and content never travels in a push.
class PushTap {
  const PushTap({required this.kind, this.refId, this.nid});

  factory PushTap.fromData(Map<String, Object?> data) => PushTap(
    kind: (data['kind'] as String?) ?? '',
    refId: switch (data['ref_id']) {
      final String s when s.isNotEmpty => s,
      _ => null,
    },
    nid: switch (data['nid']) {
      final String s => int.tryParse(s),
      final int n => n,
      _ => null,
    },
  );

  final String kind;
  final String? refId;

  /// The server's outbox row, so the open can be reported back.
  final int? nid;
}

/// Where a tapped notification opens. Unknown kinds and malformed ids land
/// on Today; the opened screen re-checks access with the server, so a
/// stale or forged payload can show nothing it shouldn't.
String pushRoute(PushTap tap) {
  final ref = tap.refId;
  final id = ref != null && isItemId(ref) ? ref : null;
  return switch (tap.kind) {
    'discussion_message' when id != null => '/discussion/$id',
    'memory_message' when id != null => '/memories/$id/discussion',
    'memory_added' when id != null => '/memories/$id',
    'partner_answered' ||
    'reveal_ready' ||
    'partner_reacted' ||
    'question_asked' ||
    'question_answered' when id != null => '/answer/$id',
    'guide_started' ||
    'guide_turn' ||
    'guide_results' when id != null => '/guides/session/$id',
    'game_started' ||
    'game_turn' ||
    'game_results' when id != null => '/play/session/$id',
    'game_started' || 'game_turn' || 'game_results' => '/play',
    'anniversary' || 'milestone' => '/us',
    'premium_shared' => '/premium?source=push',
    _ => '/today',
  };
}
