// Phase 4 surface: the private flirty opt-in (O-11), the Play catalog, saved
// date ideas, export and real Storage uploads (O-8, when the stack runs the
// Storage API).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'support/harness.dart';

Future<Map<String, dynamic>> _session(TestUser u) async =>
    (await u.rpc('get_session_state')) as Map<String, dynamic>;

Future<Map<String, dynamic>> _catalog(TestUser u) async =>
    (await u.rpc('play_catalog')) as Map<String, dynamic>;

List<String> _packIds(Map<String, dynamic> catalog, String game) {
  final g = (catalog['games'] as List).cast<Map>().firstWhere(
    (g) => g['id'] == game,
  );
  return [for (final p in (g['packs'] as List).cast<Map>()) p['id'] as String];
}

Map _pack(Map<String, dynamic> catalog, String game, String pack) {
  final g = (catalog['games'] as List).cast<Map>().firstWhere(
    (g) => g['id'] == game,
  );
  return (g['packs'] as List).cast<Map>().firstWhere((p) => p['id'] == pack);
}

bool get _realStorage {
  final override = Platform.environment['ATCHA_STACK_ENV'];
  for (final p in [if (override != null) override, '../tool/.stack/env', 'tool/.stack/env']) {
    final f = File(p);
    if (f.existsSync()) return f.readAsLinesSync().contains('STORAGE_MODE=api');
  }
  return false;
}

