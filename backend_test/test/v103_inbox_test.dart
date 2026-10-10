// Atcha HS 1.0.3: the in-app notification inbox (my_inbox, unread count,
// mark seen, category prefs as push-only, isolation and the inbox pulse).
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<Map> todayItem(Couple c) async => (await c.a.today())['item'] as Map;
  Future<List<Map>> inbox(TestUser u, [Map<String, dynamic>? p]) async =>
      (await u.rpc('my_inbox', p) as List).cast<Map>();
  Future<int> unread(TestUser u) async =>
      await u.rpc('inbox_unread_count') as int;
  Future<int> pulse(Couple c) async =>
      await Db.scalar(
            "select coalesce((select version from couple_pulse where couple_id=@c::uuid and topic='inbox'),0)",
            {'c': c.id},
          )
          as int;

  test(
    'partner events land in the inbox, collapsed, with exact targets and unread state',
    () async {
      final c = await linkedCouple('InboxA');
      final item = await todayItem(c);
      final before = await pulse(c);
      await c.a.submit(item['id'] as String, answerFor(item));
      expect(
        await pulse(c),
        greaterThan(before),
        reason: 'a new event bumps the opaque inbox pulse',
      );

      var rows = await inbox(c.b);
      expect(rows, hasLength(1));
      expect(rows.single['section'], 'activity');
      expect(rows.single['target_type'], 'item');
      expect(rows.single['target_id'], item['id']);
      expect(rows.single['unread'], isTrue);
      expect(rows.single['available'], isTrue);
      expect(rows.single['actor_name'], isNotEmpty);
      expect((await inbox(c.a)).map((r) => r['kind']), [
        'partner_joined',
      ], reason: 'your own answer is not your inbox; the partner joining is');

      await c.b.submit(item['id'] as String, answerFor(item));
      for (var i = 0; i < 3; i++) {
        await c.a.rpc('send_message', {
          'p_activity': item['activity_id'],
          'p_body': 'Mesaj $i',
          'p_client_id': uuid(),
        });
      }
      rows = await inbox(c.b);
      final messages = rows.where((r) => r['section'] == 'messages').toList();
      expect(messages, hasLength(1), reason: 'one row per conversation');
      expect(messages.single['target_type'], 'thread');
      expect(
        messages.single['count'],
        3,
        reason: 'every unread partner message, not bundled pushes',
      );
      expect(rows.first['section'], 'messages', reason: 'newest first');
      expect(await unread(c.b), 2);

      await c.b.rpc('mark_inbox_seen');
      expect(await unread(c.b), 0);
      expect((await inbox(c.b)).every((r) => r['unread'] == false), isTrue);
      final afterSeenPulse = await pulse(c);
      await c.a.rpc('send_message', {
        'p_activity': item['activity_id'],
        'p_body': 'Yeni mesaj',
        'p_client_id': uuid(),
      });
      expect(
        await unread(c.b),
        greaterThan(0),
        reason: 'push burst dedupe cannot hide a new message',
      );
      expect(await pulse(c), greaterThan(afterSeenPulse));
      final newest = (await inbox(
        c.b,
      )).firstWhere((r) => r['target_type'] == 'thread');
      expect(newest['unread'], isTrue);
      expect(newest['count'], 4);
    },
  );

  test('a switched-off category is still in the inbox but never pushed', () async {
    final c = await linkedCouple('InboxPrefs');
    final item = await todayItem(c);
    await c.a.submit(item['id'] as String, answerFor(item));
    await c.b.submit(item['id'] as String, answerFor(item));
    await Db.sql(
      'insert into notification_prefs(user_id, messages) values (@u::uuid, false) '
      'on conflict (user_id) do update set messages = false',
      {'u': c.b.id},
    );
    await c.a.rpc('send_message', {
      'p_activity': item['activity_id'],
      'p_body': 'Sessiz',
      'p_client_id': uuid(),
    });
    expect(
      (await inbox(c.b)).where((r) => r['section'] == 'messages'),
      hasLength(1),
    );
    // Delivery honors the switch (claim_notifications marks such rows
    // skipped_disabled); checked without claiming the shared global queue.
    expect(
      await Db.scalar(
        "select public.pref_allows(@u::uuid, 'discussion_message')",
        {'u': c.b.id},
      ),
      isFalse,
    );
    expect(
      await Db.scalar(
        "select count(*) from notification_outbox where user_id = @u::uuid and kind = 'discussion_message' and sent_at is null",
        {'u': c.b.id},
      ),
      1,
    );
  });

  test('isolation, anon refusal and stable keyset paging', () async {
    final c = await linkedCouple('InboxIso');
    final other = await linkedCouple('InboxOther');
    final item = await todayItem(c);
    await c.a.submit(item['id'] as String, answerFor(item));
    await c.b.submit(item['id'] as String, answerFor(item));
    for (var i = 0; i < 2; i++) {
      await c.a.rpc('send_message', {
        'p_activity': item['activity_id'],
        'p_body': 'x$i',
        'p_client_id': uuid(),
      });
    }
    for (final u in [other.a, other.b]) {
      expect(
        (await inbox(u)).every((r) => r['kind'] == 'partner_joined'),
        isTrue,
        reason: 'another couple sees only its own events',
      );
    }
    expect(await other.a.select('inbox_state?user_id=eq.${c.b.id}'), isEmpty);
    for (final fn in ['my_inbox', 'inbox_unread_count', 'mark_inbox_seen']) {
      expectRefused(await anonRpc(fn), what: fn);
    }
    final all = await inbox(c.b);
    final first = await inbox(c.b, {'p_limit': 1});
    final next = await inbox(c.b, {
      'p_limit': 10,
      'p_before': first.single['created_at'],
      'p_before_id': first.single['id'],
    });
    expect([...first, ...next].map((r) => r['id']), all.map((r) => r['id']));
    await expectDenied(
      c.b.client.from('inbox_state').insert({'user_id': c.b.id}),
    );
  });

  test(
    'a deleted destination is reported unavailable instead of opening nothing',
    () async {
      final c = await linkedCouple('InboxGone');
      final memory = await c.a.client
          .from('memories')
          .insert({
            'couple_id': c.id,
            'title': 'Silinecek',
            'happened_on': '2025-10-10',
          })
          .select('id')
          .single();
      await c.a.rpc('send_memory_message', {
        'p_memory': memory['id'],
        'p_body': 'Bak',
        'p_client_id': uuid(),
      });
      var row = (await inbox(
        c.b,
      )).firstWhere((r) => r['target_id'] == memory['id']);
      expect(row['available'], isTrue);
      await c.a.client.from('memories').delete().eq('id', memory['id']);
      row = (await inbox(
        c.b,
      )).firstWhere((r) => r['target_id'] == memory['id'], orElse: () => {});
      expect(row.isEmpty || row['available'] == false, isTrue);
    },
  );
}
