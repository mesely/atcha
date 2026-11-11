// Atcha HS 1.0.5 backend checks on PGlite: applies every migration (seed
// before the 1.0.5 ones, as production has it) with small stand-ins for
// Supabase's auth/storage/cron/net/vault, then exercises the new RPCs as two
// partners and a third, unlinked person.
//
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v105/verify.mjs
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import assert from 'node:assert/strict';

const base = process.env.ATCHA_PGLITE ?? '@electric-sql/pglite';
const { PGlite } = await import(base.startsWith('@') ? base : path.join(base, 'dist/index.js'));
const { pg_trgm } = await import(base.startsWith('@') ? `${base}/contrib/pg_trgm` : path.join(base, 'dist/contrib/pg_trgm.js'));
const repo = path.resolve(new URL('../..', import.meta.url).pathname);
// pg_trgm loads only with a data directory (not in memory).
const dataDir = await fs.mkdtemp(path.join(os.tmpdir(), 'atcha-v105-'));
const db = new PGlite(dataDir, { extensions: { pg_trgm } });

await db.exec(`
create role anon; create role authenticated; create role service_role; create role authenticator;
create schema auth; create schema storage; create schema extensions; create schema cron; create schema net; create schema vault;
create table auth.users (id uuid primary key, email text, raw_user_meta_data jsonb default '{}', created_at timestamptz default now(),
  deleted_at timestamptz, is_anonymous boolean default false, last_sign_in_at timestamptz, email_confirmed_at timestamptz,
  phone text, raw_app_meta_data jsonb default '{}');
create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
create function auth.role() returns text language sql stable as $$select 'authenticated'::text$$;
create function auth.jwt() returns jsonb language sql stable as $$select '{}'::jsonb$$;
create table storage.buckets (id text primary key, name text, public boolean default false, file_size_limit bigint, allowed_mime_types text[]);
create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text, name text, owner uuid, created_at timestamptz default now(), metadata jsonb);
alter table storage.objects enable row level security;
create function storage.foldername(name text) returns text[] language sql immutable as $$select string_to_array(name,'/')$$;
create function storage.filename(name text) returns text language sql immutable as $$select (string_to_array(name,'/'))[array_length(string_to_array(name,'/'),1)]$$;
create table cron.job (jobid bigserial primary key, jobname text, schedule text, command text);
create function cron.schedule(n text, s text, c text) returns bigint language sql as $$insert into cron.job(jobname,schedule,command) values(n,s,c) returning jobid$$;
create function cron.unschedule(n text) returns boolean language sql as $$delete from cron.job where jobname=n returning true$$;
create function net.http_post(url text, body jsonb default '{}', params jsonb default '{}', headers jsonb default '{}', timeout_milliseconds int default 1000) returns bigint language sql as $$select 1::bigint$$;
create table vault.secrets (id uuid primary key default gen_random_uuid(), name text unique, secret text);
create view vault.decrypted_secrets as select id, name, secret as decrypted_secret from vault.secrets;
create function vault.create_secret(s text, n text, d text default null) returns uuid language sql as $$insert into vault.secrets(name,secret) values(n,s) returning id$$;
create function extensions.gen_random_bytes(n int) returns bytea language sql volatile as $$select decode(substr(md5(random()::text)||md5(random()::text)||md5(random()::text)||md5(random()::text),1,n*2),'hex')$$;
create publication supabase_realtime;`);

const dir = path.join(repo, 'supabase/migrations');
let seeded = false;
for (const f of (await fs.readdir(dir)).filter((f) => f.endsWith('.sql')).sort()) {
  if (!seeded && f >= '20261012003100') {
    await db.exec(await fs.readFile(path.join(repo, 'supabase/seed.sql'), 'utf8'));
    seeded = true;
  }
  const sql = (await fs.readFile(path.join(dir, f), 'utf8'))
    .replace(/create extension if not exists (pgcrypto|pg_net|pg_cron)( with schema extensions)?;/g, '');
  await db.exec(sql);
}

const A = '20000000-0000-0000-0000-00000000000a';
const B = '20000000-0000-0000-0000-00000000000b';
const C = '20000000-0000-0000-0000-00000000000c';
const couple = '10000000-0000-0000-0000-000000000001';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test'),('${C}','c@x.test');
update public.profiles set display_name = 'Ada' where id = '${A}';
update public.profiles set display_name = 'Bora' where id = '${B}';
insert into public.couples (id, status, connected_at) values ('${couple}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${couple}','${A}'),('${couple}','${B}');`);

let n = 0;
const cid = () => `40000000-0000-0000-0000-${String(++n).padStart(12, '0')}`;
async function as(user, sql, params = []) {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${user}', false);`);
  try {
    return (await db.query(sql, params)).rows;
  } finally {
    await db.exec('reset role');
  }
}
const one = async (user, sql, params) => Object.values((await as(user, sql, params))[0])[0];
const session = (user, id) => one(user, 'select public.get_session($1) s', [id]);
const answer = (user, item, value) => one(user, 'select public.submit_answer($1, $2::jsonb, null, $3) r', [item, JSON.stringify(value), cid()]);

