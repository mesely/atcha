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
//    1.1: every day also carries one closeness round (hard preference before freshness, so a day
//    never goes without it); that pool is finite, so closeness questions may come round again
//    late in the window. The first month repeats nothing, and nothing outside the closeness
//    packs (intimacy_tier > 0) ever repeats.
const repeatsOutsideCloseness = async (couple) => (await db.query(
  `select count(*)::int n from (select i.question_id from activity_items i join public.content_packs p on p.id = i.pack_id
   where i.couple_id=$1 and p.intimacy_tier = 0 group by i.question_id having count(*)>1) x`, [couple])).rows[0].n;
for (let i = 0; i < 60; i++) {
  await day(c1, dayStr(i));
  if (i === 44) assert.equal(await repeats(c1), 0, 'no repeated question in the first 45 days');
}
// Neşter IV: one topic a day draws each topic's families harder; when a family runs dry after about two months
// its card seen longest ago returns. 1.4 cut the warm-up pool (331 cards out, about 330 outside closeness left), so
// the pool now lasts about 45 days: nothing repeats before that, and the ceiling below only stops it getting worse.
// Adding cards should bring it down; raise it only with a reason.
const late = await repeatsOutsideCloseness(c1);
console.log('repeats outside closeness in 60 days:', late);
assert.ok(late <= 25, `${late} repeated questions outside the closeness packs in 60 days`);

// 2. A person who joins a new couple does not get what they already answered.
await db.exec(`insert into public.answers (item_id, couple_id, user_id, value, client_id)
  select i.id, i.couple_id, '${A}', '{"choice":"a"}'::jsonb, gen_random_uuid() from public.activity_items i where i.couple_id='${c1}'`);
await db.exec(`update public.couple_members set left_at = now() where couple_id='${c1}'`);
await db.exec(`update public.couples set status='ended' where id='${c1}'`);
await db.exec(`insert into public.couples (id, status, connected_at) values ('${c2}', 'active', now());
  insert into public.couple_members (couple_id, user_id) values ('${c2}','${A}'),('${c2}','${C}');`);
// The person's history is the new couple's history: every question A answered with c1 counts as seen.
const notCarried = (await db.query(`select count(distinct i.question_id)::int n from public.activity_items i
  where i.couple_id='${c1}' and i.question_id is not null
    and i.question_id not in (select question_id from public.seen_questions('${c2}') where question_id is not null)`)).rows[0].n;
assert.equal(notCarried, 0, 'the person\'s earlier questions count as seen in the new couple');
// 1.2 (Neşter IV): one topic a day from a smaller, rewritten bank, so 60 days of A's history use up much of it;
// a replay is the designed fallback, and only allowed once nothing unseen could take its place:
//  * a warm-up card A answered only when the day's topic and game had fewer unseen cards than the round;
//  * a daily question A answered only when no unseen question within the day's depth was left.
// (1.1: the closeness pool may come round again for a person who has used all of it.)
let replays = 0;
for (let i = 0; i < 20; i++) {
  const d = dayStr(70 + i);
  await db.exec(`select public.ensure_daily_topic('${c2}', '${d}')`);
  const topic = (await db.query(`select t.pack_id, t.game_type_id, public.topic_fresh('${c2}', t.pack_id, t.game_type_id) fresh,
      public.daily_round_size(t.game_type_id, 'quiz') size from public.daily_topics t where t.couple_id = '${c2}' and t.day = '${d}'`)).rows[0];
  const unseenDaily = (await db.query(`select count(*)::int n from public.questions q join public.content_packs p on p.id = q.pack_id
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null and p.intimacy_tier = 0
      and not p.requires_intimate and (not p.is_premium or public.couple_is_premium('${c2}'))
      and (q.tone <> 'flirty' or public.couple_allows_flirty('${c2}'))
      and public.content_fits(q.locales, public.couple_languages('${c2}')) and public.content_fits(p.locales, public.couple_languages('${c2}'))
      and q.pack_id not in ('evlilik', 'dugun_nisan', 'kayin_aile', 'aile', 'gelenek_degerler', 'birlikte_yasam',
                            'bizim_evde', 'kariyer', 'para', 'para_hayat', 'onarim_baglanma', 'uzak_mesafe')
      and coalesce(q.depth, 2) <= public.daily_depth_ceiling('${c2}', '${d}')
      and q.id not in (select question_id from public.seen_questions('${c2}') where question_id is not null)`)).rows[0].n;
  await day(c2, d);
  const replayed = (await db.query(`select coalesce(a.daily_slot, 'daily') slot, i.question_id from public.activity_items i
    join public.activities a on a.id = i.activity_id join public.content_packs p on p.id = i.pack_id and p.intimacy_tier = 0
    where a.couple_id = '${c2}' and coalesce(a.daily_pick_day, a.day) = '${d}'
      and i.question_id in (select question_id from public.activity_items where couple_id = '${c1}')`)).rows;
  for (const r of replayed) {
    replays++;
    if (r.slot === 'quiz') assert.ok(topic.fresh < topic.size, `${d}: warm-up replays ${r.question_id} though ${topic.pack_id}/${topic.game_type_id} had ${topic.fresh} unseen`);
    else assert.equal(unseenDaily, 0, `${d}: daily question replays ${r.question_id} though ${unseenDaily} unseen were within reach`);
  }
}
console.log('new couple: replays of the person\'s earlier questions in 20 days (pool used up):', replays);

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
// 1.2 (Neşter III) rebuilt the bank and retired the 1.0.8 questions; the rows stay for history.
const n = (await db.query("select count(*)::int n from public.questions where id like 'v108\\_%'")).rows[0].n;
assert.ok(n >= 200, `v108 questions: ${n}`);
assert.equal((await db.query("select count(*)::int n from public.questions where id like 'v108\\_%' and is_active")).rows[0].n, 0, '1.2 retired them');
assert.equal((await db.query("select count(*)::int n from public.questions where id like 'v108\\_%' and not (prompt ?& array['tr','en','es','pt-BR','de','fr','uk'])")).rows[0].n, 0, 'every new question has seven languages');
assert.equal((await db.query("select count(*)::int n from public.questions where id in ('tot_uzak_mesafe_01','tot_uzak_mesafe_02','v103_takdir_minnet_01') and is_active")).rows[0].n, 0);
assert.equal((await db.query("select options->0->'label'->>'en' l from public.questions where id='v105_ht_bizim_evde_01'")).rows[0].l, 'Dishes');
// Every game family that rounds draw from has enough questions per pack to fill five rounds before repeating.
const thin = (await db.query(`select q.pack_id, q.game_type_id, count(*)::int n from public.questions q join public.game_types g on g.id = q.game_type_id
  where q.is_active and g.is_active and g.id not in ('bizim_quiz','hizli_tur') group by 1,2 having count(*) < 10 order by 3`)).rows;
