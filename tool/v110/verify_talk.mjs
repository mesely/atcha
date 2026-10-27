// Atcha 1.1 backend checks on PGlite: "Konuşalım mı?" — free talk topics
// (a topic, a time, both, or just the result they came from), the limit of
// three, who is told, where the notification opens, the reminder at the
// chosen time, the old mark_talk_topic path, RLS and the data export.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v110/verify_talk.mjs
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
grant usage on schema public to authenticated;
grant select on public.answers, public.activities, public.activity_items, public.talk_topics to authenticated;
grant execute on function public.is_couple_member(uuid), public.is_item_revealed(uuid), public.partner_id(),
  public.my_couple_id(), public.can_discuss(uuid) to authenticated;`);

const as = async (uid, sql, params = []) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${uid}', false);`);
  try { return (await db.query(sql, params)).rows; } finally { await db.exec('reset role'); }
};
const one = async (uid, sql, params = []) => (await as(uid, sql, params))[0];
const rejects = async (uid, sql, code, params = []) => {
  await assert.rejects(as(uid, sql, params), (e) => String(e.message).includes(code), `expected ${code}: ${sql}`);
};
const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const hoursFromNow = (h) => new Date(Date.now() + h * 3600_000).toISOString();
const create = (uid, { topic = null, at = null, activity = null, item = null } = {}) =>
  one(uid, `select public.create_talk_topic($1, $2::timestamptz, $3::uuid, $4::uuid) t`, [topic, at, activity, item]).then((r) => r.t);

// Results to attach a topic to: a revealed one, a sealed one, one more revealed
// (for the old path), and one of the other couple.
const activity = async (couple, revealed) => {
  const a = (await q(`insert into public.activities (couple_id, kind) values ($1, 'custom') returning id`, [couple]))[0].id;
  const i = (await q(`insert into public.activity_items (activity_id, couple_id, position, format, mode, prompt, revealed_at)
    values ($1, $2, 0, 'text', 'match', '{"tr":"Hafta sonu nerede olalım?"}'::jsonb, ${revealed ? 'now()' : 'null'}) returning id`, [a, couple]))[0].id;
  return { a, i };
};
const R1 = await activity(c1, true);
const S1 = await activity(c1, false);
const R2 = await activity(c1, true);
const X2 = await activity(c2, true);

// ─── 1. The table ─────────────────────────────────────────────────────────────
const cols = Object.fromEntries((await q(`select column_name, is_nullable from information_schema.columns
  where table_schema='public' and table_name='talk_topics'`)).map((r) => [r.column_name, r.is_nullable]));
assert.equal(cols.activity_id, 'YES', 'a topic no longer needs a result');
assert.ok('topic_text' in cols && 'at_time' in cols);
const raw = (extra) => db.exec(`insert into public.talk_topics (couple_id, created_by, day${extra.cols}) values ('${c1}', '${A}', current_date${extra.vals})`);
await assert.rejects(raw({ cols: '', vals: '' }), /talk_topics_something_check/, 'an empty intention is nothing');
await assert.rejects(raw({ cols: ', topic_text', vals: `, ' padded '` }), /talk_topics_topic_text_check/, 'stored trimmed');
await assert.rejects(raw({ cols: ', topic_text', vals: `, '${'x'.repeat(141)}'` }), /talk_topics_topic_text_check/, '140 characters at most');
await assert.rejects(raw({ cols: ', topic_text', vals: `, ''` }), /talk_topics_topic_text_check/);
await rejects(A, `insert into public.talk_topics (couple_id, created_by, day, topic_text) values ('${c1}', '${A}', current_date, 'x')`, 'permission denied');

// ─── 2. Saving one: topic, time, context, any one is enough ───────────────────
const t1 = await create(A, { topic: '  İstanbul’a   taşınmayı\n konuşalım  ' });
assert.equal(t1.topic_text, 'İstanbul’a taşınmayı konuşalım', 'whitespace folded and trimmed');
assert.equal(t1.activity_id, null);
assert.equal(t1.at_time, null);
assert.equal(t1.created_by_me, true);
assert.equal(t1.kind, null);
assert.equal(t1.prompt, null);
assert.equal(t1.title, null);
assert.equal(t1.category, null);
for (const k of ['id', 'activity_id', 'item_id', 'day', 'created_at', 'talked_at', 'created_by_me', 'topic_text', 'at_time',
  'kind', 'category', 'game_type_id', 'title', 'pack', 'prompt']) assert.ok(k in t1, `json key ${k}`);

