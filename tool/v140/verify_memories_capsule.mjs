// Atcha 1.4 memories and capsule check on PGlite (every migration).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v140/verify_memories_capsule.mjs
//
// What it proves
//   * memory_week_streak: Monday-to-Sunday weeks on the couple's calendar; this week counts once it has a
//     memory, an empty this week keeps last week's streak alive, an empty whole week ends it; the recent dots;
//   * monthly_card_json: `answers` has every question both answered and shared once the answers opened (never
//     a skipped or private one, never the promises), and nothing before the answers opened;
//   * capsule_json: `sealed` lists every sealed, unopened capsule of both people (author and day, never the
//     body or the photo path); drafts and opened ones stay out; the other fields keep their shape.
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const as = (u) => db.exec(`select set_config('request.jwt.claim.sub', '${u}', false)`);
const A = '31000000-0000-0000-0000-000000014001';
const B = '31000000-0000-0000-0000-000000014002';
const C = '41000000-0000-0000-0000-000000014001';
await db.exec(`
  insert into auth.users (id, email) values ('${A}','a@v140.test'),('${B}','b@v140.test');
  insert into public.profiles (id, display_name, locale) values ('${A}','Hilal','tr'),('${B}','Selman','tr')
    on conflict (id) do update set display_name = excluded.display_name;
  insert into public.couples (id, status, connected_at, timezone) values ('${C}', 'active', now() - interval '400 days', 'Europe/Istanbul');
  insert into public.couple_members (couple_id, user_id) values ('${C}','${A}'),('${C}','${B}');`);

// ─── 1. the weekly memory streak ─────────────────────────────────────────────────────────────────
const week = (await q(`select date_trunc('week', now() at time zone 'Europe/Istanbul')::date w`))[0].w;
const weekStart = new Date(week);
// A moment in the week `back` weeks ago, at noon Istanbul on its Wednesday.
const inWeek = (back) => new Date(weekStart.getTime() - back * 7 * 864e5 + 2 * 864e5 + 9 * 3600e3).toISOString();
const addMemory = async (back, by = A) => {
  await as(by);
  await db.query(`insert into memories (couple_id, title, happened_on, created_at) values ($1, 'Bir anı', current_date - 400, $2)`,
    [C, inWeek(back)]);
};
const streak = async () => { await as(A); return (await q(`select public.memory_week_streak() j`))[0].j; };

let s = await streak();
assert.deepEqual([s.weeks, s.this_week, s.recent.length], [0, false, 6], 'no memories: no streak');
assert.ok(s.recent.every((d) => d === false));
// three weeks in a row before this one, none yet this week: alive at 3
for (const back of [1, 2, 3]) await addMemory(back, back === 2 ? B : A);
s = await streak();
assert.equal(s.weeks, 3, 'this week empty so far: the streak is still alive');
assert.equal(s.this_week, false);
assert.deepEqual(s.recent, [false, false, true, true, true, false]);
// a memory added by either of you this week: it counts and extends
await addMemory(0, B);
s = await streak();
assert.deepEqual([s.weeks, s.this_week], [4, true], 'this week counts once it has one');
assert.equal(s.recent.at(-1), true);
// two in one week count once
await addMemory(0, A);
assert.equal((await streak()).weeks, 4);
// a gap (week 4 empty) ends the older run: week 5 does not count
await addMemory(5);
assert.equal((await streak()).weeks, 4, 'an empty week ends the streak');
// the week turns on Monday 00:00 Istanbul, not UTC: Sunday 23:30 Istanbul belongs to the week before
await db.query(`delete from memories where couple_id = $1`, [C]);
await as(A);
await db.query(`insert into memories (couple_id, title, happened_on, created_at) values ($1, 'Pazar gecesi', current_date, $2)`,
  [C, new Date(weekStart.getTime() - 30 * 60e3 - 3 * 3600e3).toISOString()]);
s = await streak();
assert.deepEqual([s.weeks, s.this_week], [1, false], 'Sunday 23:30 Istanbul is last week');
// another couple's memories never count
await db.query(`delete from memories where couple_id = $1`, [C]);
const D = '41000000-0000-0000-0000-000000014002', X = '31000000-0000-0000-0000-000000014003';
await db.exec(`insert into auth.users (id, email) values ('${X}','x@v140.test');
  insert into public.couples (id, status) values ('${D}', 'solo');
  insert into public.couple_members (couple_id, user_id) values ('${D}','${X}');`);
await as(X);
await db.query(`insert into memories (couple_id, title, happened_on) values ($1, 'Başka', current_date)`, [D]);
assert.equal((await streak()).weeks, 0, 'only your couple');
await db.exec(`select set_config('request.jwt.claim.sub', '', false)`);
await assert.rejects(q(`select public.memory_week_streak()`), /not_authenticated/);
console.log('memory_week_streak ok');

// ─── 2. a postcard's questions and both answers ──────────────────────────────────────────────────
const R = '51000000-0000-0000-0000-000000014001';
await db.exec(`
  insert into monthly_reviews (id, couple_id, month, plan, created_by)
    values ('${R}', '${C}', '2026-10-01', array['rsp_02','tme_01','apr_03','opn_02','opn_01','fut_07','opn_12'], '${A}');
  insert into monthly_review_members (review_id, user_id, submitted_at) values ('${R}','${A}', now()), ('${R}','${B}', now());
  insert into monthly_review_answers (review_id, user_id, item_key, heart, body, choice, skipped, shared) values
    ('${R}','${A}','rsp_02', 4, null, null, false, true), ('${R}','${B}','rsp_02', 2, null, null, false, true),
    ('${R}','${A}','opn_01', null, 'Huzur', null, false, true), ('${R}','${B}','opn_01', null, 'Kahve', null, false, true),
    ('${R}','${A}','opn_02', null, 'Kadıköy yürüyüşü', null, false, true), ('${R}','${B}','opn_02', null, 'Pazar kahvaltısı', null, false, true),
    ('${R}','${A}','tme_01', 5, null, null, false, false), ('${R}','${B}','tme_01', 5, null, null, false, true),
    ('${R}','${A}','apr_03', null, null, null, true, true), ('${R}','${B}','apr_03', null, 'Kahvemi yapması', null, false, true),
    ('${R}','${A}','opn_12', null, 'Daha çok yürüyüş', null, false, true), ('${R}','${B}','opn_12', null, 'Bir hafta sonu kaçamağı', null, false, true);
  insert into monthly_cards (review_id, couple_id, month, scene) values ('${R}', '${C}', '2026-10-01', 'lying');`);
