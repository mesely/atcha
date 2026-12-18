// 1.1 backend checks on PGlite: partner guessing is retired, history is not.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v110/verify_prediction_retired.mjs
//
//  * no new guess can be stored (open legacy items stop allowing one), and
//    answering / editing still works;
//  * everything written while guessing existed is still there and readable
//    (answers.prediction, verdicts, item_outcome, the data export);
//  * the Turkish copy of the retired family, the daily pack and the evidence
//    lines no longer speaks of guessing; the only rows that still use the word
//    "tahmin" are listed below with the reason they are not about this;
//  * the weekly game rotates duel → auction (1.2 Neşter IV retired the ranking week, stored `predict`).
import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import path from 'node:path';
import { db, repo } from '../v108/pg.mjs';

const A = '30000000-0000-0000-0000-00000000000a';
const B = '30000000-0000-0000-0000-00000000000b';
const c1 = '40000000-0000-0000-0000-000000000001';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test');
insert into public.profiles (id, display_name) values ('${A}','Ada'),('${B}','Bora')
  on conflict (id) do update set display_name = excluded.display_name;
insert into public.couples (id, status, connected_at) values ('${c1}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${c1}','${A}'),('${c1}','${B}');
grant usage on schema public to authenticated;
grant select on public.answers, public.activities, public.activity_items to authenticated;
grant execute on function public.is_couple_member(uuid), public.is_item_revealed(uuid), public.partner_id(),
  public.my_couple_id() to authenticated;`);

const as = async (uid, sql, params = []) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${uid}', false);`);
  try { return (await db.query(sql, params)).rows; } finally { await db.exec('reset role'); }
};
const one = async (uid, sql, params = []) => (await as(uid, sql, params))[0];
const rejects = async (uid, sql, code, params = []) => {
  await assert.rejects(as(uid, sql, params), (e) => String(e.message).includes(code), `expected ${code}`);
};

// ─── legacy rows, as they exist in production from before 1.0.4 ──────────────
const act = (await db.query(
  `insert into activities (couple_id, kind, game_type_id) values ($1, 'game', 'guess') returning id`, [c1])).rows[0].id;
const item = async (pos, revealed) => (await db.query(
  `insert into activity_items (activity_id, couple_id, position, format, mode, allow_prediction, prompt, revealed_at)
   values ($1, $2, $3, 'text', 'predict', true, '{"tr":"Bir kafede ne söylersin?"}'::jsonb, ${revealed ? 'now()' : 'null'})
   returning id`, [act, c1, pos])).rows[0].id;
const openLegacy = await item(0, false);
const openEdit = await item(1, false);
const revealedLegacy = await item(2, true);
await db.exec(`
insert into answers (item_id, couple_id, user_id, value, prediction, client_id) values
  ('${revealedLegacy}', '${c1}', '${A}', '{"text":"Kahve"}', '{"text":"Çay"}',     gen_random_uuid()),
  ('${revealedLegacy}', '${c1}', '${B}', '{"text":"Çay"}',   '{"text":"Kahve"}',   gen_random_uuid()),
  ('${openEdit}',       '${c1}', '${A}', '{"text":"Su"}',    '{"text":"Limonata"}', gen_random_uuid());
insert into prediction_verdicts (item_id, predictor_id, judge_id, couple_id, verdict)
  values ('${revealedLegacy}', '${B}', '${A}', '${c1}', 'close');`);

// Run this migration again over that data: it is idempotent and it is the one
// that closes the open legacy items.
const file = path.join(repo, 'supabase/migrations/20261028002000_v110_prediction_retired.sql');
await db.exec(await fs.readFile(file, 'utf8'));

// ─── 1. no new guess can be stored ───────────────────────────────────────────
const flags = Object.fromEntries((await db.query(
  `select id, allow_prediction from activity_items where id in ($1, $2, $3)`, [openLegacy, openEdit, revealedLegacy])).rows
  .map((r) => [r.id, r.allow_prediction]));
assert.equal(flags[openLegacy], false, 'an open legacy item no longer allows a guess');
assert.equal(flags[openEdit], false);
assert.equal(flags[revealedLegacy], true, 'a revealed item keeps the flag as a record');

await rejects(B, `select public.submit_answer($1, '{"text":"Su"}'::jsonb, '{"text":"Çay"}'::jsonb, gen_random_uuid())`,
  'invalid_answer', [openLegacy]);
assert.equal((await db.query(`select count(*)::int n from answers where item_id=$1`, [openLegacy])).rows[0].n, 0,
  'the refused answer stored nothing');
await one(B, `select public.submit_answer($1, '{"text":"Su"}'::jsonb, null, gen_random_uuid())`, [openLegacy]);
assert.equal((await db.query(`select prediction from answers where item_id=$1 and user_id=$2`, [openLegacy, B])).rows[0].prediction,
  null, 'an answer without a guess stores none');

// An edit of an answer that already carries a (historic) guess keeps it.
await one(A, `select public.submit_answer($1, '{"text":"Soda"}'::jsonb, null, gen_random_uuid())`, [openEdit]);
const edited = (await db.query(`select value, prediction from answers where item_id=$1 and user_id=$2`, [openEdit, A])).rows[0];
assert.deepEqual(edited.value, { text: 'Soda' }, 'the edit lands');
assert.deepEqual(edited.prediction, { text: 'Limonata' }, 'the old guess is history, not erased');

assert.equal((await db.query(`select verdict from prediction_verdicts where item_id=$1`, [revealedLegacy])).rows[0].verdict, 'close',
  'the verdict that was given before is still there, unchanged');

