import 'package:test/test.dart';
import 'support/harness.dart';

void main() {
  setUpHarness();
  Future<String> start(Couple c, String game) async =>
      await c.b.rpc('start_game', {
            'p_game_type': game,
            'p_pack': null,
            'p_client_id': uuid(),
          })
          as String;
  Future<Map> session(TestUser u, String id) async =>
      await u.rpc('get_session', {'p_activity': id}) as Map;
  Future<List<Map>> list(TestUser u) async =>
      (await u.rpc('list_sessions') as List).cast<Map>();
  Future<int> pushes(Couple c, String id) async =>
      await Db.scalar(
            'select count(*) from notification_outbox where couple_id=@c and ref_id=@a::uuid',
            {'c': c.id, 'a': id},
          )
          as int;
  test(
    'quiz and game opening is silent; first answer activates; more answers do not spam',
    () async {
      final c = await linkedCouple('Actual');
      for (final game in ['predict', 'this_or_that']) {
        final id = await start(c, game);
        final before = await session(c.b, id);
        await session(c.a, id);
        expect((await list(c.a)).where((r) => r['id'] == id), isEmpty);
        expect(await pushes(c, id), 0);
        final items = (before['items'] as List).cast<Map>();
        await c.b.submit(items.first['id'] as String, answerFor(items.first));
        var row = (await list(c.a)).firstWhere((r) => r['id'] == id);
        expect(row['latest_partner_action_at'], isNotNull);
        expect(await pushes(c, id), 1);
        final at = row['latest_partner_action_at'];
        await session(c.a, id);
        await session(c.b, id);
        row = (await list(c.a)).firstWhere((r) => r['id'] == id);
        expect(row['latest_partner_action_at'], at);
        if (items.length > 2) {
          await c.b.submit(items[1]['id'] as String, answerFor(items[1]));
          expect(await pushes(c, id), 1);
        }
        // The partner joining is not a second activation for B, who started.
        await c.a.submit(items.first['id'] as String, answerFor(items.first));
        expect(
          await Db.scalar(
            "select count(*) from notification_outbox where couple_id=@c and ref_id=@a::uuid and kind like '%_started'",
            {'c': c.id, 'a': id},
          ),
          1,
        );
      }
    },
  );
  test(
    'partner answer recency wins over creation; opening does not reorder',
    () async {
      final c = await linkedCouple('Order');
      final older = await start(c, 'predict');
      final newer = await start(c, 'this_or_that');
      for (final id in [older, newer]) {
        final items = ((await session(c.b, id))['items'] as List).cast<Map>();
        await c.b.submit(items.first['id'] as String, answerFor(items.first));
      }
      await Db.sql(
        "update answers set updated_at=now()-interval '2 hours' where item_id in(select id from activity_items where activity_id=@a::uuid)",
        {'a': newer},
      );
      expect((await list(c.a)).first['id'], older);
      await session(c.b, newer);
      expect((await list(c.a)).first['id'], older);
    },
  );
  test(
    'nudge eligibility, authoritative cooldown, dedupe, exact targets and foreign membership',
    () async {
      final c = await linkedCouple('Nudge');
      final id = await start(c, 'predict');
      await expectCode(
        c.b.rpc('nudge_activity', {'p_activity': id}),
        'nudge_not_eligible',
      );
      final first = ((await session(c.b, id))['items'] as List).first as Map;
      await c.b.submit(first['id'] as String, answerFor(first));
      final outcomes = await Future.wait([
        for (var i = 0; i < 3; i++)
          c.b.rpc('nudge_activity', {'p_activity': id}),
      ]);
      expect(outcomes.where((r) => (r as Map)['sent'] == true).length, 1);
      expect(
        await Db.scalar(
          "select count(*) from notification_outbox where ref_id=@a::uuid and kind='game_nudge'",
          {'a': id},
        ),
        1,
      );
      final target = (await Db.sql(
        "select * from notification_target('game_nudge',@a::uuid)",
        {'a': id},
      )).first.toColumnMap();
      expect(target['target_type'], 'session');
      expect(target['target_id'], id);
      expect(target['group_key'], 'act:$id');
      final other = await linkedCouple('Foreign');
      await expectCode(
        other.a.rpc('nudge_activity', {'p_activity': id}),
        'not_found',
      );
      final read = await c.a.rest('GET', 'activity_nudges?select=activity_id');
      expect(read.status, 403);
    },
  );
  test(
    'daily question push carries exact item and structured event identity',
    () async {
      final c = await linkedCouple('Exact');
      final today = await c.a.today();
      final item = today['item'] as Map;
      await c.b.submit(item['id'] as String, answerFor(item));
      final rows = await Db.sql(
        'select * from claim_notifications(500) where user_id=@u',
        {'u': c.a.id},
      );
      final row = rows
          .map((r) => r.toColumnMap())
          .firstWhere((r) => r['kind'] == 'partner_answered');
      expect(row['target_type'], 'item');
      expect(row['target_id'], item['id']);
      expect(row['activity_id'], item['activity_id']);
      expect(row['couple_id'], c.id);
      expect(row['event_at'], isNotNull);
      expect(row['question_id'], isNotNull);
    },
  );
  test(
    'own completion and both complete produce useful state transitions, with no intermediate spam',
    () async {
      final c = await linkedCouple('Finish');
      final id = await start(c, 'predict');
      final items = ((await session(c.b, id))['items'] as List).cast<Map>();
      for (final item in items) {
        await c.b.submit(item['id'] as String, answerFor(item));
      }
      expect(
        await pushes(c, id),
        2,
        reason: 'first answer and own-side completion only',
      );
      var rows = await list(c.a);
      expect(rows.firstWhere((r) => r['id'] == id)['completed_at'], isNull);
      for (final item in items) {
        await c.a.submit(item['id'] as String, answerFor(item, variant: 1));
      }
      expect((await session(c.a, id))['completed_at'], isNotNull);
      await expectCode(
        c.b.rpc('nudge_activity', {'p_activity': id}),
        'nudge_not_eligible',
      );
      expect(
        await Db.scalar(
          "select count(*) from notification_outbox where ref_id=@a::uuid and kind='game_results'",
          {'a': id},
        ),
        1,
      );
    },
  );
  test(
    'concurrent first answers activate once; different items retain both answers',
    () async {
      final c = await linkedCouple('Concurrent');
      final id = await start(c, 'predict');
      final items = ((await session(c.b, id))['items'] as List).cast<Map>();
      await Future.wait([
        for (final item in items.take(2))
          c.b.submit(item['id'] as String, answerFor(item)),
      ]);
      expect(await pushes(c, id), 1);
      expect(
        (await list(c.a)).firstWhere((r) => r['id'] == id)['partner_answered'],
        2,
      );
    },
  );
  test('Konuş ranks partner answers above later own edits', () async {
    final c = await linkedCouple('PartnerTime');
    final old = await start(c, 'predict');
    final newer = await start(c, 'this_or_that');
    final rounds = <String, List<Map>>{};
    for (final id in [old, newer]) {
      final items = ((await session(c.a, id))['items'] as List).cast<Map>();
      rounds[id] = items;
      for (final item in items) {
        await c.a.submit(item['id'] as String, answerFor(item));
      }
      await c.b.submit(items.first['id'] as String, answerFor(items.first));
    }
    await Db.sql(
      "update answers set updated_at=now()-interval '2 hours' where user_id=@u and item_id in(select id from activity_items where activity_id=@a::uuid)",
      {'u': c.b.id, 'a': old},
    );
    final last = rounds[old]!.last;
    await c.a.submit(last['id'] as String, answerFor(last, variant: 1));
    final history = (await c.a.rpc('discussion_history') as List).cast<Map>();
    expect(history.first['id'], newer);
    expect(history.first['latest_partner_action_at'], isNotNull);
    await c.a.rpc('send_message', {
      'p_activity': old,
      'p_body': 'Kendi mesajım',
      'p_client_id': uuid(),
    });
    expect((await c.a.rpc('discussion_history') as List).first['id'], newer);
  });
}
