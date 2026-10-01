// Races: simultaneous answers and simultaneous first launches.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  test('both partners answering at the same moment still reveals exactly once', () async {
    for (var round = 0; round < 3; round++) {
      final c = await linkedCouple('RaceAns$round');
      final item = (await c.a.today())['item'] as Map;
      final id = item['id'] as String;
      await Future.wait([c.a.submit(id, answerFor(item, variant: 1)), c.b.submit(id, answerFor(item, variant: 2))]);
      final st = await c.a.rpc('item_status', {'p_item': id}) as Map;
      expect(st['revealed'], true);
      expect(st['revealed_at'], isNotNull, reason: 'revealed_at must be set even when answers race');
      expect(await c.b.select('answers?item_id=eq.$id'), hasLength(2));
    }
  });

  test('parallel first launches (get_today x3) give one solo couple', () async {
    final u = await newUser('RaceLaunch');
    Future<Object> launch() async {
      try {
        return await u.today();
      } catch (e) {
        return e;
      }
    }

    final results = await Future.wait([for (var i = 0; i < 3; i++) launch()]);
    final errors = results.whereType<Object>().where((r) => r is! Map).toList();
    expect(errors, isEmpty, reason: errors.join('\n'));
    final ids = results.whereType<Map>().map((t) => t['couple']['id']).toSet();
    expect(ids, hasLength(1));
    expect(await Db.scalar('select count(*) from couple_members where user_id = @u::uuid', {'u': u.id}), 1);
  });

  test('one joiner accepting two invites at once: one wins, solo content is not split', () async {
    for (var round = 0; round < 3; round++) {
      final j = await newUser('RaceJoin$round');
      await j.today();
      final memory = (await j.client
          .from('memories')
          .insert({'couple_id': (await j.today())['couple']['id'], 'title': 'race $round', 'happened_on': '2024-01-01'})
          .select()
          .single())['id'] as String;
      final x = await newUser('RaceJoinX$round');
      final y = await newUser('RaceJoinY$round');
      final codes = [
        ((await x.rpc('create_invite')) as List).first['code'],
        ((await y.rpc('create_invite')) as List).first['code'],
      ];
      final results = await Future.wait(codes.map((code) async {
        try {
          return ((await j.rpc('accept_invite', {'p_code': code})) as List).first['couple_id'] as String;
        } catch (e) {
          return e.toString();
        }
      }));
      final won = results.where((r) => !r.contains('Exception')).toList();
      expect(won, hasLength(1), reason: results.join('\n'));
      expect(results.firstWhere((r) => r.contains('Exception')), contains('already_connected'),
          reason: 'a clean error, not a raw unique violation');
      expect(await Db.scalar('select couple_id::text from memories where id = @m::uuid', {'m': memory}), won.single);
      expect(await Db.scalar('select count(*) from couple_members where user_id = @u::uuid and left_at is null',
          {'u': j.id}), 1);
    }
  });
}
