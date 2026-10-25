// Atcha 1.0.9 backend checks on PGlite: sealed notes, Günün hâli, Bu akşam
// konuşalım, Konuş pins and the push budget.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v109/verify.mjs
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
-- Supabase's default privileges: authenticated may select public tables
-- (RLS decides which rows); the migrations revoke writes.
grant usage on schema public to authenticated;
grant select on public.answers, public.activities, public.activity_items, public.daily_moods, public.talk_topics to authenticated;
grant execute on function public.is_couple_member(uuid), public.is_item_revealed(uuid), public.partner_id(),
  public.my_couple_id(), public.can_discuss(uuid) to authenticated;`);

const as = async (uid, sql, params = []) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${uid}', false);`);
  try { return (await db.query(sql, params)).rows; } finally { await db.exec('reset role'); }
};
const one = async (uid, sql, params = []) => (await as(uid, sql, params))[0];
const rejects = async (uid, sql, code, params = []) => {
  await assert.rejects(as(uid, sql, params), (e) => String(e.message).includes(code), `expected ${code}`);
};

// A daily round of five choice items for couple 1.
const day = (await db.query(`select public.couple_day('${c1}') d`)).rows[0].d.toISOString().slice(0, 10);
await db.exec(`select public.ensure_daily_rounds('${c1}', '${day}')`);
const round = (await db.query(`select a.id from public.activities a where a.couple_id='${c1}' and a.daily_slot='game'`)).rows[0].id;
const items = (await db.query(`select id, options from public.activity_items where activity_id=$1 order by position`, [round])).rows;
assert.ok(items.length >= 3, 'a daily round to play');
const pick = (it) => {
  const o = it.options;
  const first = Array.isArray(o) && o.length ? o[0].id : null;
  return first == null ? { choice: 'a' } : { choice: first };
};
const fmt = (await db.query(`select format from public.activity_items where id=$1`, [items[0].id])).rows[0].format;
const value = fmt === 'binary' || fmt === 'choice' ? pick(items[0]) : (fmt === 'scale' ? { scale: 3 } : pick(items[0]));

// ─── 1. Notes stay sealed until both answered ─────────────────────────────────
await one(A, `select public.submit_answer($1, $2::jsonb, null, gen_random_uuid(), null, $3) r`,
  [items[0].id, JSON.stringify(value), '  Çünkü geçen yaz…  ']);
const mineA = await one(A, `select note from public.answers where item_id=$1 and user_id=$2`, [items[0].id, A]);
assert.equal(mineA.note, 'Çünkü geçen yaz…', 'own note, trimmed');
const peek = await as(B, `select user_id, note from public.answers where item_id=$1`, [items[0].id]);
assert.equal(peek.length, 0, 'the partner cannot read the sealed answer or its note (RLS)');
const extrasB = (await one(B, `select public.item_extras($1) e`, [items[0].id])).e;
assert.equal(extrasB.partner_note, undefined, 'no partner note in the payload before the reveal');
const extrasA = (await one(A, `select public.item_extras($1) e`, [items[0].id])).e;
assert.equal(extrasA.mine_note, 'Çünkü geçen yaz…');
// A resubmits without a note: the note stays; an empty note clears it.
await one(A, `select public.submit_answer($1, $2::jsonb, null, gen_random_uuid()) r`, [items[0].id, JSON.stringify(value)]);
assert.equal((await one(A, `select note from public.answers where item_id=$1 and user_id=$2`, [items[0].id, A])).note,
  'Çünkü geçen yaz…', 'resubmitting without p_note keeps the note (1.0.8 clients)');
await one(A, `select public.set_answer_note($1, $2) r`, [items[0].id, 'Bir not daha']);
await rejects(B, `select public.set_answer_note('${items[0].id}', 'x')`, 'not_found');
await rejects(A, `select public.submit_answer('${items[1].id}', '${JSON.stringify(pick(items[1]))}'::jsonb, null, gen_random_uuid(), null, '${'x'.repeat(281)}')`, 'invalid_answer');
// B answers: now both read both notes.
await one(B, `select public.submit_answer($1, $2::jsonb, null, gen_random_uuid(), null, 'Benim notum') r`, [items[0].id, JSON.stringify(value)]);
const open = await as(B, `select user_id, note from public.answers where item_id=$1 order by user_id`, [items[0].id]);
assert.deepEqual(open.map((r) => r.note), ['Bir not daha', 'Benim notum'], 'after the reveal both notes are readable');
assert.equal((await one(B, `select public.item_extras($1) e`, [items[0].id])).e.partner_note, 'Bir not daha');
await rejects(B, `select public.item_answers_json('${items[0].id}')`, 'permission denied');
const disc = (await one(A, `select public.get_discussion($1) d`, [round])).d;
assert.equal(disc.items[0].partner_note, 'Benim notum', 'the result carries the partner note');
assert.equal(disc.items[1].partner_note, undefined, 'unrevealed items carry none');
assert.deepEqual((await one(C, `select public.item_extras($1) e`, [items[0].id])).e, {}, 'another couple sees nothing');

