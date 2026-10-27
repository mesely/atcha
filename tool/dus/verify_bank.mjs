// DUS question bank checks on PGlite: shape, the guard trigger (keys, statements,
// variants), the review counters and the "ready" bar, and that no app user can
// read any of it.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/dus/verify_bank.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const rejects = (sql, msg, params = []) =>
  assert.rejects(db.query(sql, params), (e) => String(e.message).includes(msg), `expected "${msg}"`);

// fixed data
assert.equal((await q(`select count(*)::int n from dus_branches`))[0].n, 16);
assert.equal((await q(`select sum(exam_questions)::int n from dus_branches where section='TBT'`))[0].n, 40);
assert.equal((await q(`select sum(exam_questions)::int n from dus_branches where section='KBT'`))[0].n, 80);
assert.equal((await q(`select count(distinct wheel_label)::int n from dus_branches`))[0].n, 15, 'fifteen slices on the wheel');
assert.equal((await q(`select count(*)::int n from dus_game_formats`))[0].n, 4);

const opts = (keys = ['A', 'B', 'C', 'D', 'E']) => JSON.stringify(keys.map((k) => ({ key: k, text: `Seçenek ${k}` })));
let n = 0;
const ins = (over = {}) => {
  n += 1;
  const r = {
    origin: 'original', branch: 'anatomi', type: 'single_choice', stem: `Soru ${n}`, options: opts(), key: 'C',
    explanation: 'Kısa açıklama.', statements: null, hash: `h${n}`, parent: null, variant: null, source: null, number: null,
    reorder: true, figure: false, figureNote: null, ...over,
  };
  return db.query(
    `insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, statements,
       content_hash, parent_id, variant_no, source_id, source_number, options_reorderable, has_figure, figure_note)
     values ($1,$2,$3,$4,$5::jsonb,$6,$7,$8::jsonb,$9,$10,$11,$12,$13,$14,$15,$16) returning id, ready, status, quality_score`,
    [r.origin, r.branch, r.type, r.stem, r.options, r.key, r.explanation, r.statements, r.hash, r.parent, r.variant,
      r.source, r.number, r.reorder, r.figure, r.figureNote],
  ).then((x) => x.rows[0]);
};

// a good question starts as an unready draft
const parent = await ins();
assert.equal(parent.status, 'draft');
assert.equal(parent.ready, false);

// guard: keys and answer
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('original','anatomi','single_choice','x','${opts()}'::jsonb,'F','e','bad1')`, 'not one of the options');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('original','anatomi','single_choice','x','${opts(['A', 'A', 'C'])}'::jsonb,'A','e','bad2')`, 'distinct');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('original','anatomi','single_choice','x','[{"key":"A","text":""},{"key":"B","text":"b"}]'::jsonb,'A','e','bad3')`, 'no text');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('original','yok_branş','single_choice','x','${opts()}'::jsonb,'A','e','bad4')`, 'violates foreign key');
// duplicates
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('original','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','h1')`, 'duplicate key');

// statements belong to statement_combo only
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, statements)
  values ('original','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','bad5','[{"key":"I","text":"a"}]'::jsonb)`, 'only a statement_combo');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('original','anatomi','statement_combo','x','${opts()}'::jsonb,'A','e','bad6')`, 'needs its statements');
await ins({ type: 'statement_combo', statements: JSON.stringify([{ key: 'I', text: 'a' }, { key: 'II', text: 'b' }, { key: 'III', text: 'c' }]) });
// a figure says what it shows
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, has_figure)
  values ('original','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','bad7', true)`, 'says what the figure shows');

// variants: another letter, same branch, never a copy of a sibling, never from a variant
const v1 = await ins({ origin: 'variant', parent: parent.id, variant: 1, key: 'A' });
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, parent_id, variant_no)
  values ('variant','anatomi','single_choice','x','${opts()}'::jsonb,'C','e','bad8','${parent.id}',2)`, 'another letter than its source');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, parent_id, variant_no)
  values ('variant','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','bad9','${parent.id}',2)`, 'duplicate key');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, parent_id, variant_no)
  values ('variant','fizyoloji','single_choice','x','${opts()}'::jsonb,'B','e','bad10','${parent.id}',2)`, 'stays in its source');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, parent_id, variant_no)
  values ('variant','anatomi','single_choice','x','${opts()}'::jsonb,'B','e','bad11','${v1.id}',2)`, 'not from a variant');
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('variant','anatomi','single_choice','x','${opts()}'::jsonb,'B','e','bad12')`, 'source question does not exist');
const tied = await ins({ reorder: false, key: 'E' });
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, parent_id, variant_no)
  values ('variant','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','bad13','${tied.id}',1)`, 'cannot be reordered');
// four variants fill the four other letters of five
for (const [i, k] of [['2', 'B'], ['3', 'D'], ['4', 'E']]) await ins({ origin: 'variant', parent: parent.id, variant: Number(i), key: k });
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, parent_id, variant_no)
  values ('variant','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','bad14','${parent.id}',1)`, 'duplicate key');
assert.equal((await q(`select count(*)::int n from dus_questions where parent_id = $1`, [parent.id]))[0].n, 4);

// an official question needs its source and a unique number
const src = (await q(`insert into dus_sources (kind, year, session, title) values ('osym_full', 2017, null, 'DUS 2017') returning id`))[0].id;
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash)
  values ('osym','anatomi','single_choice','x','${opts()}'::jsonb,'A','e','bad15')`, 'violates check');
