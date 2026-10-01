// Couple space: memories CRUD, memory_media validation, important dates,
// free photo limit.
import 'package:test/test.dart';

import 'support/harness.dart';

Map<String, dynamic> _media(String couple, String memory, {String? path, int position = 0}) => {
      'memory_id': memory,
      'couple_id': couple,
      'storage_path': path ?? '$couple/$memory/${uuid()}.jpg',
      'width': 800,
      'height': 600,
      'position': position,
    };

Future<String> _memory(TestUser u, String couple, {String title = 'Kapadokya'}) async {
  final r = await u.client
      .from('memories')
      .insert({'couple_id': couple, 'title': title, 'happened_on': '2025-05-01', 'category': 'trip'})
      .select()
      .single();
  return r['id'] as String;
}

void main() {
  setUpHarness();

  late Couple c;
  setUpAll(() async => c = await linkedCouple('Space'));

  test('memories CRUD by both partners; created_by is stamped server-side', () async {
    final row = await c.a.client
        .from('memories')
        .insert({
          'couple_id': c.id,
          'title': 'İlk buluşma',
          'body': 'Moda sahili',
          'happened_on': '2024-06-01',
          'location_label': 'İstanbul',
          'category': 'date',
          'created_by': c.b.id, // spoof attempt
        })
        .select()
        .single();
    expect(row['created_by'], c.a.id);
    final id = row['id'];
    final seen = await c.b.client.from('memories').select().eq('id', id);
    expect(seen.single['title'], 'İlk buluşma');
    await c.b.client.from('memories').update({'title': 'İlk buluşmamız', 'created_by': c.b.id}).eq('id', id);
    final after = await c.a.client.from('memories').select().eq('id', id).single();
    expect(after['title'], 'İlk buluşmamız');
    expect(after['created_by'], c.a.id, reason: 'created_by is immutable');
    final tl = await c.b.rpc('timeline', {'p_limit': 20}) as List;
    expect(tl.where((e) => e['type'] == 'memory' && e['id'] == id), hasLength(1));
    await c.b.client.from('memories').delete().eq('id', id);
    expect(await c.a.client.from('memories').select().eq('id', id), isEmpty);
  });

  test('memory input validation (title length, date floor)', () async {
    await expectLater(
        c.a.client.from('memories').insert({'couple_id': c.id, 'title': '   ', 'happened_on': '2024-01-01'}),
        throwsA(isA<Object>()));
    await expectLater(
        c.a.client.from('memories').insert({'couple_id': c.id, 'title': 'x', 'happened_on': '1900-01-01'}),
        throwsA(isA<Object>()));
  });

  group('memory_media path must be <couple>/<memory>/<file>', () {
    late String mem;
    late String mem2;
    setUpAll(() async {
      mem = await _memory(c.a, c.id);
      mem2 = await _memory(c.a, c.id, title: 'Başka');
    });

    test('valid path is accepted; created_by stamped', () async {
      final r = await c.a.client.from('memory_media').insert(_media(c.id, mem)).select().single();
      expect(r['created_by'], c.a.id);
      final tl = await c.b.rpc('timeline', {'p_limit': 50}) as List;
      final e = tl.firstWhere((e) => e['id'] == mem);
      expect(e['data']['photo_count'], 1);
      expect(e['data']['cover_path'], r['storage_path']);
    });

    final bad = <String, String Function(String couple, String mem, String mem2)>{
      'path traversal ../': (cp, m, _) => '$cp/$m/../../${uuid()}/${uuid()}/photo1234.jpg',
      'extra segment': (cp, m, _) => '$cp/$m/sub/${uuid()}.jpg',
      'other memory folder': (cp, m, m2) => '$cp/$m2/${uuid()}.jpg',
      'other couple folder': (cp, m, _) => '${uuid()}/$m/${uuid()}.jpg',
      'bad extension': (cp, m, _) => '$cp/$m/${uuid()}.svg',
      'short file name': (cp, m, _) => '$cp/$m/a.jpg',
      'leading slash': (cp, m, _) => '/$cp/$m/${uuid()}.jpg',
      'trailing junk': (cp, m, _) => '$cp/$m/${uuid()}.jpg/',
      'backslash traversal': (cp, m, _) => '$cp/$m/..\\..\\${uuid()}.jpg',
    };
    for (final entry in bad.entries) {
      test('rejects ${entry.key}', () async {
        final path = entry.value(c.id, mem, mem2);
        await expectLater(
            c.a.client.from('memory_media').insert(_media(c.id, mem, path: path)), throwsA(isA<Object>()),
            reason: path);
        expect(await Db.scalar('select count(*) from memory_media where storage_path = @p', {'p': path}), 0);
      });
    }

    test('memory_media rows cannot be updated (path swap)', () async {
      final r = await c.a.client.from('memory_media').insert(_media(c.id, mem2)).select().single();
      final res = await c.a.rest('PATCH', 'memory_media?id=eq.${r['id']}',
          body: {'storage_path': '${c.id}/$mem2/${uuid()}.jpg'});
      expectRefused(res, what: 'update memory_media');
    });

    test('deleting media queues the file for bucket deletion', () async {
      final r = await c.b.client.from('memory_media').insert(_media(c.id, mem2, position: 1)).select().single();
      await c.b.client.from('memory_media').delete().eq('id', r['id']);
      expect(await Db.scalar('select count(*) from media_deletion_queue where storage_path = @p', {'p': r['storage_path']}),
          1);
    });
  });

  test('at most 10 photos per memory', () async {
    final m = await _memory(c.b, c.id, title: 'Çok foto');
    await service.from('memory_media').insert([for (var i = 0; i < 10; i++) _media(c.id, m, position: i)]);
    await expectCode(c.b.client.from('memory_media').insert(_media(c.id, m)), 'too_many_photos');
  });

  test('free photo limit: 50 photos per couple, the 51st fails; premium lifts it', () async {
    final f = await linkedCouple('Photo');
    final rows = <Map<String, dynamic>>[];
    for (var k = 0; k < 5; k++) {
      final m = await _memory(f.a, f.id, title: 'Albüm $k');
      for (var i = 0; i < 10; i++) {
        rows.add(_media(f.id, m, position: i));
      }
    }
    await service.from('memory_media').insert(rows);
    expect(await Db.scalar('select count(*) from memory_media where couple_id = @c::uuid', {'c': f.id}), 50);
    final m = await _memory(f.b, f.id, title: 'Albüm 6');
    await expectCode(f.b.client.from('memory_media').insert(_media(f.id, m)), 'free_limit_reached');
    await grantPremium(f.b);
    await f.b.client.from('memory_media').insert(_media(f.id, m));
    final ins = await f.a.rpc('insights') as Map;
    expect(ins['totals']['photos'], 51);
  });

  test('important dates CRUD; created_by stamped', () async {
    final d = await c.a.client
        .from('important_dates')
        .insert({'couple_id': c.id, 'title': 'Yıldönümü', 'date': '2020-02-14', 'kind': 'anniversary'})
        .select()
        .single();
    expect(d['created_by'], c.a.id);
    final seen = await c.b.client.from('important_dates').select().eq('id', d['id']);
    expect(seen.single['title'], 'Yıldönümü');
    await c.b.client.from('important_dates').update({'title': 'Yıldönümümüz'}).eq('id', d['id']);
    expect((await c.a.client.from('important_dates').select().eq('id', d['id']).single())['title'], 'Yıldönümümüz');
    final ex = await c.b.rpc('export_my_data') as Map;
    expect((ex['important_dates'] as List).map((e) => e['title']), contains('Yıldönümümüz'));
    await c.a.client.from('important_dates').delete().eq('id', d['id']);
    expect(await c.b.client.from('important_dates').select().eq('id', d['id']), isEmpty);
  });

  test('couple settings: whitelisted columns only, valid timezone only', () async {
    await c.a.client.from('couples').update({'long_distance': true, 'relationship_start': '2019-09-09'}).eq('id', c.id);
    final s = await c.b.rpc('get_session_state') as Map;
    expect(s['couple']['long_distance'], true);
    expect(s['couple']['relationship_start'], '2019-09-09');
    await c.a.client.from('couples').update({'timezone': 'Europe/London'}).eq('id', c.id);
    // An invalid zone would break couple_day() for this couple and the
    // hourly notification job for every couple.
    final r = await c.a.rest('PATCH', 'couples?id=eq.${c.id}', body: {'timezone': 'Mars/Olympus_Mons'});
    expectRefused(r, what: 'invalid timezone');
    await c.a.client.from('couples').update({'timezone': tz}).eq('id', c.id);
    expect((await c.b.today())['couple']['timezone'], tz);
  });

  test('relationship_start: direct writes follow the onboarding rule (O-6)', () async {
    final f = await linkedCouple('RelStart');
    // The couple's own calendar day, not the server's.
    Future<String> local(int offset) async => (await Db.scalar(
            "select ((now() at time zone timezone)::date + @o::int)::text from couples where id = @c::uuid",
            {'c': f.id, 'o': offset}))
        as String;
    final tomorrow = await local(1);
    final dayAfter = await local(2);
    for (final bad in [dayAfter, '2999-01-01', '1939-12-31']) {
      final r = await f.a.rest('PATCH', 'couples?id=eq.${f.id}', body: {'relationship_start': bad});
      expectRefused(r, what: 'relationship_start $bad');
      expect(r.message, 'invalid_date', reason: '$r');
    }
    // Also when written together with another whitelisted column.
    expectRefused(await f.b.rest('PATCH', 'couples?id=eq.${f.id}',
        body: {'relationship_start': dayAfter, 'long_distance': true}));
    expect(await Db.scalar('select relationship_start from couples where id = @c::uuid', {'c': f.id}), isNull);
    for (final ok in ['1940-01-01', tomorrow, '2021-06-01']) {
      await f.a.client.from('couples').update({'relationship_start': ok}).eq('id', f.id);
      expect((await f.b.rpc('get_session_state') as Map)['couple']['relationship_start'], ok);
    }
    // A stored date stays valid when other settings change.
    await f.a.client.from('couples').update({'timezone': 'Pacific/Kiritimati', 'long_distance': false}).eq('id', f.id);
    await f.a.client.from('couples').update({'timezone': tz}).eq('id', f.id);
    // complete_onboarding applies the same rule.
    await expectCode(f.a.rpc('complete_onboarding', {'p_display_name': 'X', 'p_relationship_start': dayAfter}),
        'invalid_date');
    await expectCode(f.a.rpc('complete_onboarding', {'p_display_name': 'X', 'p_relationship_start': '1939-12-31'}),
        'invalid_date');
    await f.a.rpc('complete_onboarding', {'p_display_name': 'RelStartA', 'p_relationship_start': tomorrow});
  });

  test('timeline pages by (at, id): rows sharing one instant are neither skipped nor repeated', () async {
    final f = await linkedCouple('TlCursor');
    // 23 memories on one day → 23 timeline rows with the same `at`.
    await service.from('memories').insert([
      for (var i = 0; i < 23; i++) {'couple_id': f.id, 'title': 'Aynı gün $i', 'happened_on': '2024-02-02'},
    ]);
    await service.from('memories').insert({'couple_id': f.id, 'title': 'Daha eski', 'happened_on': '2024-01-01'});
    final all = (await f.a.rpc('timeline', {'p_limit': 100}) as List).cast<Map>();
    expect(all, hasLength(24));
    final seen = <String>[];
    Map? last;
    for (var guard = 0; guard < 20; guard++) {
      final page = (await f.b.rpc('timeline', {
        'p_before': last?['at'],
        'p_before_id': last?['id'],
        'p_limit': 5,
      }) as List)
          .cast<Map>();
      seen.addAll(page.map((e) => e['id'] as String));
      if (page.length < 5) break;
      last = page.last;
    }
    expect(seen, all.map((e) => e['id']).toList(), reason: 'same rows, same order, no gaps, no repeats');
    expect(seen.toSet(), hasLength(24));
    // Without an id the cursor is a plain bound on `at` (older clients and
    // date-positioned reads keep working).
    final tied = all.first['at'];
    final older = (await f.a.rpc('timeline', {'p_before': tied, 'p_limit': 10}) as List).cast<Map>();
    expect(older.map((e) => e['id']), [all.last['id']]);
    // Another couple's cursor reveals nothing.
    final other = await linkedCouple('TlCursorX');
    expect(await other.a.rpc('timeline', {'p_before': tied, 'p_before_id': all[3]['id'], 'p_limit': 10}), isEmpty);
  });

  test('get_today with a bogus timezone falls back instead of poisoning the couple', () async {
    final u = await newUser('TzBogus');
    final t = await u.rpc('get_today', {'p_timezone': 'Not/AZone'}) as Map;
    expect(t['couple']['timezone'], tz);
  });

  test('profiles: own whitelisted columns only', () async {
    await c.a.client.from('profiles').update({'display_name': 'Ayşe K.', 'allow_flirty': true}).eq('id', c.a.id);
    expect((await c.b.rpc('get_session_state') as Map)['partner']['display_name'], 'Ayşe K.');
    final r = await c.a.rest('PATCH', 'profiles?id=eq.${c.a.id}', body: {'onboarded_at': null});
    expectRefused(r, what: 'onboarded_at is not client-writable');
  });

  test('notification prefs and device registration are per user', () async {
    await c.a.client.from('notification_prefs').upsert({'user_id': c.a.id, 'gentle_reminder': true, 'daily_hour': 8});
    expect(await c.b.client.from('notification_prefs').select(), isEmpty);
    await c.a.rpc('register_device', {'p_token': 'tok-${uuid()}', 'p_platform': 'ios', 'p_locale': 'tr'});
    expect(await c.a.client.from('device_tokens').select(), hasLength(1));
    expect(await c.b.client.from('device_tokens').select(), isEmpty);
  });
}
