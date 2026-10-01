// Couple lifecycle: leave, restore within 30 days, third party, account
// deletion, carry-over of solo answers.
import 'package:postgres/postgres.dart';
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

/// Solo content a user builds up before linking: a memory with a photo
/// (row + storage object), an important date, today's answer and an older
/// unrevealed answer that was never shared.
class _SoloSpace {
  _SoloSpace(this.coupleId, this.memoryId, this.photoPath, this.dateId, this.oldSecret, this.todaySecret);
  final String coupleId;
  final String memoryId;
  final String photoPath;
  final String dateId;
  final String oldSecret;
  final String todaySecret;
}

Future<_SoloSpace> _soloSpace(TestUser u, String tag) async {
  final t = await u.today();
  final couple = t['couple']['id'] as String;
  final item = t['item'] as Map;
  final todaySecret = '$tag-today-$runId';
  await u.submit(item['id'] as String, answerFor(item, text: todaySecret));
  final memory = (await u.client
      .from('memories')
      .insert({'couple_id': couple, 'title': '$tag solo anı', 'happened_on': '2024-07-07'})
      .select()
      .single())['id'] as String;
  final path = '$couple/$memory/${uuid()}.jpg';
  await u.client.from('memory_media').insert({'memory_id': memory, 'couple_id': couple, 'storage_path': path});
  // The uploaded object itself (the local stack has no Storage API; this is
  // the row Storage would write).
  await Db.sql("insert into storage.objects (bucket_id, name, owner) values ('couple-media', @p, @u::uuid)",
      {'p': path, 'u': u.id});
  final date = (await u.client
      .from('important_dates')
      .insert({'couple_id': couple, 'title': '$tag solo tarih', 'date': '2019-05-05', 'kind': 'birthday'})
      .select()
      .single())['id'] as String;
  // An older solo daily question, answered alone and never revealed.
  final oldSecret = '$tag-old-$runId';
  final oldItem = await Db.scalar(
      "with a as (insert into activities (couple_id, kind, day) "
      "values (@c::uuid, 'daily', public.couple_day(@c::uuid) - 3) returning id) "
      "select public.add_item(a.id, @c::uuid, 0, 't_daily_text', 'match', true) from a",
      {'c': couple});
  await Db.sql(
      "insert into answers (item_id, couple_id, user_id, value, client_id) "
      "values (@i::uuid, @c::uuid, @u::uuid, jsonb_build_object('text', @t::text), gen_random_uuid())",
      {'i': oldItem.toString(), 'c': couple, 'u': u.id, 't': oldSecret});
  return _SoloSpace(couple, memory, path, date, oldSecret, todaySecret);
}

Future<bool> _canRead(String uid, String path) => asUser(uid, (c) async {
      final policy = (await c.execute(Sql.named('select public.can_access_media_path(@p, false)'),
              parameters: {'p': path}))
          .first[0] as bool;
      final visible = (await c.execute(Sql.named("select count(*) from storage.objects where bucket_id = 'couple-media' and name = @p"),
              parameters: {'p': path}))
          .first[0] as int;
      expect(visible == 1, policy, reason: 'storage.objects RLS agrees with can_access_media_path');
      return policy;
    });