let step = 'start';
process.on('exit', (c) => { if (c) console.error('FAILED AT', step); });
step = 'Bugün order and daily rounds';
// ── Bugün order and daily rounds ──────────────────────────────────────────────
// 1.2 (today_flow): Bugün is one path, warm-up -> question -> (encore); Neşter IV keeps that order.
assert.deepEqual((await db.query('select public.daily_order($1::uuid, current_date) o', [couple])).rows[0].o, ['quiz', 'question', 'game']);
await db.exec(`select public.ensure_daily_rounds('${couple}')`);
// 1.2 Neşter IV: one warm-up round a day (slot 'quiz'), sized by daily_round_size, no 'game' slot.
const rounds = (await db.query(`select a.daily_slot, a.game_type_id, public.daily_round_size(a.game_type_id, a.daily_slot) want,
  (select count(*) from activity_items i where i.activity_id = a.id)::int n
  from activities a where a.couple_id = $1 and a.daily_pick_day is not null`, [couple])).rows;
assert.equal(rounds.length, 1);
assert.equal(rounds[0].daily_slot, 'quiz');
assert.ok(['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven'].includes(rounds[0].game_type_id), rounds[0].game_type_id);
for (const r of rounds) assert.equal(r.n, r.want, `${r.game_type_id} uses its daily size`);

step = 'Kaç Kalp?: retired in 1.2';
// ── Kaç Kalp?: 1.2 (v120_flags) retired the family; it cannot be started any more (history stays).
// The 1–5 hearts rule is still checked below, on a custom "hearts" question (ask_partner).
await assert.rejects(one(A, 'select public.start_game($1, null, $2) id', ['kac_kalp', cid()]), /not_found/);

step = 'Hızlı Tur: one quick round';
// ── Hızlı Tur: 1.2 Neşter III made it a four-card round (was ten picks) ──────
const ht = await one(A, 'select public.start_game($1, $2, $3) id', ['hizli_tur', 'eglenceli', cid()]);
const htSize = (await db.query(`select round_size from game_types where id = 'hizli_tur'`)).rows[0].round_size;
assert.equal(htSize, 4);
assert.equal((await session(A, ht)).items.length, htSize);

step = 'Sırala: retired in 1.2';
// ── Sırala: 1.2 Neşter III retired the family (start_game refuses it); "every option exactly once" is
// still checked below, on a custom "rank" question (ask_partner).
await assert.rejects(one(B, 'select public.start_game($1, $2, $3) id', ['sirala', 'romantik', cid()]), /not_found/);

step = 'Tahmin Et: alternating target, wording for the other person';
// ── Tahmin Et: alternating target, wording for the other person ──────────────
// Retired in 1.0.5 final: it cannot be started any more (history stays).
await assert.rejects(one(A, 'select public.start_game($1, $2, $3) id', ['guess', 'bizim_evde', cid()]), /not_found/);

step = 'Bizim Quizimiz: built from shared history; key sealed until both answer';
// ── Bizim Quizimiz: built from shared history; key sealed until both answer ─
await assert.rejects(one(A, 'select public.start_our_quiz($1) id', [cid()]), /no_content/);
// History: reveal a few structured and one open answer, and a memory.
for (const round of [ht]) {
  const items = (await session(A, round)).items;
  // (1.2: the first card the same, the others different — Kaç Kalp?/Sırala used to supply the "same")
  for (const [k, it] of items.slice(0, 6).entries()) {
    await answer(A, it.id, { choice: it.options[0].id });
    await answer(B, it.id, { choice: it.options[k === 0 ? 0 : 1].id });
  }
}
const daily = (await db.query(`insert into activities (couple_id, kind, day) values ($1, 'daily', current_date) returning id`, [couple])).rows[0].id;
// 1.2 (v120_formats): Bizim Quizimiz only recalls light catalogue answers (quiz_safe_question), so the
// written daily answer comes from a quiz-safe catalogue question rather than a free prompt.
const safeText = (await db.query(`select id from questions where is_active and format = 'text' and public.quiz_safe_question(id)
  order by id limit 1`)).rows[0].id;
