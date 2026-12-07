// Atcha 1.4 warm-up bank on PGlite (every migration, 20261208000400_v140_warmup_bank.sql included).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v140/warmup/verify.mjs
//
// What it proves
//   * no written Fark Ettim or Merdiven card is active any more; every active one is a ladder of four short
//     rungs or a row of hearts, presentation null;
//   * the new Hızlı Tur, Hangimiz and Bayrak cards have the shapes of their games;
//   * old cards of those games: the rewritten ones carry their new words under the same id, the kept ones are
//     untouched, every other one is inactive (warmup.json lists all three);
//   * the cards the panel cut, and the r4 ones it has not read yet, are never inserted;
//   * which topic/game pairs cannot fill a round (allowed: topic_game_ok never deals them);
//   * every playable Bugün topic/game deals a full round of its own cards; four weeks of Bugün give a topic,
//     a game (never yesterday's) and a full round every day, all five games over the month;
//   * every one of the 16 Bugün topics keeps three playable games (hard, checked last).
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { db } from '../../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const one = async (sql, params = []) => (await q(sql, params))[0];
const bank = JSON.parse(readFileSync(new URL('./warmup.json', import.meta.url), 'utf8'));
// ─── the catalogue ──────────────────────────────────────────────────────────────────────────────────
assert.equal((await one(`select count(*)::int n from questions
  where is_active and game_type_id in ('fark_ettim', 'merdiven') and format = 'text'`)).n, 0, 'written warm-ups retired');

const bad = await q(`select id from questions where is_active and game_type_id = 'merdiven' and not (
    format = 'rank' and presentation is null and jsonb_array_length(options) = 4
    and (select bool_and(length(o->'label'->>'tr') <= 22) and array_agg(o->>'id' order by o->>'id') = array['a','b','c','d']
         from jsonb_array_elements(options) o))
  union all
  select id from questions where is_active and game_type_id = 'fark_ettim' and not (
    format = 'scale' and presentation is null and options is null and scale_labels->>'kind' = 'hearts'
    and scale_labels->'min' ? 'tr' and scale_labels->'max' ? 'tr')
  union all
  select id from questions where id like 'w140_%' and (not is_active or daily_rank is not null or presentation is not null
    or locales <> array['tr'] or risk <> 'R0' or construct is null or depth is null)
  union all
  select id from questions where id like 'w140_ht_%' and not (game_type_id = 'hizli_tur' and format = 'binary')
  union all
  select id from questions where id like 'w140_hg_%' and not (game_type_id = 'who_more' and format = 'who' and options is null)
  union all
  select id from questions where id like 'w140_bb_%' and not (game_type_id = 'red_green' and format = 'choice'
    and options = (select options from questions where game_type_id = 'red_green' and id not like 'w140_%' and is_active limit 1)
    and follow_up ? 'tr')`);
assert.deepEqual(bad, [], 'shapes');

const ROUND = { merdiven: 2, fark_ettim: 3, hizli_tur: 4, who_more: 3, red_green: 3 };   // daily_round_size
const thin = await q(`select p.id, g.g, count(q.id)::int n, count(q.id) filter (where q.tone <> 'flirty')::int light
  from content_packs p cross join (values ('merdiven'), ('fark_ettim'), ('hizli_tur'), ('who_more'), ('red_green')) g(g)
  left join questions q on q.is_active and q.pack_id = p.id and q.game_type_id = g.g
  where p.is_active group by 1, 2 order by 1, 2`);
assert.ok(thin.length >= 150, `every pack listed (${thin.length / 5} topics)`);
// Quality over coverage: a topic without a full round of a game is allowed; topic_game_ok never deals it.
const unplayable = thin.filter((r) => r.n < ROUND[r.g]).map((r) => `${r.id}/${r.g} ${r.n}/${ROUND[r.g]}`);
console.log(`unplayable (topic/game cards/round): ${unplayable.length}\n  ${unplayable.join(', ')}`);

const rewritten = bank.filter((r) => r.status === 'rewritten');
const kept = bank.filter((r) => r.status === 'unchanged' && !r.id.startsWith('w140_'));
const retired = bank.filter((r) => r.status === 'retired');
const live = Object.fromEntries((await q(`select id, is_active, prompt->>'tr' p, options, follow_up->>'tr' fu
  from questions where id = any($1)`, [[...rewritten, ...kept, ...retired].map((r) => r.id)])).map((r) => [r.id, r]));
