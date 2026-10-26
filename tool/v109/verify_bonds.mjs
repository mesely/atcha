// Build 40 backend check on PGlite: topic_bonds counts what a couple opened
// together, per topic, and nothing of another couple's.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v109/verify_bonds.mjs
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const A = '30000000-0000-0000-0000-00000000000a';
const B = '30000000-0000-0000-0000-00000000000b';
const C = '30000000-0000-0000-0000-00000000000c';
const D = '30000000-0000-0000-0000-00000000000d';
const c1 = '40000000-0000-0000-0000-000000000001';
const c2 = '40000000-0000-0000-0000-000000000002';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test'),('${C}','c@x.test'),('${D}','d@x.test');
insert into public.profiles (id, display_name) values ('${A}','Ada'),('${B}','Bora'),('${C}','Cem'),('${D}','Deniz')
  on conflict (id) do update set display_name = excluded.display_name;
insert into public.couples (id, status, connected_at) values ('${c1}', 'active', now()), ('${c2}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${c1}','${A}'),('${c1}','${B}'),('${c2}','${C}'),('${c2}','${D}');
grant usage on schema public to authenticated;`);

// c1: two revealed items in romantik, one still sealed in derin; c2: three in romantik
const act = async (couple, pack) => (await db.query(
  `insert into activities (couple_id, kind, game_type_id, pack_id) values ($1, 'game', 'predict', $2) returning id`, [couple, pack])).rows[0].id;
const item = (a, couple, pack, pos, revealed) => db.query(
  `insert into activity_items (activity_id, couple_id, position, pack_id, format, mode, prompt, revealed_at)
   values ($1, $2, $3, $4, 'binary', 'match', '{"tr":"x"}'::jsonb, ${revealed ? 'now()' : 'null'})`, [a, couple, pos, pack]);
const a1 = await act(c1, 'romantik');
await item(a1, c1, 'romantik', 0, true);
await item(a1, c1, 'romantik', 1, true);
const a2 = await act(c1, 'derin');
await item(a2, c1, 'derin', 0, false);
const a3 = await act(c2, 'romantik');
for (let p = 0; p < 3; p++) await item(a3, c2, 'romantik', p, true);

const as = async (uid) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${uid}', false);`);
  try { return (await db.query('select public.topic_bonds() as b')).rows[0].b; } finally { await db.exec('reset role'); }
};
assert.deepEqual(await as(A), [{ pack_id: 'romantik', together: 2 }], 'only what was opened, only my couple');
assert.deepEqual(await as(B), [{ pack_id: 'romantik', together: 2 }], 'both partners see the same');
assert.deepEqual(await as(C), [{ pack_id: 'romantik', together: 3 }]);
await db.exec('reset role');
console.log('topic_bonds ok');
process.exit(0);
