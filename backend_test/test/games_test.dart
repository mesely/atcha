// Games: free limit, premium packs, legacy predict items, outcomes, sessions.
import 'package:test/test.dart';

import 'support/harness.dart';

Future<List<Map>> _items(TestUser u, String activity) async {
  final s = await u.rpc('get_session', {'p_activity': activity}) as Map;
  return (s['items'] as List).cast<Map>();
}

/// Turns the items of [activity] into prediction items as they were created
/// before 20261008000100_simplify (since then no new item allows a guess).
/// Such items still exist, so their guesses, outcomes and judging stay
/// covered.
Future<void> _asLegacyPredict(String activity) => Db.sql(
    "update activity_items set mode = 'predict', allow_prediction = true where activity_id = @a::uuid",
    {'a': activity});

/// Starts a one-item game, makes it a legacy predict item and has both
/// partners answer with guesses.
Future<Map> _playPredict(Couple c, String game,
    {required Map<String, dynamic> aValue,
    required Map<String, dynamic> aGuess,
    required Map<String, dynamic> bValue,
    required Map<String, dynamic> bGuess}) async {
  final act = await c.a.rpc('start_game', {'p_game_type': game, 'p_pack': 't_free', 'p_client_id': uuid()}) as String;
  await _asLegacyPredict(act);
  final item = (await _items(c.a, act)).single;
  await c.a.submit(item['id'] as String, aValue, prediction: aGuess);
  await c.b.submit(item['id'] as String, bValue, prediction: bGuess);
  return item;
}