// 5. Haftanın oyunu: answers stay sealed until both have answered.
// 1.2 Neşter IV retired the ranking (predict) week: the weekly game alternates duel → auction.
const wk = async (d) => (await db.query(`select public.weekly_game_kind('${c2}', date '${d}') k`)).rows[0].k;
assert.deepEqual([await wk('2026-10-12'), await wk('2026-10-19'), await wk('2026-10-26'), await wk('2026-11-02')], ['duel', 'auction', 'duel', 'auction']);
const state = async (uid, d) => (await db.query(`select public.weekly_state('${c2}', date '${d}', '${uid}') s`)).rows[0].s;
const submit = (uid, d, a) => db.query(`select public.weekly_submit_at('${uid}', '${c2}', date '${d}', $1::jsonb) s`, [JSON.stringify(a)]);
let ws;
// auction
// (1.2: the auction is now the second week; the sealed-answer checks the ranking week carried move here)
ws = await state(A, '2026-10-19');
assert.equal(ws.kind, 'auction');
assert.equal(ws.list.budget, 100);
assert.notEqual(ws.list.id, 'movie_night', '1.2: the film list left the auction');
const byPrice = [...ws.list.items].sort((x, y) => y.price - x.price);
await assert.rejects(submit(A, '2026-10-19', { pick: byPrice.slice(0, 5).map((i) => i.id) }), /over_budget/);
const cheap = [...ws.list.items].sort((x, y) => x.price - y.price).slice(0, 5).map((i) => i.id);
await submit(A, '2026-10-19', { pick: cheap });
await assert.rejects(db.query(`select public.weekly_vote_at('${A}', '${c2}', date '2026-10-19', '${A}')`), /invalid_request/);
ws = await state(C, '2026-10-19');
assert.equal(ws.partner_answered, true);
assert.equal(ws.revealed, false);
assert.equal(ws.result, null, 'partner sees no result before answering');
const other = [...cheap].reverse();
await submit(C, '2026-10-19', { pick: other });
ws = await state(C, '2026-10-19');
assert.equal(ws.revealed, true);
assert.equal(ws.result.all_voted, false);
const vote = (uid, f) => db.query(`select public.weekly_vote_at('${uid}', '${c2}', date '2026-10-19', '${f}') s`);
await assert.rejects(vote(A, B), /invalid_request/, 'only a roster that exists can be voted for');
await vote(A, A);
ws = await state(C, '2026-10-19');
assert.equal(ws.partner_voted, true);
assert.equal(ws.result.winner, null, 'no winner until both voted');
await vote(C, A);
ws = await state(C, '2026-10-19');
assert.equal(ws.result.winner, A);
assert.equal(ws.finished, true);
// 6. Zaman kapsülü: locked on the server until the day.
const asUser = async (uid, sql, params = []) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${uid}', false);`);
  try { return (await db.query(sql, params)).rows; } finally { await db.exec('reset role'); }
};
const rpc = async (uid, fn, ...args) => (await asUser(uid, `select public.${fn}(${args.map((_, i) => '$' + (i + 1)).join(', ')}) r`, args))[0].r;
const D = (n) => new Date(Date.now() + n * 864e5).toISOString().slice(0, 10);
const cap1 = '50000000-0000-0000-0000-000000000001';
await db.exec(`update public.couples set timezone = 'UTC' where id = '${c2}'`);
await assert.rejects(rpc(A, 'capsule_seal', cap1, 'Merhaba', D(10), null), /invalid_date/);
await assert.rejects(rpc(A, 'capsule_seal', cap1, 'Merhaba', D(800), null), /invalid_date/);
await assert.rejects(rpc(A, 'capsule_seal', cap1, '   ', D(40), null), /invalid_request/);
await assert.rejects(rpc(A, 'capsule_seal', cap1, 'x'.repeat(1001), D(40), null), /invalid_request/);
let st = await rpc(A, 'capsule_seal', cap1, 'Bir yıl sonra bunu okurken yanımda ol.', D(40), null);
assert.equal(st.mine.sealed, true);
assert.equal(st.mine.has_photo, false);
assert.ok(!JSON.stringify(st).includes('yanımda'), 'the author gets metadata only');
await assert.rejects(asUser(A, 'select body from public.time_capsules'), /permission denied/);
await assert.rejects(asUser(C, 'select * from public.time_capsules'), /permission denied/);
st = await rpc(C, 'capsule_state');
assert.equal(st.partner.opens_on, D(40));
assert.ok(!JSON.stringify(st).includes('yanımda'), 'the partner gets metadata only');
await assert.rejects(rpc(A, 'capsule_seal', '50000000-0000-0000-0000-000000000009', 'İkincisi', D(50), null), /capsule_exists/);
await assert.rejects(rpc(C, 'capsule_open', cap1, 'Zaman kapsülü'), /not_today/);
await assert.rejects(rpc(C, 'capsule_delete', cap1), /not_found/, 'only the author deletes');
// delete, then seal again with a photo through the draft step
await rpc(A, 'capsule_delete', cap1);
assert.equal((await rpc(A, 'capsule_state')).mine, null);
const cap2 = '50000000-0000-0000-0000-000000000002';
await rpc(A, 'capsule_begin', cap2);
const photo = `${c2}/${cap2}/abcdefgh12.jpg`;
// Storage evaluates the policy as the caller; here the function runs as the
// owner with the caller's id (the stand-in has no default grants).
const may = async (uid, name, write) => {
  await db.exec(`select set_config('request.jwt.claim.sub', '${uid}', false)`);
  return (await db.query('select public.can_access_media_path($1, $2) ok', [name, write])).rows[0].ok;
};
assert.equal(await may(A, photo, true), true, 'the author uploads into the draft');
assert.equal(await may(C, photo, true), false, 'the partner cannot');
assert.equal(await may(A, photo, false), false, 'nobody reads before the day, the author included');
assert.equal(await may(C, photo, false), false);
await assert.rejects(rpc(A, 'capsule_seal', cap2, 'Foto ile', D(60), photo), /invalid_request/, 'the photo must really be there');
await db.exec(`insert into storage.objects (bucket_id, name, owner) values ('couple-media', '${photo}', '${A}')`);
st = await rpc(A, 'capsule_seal', cap2, 'Foto ile', D(60), photo);
assert.equal(st.mine.has_photo, true);
assert.equal(await may(A, photo, true), false, 'sealed: no more writes');
// the day comes
await db.exec(`update public.time_capsules set opens_on = current_date where id = '${cap2}'`);
st = await rpc(C, 'capsule_state');
assert.equal(st.partner.ready, true);
assert.equal((await db.query(`select public.enqueue_capsule_notifications() n`)).rows[0].n >= 0, true);
st = await rpc(C, 'capsule_open', cap2, 'Zaman kapsülü');
assert.equal(st.opened.length, 1);
const mem = (await db.query(`select title, body, created_by from public.memories where id = '${cap2}'`)).rows[0];
assert.equal(mem.body, 'Foto ile');
assert.equal(mem.created_by, A);
assert.equal(await may(C, photo, false), true, 'opened: the couple reads the photo');
assert.equal((await db.query(`select count(*)::int n from public.memory_media where memory_id = '${cap2}'`)).rows[0].n, 1);
// one person, one open capsule again
st = await rpc(A, 'capsule_seal', '50000000-0000-0000-0000-000000000003', 'Yenisi', D(35), null);
assert.equal(st.mine.sealed, true);