const textItem = (await db.query(`insert into activity_items (activity_id, couple_id, position, question_id, format, mode, prompt)
  values ($1, $2, 0, $3, 'text', 'match', '{"tr":"Seni en çok ne güldürür?"}') returning id`, [daily, couple, safeText])).rows[0].id;
await answer(A, textItem, { text: 'Pazar sabahı birlikte kahvaltı' });
await answer(B, textItem, { text: 'Kedinin bize bakışı her seferinde' });
await db.exec(`insert into memories (couple_id, title, happened_on) values ('${couple}', 'Kapadokya', date '2026-05-03')`);
const oq = await one(A, 'select public.start_our_quiz($1) id', [cid()]);
let qa = await session(A, oq);
assert.ok(qa.items.length >= 3 && qa.items.length <= 5);
assert.ok(qa.items.every((i) => i.key === undefined), 'no key before the reveal');
const memoryItem = qa.items.find((i) => i.prompt.tr.includes('Kapadokya'));
assert.ok(memoryItem, 'a memory question');
assert.equal(memoryItem.options.length, 4);
await answer(A, memoryItem.id, { choice: '5' });
assert.equal((await session(A, oq)).items.find((i) => i.id === memoryItem.id).key, undefined);
await answer(B, memoryItem.id, { choice: memoryItem.options.find((o) => o.id !== '5').id });
assert.deepEqual((await session(B, oq)).items.find((i) => i.id === memoryItem.id).key, { choice: '5' });
const whose = qa.items.find((i) => i.prompt.tr.includes('kimin'));
assert.ok(whose && whose.options.some((o) => o.label.tr === 'Ada'));
await assert.rejects(as(A, 'select * from item_keys'));

step = 'Haftanın Düellosu: sealed until both finish; a finished run is final';
// ── Haftanın Düellosu: sealed until both finish; a finished run is final ──────
let duel = await one(A, 'select public.duel_current() d');
assert.equal(duel.topic.options.length, 64);
assert.equal(duel.mine, null);
await one(A, 'select public.duel_save($1, $2::jsonb, false) d', [duel.topic.id, JSON.stringify({ champion: 3, next: 10 })]);
await one(A, 'select public.duel_save($1, $2::jsonb, true) d', [duel.topic.id, JSON.stringify({ champion: 7, next: 64, wins: { 7: 12 } })]);
await assert.rejects(one(A, 'select public.duel_save($1, $2::jsonb, true) d', [duel.topic.id, JSON.stringify({ champion: 1 })]), /already_finished/);
await assert.rejects(one(A, 'select public.duel_save($1, $2::jsonb, false) d', ['tatli_degil', '{}']), /invalid_request/);
duel = await one(B, 'select public.duel_current() d');
assert.equal(duel.partner_finished, true);
assert.equal(duel.partner_progress, null, 'sealed');
duel = await one(B, 'select public.duel_save($1, $2::jsonb, true) d', [duel.topic.id, JSON.stringify({ champion: 2, next: 64 })]);
assert.equal(duel.partner_progress.champion, 7);
await assert.rejects(one(C, 'select public.duel_current() d'), /partner_required/);

step = 'Kalplerle aylık yoklama';
// ── Kalplerle aylık yoklama ───────────────────────────────────────────────────
const hearts = { yakinlik: 5, destek: 4, iletisim: 3, zaman: 2, eglence: 0 };
let ck = await one(A, 'select public.checkin_save($1::jsonb) c', [JSON.stringify(hearts)]);
assert.deepEqual(ck.mine, hearts);
assert.equal(ck.history.length, 0, 'sealed until both');
await assert.rejects(one(A, 'select public.checkin_save($1::jsonb) c', [JSON.stringify({ ...hearts, zaman: 6 })]));
ck = await one(B, 'select public.checkin_save($1::jsonb) c', [JSON.stringify({ ...hearts, zaman: 5 })]);
assert.equal(ck.history.length, 1);
assert.equal(ck.history[0].partner.zaman, 2);

step = 'Geçmiş';
// ── Geçmiş ────────────────────────────────────────────────────────────────────
const days = await one(A, 'select public.history_days(null, 14) h');
assert.ok(days.length >= 1);
const today = days[0];
assert.ok(today.answered >= 6, `answered ${today.answered}`); // 1.2: four Hızlı Tur cards + the written daily + a quiz card
assert.ok(today.same >= 1 && today.different >= 1);
assert.equal(today.learned.text, 'Kedinin bize bakışı her seferinde', 'what A learned is B’s answer');
assert.equal((await one(B, 'select public.history_days(null, 14) h'))[0].learned.text, 'Pazar sabahı birlikte kahvaltı');
assert.deepEqual(await one(C, 'select public.history_days(null, 14) h'), []);

