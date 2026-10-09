import 'dart:async';

import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();
  test(
    'a real partner answer delivers an authorized Today pulse over Realtime',
    () async {
      final c = await linkedCouple('LivePulse');
      final ready = Completer<void>();
      final events = StreamController<Map<String, dynamic>>();
      final channel = c.a.client
          .channel('candidate-proof:${c.id}')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'couple_pulse',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'couple_id',
              value: c.id,
            ),
            callback: (event) => events.add(event.newRecord),
          )
          .subscribe((status, _) {
            if (status == RealtimeSubscribeStatus.subscribed &&
                !ready.isCompleted)
              ready.complete();
            if (status == RealtimeSubscribeStatus.channelError &&
                !ready.isCompleted)
              ready.completeError(
                StateError('Local Realtime subscription failed'),
              );
          });
      addTearDown(() async {
        await c.a.client.removeChannel(channel);
        await events.close();
      });
      await ready.future.timeout(const Duration(seconds: 20));
      final today = await c.b.today();
      final before =
          await Db.scalar(
                "select coalesce((select version from couple_pulse where couple_id=@c and topic='today'),0)",
                {'c': c.id},
              )
              as int;
      final delivered = events.stream.firstWhere(
        (e) =>
            e['topic'] == 'today' &&
            (e['version'] as int) > before &&
            e['actor_id'] == c.b.id,
      );
      await c.b.submit(
        today['item']['id'] as String,
        answerFor(today['item'] as Map),
      );
      final event = await delivered.timeout(const Duration(seconds: 20));
      expect(event['couple_id'], c.id);
      expect(
        event.keys,
        isNot(contains('value')),
        reason: 'opaque pulse contains no answer text',
      );
    },
  );
}
