// Couple-level measurement (20261009000600_measurement.sql).
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<int> events(String couple, String name) async =>
      (await Db.scalar('select count(*) from analytics_events where couple_id = @c::uuid and name = @n',
              {'c': couple, 'n': name}) as num)
          .toInt();

  test('pairing writes one pair_completed for the couple', () async {
    final c = await linkedCouple('MeasurePair');
    expect(await events(c.id, 'pair_completed'), 1);
  });

  test('a first answer before the partner joins is the starter answer, once', () async {
    final u = await newUser('MeasureStarter');
    final item = (await u.today())['item'] as Map;
    await u.submit(item['id'] as String, answerFor(item));
    expect(
      await Db.scalar(
          "select count(*) from analytics_events where user_id = @u::uuid and name = 'starter_answer_submitted'",
          {'u': u.id}),
      1,
    );
  });

  test('both answering an item is a joint reveal; the first one is marked once', () async {
    final c = await linkedCouple('MeasureReveal');
    final item = (await c.a.today())['item'] as Map;
    await c.a.submit(item['id'] as String, answerFor(item));
    expect(await events(c.id, 'joint_reveal'), 0, reason: 'one side is not a reveal');
    await c.b.submit(item['id'] as String, answerFor(item));
    expect(await events(c.id, 'joint_reveal'), 1);
    expect(await events(c.id, 'first_joint_reveal'), 1);

    final rounds = await c.a.rpc('get_today_rounds', {'p_timezone': tz}) as Map;
    final s = await c.a.rpc('get_session', {'p_activity': (rounds['quiz'] as Map)['activity_id']}) as Map;
    final first = (s['items'] as List).first as Map;
    await c.a.submit(first['id'] as String, answerFor(first));
    await c.b.submit(first['id'] as String, answerFor(first));
    expect(await events(c.id, 'joint_reveal'), 2);
    expect(await events(c.id, 'first_joint_reveal'), 1);
    final category = await Db.scalar(
        "select props->>'category' from analytics_events where couple_id = @c::uuid and name = 'joint_reveal' order by id desc limit 1",
        {'c': c.id});
    expect(category, 'quiz');
  });

  test('track keeps catalog ids and buckets, drops anything that could be content', () async {
    final c = await linkedCouple('MeasureTrack');
    await c.a.rpc('track', {
      'p_name': 'question_skipped',
      'p_props': {'question_id': 'd_001', 'text': 'özel bir cevap', 'answer': 'x', 'length_bucket': '1-20'},
    });
    final props = await Db.scalar(
        "select props from analytics_events where user_id = @u::uuid and name = 'question_skipped'", {'u': c.a.id});
    expect(props, {'question_id': 'd_001', 'length_bucket': '1-20'});
    await c.a.rpc('track', {'p_name': 'not_an_event', 'p_props': {}});
    expect(
      await Db.scalar("select count(*) from analytics_events where user_id = @u::uuid and name = 'not_an_event'",
          {'u': c.a.id}),
      0,
    );
  });

  test('both partners get the same experiment arm, and it sticks', () async {
    final c = await linkedCouple('MeasureArm');
    final arms = ['control', 'question_invite'];
    final a = await c.a.rpc('experiment_arm', {'p_experiment': 'invite_copy', 'p_arms': arms});
    final b = await c.b.rpc('experiment_arm', {'p_experiment': 'invite_copy', 'p_arms': arms});
    expect(arms, contains(a));
    expect(b, a);
    expect(await c.a.rpc('experiment_arm', {'p_experiment': 'invite_copy', 'p_arms': arms.reversed.toList()}), a);
  });

  test('the dashboard schema is closed to app users', () async {
    expect(await Db.scalar("select has_schema_privilege('authenticated', 'analytics', 'USAGE')"), isFalse);
    expect(await Db.scalar("select has_schema_privilege('anon', 'analytics', 'USAGE')"), isFalse);
    final f = await Db.sql('select accounts, pairs, activated_pairs from analytics.funnel');
    expect(f.single.length, 3);
  });
}