const t2 = await create(B, { at: hoursFromNow(1) });
assert.equal(t2.topic_text, null, 'a time alone is enough');
assert.ok(new Date(t2.at_time) > new Date());
assert.equal(t2.created_by_me, true);

const t3 = await create(A, { activity: R1.a });
assert.equal(t3.activity_id, R1.a, 'a result alone is enough');
assert.equal(t3.kind, 'custom');
assert.equal(t3.category, 'question');
assert.equal(t3.prompt.tr, 'Hafta sonu nerede olalım?', 'where it came from, never an answer');
assert.equal(t3.topic_text, null);

// The same result carries one open topic: B adds words and a time to it.
const t3b = await create(B, { activity: R1.a, topic: 'Cumartesiyi konuşalım', at: hoursFromNow(0.5), item: R1.i });
assert.equal(t3b.id, t3.id, 'one open topic per result: it takes the new words');
assert.equal(t3b.topic_text, 'Cumartesiyi konuşalım');
assert.ok(t3b.at_time);
assert.equal(t3b.created_by_me, false, 'still the one who saved it first');
assert.equal((await q(`select count(*)::int n from public.talk_topics where activity_id='${R1.a}'`))[0].n, 1);

// ─── 3. Who is told, and where it opens ───────────────────────────────────────
const outbox = (user, kind) => q(`select ref_id, dedupe_key from public.notification_outbox where user_id=$1 and kind=$2 order by id`, [user, kind]);
const toB = await outbox(B, 'talk_topic');
assert.equal(toB.length, 2, 'B hears about the free topic and the one from a result, once each');
assert.deepEqual(toB.map((r) => r.ref_id), [t1.id, R1.a], 'ref = the topic when free, the thread when it came from one');
const toA = await outbox(A, 'talk_topic');
assert.equal(toA.length, 1, 'A hears about B\'s topic; B adding words to a shared result tells nobody again');
assert.equal(toA[0].ref_id, t2.id);
const target = async (kind, ref) => (await q(`select * from public.notification_target($1, $2::uuid)`, [kind, ref]))[0];
assert.deepEqual(await target('talk_topic', t1.id), { target_type: 'discuss', target_id: null, group_key: `talk:${t1.id}` }, 'a free topic opens Konuş');
const th = await target('talk_topic', R1.a);
assert.equal(th.target_type, 'thread', 'a topic from a result opens its thread');
assert.equal(th.target_id, R1.a);
assert.equal((await target('talk_reminder', null)).target_type, 'discuss', 'the reminder opens Konuş');
assert.equal((await target('discussion_message', R1.a)).target_type, 'thread', 'others unchanged');
// The inbox lists the free topic with a destination that exists.
const inboxB = (await one(B, `select public.my_inbox() i`)).i;
const entry = inboxB.find((e) => e.kind === 'talk_topic' && e.target_type === 'discuss');
assert.ok(entry, 'the free topic is an inbox row');
assert.equal(entry.target_id, null);
assert.equal(entry.available, true);

// ─── 4. Konuş shows them to both, soonest first ───────────────────────────────
for (const who of [A, B]) {
  const pins = (await one(who, `select public.konus_pins() p`)).p;
  assert.equal(pins.tonight.length, 3, 'free and result topics reach both partners');
  assert.deepEqual(pins.tonight.map((t) => t.id), [t3.id, t2.id, t1.id], 'open first: timed soonest, then the untimed newest');
  assert.equal(pins.tonight.find((t) => t.id === t1.id).created_by_me, who === A);
}
assert.ok((await one(B, `select public.get_today_all(null) t`)).t.talk_topics.some((t) => t.id === t1.id), 'Today carries free topics too');

