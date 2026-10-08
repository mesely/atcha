// Integration: signup → solo → invite → link → daily answer → reveal →
// reactions → timeline/insights/export. Tests run in order and share state.
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  late TestUser a;
  late TestUser b;
  late String coupleId;
  late String itemId;
  late String code;
  final secretA = 'A-SECRET-$runId';
  final secretB = 'B-SECRET-$runId';
  final cidB = uuid();

  test('signup returns a session; session state is empty before onboarding', () async {
    a = await newUser('FlowA');
    b = await newUser('FlowB');
    final s = await a.rpc('get_session_state') as Map;
    expect(s['user_id'], a.id);
    expect(s['onboarded'], false);
    expect(s['couple'], isNull);
    expect(s['partner'], isNull);
    expect(s['pending_invite'], isNull);
  });

  test('complete_onboarding + get_today ensures a solo couple with a daily question', () async {
    await a.rpc('complete_onboarding', {
      'p_display_name': 'Ayşe',
      'p_relationship_start': '2020-02-14',
      'p_long_distance': false,
      'p_timezone': tz,
    });
    final t = await a.today();
    coupleId = t['couple']['id'] as String;
    expect(t['couple']['status'], 'solo');
    expect(t['partner'], isNull);
    final item = t['item'] as Map;
    expect(item['pack_id'], 't_daily', reason: 'test fixtures must provide the daily question');
    expect(item['format'], 'text');
    expect(item['my_answered'], false);
    expect(item['partner_answered'], false);
    expect(item['revealed'], false);
    itemId = item['id'] as String;
    final s = await a.rpc('get_session_state') as Map;
    expect(s['onboarded'], true);
    expect(s['display_name'], 'Ayşe');
    expect(s['couple']['status'], 'solo');
    expect(s['couple']['relationship_start'], '2020-02-14');
    // get_today is idempotent: same couple and item.
    final t2 = await a.today();
    expect(t2['couple']['id'], coupleId);
    expect(t2['item']['id'], itemId);
  });

  test('create_invite issues a code; session state shows it', () async {
    final inv = (await a.rpc('create_invite')) as List;
    code = inv.first['code'] as String;
    expect(code, matches(RegExp(r'^[A-HJ-NP-Z2-9]{8}$')));
    final s = await a.rpc('get_session_state') as Map;
    expect(s['pending_invite']['code'], code);
  });

  test('preview_invite shows only the inviter name', () async {
    final p = (await b.rpc('preview_invite', {'p_code': code.toLowerCase()})) as List;
    expect(p, hasLength(1));
    expect(p.first['inviter_name'], 'Ayşe');
    expect((p.first as Map).keys.toSet(), {'inviter_name', 'expires_at'});
  });

  test('partner B accepts; couple is active for both', () async {
    final pretty = '${code.substring(0, 4)}-${code.substring(4)}';
    final r = (await b.rpc('accept_invite', {'p_code': pretty})) as List;
    expect(r.first['couple_id'], coupleId);
    expect(r.first['restored'], false);
    for (final u in [a, b]) {
      final s = await u.rpc('get_session_state') as Map;
      expect(s['couple']['id'], coupleId);
      expect(s['couple']['status'], 'active');
      expect(s['partner']['id'], u == a ? b.id : a.id);
      expect(s['pending_invite'], isNull);
    }
    final tb = await b.today();
    expect(tb['item']['id'], itemId, reason: 'B sees the shared daily item');
    expect(tb['partner']['display_name'], 'Ayşe');
  });

  test('A answers: A reads own answer, B gets nothing of A; status booleans correct', () async {
    // Items created since 20261008000100_simplify never allow a guess. This
    // flow also covers the guesses stored on items from before it, which the
    // server keeps honouring (judging, outcomes, insights), so it plays one.
    await Db.sql('update activity_items set allow_prediction = true where id = @i::uuid', {'i': itemId});
    final st = await a.submit(itemId, {'text': secretA}, prediction: {'text': 'guess-of-B'});
    expect(st['my_answered'], true);
    expect(st['partner_answered'], false);
    expect(st['revealed'], false);

    final mine = await a.select('answers?item_id=eq.$itemId');
    expect(mine, hasLength(1));
    expect(mine.first['value']['text'], secretA);

    expect(await b.select('answers?item_id=eq.$itemId'), isEmpty);
    expect(await b.select('answers'), isEmpty);

    final sb = await b.rpc('item_status', {'p_item': itemId}) as Map;
    expect(sb['my_answered'], false);
    expect(sb['partner_answered'], true);
    expect(sb['revealed'], false);
    expect(sb['revealed_at'], isNull);
  });

  test('before reveal: outcome/reactions/opened/timeline/export expose nothing', () async {
    expect(await b.rpc('item_outcome', {'p_item': itemId}), isNull);
    await expectCode(b.rpc('react', {'p_item': itemId, 'p_kind': 'heart'}), 'not_found');
    await expectCode(b.rpc('mark_opened', {'p_item': itemId}), 'not_found');
    final tl = await b.rpc('timeline', {'p_limit': 50}) as List;
    expect(tl.where((e) => e['id'] == itemId), isEmpty);
    final ex = await b.rpc('export_my_data');
    expect(ex.toString(), isNot(contains(secretA)));
    final exA = await a.rpc('export_my_data') as Map;
    final entry = (exA['answers'] as List).single as Map;
    expect(entry['mine']['text'], secretA);
    expect(entry['partner'], isNull);
  });

  test('A may edit before reveal', () async {
    await a.submit(itemId, {'text': '$secretA-v2'}, prediction: {'text': 'guess-of-B'});
    final mine = await a.select('answers?item_id=eq.$itemId');
    expect(mine.single['value']['text'], '$secretA-v2');
  });

  test('B answers → revealed; retry with the same client_id is idempotent', () async {
    final st = await b.submit(itemId, {'text': secretB}, clientId: cidB);
    expect(st['revealed'], true);
    expect(st['revealed_at'], isNotNull);
    final retry = await b.submit(itemId, {'text': 'something else'}, clientId: cidB);
    expect(retry, st, reason: 'same client_id returns the same state');
    final rows = await Db.sql('select value from answers where item_id = @i::uuid and user_id = @u::uuid',
        {'i': itemId, 'u': b.id});
    expect(rows, hasLength(1));
    expect((rows.first[0] as Map)['text'], secretB);
  });

  test('after reveal both read both answers; revealed_at is set', () async {
    for (final u in [a, b]) {
      final rows = await u.select('answers?item_id=eq.$itemId&order=created_at');
      expect(rows.map((r) => r['user_id']).toSet(), {a.id, b.id});
    }
    final items = await a.select('activity_items?id=eq.$itemId&select=revealed_at');
    expect(items.single['revealed_at'], isNotNull);
    final t = await b.today();
    expect(t['item']['revealed'], true);
  });

  test('edit after reveal is rejected with already_revealed', () async {
    await expectCode(a.submit(itemId, {'text': 'changed my mind'}), 'already_revealed');
    await expectCode(b.submit(itemId, {'text': 'me too'}), 'already_revealed');
  });

  test('mark_opened records views for each partner', () async {
    await a.rpc('mark_opened', {'p_item': itemId});
    var sb = await b.rpc('item_status', {'p_item': itemId}) as Map;
    expect(sb['my_opened'], false);
    expect(sb['partner_opened'], true);
    await b.rpc('mark_opened', {'p_item': itemId});
    await b.rpc('mark_opened', {'p_item': itemId}); // idempotent
    sb = await b.rpc('item_status', {'p_item': itemId}) as Map;
    expect(sb['my_opened'], true);
  });

  test('reactions: react, read by partner, update, clear', () async {
    await a.rpc('react', {'p_item': itemId, 'p_kind': 'heart', 'p_note': 'çok tatlı'});
    var rs = await b.select('reactions?item_id=eq.$itemId');
    expect(rs.single['kind'], 'heart');
    expect(rs.single['note'], 'çok tatlı');
    await a.rpc('react', {'p_item': itemId, 'p_kind': 'lets_talk', 'p_note': null});
    rs = await b.select('reactions?item_id=eq.$itemId');
    expect(rs.single['kind'], 'lets_talk');
    await b.rpc('react', {'p_item': itemId, 'p_kind': 'me_too'});
    expect(await a.select('reactions?item_id=eq.$itemId'), hasLength(2));
    await a.rpc('react', {'p_item': itemId, 'p_kind': null, 'p_note': null});
    rs = await b.select('reactions?item_id=eq.$itemId');
    expect(rs.single['user_id'], b.id);
    await expectCode(a.rpc('react', {'p_item': itemId, 'p_kind': 'heart', 'p_note': 'x' * 281}), 'invalid_answer');
  });

  test('daily text prediction is judged by the predicted partner', () async {
    var o = await a.rpc('item_outcome', {'p_item': itemId}) as Map;
    expect(o['my_prediction'], 'pending');
    expect(o['partner_prediction'], isNull, reason: 'B made no prediction');
    expect(o['my_prediction_similarity'], isNotNull);
    expect(o['partner_prediction_similarity'], isNull, reason: 'B made no prediction');
    final judging = await b.rpc('item_outcome', {'p_item': itemId}) as Map;
    expect(judging['partner_prediction'], 'pending');
    expect(judging['partner_prediction_similarity'], o['my_prediction_similarity'],
        reason: 'B judges A\'s guess with the same approximate hint A sees');
    expect(judging['my_prediction_similarity'], isNull);
    await b.rpc('judge_prediction', {'p_item': itemId, 'p_verdict': 'close'});
    o = await a.rpc('item_outcome', {'p_item': itemId}) as Map;
    expect(o['my_prediction'], 'close');
    final ob = await b.rpc('item_outcome', {'p_item': itemId}) as Map;
    expect(ob['partner_prediction'], 'close');
    // A cannot judge: B made no prediction.
    await expectCode(a.rpc('judge_prediction', {'p_item': itemId, 'p_verdict': 'exact'}), 'invalid_request');
  });

  test('timeline and insights include the revealed answer', () async {
    final tl = await a.rpc('timeline', {'p_limit': 10}) as List;
    final e = tl.firstWhere((e) => e['id'] == itemId);
    expect(e['type'], 'answer');
    expect(e.toString(), isNot(contains(secretA)), reason: 'timeline carries prompts, not answers');
    final ins = await b.rpc('insights') as Map;
    expect(ins['answered_together'], 1);
    expect(ins['daily_answered_together'], 1);
    expect(ins['totals']['answered_together'], 1);
    expect(ins['predictions']['close'], 1);
  });

  test('export_my_data contains both revealed answers and nothing else', () async {
    final ex = await b.rpc('export_my_data') as Map;
    final ans = (ex['answers'] as List).single as Map;
    expect(ans['mine']['text'], secretB);
    expect(ans['partner']['text'], '$secretA-v2');
    expect(ex['profile']['display_name'], 'FlowB');
    expect(ex['profile'].containsKey('id'), isFalse);
  });

  test('open_items is empty (nothing older than today) and get_today counts no open items', () async {
    expect(await a.rpc('open_items'), isEmpty);
    expect((await a.today())['open_count'], 0);
  });

  test('open_count counts earlier open days, also when today has no item (O-9)', () async {
    final u = await newUser('OpenCount');
    final coupleId = (await u.today())['couple']['id'] as String;
    final c = await Db.open();
    try {
      await c.execute('begin');
      Future<void> q(String sql) => c.execute(Sql.named(sql), parameters: {'c': coupleId});
      // Two unanswered daily items from earlier days, one revealed-elsewhere
      // day outside the 30-day window.
      for (final back in [2, 3, 40]) {
        await q("with a as (insert into activities (couple_id, kind, day) "
            "values (@c::uuid, 'daily', public.couple_day(@c::uuid) - $back) returning id) "
            "select public.add_item(a.id, @c::uuid, 0, 't_daily_choice', 'match', true) from a");
      }
      Future<Map> todayAs() async {
        await c.execute('set local role authenticated');
        await c.execute(Sql.named("select set_config('request.jwt.claims', @j, true)"),
            parameters: {'j': '{"sub":"${u.id}","role":"authenticated"}'});
        final r = await c.execute("select public.get_today('$tz')");
        await c.execute('reset role');
        return r.first[0] as Map;
      }

      expect((await todayAs())['open_count'], 2, reason: 'today has an item');
      // No daily question can be picked today (nothing eligible): no item.
      await q('delete from activities where couple_id = @c::uuid and day = public.couple_day(@c::uuid)');
      await c.execute('update questions set is_active = false where game_type_id is null and daily_rank is not null');
      final t = await todayAs();
      expect(t['item'], isNull);
      expect(t['open_count'], 2, reason: 'used to be 0 when today had no item');
    } finally {
      await c.execute('rollback');
      await c.close();
    }
  });

  test('cancel_invite / create_invite while connected → already_connected', () async {
    await expectCode(a.rpc('create_invite'), 'already_connected');
    await expectCode(b.rpc('create_invite'), 'already_connected');
  });
}