step = 'Tek telefon modu';
// ── Tek telefon modu ─────────────────────────────────────────────────────────
// 1.2 Neşter II retired Bu mu O mu? (this_or_that): one phone plays an active family; a retired one is refused.
const solo = await one(C, 'select public.solo_round($1) r', ['hizli_tur']);
assert.equal(solo.items.length, 4);
await assert.rejects(one(C, 'select public.solo_round($1) r', ['bizim_quiz']));
await assert.rejects(one(C, 'select public.solo_round($1) r', ['this_or_that']), /not_found/);
await one(C, 'select public.save_solo_session($1, $2::jsonb) id', ['hizli_tur', JSON.stringify({ names: ['C', 'D'], same: 3, different: 1 })]);
assert.equal((await one(C, 'select public.history_days(null, 14) h'))[0].solo.length, 1);

step = 'Couple identity and stages';
// ── Couple identity and stages ───────────────────────────────────────────────
await one(A, `select public.save_relationship_preferences('long_distance', '{}') x`);
await one(B, `select public.save_relationship_preferences('committed', '{}') x`);
let ctx = await one(A, 'select public.set_couple_identity($1, null) c', ['  Biz İkimiz  ']);
assert.equal(ctx.nickname, 'Biz İkimiz');
assert.deepEqual([...ctx.stages].sort(), ['committed', 'long_distance']);
await assert.rejects(one(A, 'select public.set_couple_identity(null, $1) c', [cid()]), /invalid_request/);
await assert.rejects(one(A, `select public.save_relationship_preferences('married', '{}') x`));
assert.ok(Number((await db.query(`select public.preference_affinity($1::uuid, 'uzak_mesafe', null, date '2026-10-13') a`, [couple])).rows[0].a) > 0);

step = 'Seasons';
// ── Seasons ──────────────────────────────────────────────────────────────────
assert.equal((await db.query(`select public.season_rank(array['mevsim:kis'], date '2027-01-10') r`)).rows[0].r, 0);
assert.equal((await db.query(`select public.season_rank(array['mevsim:yaz'], date '2027-01-10') r`)).rows[0].r, 2);
assert.equal((await db.query(`select public.season_rank('{}', date '2027-01-10') r`)).rows[0].r, 1);
assert.equal((await db.query(`select public.season_rank(array['ozel:bayram'], date '2027-03-10') r`)).rows[0].r, 0);

step = 'Locked date ideas: covers for a free couple only';
// ── Locked date ideas: covers for a free couple only ─────────────────────────
assert.deepEqual(await one(A, 'select public.locked_date_ideas() l'), [], 'preview = Atcha+');
await db.exec(`update couples set preview_expires_at = now() - interval '1 minute', preview_started_at = now() - interval '4 days' where id = '${couple}'`);
const locked = await one(A, 'select public.locked_date_ideas() l');
assert.ok(locked.length > 0 && locked.every((d) => d.body === undefined && d.title.tr));


step = 'together duel';
// ── Haftanın Düellosu, together: both join; a round moves only on agreement ──
await db.exec(`update couples set preview_expires_at = now() + interval '1 day' where id = '${couple}'`);
let m = await one(A, 'select public.duel_join() d');
assert.equal(m.joined_partner, false);
await assert.rejects(one(A, 'select public.duel_pick(1, $1) d', ['leader']), /partner_required/);
m = await one(B, 'select public.duel_join() d');
assert.equal(m.joined_partner, true);
m = await one(A, 'select public.duel_pick(1, $1) d', ['leader']);
assert.equal(m.state.next, 1, 'one pick alone never advances');
assert.equal(m.partner_pick, null);
m = await one(B, 'select public.duel_match() d');
assert.equal(m.partner_picked, true);
assert.equal(m.partner_pick, 'leader', '1.0.6: the partner sees your side as soon as you pick');
m = await one(B, 'select public.duel_pick(1, $1) d', ['challenger']);
assert.equal(m.conflict, true);
assert.equal(m.state.next, 1, 'different picks stay open');
assert.equal(m.partner_pick, 'leader');
m = await one(B, 'select public.duel_pick(1, $1) d', ['leader']);
assert.equal(m.state.next, 2, 'same pick advances');
assert.equal(m.conflict, false);
assert.equal(m.my_pick, null);
// A stale tap from the previous round changes nothing.
m = await one(A, 'select public.duel_pick(1, $1) d', ['challenger']);
assert.equal(m.state.next, 2);
for (let n = 2; n <= 63; n++) {
  await one(A, 'select public.duel_pick($1, $2) d', [n, 'leader']);
  m = await one(B, 'select public.duel_pick($1, $2) d', [n, 'leader']);
}
assert.equal(m.finished, true);
assert.equal(m.state.next, 64);