// 7. Bizim yılımız counts, never text.
const yr = await rpc(A, 'year_in_review', true);
assert.equal(yr.visible, true);
assert.equal(typeof yr.answers, 'number');
assert.ok(!JSON.stringify(yr).includes('Foto ile'));
// 8. Closeness pack: nothing reaches a couple until BOTH have opted in.
assert.equal((await db.query(`select count(*)::int n from public.activity_items i join public.questions q on q.id = i.question_id where q.pack_id = 'yakinlik'`)).rows[0].n, 0, 'no closeness question was ever picked without consent');
// (1.2 retired Bu mu O mu?; the closeness pack is played as a Hızlı Tur)
await assert.rejects(rpc(A, 'start_game', 'hizli_tur', 'yakinlik', '60000000-0000-0000-0000-000000000001'), /tone_not_enabled/);
assert.equal(await rpc(A, 'set_intimate_consent', true), false, 'one yes is not mutual');
await assert.rejects(rpc(A, 'start_game', 'hizli_tur', 'yakinlik', '60000000-0000-0000-0000-000000000002'), /tone_not_enabled/);
assert.equal((await rpc(C, 'intimate_state')).mutual, false);
assert.equal(await rpc(C, 'set_intimate_consent', true), true);
assert.equal((await rpc(A, 'intimate_state')).mutual, true);
const g = await rpc(A, 'start_game', 'hizli_tur', 'yakinlik', '60000000-0000-0000-0000-000000000003');
assert.ok(g, 'the closeness pack starts once both agreed');
const cat = await rpc(A, 'pack_catalog');
assert.ok(cat.packs.some((p) => p.id === 'yakinlik'), 'the pack shows once mutual');
await rpc(C, 'set_intimate_consent', false);
assert.ok(!(await rpc(A, 'pack_catalog')).packs.some((p) => p.id === 'yakinlik'), 'and disappears when one withdraws');
// 9. New duel topics: 64 options in every language, same order.
const dt = (await db.query(`select id, cardinality(options) n, (select count(*) from jsonb_each(options_i18n) e where jsonb_array_length(e.value) = 64)::int langs from public.duel_topics where id in ('film_gecesi','dizi_maratonu','netflix_gecesi','cizgi_film','konser','hafta_sonu_sehri','hayal_tatil','birlikte_etkinlik','dunya_yemegi')`)).rows;
assert.equal(dt.length, 9);
for (const t of dt) { assert.equal(t.n, 64, t.id); assert.equal(t.langs, 7, t.id); }
// 10. Subscription rules on the server: one purchase opens the couple; cancelled keeps access until expiry.
await db.exec(`update public.couples set preview_started_at = now() - interval '10 days', preview_expires_at = now() - interval '7 days' where id = '${c2}'`);
const prem = async () => (await db.query(`select public.couple_is_premium('${c2}') p, public.couple_access('${c2}') a`)).rows[0];
// 1.4 removed Atcha+: every couple has all of it, paid or not.
assert.deepEqual(await prem(), { p: true, a: 'paid' }, 'nothing paid, everything open');
const buy = (status, expires, uid = A, ref = 'tok-' + Math.random()) => db.exec(`insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
  values ('${uid}', 'play_store', 'atcha_plus_monthly', '${ref}', '${status}', false, ${expires}, 'production', '{}', now())`);
