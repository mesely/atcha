// Applies generated content SQL (build_sql.py output) to the migrated schema in PGlite, twice (idempotent), and
// checks what a game will see: counts, statuses, variants that keep the source's correct text, explanations
// without option letters, and that every ready question carries its review evidence.
//   ATCHA_PGLITE=<path to @electric-sql/pglite> node tool/dus/verify_content.mjs file.sql [more.sql]
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
for (const file of process.argv.slice(2)) {
  const sql = fs.readFileSync(file, 'utf8');
  await db.exec(sql);
  await db.exec(sql);
}
const by = await q(`select origin, status, ready, count(*)::int n from dus_questions group by 1,2,3 order by 1,2,3`);
console.table(by);
const playable = (await q(`select count(*)::int n from dus_questions_playable`))[0].n;
const srcReady = (await q(`select count(*)::int n from dus_questions where origin <> 'variant' and ready`))[0].n;
const variants = (await q(`select count(*)::int n from dus_questions where origin = 'variant'`))[0].n;
console.log({ playable, srcReady, variants });

// a variant keeps its source's correct text; its explanation and stem are the source's
const bad = await q(`
  select v.id from dus_questions v join dus_questions p on p.id = v.parent_id
  where (select o ->> 'text' from jsonb_array_elements(v.options) o where o ->> 'key' = v.correct_key)
     is distinct from (select o ->> 'text' from jsonb_array_elements(p.options) o where o ->> 'key' = p.correct_key)
     or v.stem <> p.stem or v.explanation <> p.explanation or v.statements is distinct from p.statements`);
assert.equal(bad.length, 0, 'every variant keeps its source\'s right answer');
// no letter references in explanations or key points
const letters = await q(`select id, explanation from dus_questions
  where explanation ~ '(^|[^A-Za-zÇĞİÖŞÜçğıöşü])([A-E] (şıkkı|seçeneği)|[A-E]\\))' or array_to_string(key_points, ' ') ~ '(^|[^A-Za-zÇĞİÖŞÜçğıöşü])([A-E] (şıkkı|seçeneği)|[A-E]\\))'`);
assert.equal(letters.length, 0, 'no option letters in explanations: ' + JSON.stringify(letters));
// reviewed questions have their reviews; official ones are ÖSYM's and generated ones are original
const thin = await q(`select d.id from dus_questions d where d.status = 'ai_verified'
  and (select count(*) from dus_question_reviews r where r.question_id = d.id and r.verdict = 'agree') < 3`);
assert.equal(thin.length, 0, 'an ai_verified question has at least three agreeing passes');
const tiers = await q(`select id from dus_questions where (status = 'official' and origin <> 'osym') or (status = 'generated' and origin <> 'original')`);
assert.equal(tiers.length, 0, 'official = ÖSYM question, generated = original question');
// a ready variant needs a ready source (view does that); count them
assert.equal(playable, srcReady + (await q(`select count(*)::int n from dus_questions v join dus_questions p on p.id = v.parent_id where p.ready`))[0].n);
console.table(await q(`select branch_id, count(*)::int n from dus_questions where origin = 'osym' group by 1 order by 1`));
console.table(await q(`select question_type, count(*)::int n from dus_questions where origin = 'osym' group by 1 order by 1`));
console.log('content checks passed');
process.exit(0);