await ins({ origin: 'osym', source: src, number: 7 });
await rejects(`insert into dus_questions (origin, branch_id, question_type, stem, options, correct_key, explanation, content_hash, source_id, source_number)
  values ('osym','anatomi','single_choice','y','${opts()}'::jsonb,'A','e','bad16','${src}',7)`, 'duplicate key');

// review passes: ready needs three agreeing passes (or an expert) and no disagreement
const review = (id, reviewer, verdict, key = 'C') =>
  db.query(`insert into dus_question_reviews (question_id, reviewer, verdict, proposed_key) values ($1,$2,$3,$4)`, [id, reviewer, verdict, key]);
const state = async (id) => (await q(`select status, quality_score::float s, verification_passes p, verification_disagreements d, ready from dus_questions where id=$1`, [id]))[0];
const t = (await ins({ key: 'C' })).id;
await review(t, 'ai:a', 'agree');
await review(t, 'ai:b', 'agree');
let s = await state(t);
assert.deepEqual([s.status, s.s, s.p, s.ready], ['draft', 66, 2, false], 'two agreeing passes are not enough');
await review(t, 'ai:c', 'agree');
s = await state(t);
assert.deepEqual([s.status, s.s, s.p, s.ready], ['ai_verified', 100, 3, true]);
await review(t, 'ai:d', 'disagree', 'D');
s = await state(t);
assert.equal(s.ready, false, 'one disagreement takes it out again');
assert.equal(s.status, 'draft');
assert.ok(s.s < 100);
const e = (await ins({ key: 'B' })).id;
await review(e, 'expert:dr', 'agree', 'B');
s = await state(e);
assert.deepEqual([s.status, s.s, s.ready], ['expert_approved', 100, true]);
// withdrawn is never ready
await db.query(`update dus_questions set status='cancelled' where id=$1`, [e]);
s = await state(e);
assert.equal(s.ready, false);

// what a game may serve: a ready question, and the variants of a ready source
const playable = async (id) => (await q(`select count(*)::int n from dus_questions_playable where id=$1`, [id]))[0].n;
const pr = (await ins({ key: 'D' })).id;
const pv = (await ins({ origin: 'variant', parent: pr, variant: 1, key: 'A' })).id;
assert.equal(await playable(pr), 0, 'a draft is not served');
assert.equal(await playable(pv), 0, 'nor its variant');
for (const r of ['ai:a', 'ai:b', 'ai:c']) await review(pr, r, 'agree', 'D');
assert.equal(await playable(pr), 1);
assert.equal(await playable(pv), 1, 'a variant follows its source');
await db.query(`update dus_questions set cancelled = true where id = $1`, [pv]);
assert.equal(await playable(pv), 0, 'a withdrawn variant is not served');
await review(pr, 'ai:d', 'disagree', 'A');
assert.equal(await playable(pr), 0);

// accepted tiers: an ÖSYM question (their key) and a generated one are served without review passes
const tier = async (status, over = {}) => {
  const r = await ins(over);
  await db.query(`update dus_questions set status = $2 where id = $1`, [r.id, status]);
  return r.id;
};
const off = await tier('official', { origin: 'osym', source: src, number: 99 });
assert.equal((await state(off)).ready, true, 'an official question is ready on ÖSYM\'s key');
assert.equal(await playable(off), 1);
const offVar = (await ins({ origin: 'variant', parent: off, variant: 1, key: 'A' })).id;
assert.equal(await playable(offVar), 1, 'a variant of an official question is served');
const gen = await tier('generated');
assert.equal((await state(gen)).ready, true, 'a generated question is served');
await review(off, 'ai:x', 'disagree', 'A');
s = await state(off);
assert.deepEqual([s.status, s.ready], ['draft', false], 'a disagreement pulls even an official question');
await rejects(`update dus_questions set status = 'maybe' where id = '${gen}'`, 'violates check constraint');

// the SQL builder: a source question, its four variants, idempotent on a second run
const sql = execFileSync('python3', ['tool/dus/build_sql.py', 'tool/dus/fixtures/synthetic.jsonl'], { encoding: 'utf8' });
await db.exec(sql);
await db.exec(sql);
const built = await q(`select origin, variant_no, correct_key, topic_id from dus_questions where stem = 'Test sorusu?' order by variant_no nulls first`);
assert.deepEqual(built.map((r) => r.correct_key), ['C', 'A', 'B', 'D', 'E']);
assert.equal(built[0].topic_id, 'anatomi.kranial-sinirler');
assert.ok((await q(`select count(*)::int n from dus_topics`))[0].n >= 100, 'the taxonomy is loaded');
assert.equal((await q(`select count(*)::int n from dus_question_reviews r join dus_questions d on d.id = r.question_id where d.stem = 'Test sorusu?'`))[0].n, 1, 'a review is not added twice');

// private: an app user reads nothing
await db.exec(`reset role; set role authenticated;`);
for (const table of ['dus_branches', 'dus_topics', 'dus_game_formats', 'dus_sources', 'dus_questions', 'dus_question_reviews', 'dus_questions_playable']) {
  await assert.rejects(db.query(`select 1 from ${table} limit 1`), (err) => String(err.message).includes('permission denied'), table);
}
await db.exec(`reset role; set role anon;`);
await assert.rejects(db.query(`select 1 from dus_questions limit 1`), (err) => String(err.message).includes('permission denied'));
await db.exec(`reset role`);

console.log('dus question bank: all checks passed');
process.exit(0);