Future<String?> _uploadError(String uid, String path) async {
  try {
    await asUser(uid, (c) => c.execute(Sql.named("insert into storage.objects (bucket_id, name) values ('couple-media', @p)"),
        parameters: {'p': path}));
    return null;
  } on ServerException catch (e) {
    return e.code;
  }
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

  group('O-2: joining carries the joiner\'s solo space into the shared one', () {
    late TestUser inviter;
    late TestUser joiner;
    late _SoloSpace solo;
    late String shared;
    late TestUser outsider;

    setUpAll(() async {
      inviter = await newUser('CarrySpaceI');
      joiner = await newUser('CarrySpaceJ');
      outsider = (await linkedCouple('CarrySpaceX')).a;
      await joiner.rpc('complete_onboarding', {'p_display_name': 'Joiner', 'p_relationship_start': '2018-08-08'});
      solo = await _soloSpace(joiner, 'CarryJ');
      final code = ((await inviter.rpc('create_invite')) as List).first['code'];
      shared = (((await joiner.rpc('accept_invite', {'p_code': code})) as List).first as Map)['couple_id'] as String;
    });

    test('the solo couple is gone; memory, photo row and date now belong to the shared couple', () async {
      expect(await Db.scalar('select count(*) from couples where id = @c::uuid', {'c': solo.coupleId}), 0);
      expect(await Db.scalar('select couple_id::text from memories where id = @m::uuid', {'m': solo.memoryId}), shared);
      expect(await Db.scalar('select created_by::text from memories where id = @m::uuid', {'m': solo.memoryId}), joiner.id);
      expect(await Db.scalar('select couple_id::text from memory_media where storage_path = @p', {'p': solo.photoPath}),
          shared);
      expect(await Db.scalar('select couple_id::text from important_dates where id = @d::uuid', {'d': solo.dateId}),
          shared);
      expect(await Db.scalar('select count(*) from media_deletion_queue where storage_path = @p', {'p': solo.photoPath}),
          0, reason: 'the photo was carried, not queued for deletion');
      expect((await inviter.rpc('get_session_state') as Map)['couple']['relationship_start'], '2018-08-08',
          reason: 'the start date entered in onboarding is kept');
    });

    test('both partners see the carried memory, photo and date', () async {
      for (final u in [inviter, joiner]) {
        final m = await u.select('memories?id=eq.${solo.memoryId}');
        expect(m.single['title'], 'CarryJ solo anı');
        final media = await u.select('memory_media?memory_id=eq.${solo.memoryId}');
        expect(media.single['storage_path'], solo.photoPath);
        expect(await u.select('important_dates?id=eq.${solo.dateId}'), hasLength(1));
        final tl = (await u.rpc('timeline', {'p_limit': 100}) as List).cast<Map>();
        final entry = tl.singleWhere((e) => e['id'] == solo.memoryId);
        expect(entry['data']['cover_path'], solo.photoPath);
        expect(entry['data']['created_by_me'], u == joiner);
        final ex = (await u.rpc('export_my_data')).toString();
        expect(ex, contains('CarryJ solo anı'));
      }
    });

    test('its photo path stays readable by both partners and by no one else', () async {
      expect(await _canRead(inviter.id, solo.photoPath), true);
      expect(await _canRead(joiner.id, solo.photoPath), true);
      expect(await _canRead(outsider.id, solo.photoPath), false);
      final loner = await newUser('CarrySpaceLoner');
      await loner.today();
      expect(await _canRead(loner.id, solo.photoPath), false);
      // Nobody can upload under the dead solo prefix, not even the couple.
      final sibling = '${solo.coupleId}/${solo.memoryId}/${uuid()}.jpg';
      expect(await _uploadError(joiner.id, sibling), '42501');
      expect(await _uploadError(inviter.id, sibling), '42501');
      // A path in the dead prefix without a photo row grants nothing.
      expect(await _canRead(joiner.id, sibling), false);
      // New photos for the carried memory go under the shared prefix.
      expect(await _uploadError(inviter.id, '$shared/${solo.memoryId}/${uuid()}.jpg'), isNull);
      await inviter.client.from('memory_media').insert(
          {'memory_id': solo.memoryId, 'couple_id': shared, 'storage_path': '$shared/${solo.memoryId}/${uuid()}.jpg'});
      final rejected = await inviter.rest('POST', 'memory_media', body: {
        'memory_id': solo.memoryId,
        'couple_id': shared,
        'storage_path': '${solo.coupleId}/${solo.memoryId}/${uuid()}.jpg',
      });
      expectRefused(rejected, what: 'a client cannot create a row under the old prefix');
    });

    test('nothing else from the solo space leaks: older unrevealed answers are discarded', () async {
      expect(await Db.scalar("select count(*) from answers where value ->> 'text' = @t", {'t': solo.oldSecret}), 0);
      final dump = [
        await inviter.select('answers'),
        await inviter.select('activity_items'),
        await inviter.rpc('timeline', {'p_limit': 100}),
        await inviter.rpc('export_my_data'),
        await inviter.rpc('open_items'),
        await inviter.today(),
      ].toString().replaceAll(solo.photoPath, '<carried photo>');
      expect(dump, isNot(contains(solo.oldSecret)));
      expect(dump, isNot(contains(solo.todaySecret)), reason: 'today\'s carried answer is sealed until the inviter answers');
      expect(dump, isNot(contains(solo.coupleId)), reason: 'only the photo path still names the old prefix');
      // Today's answer was carried and stays the joiner's.
      final mine = await joiner.select('answers');
      expect(mine.map((r) => r['value']['text']), contains(solo.todaySecret));
      expect(mine.map((r) => r['value']['text']), isNot(contains(solo.oldSecret)));
      // The outsider sees none of it.
      final outside = [
        await outsider.select('memories?id=eq.${solo.memoryId}'),
        await outsider.select('memory_media?storage_path=eq.${Uri.encodeComponent(solo.photoPath)}'),
        await outsider.select('important_dates?id=eq.${solo.dateId}'),
        await outsider.rpc('timeline', {'p_limit': 100}),
      ].toString();
      expect(outside, isNot(contains(solo.memoryId)));
      expect(outside, isNot(contains('CarryJ')));
    });

    test('deleting the carried photo queues its real (old-prefix) path for bucket deletion', () async {
      await joiner.client.from('memory_media').delete().eq('storage_path', solo.photoPath);
      expect(await Db.scalar('select count(*) from media_deletion_queue where storage_path = @p', {'p': solo.photoPath}),
          1);
      expect(await _canRead(inviter.id, solo.photoPath), false, reason: 'no row, no access');
    });

    test('ending the shared couple removes access to the carried photo for both', () async {
      final c = await linkedCouple('CarryEnd');
      await c.a.rpc('leave_couple');
      final again = await newUser('CarryEndJ');
      final s2 = await _soloSpace(again, 'CarryEnd2');
      final code = ((await c.b.rpc('create_invite')) as List).first['code'];
      await again.rpc('accept_invite', {'p_code': code});
      expect(await _canRead(c.b.id, s2.photoPath), true);
      await again.rpc('leave_couple');
      expect(await _canRead(c.b.id, s2.photoPath), false);
      expect(await _canRead(again.id, s2.photoPath), false);
    });
  });

  test('O-2: restoring a couple carries BOTH partners\' solo spaces into it', () async {
    final s = await _seeded('RestoreCarry');
    await s.c.a.rpc('leave_couple');
    final soloA = await _soloSpace(s.c.a, 'RcA');
    final soloB = await _soloSpace(s.c.b, 'RcB');
    final code = ((await s.c.b.rpc('create_invite')) as List).first['code'];
    final r = ((await s.c.a.rpc('accept_invite', {'p_code': code})) as List).first as Map;
    expect(r['restored'], true);
    for (final u in [s.c.a, s.c.b]) {
      final titles = (await u.select('memories')).map((m) => m['title']).toSet();
      expect(titles, containsAll(['RestoreCarry anı', 'RcA solo anı', 'RcB solo anı']));
      expect(await u.select('important_dates?id=in.(${soloA.dateId},${soloB.dateId})'), hasLength(2));
      expect(await _canRead(u.id, soloA.photoPath), true);
      expect(await _canRead(u.id, soloB.photoPath), true);
    }
    for (final solo in [soloA, soloB]) {
      expect(await Db.scalar('select count(*) from couples where id = @c::uuid', {'c': solo.coupleId}), 0);
      expect(await Db.scalar("select count(*) from answers where value ->> 'text' = @t", {'t': solo.oldSecret}), 0);
    }
  });
}
