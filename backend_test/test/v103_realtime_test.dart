import 'dart:async';

import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();
  for (final topic in [
    'today',
    'sessions',
    'plans',
    'access',
    'memories',
    'threads',
    'inbox',
  ]) {
    test(
      '$topic: real partner mutation delivers an authorized opaque Realtime pulse',
      () async {
        final c = await linkedCouple('Live$topic');
        final today = await c.b.today();
        final item = today['item'] as Map;
        Map<String, dynamic>? memory;
        if (topic == 'threads') {
          memory = await c.b.client
              .from('memories')
              .insert({
                'couple_id': c.id,
                'title': 'Live fixture',
                'happened_on': '2026-10-10',
              })
              .select()
              .single();
        }
        await c.a.client.realtime.setAuth(c.a.accessToken);
        final ready = Completer<void>();
        final events = StreamController<Map<String, dynamic>>();
        final channel = c.a.client
            .channel('proof:$topic:${c.id}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'couple_pulse',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'couple_id',
                value: c.id,
              ),
              callback: (e) => events.add(e.newRecord),
            )
            .subscribe((status, error) {
              if (status == RealtimeSubscribeStatus.subscribed &&
                  !ready.isCompleted)
                ready.complete();
              if (status == RealtimeSubscribeStatus.channelError &&
                  !ready.isCompleted)
                ready.completeError(
                  StateError('Realtime channel failed: $error'),
                );
            });
        addTearDown(() async {
          await c.a.client.removeChannel(channel);
          await events.close();
        });
        await ready.future.timeout(const Duration(seconds: 20));
        // Channel acknowledgement precedes the database WAL registration.
        final filter = {'f': '%${c.id}%'};
        for (var n = 0; n < 50; n++) {
          if (await Db.scalar(
                'select count(*) from realtime.subscription where filters::text like @f',
                filter,
              ) !=
              0)
            break;
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        expect(
          await Db.scalar(
            'select count(*) from realtime.subscription where filters::text like @f',
            filter,
          ),
          greaterThan(0),
        );
        final before =
            await Db.scalar(
                  "select coalesce((select version from couple_pulse where couple_id=@c::uuid and topic=@t),0)",
                  {'c': c.id, 't': topic},
                )
                as int;
        final delivered = events.stream.firstWhere(
          (e) => e['topic'] == topic && (e['version'] as int) > before,
        );
        switch (topic) {
          case 'today':
          case 'inbox':
            await c.b.submit(item['id'] as String, answerFor(item));
          case 'sessions':
            final id = await c.b.rpc('start_game', {
              'p_game_type': 'this_or_that',
              'p_client_id': uuid(),
            });
            final round =
                await c.b.rpc('get_session', {'p_activity': id}) as Map;
            final first = (round['items'] as List).first as Map;
            await c.b.submit(first['id'] as String, answerFor(first));
          case 'plans':
            await c.b.rpc('save_date_plan', {
              'p_idea': 'di_evde_sinema',
              'p_venue': 'Ev',
              'p_when': 'this_weekend',
            });
          case 'access':
            await Db.sql(
              'update couples set preview_expires_at=now() where id=@c::uuid',
              {'c': c.id},
            );
          case 'memories':
            await c.b.client.from('memories').insert({
              'couple_id': c.id,
              'title': 'Live fixture',
              'happened_on': '2026-10-10',
            });
          case 'threads':
            await c.b.rpc('send_memory_message', {
              'p_memory': memory!['id'],
              'p_body': 'PRIVATE fixture',
              'p_client_id': uuid(),
            });
        }
        final event = await delivered.timeout(const Duration(seconds: 20));
        expect(event['couple_id'], c.id);
        if (topic != 'access') expect(event['actor_id'], c.b.id);
        expect(event.keys, isNot(anyOf(contains('value'), contains('body'))));
      },
    );
  }
}
