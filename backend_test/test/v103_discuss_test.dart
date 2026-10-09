// Atcha HS 1.0.3: Konuş rows carry the newest message and an unread flag.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  test(
    'last message preview, unread until the thread is opened, own rows only',
    () async {
      final c = await linkedCouple('Disc');
      final today = await c.a.today();
      final item = today['item'] as Map;
      await c.a.submit(item['id'] as String, answerFor(item));
      await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      final activity = item['activity_id'] as String;
      await c.b.rpc('send_message', {
        'p_activity': activity,
        'p_body': 'Bunu   çok sevdim',
        'p_client_id': uuid(),
      });

      Map rowFor(List h) =>
          h.cast<Map>().firstWhere((r) => r['id'] == activity);
      var a = rowFor(await c.a.rpc('discussion_history') as List);
      expect((a['last_message'] as Map)['body'], 'Bunu   çok sevdim');
      expect((a['last_message'] as Map)['mine'], false);
      expect(a['unread'], true);
      final b = rowFor(await c.b.rpc('discussion_history') as List);
      expect(
        b['unread'],
        false,
        reason: 'your own message is not unread for you',
      );
      expect((b['last_message'] as Map)['mine'], true);

      await c.a.rpc('mark_discussion_read', {'p_activity': activity});
      a = rowFor(await c.a.rpc('discussion_history') as List);
      expect(a['unread'], false);

      final other = await linkedCouple('DiscO');
      await expectCode(
        other.a.rpc('mark_discussion_read', {'p_activity': activity}),
        'not_found',
      );
      expect(
        await other.a.select('discussion_reads?select=activity_id'),
        isEmpty,
      );
    },
  );
}
