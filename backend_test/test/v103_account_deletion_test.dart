// Atcha HS 1.0.3: deleting an account still works after a couple used every
// new surface (plans, pulse, memory reactions, preferences, legal, reports).
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  test('delete_my_account succeeds for a couple with a saved date plan and 1.0.3 data', () async {
    final c = await linkedCouple('DeleteAfterPlan');
    final idea = await Db.scalar(
      'select id from date_ideas where is_active and not is_premium order by sort_order limit 1',
    ) as String;
    await c.a.rpc('save_date_plan', {'p_idea': idea, 'p_venue': 'Ev', 'p_when': 'this_weekend'});
    final memory = await c.a.client.from('memories').insert({
      'couple_id': c.id, 'title': 'Delete check', 'happened_on': '2025-10-10',
    }).select('id').single();
    await c.b.rpc('toggle_memory_reaction', {'p_memory': memory['id'], 'p_emoji': '❤️', 'p_on': true});
    await c.a.rpc('save_relationship_preferences', {'p_stage': 'building', 'p_interests': ['takdir_minnet']});
    await c.a.rpc('accept_legal', {'p_adult': true, 'p_terms_version': '2026-10-09', 'p_privacy_version': '2026-10-09'});
    await c.b.rpc('submit_safety_report', {
      'p_kind': 'memory', 'p_target': memory['id'], 'p_reason': 'other', 'p_detail': 'test',
    });

    // 1.0.3 final surfaces: inbox state, message reactions, journeys.
    final today = await c.a.today();
    final item = today['item'] as Map;
    await c.a.submit(item['id'] as String, answerFor(item));
    await c.b.submit(item['id'] as String, answerFor(item));
    final msg = await c.a.rpc('send_rich_message', {
      'p_activity': item['activity_id'], 'p_memory': null, 'p_body': 'Not', 'p_client_id': uuid(),
    }) as Map;
    await c.b.rpc('toggle_message_reaction', {'p_message': msg['id'], 'p_emoji': '❤️', 'p_on': true});
    await c.b.rpc('mark_inbox_seen');
    await c.a.rpc('start_journey', {'p_journey': 'j_takdir'});

    await c.a.rpc('delete_my_account');
    expect(await Db.scalar('select count(*) from couple_journeys where couple_id = @c::uuid', {'c': c.id}), 0);
    expect(await Db.scalar('select count(*) from message_reactions where message_id = @m::uuid', {'m': msg['id']}), 0);
    expect(await Db.scalar('select count(*) from couples where id = @c::uuid', {'c': c.id}), 0);
    expect(await Db.scalar('select count(*) from saved_date_ideas where couple_id = @c::uuid', {'c': c.id}), 0);
    expect(await Db.scalar('select count(*) from memories where couple_id = @c::uuid', {'c': c.id}), 0);
    expect(await Db.scalar('select count(*) from couple_pulse where couple_id = @c::uuid', {'c': c.id}), 0);
    expect(await Db.scalar('select count(*) from auth.users where id = @u::uuid', {'u': c.a.id}), 0);
    // The partner can delete their own account afterwards as well.
    await c.b.rpc('delete_my_account');
    expect(await Db.scalar('select count(*) from auth.users where id = @u::uuid', {'u': c.b.id}), 0);
    expect(await Db.scalar('select count(*) from inbox_state where user_id = @u::uuid', {'u': c.b.id}), 0);
  });
}
