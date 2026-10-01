// Storage policies and privilege boundaries checked from a role-switched SQL
// session (`set role authenticated` + `request.jwt.claims`), which is exactly
// how Supabase Storage and PostgREST evaluate them.
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

Future<bool> _canAccess(String uid, String path, {bool write = false}) => asUser(uid, (c) async {
      final r = await c.execute(Sql.named('select public.can_access_media_path(@p, @w)'),
          parameters: {'p': path, 'w': write});
      return r.first[0] as bool;
    });

Future<String?> _sqlError(String? uid, String sql, {String role = 'authenticated'}) async {
  try {
    await asUser(uid, (c) => c.execute(sql), role: role);
    return null;
  } on ServerException catch (e) {
    return e.code;
  }
}

void main() {
  setUpHarness();

  late Couple a;
  late Couple b;
  late String memA;
  late String memB;
  setUpAll(() async {
    a = await linkedCouple('StorA');
    b = await linkedCouple('StorB');
    memA = (await a.a.client
        .from('memories')
        .insert({'couple_id': a.id, 'title': 'A', 'happened_on': '2025-01-01'})
        .select()
        .single())['id'] as String;
    memB = (await b.a.client
        .from('memories')
        .insert({'couple_id': b.id, 'title': 'B', 'happened_on': '2025-01-01'})
        .select()
        .single())['id'] as String;
  });

  test('own couple path: read and write allowed', () async {
    expect(await _canAccess(a.a.id, '${a.id}/$memA/photo_0001.jpg', write: true), true);
    expect(await _canAccess(a.b.id, '${a.id}/$memA/photo_0001.jpg'), true);
  });

  test('cross-couple paths are denied for read and write', () async {
    expect(await _canAccess(b.a.id, '${a.id}/$memA/photo_0001.jpg'), false);
    expect(await _canAccess(b.a.id, '${a.id}/$memA/photo_0001.jpg', write: true), false);
    // Own couple folder but another couple's memory: write denied.
    expect(await _canAccess(b.a.id, '${b.id}/$memA/photo_0001.jpg', write: true), false);
  });

  test('traversal and malformed names are denied', () async {
    final names = [
      '${a.id}/$memA/../photo_0001.jpg',
      '${a.id}/$memA/../../${b.id}/$memB/photo_0001.jpg',
      '${a.id}/../${b.id}/$memB/photo_0001.jpg',
      '../${a.id}/$memA/photo_0001.jpg',
      '${a.id}/$memA/..',
      '${a.id}/$memA/.jpg',
      '${a.id}/$memA/photo_0001.jpg/x',
      '${a.id}/$memA/sub/photo_0001.jpg',
      '/${a.id}/$memA/photo_0001.jpg',
      '${a.id}//photo_0001.jpg',
      '${a.id}/$memA/photo 0001.jpg',
      '${a.id}/$memA/photo_0001.svg',
      '${a.id}/$memA/photo_0001.jpg%00.png',
      'not-a-uuid/$memA/photo_0001.jpg',
      '',
    ];
    for (final n in names) {
      expect(await _canAccess(a.a.id, n, write: true), false, reason: n);
      expect(await _canAccess(a.a.id, n), false, reason: n);
    }
  });

  test('row-based media access needs an exact memory_media row of my couple', () async {
    // A path in someone else's folder with no row (or a row of another
    // couple) stays denied: the row lookup is exact and couple-scoped.
    final media = '${a.id}/$memA/${uuid()}.jpg';
    await a.a.client.from('memory_media').insert({'memory_id': memA, 'couple_id': a.id, 'storage_path': media});
    expect(await _canAccess(b.a.id, media), false);
    expect(await _canAccess(b.a.id, '$media '), false);
    expect(await _canAccess(b.a.id, '${b.id}/$memA/${media.split('/').last}'), false);
    expect(await _canAccess(a.b.id, media), true);
  });

  test('ex-members lose storage access immediately', () async {
    final c = await linkedCouple('StorLeave');
    final m = (await c.a.client
        .from('memories')
        .insert({'couple_id': c.id, 'title': 'x', 'happened_on': '2025-01-01'})
        .select()
        .single())['id'] as String;
    final path = '${c.id}/$m/photo_0001.jpg';
    expect(await _canAccess(c.b.id, path), true);
    await c.b.rpc('leave_couple');
    expect(await _canAccess(c.b.id, path), false);
    expect(await _canAccess(c.a.id, path), false);
  });

  test('storage.objects policies: insert into another couple\'s folder fails', () async {
    final err = await _sqlError(b.a.id,
        "insert into storage.objects (bucket_id, name) values ('couple-media', '${a.id}/$memA/photo_0002.jpg')");
    expect(err, '42501');
    final ok = await asUser(a.a.id, (c) async {
      await c.execute("insert into storage.objects (bucket_id, name) values ('couple-media', '${a.id}/$memA/photo_0003.jpg')");
      return (await c.execute("select count(*) from storage.objects where name like '${a.id}/%'")).first[0];
    });
    expect(ok, 1);
  });

  test('avatars: owner and current partner only', () async {
    Future<bool> read(String uid, String owner) => asUser(uid, (c) async =>
        (await c.execute(Sql.named('select public.can_read_avatar_path(@p)'),
            parameters: {'p': '$owner/avatar_0001.jpg'})).first[0] as bool);
    expect(await read(a.a.id, a.a.id), true);
    expect(await read(a.b.id, a.a.id), true);
    expect(await read(b.a.id, a.a.id), false);
    final err = await _sqlError(b.a.id,
        "insert into storage.objects (bucket_id, name) values ('avatars', '${a.a.id}/avatar_0001.jpg')");
    expect(err, '42501');
  });

  test('anon storage access is denied', () async {
    expect(await _sqlError(null, "insert into storage.objects (bucket_id, name) values ('couple-media', 'x/y/z.jpg')",
        role: 'anon'), '42501');
    final n = await asUser(null, (c) async => (await c.execute('select count(*) from storage.objects')).first[0],
        role: 'anon');
    expect(n, 0);
  });

  test('TRUNCATE / TRIGGER / REFERENCES are not granted to client roles (RLS bypass)', () async {
    for (final role in ['authenticated', 'anon']) {
      for (final t in ['answers', 'couples', 'memories', 'purchases', 'profiles']) {
        expect(await _sqlError(a.a.id, 'truncate public.$t cascade', role: role), '42501', reason: '$role $t');
      }
    }
    final grants = await Db.sql("""
      select table_name || ':' || grantee || ':' || privilege_type from information_schema.role_table_grants
      where table_schema = 'public' and grantee in ('anon', 'authenticated')
        and privilege_type in ('TRUNCATE', 'TRIGGER', 'REFERENCES')""");
    expect(grants.map((r) => r[0]).toList(), isEmpty);
  });

  test('functions created by later migrations are not executable by anon/PUBLIC by default', () async {
    final c = await Db.open();
    try {
      await c.execute('begin');
      await c.execute("create function public.t_future_fn() returns int language sql as 'select 1'");
      final r = await c.execute("select has_function_privilege('anon', 'public.t_future_fn()', 'execute'), "
          "has_function_privilege('authenticated', 'public.t_future_fn()', 'execute')");
      expect(r.first[0], false, reason: 'anon');
      expect(r.first[1], true, reason: 'authenticated keeps the explicit default grant');
    } finally {
      await c.execute('rollback');
      await c.close();
    }
  });

  test('service-only functions are denied in SQL for authenticated', () async {
    final calls = [
      'select public.claim_notifications(10)',
      'select public.enqueue_scheduled_notifications()',
      'select public.purge_ended_couples()',
      "select public.carry_over_solo_answers('${a.id}', '${b.id}', '${b.a.id}')",
      "select public.carry_over_solo_space('${a.id}', '${b.id}')",
      "select public.add_item('${uuid()}', '${a.id}', 0, 't_m_choice_1', 'match', false)",
      "select public.ensure_daily('${a.id}')",
      "select public.couple_is_premium('${a.id}')",
      "select public.user_has_active_purchase('${a.a.id}')",
      'select public.mark_notification_sent(1)',
      "select public.item_answer_count('${uuid()}')",
    ];
    for (final q in calls) {
      expect(await _sqlError(b.a.id, q), '42501', reason: q);
    }
  });
}
