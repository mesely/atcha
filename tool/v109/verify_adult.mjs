// Build 38 backend check on PGlite: the adult packs only reach couples who both
// turned closeness on, and for them (1.2) the day's topic is an adult pack on some closeness evenings.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v109/verify_adult.mjs
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const A = '30000000-0000-0000-0000-00000000000a';
const B = '30000000-0000-0000-0000-00000000000b';
const C = '30000000-0000-0000-0000-00000000000c';
const D = '30000000-0000-0000-0000-00000000000d';
const on = '40000000-0000-0000-0000-000000000001';
const off = '40000000-0000-0000-0000-000000000002';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test'),('${C}','c@x.test'),('${D}','d@x.test');
insert into public.profiles (id, display_name, locale) values ('${A}','Ada','tr'),('${B}','Bora','tr'),('${C}','Cem','tr'),('${D}','Deniz','tr')
  on conflict (id) do update set display_name = excluded.display_name, locale = excluded.locale;
insert into public.couples (id, status, connected_at) values ('${on}', 'active', now()), ('${off}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${on}','${A}'),('${on}','${B}'),('${off}','${C}'),('${off}','${D}');
insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
  ('${A}','${on}',true,true),('${B}','${on}',true,true),('${C}','${off}',true,false),('${D}','${off}',true,true)
  on conflict (user_id) do update set allow_flirty = excluded.allow_flirty, allow_intimate = excluded.allow_intimate;`);

const packs = (await db.query(`select id, tone, is_premium, requires_intimate, locales from public.content_packs where id in ('arzu','cesur_gece')`)).rows;
assert.equal(packs.length, 2);
assert.ok(packs.every((p) => p.requires_intimate && p.tone === 'flirty' && p.locales[0] === 'tr'));

// every (adult pack, active game) can fill a warm-up round, and the daily questions are there
// (1.2 Neşter III/IV: five active families with small daily rounds; retired families and rows do not count)
const per = (await db.query(`select q.pack_id, q.game_type_id, count(*)::int n,
    case when q.game_type_id is null then 1 else public.daily_round_size(q.game_type_id, 'quiz') end want
  from public.questions q left join public.game_types g on g.id = q.game_type_id
  where q.pack_id in ('arzu','cesur_gece') and q.is_active and (g.id is null or g.is_active) group by 1, 2`)).rows;
// 1.4: a family short of a full round is never drawn; each pack keeps at least three that can fill one.
for (const id of ['arzu', 'cesur_gece']) {
  const ok = per.filter((p) => p.pack_id === id && p.game_type_id && p.n >= p.want);
  assert.ok(ok.length >= 3, `${id}: only ${ok.map((p) => p.game_type_id)} can fill a round`);
}
assert.equal(per.filter((p) => p.game_type_id).length, 10, 'the five warm-up games in each pack');
assert.equal(per.filter((p) => !p.game_type_id).length, 2, 'daily questions in each pack');

// 1.2 Neşter IV: one topic a day and one warm-up round on it (no second, closeness round); closeness topics
// keep to the closeness evenings (Wednesday, Friday, Saturday) for a couple that turned closeness on.
const adult = new Set(['arzu', 'cesur_gece', 'yakinlik']);
const days = Array.from({ length: 14 }, (_, i) => `2026-11-${String(i + 1).padStart(2, '0')}`);
const seen = new Map();
for (const day of days) {
  for (const c of [on, off]) {
    await db.query('select public.ensure_daily_rounds($1, $2::date)', [c, day]);
    const dq = (await db.query(`select q.pack_id from public.questions q where q.id = public.pick_daily_question($1, $2::date)`, [c, day])).rows[0];
    if (c === off) assert.ok(!dq || !adult.has(dq.pack_id), `${day}: adult daily question ${dq?.pack_id} for a couple without consent`);
  }
}
const rounds = (await db.query(`select couple_id, daily_pick_day::text d, daily_slot, pack_id, game_type_id,
  (select count(distinct i.question_id)::int from activity_items i where i.activity_id = a.id) items
  from activities a where daily_slot is not null order by 1, 2, 3`)).rows;
for (const r of rounds) {
  assert.equal(r.daily_slot, 'quiz', `${r.d}: only the warm-up slot`);
  assert.equal(r.items, (await db.query(`select public.daily_round_size($1, 'quiz') n`, [r.game_type_id])).rows[0].n, `${r.d} ${r.game_type_id} has ${r.items} items`);
  if (r.couple_id === off) assert.ok(!adult.has(r.pack_id), `${r.d}: adult pack ${r.pack_id} for a couple without consent`);
}
const tier = Object.fromEntries((await db.query(`select id, intimacy_tier t from public.content_packs`)).rows.map((p) => [p.id, p.t]));
let adultDays = 0, closenessEvenings = 0, evenings = 0;
for (const day of days) {
  const mine = rounds.filter((r) => r.couple_id === on && r.d === day);
  assert.equal(mine.length, 1, `${day}: one warm-up round`);
  const dow = ((new Date(day).getUTCDay() + 6) % 7) + 1;
  if ([3, 5, 6].includes(dow)) {
    evenings++;
    if (tier[mine[0].pack_id] >= 1) closenessEvenings++;
  }
  if (adult.has(mine[0].pack_id)) {
    adultDays++;
    seen.set(mine[0].pack_id, (seen.get(mine[0].pack_id) ?? 0) + 1);
  }
}
assert.ok(closenessEvenings >= evenings - 2, `closeness on ${closenessEvenings} of ${evenings} closeness evenings`);
// Neşter IV: closeness topics fill at most two evenings a week (five topics share them), so adult topics
// come about twice in two weeks.
assert.ok(adultDays >= 2, `adult rounds on ${adultDays} of 14 days`);
assert.ok(seen.has('arzu'), 'the free adult pack is used');
console.log('adult packs by day:', Object.fromEntries(seen), `| closeness on ${closenessEvenings}/${evenings} evenings - ok`);
process.exit(0);