// ─── 2. history stays readable and exportable ────────────────────────────────
const outcome = (await one(A, `select public.item_outcome($1) o`, [revealedLegacy])).o;
assert.ok(outcome.my_prediction !== undefined && outcome.partner_prediction !== undefined,
  'item_outcome still reports how the old guesses landed');
const exported = JSON.stringify((await one(A, `select public.export_my_data() d`)).d);
assert.ok(exported.includes('my_prediction'), 'the data export still carries the guesses');
assert.ok(exported.includes('Çay'), 'and the answers');

// ─── 3. nothing new is created with a guess ──────────────────────────────────
const before = new Set((await db.query(`select id from activity_items where allow_prediction`)).rows.map((r) => r.id));
const day = (await db.query(`select public.couple_day('${c1}') d`)).rows[0].d.toISOString().slice(0, 10);
await db.exec(`select public.ensure_daily('${c1}')`);
await db.exec(`select public.ensure_daily_rounds('${c1}', '${day}')`);
const after = (await db.query(`select id from activity_items where allow_prediction`)).rows.map((r) => r.id);
assert.deepEqual(after.filter((id) => !before.has(id)), [], 'daily generation never allows a guess');

// ─── 4. the words ────────────────────────────────────────────────────────────
const tr = async (sql) => (await db.query(sql)).rows;
assert.equal((await tr(`select title ->> 'tr' t from game_types where id = 'guess'`))[0].t, 'Sırayla Sorular');
assert.ok(!(await tr(`select description ->> 'tr' d from content_packs where id = 'gunluk'`))[0].d.includes('tahmin'));
const sened = (await tr(`select shows ->> 'tr' s, limits ->> 'tr' l from evidence_sources where id = 'sened_2017'`))[0];
assert.ok(!/tahmin/i.test(sened.s + sened.l), 'the evidence line speaks of knowing, not guessing');
assert.ok(!/tahmin/i.test((await tr(`select applies ->> 'tr' a from content_set_evidence where set_id = 'empathic_accuracy'`))[0].a));

// Every row of every text column that still says "tahmin", and why that is
// not about guessing your partner's answer.
const allowed = {
  // an in-person game: a taste, a sound, a shadow, a book cover; 1.2 (v120_ideas): how the two-ingredient dessert turned out
  'date_ideas.body': ['di_esya_silueti', 'di_iki_malzeme_tatli', 'di_sahaf_kapaklari', 'di_ses_haritasi', 'di_tadim_sofrasi'],
  // 1.2 (v120_together): an in-person game, a hidden ingredient in a toast (the together ideas are off Today since Neşter IV, the rows stay)
  'together_ideas.body': ['tg_surpriz_malzemeli_tost'],
};  // 20261028001000 rewrote the two daily rows (d_225, d_243) that still framed a guess: no question uses the word.
// 1.2 added questions.follow_up (the conversation line after the reveal): it must not frame a guess either.
// 1.4: two Hangi Bayrak? stories describe someone who guesses; neither asks the couple to guess.
const stories = ['v120_n3_ar_by_07', 'w140_bb_il_01'];
assert.deepEqual((await tr(`select id from questions where (prompt::text ~* 'tahmin' or follow_up::text ~* 'tahmin') order by id`)).map((r) => r.id), stories,
  'no daily or game question, nor its conversation line, asks for a guess');
const cols = await tr(`select table_name, column_name from information_schema.columns where table_schema = 'public'
  and data_type in ('text', 'jsonb', 'character varying')
  and table_name in (select table_name from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE')`);
const found = {};
for (const c of cols) {
  const n = (await db.query(`select count(*)::int n from public."${c.table_name}" where "${c.column_name}"::text ~* 'tahmin'`)).rows[0].n;
  if (n) found[`${c.table_name}.${c.column_name}`] = n;
}
// 1.4's spoken journeys are charades: watching a scene and guessing it aloud is the game, not a stored guess.
for (const k of Object.keys(found)) if (k.startsWith('guides.')) delete found[k];
assert.deepEqual(found, { 'date_ideas.body': 5, 'questions.prompt': 2, 'together_ideas.body': 1 }, 'only the listed rows use the word');
const rows = {
  'date_ideas.body': (await tr(`select id from date_ideas where body::text ~* 'tahmin' order by id`)).map((r) => r.id),
  'together_ideas.body': (await tr(`select id from together_ideas where body::text ~* 'tahmin' order by id`)).map((r) => r.id),
};
assert.deepEqual(rows, allowed);
const fns = await tr(`select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.prosrc ~* 'tahmin' order by 1`);
assert.deepEqual(fns, [], 'no notification or RPC text speaks of guessing');

// ─── 5. the weekly game still rotates, and is the same for both of you ───────
// 1.2 Neşter IV: the ranking week (stored as predict) is retired; the weekly game is the duel and the auction.
const kinds = (await tr(`select public.weekly_game_kind('${c1}', d::date) k
  from generate_series(date '2026-10-12', date '2026-11-16', interval '7 days') d order by d`)).map((r) => r.k);
assert.deepEqual(kinds, ['duel', 'auction', 'duel', 'auction', 'duel', 'auction'], 'duel → auction');
assert.equal((await tr(`select count(*)::int n from weekly_lists where kind = 'predict' and is_active`))[0].n, 0, 'no ranking list is live');
const lists = await tr(`select id, title ->> 'tr' t, subtitle ->> 'tr' s from weekly_lists where kind = 'predict'`);
assert.ok(lists.every((l) => !/tahmin/i.test(l.t + (l.s ?? ''))), 'and none of the old ranking lists speaks of guessing');

console.log('prediction retired ok');
process.exit(0);
