import 'package:test/test.dart';
import 'support/harness.dart';

void main() {
  setUpHarness();
  Future<String> memory(Couple c) async =>
      (await c.a.client
              .from('memories')
              .insert({
                'couple_id': c.id,
                'title': 'Shared day',
                'happened_on': '2026-10-01',
              })
              .select('id')
              .single())['id']
          as String;
  Future<Map> send(TestUser u, String m, String body, {String? client}) async =>
      await u.rpc('send_memory_message', {
            'p_memory': m,
            'p_body': body,
            'p_client_id': client ?? uuid(),
          })
          as Map;
  test(
    'both partners converse on memory; outsider and former partner cannot read or retry',
    () async {
      final c = await linkedCouple('MemoryTalk');
      final m = await memory(c);
      final outsider = await newUser('Outsider');
      final a = await send(c.a, m, 'First');
      await send(c.b, m, 'Second');
      final d = await c.b.rpc('get_memory_discussion', {'p_memory': m}) as Map;
      expect((d['messages'] as List).map((x) => x['body']), [
        'First',
        'Second',
      ]);
      expect(
        await outsider.select('discussion_messages?memory_id=eq.$m'),
        isEmpty,
      );
      await expectLater(send(outsider, m, 'No'), throwsA(anything));
      await c.a.rpc('leave_couple');
      await expectLater(
        send(c.a, m, 'First', client: a['client_id'] as String),
        throwsA(anything),
      );
      await expectLater(
        c.b.rpc('get_memory_discussion', {'p_memory': m}),
        throwsA(anything),
      );
    },
  );
  test('simultaneous retries store one message and one partner event', () async {
    final c = await linkedCouple('RetryTalk');
    final m = await memory(c);
    final client = uuid();
    final r = await Future.wait([
      send(c.a, m, 'Private', client: client),
      send(c.a, m, 'Private', client: client),
    ]);
    expect(r[0]['id'], r[1]['id']);
    expect(
      await Db.scalar(
        'select count(*) from discussion_messages where client_id=@c::uuid',
        {'c': client},
      ),
      1,
    );
    expect(
      await Db.scalar(
        "select count(*) from notification_outbox where ref_id=@m::uuid and kind='memory_message' and user_id=@b::uuid",
        {'m': m, 'b': c.b.id},
      ),
      1,
    );
    expect(
      await Db.scalar(
        "select count(*) from notification_outbox where ref_id=@m::uuid and kind='memory_message' and user_id=@a::uuid",
        {'m': m, 'a': c.a.id},
      ),
      0,
    );
  });
  test('85 messages page without gaps even with identical timestamps', () async {
    final c = await linkedCouple('PagesTalk');
    final m = await memory(c);
    await Db.sql(
      "insert into discussion_messages(memory_id,couple_id,user_id,body,client_id,created_at) select @m::uuid,@c::uuid,@u::uuid,'Message '||n,gen_random_uuid(),'2026-10-01 10:00Z' from generate_series(1,85) n",
      {'m': m, 'c': c.id, 'u': c.a.id},
    );
    final d = await c.b.rpc('get_memory_discussion', {'p_memory': m}) as Map;
    final latest = d['messages'] as List;
    expect(latest, hasLength(40));
    expect(d['message_count'], 85);
    Future<List> older(Map first) async =>
        await c.b.rpc('discussion_message_page', {
              'p_memory': m,
              'p_before': first['created_at'],
              'p_before_id': first['id'],
            })
            as List;
    final second = await older(latest.first as Map);
    final third = await older(second.first as Map);
    expect(second, hasLength(40));
    expect(third, hasLength(5));
    expect(
      [...latest, ...second, ...third].map((x) => x['id']).toSet(),
      hasLength(85),
    );
  });
  test(
    'memory event partner only; reminders default on and explicit opt out respected',
    () async {
      final c = await linkedCouple('MemoryPush');
      final m = await memory(c);
      expect(
        await Db.scalar(
          "select count(*) from notification_outbox where ref_id=@m::uuid and kind='memory_added' and user_id=@b::uuid",
          {'m': m, 'b': c.b.id},
        ),
        1,
      );
      expect(
        await Db.scalar(
          "select count(*) from notification_outbox where ref_id=@m::uuid and kind='memory_added' and user_id=@a::uuid",
          {'m': m, 'a': c.a.id},
        ),
        0,
      );
      expect(
        await Db.scalar(
          "select public.pref_allows(@u::uuid,'gentle_reminder')",
          {'u': c.b.id},
        ),
        true,
      );
      await c.b.client.from('notification_prefs').upsert({
        'user_id': c.b.id,
        'memories': false,
        'gentle_reminder': false,
      });
      final other = await memory(c);
      expect(
        await Db.scalar(
          "select count(*) from notification_outbox where ref_id=@m::uuid and kind='memory_added'",
          {'m': other},
        ),
        1,
        reason: 'W3 keeps opted-out events as inbox history',
      );
      expect(
        await Db.scalar("select pref_allows(@u::uuid,'memory_added')", {
          'u': c.b.id,
        }),
        isFalse,
      );
      expect(
        (await c.b.rpc('my_inbox') as List).where(
          (r) => r['target_id'] == other,
        ),
        hasLength(1),
      );
      expect(
        await Db.scalar(
          "select public.pref_allows(@u::uuid,'gentle_reminder')",
          {'u': c.b.id},
        ),
        false,
      );
    },
  );
  test('dispatch checks preferences, partner membership and lease', () async {
    final c = await linkedCouple('ClaimPush');
    final m = await memory(c);
    await c.b.client.from('notification_prefs').upsert({
      'user_id': c.b.id,
      'memories': false,
    });
    await service.rpc('claim_notifications', params: {'p_limit': 500});
    expect(
      await Db.scalar(
        "select delivery_status from notification_outbox where ref_id=@m::uuid and kind='memory_added'",
        {'m': m},
      ),
      'skipped_disabled',
    );
    await c.b.client
        .from('notification_prefs')
        .update({'memories': true})
        .eq('user_id', c.b.id);
    final m2 = await memory(c);
    // The isolated database can retain earlier test runs. Production claims
    // at most 500 rows; work through older batches rather than assuming our
    // newly inserted event belongs to the first one.
    final rows = <dynamic>[];
    for (var batch = 0; batch < 20; batch++) {
      final claimed =
          await service.rpc('claim_notifications', params: {'p_limit': 500})
              as List;
      rows.addAll(claimed);
      if (claimed.isEmpty || rows.any((x) => x['ref_id'] == m2)) break;
    }
    expect(rows.where((x) => x['ref_id'] == m2), hasLength(1));
    final again =
        await service.rpc('claim_notifications', params: {'p_limit': 500})
            as List;
    expect(again.where((x) => x['ref_id'] == m2), isEmpty);
    final m3 = await memory(c);
    await c.a.rpc('leave_couple');
    await service.rpc('claim_notifications', params: {'p_limit': 500});
    expect(
      await Db.scalar(
        "select delivery_status from notification_outbox where ref_id=@m::uuid and kind='memory_added'",
        {'m': m3},
      ),
      'skipped_stale',
    );
  });
  test(
    'own answer cancels reminder without affecting unanswered partner',
    () async {
      final c = await linkedCouple('CancelReminder');
      final t = await c.a.today();
      final item = t['item'] as Map;
      await Db.sql(
        "select public.enqueue_notification(@u::uuid,'gentle_reminder',@i::uuid,'quality-reminder')",
        {'u': c.a.id, 'i': item['id']},
      );
      await c.a.submit(item['id'] as String, answerFor(item));
      expect(
        await Db.scalar(
          "select delivery_status from notification_outbox where user_id=@u::uuid and dedupe_key='quality-reminder'",
          {'u': c.a.id},
        ),
        'skipped_completed',
      );
    },
  );
  test(
    'skips complete round without forging answers or revealing partner content',
    () async {
      final c = await linkedCouple('SkipRound');
      final r = await c.a.rpc('get_today_rounds', {'p_timezone': tz}) as Map;
      final id = (r['game'] as Map)['activity_id'];
      final s = await c.a.rpc('get_session', {'p_activity': id}) as Map;
      final items = s['items'] as List;
      for (final item in items) {
        await c.b.submit(item['id'] as String, answerFor(item));
      }
      await c.a.rpc('skip_round_items', {
        'p_activity': id,
        'p_items': items.map((i) => i['id']).toList(),
      });
      final d = await c.a.rpc('get_discussion', {'p_activity': id}) as Map;
      expect(d['can_discuss'], true);
      expect(d['my_answered'], 0);
      expect(d['my_completed'], 5);
      expect(d['revealed'], 0);
      expect(await c.a.select('answers?couple_id=eq.${c.id}'), isEmpty);
      final h = await c.a.rpc('discussion_history') as List;
      expect(h.any((x) => x['id'] == id && x['at'] != null), true);
      await c.a.rpc('send_message', {
        'p_activity': id,
        'p_body': 'Talk anyway',
        'p_client_id': uuid(),
      });
    },
  );
}
