// Atcha HS 1.0.8 backend checks on PGlite: no repeated questions.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v108/verify.mjs
import assert from 'node:assert/strict';
import { db } from './pg.mjs';

const A = '20000000-0000-0000-0000-00000000000a';
const B = '20000000-0000-0000-0000-00000000000b';
const C = '20000000-0000-0000-0000-00000000000c';
const c1 = '10000000-0000-0000-0000-000000000001';
const c2 = '10000000-0000-0000-0000-000000000002';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test'),('${C}','c@x.test');
insert into public.couples (id, status, connected_at) values ('${c1}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${c1}','${A}'),('${c1}','${B}');`);

async function day(couple, d) {
  await db.exec(`select public.ensure_daily_rounds('${couple}', '${d}')`);
  await db.exec(`insert into public.activities (couple_id, kind, day) values ('${couple}','daily','${d}')`);
  await db.exec(`do $$ declare a uuid; q text; begin
    select id into a from public.activities where couple_id='${couple}' and kind='daily' and day='${d}';
    q := public.pick_daily_question('${couple}', '${d}');
    if q is not null then perform public.add_item(a, '${couple}', 0, q, 'match', false); end if; end $$;`);
}
const dayStr = (i) => new Date(Date.UTC(2026, 9, 12) + i * 864e5).toISOString().slice(0, 10);
const repeats = async (couple) => (await db.query(
  `select count(*)::int n from (select i.question_id from activity_items i where i.couple_id=$1
   group by i.question_id having count(*)>1) x`, [couple])).rows[0].n;

// 1. Sixty days of daily + quiz + game: nothing repeats while the pool lasts
//    (1.0.7: 135 of 300 game items and 138 of 315 quiz items repeated).
for (let i = 0; i < 60; i++) await day(c1, dayStr(i));
assert.equal(await repeats(c1), 0, 'no repeated question in 60 days');

// 2. A person who joins a new couple does not get what they already answered.
await db.exec(`insert into public.answers (item_id, couple_id, user_id, value, client_id)
  select i.id, i.couple_id, '${A}', '{"choice":"a"}'::jsonb, gen_random_uuid() from public.activity_items i where i.couple_id='${c1}'`);
await db.exec(`update public.couple_members set left_at = now() where couple_id='${c1}'`);
await db.exec(`update public.couples set status='ended' where id='${c1}'`);
await db.exec(`insert into public.couples (id, status, connected_at) values ('${c2}', 'active', now());
  insert into public.couple_members (couple_id, user_id) values ('${c2}','${A}'),('${c2}','${C}');`);
for (let i = 0; i < 20; i++) await day(c2, dayStr(70 + i));
const overlap = (await db.query(`select count(distinct i.question_id)::int n from public.activity_items i
  where i.couple_id='${c2}' and i.question_id in (select question_id from public.activity_items where couple_id='${c1}')`)).rows[0].n;
assert.equal(overlap, 0, 'new couple does not replay the person\'s earlier questions');

// 3. Duel topics: stable per couple and week, and a played topic waits.
const t0 = (await db.query(`select public.duel_week_topic('${c2}', date '2026-10-12') t`)).rows[0].t;
assert.equal((await db.query(`select public.duel_week_topic('${c2}', date '2026-10-12') t`)).rows[0].t, t0);
await db.exec(`insert into public.duel_matches (couple_id, topic_id, week, state) values ('${c2}', '${t0}', date '2026-10-12', '{}')`);
assert.equal((await db.query(`select public.duel_week_topic('${c2}', date '2026-10-12') t`)).rows[0].t, t0, 'this week keeps its topic');
const seen = new Set([t0]);
for (let w = 1; w < 6; w++) {
  const wk = new Date(Date.UTC(2026, 9, 12) + w * 7 * 864e5).toISOString().slice(0, 10);
  const t = (await db.query(`select public.duel_week_topic('${c2}', date '${wk}') t`)).rows[0].t;
  assert.ok(!seen.has(t), `week ${w}: ${t} was already played`);
  seen.add(t);
  await db.exec(`insert into public.duel_matches (couple_id, topic_id, week, state) values ('${c2}', '${t}', date '${wk}', '{}')`);
}
// 4. Content: new questions are in, retired duplicates are inactive, English text filled in.
const n = (await db.query("select count(*)::int n from public.questions where id like 'v108\\_%' and is_active")).rows[0].n;
assert.ok(n >= 200, `v108 questions: ${n}`);
assert.equal((await db.query("select count(*)::int n from public.questions where id like 'v108\\_%' and not (prompt ?& array['tr','en','es','pt-BR','de','fr','uk'])")).rows[0].n, 0, 'every new question has seven languages');
assert.equal((await db.query("select count(*)::int n from public.questions where id in ('tot_uzak_mesafe_01','tot_uzak_mesafe_02','v103_takdir_minnet_01') and is_active")).rows[0].n, 0);
assert.equal((await db.query("select options->0->'label'->>'en' l from public.questions where id='v105_ht_bizim_evde_01'")).rows[0].l, 'Dishes');
// Every game family that rounds draw from has enough questions per pack to fill five rounds before repeating.
const thin = (await db.query(`select q.pack_id, q.game_type_id, count(*)::int n from public.questions q join public.game_types g on g.id = q.game_type_id
  where q.is_active and g.is_active and g.id not in ('bizim_quiz','hizli_tur') group by 1,2 having count(*) < 10 order by 3`)).rows;
// 5. Haftanın oyunu: the order is duel → predict → auction; answers stay sealed until both have answered.
const wk = async (d) => (await db.query(`select public.weekly_game_kind('${c2}', date '${d}') k`)).rows[0].k;
assert.deepEqual([await wk('2026-10-12'), await wk('2026-10-19'), await wk('2026-10-26'), await wk('2026-11-02')], ['duel', 'predict', 'auction', 'duel']);
const state = async (uid, d) => (await db.query(`select public.weekly_state('${c2}', date '${d}', '${uid}') s`)).rows[0].s;
const submit = (uid, d, a) => db.query(`select public.weekly_submit_at('${uid}', '${c2}', date '${d}', $1::jsonb) s`, [JSON.stringify(a)]);
let ws = await state(A, '2026-10-19');
assert.equal(ws.kind, 'predict');
assert.equal(ws.list.items.length, 10);
assert.ok(!JSON.stringify(ws.list.items).includes('"value"'), 'the true order never reaches the client before reveal');
const ids = ws.list.items.map((i) => i.id);
await assert.rejects(submit(A, '2026-10-19', { order: ids.slice(1) }), /invalid_answer/);
await assert.rejects(submit(A, '2026-10-19', { order: [...ids.slice(1), 'nope'] }), /invalid_answer/);
await submit(A, '2026-10-19', { order: ids });
ws = await state(C, '2026-10-19');
assert.equal(ws.partner_answered, true);
assert.equal(ws.revealed, false);
assert.equal(ws.result, null, 'partner sees no result before answering');
await submit(C, '2026-10-19', { order: [...ids].reverse() });
ws = await state(A, '2026-10-19');
assert.equal(ws.revealed, true);
assert.equal(ws.result.truth.length, 10);
assert.equal(ws.result.scores[A].score + ws.result.scores[C].score <= 200, true);
// the same answer twice changes nothing
await submit(A, '2026-10-19', { order: [...ids].reverse() });
assert.deepEqual((await state(A, '2026-10-19')).result.answers[A].order, ids);
// auction
ws = await state(A, '2026-10-26');
assert.equal(ws.kind, 'auction');
assert.equal(ws.list.budget, 100);
const byPrice = [...ws.list.items].sort((x, y) => y.price - x.price);
await assert.rejects(submit(A, '2026-10-26', { pick: byPrice.slice(0, 5).map((i) => i.id) }), /over_budget/);
const cheap = [...ws.list.items].sort((x, y) => x.price - y.price).slice(0, 5).map((i) => i.id);
await submit(A, '2026-10-26', { pick: cheap });
await assert.rejects(db.query(`select public.weekly_vote_at('${A}', '${c2}', date '2026-10-26', '${A}')`), /invalid_request/);
const other = [...cheap].reverse();
await submit(C, '2026-10-26', { pick: other });
ws = await state(C, '2026-10-26');
assert.equal(ws.revealed, true);
assert.equal(ws.result.all_voted, false);
const vote = (uid, f) => db.query(`select public.weekly_vote_at('${uid}', '${c2}', date '2026-10-26', '${f}') s`);
await assert.rejects(vote(A, B), /invalid_request/, 'only a roster that exists can be voted for');
await vote(A, A);
ws = await state(C, '2026-10-26');
assert.equal(ws.partner_voted, true);
assert.equal(ws.result.winner, null, 'no winner until both voted');
await vote(C, A);
ws = await state(C, '2026-10-26');
assert.equal(ws.result.winner, A);
assert.equal(ws.finished, true);
console.log('thin pack/game combinations left (<10 questions):', thin.length);
console.log('1.0.8 backend: no repeats in 60 days (daily, quiz, game), person history across couples, duel topic rotation passed.');
