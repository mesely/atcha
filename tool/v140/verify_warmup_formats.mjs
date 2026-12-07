// 1.4 warm-up formats on PGlite (every migration): nothing written in the warm-up.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> tool/v111/heavy.sh node tool/v140/verify_warmup_formats.mjs
//
// What it proves
//   * round sizes: Hızlı Tur 4, Merdiven 2 (a ladder takes longer), Fark Ettim 3, the others 3; the catalogue's
//     lines say what the games are without counts;
//   * an active Merdiven card is a ranking of four, an active Fark Ettim card a row of hearts; the written cards
//     can still be switched off and touched while inactive; every active warm-up card in the bank has the shape;
//   * 28 days: every warm-up drawn holds no written card, Merdiven rounds are two ladders, Fark Ettim three hearts;
//   * a topic plays Merdiven with two unseen ladders, whatever their depths;
//   * a ladder is answered with every option once, hearts with 1–5; a written card from before still takes words.
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const as = (u) => db.exec(`select set_config('request.jwt.claim.sub', '${u}', false)`);
const rejects = async (sql, params, why) => {
  let failed = false;
  await db.exec('savepoint s');
  try {
    await db.query(sql, params);
  } catch {
    failed = true;
  }
  await db.exec(failed ? 'rollback to savepoint s' : 'release savepoint s');
  assert.ok(failed, why);
};
const U = (n) => `31000000-0000-0000-0000-0000000014${String(n).padStart(2, '0')}`;
const C = (n) => `41000000-0000-0000-0000-0000000014${String(n).padStart(2, '0')}`;

// ─── 1. round sizes and the catalogue ───────────────────────────────────────────────────────────
const sizes = Object.fromEntries((await q(`select g, public.daily_round_size(g, 'quiz') n
  from unnest(array['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']) g`)).map((r) => [r.g, r.n]));
assert.deepEqual(sizes, { hizli_tur: 4, who_more: 3, red_green: 3, fark_ettim: 3, merdiven: 2 });
for (const g of await q(`select id, round_size, subtitle from game_types where id in ('merdiven', 'fark_ettim')`)) {
  assert.equal(g.round_size, sizes[g.id], `${g.id}: Keşfet's round is today's`);
  assert.ok(!/\d|acele|basamak\./i.test(g.subtitle.tr), `${g.id}: a count in "${g.subtitle.tr}"`);
}

// ─── 2. the shape of the cards ──────────────────────────────────────────────────────────────────
await db.exec('begin');
const opts = (n) => JSON.stringify(Array.from({ length: n }, (_, i) => ({ id: 'abcdef'[i], label: { tr: `S${i}` } })));
const ins = `insert into questions (id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, is_active)
  values ($1, 'eglenceli', $2, $3, '{"tr":"Soru?"}', $4::jsonb, $5::jsonb, 'light', $6)`;
const hearts = JSON.stringify({ kind: 'hearts', min: { tr: 'Biraz' }, max: { tr: 'Çok' } });
await rejects(ins, ['t140_md_text', 'merdiven', 'text', null, null, true], 'an active written Merdiven card');
await rejects(ins, ['t140_md_three', 'merdiven', 'rank', opts(3), null, true], 'a ladder of three');
await rejects(ins, ['t140_fe_text', 'fark_ettim', 'text', null, null, true], 'an active written Fark Ettim card');
await rejects(ins, ['t140_fe_coins', 'fark_ettim', 'scale', null, JSON.stringify({ min: { tr: 'a' }, max: { tr: 'b' } }), true],
  'Fark Ettim on coins');
await db.query(ins, ['t140_md_ok', 'merdiven', 'rank', opts(4), null, true]);
await db.query(ins, ['t140_fe_ok', 'fark_ettim', 'scale', null, hearts, true]);
await db.query(ins, ['t140_md_old', 'merdiven', 'text', null, null, false]);
await db.query(`update questions set thread = 'x' where id = 't140_md_old'`);
await rejects(`update questions set is_active = true where id = 't140_md_old'`, [], 'a written card switched back on');
await db.exec('rollback');
const bad = await q(`select id from questions where is_active and (
    (game_type_id = 'merdiven' and not (format = 'rank' and jsonb_array_length(options) = 4))
 or (game_type_id = 'fark_ettim' and not (format = 'scale' and scale_labels ->> 'kind' = 'hearts')))`);