// ─── 5. The limit, the rules ─────────────────────────────────────────────────
await rejects(B, `select public.create_talk_topic('Bir tane daha')`, 'limit_reached');
await rejects(A, `select public.create_talk_topic()`, 'invalid_request');
await rejects(A, `select public.create_talk_topic('   ')`, 'invalid_request');
await rejects(A, `select public.create_talk_topic('${'x'.repeat(141)}')`, 'invalid_request');
await rejects(A, `select public.create_talk_topic(null, now() - interval '20 minutes')`, 'invalid_request');
await rejects(A, `select public.create_talk_topic(null, now() + interval '31 days')`, 'invalid_request');
await rejects(A, `select public.create_talk_topic(null, null, null, '${R1.i}')`, 'invalid_request');
await rejects(C, `select public.create_talk_topic(null, null, '${R1.a}')`, 'not_found');
await rejects(A, `select public.create_talk_topic(null, null, '${X2.a}')`, 'not_found');
await rejects(A, `select public.create_talk_topic(null, null, '${S1.a}')`, 'not_revealed');
await rejects(A, `select public.create_talk_topic(null, null, '${R2.a}', '${S1.i}')`, 'not_revealed');
await rejects('', `select public.create_talk_topic('x')`, 'not_authenticated');
assert.equal((await q(`select count(*)::int n from public.talk_topics where couple_id='${c1}'`))[0].n, 3, 'a refused topic leaves nothing behind');
// The 140th character is fine; a time ten minutes ago is still "now".
await one(C, `select public.create_talk_topic($1, now() - interval '5 minutes') t`, ['x'.repeat(140)]);

// ─── 6. Your data, RLS ───────────────────────────────────────────────────────
const exA = (await one(A, `select public.export_my_data() d`)).d.talk_topics;
assert.deepEqual(exA.map((t) => t.id).sort(), [t1.id, t3.id].sort(), 'your own intentions are in your export');
assert.equal(exA.find((t) => t.id === t1.id).topic_text, t1.topic_text);
assert.deepEqual(Object.keys(exA[0]).sort(), ['activity_id', 'at_time', 'created_at', 'id', 'talked_at', 'topic_text']);
assert.deepEqual((await one(B, `select public.export_my_data() d`)).d.talk_topics.map((t) => t.id), [t2.id]);
assert.ok((await one(A, `select public.export_my_data() d`)).d.exported_at, 'the rest of the export is intact');
assert.equal((await as(C, `select id from public.talk_topics where couple_id='${c1}'`)).length, 0, 'RLS: another couple reads nothing');
assert.equal((await as(A, `select id from public.talk_topics where couple_id='${c1}'`)).length, 3, 'RLS: your couple reads its own');
await rejects(D, `select public.finish_talk_topic('${t1.id}', true)`, 'not_found');

// ─── 7. Konuştuk, take it back, the old path ─────────────────────────────────
await one(B, `select public.finish_talk_topic($1, true)`, [t1.id]);
let pinsA = (await one(A, `select public.konus_pins() p`)).p.tonight;
assert.deepEqual(pinsA.map((t) => t.id), [t3.id, t2.id, t1.id], 'a talked topic stays visible for a while, after the open ones');
assert.ok(pinsA.find((t) => t.id === t1.id).talked_at);
const pulse = (await q(`select ref_id from public.couple_pulse where couple_id='${c1}' and topic='threads'`))[0];
assert.equal(pulse.ref_id, null, 'a free topic refreshes the couple without naming a thread');
// Room again: the old one-tap path still works and is still capped.
const old = (await one(A, `select public.mark_talk_topic($1, $2) t`, [R2.a, R2.i])).t;
assert.equal(old.activity_id, R2.a);
assert.equal(old.topic_text, null);
assert.equal(old.at_time, null);
assert.equal((await one(A, `select public.mark_talk_topic($1) t`, [R2.a])).t.id, old.id, 'one open topic per result, as in 1.0.9');
await rejects(A, `select public.mark_talk_topic('${R2.a}', '${S1.i}')`, 'not_revealed');
await rejects(B, `select public.create_talk_topic('Dördüncü')`, 'limit_reached');
await one(A, `select public.finish_talk_topic($1, false)`, [t2.id]);
assert.equal((await q(`select count(*)::int n from public.talk_topics where id='${t2.id}'`))[0].n, 0, 'taking it back removes it');
assert.equal((await one(A, `select public.get_discussion($1) d`, [R2.a])).d.talk_topic.id, old.id, 'the thread knows it is a topic');

// ─── 8. Measurement ──────────────────────────────────────────────────────────
for (const name of ['talk_topic_created', 'talk_topic_marked', 'talk_topic_done', 'konus_pin_opened', 'today_question_opened']) {
  await db.exec(`insert into public.analytics_events (user_id, couple_id, name, props) values ('${A}', '${c1}', '${name}', '{}')`);
}
await assert.rejects(db.exec(`insert into public.analytics_events (user_id, couple_id, name, props) values ('${A}', '${c1}', 'nonsense', '{}')`),
  /analytics_events_name_check/);