// ─── 2. Günün hâli ────────────────────────────────────────────────────────────
await rejects(A, `select public.set_daily_mood('angry')`, 'invalid_request');
const set1 = (await one(A, `select public.set_daily_mood('tired', 'hug') m`)).m;
assert.equal(set1.mine.mood, 'tired');
await rejects(B, `select public.daily_moods_json('${c1}')`, 'permission denied');
const today = (await one(B, `select public.get_today_all(null) t`)).t;
assert.equal(today.moods.partner.mood, 'tired', 'Today carries the partner state');
assert.equal(today.moods.partner.need, 'hug');
await one(A, `select public.set_daily_mood('tired', 'talk') m`);
const moodPushes = (await db.query(`select count(*)::int n from public.notification_outbox where user_id='${B}' and kind='partner_mood'`)).rows[0].n;
assert.equal(moodPushes, 1, 'one partner_mood push a day, however often the state changes');
const replied = (await one(B, `select public.reply_daily_mood('here') m`)).m;
assert.equal(replied.partner.reply, 'here');
assert.equal((await one(A, `select public.get_today_all(null) t`)).t.moods.mine.reply, 'here', 'you see the reply on your state');
await one(A, `select public.set_daily_mood('good') m`);
assert.ok((await one(A, `select public.get_today_all(null) t`)).t.moods.mine.reply == null, 'a new state clears the old reply');
assert.equal((await as(C, `select * from public.daily_moods where couple_id='${c1}'`)).length, 0, 'RLS: another couple reads nothing');
await rejects(A, `insert into public.daily_moods (couple_id, user_id, day, mood) values ('${c1}', '${A}', current_date, 'good')`, 'permission denied');

// ─── 3. Bu akşam konuşalım ────────────────────────────────────────────────────
await rejects(A, `select public.mark_talk_topic('${round}', '${items[2].id}')`, 'not_revealed');
const topic = (await one(A, `select public.mark_talk_topic($1, $2) t`, [round, items[0].id])).t;
assert.equal(topic.created_by_me, true);
assert.equal(topic.activity_id, round);
assert.equal((await one(A, `select public.mark_talk_topic($1) t`, [round])).t.id, topic.id, 'one open topic per thread');
assert.equal((await db.query(`select count(*)::int n from public.notification_outbox where user_id='${B}' and kind='talk_topic'`)).rows[0].n, 1);
const pinsB = (await one(B, `select public.konus_pins() p`)).p;
assert.equal(pinsB.tonight.length, 1);
assert.equal(pinsB.tonight[0].created_by_me, false);
const rowB = (await one(B, `select public.get_discussion($1) d`, [round])).d;
assert.equal(rowB.talk_topic.id, topic.id, 'the thread knows it is tonight\'s topic');
await one(B, `select public.finish_talk_topic($1, true)`, [topic.id]);
assert.ok((await one(A, `select public.konus_pins() p`)).p.tonight[0].talked_at, 'talked topics stay visible for a while');
await rejects(C, `select public.finish_talk_topic('${topic.id}', true)`, 'not_found');

// ─── 4. Konuş: sıra sende and the unread filter ───────────────────────────────
await one(B, `select public.submit_answer($1, $2::jsonb, null, gen_random_uuid()) r`, [items[1].id, JSON.stringify(pick(items[1]))]);
const turnA = (await one(A, `select public.konus_pins() p`)).p.turn;
assert.ok(turnA.some((r) => r.id === round), 'a round your partner answered and you have not finished is your turn');
assert.equal((await one(B, `select public.konus_pins() p`)).p.turn.some((r) => r.id === round), false, 'not the partner\'s turn');
await one(A, `select public.discussion_history('unread') h`);
await rejects(A, `select public.discussion_history('nonsense')`, 'invalid_request');

// ─── 5. Push budget ───────────────────────────────────────────────────────────
await db.exec(`delete from public.notification_outbox; delete from public.analytics_events;`);
const q = (user, kind, key, extra = '') => db.exec(`insert into public.notification_outbox
  (user_id, kind, ref_id, dedupe_key, couple_id, actor_id, deliver_after, expires_at${extra ? ', ' + extra.split('=')[0] : ''})
  values ('${user}', '${kind}', null, '${key}', '${c2}', '${user === C ? D : C}', now() - interval '1 minute', now() + interval '1 day'${extra ? ', ' + extra.split('=')[1] : ''})`);
