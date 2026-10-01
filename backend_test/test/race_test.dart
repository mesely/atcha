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
}
