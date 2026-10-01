// Couple lifecycle: leave, restore within 30 days, third party, account
// deletion, carry-over of solo answers.
import 'package:test/test.dart';

import 'support/harness.dart';

class _Seeded {
  _Seeded(this.c, this.itemId, this.memoryId, this.secretA);
  final Couple c;
  final String itemId;
  final String memoryId;
  final String secretA;
}

/// A linked couple with a revealed daily answer, a memory and a date.
Future<_Seeded> _seeded(String tag) async {
  final c = await linkedCouple(tag);
  final item = (await c.a.today())['item'] as Map;
  final secret = '$tag-secret-$runId';
  await c.a.submit(item['id'] as String, answerFor(item, text: secret));
  await c.b.submit(item['id'] as String, answerFor(item, text: '$tag-b'));
  final m = await c.a.client
      .from('memories')
      .insert({'couple_id': c.id, 'title': '$tag anı', 'happened_on': '2025-01-01'})
      .select()
      .single();
  await c.b.client
      .from('important_dates')
      .insert({'couple_id': c.id, 'title': '$tag tarih', 'date': '2021-03-03'});
  return _Seeded(c, item['id'] as String, m['id'] as String, secret);
}

/// [exPartner] is checked for profile invisibility when given.
Future<void> _expectNoAccess(TestUser u, _Seeded s, {TestUser? exPartner}) async {
  expect(await u.select('answers?item_id=eq.${s.itemId}'), isEmpty, reason: 'answers');
  expect(await u.select('activity_items?id=eq.${s.itemId}'), isEmpty, reason: 'items');
  expect(await u.select('activities?couple_id=eq.${s.c.id}'), isEmpty, reason: 'activities');
  expect(await u.select('memories?id=eq.${s.memoryId}'), isEmpty, reason: 'memories');
  expect(await u.select('important_dates?couple_id=eq.${s.c.id}'), isEmpty, reason: 'dates');
  expect(await u.select('reactions?item_id=eq.${s.itemId}'), isEmpty, reason: 'reactions');
  expect(await u.select('couples?id=eq.${s.c.id}'), isEmpty, reason: 'couple');
  expect(await u.select('couple_members?couple_id=eq.${s.c.id}'), isEmpty, reason: 'members');
  if (exPartner != null) {
    expect(await u.select('profiles?id=eq.${exPartner.id}'), isEmpty, reason: 'ex-partner profile');
  }
  expect(await u.rpc('item_status', {'p_item': s.itemId}), isNull);
  expect(await u.rpc('item_outcome', {'p_item': s.itemId}), isNull);
  await expectCode(u.rpc('react', {'p_item': s.itemId, 'p_kind': 'heart'}), 'not_found');
  final everything = [
    await u.rpc('get_session_state'),
    await u.rpc('timeline', {'p_limit': 100}),
    await u.rpc('export_my_data'),
    await u.rpc('open_items'),
  ].toString();
  expect(everything, isNot(contains(s.secretA)));
  expect(everything, isNot(contains(s.memoryId)));
}