void main() {
  setUpHarness();

  late Couple free;
  late Couple prem;
  setUpAll(() async {
    free = await linkedCouple('GameFree');
    await optOutFlirty(free);
    prem = await linkedCouple('GamePrem');
    await grantPremium(prem.a);
  });

  test('solo user cannot start a game (partner_required)', () async {
    final solo = await newUser('GameSolo');
    await solo.today();
    await expectCode(solo.rpc('start_game', {'p_game_type': 't_match'}), 'partner_required');
  });

  test('unknown game type → not_found', () async {
    await expectCode(free.a.rpc('start_game', {'p_game_type': 't_nope'}), 'not_found');
  });

  test('free couple: premium pack → premium_required', () async {
    await expectCode(free.a.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_premium'}), 'premium_required');
    // Premium question bodies are not readable either.
    expect(await free.a.select('questions?pack_id=eq.t_premium'), isEmpty);
  });

  test('free couple: 2 games per day, then free_limit_reached; client_id retry is idempotent', () async {
    final cid = uuid();
    final g1 = await free.a.rpc('start_game', {'p_game_type': 't_match', 'p_client_id': cid});
    final g1again = await free.a.rpc('start_game', {'p_game_type': 't_match', 'p_client_id': cid});
    expect(g1again, g1, reason: 'same client_id must not create a second game');
    final items = await _items(free.a, g1 as String);
    expect(items, hasLength(3));
    expect(items.every((i) => i['pack_id'] == 't_free'), isTrue, reason: 'no premium content for free couples');
    await free.b.rpc('start_game', {'p_game_type': 't_match'});
    await expectCode(free.a.rpc('start_game', {'p_game_type': 't_match'}), 'free_limit_reached');
    await expectCode(free.b.rpc('start_game', {'p_game_type': 't_who'}), 'free_limit_reached');
    // The retry of an existing game still answers after the limit.
    expect(await free.a.rpc('start_game', {'p_game_type': 't_match', 'p_client_id': cid}), g1);
  });

  test('premium couple: premium pack allowed and no daily limit', () async {
    final g = await prem.b.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_premium'}) as String;
    final items = await _items(prem.b, g);
    expect(items.map((i) => i['pack_id']).toSet(), {'t_premium'});
    expect(await prem.b.select('questions?pack_id=eq.t_premium'), hasLength(2));
    for (var i = 0; i < 3; i++) {
      await prem.a.rpc('start_game', {'p_game_type': 't_match'});
    }
  });

  test('no new item asks for a guess; a legacy predict item takes one but never requires it', () async {
    final g = await prem.a.rpc('start_game', {'p_game_type': 't_pchoice', 'p_pack': 't_free'}) as String;
    var item = (await _items(prem.a, g)).single;
    expect(item['mode'], 'match', reason: 'a predict family now plays as match');
    expect(item['allow_prediction'], false);
    await expectCode(prem.a.submit(item['id'] as String, {'choice': 'r'}, prediction: {'choice': 'g'}),
        'invalid_answer');
    await _asLegacyPredict(g);
    item = (await _items(prem.a, g)).single;
    expect(item['mode'], 'predict');
    await expectCode(prem.a.submit(item['id'] as String, {'choice': 'zzz'}, prediction: {'choice': 'r'}),
        'invalid_answer');
    final st = await prem.a.submit(item['id'] as String, {'choice': 'r'});
    expect(st['my_answered'], true, reason: 'the guess is optional');
    final w = await prem.a.rpc('start_game', {'p_game_type': 't_who', 'p_pack': 't_free'}) as String;
    final who = (await _items(prem.a, w)).single;
    expect(who['allow_prediction'], false);
    await expectCode(prem.a.submit(who['id'] as String, {'who': 'me'}, prediction: {'who': 'me'}), 'invalid_answer');
  });

  test('item_outcome for choice: hit / miss and same', () async {
    final item = await _playPredict(prem, 't_pchoice',
        aValue: {'choice': 'r'}, aGuess: {'choice': 'g'}, bValue: {'choice': 'g'}, bGuess: {'choice': 'b'});
    final oa = await prem.a.rpc('item_outcome', {'p_item': item['id']}) as Map;
    expect(oa['same'], false);
    expect(oa['my_prediction'], 'hit');
    expect(oa['partner_prediction'], 'miss');
    final ob = await prem.b.rpc('item_outcome', {'p_item': item['id']}) as Map;
    expect(ob['my_prediction'], 'miss');
    expect(ob['partner_prediction'], 'hit');
    final same = await _playPredict(prem, 't_pchoice',
        aValue: {'choice': 'b'}, aGuess: {'choice': 'b'}, bValue: {'choice': 'b'}, bGuess: {'choice': 'b'});
    final os = await prem.a.rpc('item_outcome', {'p_item': same['id']}) as Map;
    expect(os['same'], true);
    expect(os['my_prediction'], 'hit');
  });

  test('item_outcome for scale: hit / close / miss', () async {
    final item = await _playPredict(prem, 't_pscale',
        aValue: {'scale': 2}, aGuess: {'scale': 4}, bValue: {'scale': 5}, bGuess: {'scale': 3});
    // A guessed 4, B is 5 → close. B guessed 3, A is 2 → close.
    var o = await prem.a.rpc('item_outcome', {'p_item': item['id']}) as Map;
    expect(o['my_prediction'], 'close');
    expect(o['partner_prediction'], 'close');
    final item2 = await _playPredict(prem, 't_pscale',
        aValue: {'scale': 1}, aGuess: {'scale': 3}, bValue: {'scale': 3}, bGuess: {'scale': 4});
    o = await prem.a.rpc('item_outcome', {'p_item': item2['id']}) as Map;
    expect(o['my_prediction'], 'hit');
    expect(o['partner_prediction'], 'miss');
    await expectCode(
        prem.a.submit(item2['id'] as String, {'scale': 6}, prediction: {'scale': 1}), 'invalid_answer');
  });

  test('text prediction: pending until the predicted partner judges it', () async {
    final item = await _playPredict(prem, 't_ptext',
        aValue: {'text': 'mantı'}, aGuess: {'text': 'lahmacun'}, bValue: {'text': 'lahmacun'}, bGuess: {'text': 'sushi'});
    final id = item['id'];
    var o = await prem.a.rpc('item_outcome', {'p_item': id}) as Map;
    expect(o['my_prediction'], 'pending');
    expect(o['my_prediction_similarity'], greaterThan(0.9), reason: 'A guessed lahmacun, B answered lahmacun');
    expect(o['partner_prediction_similarity'], lessThan(0.3), reason: 'B guessed sushi, A answered mantı');
    final ob = await prem.b.rpc('item_outcome', {'p_item': id}) as Map;
    expect(ob['partner_prediction_similarity'], greaterThan(0.9), reason: 'what B sees while judging A\'s guess');
    expect(ob['my_prediction_similarity'], o['partner_prediction_similarity']);
    await prem.b.rpc('judge_prediction', {'p_item': id, 'p_verdict': 'exact'});
    await prem.a.rpc('judge_prediction', {'p_item': id, 'p_verdict': 'miss'});
    o = await prem.a.rpc('item_outcome', {'p_item': id}) as Map;
    expect(o['my_prediction'], 'hit');
    expect(o['partner_prediction'], 'miss');
    // Re-judging updates rather than duplicates.
    await prem.a.rpc('judge_prediction', {'p_item': id, 'p_verdict': 'close'});
    o = await prem.b.rpc('item_outcome', {'p_item': id}) as Map;
    expect(o['my_prediction'], 'close');
    final v = await prem.b.select('prediction_verdicts?item_id=eq.$id');
    expect(v, hasLength(2));
  });

  test('similarity hints exist only for text items, and only after reveal', () async {
    final act = await prem.a.rpc('start_game', {'p_game_type': 't_ptext', 'p_pack': 't_free'}) as String;
    await _asLegacyPredict(act);
    final id = (await _items(prem.a, act)).single['id'];
    await prem.a.submit(id as String, {'text': 'kuru fasulye'}, prediction: {'text': 'pilav'});
    expect(await prem.b.rpc('item_outcome', {'p_item': id}), isNull, reason: 'sealed: no hint about A\'s guess');
    expect(await prem.a.rpc('item_outcome', {'p_item': id}), isNull);
    final choice = await _playPredict(prem, 't_pchoice',
        aValue: {'choice': 'r'}, aGuess: {'choice': 'g'}, bValue: {'choice': 'g'}, bGuess: {'choice': 'b'});
    final o = await prem.a.rpc('item_outcome', {'p_item': choice['id']}) as Map;
    expect(o['my_prediction_similarity'], isNull);
    expect(o['partner_prediction_similarity'], isNull);
  });

  test('judge_prediction on a choice item → invalid_request', () async {
    final item = await _playPredict(prem, 't_pchoice',
        aValue: {'choice': 'r'}, aGuess: {'choice': 'g'}, bValue: {'choice': 'g'}, bGuess: {'choice': 'b'});
    await expectCode(prem.a.rpc('judge_prediction', {'p_item': item['id'], 'p_verdict': 'exact'}), 'invalid_request');
  });

  test('get_session: outcome null before reveal, present after; completed_at set', () async {
    final g = await prem.a.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_free'}) as String;
    var items = await _items(prem.b, g);
    expect(items, hasLength(3));
    for (final i in items) {
      expect(i['outcome'], isNull);
      await prem.a.submit(i['id'] as String, answerFor(i, variant: 0));
    }
    items = await _items(prem.b, g);
    expect(items.every((i) => i['partner_answered'] == true && i['revealed'] == false && i['outcome'] == null), isTrue);
    for (final i in items) {
      await prem.b.submit(i['id'] as String, answerFor(i, variant: 0));
    }
    final s = await prem.b.rpc('get_session', {'p_activity': g}) as Map;
    expect(s['completed_at'], isNotNull);
    expect(s['created_by_me'], false);
    for (final i in s['items'] as List) {
      expect(i['revealed'], true);
      expect(i['outcome']['same'], true);
    }
    final ins = await prem.a.rpc('insights') as Map;
    expect(ins['games_completed'], greaterThanOrEqualTo(1));
    expect(ins['same_choice']['same'], greaterThanOrEqualTo(3));
  });

  test('list_sessions: in-progress first, with answer counts', () async {
    final g = await prem.b.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_free'}) as String;
    final first = (await _items(prem.b, g)).first;
    await prem.b.submit(first['id'] as String, answerFor(first));
    final list = (await prem.a.rpc('list_sessions', {'p_limit': 50}) as List).cast<Map>();
    expect(list.first['completed_at'], isNull);
    final s = list.firstWhere((s) => s['id'] == g);
    expect(s['total'], 3);
    expect(s['my_answered'], 0);
    expect(s['partner_answered'], 1);
    expect(s['created_by_me'], false);
    final tl = await prem.a.rpc('timeline', {'p_limit': 100}) as List;
    expect(tl.where((e) => e['type'] == 'game'), isNotEmpty);
  });
}