const card = async (u) => (await q(`select public.monthly_card_json(c.id, $1) j from monthly_cards c where c.review_id = $2`, [u, R]))[0].j;
let cj = await card(A);
assert.deepEqual(cj.answers, [], 'nothing before the answers opened');
await db.exec(`update monthly_reviews set revealed_at = now() where id = '${R}'`);
cj = await card(A);
const keys = [...new Set(cj.answers.map((a) => a.key))].sort();
assert.deepEqual(keys, ['opn_01', 'opn_02', 'rsp_02'], 'only questions both answered and shared; no promises');
for (const k of keys) {
  const pair = cj.answers.filter((a) => a.key === k);
  assert.equal(pair.length, 2);
  assert.deepEqual(pair.map((a) => a.mine), [true, false], `${k}: yours first`);
}
assert.equal(cj.answers.find((a) => a.key === 'rsp_02' && !a.mine).heart, 2);
assert.equal(cj.answers.find((a) => a.key === 'opn_02' && a.mine).body, 'Kadıköy yürüyüşü');
const cb = await card(B);
assert.equal(cb.answers.find((a) => a.key === 'opn_02' && a.mine).body, 'Pazar kahvaltısı', 'mine is the viewer');
// the other fields keep their shape
for (const f of ['id', 'month', 'scene', 'plan', 'seal', 'sealed_at', 'topic', 'words', 'promises']) assert.ok(f in cj, f);
assert.equal(cj.words.length, 2);
assert.deepEqual(cj.promises.map((p) => p.mine), [true], 'promises: the partner\'s only once sealed');
await as(A);
const cards = (await q(`select public.monthly_review_cards() j`))[0].j;
assert.equal(cards[0].answers.length, 6, 'the Biz list carries them');
console.log('monthly_card_json ok');

// ─── 3. every sealed capsule of both of you ──────────────────────────────────────────────────────
const cap = async (u) => { await as(u); return (await q(`select public.capsule_state() j`))[0].j; };
const K1 = '61000000-0000-0000-0000-000000014001', K2 = '61000000-0000-0000-0000-000000014002';
let cs = await cap(A);
assert.deepEqual(cs.sealed, [], 'none yet');
await as(A);
await q(`select public.capsule_seal($1, 'Sevgili biz', current_date + 400)`, [K1]);
await as(B);
await q(`select public.capsule_seal($1, 'Gizli mektup', current_date + 60)`, [K2]);
cs = await cap(A);
assert.equal(cs.sealed.length, 2, 'both people\'s capsules');
assert.deepEqual(cs.sealed.map((c) => [c.id, c.mine]), [[K2, false], [K1, true]], 'the soonest first');
assert.equal(cs.sealed[0].author_id, B);
assert.ok(cs.sealed.every((c) => c.opens_on && c.ready === false && c.days_left > 0));
const raw = JSON.stringify(cs);
assert.ok(!raw.includes('Gizli') && !raw.includes('Sevgili') && !raw.includes('photo_path'), 'never the content');
// stable fields
assert.equal(cs.mine.id, K1);
assert.equal(cs.partner.id, K2);
for (const f of ['today', 'mine', 'partner', 'opened']) assert.ok(f in cs, f);
assert.deepEqual(Object.keys(cs.partner).sort(), ['days_left', 'has_photo', 'id', 'opens_on', 'ready']);
// the partner sees the same list, with mine flipped
const csb = await cap(B);
assert.deepEqual(csb.sealed.map((c) => c.mine), [true, false]);
// a draft (photo still uploading) is not sealed: not listed
await db.exec(`delete from time_capsules where id = '${K1}'`);
await as(A);
await q(`select public.capsule_begin($1)`, [K1]);
cs = await cap(A);
assert.deepEqual(cs.sealed.map((c) => c.id), [K2], 'a draft is not on the list');
// opened ones leave the list
await db.exec(`update time_capsules set opens_on = current_date, sealed_at = now() - interval '61 days' where id = '${K2}'`);
cs = await cap(A);
assert.equal(cs.sealed[0].ready, true);
await as(A);
await q(`select public.capsule_open($1, 'Zaman kapsülü')`, [K2]);
cs = await cap(A);
assert.deepEqual(cs.sealed, [], 'opened: off the list');
assert.equal(cs.opened.length, 1);
console.log('capsule_json ok');

// ── Atcha+ is gone: nothing is refused or locked for the plan ──
await db.exec(`reset role`);
const one = async (sql) => (await db.query(sql)).rows[0].v;
assert.equal(await one(`select public.couple_is_premium('${C}') as v`), true);
assert.equal(await one(`select public.couple_access('${C}') as v`), 'paid', 'an active couple is open');
assert.equal(await one(`select public.couple_access('${D}') as v`), 'solo');
assert.equal(await one(`select public.couple_access(null) as v`), 'solo');
console.log('open plan ok');
console.log('v140 memories and capsule: all checks passed');
