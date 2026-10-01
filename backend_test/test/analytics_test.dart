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