step = 'prime time';
// ── 21:00: one reminder when none of today's three is answered ──
await db.exec(`update couples set timezone = 'UTC' where id = '${couple}'`);
const hour = Number((await db.query(`select extract(hour from now() at time zone 'UTC')::int h`)).rows[0].h);
await db.exec(`insert into notification_prefs (user_id, reminder_hour) values ('${A}', ${(hour + 3) % 24 < 8 ? 12 : (hour + 3) % 24}) on conflict (user_id) do update set reminder_hour = excluded.reminder_hour`);
const fn = (await db.query(`select prosrc from pg_proc where proname = 'enqueue_scheduled_notifications'`)).rows[0].prosrc;
// 1.0.9 replaced the extra 21:00 slot with one reminder a day at the
// person's own hour (tool/v109/verify.mjs covers it).
assert.ok(fn.includes("prime-time:") || fn.includes('habit_hour'), 'an evening ritual reminder is scheduled');
assert.equal((await db.query(`select is_active from game_types where id = 'guess'`)).rows[0].is_active, false);
assert.equal((await db.query(`select sort_order from game_types where id = 'bizim_quiz'`)).rows[0].sort_order, 99);
assert.ok((await db.query(`select prompt->>'tr' t from questions where id = 'v105_kk_sinirlar_03'`)).rows[0].t.includes('sosyal medyada'));

step = '1.0.5 (23) refinements';
// ── A shared memory: both edit, the creator stays, the editor is recorded ──
// Supabase's default table grants (RLS decides the rows).
await db.exec(`grant select, insert, update, delete on public.memories, public.memory_media to authenticated;
  grant execute on function public.is_couple_member(uuid), public.touch_updated_at() to authenticated;
  grant usage on schema auth to authenticated; grant execute on function auth.uid() to authenticated`);
const mem = (await as(A, `insert into memories (couple_id, title, happened_on, category)
  values ('${couple}', 'Deniz', current_date, 'date') returning id, created_by`))[0];
assert.equal(mem.created_by, A);
await as(B, `update memories set title = 'Deniz kenarı' where id = $1`, [mem.id]);
let row = (await db.query('select created_by, edited_by, title from memories where id = $1', [mem.id])).rows[0];
assert.deepEqual([row.created_by, row.edited_by, row.title], [A, B, 'Deniz kenarı']);
// Trying to take over the creator does nothing.
await as(B, `update memories set created_by = $2 where id = $1`, [mem.id, B]);
assert.equal((await db.query('select created_by from memories where id = $1', [mem.id])).rows[0].created_by, A);
// The creator's own edit keeps the partner's mark.
await as(A, `update memories set body = 'Rüzgar' where id = $1`, [mem.id]);
assert.equal((await db.query('select edited_by from memories where id = $1', [mem.id])).rows[0].edited_by, B);
// A partner's photo counts as an edit; someone outside the couple can do nothing.
const mem2 = (await as(A, `insert into memories (couple_id, title, happened_on, category)
  values ('${couple}', 'Kahvaltı', current_date, 'date') returning id`))[0].id;
await as(B, `insert into memory_media (memory_id, couple_id, storage_path) values ($1, '${couple}', $2)`,
  [mem2, `${couple}/${mem2}/abcdefgh1234.jpg`]);
assert.equal((await db.query('select edited_by from memories where id = $1', [mem2])).rows[0].edited_by, B);
assert.equal((await as(C, `update memories set title = 'x' where id = $1 returning id`, [mem.id])).length, 0);

// ── Duel invite: one notification, then 10 minutes of rest ──
let inv = await one(A, 'select public.duel_invite() r');
assert.equal(inv.sent, true);
inv = await one(A, 'select public.duel_invite() r');
assert.equal(inv.sent, false, 'second invite within 10 minutes is refused');
assert.equal((await db.query(`select count(*)::int c from notification_outbox where user_id = '${B}' and kind = 'duel_invite'`)).rows[0].c, 1);
assert.equal((await db.query(`select section from inbox_rows('${B}') where kind = 'duel_invite'`)).rows[0]?.section, 'activity');
assert.equal((await db.query(`select target_type from notification_target('duel_invite', null)`)).rows[0].target_type, 'duel');
await assert.rejects(one(C, 'select public.duel_invite() r'), /partner_required/);

