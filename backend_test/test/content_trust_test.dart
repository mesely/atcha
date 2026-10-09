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