void main() {
  setUpHarness();

  group('O-11: flirty is on by default; each partner\'s choice stays private', () {
    test('profiles no longer carry the preference at all', () async {
      final c = await linkedCouple('O11Col');
      final r = await c.b.rest(
        'GET',
        'profiles?select=id,allow_flirty&id=eq.${c.a.id}',
      );
      expect(r.ok, isFalse, reason: 'column must be gone: $r');
      final w = await c.a.rest(
        'PATCH',
        'profiles?id=eq.${c.a.id}',
        body: {'allow_flirty': true},
      );
      expect(w.ok, isFalse, reason: 'column must be gone: $w');
    });

    test(
      'one side opting out reveals nothing to the partner, through any path',
      () async {
        final c = await linkedCouple('O11One');
        expect((await _session(c.b))['couple']['flirty_enabled'], isTrue,
            reason: 'on by default');
        expect(await c.a.rpc('set_flirty_consent', {'p_allow': false}), isFalse);

        // The partner's session: no per-person flag, the mutual flag now off.
        final b = await _session(c.b);
        expect((b['partner'] as Map).containsKey('allow_flirty'), isFalse);
        expect(b['couple']['flirty_enabled'], isFalse);
        expect(b['allow_flirty'], isTrue, reason: "B's own default");
        // A sees their own choice.
        expect((await _session(c.a))['allow_flirty'], isFalse);

        // The consent table: own row only.
        expect(
          await c.b.select('tone_consents?select=user_id,allow_flirty'),
          isEmpty,
        );
        expect(
          await c.b.select('tone_consents?select=user_id&user_id=eq.${c.a.id}'),
          isEmpty,
        );
        final head = await c.b.rest(
          'HEAD',
          'tone_consents',
          headers: {'Prefer': 'count=exact'},
        );
        expect(head.headers['content-range'], endsWith('/0'));
        expect(await c.a.select('tone_consents?select=allow_flirty'), [
          {'allow_flirty': false},
        ]);

        // No flirty pack anywhere, and starting one is refused the same way.
        expect(
          _packIds(await _catalog(c.b), 't_match'),
          isNot(contains('t_flirty')),
        );
        expect(
          _packIds(await _catalog(c.a), 't_match'),
          isNot(contains('t_flirty')),
        );
        await expectCode(
          c.b.rpc('start_game', {
            'p_game_type': 't_match',
            'p_pack': 't_flirty',
          }),
          'tone_not_enabled',
        );

        // Export holds only the caller's own setting.
        final exportB = await c.b.rpc('export_my_data') as Map;
        expect(exportB['settings']['allow_flirty'], isTrue);
        expect(jsonEncode(exportB), isNot(contains(c.a.id)));
      },
    );

    test('nobody can write the other person\'s consent', () async {
      final c = await linkedCouple('O11Write');
      await c.a.rpc('set_flirty_consent', {'p_allow': false});
      final ins = await c.b.rest(
        'POST',
        'tone_consents',
        body: {'user_id': c.a.id, 'couple_id': c.id, 'allow_flirty': true},
      );
      expect(ins.ok, isFalse);
      final upd = await c.b.rest(
        'PATCH',
        'tone_consents?user_id=eq.${c.b.id}',
        body: {'allow_flirty': true},
      );
      expect(upd.ok && (upd.json as List? ?? const []).isNotEmpty, isFalse);
      // set_flirty_consent has no user parameter: it only ever writes the caller.
      await c.b.rpc('set_flirty_consent', {'p_allow': true});
      expect((await _session(c.a))['allow_flirty'], isFalse);
      expect((await _session(c.a))['couple']['flirty_enabled'], isFalse);
    });

    test(
      'both opting in enables flirty for both; either can switch it off again',
      () async {
        final c = await linkedCouple('O11Both');
        await c.a.rpc('set_flirty_consent', {'p_allow': true});
        expect(await c.b.rpc('set_flirty_consent', {'p_allow': true}), isTrue);
        expect((await _session(c.a))['couple']['flirty_enabled'], isTrue);
        expect((await _session(c.b))['couple']['flirty_enabled'], isTrue);
        expect(_packIds(await _catalog(c.a), 't_match'), contains('t_flirty'));
        final act = await c.a.rpc('start_game', {
          'p_game_type': 't_match',
          'p_pack': 't_flirty',
          'p_client_id': uuid(),
        });
        expect(act, isA<String>());

        expect(
          await c.a.rpc('set_flirty_consent', {'p_allow': false}),
          isFalse,
        );
        expect((await _session(c.b))['couple']['flirty_enabled'], isFalse);
        expect(
          _packIds(await _catalog(c.b), 't_match'),
          isNot(contains('t_flirty')),
        );
      },
    );

    test(
      'a choice belongs to one relationship: a new partner starts from the default',
      () async {
        final c = await linkedCouple('O11Move');
        await c.a.rpc('set_flirty_consent', {'p_allow': false});
        await c.a.rpc('leave_couple');
        await c.a.today();
        expect(
          (await _session(c.a))['allow_flirty'],
          isTrue,
          reason: 'the old opt-out must not follow A into a solo space',
        );

        final d = await newUser('O11MoveD');
        await d.today();
        final code =
            ((await c.a.rpc('create_invite')) as List).first['code'] as String;
        await d.rpc('accept_invite', {'p_code': code});
        expect(
          await d.rpc('set_flirty_consent', {'p_allow': true}),
          isTrue,
          reason: "A's opt-out from the previous couple must not count with D",
        );
        expect((await _session(d))['couple']['flirty_enabled'], isTrue);
      },
    );

    test('an outsider learns nothing about either partner', () async {
      final c = await linkedCouple('O11Out');
      await c.a.rpc('set_flirty_consent', {'p_allow': true});
      final x = await newUser('O11OutX');
      await x.today();
      expect(await x.select('tone_consents?select=user_id'), isEmpty);
      expect(await x.select('profiles?select=id&id=eq.${c.a.id}'), isEmpty);
    });
  });

  group('play_catalog', () {
    late Couple free;
    late Couple prem;
    setUpAll(() async {
      free = await freeCouple('CatFree');
      prem = await linkedCouple('CatPrem');
      await grantPremium(prem.b);
    });

    test(
      'lists game families with packs as counts; premium packs locked for free couples',
      () async {
        final f = await _catalog(free.a);
        expect(f['is_premium'], isFalse);
        expect(f['free_games_per_day'], 2);
        final locked = _pack(f, 't_match', 't_premium');
        expect(locked['locked'], isTrue);
        expect(locked['question_count'], 2);
        expect(_pack(f, 't_match', 't_free')['locked'], isFalse);
        // Counts only: no question text crosses the premium boundary.
        expect(jsonEncode(f), isNot(contains('PREMIUM soru')));

        final p = await _catalog(prem.a);
        expect(p['is_premium'], isTrue);
        expect(_pack(p, 't_match', 't_premium')['locked'], isFalse);
      },
    );

    test('date idea counts follow premium', () async {
      final f = (await _catalog(free.a))['date_ideas'] as Map;
      final p = (await _catalog(prem.a))['date_ideas'] as Map;
      expect(f['locked'], greaterThan(0));
      expect(p['locked'], 0);
      expect(p['available'], (f['available'] as int) + (f['locked'] as int));
    });

    test('needs a session', () async {
      final r = await anonRpc('play_catalog');
      expect(r.ok, isFalse);
    });
  });

  group('saved date ideas', () {
    test(
      'both partners see a saved idea, in the list and on the timeline; unsaving removes it',
      () async {
        final c = await linkedCouple('IdeaBoth');
        expect(
          await c.a.rpc('set_date_idea_saved', {
            'p_idea': 't_idea_free',
            'p_saved': true,
          }),
          isTrue,
        );
        // Idempotent.
        expect(
          await c.a.rpc('set_date_idea_saved', {
            'p_idea': 't_idea_free',
            'p_saved': true,
          }),
          isTrue,
        );
        final rows = await c.b.select(
          'saved_date_ideas?select=idea_id,saved_by',
        );
        expect(rows, [
          {'idea_id': 't_idea_free', 'saved_by': c.a.id},
        ]);
        final tl = (await c.b.rpc('timeline', {'p_limit': 50}) as List)
            .cast<Map>();
        final idea = tl.firstWhere((e) => e['type'] == 'idea');
        expect(idea['data']['idea_id'], 't_idea_free');
        expect(idea['data']['saved_by_me'], isFalse);

        expect(
          await c.b.rpc('set_date_idea_saved', {
            'p_idea': 't_idea_free',
            'p_saved': false,
          }),
          isFalse,
        );
        expect(await c.a.select('saved_date_ideas?select=idea_id'), isEmpty);
        final tl2 = (await c.a.rpc('timeline', {'p_limit': 50}) as List)
            .cast<Map>();
        expect(tl2.where((e) => e['type'] == 'idea'), isEmpty);
      },
    );

    test(
      'a free couple cannot save new ideas (Atcha+ discovery); a premium couple can',
      () async {
        final f = await freeCouple('IdeaFree');
        await expectCode(
          f.a.rpc('set_date_idea_saved', {
            'p_idea': 't_idea_prem',
            'p_saved': true,
          }),
          'premium_required',
        );
        // An unknown id is still unknown for a couple that may save.
        final g = await linkedCouple('IdeaNone');
        await expectCode(
          g.a.rpc('set_date_idea_saved', {
            'p_idea': 'no_such_idea',
            'p_saved': true,
          }),
          'not_found',
        );
        final p = await linkedCouple('IdeaPrem');
        await grantPremium(p.a);
        expect(
          await p.b.rpc('set_date_idea_saved', {
            'p_idea': 't_idea_prem',
            'p_saved': true,
          }),
          isTrue,
        );
      },
    );

    test('direct writes are refused and other couples see nothing', () async {
      final c = await linkedCouple('IdeaIso');
      await c.a.rpc('set_date_idea_saved', {
        'p_idea': 't_idea_free',
        'p_saved': true,
      });
      final ins = await c.a.rest(
        'POST',
        'saved_date_ideas',
        body: {'couple_id': c.id, 'idea_id': 't_idea_free'},
      );
      expect(ins.ok, isFalse);
      final other = await linkedCouple('IdeaIsoX');
      expect(await other.a.select('saved_date_ideas?select=idea_id'), isEmpty);
      final del = await other.a.rest(
        'DELETE',
        'saved_date_ideas?couple_id=eq.${c.id}',
      );
      expect(del.ok && (del.json as List? ?? const []).isNotEmpty, isFalse);
      // The RPC only touches the caller's couple.
      await other.a.rpc('set_date_idea_saved', {
        'p_idea': 't_idea_free',
        'p_saved': false,
      });
      expect(await c.b.select('saved_date_ideas?select=idea_id'), hasLength(1));
      final tl = (await other.a.rpc('timeline', {'p_limit': 50}) as List)
          .cast<Map>();
      expect(tl.where((e) => e['type'] == 'idea'), isEmpty);
    });

    test(
      'solo saves carry over when joining, and unlinking hides them',
      () async {
        final a = await newUser('IdeaSoloA');
        final b = await newUser('IdeaSoloB');
        await a.today();
        await b.rpc('set_date_idea_saved', {
          'p_idea': 't_idea_free',
          'p_saved': true,
        });
        final code =
            ((await a.rpc('create_invite')) as List).first['code'] as String;
        await b.rpc('accept_invite', {'p_code': code});
        expect(await a.select('saved_date_ideas?select=idea_id'), hasLength(1));
        await a.rpc('leave_couple');
        expect(await a.select('saved_date_ideas?select=idea_id'), isEmpty);
        expect(await b.select('saved_date_ideas?select=idea_id'), isEmpty);
      },
    );
  });

  group('export', () {
    test(
      'includes saved ideas, dates and own settings; nothing of another couple',
      () async {
        final c = await linkedCouple('ExpP4');
        await c.a.rpc('set_date_idea_saved', {
          'p_idea': 't_idea_free',
          'p_saved': true,
        });
        await c.a.client.from('important_dates').insert({
          'couple_id': c.id,
          'title': 'Tanıştığımız gün',
          'date': '2020-05-01',
        });
        final other = await linkedCouple('ExpP4X');
        await other.a.client.from('important_dates').insert({
          'couple_id': other.id,
          'title': 'GİZLİ TARİH',
          'date': '2021-01-01',
        });
        final e = await c.b.rpc('export_my_data') as Map;
        expect(
          (e['saved_date_ideas'] as List).single['title'],
          'T ücretsiz fikir',
        );
        expect(
          (e['important_dates'] as List).single['title'],
          'Tanıştığımız gün',
        );
        expect(e['settings'], containsPair('allow_flirty', true));
        expect(jsonEncode(e), isNot(contains('GİZLİ TARİH')));
      },
    );
  });

  group('profile', () {
    test('an onboarded user cannot blank their name', () async {
      final u = await newUser('NameBlank');
      await u.rpc('complete_onboarding', {
        'p_display_name': 'Deniz',
        'p_timezone': tz,
      });
      final r = await u.rest(
        'PATCH',
        'profiles?id=eq.${u.id}',
        body: {'display_name': '   '},
      );
      expect(r.ok, isFalse, reason: '$r');
      final ok = await u.rest(
        'PATCH',
        'profiles?id=eq.${u.id}',
        body: {'display_name': 'Deniz K.'},
      );
      expect(ok.ok, isTrue, reason: '$ok');
    });
  });

  group('game notifications', () {
    Future<List<Map<String, dynamic>>> outbox(String userId) async {
      final rows = await Db.sql(
        'select kind, ref_id::text from notification_outbox where user_id = @u::uuid order by id',
        {'u': userId},
      );
      return [
        for (final r in rows) {'kind': r[0], 'ref': r[1]},
      ];
    }

    test(
      'a round notifies once per turn and once for results, never per item',
      () async {
        final c = await linkedCouple('GameNote');
        await Db.sql(
          'delete from notification_outbox where user_id in (@a::uuid, @b::uuid)',
          {'a': c.a.id, 'b': c.b.id},
        );
        final act =
            await c.a.rpc('start_game', {
                  'p_game_type': 't_match',
                  'p_pack': 't_free',
                  'p_client_id': uuid(),
                })
                as String;
        final items =
            ((await c.a.rpc('get_session', {'p_activity': act}) as Map)['items']
                    as List)
                .cast<Map>();
        expect(items, hasLength(3));
        expect(await outbox(c.b.id), isEmpty, reason: 'opening is not participation');

        for (final (i, item) in items.indexed) {
          await c.b.submit(item['id'] as String, answerFor(item, variant: i));
        }
        expect(await outbox(c.a.id), [
          {'kind': 'game_started', 'ref': act},
          {'kind': 'game_turn', 'ref': act},
        ], reason: 'one activation and one finished turn, never per item');

        for (final (i, item) in items.indexed) {
          await c.a.submit(item['id'] as String, answerFor(item, variant: i));
        }
        expect(await outbox(c.b.id), [
          {'kind': 'game_results', 'ref': act},
        ], reason: 'B already participated: no second activation, one push when every item is open');
      },
    );

    test('the daily question still notifies per answer', () async {
      final c = await linkedCouple('DailyNote');
      await Db.sql('delete from notification_outbox where user_id = @a::uuid', {
        'a': c.a.id,
      });
      final item = (await c.b.today())['item'] as Map;
      await c.b.submit(item['id'] as String, answerFor(item));
      expect((await outbox(c.a.id)).map((r) => r['kind']), [
        'partner_answered',
      ]);
    });
  });

  group('storage (real Storage API)', () {
    final h = http.Client();
    tearDownAll(h.close);

    Future<http.Response> upload(
      TestUser u,
      String path, {
      String type = 'image/jpeg',
    }) => h.post(
      Uri.parse('${env.url}/storage/v1/object/couple-media/$path'),
      headers: {
        'apikey': env.anonKey,
        'Authorization': 'Bearer ${u.accessToken}',
        'Content-Type': type,
      },
      body: Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
    );
    Future<http.Response> read(TestUser u, String path) => h.get(
      Uri.parse(
        '${env.url}/storage/v1/object/authenticated/couple-media/$path',
      ),
      headers: {
        'apikey': env.anonKey,
        'Authorization': 'Bearer ${u.accessToken}',
      },
    );
    Future<http.Response> sign(TestUser u, String path) => h.post(
      Uri.parse('${env.url}/storage/v1/object/sign/couple-media/$path'),
      headers: {
        'apikey': env.anonKey,
        'Authorization': 'Bearer ${u.accessToken}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'expiresIn': 60}),
    );
    Future<http.Response> remove(TestUser u, String path) => h.delete(
      Uri.parse('${env.url}/storage/v1/object/couple-media/$path'),
      headers: {
        'apikey': env.anonKey,
        'Authorization': 'Bearer ${u.accessToken}',
      },
    );

    Future<String> memory(TestUser u, String couple) async =>
        (await u.client
                .from('memories')
                .insert({
                  'couple_id': couple,
                  'title': 'Anı',
                  'happened_on': '2026-09-01',
                })
                .select('id')
                .single())['id']
            as String;

    test(
      'members upload and read; outsiders cannot read, sign, write or delete',
      () async {
        final c = await linkedCouple('StorIso');
        final m = await memory(c.a, c.id);
        final path = '${c.id}/$m/${uuid().replaceAll('-', '')}.jpg';
        expect((await upload(c.a, path)).statusCode, 200);
        expect(
          (await read(c.b, path)).statusCode,
          200,
          reason: 'the partner reads the photo',
        );
        final signed = await sign(c.b, path);
        expect(signed.statusCode, 200);
        final url = (jsonDecode(signed.body) as Map)['signedURL'] as String;
        expect(
          (await h.get(Uri.parse('${env.url}/storage/v1$url'))).statusCode,
          200,
        );

        final x = await linkedCouple('StorIsoX');
        expect((await read(x.a, path)).statusCode, isNot(200));
        expect((await sign(x.a, path)).statusCode, isNot(200));
        final foreign = '${c.id}/$m/${uuid().replaceAll('-', '')}.jpg';
        expect(
          (await upload(x.a, foreign)).statusCode,
          isNot(200),
          reason: 'no uploads into another couple',
        );
        await remove(x.a, path);
        expect(
          (await read(c.a, path)).statusCode,
          200,
          reason: "an outsider's delete must not remove the photo",
        );
      },
    );

    test(
      'uploads must name a memory of the uploader\'s own couple and a safe file name',
      () async {
        final c = await linkedCouple('StorPath');
        final x = await linkedCouple('StorPathX');
        final mine = await memory(c.a, c.id);
        final theirs = await memory(x.a, x.id);
        expect(
          (await upload(
            c.a,
            '${c.id}/$theirs/${uuid().replaceAll('-', '')}.jpg',
          )).statusCode,
          isNot(200),
        );
        expect(
          (await upload(c.a, '${c.id}/$mine/bad.jpg')).statusCode,
          isNot(200),
        );
        expect(
          (await upload(
            c.a,
            '${c.id}/$mine/${uuid().replaceAll('-', '')}.exe',
          )).statusCode,
          isNot(200),
        );
        expect(
          (await upload(
            c.a,
            '${c.id}/${uuid()}/${uuid().replaceAll('-', '')}.jpg',
          )).statusCode,
          isNot(200),
        );
      },
    );

    test(
      'unlinking removes storage access for both partners at once',
      () async {
        final c = await linkedCouple('StorLeave');
        final m = await memory(c.a, c.id);
        final path = '${c.id}/$m/${uuid().replaceAll('-', '')}.jpg';
        expect((await upload(c.b, path)).statusCode, 200);
        await c.a.rpc('leave_couple');
        expect((await read(c.a, path)).statusCode, isNot(200));
        expect((await read(c.b, path)).statusCode, isNot(200));
        expect(
          (await upload(
            c.b,
            '${c.id}/$m/${uuid().replaceAll('-', '')}.jpg',
          )).statusCode,
          isNot(200),
        );
      },
    );

    test('the partner\'s avatar is readable, a stranger\'s is not', () async {
      final c = await linkedCouple('StorAv');
      final x = await newUser('StorAvX');
      final name = '${c.a.id}/${uuid().replaceAll('-', '')}.jpg';
      final up = await h.post(
        Uri.parse('${env.url}/storage/v1/object/avatars/$name'),
        headers: {
          'apikey': env.anonKey,
          'Authorization': 'Bearer ${c.a.accessToken}',
          'Content-Type': 'image/jpeg',
        },
        body: Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
      );
      expect(up.statusCode, 200, reason: up.body);
      Future<int> get(TestUser u) async => (await h.get(
        Uri.parse('${env.url}/storage/v1/object/authenticated/avatars/$name'),
        headers: {
          'apikey': env.anonKey,
          'Authorization': 'Bearer ${u.accessToken}',
        },
      )).statusCode;
      expect(await get(c.b), 200);
      expect(await get(x), isNot(200));
    });
  }, skip: _realStorage ? false : 'Storage API not running (STORAGE_MODE=stub)');
}