// ── Custom questions as Kaç Kalp? and Sırala ──
const askHearts = await one(A, `select public.ask_partner($1, 'hearts', null, $2) r`, ['Kahvaltılarımız haftamın en güzel anı.', cid()]);
let item = (await db.query('select format, scale_labels, options from activity_items where id = $1', [askHearts.item_id])).rows[0];
assert.equal(item.format, 'scale');
assert.equal(item.scale_labels.kind, 'hearts');
assert.equal(item.options, null);
// Kaç Kalp?'s rule lives on in the hearts format: 1–5, never 0 ("Hiç" refused since 1.0.6) or 6.
await assert.rejects(answer(B, askHearts.item_id, { scale: 0 }), /invalid_answer/);
await assert.rejects(answer(B, askHearts.item_id, { scale: 6 }));
await answer(B, askHearts.item_id, { scale: 1 });
const askRank = await one(A, `select public.ask_partner($1, 'rank', $2::jsonb, $3) r`,
  ['İdeal pazar için sırala', JSON.stringify(['Kahvaltı', 'Yürüyüş', 'Film']), cid()]);
item = (await db.query('select format, options from activity_items where id = $1', [askRank.item_id])).rows[0];
assert.equal(item.format, 'rank');
assert.equal(item.options.length, 3);
// Sırala's rule lives on in the rank format: every option exactly once.
await assert.rejects(answer(B, askRank.item_id, { rank: ['b', 'c'] }));
await assert.rejects(answer(B, askRank.item_id, { rank: ['a', 'a', 'b'] }));
await answer(B, askRank.item_id, { rank: ['c', 'a', 'b'] });
await assert.rejects(one(A, `select public.ask_partner($1, 'rank', $2::jsonb, $3) r`,
  ['Sırala', JSON.stringify(['A', 'B']), cid()]), /invalid_request/);
await assert.rejects(one(A, `select public.ask_partner($1, 'choice', $2::jsonb, $3) r`,
  ['Hangisi?', JSON.stringify(['A', 'B', 'C', 'D', 'E']), cid()]), /invalid_request/);

step = '1.0.6 discussion_history (set-based)';
// ── 1.0.6: Konuşmalar list — paging, filters, couple isolation ───────────────
const D = '20000000-0000-0000-0000-00000000000d';
const E = '20000000-0000-0000-0000-00000000000e';
const couple2 = '10000000-0000-0000-0000-000000000002';
await db.exec(`
insert into auth.users (id, email) values ('${D}','d@x.test'),('${E}','e@x.test');
insert into public.couples (id, status, connected_at) values ('${couple2}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${couple2}','${D}'),('${couple2}','${E}');`);
// (1.2 retired Kaç Kalp?; the other couple's round is a Hızlı Tur)
const other = await one(D, 'select public.start_game($1, null, $2) id', ['hizli_tur', cid()]);
for (const it of (await session(D, other)).items) await answer(D, it.id, { choice: it.options[0].id });
const history = (user, f = 'all', before = null, beforeId = null, limit = 100) =>
  one(user, 'select public.discussion_history($1, $2, $3, $4) h', [f, before, beforeId, limit]);
for (const user of [A, B, D]) {
  const all = await history(user);
  const mine = (await db.query('select couple_id from couple_members where user_id = $1 and left_at is null',
    [user])).rows[0].couple_id;
  const owners = (await db.query('select distinct couple_id from activities where id = any($1::uuid[])',
    [all.map((r) => r.id)])).rows.map((r) => r.couple_id);
  assert.ok(owners.every((c) => c === mine), 'only the caller\'s couple');
  let paged = [], cur = [null, null];
  for (let i = 0; i < 50; i++) {
    const page = await history(user, 'all', cur[0], cur[1], 2);
    if (page.length === 0) break;
    paged = paged.concat(page);
    cur = [page.at(-1).at, page.at(-1).id];
  }
  assert.deepEqual(paged.map((r) => r.id), all.map((r) => r.id), 'cursor pages walk the same list');
  let filtered = 0;
  for (const f of ['question', 'quiz', 'game']) {
    const rows = await history(user, f);
    assert.ok(rows.every((r) => r.category === f));
    filtered += rows.length;
  }
  assert.equal(filtered, all.length, 'the three filters partition the list');
}
assert.ok((await history(A)).length > 0);
assert.ok(!(await history(A)).some((r) => r.id === other), 'another couple never shows');
assert.ok((await history(D)).some((r) => r.id === other));
assert.deepEqual(await history(C), [], 'no couple, no history');
await assert.rejects(history(A, 'bogus'), /invalid_request/);

