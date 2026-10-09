// Today as the daily menu (get_today_menu) and couple-shared Premium,
// including the manual (private beta) entitlement.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<Map> menu(TestUser u) async =>
      await u.rpc('get_today_menu', {'p_timezone': tz}) as Map;

  List<String> itemIds(Map m) =>
      [for (final g in m['games'] as List) (g['item'] as Map)['id'] as String];

  Future<List<String>> activeFamilies() async {
    final r = await Db.sql('select id from game_types where is_active order by sort_order, id');
    return [for (final row in r) row[0] as String];
  }

  /// Moves the couple's picks to yesterday, as if the day had turned.
  /// Moves today's picks before the couple's oldest ones, as if the day
  /// had turned.
  Future<void> turnTheDay(String couple) => Db.sql(
        'update activities set daily_pick_day = ('
        '  select min(daily_pick_day) from activities where couple_id = @c and daily_pick_day is not null) - 1 '
        'where couple_id = @c and daily_pick_day = public.couple_day(@c)',
        {'c': couple},
      );

  test('one pick per active family, one guide, the same for both partners and on refresh', () async {
    final c = await linkedCouple('MenuA');
    final a = await menu(c.a);
    final b = await menu(c.b);
    final again = await menu(c.a);
    final families = [for (final g in a['games'] as List) g['game_type_id'] as String];
    expect(families, await activeFamilies(), reason: 'every family exactly once');
    expect(families.toSet(), hasLength(families.length));
    for (final g in a['games'] as List) {
      expect(g['activity_id'], isNotNull);
      expect((g['item'] as Map)['my_answered'], false);
    }
    expect(a['guide'], isNotNull);
    expect(itemIds(b), itemIds(a), reason: 'both partners see the same menu');
    expect(itemIds(again), itemIds(a), reason: 'a refresh changes nothing');
    expect((b['guide'] as Map)['id'], (a['guide'] as Map)['id']);
    expect(a['partner_required'], false);
  });

  test('a pick is one item, answered and revealed by the existing engine; state survives a reload', () async {
    final c = await linkedCouple('MenuB');
    final m = await menu(c.a);
    // A family without the predict step (predict needs a guess as well).
    final pick = (m['games'] as List).cast<Map>().firstWhere((g) => g['mode'] != 'predict');
    final at = (m['games'] as List).indexOf(pick);
    final session = await c.a.rpc('get_session', {'p_activity': pick['activity_id']}) as Map;
    expect(session['items'] as List, hasLength(1));
    final item = (session['items'] as List).single as Map;
    await c.a.submit(item['id'] as String, answerFor(item));
    var mine = ((await menu(c.a))['games'] as List)[at] as Map;
    expect((mine['item'] as Map)['my_answered'], true);
    expect((mine['item'] as Map)['revealed'], false);
    await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
    mine = ((await menu(c.b))['games'] as List)[at] as Map;
    expect((mine['item'] as Map)['revealed'], true);
  });

  test('picks stay out of Play\'s session list', () async {
    // 1.0.3: a linked couple starts with the Atcha+ preview (optional rounds
    // open); the free plan's Keşfet lock is covered in v103_access_test.
    final c = await linkedCouple('MenuC');
    await menu(c.a);
    final family = (await activeFamilies()).first;
    for (var i = 0; i < 2; i++) {
      final id = await c.a.rpc('start_game', {'p_game_type': family});
      final session = await c.a.rpc('get_session', {'p_activity': id}) as Map;
      final item = (session['items'] as List).first as Map;
      await c.a.submit(item['id'] as String, answerFor(item));
    }
    final sessions = await c.a.rpc('list_sessions', {'p_kind': 'game'}) as List;
    expect(sessions, hasLength(2), reason: 'only the two rounds with persisted participation');
  });

  test('the next day brings a new lineup, and the guide is not yesterday\'s', () async {
    final c = await linkedCouple('MenuD');
    final yesterday = await menu(c.a);
    await turnTheDay(c.id);
    final today = await menu(c.a);
    expect(itemIds(today), hasLength(itemIds(yesterday).length));
    expect(itemIds(today).toSet().intersection(itemIds(yesterday).toSet()), isEmpty);
    final dayGuide = await Db.scalar(
        'select public.guide_of_the_day(@c, public.couple_day(@c))', {'c': c.id});
    final prevGuide = await Db.scalar(
        'select public.guide_of_the_day(@c, public.couple_day(@c) - 1)', {'c': c.id});
    expect(dayGuide, isNot(prevGuide));
  });

  test('a free couple only gets free content; no flirty after both opt out', () async {
    final c = await freeCouple('MenuE');
    await optOutFlirty(c);
    for (var day = 0; day < 4; day++) {
      final m = await menu(c.a);
      for (final g in m['games'] as List) {
        expect((g['pack'] as Map)['is_premium'], false, reason: '${g['game_type_id']} on day $day');
        expect((g['item'] as Map)['tone'], isNot('flirty'));
      }
      expect((m['guide'] as Map?)?['is_premium'] ?? false, false);
      await turnTheDay(c.id);
    }
  });

  test('a solo couple sees the families, waiting for the partner', () async {
    final u = await newUser('MenuSolo');
    final m = await menu(u);
    expect(m['partner_required'], true);
    for (final g in m['games'] as List) {
      expect(g['activity_id'], isNull);
      expect(g['item'], isNull);
    }
    expect(await Db.scalar("select count(*) from activities where created_by is null and daily_pick_day is not null "
        "and couple_id = (select couple_id from couple_members where user_id = @u)", {'u': u.id}), 0);
  });

  group('Premium is the couple\'s', () {
    Future<bool> premium(TestUser u) async => (await u.rpc('my_entitlement') as Map)['is_premium'] as bool;

    test('A premium → both; B premium → both; neither → neither', () async {
      final one = await freeCouple('PremA');
      expect(await premium(one.a), false);
      expect(await premium(one.b), false);
      await grantPremium(one.a);
      expect(await premium(one.a), true);
      expect(await premium(one.b), true);

      final two = await freeCouple('PremB');
      await grantPremium(two.b);
      expect(await premium(two.a), true, reason: 'the inverse direction');
      expect(await premium(two.b), true);
    });

    test('manual (private beta) grant shares, revokes and ends with the couple', () async {
      final c = await linkedCouple('PremManual');
      final ref = 'private_beta:${c.a.id}';
      await Db.sql(
        "insert into purchases (user_id, platform, product_id, store_ref, status, auto_renewing, environment) "
        "values (@u, 'manual', 'atcha_private_beta', @r, 'active', false, 'production')",
        {'u': c.a.id, 'r': ref},
      );
      expect(await premium(c.a), true);
      final b = await c.b.rpc('my_entitlement') as Map;
      expect(b['is_premium'], true);
      expect(b['purchased_by_partner'], true);
      expect(b['platform'], 'manual');
      // The menu follows the same rule.
      expect((await menu(c.b))['is_premium'], true);

      // Leaving the couple: the former partner no longer inherits.
      await c.b.rpc('leave_couple');
      expect(await premium(c.b), false);
      expect(await premium(c.a), true, reason: 'the grant stays with its owner');

      await Db.sql("update purchases set status = 'revoked' where platform = 'manual' and store_ref = @r", {'r': ref});
      expect(await premium(c.a), false);
    });

    test('expired grants give nothing', () async {
      final c = await freeCouple('PremExp');
      await grantPremium(c.a, validFor: const Duration(seconds: -1));
      expect(await premium(c.a), false);
      expect(await premium(c.b), false);
    });
  });
}
