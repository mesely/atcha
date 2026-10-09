// Türk kültürü paketi (20261009000400_kultur_paketi.sql) and the catalog
// metadata (20261009000500_content_tags.sql).
import 'package:test/test.dart';

import 'support/harness.dart';

const free = ['kayin_aile', 'sinirlar', 'bizim_evde'];
const premium = ['dugun_nisan', 'gelenek_degerler', 'para_hayat'];
const games = ['predict', 'this_or_that', 'who_more', 'what_would_you_do', 'red_green'];

void main() {
  setUpHarness();

  test('six packs, free and premium as planned, each playable in every game', () async {
    final rows = await Db.sql(
        "select id, is_premium from content_packs where id = any(@ids::text[]) and is_active order by id",
        {'ids': [...free, ...premium]});
    expect({for (final r in rows) r[0]: r[1]},
        {for (final p in free) p: false, for (final p in premium) p: true});
    for (final pack in [...free, ...premium]) {
      for (final game in games) {
        final n = await Db.scalar(
            'select count(*) from questions where pack_id = @p and game_type_id = @g and is_active',
            {'p': pack, 'g': game});
        expect(n, greaterThanOrEqualTo(5), reason: '$pack/$game');
      }
    }
  });

  test('the owner examples ship word for word', () async {
    for (final s in [
      'Partnerin kıyafetine karışsa tepkin ne olur?',
      'Partnerimin kıyafetime karışması ayrılık sebebidir.',
      'Partnerinin ailesi seni kabul etmezse ne yaparsın?',
      'Partnerinin ailesi senden hayat tarzını değiştirmeni istese ne yaparsın?',
    ]) {
      expect(
          await Db.scalar("select count(*) from questions where is_active and position(@s in prompt->>'tr') > 0", {'s': s}),
          1,
          reason: s);
    }
  });

  test('a free culture pack plays in the preview; a premium one stays locked once it ends', () async {
    final c = await linkedCouple('Kultur');
    final game = await c.a.rpc('start_game', {'p_game_type': 'what_would_you_do', 'p_pack': 'kayin_aile', 'p_client_id': uuid()});
    await endPreview(c.id);
    final s = await c.a.rpc('get_session', {'p_activity': game}) as Map;
    final items = (s['items'] as List).cast<Map>();
    expect(items, isNotEmpty);
    final qids = await Db.sql('select question_id from activity_items where activity_id = @a::uuid', {'a': game});
    expect(qids.map((r) => r[0]).toList(), everyElement(startsWith('k_ka_wwyd_')));
    await expectCode(
        c.a.rpc('start_game', {'p_game_type': 'predict', 'p_pack': 'para_hayat', 'p_client_id': uuid()}), 'premium_required');
  });

  test('every catalog question is tagged; nothing risky is active or daily', () async {
    expect(await Db.scalar("select count(*) from questions where is_active and construct is null and id not like 't\\_%'"), 0);
    expect(await Db.scalar("select count(*) from questions where is_active and risk = 'R3'"), 0);
    expect(await Db.scalar("select count(*) from questions where daily_rank is not null and risk not in ('R0', 'R1')"), 0);
    expect(
        await Db.scalar("select count(*) from questions where is_active and tone = 'flirty' and coalesce(intensity, 'low') <> 'low'"),
        0);
    // The location-tracking and call-your-family red/green items are retired; the flirt item asks about each other.
    expect(await Db.scalar("select is_active from questions where id = 'rg_kiskanclik_03'"), isFalse);
    expect(await Db.scalar("select is_active from questions where id = 'rg_aile_04'"), isFalse);
    expect(await Db.scalar("select prompt->>'tr' from questions where id = 'who_flortoz_01'"),
        'Hangimiz öbürüne daha çok kur yapar?');
  });

  test('culture daily questions join the daily pool after the onboarding run', () async {
    final first = await Db.scalar("select min(daily_rank) from questions where id like 'k\\_%' and daily_rank is not null");
    expect(first, 15);
    final n = await Db.scalar("select count(*) from questions where id like 'k\\_%' and daily_rank is not null");
    expect(n, greaterThan(100));
  });
}
