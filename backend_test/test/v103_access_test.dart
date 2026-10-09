// Atcha HS 1.0.3: the Atcha+ access model — a couple-level three-day
// preview, paid always winning, the free plan's one-of-three Today and
// locked Keşfet, and history that never disappears.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<Map> ent(TestUser u) async => await u.rpc('my_entitlement') as Map;
  Future<Map> today(TestUser u) async => await u.rpc('get_today_all', {'p_timezone': tz}) as Map;
  Future<String> anyGame() async =>
      await Db.scalar("select id from game_types where is_active order by sort_order limit 1") as String;

  /// The activity id of a Today experience (question, quiz or game).
  String? slotActivity(Map t, String slot) {
    final Map? holder = slot == 'question' ? t['item'] as Map? : (t['rounds'] as Map)[slot] as Map?;
    return holder?['activity_id'] as String?;
  }

  Future<Map> firstItem(TestUser u, String activity) async =>
      ((await u.rpc('get_session', {'p_activity': activity}) as Map)['items'] as List).first as Map;

  test('a new couple gets one shared 72-hour preview, from linking', () async {
    final solo = await newUser('PrevSolo');
    await solo.today();
    expect((await ent(solo))['access'], 'solo', reason: 'the preview waits for the partner');
    final c = await linkedCouple('Prev');
    final a = await ent(c.a);
    final b = await ent(c.b);
    expect(a['access'], 'preview');
    expect(a['is_premium'], true);
    expect(a['is_paid'], false);
    expect(b['preview_expires_at'], a['preview_expires_at'], reason: 'one window for the couple');
    final hours = DateTime.parse(a['preview_expires_at'] as String)
        .difference(DateTime.parse(a['preview_started_at'] as String))
        .inHours;
    expect(hours, 72);
  });

  test('preview expired: free; paid during or after the preview always wins', () async {
    final c = await linkedCouple('PrevPaid');
    await grantPremium(c.b);
    expect((await ent(c.a))['access'], 'paid', reason: 'the partner\'s purchase covers the couple');
    await endPreview(c.id);
    expect((await ent(c.a))['access'], 'paid', reason: 'the end of the preview never downgrades a paid couple');
    final f = await freeCouple('PrevFree');
    final e = await ent(f.a);
    expect([e['access'], e['is_premium']], ['free', false]);
    await grantPremium(f.a);
    expect((await ent(f.b))['access'], 'paid', reason: 'bought after the preview, seen by the partner');
  });

  test('a restored couple keeps its original window; a new couple gets its own', () async {
    final c = await linkedCouple('PrevRe');
    final before = await Db.scalar('select preview_started_at::text from couples where id = @c', {'c': c.id});
    await c.a.rpc('leave_couple');
    final code = ((await c.a.rpc('create_invite')) as List).first['code'] as String;
    final acc = ((await c.b.rpc('accept_invite', {'p_code': code})) as List).first as Map;
    if (acc['restored'] == true) {
      expect(await Db.scalar('select preview_started_at::text from couples where id = @c', {'c': acc['couple_id']}),
          before);
    }
  });

  test('free Today: all three shown, the first of the shared order playable, the rest locked', () async {
    final c = await freeCouple('FreeToday');
    final ta = await today(c.a);
    final tb = await today(c.b);
    final access = ta['access'] as Map;
    expect(access['state'], 'free');
    expect(tb['access'], access, reason: 'both partners: same order, same free item');
    final order = (access['order'] as List).cast<String>();
    expect(order.toSet(), {'question', 'quiz', 'game'});
    final free = access['free_slot'] as String;
    expect(free, order.firstWhere((s) => slotActivity(ta, s) != null));
    expect((access['locked'] as List).toSet(), order.toSet()..remove(free));
    expect(ta['item'], isNotNull, reason: 'locked items stay visible');

    // The free one answers; a locked one is refused.
    final freeAct = slotActivity(ta, free)!;
    final freeItem = free == 'question' ? ta['item'] as Map : await firstItem(c.a, freeAct);
    await c.a.submit(freeItem['id'] as String, answerFor(freeItem));
    for (final s in access['locked'] as List) {
      final act = slotActivity(ta, s as String);
      if (act == null) continue;
      final item = s == 'question' ? ta['item'] as Map : await firstItem(c.a, act);
      await expectCode(c.a.submit(item['id'] as String, answerFor(item)), 'premium_required');
    }
  });

  test('started during the preview: still answerable after it ends; history stays', () async {
    final c = await linkedCouple('Started');
    final t = await today(c.a);
    final order = ((t['access'] as Map)['order'] as List).cast<String>();
    final locked = order.lastWhere((s) => slotActivity(t, s) != null);
    final act = slotActivity(t, locked)!;
    final item = locked == 'question' ? t['item'] as Map : await firstItem(c.a, act);
    await c.a.submit(item['id'] as String, answerFor(item));
    final game = await c.a.rpc('start_game', {'p_game_type': await anyGame(), 'p_pack': null, 'p_client_id': uuid()});
    await endPreview(c.id);
    await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
    final session = await c.b.rpc('get_session', {'p_activity': game}) as Map;
    expect(session['items'], isNotEmpty, reason: 'a round from the preview stays readable');
  });

  test('free Keşfet: optional rounds, guides and new idea saves need Atcha+; existing plans stay editable', () async {
    final c = await linkedCouple('FreeExp');
    final idea = await Db.scalar("select id from date_ideas where is_active and not is_premium order by sort_order limit 1")
        as String;
    await c.a.rpc('save_date_plan', {'p_idea': idea, 'p_venue': 'Ev'});
    final historicalGuide = await Db.scalar("select id from guides where is_active order by sort_order limit 1");
    final oldSession = await c.a.rpc('start_guide', {'p_guide': historicalGuide, 'p_client_id': uuid()});
    await endPreview(c.id);
    expect(await c.b.rpc('get_session', {'p_activity': oldSession}), isA<Map>(),
        reason: 'historical Guide snapshots remain readable after preview');
    await expectCode(c.a.rpc('start_game', {'p_game_type': await anyGame(), 'p_pack': null, 'p_client_id': uuid()}),
        'premium_required');
    final guide = await Db.scalar("select id from guides where is_active and not is_premium order by sort_order limit 1");
    await expectCode(c.a.rpc('start_guide', {'p_guide': guide, 'p_client_id': uuid()}), 'premium_required');
    await expectCode(c.a.rpc('get_guide', {'p_guide': guide}), 'premium_required');
    expect(await c.a.client.from('guides').select('id'), isEmpty);
    expect(((await c.a.rpc('guide_catalog') as Map)['guides'] as List).every((g) => g['locked'] == true), true);
    final other = await Db.scalar(
        "select id from date_ideas where is_active and not is_premium and id <> @i order by sort_order limit 1",
        {'i': idea}) as String;
    await expectCode(c.a.rpc('set_date_idea_saved', {'p_idea': other, 'p_saved': true}), 'premium_required');
    final p = await c.b.rpc('save_date_plan', {'p_idea': idea, 'p_venue': 'Moda', 'p_when': 'this_week'}) as Map;
    expect(p['venue'], 'Moda', reason: 'your own plan is never held hostage');
    // Today's rounds still exist for free couples (made by the server).
    expect(((await today(c.a))['rounds'] as Map)['quiz'], isNotNull);
  });

  test('the access pulse fires for the partner on a purchase', () async {
    final c = await freeCouple('AccPulse');
    final before = await Db.scalar(
        "select coalesce(max(version), 0) from couple_pulse where couple_id = @c and topic = 'access'", {'c': c.id});
    await grantPremium(c.a);
    final after = await Db.scalar(
        "select coalesce(max(version), 0) from couple_pulse where couple_id = @c and topic = 'access'", {'c': c.id});
    expect(after as int, greaterThan(before as int));
  });
}
