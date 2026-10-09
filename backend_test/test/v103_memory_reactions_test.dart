import 'package:test/test.dart';
import 'support/harness.dart';

void main() {
  setUpHarness();
  test(
    'free memory reactions: shared, idempotent, removable, private and no write bypass',
    () async {
      final c = await freeCouple('MemoryReaction');
      final other = await linkedCouple('MemoryReactionOther');
      final memory = await c.a.client
          .from('memories')
          .insert({
            'couple_id': c.id,
            'title': 'Shared memory',
            'happened_on': '2025-10-10',
          })
          .select('id')
          .single();
      final id = memory['id'];
      Future<dynamic> toggle(TestUser u, String emoji, bool on) => u.rpc(
        'toggle_memory_reaction',
        {'p_memory': id, 'p_emoji': emoji, 'p_on': on},
      );
      await toggle(c.a, '❤️', true);
      await toggle(c.a, '❤️', true);
      await toggle(c.b, '❤️', true);
      final detail =
          await c.b.rpc('get_memory_discussion', {'p_memory': id}) as Map;
      expect((detail['reactions'] as List).single['count'], 2);
      expect((detail['reactions'] as List).single['mine'], true);
      await toggle(c.a, '❤️', false);
      expect((await toggle(c.b, '❤️', true) as List).single['count'], 1);
      await expectCode(toggle(other.a, '❤️', true), 'not_found');
      expect(await other.a.client.from('memory_reactions').select(), isEmpty);
      await expectCode(toggle(c.a, '<script>', true), 'invalid_request');
      await expectLater(
        c.a.client.from('memory_reactions').insert({
          'memory_id': id,
          'user_id': c.a.id,
          'emoji': '❤️',
        }),
        throwsA(anything),
      );
      await c.a.client.from('memories').delete().eq('id', id);
      expect(
        await Db.scalar(
          'select count(*) from memory_reactions where memory_id=@m::uuid',
          {'m': id},
        ),
        0,
      );
    },
  );
}