// ─── 9. The reminder follows the chosen time ─────────────────────────────────
// Fix the couples' clock: it is 15:00 for them now, and 15 is each person's
// own reminder hour (so the daily path would fire if it were allowed to).
const utcHour = (await q(`select extract(hour from now() at time zone 'UTC')::int h`))[0].h;
let off = (15 - utcHour + 24) % 24;
if (off > 14) off -= 24;
const zone = off === 0 ? 'UTC' : off > 0 ? `Etc/GMT-${off}` : `Etc/GMT+${-off}`;
await db.exec(`update public.couples set timezone='${zone}'`);
await db.exec(`insert into public.notification_prefs (user_id, reminder_hour, reminder_auto)
  values ('${A}', 15, false), ('${B}', 15, false), ('${C}', 15, false), ('${D}', 15, false)
  on conflict (user_id) do update set reminder_hour = 15, reminder_auto = false`);
await db.exec(`delete from public.talk_topics; delete from public.notification_outbox;`);
// The scheduler runs as the cron job: nobody is signed in.
await db.exec(`select set_config('request.jwt.claim.sub', '', false)`);
const ins = (couple, by, cols, vals) => db.exec(`insert into public.talk_topics (couple_id, created_by, day, ${cols})
  values ('${couple}', '${by}', public.couple_day('${couple}'), ${vals})`);
await ins(c1, A, 'topic_text, at_time', `'Şimdi', now() - interval '5 minutes'`);
await ins(c1, A, 'topic_text, at_time', `'Çok önce', now() - interval '7 hours'`);
await ins(c1, A, 'topic_text, at_time', `'Daha vakit var', now() + interval '2 hours'`);
const [due] = await q(`select id from public.talk_topics where topic_text='Şimdi'`);
const [done] = (await q(`insert into public.talk_topics (couple_id, created_by, day, topic_text, at_time, talked_at)
  values ('${c1}', '${A}', public.couple_day('${c1}'), 'Konuştuk', now() - interval '1 hour', now()) returning id`));
const remindersOf = (kindKey) => q(`select user_id, dedupe_key from public.notification_outbox where kind='talk_reminder' and dedupe_key like $1 order by user_id`, [`${kindKey}%`]);
await db.query(`select public.enqueue_scheduled_notifications()`);
const timed = await remindersOf('talk-at:');
assert.deepEqual(timed.map((r) => [r.user_id, r.dedupe_key]), [[A, `talk-at:${due.id}`], [B, `talk-at:${due.id}`]],
  'both partners, only the topic whose time has come, nothing for a past, talked or future one');
assert.equal((await remindersOf('talk-reminder:')).length, 0, 'a topic with a time is not also in the daily reminder');
assert.equal((await q(`select count(*)::int n from public.notification_outbox where kind='talk_reminder' and user_id in ('${C}','${D}')`))[0].n, 0, 'another couple is not bothered');
await db.query(`select public.enqueue_scheduled_notifications()`);
assert.equal((await remindersOf('talk-at:')).length, 2, 'once per topic and person');
// A topic without a time keeps the daily reminder, at the person's own hour.
await ins(c1, B, 'topic_text', `'Bu hafta sonu'`);
await db.query(`select public.enqueue_scheduled_notifications()`);
const daily = await remindersOf('talk-reminder:');
assert.deepEqual(daily.map((r) => r.user_id), [A, B], 'the untimed topic is reminded once a day, to both');
await db.query(`select public.enqueue_scheduled_notifications()`);
assert.equal((await remindersOf('talk-reminder:')).length, 2, 'once a day');
// Closing the topic ends its reminders.
await db.exec(`delete from public.notification_outbox;`);
await db.exec(`update public.talk_topics set talked_at = now() where id = '${due.id}'`);
await db.query(`select public.enqueue_scheduled_notifications()`);
assert.equal((await remindersOf('talk-at:')).length, 0, 'talked about: no reminder');

console.log('1.1 talk topics: topic / time / context each enough, whitespace + length + time window rules, limit of three, one open topic per result, partner told once and routed to Konuş (free) or the thread, Konuş + Today carry free topics, Konuştuk / take back / old mark_talk_topic path, RLS + export, analytics name, reminder at the chosen time (both, once, not past/future/talked) without doubling the daily one.');
process.exit(0);
