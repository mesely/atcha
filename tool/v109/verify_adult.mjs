// Build 38 backend check on PGlite: the adult packs only reach couples who both
// turned closeness on, and for them one of each day's two rounds is an adult pack.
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

// every (adult pack, game) can fill a round, and the daily questions are there
const per = (await db.query(`select pack_id, game_type_id, count(*)::int n from public.questions
  where pack_id in ('arzu','cesur_gece') group by 1, 2`)).rows;
for (const p of per) assert.ok(p.n >= 5, `${p.pack_id}/${p.game_type_id}: ${p.n}`);
assert.equal(per.filter((p) => p.game_type_id).length, 16, 'eight games in each pack');
assert.equal(per.filter((p) => !p.game_type_id).length, 2, 'daily questions in each pack');

const adult = new Set(['arzu', 'cesur_gece', 'yakinlik']);
const days = Array.from({ length: 14 }, (_, i) => `2026-11-${String(i + 1).padStart(2, '0')}`);
let adultDays = 0;
const seen = new Map();
for (const day of days) {
  for (const c of [on, off]) await db.query('select public.ensure_daily_rounds($1, $2::date)', [c, day]);
}
const rounds = (await db.query(`select couple_id, daily_pick_day::text d, daily_slot, pack_id,
  (select count(distinct i.question_id)::int from activity_items i where i.activity_id = a.id) items
  from activities a where daily_slot is not null order by 1, 2, 3`)).rows;
for (const r of rounds) {
  assert.ok(r.items >= 5, `${r.d} ${r.daily_slot} has ${r.items} items`);
  if (r.couple_id === off) assert.ok(!adult.has(r.pack_id), `${r.d}: adult pack ${r.pack_id} for a couple without consent`);
}
// 1.1 (daily intimacy, tool/v110/verify_today.mjs): the day's closeness round rotates over every rung the
// couple allows instead of being an adult pack every day, so here: closeness every day, adult on most days.
const tier = Object.fromEntries((await db.query(`select id, intimacy_tier t from public.content_packs`)).rows.map((p) => [p.id, p.t]));
for (const day of days) {
  const mine = rounds.filter((r) => r.couple_id === on && r.d === day);
  assert.equal(mine.length, 2, `${day}: two rounds`);
  assert.ok(mine.some((r) => tier[r.pack_id] >= 1), `${day}: a round about closeness (${mine.map((r) => r.pack_id)})`);
  const n = mine.filter((r) => adult.has(r.pack_id)).length;
  assert.ok(n <= 1, `${day}: at most one adult round, got ${n} (${mine.map((r) => r.pack_id)})`);
  adultDays += n;
  for (const r of mine) if (adult.has(r.pack_id)) seen.set(r.pack_id, (seen.get(r.pack_id) ?? 0) + 1);
}
assert.ok(adultDays >= 6, `adult rounds on ${adultDays} of 14 days`);
assert.ok(seen.has('arzu'), 'the free adult pack is used');
console.log('adult packs by day:', Object.fromEntries(seen), '- ok');
process.exit(0);