assert.deepEqual(bad, [], 'every active warm-up card has its shape');
const bank = Object.fromEntries((await q(`select game_type_id g, count(*)::int n from questions
  where is_active and game_type_id in ('merdiven', 'fark_ettim') group by 1`)).map((r) => [r.g, r.n]));
console.log('active cards:', bank);

// ─── 3. a month of warm-ups ─────────────────────────────────────────────────────────────────────
const a = U(2), b = U(3);
await db.exec(`
  insert into auth.users (id, email) values ('${a}','a@w140.test'),('${b}','b@w140.test');
  insert into public.profiles (id, display_name, locale) values ('${a}','A','tr'),('${b}','B','tr')
    on conflict (id) do update set locale = 'tr';
  insert into public.couples (id, status, connected_at) values ('${C(1)}', 'active', now() - interval '200 days');
  insert into public.couple_members (couple_id, user_id) values ('${C(1)}','${a}'),('${C(1)}','${b}');
  insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
    ('${a}','${C(1)}',true,false),('${b}','${C(1)}',true,false)
    on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = excluded.allow_flirty;
  insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
    values ('${a}', 'play_store', 'atcha_plus_monthly', 'tok-w140', 'active', true, now() + interval '400 days', 'production', '{}', now());
  alter table answers alter column client_id set default gen_random_uuid();`);
const start = new Date('2026-12-14T00:00:00Z'); // a Monday
const dayOf = (i) => new Date(start.getTime() + i * 864e5).toISOString().slice(0, 10);
const seen = {};
for (let i = 0; i < 28; i++) {
  const day = dayOf(i);
  await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), day]);
  const items = await q(`select a.game_type_id g, i.format::text f, i.scale_labels ->> 'kind' k, jsonb_array_length(i.options) o
    from activities a join activity_items i on i.activity_id = a.id
    where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'quiz'`, [C(1), day]);
  if (!items.length) continue;
  const g = items[0].g;
  seen[g] = (seen[g] ?? 0) + 1;
  assert.ok(items.every((x) => x.f !== 'text'), `${day}: a written warm-up (${g})`);
  if (g in sizes) assert.equal(items.length, sizes[g], `${day}: ${g} round of ${items.length}`);
  if (g === 'merdiven') assert.ok(items.every((x) => x.f === 'rank' && x.o === 4), `${day}: a Merdiven card is not a ladder of four`);
  if (g === 'fark_ettim') assert.ok(items.every((x) => x.f === 'scale' && x.k === 'hearts'), `${day}: Fark Ettim without hearts`);
  // the couple plays the day (the no-repeat memory moves on)
  await db.query(`insert into answers (item_id, couple_id, user_id, value)
    select i.id, $1, u.id, case i.format when 'rank' then jsonb_build_object('rank', (select jsonb_agg(o -> 'id') from jsonb_array_elements(i.options) o))
      when 'scale' then '{"scale": 4}' when 'binary' then jsonb_build_object('choice', i.options -> 0 -> 'id')
      when 'choice' then jsonb_build_object('choice', i.options -> 0 -> 'id') when 'who' then '{"who":"me"}' else '{"text":"x"}' end
    from activity_items i join activities a on a.id = i.activity_id cross join (values ($2::uuid), ($3::uuid)) u(id)
    where a.couple_id = $1 and a.daily_pick_day = $4::date on conflict do nothing`, [C(1), a, b, day]);
}
console.log('28 days of warm-ups:', seen);