for (const r of rewritten) {
  const l = live[r.id];
  assert.ok(l?.is_active && l.p === r.prompt, `rewritten ${r.id}`);
  if (r.old_options) assert.deepEqual(l.options, r.options, `rewritten options ${r.id}`);
  if (r.old_follow_up) assert.equal(l.fu, r.follow_up.tr, `rewritten follow-up ${r.id}`);
}
for (const r of kept) assert.ok(live[r.id]?.is_active && live[r.id].p === r.prompt, `kept ${r.id}`);
for (const r of retired) assert.equal(live[r.id]?.is_active, false, `retired ${r.id}`);
const cut = bank.filter((r) => r.status === 'cut').map((r) => r.id);
assert.equal((await one(`select count(*)::int n from questions where id = any($1)`, [cut])).n, 0, 'cut cards never inserted');
const pending = bank.filter((r) => r.status === 'pending').map((r) => r.id);
assert.equal((await one(`select count(*)::int n from questions where id = any($1)`, [pending])).n, 0, 'pending cards not inserted');
const shipped = bank.filter((r) => r.status === 'new').map((r) => r.id);
assert.equal((await one(`select count(*)::int n from questions where is_active and id = any($1)`, [shipped])).n, shipped.length, 'new cards in');
console.log(`old cards: ${rewritten.length} rewritten, ${kept.length} kept, ${retired.length} retired; new cards: ${shipped.length} in, ${cut.length} cut, ${pending.length} waiting for the panel`);

const counts = Object.fromEntries((await q(`select game_type_id g, count(*)::int n from questions
  where id like 'w140_%' group by 1`)).map((r) => [r.g, r.n]));
for (const g of ['hizli_tur', 'who_more', 'red_green']) assert.ok(counts[g] >= 25, `${g}: ${counts[g]} new`);
console.log('new cards', counts);

// ─── Bugün plays them ───────────────────────────────────────────────────────────────────────────────
const A = '31000000-0000-0000-0000-000000014002', B = '31000000-0000-0000-0000-000000014003';
const C = '41000000-0000-0000-0000-000000014001';
await db.exec(`
  insert into auth.users (id, email) values ('${A}','a@w140.test'),('${B}','b@w140.test');
  insert into public.profiles (id, display_name, locale) values ('${A}','A','tr'),('${B}','B','tr')
    on conflict (id) do update set locale = 'tr';
  insert into public.couples (id, status, connected_at, long_distance) values ('${C}', 'active', now() - interval '200 days', true);
  insert into public.couple_members (couple_id, user_id) values ('${C}','${A}'),('${C}','${B}');
  insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
    ('${A}','${C}',true,true),('${B}','${C}',true,true)
    on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = true, allow_intimate = true;
  update public.couples set preview_started_at = now() - interval '60 days', preview_expires_at = now() - interval '50 days' where id = '${C}';
  insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
    values ('${A}', 'play_store', 'atcha_plus_monthly', 'tok-w140', 'active', true, now() + interval '400 days', 'production', '{}', now());`);

const packs = ['anilar', 'derin', 'eglenceli', 'iletisim', 'iyi_haber', 'romantik', 'sosyal_hayat', 'takdir_minnet',
  'gelecek', 'yanimda', 'uzak_mesafe', 'flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece'];
