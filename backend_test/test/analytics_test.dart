// First-party analytics must never store content or identifiers beyond the
// whitelist (sensitive logs / analytics leakage).
import 'package:test/test.dart';

import 'support/harness.dart';

Future<Map> _lastProps(TestUser u, String name) async {
  final r = await Db.sql(
      'select props from analytics_events where user_id = @u::uuid and name = @n order by id desc limit 1',
      {'u': u.id, 'n': name});
  return r.first[0] as Map;
}

void main() {
  setUpHarness();

  test('track keeps whitelisted scalar keys and strips everything else', () async {
    final u = await newUser('Track');
    await u.today();
    await u.rpc('track', {
      'p_name': 'activity_answered',
      'p_props': {
        'format': 'text',
        'pack_id': 't_daily',
        'count': 3,
        'answer': 'benim gizli cevabım',
        'text': 'gizli',
        'email': u.email,
        'partner_name': 'Hilal',
        'note': 'x',
        'source': {'nested': 'object'},
        'step': 'y' * 100,
        'platform': ['ios'],
      },
    });
    final props = await _lastProps(u, 'activity_answered');
    expect(props, {'format': 'text', 'pack_id': 't_daily', 'count': 3});
    final couple = await Db.scalar(
        'select couple_id::text from analytics_events where user_id = @u::uuid order by id desc limit 1', {'u': u.id});
    expect(couple, isNotNull);
  });

  test('unknown event names are dropped silently', () async {
    final u = await newUser('TrackUnknown');
    await u.rpc('track', {'p_name': 'answer_text_was: secret', 'p_props': {}});
    expect(await Db.scalar('select count(*) from analytics_events where user_id = @u::uuid', {'u': u.id}), 0);
  });

  test('track is capped at 300 events per user per hour; the excess is dropped silently (O-5)', () async {
    final u = await newUser('TrackCap');
    final other = await newUser('TrackCapOther');
    Future<int> recent(TestUser x) async => await Db.scalar(
        "select count(*) from analytics_events where user_id = @u::uuid and created_at > now() - interval '1 hour'",
        {'u': x.id}) as int;
    // Older events do not count toward the window.
    await Db.sql("insert into analytics_events (user_id, name, created_at) "
        "select @u::uuid, 'game_started', now() - interval '61 minutes' from generate_series(1, 400)", {'u': u.id});
    await Db.sql("insert into analytics_events (user_id, name) "
        "select @u::uuid, 'game_started' from generate_series(1, 298)", {'u': u.id});
    await u.rpc('track', {'p_name': 'premium_viewed', 'p_props': {'source': 'cap'}});
    await u.rpc('track', {'p_name': 'premium_viewed', 'p_props': {'source': 'cap'}});
    expect(await recent(u), 300, reason: 'up to the cap is recorded');
    for (var i = 0; i < 5; i++) {
      await u.rpc('track', {'p_name': 'premium_viewed', 'p_props': {'source': 'over'}}); // no error
    }
    expect(await recent(u), 300, reason: 'beyond the cap is dropped');
    await other.rpc('track', {'p_name': 'premium_viewed'});
    expect(await recent(other), 1, reason: 'the cap is per user');
  });

  test('clients cannot read analytics, even their own', () async {
    final u = await newUser('TrackRead');
    await u.rpc('track', {'p_name': 'premium_viewed', 'p_props': {'source': 'paywall'}});
    expectNoData(await u.rest('GET', 'analytics_events'));
    expectRefused(await u.rest('POST', 'analytics_events', body: {'user_id': u.id, 'name': 'premium_viewed'}));
  });

  test('notification outbox stores kind + ids only (no content)', () async {
    final c = await linkedCouple('Outbox');
    final item = (await c.a.today())['item'] as Map;
    final secret = 'OUTBOX-SECRET-$runId';
    await c.a.submit(item['id'] as String, answerFor(item, text: secret));
    final rows = await Db.sql('select to_jsonb(o)::text from notification_outbox o where user_id = @u::uuid',
        {'u': c.b.id});
    expect(rows, isNotEmpty);
    for (final r in rows) {
      expect(r[0], isNot(contains(secret)));
    }
    expect(rows.map((r) => r[0]).join(), contains('partner_answered'));
  });
}