// ─── 4. a topic plays Merdiven with two unseen ladders, whatever their depths ───────────────────
await db.exec('begin');
await db.exec(`update questions set is_active = false where game_type_id = 'merdiven' and pack_id = 'eglenceli'`);
await db.query(ins, ['t140_md_x1', 'merdiven', 'rank', opts(4), null, true]);
await db.query(ins, ['t140_md_x2', 'merdiven', 'rank', opts(4), null, true]);
await db.exec(`update questions set depth = 2 where id in ('t140_md_x1', 't140_md_x2')`);
assert.equal((await q(`select public.topic_game_ok($1, 'eglenceli', 'merdiven') ok`, [C(1)]))[0].ok, true,
  'two unseen ladders on one depth make a round');
await db.exec(`update questions set is_active = false where id = 't140_md_x2'`);
assert.equal((await q(`select public.topic_game_ok($1, 'eglenceli', 'merdiven') ok`, [C(1)]))[0].ok, false, 'one ladder is not a round');
await db.exec('rollback');

// ─── 5. answers ─────────────────────────────────────────────────────────────────────────────────
const day = dayOf(40);
const pack = (await q(`select pack_id from questions where is_active and game_type_id = 'merdiven'
  group by 1 having count(*) >= 2 order by 1 limit 1`))[0].pack_id;
await db.query(`insert into daily_topics (couple_id, day, pack_id, game_type_id) values ($1, $2::date, $3, 'merdiven')`, [C(1), day, pack]);
await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), day]);
const ladder = await q(`select i.id, i.options from activities a join activity_items i on i.activity_id = a.id
  where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'quiz' order by i.position`, [C(1), day]);
assert.equal(ladder.length, 2, 'a Merdiven warm-up is two ladders');
const ids = ladder[0].options.map((o) => o.id);
const submit = (item, value) => q(`select public.submit_answer($1, $2::jsonb, null, gen_random_uuid()) r`, [item, JSON.stringify(value)]);
await as(a);
await db.exec('begin');
await rejects(`select public.submit_answer($1, $2::jsonb, null, gen_random_uuid())`, [ladder[0].id, JSON.stringify({ rank: ids.slice(0, 3) })],
  'a ladder with a rung empty');
await rejects(`select public.submit_answer($1, $2::jsonb, null, gen_random_uuid())`, [ladder[0].id, JSON.stringify({ text: 'x' })],
  'words on a ladder');
await db.exec('commit');
await submit(ladder[0].id, { rank: [...ids].reverse() });
await as(b);
await submit(ladder[0].id, { rank: ids });

const heartsDay = dayOf(41);
const heartsPack = (await q(`select pack_id from questions where is_active and game_type_id = 'fark_ettim'
  group by 1 having count(*) >= 3 order by 1 limit 1`))[0].pack_id;
await db.query(`insert into daily_topics (couple_id, day, pack_id, game_type_id) values ($1, $2::date, $3, 'fark_ettim')`, [C(1), heartsDay, heartsPack]);
await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), heartsDay]);
const gifts = await q(`select i.id from activities a join activity_items i on i.activity_id = a.id
  where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'quiz' order by i.position`, [C(1), heartsDay]);
assert.equal(gifts.length, 3, 'a Fark Ettim warm-up is three cards');
await as(a);
await db.exec('begin');
await rejects(`select public.submit_answer($1, '{"scale": 6}'::jsonb, null, gen_random_uuid())`, [gifts[0].id], 'six hearts');
await db.exec('commit');
await submit(gifts[0].id, { scale: 5 });

// a written card from before, still in a round, still takes words
const old = (await q(`select id from questions where not is_active and game_type_id = 'merdiven' and format = 'text' limit 1`))[0].id;
const act = (await q(`insert into activities (couple_id, kind, game_type_id, pack_id) values ($1, 'game', 'merdiven', 'eglenceli') returning id`, [C(1)]))[0].id;
const oldItem = (await q(`select public.add_item($1, $2, 0, $3, 'match', false) id`, [act, C(1), old]))[0].id;
await submit(oldItem, { text: 'Pazar sabahları radyo sesi' });

console.log('ok: warm-up formats');
process.exit(0);