void main() {
  setUpHarness();

  test('leave_couple: both partners lose access to everything immediately', () async {
    final s = await _seeded('Leave');
    await s.c.b.rpc('leave_couple');
    for (final u in [s.c.a, s.c.b]) {
      final st = await u.rpc('get_session_state') as Map;
      expect(st['couple'], isNull);
      expect(st['partner'], isNull);
      await _expectNoAccess(u, s, exPartner: u == s.c.a ? s.c.b : s.c.a);
    }
    expect(await Db.scalar("select status::text from couples where id = @c::uuid", {'c': s.c.id}), 'ended');
    // Each gets a fresh, empty solo space on next launch.
    final t = await s.c.a.today();
    expect(t['couple']['id'], isNot(s.c.id));
    expect(t['couple']['status'], 'solo');
    expect(await s.c.a.select('memories'), isEmpty);
  });

  test('re-link of the same two people within 30 days restores the space', () async {
    final s = await _seeded('Relink');
    await s.c.a.rpc('leave_couple');
    await s.c.b.today(); // B now has a fresh solo couple with its own daily row
    final code = ((await s.c.b.rpc('create_invite')) as List).first['code'];
    final r = ((await s.c.a.rpc('accept_invite', {'p_code': code})) as List).first as Map;
    expect(r['restored'], true);
    expect(r['couple_id'], s.c.id);
    for (final u in [s.c.a, s.c.b]) {
      expect(await u.select('answers?item_id=eq.${s.itemId}'), hasLength(2));
      expect(await u.select('memories?id=eq.${s.memoryId}'), hasLength(1));
      expect((await u.rpc('get_session_state') as Map)['couple']['status'], 'active');
    }
    expect((await s.c.a.today())['couple']['id'], s.c.id);
    expect(await Db.scalar('select count(*) from couple_members where user_id = @u::uuid and left_at is null',
        {'u': s.c.b.id}), 1);
  });

  test('re-link after the 30-day window starts a new space', () async {
    final s = await _seeded('Late');
    await s.c.a.rpc('leave_couple');
    await Db.sql("update couples set ended_at = now() - interval '31 days' where id = @c::uuid", {'c': s.c.id});
    final code = ((await s.c.a.rpc('create_invite')) as List).first['code'];
    final r = ((await s.c.b.rpc('accept_invite', {'p_code': code})) as List).first as Map;
    expect(r['restored'], false);
    expect(r['couple_id'], isNot(s.c.id));
    await _expectNoAccess(s.c.b, s);
    // The service-only purge job removes the expired space.
    expect(await Db.scalar('select public.purge_ended_couples()'), greaterThanOrEqualTo(1));
    expect(await Db.scalar('select count(*) from couples where id = @c::uuid', {'c': s.c.id}), 0);
  });

  test('a third user linking with A after unlink gets a new empty couple', () async {
    final s = await _seeded('Third');
    await s.c.a.rpc('leave_couple');
    final c3 = await newUser('ThirdC');
    final code = ((await s.c.a.rpc('create_invite')) as List).first['code'];
    final r = ((await c3.rpc('accept_invite', {'p_code': code})) as List).first as Map;
    expect(r['restored'], false);
    expect(r['couple_id'], isNot(s.c.id));
    await _expectNoAccess(c3, s, exPartner: s.c.b);
    await _expectNoAccess(s.c.a, s, exPartner: s.c.b);
    await _expectNoAccess(s.c.b, s, exPartner: s.c.a);
    expect(await c3.select('memories'), isEmpty);
    expect(await c3.select('answers'), isEmpty);
    expect(await c3.select('profiles?id=eq.${s.c.b.id}'), isEmpty);
    expect((await c3.rpc('insights') as Map)['totals']['answered_together'], 0);
  });

  test('delete_my_account purges the couple; partner gets a new solo space', () async {
    final s = await _seeded('Delete');
    final media = '${s.c.id}/${s.memoryId}/${uuid()}.jpg';
    await s.c.a.client.from('memory_media').insert({'memory_id': s.memoryId, 'couple_id': s.c.id, 'storage_path': media});
    await s.c.a.rpc('delete_my_account');
    expect(await Db.scalar('select count(*) from couples where id = @c::uuid', {'c': s.c.id}), 0);
    expect(await Db.scalar('select count(*) from answers where couple_id = @c::uuid', {'c': s.c.id}), 0);
    expect(await Db.scalar('select count(*) from auth.users where id = @u::uuid', {'u': s.c.a.id}), 0);
    expect(await Db.scalar('select count(*) from media_deletion_queue where storage_path = @p', {'p': media}), 1);
    expect(await Db.scalar(
        "select count(*) from notification_outbox where user_id = @u::uuid and kind = 'partner_left'", {'u': s.c.b.id}),
        1);
    final t = await s.c.b.today();
    expect(t['couple']['id'], isNot(s.c.id));
    expect(t['couple']['status'], 'solo');
    expect(t['partner'], isNull);
    await _expectNoAccess(s.c.b, s, exPartner: s.c.a);
    // The deleted user's still-unexpired JWT cannot recreate anything.
    try {
      await s.c.a.today();
      fail('deleted user must not get a couple');
    } on Exception catch (_) {}
    expect(await Db.scalar('select count(*) from couple_members where user_id = @u::uuid', {'u': s.c.a.id}), 0);
  });

  test('export_my_data contains only the caller\'s own couple data', () async {
    final s1 = await _seeded('ExpOne');
    final s2 = await _seeded('ExpTwo');
    final ex = (await s1.c.a.rpc('export_my_data')).toString();
    expect(ex, contains(s1.secretA));
    expect(ex, isNot(contains(s2.secretA)));
    expect(ex, isNot(contains('ExpTwo')));
    expect(ex, isNot(contains(s1.c.b.email)));
  });

  test('carry-over: B answers solo, then joins — answer moves to the same question', () async {
    final a = await newUser('CarryA');
    final b = await newUser('CarryB');
    final ta = await a.today();
    final aItem = ta['item'] as Map;
    await a.submit(aItem['id'] as String, answerFor(aItem, text: 'A carries'));
    final tb = await b.today();
    final bItem = tb['item'] as Map;
    expect(bItem['pack_id'], aItem['pack_id']);
    expect(bItem['prompt'], aItem['prompt'], reason: 'same daily question in both solo spaces');
    await b.submit(bItem['id'] as String, answerFor(bItem, text: 'B solo answer'));
    final code = ((await a.rpc('create_invite')) as List).first['code'];
    await b.rpc('accept_invite', {'p_code': code});
    final after = (await b.today())['item'] as Map;
    expect(after['id'], aItem['id']);
    expect(after['my_answered'], true);
    expect(after['revealed'], true, reason: 'both answered the same question');
    final rows = await a.select('answers?item_id=eq.${aItem['id']}');
    expect(rows.map((r) => r['value']['text']).toSet(), {'A carries', 'B solo answer'});
    expect(await Db.scalar('select count(*) from activity_items where id = @i::uuid', {'i': bItem['id']}), 0,
        reason: 'solo space is gone');
  });

  test('carry-over when the inviter has no daily yet: the joiner\'s item moves over', () async {
    final a = await newUser('CarryNoneA');
    final b = await newUser('CarryNoneB');
    final code = ((await a.rpc('create_invite')) as List).first['code'];
    final bItem = (await b.today())['item'] as Map;
    await b.submit(bItem['id'] as String, answerFor(bItem, text: 'kept'));
    await b.rpc('accept_invite', {'p_code': code});
    final ta = (await a.today())['item'] as Map;
    expect(ta['id'], bItem['id']);
    expect(ta['partner_answered'], true);
    expect(ta['revealed'], false);
    expect(await a.select('answers?item_id=eq.${bItem['id']}'), isEmpty, reason: 'still sealed for A');
  });
}
