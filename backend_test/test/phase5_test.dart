// Round 4 surface (productization pass): daily formats and rotation, guides,
// custom questions, saved reveals, the post-reveal layer, insights v2, theme
// discovery, richer date ideas and avatars. Every new RPC and table is
// checked for couple isolation, anon access, direct writes, sealed-answer
// leaks, premium gating, O-11, lifecycle and races.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

Future<Map<String, dynamic>> _map(TestUser u, String fn, [Map<String, dynamic>? p]) async =>
    (await u.rpc(fn, p)) as Map<String, dynamic>;

Future<List<Map<String, dynamic>>> _list(TestUser u, String fn, [Map<String, dynamic>? p]) async =>
    ((await u.rpc(fn, p)) as List).cast<Map<String, dynamic>>();

Future<List<Map<String, dynamic>>> _outbox(String userId) async {
  final rows = await Db.sql(
      'select kind, ref_id::text from notification_outbox where user_id = @u::uuid order by id', {'u': userId});
  return [
    for (final r in rows) {'kind': r[0], 'ref': r[1]},
  ];
}

Future<void> _clearOutbox(Couple c) =>
    Db.sql('delete from notification_outbox where user_id in (@a::uuid, @b::uuid)', {'a': c.a.id, 'b': c.b.id});

Future<List<Map>> _items(TestUser u, String activity) async =>
    ((await _map(u, 'get_session', {'p_activity': activity}))['items'] as List).cast<Map>();

Future<void> _answerAll(TestUser u, List<Map> items, {int variant = 0, Map<String, dynamic>? Function(Map)? guess}) async {
  for (final (i, item) in items.indexed) {
    await u.submit(item['id'] as String, answerFor(item, variant: variant + i), prediction: guess?.call(item));
  }
}

/// Marks every daily question of the onboarding run (rank <= 14) as used by
/// [couple] on days long past, so the next pick comes from the rotation.
Future<void> _useOnboardingRun(String couple, {Connection? conn}) async {
  final c = conn ?? await Db.conn;
  final ids = await c.execute(
      "select id from questions where game_type_id is null and daily_rank <= 14 and is_active order by daily_rank, id");
  var back = 200;
  for (final row in ids) {
    await c.execute(
        Sql.named("with a as (insert into activities (couple_id, kind, day) "
            "values (@c::uuid, 'daily', public.couple_day(@c::uuid) - ${back++}) returning id) "
            "select public.add_item(a.id, @c::uuid, 0, @q, 'match', true) from a"),
        parameters: {'c': couple, 'q': row[0]});
  }
}

/// Every timeline row type; without p_types the RPC returns only the four
/// Phase 4 types (N-03).
const _allTypes = ['answer', 'game', 'guide', 'ask', 'memory', 'idea', 'saved'];

const _weekKinds = [
  'check_in', 'question', 'would_you_rather', 'prediction', 'tiny_challenge', 'memory_prompt', 'conversation',
];

/// The presentation the rotation picks for [couple] on [day] (yyyy-mm-dd).
Future<String?> _pickKind(String couple, String day) async => await Db.scalar(
    "select coalesce(q.presentation, 'question')::text from questions q "
    'where q.id = public.pick_daily_question(@c::uuid, @d::date)',
    {'c': couple, 'd': day}) as String?;

Future<String> _nextMonday(String couple) async => await Db.scalar(
    "select (d + ((8 - extract(isodow from d)::int) % 7))::text "
    "from (select public.couple_day(@c::uuid) + 7 as d) t",
    {'c': couple}) as String;

