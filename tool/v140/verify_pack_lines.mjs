// 1.4 topic lines on PGlite (every migration):
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v140/verify_pack_lines.mjs
//
// What it proves
//   * every active topic has a Turkish one-line description, short and not its bare title;
//   * get_today_all's topic carries that line next to the id, the title and the warm-up game;
//   * the rest of get_today_all keeps its shape (week, rhythm, journey, together).
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;

const packs = await q(`select id, title->>'tr' title, today_line->>'tr' line from content_packs where is_active order by id`);
assert.ok(packs.length >= 30, `expected the 30 active topics, got ${packs.length}`);
for (const p of packs) {
  assert.ok(p.line, `${p.id} has no line`);
  assert.ok(p.line.length <= 30, `${p.id}: "${p.line}" is too long for one line`);
  assert.notEqual(p.line.toLocaleLowerCase('tr'), p.title.toLocaleLowerCase('tr'), `${p.id} only repeats its title`);
  assert.ok(!/\d/.test(p.line), `${p.id}: no counts in the line`);
}
await assert.rejects(db.query(`update content_packs set today_line = '{"en":"x"}' where id = 'para'`), /check/i,
  'a line needs its Turkish text');

const a = '31000000-0000-0000-0000-000000014001', b = '31000000-0000-0000-0000-000000014002';
const c = '41000000-0000-0000-0000-000000014001';
await db.exec(`
  insert into auth.users (id, email) values ('${a}','a@v140.test'),('${b}','b@v140.test');
  insert into public.profiles (id, display_name, locale) values ('${a}','A','tr'),('${b}','B','tr')
    on conflict (id) do update set locale = 'tr';
  insert into public.couples (id, status, connected_at) values ('${c}', 'active', now() - interval '30 days');
  insert into public.couple_members (couple_id, user_id) values ('${c}','${a}'),('${c}','${b}');
  select set_config('request.jwt.claim.sub', '${a}', false);`);
const today = (await q(`select public.get_today_all('Europe/Istanbul') j`))[0].j;
assert.ok(today.topic?.id, 'Today names its topic');
const pack = packs.find((p) => p.id === today.topic.id);
assert.deepEqual(today.topic.line, { tr: pack.line }, 'the topic carries its line');
assert.ok(today.topic.title?.tr, 'the title stays');
assert.ok('game' in today.topic, 'the warm-up game stays');
for (const k of ['week', 'rhythm', 'month_days', 'together', 'journey']) assert.ok(k in today, `${k} stays`);
console.log(`ok: ${packs.length} topic lines; Today: ${today.topic.id} — ${today.topic.line.tr}`);