const GAMES = ['merdiven', 'fark_ettim', 'hizli_tur', 'who_more', 'red_green'];
const FMT = { merdiven: 'rank', fark_ettim: 'scale', hizli_tur: 'binary', who_more: 'who', red_green: 'choice' };
const playable = {};
for (const p of packs) {
  playable[p] = [];
  for (const g of GAMES) if ((await one(`select public.topic_game_ok($1, $2, $3) ok`, [C, p, g])).ok) playable[p].push(g);
}
// every playable pair deals a full round of its own cards
let day = 0;
for (const p of packs) {
  for (const g of playable[p]) {
    day += 1;
    const d = (await one(`select (current_date + 400 + $1::int)::text d`, [day])).d;
    await db.query(`insert into daily_topics (couple_id, day, pack_id, game_type_id, thread)
      values ($1, $2, $3, $4, (select thread from questions where pack_id = $3 and game_type_id = $4 and is_active
                               and thread is not null order by id limit 1))`, [C, d, p, g]);
    await db.query(`select public.ensure_daily_rounds($1, $2::date)`, [C, d]);
    const its = await q(`select i.format::text f, q.pack_id, q.game_type_id, q.depth, q.id from activities a
      join activity_items i on i.activity_id = a.id join questions q on q.id = i.question_id
      where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'quiz' order by i.position`, [C, d]);
    assert.equal(its.length, ROUND[g], `${p}/${g}: a full round`);
    assert.ok(its.every((i) => i.pack_id === p && i.game_type_id === g && i.f === FMT[g]
      && (i.id.startsWith('w140_') || !['merdiven', 'fark_ettim'].includes(g))), `${p}/${g}: ${JSON.stringify(its)}`);
    if (g === 'merdiven') assert.ok(its[0].depth <= its[1].depth, `${p}: the lighter ladder first`);
  }
}
console.log(`ok: ${day} Bugün topic × game rounds built from the bank`);

// ─── four weeks of Bugün, as a couple lives them ─────────────────────────────────────────────────────
const A2 = '31000000-0000-0000-0000-000000014004', B2 = '31000000-0000-0000-0000-000000014005';
const C2 = '41000000-0000-0000-0000-000000014002';
await db.exec(`
  insert into auth.users (id, email) values ('${A2}','c@w140.test'),('${B2}','d@w140.test');
  insert into public.profiles (id, display_name, locale) values ('${A2}','C','tr'),('${B2}','D','tr')
    on conflict (id) do update set locale = 'tr';
  insert into public.couples (id, status, connected_at, long_distance) values ('${C2}', 'active', now() - interval '200 days', true);
  insert into public.couple_members (couple_id, user_id) values ('${C2}','${A2}'),('${C2}','${B2}');
  insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
    ('${A2}','${C2}',true,true),('${B2}','${C2}',true,true)
    on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = true, allow_intimate = true;
  update public.couples set preview_started_at = now() - interval '60 days', preview_expires_at = now() - interval '50 days' where id = '${C2}';
  insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
    values ('${A2}', 'play_store', 'atcha_plus_monthly', 'tok-w140b', 'active', true, now() + interval '400 days', 'production', '{}', now());`);
const days = [];
for (let i = 0; i < 28; i++) {
  const d = (await one(`select (current_date + 900 + $1::int)::text d`, [i])).d;
  await db.query(`select public.ensure_daily_topic($1, $2::date)`, [C2, d]);
  await db.query(`select public.ensure_daily_rounds($1, $2::date)`, [C2, d]);
  const t = await one(`select pack_id p, game_type_id g from daily_topics where couple_id = $1 and day = $2::date`, [C2, d]);
  assert.ok(t?.p && t.g, `day ${i}: a topic and a game (${JSON.stringify(t)})`);
  const its = await q(`select q.pack_id, q.game_type_id, i.format::text f from activities a
    join activity_items i on i.activity_id = a.id join questions q on q.id = i.question_id
    where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'quiz'`, [C2, d]);
  assert.equal(its.length, ROUND[t.g], `day ${i} ${t.p}/${t.g}: a full round`);
  assert.ok(its.every((x) => x.pack_id === t.p && x.game_type_id === t.g && x.f === FMT[t.g]), `day ${i}: ${t.p}/${t.g}`);
  if (i > 0) assert.notEqual(t.g, days[i - 1].g, `day ${i}: not yesterday's game`);
  days.push(t);
}
const games = new Set(days.map((t) => t.g)), topics = new Set(days.map((t) => t.p));
assert.equal(games.size, 5, `four weeks play every game (${[...games]})`);
console.log(`ok: 28 days, ${topics.size} topics, ${games.size} games: ${days.map((t) => `${t.p}/${t.g}`).join(' ')}`);

// ─── every Bugün topic keeps three games (hard) ──────────────────────────────────────────────────────
const few = packs.filter((p) => playable[p].length < 3).map((p) => `${p}: ${playable[p].join(', ')}`);
console.log('playable games per Bugün topic:', Object.fromEntries(packs.map((p) => [p, playable[p].length])));
assert.deepEqual(few, [], 'every Bugün topic keeps three playable games');
console.log('ok: every Bugün topic keeps three playable games');
