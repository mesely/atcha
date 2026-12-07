// Atcha 1.4 day bank on PGlite (every migration):
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v140/day/verify_day.mjs
//
// What it proves
//   * the catalogue after 20261208000500_v140_day_bank.sql is exactly tool/v140/day/day.json: every bank row is
//     active with the bank's wording (rewritten old rows included), the cut ones are not, and every active topic
//     has five or more day questions, and the starter run (daily_rank 1..14) is whole;
//   * every row is a valid day question (presentation 'question', options and hearts in shape, a talk line on
//     every tap format);
//   * for every topic, pick_daily_question gives that topic's question on a day of that topic, on the day's thread
//     when the thread has one, never deeper than a new couple's ceiling while shallower ones remain, and reaches
//     every one of the topic's questions before falling back to another topic.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { db, repo } from '../../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const bank = JSON.parse(fs.readFileSync(`${repo}/tool/v140/day/day.json`, 'utf8'));

// ─── the catalogue ──────────────────────────────────────────────────────────────────────────────
const active = new Set((await q(`select id from questions where is_active and game_type_id is null and daily_rank is not null`)).map((r) => r.id));
for (const r of bank.items) assert.ok(active.has(r.id), `${r.id} is active`);
for (const r of bank.cut_old) assert.ok(!active.has(r.id), `${r.id} left`);
assert.equal(active.size, bank.items.length, 'the active day questions are exactly the bank');
const text = Object.fromEntries((await q(`select id, prompt->>'tr' p from questions where id = any($1)`,
  [bank.items.map((r) => r.id)])).map((r) => [r.id, r.p]));
for (const r of bank.items) assert.equal(text[r.id], r.prompt, `${r.id} (${r.status}) reads as in the bank`);
const packs = (await q(`select id from content_packs where is_active order by id`)).map((r) => r.id);
const perPack = Object.fromEntries((await q(`select pack_id, count(*)::int n from questions
  where is_active and game_type_id is null and daily_rank is not null group by 1`)).map((r) => [r.pack_id, r.n]));
for (const p of packs) assert.ok((perPack[p] ?? 0) >= 5, `${p} has ${perPack[p] ?? 0} day questions`);
const starters = (await q(`select daily_rank r from questions where is_active and game_type_id is null
  and daily_rank <= 14 order by 1`)).map((r) => r.r);
assert.deepEqual(starters, Array.from({ length: 14 }, (_, i) => i + 1), 'the starter run is ranks 1..14 once each');
for (const r of bank.dropped) assert.ok(!active.has(r.id), `${r.id} (final ${r.final}) is not active`);
console.log('day questions per topic:', packs.map((p) => `${p}=${perPack[p]}`).join(' '));

const bad = await q(`select id from questions where id like 'd140_%' and not (
    presentation = 'question' and game_type_id is null and locales = array['tr'] and prompt ? 'tr'
    and (format = 'text' and options is null and scale_labels is null and follow_up is null
      or format = 'choice' and jsonb_array_length(options) between 3 and 4 and follow_up ? 'tr'
      or format = 'binary' and jsonb_array_length(options) = 2 and follow_up ? 'tr'
      or format = 'rank' and jsonb_array_length(options) = 4 and follow_up ? 'tr'
      or format = 'scale' and scale_labels ->> 'kind' = 'hearts' and scale_labels -> 'min' ? 'tr'
         and scale_labels -> 'max' ? 'tr' and follow_up ? 'tr')
    and depth between 1 and 3 and (tone = 'flirty') = (pack_id in ('arzu', 'cesur_gece', 'flortoz', 'yakinlik')))`);
assert.deepEqual(bad, [], 'every new row is a valid day question');
assert.equal((await q(`select count(*)::int n from questions where id like 'd140_%'`))[0].n, bank.items.filter((r) => r.id.startsWith('d140_')).length);

// ─── the picker, topic by topic ───────────────────────────────────────────────────────────────
const A = '31000000-0000-0000-0000-000000000901', B = '31000000-0000-0000-0000-000000000902';
await db.exec(`
  insert into auth.users (id, email) values ('${A}','a@day.test'),('${B}','b@day.test');
  insert into public.profiles (id, display_name, locale) values ('${A}','A','tr'),('${B}','B','tr')
    on conflict (id) do update set locale = 'tr';`);
const DAY = '2026-12-09';
let n = 0;
for (const pack of packs) {
  n += 1;
  const c = `41000000-0000-0000-0000-000000000${String(900 + n)}`;
  await db.exec(`
    insert into public.couples (id, status, connected_at) values ('${c}', 'active', now() - interval '10 days');
    delete from public.couple_members where user_id in ('${A}','${B}');
    insert into public.couple_members (couple_id, user_id) values ('${c}','${A}'),('${c}','${B}');
    insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
      ('${A}','${c}',true,true),('${B}','${c}',true,true)
      on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = true, allow_intimate = true;`);
  const threads = (await q(`select distinct thread from questions where is_active and pack_id = $1
    and game_type_id is null and daily_rank is not null and thread is not null and coalesce(depth, 2) <= 2 order by 1`, [pack])).map((r) => r.thread);
  const thread = threads[0] ?? null;
  await q(`insert into daily_topics (couple_id, day, pack_id, game_type_id, thread) values ($1, $2, $3, null, $4)`,
    [c, DAY, pack, thread]);
  const total = perPack[pack];
  const ceiling = (await q(`select public.daily_depth_ceiling($1, $2) d`, [c, DAY]))[0].d;
  const picked = [];
  for (let guard = 0; guard <= 60; guard += 1) {
    const id = (await q(`select public.pick_daily_question($1, $2) id`, [c, DAY]))[0].id;
    assert.ok(id, `${pack}: a question`);
    const row = (await q(`select pack_id, thread, coalesce(depth, 2) depth from questions where id = $1`, [id]))[0];
    if (row.pack_id !== pack) break;
    picked.push(row);
    await q(`insert into question_skips (couple_id, question_id, reason, day) values ($1, $2, 'skip', $3)`, [c, id, DAY]);
  }
  assert.equal(picked.length, total, `${pack}: every day question is reachable (${picked.length}/${total})`);
  const shallow = picked.filter((r) => r.depth <= ceiling).length;
  assert.ok(picked.slice(0, shallow).every((r) => r.depth <= ceiling), `${pack}: nothing deeper than the ceiling first`);
  if (thread) {
    const first = picked.slice(0, shallow);
    const onThread = first.filter((r) => r.thread === thread).length;
    assert.ok(onThread > 0 && first.slice(0, onThread).every((r) => r.thread === thread), `${pack}: the day's thread first`);
  }
}
console.log(`pick_daily_question: every one of ${packs.length} topics gives its own question, all of them reachable`);
