// Content trust layer (20261009000700_content_trust.sql).
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<void> turnDailyDay(String couple) => Db.sql(
        'update activities set day = (select min(day) from activities where couple_id = @c and kind = \'daily\') - 1 '
        'where couple_id = @c and kind = \'daily\' and day = public.couple_day(@c)',
        {'c': couple},
      );

  Future<String?> questionOf(String item) async =>
      await Db.scalar('select question_id from activity_items where id = @i::uuid', {'i': item}) as String?;

  test('skipping the daily question swaps it in place, once a day, and it never returns', () async {
    final c = await linkedCouple('TrustSkip');
    final item = (await c.a.today())['item'] as Map;
    final id = item['id'] as String;
    final before = await questionOf(id);

    final r = await c.a.rpc('skip_daily_question', {'p_item': id, 'p_reason': 'not_for_us'}) as Map;
    expect(r['item_id'], id);
    final after = await questionOf(id);
    expect(after, isNot(before));
    expect(r['question_id'], after);

    // Both partners see the new question on the same item.
    final seenByB = (await c.b.today())['item'] as Map;
    expect(seenByB['id'], id);
    expect(seenByB['prompt'], await Db.scalar('select prompt from questions where id = @q', {'q': after}));

    await expectCode(c.b.rpc('skip_daily_question', {'p_item': id, 'p_reason': 'skip'}), 'skip_limit');
    expect(await Db.scalar("select reason from question_skips where couple_id = @c::uuid", {'c': c.id}), 'not_for_us');
    expect(
        await Db.scalar("select props from analytics_events where couple_id = @c::uuid and name = 'content_not_for_us'",
            {'c': c.id}),
        {'question_id': before});

    // The skipped question is never picked again for this couple.
    for (var day = 0; day < 3; day++) {
      await turnDailyDay(c.id);
      final next = (await c.a.today())['item'] as Map;
      expect(await questionOf(next['id'] as String), isNot(before));
    }
  });

  test('an answered daily question cannot be skipped; a stranger cannot skip it', () async {
    final c = await linkedCouple('TrustSkipAnswered');
    final item = (await c.a.today())['item'] as Map;
    await c.b.submit(item['id'] as String, answerFor(item));
    await expectCode(c.a.rpc('skip_daily_question', {'p_item': item['id'], 'p_reason': 'skip'}), 'already_answered');
    final other = await linkedCouple('TrustSkipStranger');
    await expectCode(other.a.rpc('skip_daily_question', {'p_item': item['id'], 'p_reason': 'skip'}), 'not_found');
    await expectCode(c.a.rpc('skip_daily_question', {'p_item': item['id'], 'p_reason': 'boring'}), 'invalid_reason');
  });

  test('an answer written for the skipped question is refused, not stored under the new one', () async {
    final c = await linkedCouple('TrustSkipStale');
    final item = (await c.a.today())['item'] as Map;
    final id = item['id'] as String;
    final before = await questionOf(id);
    // B opened the question (or queued an answer offline) before A skipped it.
    final staleValue = answerFor(item);
    await c.a.rpc('skip_daily_question', {'p_item': id, 'p_reason': 'skip'});
    final after = await questionOf(id);

    await expectCode(
        c.b.rpc('submit_answer', {'p_item': id, 'p_value': staleValue, 'p_client_id': uuid(), 'p_question': before}),
        'question_changed');
    expect(await Db.scalar('select count(*) from answers where item_id = @i::uuid', {'i': id}), 0);

    // An answer for the question now on the item goes through; so does one
    // from an older client that does not send the question at all.
    final fresh = (await c.b.today())['item'] as Map;
    await c.b.rpc('submit_answer',
        {'p_item': id, 'p_value': answerFor(fresh), 'p_client_id': uuid(), 'p_question': after});
    await c.a.submit(id, answerFor(fresh));
    expect(await Db.scalar('select count(*) from answers where item_id = @i::uuid', {'i': id}), 2);
  });

  test('R2 rule 1: no sensitive (R2) item is in the daily pool or picked as a daily question', () async {
    expect(
        await Db.scalar(
            "select count(*) from questions where game_type_id is null and risk = 'R2' and daily_rank is not null"),
        0);
    final c = await linkedCouple('TrustR2Daily');
    await grantPremium(c.a);
    for (var day = 0; day < 20; day++) {
      final q = await Db.scalar('select public.pick_daily_question(@c::uuid, current_date + @d::int)',
          {'c': c.id, 'd': day});
      expect(await Db.scalar('select risk from questions where id = @q', {'q': q}), isNot('R2'), reason: '$q');
    }
  });

  test('R2 rule 2: the two daily rounds never carry two R2 items either', () async {
    final c = await linkedCouple('TrustR2Rounds');
    await grantPremium(c.a);
    for (var day = 1; day <= 30; day++) {
      await Db.sql('select public.ensure_daily_rounds(@c::uuid, current_date + @d::int)', {'c': c.id, 'd': day});
    }
    final worst = await Db.scalar(
        "select coalesce(max(n), 0) from (select count(*) filter (where q.risk = 'R2') as n "
        'from activities a join activity_items i on i.activity_id = a.id join questions q on q.id = i.question_id '
        'where a.couple_id = @c::uuid and a.daily_pick_day is not null group by a.id) x',
        {'c': c.id});
    expect(worst, lessThanOrEqualTo(1));
    expect(
        await Db.scalar('select count(*) from activities where couple_id = @c::uuid and daily_pick_day is not null',
            {'c': c.id}),
        greaterThan(30));
  });

  test('retired items never come back in rounds, games or the daily pool, and still resolve in history', () async {
    final retired = ['rg_aile_04', 'rg_kiskanclik_03'];
    for (final id in retired) {
      // Retired, not deleted: old rounds that showed it still resolve.
      expect(await Db.scalar('select is_active from questions where id = @q', {'q': id}), isFalse, reason: id);
      expect(await Db.scalar("select prompt->>'tr' from questions where id = @q", {'q': id}), isNotEmpty, reason: id);
    }
    expect(await Db.scalar("select count(*) from questions where pack_id = 'aile' and game_type_id = 'red_green' and is_active"),
        10);
    final c = await linkedCouple('TrustRetired');
    await grantPremium(c.a);
    for (final pack in ['aile', 'kiskanclik']) {
      for (var i = 0; i < 4; i++) {
        final game = await c.a.rpc('start_game', {'p_game_type': 'red_green', 'p_pack': pack, 'p_client_id': uuid()});
        final picked = await Db.scalar(
            'select count(*) from activity_items where activity_id = @a::uuid and question_id = any(@r::text[])',
            {'a': game, 'r': retired});
        expect(picked, 0);
      }
    }
  });

  test('question context explains the item without inventing a reviewer', () async {
    final c = await linkedCouple('TrustContext');
    final game = await c.a.rpc('start_game', {'p_game_type': 'what_would_you_do', 'p_pack': 'kayin_aile', 'p_client_id': uuid()});
    final item = {
      'id': await Db.scalar('select id::text from activity_items where activity_id = @a::uuid and position = 0', {'a': game})
    };
    final ctx = await c.a.rpc('question_context', {'p_item': item['id']}) as Map;
    expect(ctx['construct'], isA<String>());
    expect(ctx['followup_type'], isA<String>());
    expect(ctx['review_level'], 'editorial');
    expect(ctx['reviewed_by'], isNull);
    // The internal risk tier is not part of the explanation.
    expect(ctx.containsKey('risk'), isFalse);
    for (final e in (ctx['evidence'] as List).cast<Map>()) {
      expect(e.keys, containsAll(['citation', 'grade', 'shows', 'limits']));
    }
    final other = await linkedCouple('TrustContextStranger');
    expect(await other.a.rpc('question_context', {'p_item': item['id']}), isNull);
  });

  test('a round never carries two sensitive (R2) items', () async {
    final c = await linkedCouple('TrustR2');
    await grantPremium(c.a);
    for (var i = 0; i < 6; i++) {
      final game = await c.a.rpc('start_game', {'p_game_type': 'what_would_you_do', 'p_pack': 'sinirlar', 'p_client_id': uuid()});
      final r2 = await Db.scalar(
          "select count(*) from activity_items i join questions q on q.id = i.question_id where i.activity_id = @a::uuid and q.risk = 'R2'",
          {'a': game});
      expect(r2, lessThanOrEqualTo(1));
    }
  });
}