const status = async (key) => (await db.query(`select delivery_status s from public.notification_outbox where dedupe_key=$1`, [key])).rows[0].s;
await q(C, 'game_started', 'k-started');
await q(C, 'game_turn', 'k-turn-1');
await db.exec(`select public.apply_push_budget()`);
assert.equal(await status('k-started'), 'skipped_quiet', '"started" never pushes; the inbox keeps it');
assert.equal(await status('k-turn-1'), 'queued', 'the first turn push goes out');
await db.exec(`update public.notification_outbox set sent_at = now(), delivery_status = 'sent' where dedupe_key = 'k-turn-1'`);
await q(C, 'game_turn', 'k-turn-2');
await q(C, 'reveal_ready', 'k-results-1');
await db.exec(`select public.apply_push_budget()`);
assert.equal(await status('k-turn-2'), 'skipped_bundled', 'a second "your turn" inside 45 minutes is bundled');
assert.equal(await status('k-results-1'), 'queued', 'results are their own bundle');
// Medium/low budget: three a day, one low.
for (const k of ['m1', 'm2', 'm3', 'm4']) await q(C, 'gentle_reminder', k);
await q(C, 'partner_reacted', 'l1');
await q(C, 'memory_added', 'l2');
await db.exec(`select public.apply_push_budget()`);
const st = {};
for (const k of ['m1', 'm2', 'm3', 'm4', 'l1', 'l2']) st[k] = await status(k);
assert.deepEqual([st.m1, st.m2, st.m3, st.m4], ['queued', 'queued', 'queued', 'skipped_budget'], 'three medium pushes a day');
assert.equal(st.l1, 'skipped_budget', 'no room left for a low push after three medium ones');
assert.equal(st.l2, 'skipped_budget');
// In the app right now: activity pushes wait in the inbox.
await db.exec(`insert into public.analytics_events (user_id, couple_id, name, props) values ('${D}', '${c2}', 'discuss_opened', '{}')`);
await q(D, 'partner_answered', 'k-present');
await q(D, 'discussion_message', 'k-msg');
await db.exec(`select public.apply_push_budget()`);
assert.equal(await status('k-present'), 'skipped_present', 'no "partner answered" push while you are in the app');
assert.equal(await status('k-msg'), 'queued', 'a message still pushes unless you are reading that thread');
// The wrapper still claims through the 1.0.8 claimer.
const claimed = (await db.query(`select * from public.claim_notifications(50)`)).rows;
assert.ok(claimed.every((r) => !['k-started', 'k-turn-2', 'm4'].includes(r.dedupe_key)));
assert.ok(claimed.length >= 1, 'claim_notifications still returns due rows');

// ─── 6. The ritual reminder follows the person's own hour ─────────────────────
const tz = 'Europe/Istanbul';
await db.exec(`update public.couples set timezone='${tz}' where id='${c2}'`);
await db.exec(`do $$ declare i int; it uuid; begin
  for i in 1..6 loop
    insert into public.activities (id, couple_id, kind, day) values (gen_random_uuid(), '${c2}', 'daily', current_date - i) ;
  end loop;
end $$;`);
const acts = (await db.query(`select id from public.activities where couple_id='${c2}' and kind='daily' order by day`)).rows;
let n = 0;
for (const a of acts) {
  const it = (await db.query(`insert into public.activity_items (activity_id, couple_id, position, format, mode, prompt, options)
    values ($1, '${c2}', 0, 'text', 'match', '{"tr":"?"}', null) returning id`, [a.id])).rows[0].id;
  n++;
  await db.exec(`insert into public.answers (item_id, couple_id, user_id, value, client_id, created_at)
    values ('${it}', '${c2}', '${C}', '{"text":"x"}', gen_random_uuid(),
            ((current_date - ${n})::timestamp + interval '19 hours 20 minutes') at time zone '${tz}')`);
}
assert.equal((await db.query(`select public.habit_hour('${c2}', '${C}') h`)).rows[0].h, 19, 'habit hour = the hour you usually answer');
assert.equal((await db.query(`select public.habit_hour('${c2}', '${D}') h`)).rows[0].h, null, 'no habit yet: the chosen hour is used');

console.log('1.0.9 backend: notes sealed until both answered (RLS and payloads), Günün hâli (one push a day, reply, RLS), Bu akşam konuşalım (revealed only, one per thread, done), Konuş pins and unread filter, push budget (quiet, present, bundled, daily cap), habit hour passed.');