String _addDays(String day, int n) {
  final d = DateTime.parse(day).add(Duration(days: n));
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

bool get _realStorage {
  final override = Platform.environment['ATCHA_STACK_ENV'];
  for (final p in [if (override != null) override, '../tool/.stack/env', 'tool/.stack/env']) {
    final f = File(p);
    if (f.existsSync()) return f.readAsLinesSync().contains('STORAGE_MODE=api');
  }
  return false;
}

/// Starts [guide] for [c] and returns the activity id.
Future<String> _startGuide(TestUser u, String guide, {String? key}) async =>
    await u.rpc('start_guide', {'p_guide': guide, 'p_client_id': key ?? uuid()}) as String;

/// Both partners answer every item of a 1-item text game (t_ptext) → one
/// revealed item, returned.
Future<String> _revealedGameItem(Couple c, {String? game, String? pack}) async {
  final act = await c.a.rpc('start_game', {
    'p_game_type': game ?? 't_match',
    'p_pack': pack ?? 't_free',
    'p_client_id': uuid(),
  }) as String;
  final items = await _items(c.a, act);
  final guess = (Map item) => item['mode'] == 'predict' ? answerFor(item, variant: 1) : null;
  await _answerAll(c.a, items, guess: guess);
  await _answerAll(c.b, items, guess: guess);
  return items.first['id'] as String;
}

void main() {
  setUpHarness();

  // ───────────────────────────────────────────────────────────────────────────
  group('daily formats and rotation', () {
    test('Today and open items carry the presentation kind; the first item is the onboarding run', () async {
      final c = await linkedCouple('DayKind');
      final item = (await c.b.today())['item'] as Map;
      expect(item['presentation'], 'question');
      expect(item['mode'], 'match');
      expect(item['allow_prediction'], isFalse, reason: 'no guesses since 20261008000100_simplify');
      expect(item['follow_up'], isNull, reason: 'nothing to talk about before the reveal');
      expect(await c.b.rpc('open_items'), isEmpty);
    });

    test('after the onboarding run, a weekday pattern rotates the kind (Mon → Sun)', () async {
      final c = await linkedCouple('DayRot');
      await _useOnboardingRun(c.id);
      final monday = await _nextMonday(c.id);
      final picked = [for (var i = 0; i < 7; i++) await _pickKind(c.id, _addDays(monday, i))];
      expect(picked, _weekKinds);
      for (var i = 0; i < 7; i++) {
        expect(await Db.scalar('select public.daily_presentation_for(@d::date)::text', {'d': _addDays(monday, i)}),
            _weekKinds[i]);
      }
    });

    test('the onboarding run is served in rank order before any rotation', () async {
      final c = await linkedCouple('DayOnb');
      final monday = await _nextMonday(c.id);
      // Fresh couple (the get_today in linkedCouple used t_daily_text): the
      // next pick is the next-ranked onboarding item, whatever the weekday.
      for (var i = 0; i < 7; i++) {
        expect(await Db.scalar('select public.pick_daily_question(@c::uuid, @d::date)',
            {'c': c.id, 'd': _addDays(monday, i)}), 't_daily_choice');
      }
    });

    test('a solo space never gets a tiny challenge ("do this together") ', () async {
      final u = await newUser('DaySolo');
      final couple = (await u.today())['couple']['id'] as String;
      await _useOnboardingRun(couple);
      final friday = _addDays(await _nextMonday(couple), 4);
      expect(await _pickKind(couple, friday), isNot('tiny_challenge'));
      final c = await linkedCouple('DayDuo');
      await _useOnboardingRun(c.id);
      expect(await _pickKind(c.id, friday), 'tiny_challenge');
    });

    test('ensure_daily snapshots the kind; no day asks for a guess any more', () async {
      final c = await linkedCouple('DaySnap');
      final conn = await Db.open();
      try {
        await conn.execute('begin');
        await _useOnboardingRun(c.id, conn: conn);
        await conn.execute(Sql.named(
            "delete from activities where couple_id = @c::uuid and kind = 'daily' and day = public.couple_day(@c::uuid)"),
            parameters: {'c': c.id});
        final act = (await conn.execute(Sql.named('select public.ensure_daily(@c::uuid)::text'), parameters: {'c': c.id}))
            .single[0];
        final r = await conn.execute(Sql.named('''
          select i.presentation::text, i.mode::text, i.allow_prediction, public.daily_presentation_for(public.couple_day(@c::uuid))::text,
                 (select coalesce(q.presentation, 'question')::text from questions q where q.id = i.question_id)
          from activity_items i where i.activity_id = @a::uuid'''), parameters: {'c': c.id, 'a': act});
        final row = r.single;
        expect(row[0], row[3], reason: 'today\'s weekday kind');
        expect(row[0], row[4], reason: 'snapshot equals the catalog row');
        expect(row[1], 'match');
        expect(row[2], false);
      } finally {
        await conn.execute('rollback');
        await conn.close();
      }
    });

    test('O-11: a flirty daily item needs both partners; one side opting in changes nothing', () async {
      final c = await linkedCouple('DayO11');
      await optOutFlirty(c);
      await c.a.rpc('set_flirty_consent', {'p_allow': true});
      Future<Object?> pickOnlyFlirty() async {
        final conn = await Db.open();
        try {
          await conn.execute('begin');
          await conn.execute(
              "update questions set is_active = false where game_type_id is null and daily_rank is not null and id <> 't_daily_flirty'");
          return (await conn.execute(Sql.named('select public.pick_daily_question(@c::uuid)'), parameters: {'c': c.id}))
              .single[0];
        } finally {
          await conn.execute('rollback');
          await conn.close();
        }
      }

      expect(await pickOnlyFlirty(), isNull, reason: 'one-sided consent');
      await c.b.rpc('set_flirty_consent', {'p_allow': true});
      expect(await pickOnlyFlirty(), 't_daily_flirty', reason: 'mutual consent');
      await c.a.rpc('set_flirty_consent', {'p_allow': false});
      expect(await pickOnlyFlirty(), isNull, reason: 'either side can switch it off');
    });

    test('the follow-up prompt arrives only after the reveal, never on activity_items', () async {
      final c = await linkedCouple('DayFollow');
      final item = (await c.a.today())['item'] as Map;
      expect(item['id'], isNotNull);
      final id = item['id'] as String;
      await c.a.submit(id, {'text': 'a'});
      expect(((await c.a.today())['item'] as Map)['follow_up'], isNull);
      expect(((await c.b.today())['item'] as Map)['follow_up'], isNull);
      final raw = await c.b.rest('GET', 'activity_items?id=eq.$id');
      expect(raw.body, isNot(contains('SONRA KONUŞ')));
      await c.b.submit(id, {'text': 'b'});
      expect(((await c.a.today())['item'] as Map)['follow_up'], {'tr': 'T SONRA KONUŞ', 'en': 'T TALK LATER'});
      expect((await _map(c.b, 'item_outcome', {'p_item': id}))['follow_up']['tr'], 'T SONRA KONUŞ');
      final x = await linkedCouple('DayFollowX');
      expect(await x.a.rpc('item_outcome', {'p_item': id}), isNull);
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('guides', () {
    late Couple free;
    late Couple prem;
    setUpAll(() async {
      free = await freeCouple('GdFree');
      await optOutFlirty(free);
      prem = await linkedCouple('GdPrem');
      await grantPremium(prem.a);
    });

    Map _guide(Map catalog, String id) =>
        (catalog['guides'] as List).cast<Map>().firstWhere((g) => g['id'] == id);
    List<String> ids(Map catalog) => [for (final g in (catalog['guides'] as List).cast<Map>()) g['id'] as String];

    test('catalog: metadata and counts only; premium locked for free couples; flirty absent', () async {
      final f = await _map(free.a, 'guide_catalog');
      expect(f['is_premium'], isFalse);
      // 1.0.3: after the preview, new Keşfet guides need Atcha+; the catalog
      // still shows what exists (metadata and counts, never bodies).
      expect(_guide(f, 't_guide_free')['locked'], isTrue);
      expect(_guide(f, 't_guide_free')['step_count'], 4);
      expect(_guide(f, 't_guide_free')['answer_count'], 2);
      expect(_guide(f, 't_guide_prem')['locked'], isTrue);
      expect(_guide(f, 't_guide_prem')['intro']['tr'], 'T premium giriş', reason: 'intro is the public teaser');
      expect(ids(f), isNot(contains('t_guide_flirty')));
      expect(jsonEncode(f), isNot(contains('GİZLİ')), reason: 'no premium step text in the catalog');
      expect(jsonEncode(f), isNot(contains('"steps"')));
      final p = await _map(prem.b, 'guide_catalog');
      expect(p['is_premium'], isTrue);
      expect(_guide(p, 't_guide_prem')['locked'], isFalse);
      expect(_guide(p, 't_guide_free')['locked'], isFalse);
    });

    test('premium guide bodies are unreadable for a free couple through every path', () async {
      final u = free.a;
      await expectCode(u.rpc('get_guide', {'p_guide': 't_guide_prem'}), 'premium_required');
      await expectCode(u.rpc('start_guide', {'p_guide': 't_guide_prem', 'p_client_id': uuid()}), 'premium_required');
      expect(await u.select('guides?id=eq.t_guide_prem'), isEmpty);
      expect((await u.select('guides?select=id')).map((r) => r['id']), isNot(contains('t_guide_prem')));
      final head = await u.rest('HEAD', 'guides?id=eq.t_guide_prem', headers: {'Prefer': 'count=exact'});
      expect(head.headers['content-range'], endsWith('/0'));
      final probe = await u.rest('GET', 'guides?steps=cs.${Uri.encodeComponent('[{"kind":"read"}]')}&select=id');
      expect(probe.body, isNot(contains('t_guide_prem')));
      // The premium couple's started session is couple-private as well.
      final act = await _startGuide(prem.a, 't_guide_prem');
      expect(await u.select('activities?id=eq.$act'), isEmpty);
      expect(await u.select('activities?guide_id=eq.t_guide_prem&select=guide_steps'), isEmpty);
      await expectCode(u.rpc('get_session', {'p_activity': act}), 'not_found');
      final dump = [
        await u.rpc('pack_catalog'),
        await u.rpc('timeline', {'p_types': _allTypes, 'p_limit': 100}),
        await u.rpc('list_sessions', {'p_kind': 'guide'}),
        await u.rpc('export_my_data'),
      ].toString();
      expect(dump, isNot(contains('GİZLİ')));
      // The premium couple reads it.
      expect(((await _map(prem.b, 'get_guide', {'p_guide': 't_guide_prem'}))['steps'] as List), hasLength(3));
      expect(await prem.b.select('guides?id=eq.t_guide_prem&select=id'), hasLength(1));
    });

    test('get_guide returns the steps with their positions; unknown ids are not_found', () async {
      await expectCode(free.b.rpc('get_guide', {'p_guide': 't_guide_free'}), 'premium_required');
      final g = await _map(prem.b, 'get_guide', {'p_guide': 't_guide_free'});
      final steps = (g['steps'] as List).cast<Map>();
      expect(steps.map((s) => s['position']), [0, 1, 2, 3]);
      expect(steps.map((s) => s['kind']), ['read', 'answer', 'together', 'answer']);
      expect(steps[2]['timer_seconds'], 60);
      await expectCode(prem.b.rpc('get_guide', {'p_guide': 'no_such_guide'}), 'not_found');
      await expectCode(prem.b.rpc('start_guide', {'p_guide': 'no_such_guide', 'p_client_id': uuid()}), 'not_found');
    });

    test('O-11: a flirty guide stays hidden until both opt in, through every path', () async {
      final c = await linkedCouple('GdO11');
      await optOutFlirty(c);
      await c.a.rpc('set_flirty_consent', {'p_allow': true});
      for (final u in [c.a, c.b]) {
        expect(ids(await _map(u, 'guide_catalog')), isNot(contains('t_guide_flirty')));
        await expectCode(u.rpc('get_guide', {'p_guide': 't_guide_flirty'}), 'tone_not_enabled');
        await expectCode(u.rpc('start_guide', {'p_guide': 't_guide_flirty', 'p_client_id': uuid()}), 'tone_not_enabled');
        expect(await u.select('guides?id=eq.t_guide_flirty'), isEmpty);
        final head = await u.rest('HEAD', 'guides?tone=eq.flirty', headers: {'Prefer': 'count=exact'});
        expect(head.headers['content-range'], endsWith('/0'));
      }
      await c.b.rpc('set_flirty_consent', {'p_allow': true});
      expect(ids(await _map(c.b, 'guide_catalog')), contains('t_guide_flirty'));
      expect(await c.a.select('guides?id=eq.t_guide_flirty&select=id'), hasLength(1));
      expect(await _startGuide(c.a, 't_guide_flirty'), isA<String>());
    });

    test('needs a partner; anon cannot call anything', () async {
      final solo = await newUser('GdSolo');
      await solo.today();
      await expectCode(solo.rpc('start_guide', {'p_guide': 't_guide_free', 'p_client_id': uuid()}), 'partner_required');
      for (final fn in ['guide_catalog', 'get_guide', 'start_guide']) {
        expectRefused(await anonRpc(fn, {if (fn != 'guide_catalog') 'p_guide': 't_guide_free'}), what: fn);
      }
    });

    test('a guide round: answer steps become items, sealed until both answered, one push per turn', () async {
      final c = await linkedCouple('GdFlow');
      await _clearOutbox(c);
      final act = await _startGuide(c.a, 't_guide_free');
      expect(await _outbox(c.b.id), isEmpty, reason: 'opening is not participation');
      final s = await _map(c.b, 'get_session', {'p_activity': act});
      expect(s['kind'], 'guide');
      expect(s['guide_id'], 't_guide_free');
      expect(s['guide']['art'], 'coffee');
      final steps = (s['steps'] as List).cast<Map>();
      final items = (s['items'] as List).cast<Map>();
      expect(items.map((i) => i['position']), [1, 3], reason: 'item position = step index');
      expect(items.map((i) => i['presentation']), [null, null]);
      expect(steps.where((st) => st['kind'] == 'answer').map((st) => st['item_id']), [for (final i in items) i['id']]);
      expect(steps.where((st) => st['kind'] != 'answer').every((st) => st['item_id'] == null), isTrue);

      final secret = 'GUIDE-SEALED-$runId';
      await c.a.submit(items[0]['id'] as String, {'text': secret});
      await c.a.submit(items[1]['id'] as String, answerFor(items[1]));
      expect(await _outbox(c.b.id), [
        {'kind': 'guide_started', 'ref': act},
        {'kind': 'guide_turn', 'ref': act},
      ], reason: 'one activation on the first answer and one when A finished, none per item');
      final dump = [
        await c.b.rpc('get_session', {'p_activity': act}),
        await c.b.select('answers?item_id=eq.${items[0]['id']}'),
        await c.b.rpc('list_sessions', {'p_kind': 'guide'}),
        await c.b.rpc('timeline', {'p_types': _allTypes, 'p_limit': 100}),
        await c.b.rpc('insights_overview'),
      ].toString();
      expect(dump, isNot(contains(secret)));
      await expectCode(c.b.rpc('react', {'p_item': items[0]['id'], 'p_kind': 'heart'}), 'not_found');

      await c.b.submit(items[0]['id'] as String, {'text': 'b'});
      await c.b.submit(items[1]['id'] as String, answerFor(items[1], variant: 1));
      expect(await _outbox(c.a.id), [
        {'kind': 'guide_results', 'ref': act},
      ]);
      final done = await _map(c.a, 'get_session', {'p_activity': act});
      expect(done['completed_at'], isNotNull);
      expect(((done['items'] as List).first as Map)['outcome'], isNotNull);
      expect(await c.b.select('answers?item_id=eq.${items[0]['id']}&select=user_id'), hasLength(2));
      final tl = (await _list(c.b, 'timeline', {'p_types': _allTypes, 'p_limit': 50})).where((e) => e['type'] == 'guide').toList();
      expect(tl.single['id'], act);
      expect(tl.single['data']['guide_id'], 't_guide_free');
      expect(tl.single['data']['title']['tr'], 'T rehber');
      final sessions = await _list(c.a, 'list_sessions', {'p_kind': 'guide'});
      expect(sessions.single['id'], act);
      expect(sessions.single['guide']['art'], 'coffee');
      expect((await _list(c.a, 'list_sessions')).where((s) => s['id'] == act), isEmpty,
          reason: 'the default list is still game rounds only');
      final cat = await _map(c.a, 'guide_catalog');
      expect(_guide(cat, 't_guide_free')['completed_count'], 1);
      expect(_guide(cat, 't_guide_free')['active_session'], isNull);
    });

    test('another couple can neither read nor touch a guide session', () async {
      final c = await linkedCouple('GdIso');
      final act = await _startGuide(c.a, 't_guide_free');
      final item = (await _items(c.a, act)).first['id'] as String;
      final x = await linkedCouple('GdIsoX');
      await expectCode(x.a.rpc('get_session', {'p_activity': act}), 'not_found');
      await expectCode(x.a.submit(item, {'text': 'x'}), 'not_found');
      expect(await x.a.select('activity_items?id=eq.$item'), isEmpty);
      expect(_guide(await _map(x.a, 'guide_catalog'), 't_guide_free')['active_session'], isNull);
      expect(await x.a.rpc('list_sessions', {'p_kind': 'guide'}), isEmpty);
    });

    test('idempotent by client id, also when two taps race; keys never cross couples or kinds', () async {
      final c = await linkedCouple('GdKey');
      final key = uuid();
      final first = await _startGuide(c.a, 't_guide_free', key: key);
      expect(await _startGuide(c.b, 't_guide_free', key: key), first);
      final raceKey = uuid();
      final raced = await Future.wait([
        _startGuide(c.a, 't_guide_free', key: raceKey),
        _startGuide(c.b, 't_guide_free', key: raceKey),
        _startGuide(c.a, 't_guide_free', key: raceKey),
      ]);
      expect(raced.toSet(), hasLength(1), reason: 'one activity, no raw 23505');
      expect(await Db.scalar('select count(*) from activities where client_id = @k::uuid', {'k': raceKey}), 1);
      final x = await linkedCouple('GdKeyX');
      await expectCode(x.a.rpc('start_guide', {'p_guide': 't_guide_free', 'p_client_id': key}), 'invalid_request');
      await expectCode(c.a.rpc('start_game', {'p_game_type': 't_match', 'p_client_id': key}), 'invalid_request');
    });

    test('a started premium guide stays readable after premium lapses (snapshot); new ones need premium', () async {
      final c = await linkedCouple('GdLapse');
      await grantPremium(c.a);
      final act = await _startGuide(c.b, 't_guide_prem');
      await Db.sql("update purchases set expires_at = now() - interval '1 minute' where user_id = @u::uuid", {'u': c.a.id});
      await endPreview(c.id);
      final s = await _map(c.b, 'get_session', {'p_activity': act});
      expect(jsonEncode(s['steps']), contains('T PREMIUM REHBER GİZLİ OKUMA'));
      expect(await c.b.select('guides?id=eq.t_guide_prem'), isEmpty);
      await expectCode(c.b.rpc('start_guide', {'p_guide': 't_guide_prem', 'p_client_id': uuid()}), 'premium_required');
    });

    test('rate limited per couple day', () async {
      final c = await linkedCouple('GdRate');
      await Db.sql('''
        insert into activities (couple_id, kind, guide_id, created_by)
        select @c::uuid, 'guide', 't_guide_free', @u::uuid from generate_series(1, public.guide_starts_per_day())''',
          {'c': c.id, 'u': c.a.id});
      await expectCode(c.a.rpc('start_guide', {'p_guide': 't_guide_free', 'p_client_id': uuid()}), 'rate_limited');
    });

    test('direct writes are refused', () async {
      final u = prem.a;
      expectRefused(await u.rest('POST', 'guides', body: {
        'id': 't_evil_guide', 'category': 'ritual', 'title': {'tr': 'x', 'en': 'x'}, 'subtitle': {'tr': 'x'},
        'intro': {'tr': 'x'}, 'minutes': 5, 'art': 'coffee', 'steps': [],
      }));
      expectNoData(await u.rest('PATCH', 'guides?id=eq.t_guide_free', body: {'is_premium': true}));
      expectNoData(await u.rest('DELETE', 'guides?id=eq.t_guide_free'));
      expect(await Db.scalar("select is_premium from guides where id = 't_guide_free'"), isFalse);
      expectRefused(await u.rest('POST', 'activities',
          body: {'couple_id': prem.id, 'kind': 'guide', 'guide_id': 't_guide_prem'}));
    });

    test('invalid step lists are refused by the catalog constraint', () async {
      Future<String?> bad(String steps) async {
        try {
          await Db.sql("insert into guides (id, category, title, subtitle, intro, minutes, art, steps) values "
              "('t_bad_guide', 'ritual', '{\"tr\":\"x\",\"en\":\"x\"}', '{\"tr\":\"x\"}', '{\"tr\":\"x\"}', 5, 'coffee', @s::jsonb)",
              {'s': steps});
          await Db.sql("delete from guides where id = 't_bad_guide'");
          return null;
        } on ServerException catch (e) {
          return e.code;
        }
      }

      const read = '{"kind":"read","body":{"tr":"a","en":"a"}}';
      const answer = '{"kind":"answer","prompt":{"tr":"a","en":"a"},"format":"text"}';
      expect(await bad('[$read,$read,$read]'), '23514', reason: 'no answer step');
      expect(await bad('[$read,$answer]'), '23514', reason: 'fewer than 3 steps');
      expect(await bad('[$read,$answer,{"kind":"answer","prompt":{"tr":"a"},"format":"text"}]'), '23514', reason: 'no English');
      expect(await bad('[$read,$answer,{"kind":"answer","prompt":{"tr":"a","en":"a"},"format":"binary",'
          '"options":[{"id":"a","label":{"tr":"a","en":"a"}}]}]'), '23514', reason: 'binary needs two options');
      expect(await bad('[$read,$answer,{"kind":"dance","body":{"tr":"a","en":"a"}}]'), '23514');
      expect(await bad('[$read,$answer,{"kind":"answer","prompt":{"tr":"a","en":"a"},"format":"choice","options":{"a":1}}]'),
          '23514', reason: 'options must be an array (refused, not an error)');
      expect(await bad('{"kind":"read"}'), '23514', reason: 'steps must be an array');
      expect(await bad('[$read,$answer,$read]'), isNull, reason: 'positive control');
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('custom questions', () {
    late Couple c;
    setUpAll(() async {
      c = await linkedCouple('AskP');
      await grantPremium(c.b);
    });

    test('premium only, and only with a partner', () async {
      final f = await freeCouple('AskFree');
      await expectCode(f.a.rpc('ask_partner', {'p_prompt': 'Bugün seni ne güldürdü?'}), 'premium_required');
      final solo = await newUser('AskSolo');
      await solo.today();
      await expectCode(solo.rpc('ask_partner', {'p_prompt': 'Bugün seni ne güldürdü?'}), 'partner_required');
      expectRefused(await anonRpc('ask_partner', {'p_prompt': 'Bugün seni ne güldürdü?'}));
    });

    test('length-limited, no HTML, valid options only', () async {
      Future<void> bad(Map<String, dynamic> p) => expectCode(c.a.rpc('ask_partner', p), 'invalid_request');
      await bad({'p_prompt': 'hi'});
      await bad({'p_prompt': '   \n\t  '});
      await bad({'p_prompt': 'x' * 201});
      await bad({'p_prompt': 'Sence <b>ben</b> haklı mıyım?'});
      await bad({'p_prompt': 'Hangisi > diğeri?'});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'scale'});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'who'});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': ['Tek']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': ['a', 'b', 'c', 'd', 'e']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': ['Deniz', 'deniz']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': ['Deniz', '<i>Dağ</i>']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': ['Deniz', '']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': ['Deniz', 'x' * 61]});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'binary', 'p_options': ['a', 'b', 'c']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'text', 'p_options': ['a', 'b']});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': {'a': 'b'}});
      await bad({'p_prompt': 'Hangisi?', 'p_format': 'choice', 'p_options': [1, 2]});
    });

    test('both answer, sealed until the reveal; pushes once per step; timeline after the reveal', () async {
      await _clearOutbox(c);
      final r = await _map(c.a, 'ask_partner', {
        'p_prompt': '  Bu hafta seni en çok\nne mutlu etti?  ',
        'p_client_id': uuid(),
      });
      final item = r['item_id'] as String;
      final row = (await c.b.select('activity_items?id=eq.$item&select=prompt,format,options,presentation')).single;
      expect(row['prompt'], {'tr': 'Bu hafta seni en çok ne mutlu etti?', 'en': 'Bu hafta seni en çok ne mutlu etti?'});
      expect(row['format'], 'text');
      expect(await _outbox(c.b.id), [
        {'kind': 'question_asked', 'ref': item},
      ]);
      final secret = 'ASK-SEALED-$runId';
      await c.a.submit(item, {'text': secret});
      expect(await _outbox(c.b.id), hasLength(1), reason: 'the asker answering adds no second push');
      final open = await _list(c.b, 'list_sessions', {'p_kind': 'custom'});
      expect(open.single['item']['id'], item);
      expect(open.single['item']['partner_answered'], isTrue);
      expect(open.single['created_by_me'], isFalse);
      expect([
        await c.b.select('answers?item_id=eq.$item'),
        await c.b.rpc('timeline', {'p_types': _allTypes, 'p_limit': 100}),
        await c.b.rpc('get_session', {'p_activity': r['activity_id']}),
        await c.b.rpc('insights_overview'),
      ].toString(), isNot(contains(secret)));
      expect((await _list(c.b, 'timeline', {'p_types': _allTypes, 'p_limit': 100})).where((e) => e['type'] == 'ask'), isEmpty);
      await c.b.submit(item, {'text': 'b answer'});
      expect(await _outbox(c.a.id), [
        {'kind': 'reveal_ready', 'ref': item},
      ]);
      final ask = (await _list(c.a, 'timeline', {'p_types': _allTypes, 'p_limit': 100})).firstWhere((e) => e['type'] == 'ask');
      expect(ask['id'], item);
      expect(ask['data']['asked_by_me'], isTrue);
      expect(await c.b.select('answers?item_id=eq.$item&select=user_id'), hasLength(2));
    });

    test('when the partner answers first, the asker hears about it once', () async {
      await _clearOutbox(c);
      final r = await _map(c.b, 'ask_partner', {
        'p_prompt': 'Hangisi?',
        'p_format': 'choice',
        'p_options': ['Deniz', 'Dağ', 'Şehir'],
      });
      final item = r['item_id'] as String;
      final row = (await c.a.select('activity_items?id=eq.$item&select=options')).single;
      expect(row['options'], [
        {'id': 'a', 'label': {'tr': 'Deniz', 'en': 'Deniz'}},
        {'id': 'b', 'label': {'tr': 'Dağ', 'en': 'Dağ'}},
        {'id': 'c', 'label': {'tr': 'Şehir', 'en': 'Şehir'}},
      ]);
      await c.a.submit(item, {'choice': 'b'});
      expect(await _outbox(c.b.id), [
        {'kind': 'question_answered', 'ref': item},
      ]);
      await c.b.submit(item, {'choice': 'b'});
      expect((await _outbox(c.a.id)).map((e) => e['kind']), ['question_asked', 'reveal_ready']);
      expect((await _map(c.a, 'item_outcome', {'p_item': item}))['same'], isTrue);
    });

    test('idempotent and race-safe by client id', () async {
      final key = uuid();
      final runs = await Future.wait([
        for (var i = 0; i < 3; i++) _map(i.isEven ? c.a : c.b, 'ask_partner', {'p_prompt': 'Yarış sorusu?', 'p_client_id': key}),
      ]);
      expect(runs.map((r) => r['item_id']).toSet(), hasLength(1));
      expect(await Db.scalar('select count(*) from activities where client_id = @k::uuid', {'k': key}), 1);
      final x = await linkedCouple('AskKeyX');
      await grantPremium(x.a);
      await expectCode(x.a.rpc('ask_partner', {'p_prompt': 'Başka çift?', 'p_client_id': key}), 'invalid_request');
    });

    test('at most 10 per couple day', () async {
      final d = await linkedCouple('AskRate');
      await grantPremium(d.a);
      for (var i = 0; i < 10; i++) {
        await d.a.rpc('ask_partner', {'p_prompt': 'Soru numarası $i?', 'p_client_id': uuid()});
      }
      await expectCode(d.b.rpc('ask_partner', {'p_prompt': 'On birinci?', 'p_client_id': uuid()}), 'rate_limited');
    });

    test('another couple sees nothing and cannot answer', () async {
      final r = await _map(c.a, 'ask_partner', {'p_prompt': 'GİZLİ ÇİFT SORUSU?'});
      final x = await linkedCouple('AskIso');
      await expectCode(x.a.submit(r['item_id'] as String, {'text': 'x'}), 'not_found');
      await expectCode(x.a.rpc('get_session', {'p_activity': r['activity_id']}), 'not_found');
      expect([
        await x.a.select('activity_items?id=eq.${r['item_id']}'),
        await x.a.rpc('list_sessions', {'p_kind': 'custom'}),
        await x.a.rpc('timeline', {'p_types': _allTypes, 'p_limit': 100}),
      ].toString(), isNot(contains('GİZLİ ÇİFT SORUSU')));
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('saved reveals', () {
    test('only revealed items of your own couple can be saved; both partners see them', () async {
      final c = await linkedCouple('SaveBoth');
      final daily = (await c.a.today())['item'] as Map;
      final id = daily['id'] as String;
      await c.a.submit(id, {'text': 'A says'});
      await expectCode(c.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true}), 'not_found');
      await c.b.submit(id, {'text': 'B says'});
      expect(await c.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true}), isTrue);
      expect(await c.b.rpc('set_item_saved', {'p_item': id, 'p_saved': true}), isTrue, reason: 'idempotent');
      final rows = await _list(c.b, 'list_saved_items');
      expect(rows, hasLength(1));
      final s = rows.single;
      expect(s['item_id'], id);
      expect(s['kind'], 'daily');
      expect(s['presentation'], 'question');
      expect(s['saved_by_me'], isFalse);
      expect(s['mine']['value'], {'text': 'B says'});
      expect(s['partner']['value'], {'text': 'A says'});
      expect(s['outcome'], isNotNull);
      expect((await c.a.select('saved_items?select=item_id,saved_by')).single, {'item_id': id, 'saved_by': c.a.id});
      final tl = (await _list(c.b, 'timeline', {'p_types': _allTypes, 'p_limit': 50})).where((e) => e['type'] == 'saved').single;
      expect(tl['data']['item_id'], id);
      expect(tl['data']['saved_by_me'], isFalse);
      final export = await _map(c.a, 'export_my_data');
      expect((export['saved_items'] as List).single['partner'], {'text': 'B says'});
      expect(await c.b.rpc('set_item_saved', {'p_item': id, 'p_saved': false}), isFalse);
      expect(await c.a.rpc('list_saved_items'), isEmpty);
      expect((await _list(c.a, 'timeline', {'p_types': _allTypes, 'p_limit': 50})).where((e) => e['type'] == 'saved'), isEmpty);
    });

    test('works for game, guide and custom items', () async {
      final c = await linkedCouple('SaveKinds');
      await grantPremium(c.a);
      final game = await _revealedGameItem(c);
      final act = await _startGuide(c.a, 't_guide_free');
      final gitems = await _items(c.a, act);
      await _answerAll(c.a, gitems);
      await _answerAll(c.b, gitems);
      final ask = await _map(c.b, 'ask_partner', {'p_prompt': 'Kaydedilecek soru?'});
      await c.a.submit(ask['item_id'] as String, {'text': 'a'});
      await c.b.submit(ask['item_id'] as String, {'text': 'b'});
      for (final id in [game, gitems.first['id'] as String, ask['item_id'] as String]) {
        expect(await c.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true}), isTrue);
      }
      final kinds = (await _list(c.b, 'list_saved_items')).map((r) => r['kind']).toSet();
      expect(kinds, {'game', 'guide', 'custom'});
    });

    test('keyset pages (saved_at, id) neither skip nor repeat', () async {
      final c = await linkedCouple('SavePage');
      await grantPremium(c.a);
      final saved = <String>[];
      for (var i = 0; i < 5; i++) {
        final ask = await _map(c.a, 'ask_partner', {'p_prompt': 'Sayfa sorusu $i?'});
        await c.a.submit(ask['item_id'] as String, {'text': 'a'});
        await c.b.submit(ask['item_id'] as String, {'text': 'b'});
        await c.b.rpc('set_item_saved', {'p_item': ask['item_id'], 'p_saved': true});
        saved.add(ask['item_id'] as String);
      }
      // Same instant for every row: the id tie-break must carry the cursor.
      await Db.sql("update saved_items set saved_at = '2026-01-01T00:00:00Z' where couple_id = @c::uuid", {'c': c.id});
      final seen = <String>[];
      String? at;
      String? id;
      while (true) {
        final page = await _list(c.a, 'list_saved_items', {'p_before': at, 'p_before_id': id, 'p_limit': 2});
        if (page.isEmpty) break;
        seen.addAll(page.map((r) => r['item_id'] as String));
        at = page.last['saved_at'] as String;
        id = page.last['id'] as String;
      }
      expect(seen.toSet(), saved.toSet());
      expect(seen, hasLength(5));
    });

    test('isolation: direct writes refused, other couples see and save nothing', () async {
      final c = await linkedCouple('SaveIso');
      final id = await _revealedGameItem(c);
      await c.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true});
      final x = await linkedCouple('SaveIsoX');
      await expectCode(x.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true}), 'not_found');
      await expectCode(x.a.rpc('set_item_saved', {'p_item': id, 'p_saved': false}), 'not_found');
      expect(await x.a.select('saved_items?select=id'), isEmpty);
      expect(await x.a.rpc('list_saved_items'), isEmpty);
      final head = await x.a.rest('HEAD', 'saved_items', headers: {'Prefer': 'count=exact'});
      expect(head.headers['content-range'], endsWith('/0'));
      expectRefused(await c.a.rest('POST', 'saved_items', body: {'couple_id': c.id, 'item_id': id}));
      expectRefused(await x.a.rest('POST', 'saved_items', body: {'couple_id': c.id, 'item_id': id}));
      expectNoData(await x.a.rest('DELETE', 'saved_items?couple_id=eq.${c.id}'));
      final del = await c.b.rest('DELETE', 'saved_items?item_id=eq.$id');
      expect(del.ok && (del.json as List? ?? const []).isNotEmpty, isFalse);
      expect(await c.b.select('saved_items?select=id'), hasLength(1));
      expectRefused(await anonRpc('list_saved_items'));
      expectRefused(await anonRpc('set_item_saved', {'p_item': id, 'p_saved': true}));
    });

    test('concurrent saves end in one row and never surface a raw error', () async {
      final c = await linkedCouple('SaveRace');
      final id = await _revealedGameItem(c);
      final results = await Future.wait([
        for (var i = 0; i < 6; i++) (i.isEven ? c.a : c.b).rpc('set_item_saved', {'p_item': id, 'p_saved': true}),
      ]);
      expect(results.every((r) => r == true), isTrue);
      expect(await Db.scalar('select count(*) from saved_items where item_id = @i::uuid', {'i': id}), 1);
    });

    test('lifecycle: unlinking hides them, restoring brings them back, a new partner never sees them', () async {
      final c = await linkedCouple('SaveLife');
      final id = await _revealedGameItem(c);
      await c.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true});
      await c.b.rpc('leave_couple');
      for (final u in [c.a, c.b]) {
        expect(await u.rpc('list_saved_items'), isEmpty);
        expect(await u.select('saved_items?select=id'), isEmpty);
      }
      // The same two people within 30 days: the couple, and its saves, return.
      await c.a.today();
      final code = ((await c.a.rpc('create_invite')) as List).first['code'] as String;
      final back = ((await c.b.rpc('accept_invite', {'p_code': code})) as List).first as Map;
      expect(back['restored'], isTrue);
      expect((await _list(c.b, 'list_saved_items')).single['item_id'], id);
      // A new partner starts a new couple: nothing carries over.
      await c.a.rpc('leave_couple');
      await c.a.today();
      final d = await newUser('SaveLifeD');
      await d.today();
      final code2 = ((await c.a.rpc('create_invite')) as List).first['code'] as String;
      await d.rpc('accept_invite', {'p_code': code2});
      expect(await c.a.rpc('list_saved_items'), isEmpty);
      expect(await d.rpc('list_saved_items'), isEmpty);
      expect((await d.rpc('timeline', {'p_types': _allTypes, 'p_limit': 100})).toString(), isNot(contains(id)));
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('post-reveal conversation layer', () {
    test('reactions work on game, guide and custom items (laugh included), only after the reveal', () async {
      final c = await linkedCouple('ReactKinds');
      await grantPremium(c.b);
      final game = await _revealedGameItem(c);
      final act = await _startGuide(c.a, 't_guide_free');
      final gitems = await _items(c.a, act);
      await _answerAll(c.a, gitems);
      await expectCode(c.a.rpc('react', {'p_item': gitems.first['id'], 'p_kind': 'laugh'}), 'not_found');
      await _answerAll(c.b, gitems);
      final ask = await _map(c.b, 'ask_partner', {'p_prompt': 'Tepki sorusu?'});
      await c.a.submit(ask['item_id'] as String, {'text': 'a'});
      await c.b.submit(ask['item_id'] as String, {'text': 'b'});
      final targets = {'game': game, 'guide': gitems.first['id'] as String, 'custom': ask['item_id'] as String};
      for (final e in targets.entries) {
        await c.a.rpc('react', {'p_item': e.value, 'p_kind': 'laugh', 'p_note': 'çok güldüm ${e.key}'});
        final r = await c.b.select('reactions?item_id=eq.${e.value}&select=user_id,kind,note');
        expect(r.single, {'user_id': c.a.id, 'kind': 'laugh', 'note': 'çok güldüm ${e.key}'}, reason: e.key);
      }
      // Every existing kind still works.
      for (final k in ['heart', 'me_too', 'didnt_know', 'lets_talk']) {
        await c.b.rpc('react', {'p_item': game, 'p_kind': k});
      }
      // An unknown kind is refused by the enum.
      try {
        await c.b.rpc('react', {'p_item': game, 'p_kind': 'shrug'});
        fail('unknown reaction kind accepted');
      } on PostgrestException catch (e) {
        expect(e.code, '22P02');
      }
    });

    test('reacting to several items of one round sends one push per partner and day', () async {
      final c = await linkedCouple('ReactPush');
      final act = await c.a.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_free', 'p_client_id': uuid()}) as String;
      final items = await _items(c.a, act);
      await _answerAll(c.a, items);
      await _answerAll(c.b, items);
      await _clearOutbox(c);
      for (final item in items) {
        await c.b.rpc('react', {'p_item': item['id'], 'p_kind': 'heart'});
      }
      expect((await _outbox(c.a.id)).map((e) => e['kind']), ['partner_reacted']);
      // The daily question keeps one push per reacted item (it has one item).
      final daily = (await c.a.today())['item'] as Map;
      await c.a.submit(daily['id'] as String, {'text': 'a'});
      await c.b.submit(daily['id'] as String, {'text': 'b'});
      await _clearOutbox(c);
      await c.b.rpc('react', {'p_item': daily['id'], 'p_kind': 'me_too'});
      expect((await _outbox(c.a.id)).map((e) => e['kind']), ['partner_reacted']);
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('insights_overview', () {
    late Couple c;
    late String pchoiceItem;
    late String matchActivity;
    setUpAll(() async {
      c = await linkedCouple('InsV2');
      await grantPremium(c.a);
      // A prediction item: A guesses B right, B guesses A wrong.
      final pa = await c.a.rpc('start_game', {'p_game_type': 't_pchoice', 'p_pack': 't_free', 'p_client_id': uuid()}) as String;
      // As created before 20261008000100_simplify: guesses are history now.
      await Db.sql("update activity_items set mode = 'predict', allow_prediction = true where activity_id = @a::uuid",
          {'a': pa});
      pchoiceItem = (await _items(c.a, pa)).single['id'] as String;
      await c.a.submit(pchoiceItem, {'choice': 'r'}, prediction: {'choice': 'g'});
      await c.b.submit(pchoiceItem, {'choice': 'g'}, prediction: {'choice': 'b'});
      // A match round where both pick the same three times.
      matchActivity = await c.a.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_free', 'p_client_id': uuid()}) as String;
      final items = await _items(c.a, matchActivity);
      await _answerAll(c.a, items);
      await _answerAll(c.b, items);
      await c.b.rpc('react', {'p_item': items.first['id'], 'p_kind': 'didnt_know'});
    });

    test('describes what the couple did together, no scores', () async {
      final o = await _map(c.b, 'insights_overview');
      expect(o['totals']['answered_together'], 4);
      expect(o['totals']['games'], 2);
      expect(o['totals']['guides'], 0);
      final free = (o['packs'] as List).cast<Map>().firstWhere((p) => p['pack_id'] == 't_free');
      expect(free['items_revealed'], 4);
      expect(free['same'], {'same': 3, 'total': 3});
      expect(free['predictions'], {'hit': 1, 'close': 0, 'miss': 1});
      expect(o['learned']['count'], 2);
      expect(o['learned']['prediction_misses'], 1);
      expect(o['learned']['didnt_know'], 1);
      expect((o['learned']['recent'] as List).map((r) => r['item_id']), contains(pchoiceItem));
      expect((o['this_month']['together_days'] as List), hasLength(1));
      expect(o['this_month']['answered_together'], 4);
      expect((o['themes']['overall'] as List).first['pack_id'], 't_free');
      expect(o['first_answer'], isNotNull);
      expect(jsonEncode(o), isNot(matches(RegExp(r'score|percent|health|rank'))));
    });

    test('sealed answers never move a number (guides, games, custom, daily)', () async {
      final beforeA = await _map(c.a, 'insights_overview');
      final beforeB = await _map(c.b, 'insights_overview');
      // A answers everything alone.
      final daily = (await c.a.today())['item'] as Map;
      await c.a.submit(daily['id'] as String, {'text': 'only A'});
      final act = await c.a.rpc('start_game', {'p_game_type': 't_pchoice', 'p_pack': 't_free', 'p_client_id': uuid()}) as String;
      final item = (await _items(c.a, act)).single;
      await c.a.submit(item['id'] as String, {'choice': 'r'});
      final g = await _startGuide(c.a, 't_guide_free');
      await _answerAll(c.a, await _items(c.a, g));
      final ask = await _map(c.a, 'ask_partner', {'p_prompt': 'Sadece A cevaplasın?'});
      await c.a.submit(ask['item_id'] as String, {'text': 'only A'});
      expect(await _map(c.a, 'insights_overview'), beforeA);
      expect(await _map(c.b, 'insights_overview'), beforeB);
      // Positive control: B answering the game item reveals it, and it counts.
      await c.b.submit(item['id'] as String, {'choice': 'g'});
      final after = await _map(c.b, 'insights_overview');
      expect(after['totals']['answered_together'], 5);
    });

    test('isolation and access', () async {
      final x = await linkedCouple('InsV2X');
      final o = await _map(x.a, 'insights_overview');
      expect(o['totals']['answered_together'], 0);
      expect(o['packs'], isEmpty);
      expect(jsonEncode(o), isNot(contains(pchoiceItem)));
      expectRefused(await anonRpc('insights_overview'));
      final fresh = await newUser('InsV2Fresh');
      await expectCode(fresh.rpc('insights_overview'), 'not_found');
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('pack_catalog', () {
    Map? pack(Map cat, String id) {
      for (final p in (cat['packs'] as List).cast<Map>()) {
        if (p['id'] == id) return p;
      }
      return null;
    }

    test('themes with counts per game and guides; premium locked; no bodies; daily-only packs left out', () async {
      final c = await freeCouple('PackFree');
      final cat = await _map(c.a, 'pack_catalog');
      expect(cat['is_premium'], isFalse);
      final prem = pack(cat, 't_premium')!;
      expect(prem['locked'], isTrue);
      expect(prem['question_count'], 2);
      expect(prem['guide_count'], 1);
      final free = pack(cat, 't_free')!;
      // 1.0.3: optional Keşfet rounds need Atcha+ once the preview ends.
      expect(free['locked'], isTrue);
      final previewing = await linkedCouple('PackPreview');
      expect(pack(await _map(previewing.a, 'pack_catalog'), 't_free')!['locked'], isFalse);
      expect(free['guide_count'], 1);
      final match = (free['games'] as List).cast<Map>().firstWhere((g) => g['id'] == 't_match');
      expect(match['question_count'], 3);
      expect(match['full_round'], isTrue);
      expect(pack(cat, 't_daily'), isNull, reason: 'daily-only pack');
      expect(jsonEncode(cat), isNot(contains('PREMIUM soru')));
      expect(jsonEncode(cat), isNot(contains('GİZLİ')));
      expect(pack(cat, 't_mixed')!['art'], 'puzzle');
      expectRefused(await anonRpc('pack_catalog'));
    });

    test('O-11: one-sided consent changes nothing; mutual consent shows flirty packs and counts', () async {
      final c = await linkedCouple('PackO11');
      await optOutFlirty(c);
      final before = await _map(c.b, 'pack_catalog');
      expect(pack(before, 't_flirty'), isNull);
      expect(pack(before, 't_mixed')!['question_count'], 1, reason: 'the flirty-tone question is not counted');
      await c.a.rpc('set_flirty_consent', {'p_allow': true});
      expect(await _map(c.b, 'pack_catalog'), before);
      expect(await _map(c.a, 'pack_catalog'), before);
      await c.b.rpc('set_flirty_consent', {'p_allow': true});
      final after = await _map(c.a, 'pack_catalog');
      expect(pack(after, 't_flirty'), isNotNull);
      expect(pack(after, 't_flirty')!['guide_count'], 1);
      expect(pack(after, 't_mixed')!['question_count'], 2);
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('date ideas', () {
    test('ideas carry art and minutes; premium ideas stay gated', () async {
      final c = await freeCouple('IdeaArt');
      final rows = await c.a.select('date_ideas?id=eq.t_idea_free&select=id,art,minutes,tags');
      expect(rows.single, {'id': 't_idea_free', 'art': 'coffee', 'minutes': 30, 'tags': ['evde']});
      expect(await c.a.select('date_ideas?id=eq.t_idea_prem'), isEmpty);
      await grantPremium(c.b);
      expect((await c.a.select('date_ideas?id=eq.t_idea_prem&select=art')).single['art'], 'theatre');
    });

    test('art keys come from the shared vocabulary', () async {
      Future<String?> setArt(String art) async {
        try {
          await Db.sql("update date_ideas set art = @a where id = 't_idea_free'", {'a': art});
          return null;
        } on ServerException catch (e) {
          return e.code;
        } finally {
          await Db.sql("update date_ideas set art = 'coffee' where id = 't_idea_free'");
        }
      }

      expect(await setArt('banana'), '23514');
      expect(await setArt('Coffee'), '23514');
      expect(await setArt('videocall'), isNull);
      expect(await Db.scalar("select count(*) from date_ideas where art is not null and not public.is_art_key(art)"), 0);
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('privileges and isolation of the new surface', () {
    test('anon cannot execute any new RPC', () async {
      for (final call in <String, Map<String, dynamic>>{
        'guide_catalog': {},
        'get_guide': {'p_guide': 't_guide_free'},
        'start_guide': {'p_guide': 't_guide_free'},
        'ask_partner': {'p_prompt': 'x?'},
        'set_item_saved': {'p_item': uuid(), 'p_saved': true},
        'list_saved_items': {},
        'insights_overview': {},
        'pack_catalog': {},
        'list_sessions': {'p_kind': 'guide'},
        'my_couple_allows_flirty': {},
        'daily_presentation_for': {'p_day': '2026-10-05'},
      }.entries) {
        expectRefused(await anonRpc(call.key, call.value), what: call.key);
      }
    });

    test('internal helpers are denied to signed-in users', () async {
      final c = await linkedCouple('PrivHelp');
      for (final call in <String, Map<String, dynamic>>{
        'claim_activity_key': {'p_client_id': uuid(), 'p_couple': c.id, 'p_kind': 'game'},
        'pick_daily_question': {'p_couple': c.id, 'p_day': '2026-10-05'},
        'item_follow_up': {'p_item': uuid()},
        'guide_starts_per_day': {},
        'custom_questions_per_day': {},
      }.entries) {
        final r = await c.a.rest('POST', 'rpc/${call.key}', body: call.value);
        expectRefused(r, what: call.key);
        expect(r.status, anyOf(401, 403, 404), reason: '${call.key} $r');
      }
    });

    test('N-03: new timeline row types are opt-in, so installed clients keep paging correctly', () async {
      final c = await linkedCouple('N03');
      final id = await _revealedGameItem(c);
      await c.a.rpc('set_item_saved', {'p_item': id, 'p_saved': true});
      final legacy = await _list(c.a, 'timeline', {'p_limit': 50});
      expect(legacy.map((e) => e['type']).toSet(), {'game'});
      final all = await _list(c.a, 'timeline', {'p_types': _allTypes, 'p_limit': 50});
      expect(all.map((e) => e['type']).toSet(), {'game', 'saved'});
      final dated = await _list(c.a, 'timeline', {
        'p_before': DateTime.now().toUtc().add(const Duration(days: 1)).toIso8601String(),
        'p_limit': 50,
      });
      expect(dated, hasLength(1), reason: 'the two-argument call shape still works');
    });

    test('list_sessions refuses unknown kinds', () async {
      final c = await linkedCouple('PrivKind');
      await expectCode(c.a.rpc('list_sessions', {'p_kind': 'daily'}), 'invalid_request');
    });

    test('S-18: start_game keys are race-safe and never cross couples', () async {
      final c = await linkedCouple('S18');
      await grantPremium(c.a);
      final key = uuid();
      final ids = await Future.wait([
        for (var i = 0; i < 3; i++)
          (i.isEven ? c.a : c.b).rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_free', 'p_client_id': key}),
      ]);
      expect(ids.toSet(), hasLength(1));
      final x = await linkedCouple('S18X');
      await expectCode(x.a.rpc('start_game', {'p_game_type': 't_match', 'p_client_id': key}), 'invalid_request');
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('analytics', () {
    test('Round 4 events and catalog keys are kept; content still is not', () async {
      final u = await newUser('TrackR4');
      await u.today();
      const names = ['guide_started', 'guide_completed', 'item_saved', 'question_asked', 'theme_opened', 'insights_viewed'];
      for (final name in names) {
        await u.rpc('track', {
          'p_name': name,
          'p_props': {'guide_id': 'g_uc_guzel_sey', 'presentation': 'check_in', 'prompt': 'GİZLİ SORU', 'note': 'x'},
        });
      }
      final rows = await Db.sql(
          'select name, props from analytics_events where user_id = @u::uuid order by id', {'u': u.id});
      expect(rows.map((r) => r[0]), names);
      for (final r in rows) {
        expect(r[1], {'guide_id': 'g_uc_guzel_sey', 'presentation': 'check_in'});
      }
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  group('avatars (real Storage API)', () {
    final h = http.Client();
    tearDownAll(h.close);

    Future<http.Response> upload(TestUser u, String path) => h.post(
          Uri.parse('${env.url}/storage/v1/object/avatars/$path'),
          headers: {'apikey': env.anonKey, 'Authorization': 'Bearer ${u.accessToken}', 'Content-Type': 'image/jpeg'},
          body: Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
        );
    Future<int> read(TestUser u, String path) async => (await h.get(
          Uri.parse('${env.url}/storage/v1/object/authenticated/avatars/$path'),
          headers: {'apikey': env.anonKey, 'Authorization': 'Bearer ${u.accessToken}'},
        ))
            .statusCode;
    Future<int> sign(TestUser u, String path) async => (await h.post(
          Uri.parse('${env.url}/storage/v1/object/sign/avatars/$path'),
          headers: {'apikey': env.anonKey, 'Authorization': 'Bearer ${u.accessToken}', 'Content-Type': 'application/json'},
          body: jsonEncode({'expiresIn': 60}),
        ))
            .statusCode;
    String name(TestUser u) => '${u.id}/${uuid().replaceAll('-', '')}.jpg';

    test('upload, set avatar_path, the partner reads and signs it; outsiders cannot', () async {
      final c = await linkedCouple('AvFlow');
      final path = name(c.a);
      expect((await upload(c.a, path)).statusCode, 200);
      expectNoData(await c.a.rest('PATCH', 'profiles?id=eq.${c.a.id}', body: {'avatar_path': path}));
      final partner = (await _map(c.b, 'get_session_state'))['partner'] as Map;
      expect(partner['avatar_path'], path);
      expect((await _map(c.a, 'get_session_state'))['avatar_path'], path,
          reason: 'your own avatar is in your session snapshot');
      expect((await _map(c.b, 'get_session_state'))['avatar_path'], isNull,
          reason: 'the partner\'s snapshot carries their own (unset) avatar, not yours');
      expect(await read(c.b, path), 200);
      expect(await sign(c.b, path), 200);
      final x = await linkedCouple('AvFlowX');
      expect(await read(x.a, path), isNot(200));
      expect(await sign(x.a, path), isNot(200));
      expect((await upload(c.b, '${c.a.id}/${uuid().replaceAll('-', '')}.jpg')).statusCode, isNot(200),
          reason: 'no uploads into the partner\'s folder');
      await c.b.rpc('leave_couple');
      expect(await read(c.b, path), isNot(200), reason: 'an ex-partner loses access at once');
      expect(await read(c.a, path), 200, reason: 'the owner keeps it');
    });

    test('replacing or clearing an avatar queues the old object; deleting the account queues the current one', () async {
      final u = await newUser('AvQueue');
      final first = name(u);
      final second = name(u);
      expect((await upload(u, first)).statusCode, 200);
      expect((await upload(u, second)).statusCode, 200);
      Future<Object?> queued(String p) =>
          Db.scalar("select bucket from media_deletion_queue where storage_path = @p", {'p': p});
      await u.rest('PATCH', 'profiles?id=eq.${u.id}', body: {'avatar_path': first});
      expect(await queued(first), isNull);
      await u.rest('PATCH', 'profiles?id=eq.${u.id}', body: {'avatar_path': second});
      expect(await queued(first), 'avatars');
      expect(await queued(second), isNull);
      // Pointing back at a queued object takes it off the queue.
      await u.rest('PATCH', 'profiles?id=eq.${u.id}', body: {'avatar_path': first});
      expect(await queued(first), isNull);
      expect(await queued(second), 'avatars');
      await u.rpc('delete_my_account');
      expect(await queued(first), 'avatars');
    });
  }, skip: _realStorage ? false : 'Storage API not running (STORAGE_MODE=stub)');
}