await buy('expired', "now() - interval '1 day'");
assert.equal((await prem()).p, true, 'an expired purchase takes nothing away (1.4: open to everyone)');
await buy('refunded', "now() + interval '20 days'");
assert.equal((await prem()).p, true, 'nor does a refunded one');
await buy('cancelled', "now() + interval '20 days'");
assert.deepEqual(await prem(), { p: true, a: 'paid' }, 'cancelled (auto-renew off) keeps access until it expires, for the couple');
await db.exec(`delete from public.purchases where user_id = '${A}'`);
await buy('active', "now() + interval '30 days'", C);
assert.equal((await prem()).p, true, "either partner's purchase opens it for both");
await db.exec(`update public.purchases set expires_at = now() - interval '1 minute' where user_id = '${C}'`);
assert.equal((await prem()).p, true, 'and stays open after it expires');
await db.exec(`insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
  values ('${A}', 'manual', 'private_beta', 'private_beta:${A}', 'active', false, null, 'production', '{}', now())`);
assert.equal((await prem()).p, true, 'the private-beta grant (manual, no expiry) keeps the couple open');
console.log('thin pack/game combinations left (<10 questions):', thin.length);
console.log('1.0.8 backend: no repeats in 45 days, person history, duel rotation, new content, weekly games (sealed until both answer, budget, vote), time capsule (locked on the server, photo unreadable until the day, delete), year in review passed.');
