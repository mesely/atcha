import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:flutter_test/flutter_test.dart';

/// The 1.0.3 routing contract: every notification opens its exact resource
/// or, when that cannot be named, its parent section — never everything on
/// Today or Konuş.
void main() {
  const id = '6f1c7d1e-0000-4000-8000-000000000001';
  String route(String kind, String? type, [String? target = id]) => pushRoute(
    PushTap.fromData({
      'kind': kind,
      'ref_id': id,
      'target_type': ?type,
      'target_id': ?target,
    }),
  );

  test('every event opens its exact destination', () {
    expect(route('discussion_message', 'thread'), '/discussion/$id');
    expect(route('partner_answered', 'item'), '/answer/$id');
    expect(route('reveal_ready', 'item'), '/answer/$id');
    expect(route('game_started', 'session'), '/play/session/$id');
    expect(
      route('game_turn', 'session'),
      '/play/session/$id',
      reason: 'quiz waiting',
    );
    expect(
      route('game_results', 'session'),
      '/play/session/$id',
      reason: 'result',
    );
    expect(route('guide_turn', 'guide_session'), '/guides/session/$id');
    expect(route('memory_added', 'memory'), '/memories/$id');
    expect(
      route('memory_message', 'memory_thread'),
      '/memories/$id/discussion',
    );
    expect(route('date_plan_reminder', 'plan'), '/play/plans/$id');
    expect(route('important_date', 'important_date'), '/dates?focus=$id');
    expect(route('anniversary', 'us', null), '/us');
  });

  test(
    "a reaction on a round opens the round's conversation, not a lone item",
    () {
      // The server resolves partner_reacted on a game/guide to its thread.
      expect(route('partner_reacted', 'thread'), '/discussion/$id');
      expect(route('partner_reacted', 'item'), '/answer/$id');
    },
  );

  test('missing or malformed ids fall back to the parent section', () {
    expect(route('discussion_message', 'thread', 'not-an-id'), '/discuss');
    expect(route('memory_added', 'memory', 'x'), '/memories');
    expect(route('game_turn', 'session', ''), '/play');
    expect(route('date_plan_reminder', 'plan', '../x'), '/play/ideas');
    expect(route('important_date', 'important_date', 'x'), '/dates');
  });

  test(
    'an unknown target never becomes a route; older pushes use the kind',
    () {
      expect(route('discussion_message', '/settings/../x'), '/discussion/$id');
      expect(route('game_results', null, null), '/play/session/$id');
      expect(route('date_plan_reminder', null, null), '/play/plans/$id');
      expect(route('something_new', null, null), '/today');
    },
  );
}
