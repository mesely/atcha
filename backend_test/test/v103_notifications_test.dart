// Atcha HS 1.0.3: the push routing contract and visible grouping, as the
// dispatcher claims them (notification_target, claim_notifications).
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<void> queue(
    Couple c,
    TestUser to,
    TestUser from,
    String kind,
    String? ref,
    String key, {
    String status = 'queued',
    bool sent = false,
  }) => Db.sql(
    'insert into notification_outbox(user_id, kind, ref_id, dedupe_key, couple_id, actor_id, deliver_after, expires_at, delivery_status, sent_at) '
    "values (@u, @k, @r::uuid, @d, @c, @a, now(), now() + interval '1 day', @s, case when @sent then now() end)",
    {
      'u': to.id,
      'k': kind,
      'r': ref,
      'd': key,
      'c': c.id,
      'a': from.id,
      's': status,
      'sent': sent,
    },
  );

  Future<List<Map<String, dynamic>>> claimFor(TestUser u) async {
    // claim_notifications is global: earlier fixtures may have >500 queued
    // rows. Drain bounded batches rather than assuming an empty shared stack.
    final own = <Map<String, dynamic>>[];
    for (var attempt = 0; attempt < 20; attempt++) {
      final r = await Db.sql('select * from claim_notifications(500)');
      own.addAll([
        for (final row in r)
          if (row.toColumnMap()['user_id'].toString() == u.id)
            row.toColumnMap(),
      ]);
      if (own.isNotEmpty || r.isEmpty) break;
    }
    return own;
  }

  test(
    'master push opt-out preserves categories and does not suppress inbox',
    () async {
      final c = await linkedCouple('MasterPrefs');
      await c.a.client.from('notification_prefs').upsert({
        'user_id': c.a.id,
        'enabled': false,
        'messages': false,
        'reactions': false,
        'reminder_hour': 13,
      });
      final daily = await c.b.today();
      final item = daily['item'] as Map;
      await c.b.submit(item['id'] as String, answerFor(item));
      expect(
        await Db.scalar("select pref_allows(@u::uuid, 'partner_answered')", {
          'u': c.a.id,
        }),
        isFalse,
      );
      expect(await c.a.rpc('inbox_unread_count'), greaterThan(0));
      await c.a.client
          .from('notification_prefs')
          .update({'enabled': true})
          .eq('user_id', c.a.id);
      final prefs = await c.a.client
          .from('notification_prefs')
          .select()
          .eq('user_id', c.a.id)
          .single();
      expect(prefs['messages'], isFalse);
      expect(prefs['reactions'], isFalse);
      expect(prefs['reminder_hour'], 13);
      expect(
        await Db.scalar("select pref_allows(@u::uuid, 'discussion_message')", {
          'u': c.a.id,
        }),
        isFalse,
      );
      expect(
        await Db.scalar("select pref_allows(@u::uuid, 'partner_answered')", {
          'u': c.a.id,
        }),
        isTrue,
      );
    },
  );

  test(
    'seven messages: one group, counted; the card opens the newest thread',
    () async {
      final c = await linkedCouple('PushMsg');
      final daily = await c.a.today();
      final item = daily['item'] as Map;
      await c.a.submit(item['id'] as String, answerFor(item));
      await c.b.submit(item['id'] as String, answerFor(item));
      final thread = item['activity_id'] as String;
      for (var i = 0; i < 7; i++) {
        await c.b.rpc('send_message', {
          'p_activity': thread,
          'p_body': 'Mesaj $i',
          'p_client_id': uuid(),
        });
      }
      for (var i = 0; i < 6; i++) {
        await queue(
          c,
          c.a,
          c.b,
          'discussion_message',
          thread,
          'm$i-${uuid()}',
          status: 'sent',
          sent: true,
        );
      }
      await queue(c, c.a, c.b, 'discussion_message', thread, 'm7-${uuid()}');
      final row = (await claimFor(
        c.a,
      )).singleWhere((r) => r['kind'] == 'discussion_message');
      expect(row['group_key'], 'messages');
      expect(row['bundle_count'], 7);
      expect(row['target_type'], 'thread');
      expect(row['target_id'], thread);
    },
  );

  test(
    'latest activity group state keeps its exact resource; reaction routes to thread',
    () async {
      final c = await linkedCouple('PushAct');
      final today = await c.a.today();
      final dailyItem = (today['item'] as Map)['id'] as String;
      final dailyActivity = (today['item'] as Map)['activity_id'] as String;
      await queue(c, c.a, c.b, 'partner_answered', dailyItem, 'pa-${uuid()}');
      final game =
          await Db.scalar(
                "select id::text from game_types where is_active order by sort_order limit 1",
              )
              as String;
      final activity =
          await c.b.rpc('start_game', {
                'p_game_type': game,
                'p_pack': null,
                'p_client_id': uuid(),
              })
              as String;
      final gameItem =
          await Db.scalar(
                'select id::text from activity_items where activity_id = @a order by position limit 1',
                {'a': activity},
              )
              as String;
      await queue(c, c.a, c.b, 'partner_reacted', gameItem, 'pr-${uuid()}');
      await queue(c, c.a, c.b, 'game_turn', activity, 'gt-${uuid()}');
      await queue(c, c.a, c.b, 'date_plan_reminder', uuid(), 'pl-${uuid()}');
      final rows = {for (final r in await claimFor(c.a)) r['kind']: r};
      expect(rows.containsKey('partner_answered'), false);
      final questionTarget = (await Db.sql(
        "select * from notification_target('partner_answered',@i::uuid)",
        {'i': dailyItem},
      )).first.toColumnMap();
      expect(questionTarget['target_type'], 'item');
      expect(questionTarget['group_key'], 'act:$dailyActivity');
      expect(
        rows.containsKey('partner_reacted'),
        false,
        reason: 'newest activity state supersedes the older reaction',
      );
      final reaction = (await Db.sql(
        "select * from notification_target('partner_reacted',@i::uuid)",
        {'i': gameItem},
      )).first.toColumnMap();
      expect(reaction['target_type'], 'thread');
      expect(
        reaction['target_id'],
        activity,
        reason: "the round's conversation, not its first item",
      );
      expect(rows['game_turn']!['target_type'], 'session');
      expect(rows['game_turn']!['group_key'], 'act:$activity');
      expect(rows['date_plan_reminder']!['target_type'], 'plan');
      expect(
        rows['date_plan_reminder']!['group_key'],
        isNull,
        reason: 'low-frequency kinds keep their own card',
      );
    },
  );

  test('a duplicate backend event never queues twice', () async {
    final c = await linkedCouple('PushDup');
    for (var i = 0; i < 3; i++) {
      await Db.sql("select set_config('request.jwt.claims', @c, true)", {
        'c': '{}',
      });
      await Db.sql(
        "select public.enqueue_notification(@u, 'reveal_ready', @r::uuid, 'reveal_ready:dup')",
        {'u': c.a.id, 'r': uuid()},
      );
    }
    expect(
      await Db.scalar(
        "select count(*) from notification_outbox where user_id = @u and dedupe_key = 'reveal_ready:dup'",
        {'u': c.a.id},
      ),
      1,
    );
  });
}