step = '1.0.7 languages and cultural fit';
// ── 1.0.7: two partners, two languages, one activity; Turkey-bound content stays home ──
const langs = async (c) => (await db.query('select public.couple_languages($1) l', [c])).rows[0].l;
assert.deepEqual(await langs(couple), ['tr']);
await db.exec(`update public.profiles set locale = 'en' where id = '${B}'`);
assert.deepEqual(await langs(couple), ['en', 'tr']);
const leaks = async (c) => (await db.query(`select count(*)::int n from questions q join content_packs p on p.id = q.pack_id
  where q.is_active and (not public.content_fits(q.locales, public.couple_languages($1))
    or not public.content_fits(p.locales, public.couple_languages($1)))`, [c])).rows[0].n;
// (active ones only: 1.2's retirements left Turkey-bound questions inactive, and those never reach anyone)
const trOnly = (await db.query(`select count(*)::int n from questions where is_active and locales = array['tr']`)).rows[0].n;
assert.ok(trOnly > 0, 'Turkey-bound questions are tagged');
assert.ok(await leaks(couple) >= trOnly, 'a tr+en couple cannot reach Turkey-bound content');
for (let d = 0; d < 40; d++) {
  const q = (await db.query(`select q.id, q.locales, p.locales pl from questions q join content_packs p on p.id = q.pack_id
    where q.id = public.pick_daily_question($1, current_date + $2::int)`, [couple, d])).rows[0];
  if (!q) continue;
  assert.equal(q.locales, null, `day +${d}: ${q.id} is culture-bound`);
  assert.equal(q.pl, null, `day +${d}: ${q.id} comes from a culture-bound pack`);
}
// Same daily question for both, each reads their own language from the one item.
await db.exec(`delete from activities where couple_id = '${couple}' and kind = 'daily' and day = current_date`);
// 1.2: the daily bank (Neşter III) is written in Turkish only (locales ['tr'], "1.1 yalnızca Türkçe
// yayında"), so a tr+en couple may get no daily question at all; the picker then returns nothing rather
// than a culture-bound one (checked above). When it does pick, the one item carries both languages.
const mixedQ = (await db.query('select public.pick_daily_question($1) id', [couple])).rows[0].id;
if (mixedQ) {
  const qPrompt = (await db.query('select prompt from questions where id = $1', [mixedQ])).rows[0].prompt;
  assert.ok(qPrompt.tr && qPrompt.en, `${mixedQ} carries both partners' languages`);
}
// Determinism, on the Turkish couple the bank is written for.
await db.exec(`update public.profiles set locale = 'tr' where id = '${B}'`);
const todayQ = (await db.query('select public.pick_daily_question($1) id', [couple])).rows[0].id;
const sameA = (await db.query('select public.pick_daily_question($1) id', [couple])).rows[0].id;
assert.ok(todayQ, 'a Turkish couple gets a daily question');
assert.equal(todayQ, sameA, 'selection is deterministic per couple and day, whoever asks');
await db.exec(`update public.profiles set locale = 'en' where id = '${B}'`);
// One round, two languages: A (tr) and B (en) open the same items, pick the
// same option id and the server calls it "same"; a written answer comes back
// word for word, never translated.
// 1.2: every active game card is Turkish-only (Neşter III bank), so a tr+en couple is refused a round
// (no_content) rather than shown Turkey-bound cards; the shared-round checks run on the Turkish couple.
await assert.rejects(one(B, 'select public.start_game($1, null, $2) id', ['hizli_tur', cid()]), /no_content/);
await db.exec(`update public.profiles set locale = 'tr' where id = '${B}'`);
const mixed = await one(B, 'select public.start_game($1, null, $2) id', ['hizli_tur', cid()]);
const [mixA, mixB] = [await session(A, mixed), await session(B, mixed)];
assert.deepEqual(mixA.items.map((i) => i.id), mixB.items.map((i) => i.id), 'same items for both');
const mi = mixA.items[0];
assert.ok(mi.prompt.tr && mi.options.every((o) => o.label.tr), `${mi.id} renders from one row`);
await answer(A, mi.id, { choice: mi.options[0].id });
await answer(B, mi.id, { choice: mi.options[0].id });
assert.equal((await one(A, 'select public.item_outcome($1) o', [mi.id])).same, true, 'same option id → same');
assert.equal((await one(B, 'select public.item_outcome($1) o', [mi.id])).same, true);
// New 1.0.7 rows: global ones in all seven languages, Turkey-bound ones only in Turkish couples.
const v107 = (await db.query(`select id, locales, prompt from questions where id like 'v107_%'`)).rows;
assert.equal(v107.length, 35);
for (const r of v107) {
  if (r.id.startsWith('v107_tr_')) assert.deepEqual(r.locales, ['tr'], r.id);
  else {
    assert.equal(r.locales, null, r.id);
    for (const l of ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk']) assert.ok(r.prompt[l], `${r.id}/${l}`);
  }
}
// Catalog names speak every language (game names, global packs, global duels).
const untranslated = (await db.query(`
  -- (1.2 ships in Turkish only: the families it brought or reshaped carry tr/en titles only)
  select 'game:' || id k from game_types where is_active and not title ?& array['es','pt-BR','de','fr','uk']
    and id not in ('fark_ettim', 'merdiven', 'red_green')
  union all select 'pack:' || id from content_packs where is_active and locales is null
    and not (title ?& array['es','pt-BR','de','fr','uk'] and description ?& array['es','pt-BR','de','fr','uk'])
  union all select 'duel:' || id from duel_topics where is_active and locales is null
    and not title ?& array['es','pt-BR','de','fr','uk']`)).rows.map((r) => r.k);
assert.deepEqual(untranslated, [], 'catalog names in all languages');
await db.exec(`update public.profiles set locale = 'tr' where id = '${B}'`);
assert.equal(await leaks(couple), 0, 'a Turkish couple sees the whole catalogue');
// A German couple is steered to questions written in German.
await db.exec(`update public.profiles set locale = 'de' where id in ('${D}', '${E}')`);
// (1.2: the daily bank is Turkish-only, so a German couple may get none; it never gets one without German.)
const deQ = (await db.query(`select q.prompt ? 'de' has_de from questions q where q.id = public.pick_daily_question($1)`, [couple2])).rows[0];
assert.ok(!deQ || deQ.has_de, 'a de couple gets a question written in German');
// Couples stay isolated whatever language they read in: B cannot open D/E's round.
await assert.rejects(session(B, other), 'couple isolation');
await assert.rejects(as(B, `select count(*) from activities`), /permission denied/);

step = '1.0.7 lock: edit and delete your own message';
// ── Your own message only; a reply keeps its place; cascades still work ──
await db.exec(`update public.profiles set locale = 'tr' where id in ('${D}', '${E}')`);
// A thread opens once you have answered the round: both finish `mixed`.
for (const it of (await session(A, mixed)).items.slice(1)) {
  await answer(A, it.id, { choice: it.options[0].id });
  await answer(B, it.id, { choice: it.options[1].id });
}
const talk = mixed;
const say = (u, body, reply = null) =>
  one(u, 'select public.send_rich_message($1, null, $2, $3, $4) m', [talk, body, cid(), reply]);
const m1 = await say(A, 'İlk mesaj');
const m2 = await say(B, 'Cevap', m1.id);
const edited = await one(A, 'select public.edit_message($1, $2) m', [m1.id, ' İlk mesaj, düzeltildi ']);
assert.equal(edited.body, 'İlk mesaj, düzeltildi');
assert.ok(edited.edited_at, 'an edit is marked');
assert.equal(edited.mine, true);
await assert.rejects(one(B, 'select public.edit_message($1, $2) m', [m1.id, 'x']), /not_found/, 'never your partner\'s');
await assert.rejects(one(B, 'select public.delete_message($1) m', [m1.id]), /not_found/);
await assert.rejects(one(D, 'select public.delete_message($1) m', [m1.id]), /not_found/, 'never another couple\'s');
await assert.rejects(one(A, 'select public.edit_message($1, $2) m', [m1.id, '   ']), /invalid_request/);
await assert.rejects(as(A, `update discussion_messages set body = 'x' where id = $1`, [m1.id]), /permission denied/);
assert.equal(await one(A, 'select public.delete_message($1) m', [m1.id]), true);
const after = (await db.query('select reply_to, body from discussion_messages where id = $1', [m2.id])).rows[0];
assert.equal(after.reply_to, null, 'a reply loses its quote, keeps its place');
assert.equal(after.body, 'Cevap');
assert.equal((await db.query('select count(*)::int n from discussion_messages where id = $1', [m1.id])).rows[0].n, 0);
// Messages go with their activity, the change trigger never blocks that.
await db.exec(`delete from activities where id = '${talk}'`);
assert.equal((await db.query('select count(*)::int n from discussion_messages where id = $1', [m2.id])).rows[0].n, 0);

await db.close();
await fs.rm(dataDir, { recursive: true, force: true });
console.log('1.0.5 backend: daily order/rounds, hearts 1–5, ranking, Tahmin Et targets, Bizim Quizimiz keys,',
  'duel picks shown live, monthly hearts, Geçmiş, one-phone rounds, identity/stages, seasons, locked covers,',
  'shared memory editing, duel invites, custom Kaç Kalp?/Sırala, 1.0.6 discussion_history, 1.0.7 languages and message edit/delete passed.');
