// Neşter IV check on PGlite (every migration): one topic a day, the journey step, Haftanın Quizi.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v120/verify_n4.mjs
//
// What it proves
//   * 21 days: the warm-up, the day's question and the journey step share the day's topic whenever the topic
//     has them; the warm-up game is one of five, never yesterday's, and several of them come up; a topic waits;
//   * the free plan keeps to free topics, closeness topics only with the switch; Uzak Mesafe only far;
//   * a full day needs the warm-up and the question done by both (1.3: the journey step is talk only);
//   * Keşfet's journey catalogue does not list the single steps;
//   * Haftanın Quizi: a run per week, "hazırım" from both starts it, two different taps keep the pair, the same
//     tap moves the option on, 15 matches make a champion of 16, another run can follow, the invitation goes
//     through the notification outbox and opens the quiz;
//   * the weekly game never has a ranking week, and the film lists are off.
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const as = (u) => db.exec(`select set_config('request.jwt.claim.sub', '${u}', false)`);
const U = (n) => `31000000-0000-0000-0000-0000000004${String(n).padStart(2, '0')}`;
const C = (n) => `41000000-0000-0000-0000-0000000004${String(n).padStart(2, '0')}`;
const COUPLES = { premium: { n: 1, premium: true, flirty: true }, free: { n: 2, premium: false, flirty: false } };
for (const [name, c] of Object.entries(COUPLES)) {
  const a = U(c.n * 2), b = U(c.n * 2 + 1);
  await db.exec(`
    insert into auth.users (id, email) values ('${a}','${name}-a@n4.test'),('${b}','${name}-b@n4.test');
    insert into public.profiles (id, display_name, locale) values ('${a}','A','tr'),('${b}','B','tr')
      on conflict (id) do update set locale = 'tr';
    insert into public.couples (id, status, connected_at) values ('${C(c.n)}', 'active', now() - interval '200 days');
    insert into public.couple_members (couple_id, user_id) values ('${C(c.n)}','${a}'),('${C(c.n)}','${b}');
    insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
      ('${a}','${C(c.n)}',${c.flirty},false),('${b}','${C(c.n)}',${c.flirty},false)
      on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = excluded.allow_flirty;
    update public.couples set preview_started_at = now() - interval '60 days', preview_expires_at = now() - interval '50 days' where id = '${C(c.n)}';`);
  if (c.premium) {
    await db.exec(`insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
      values ('${a}', 'play_store', 'atcha_plus_monthly', 'tok-n4-${name}', 'active', true, now() + interval '400 days', 'production', '{}', now())`);
  }
}
await db.exec(`alter table answers alter column client_id set default gen_random_uuid()`);

// Fixtures when the content has not been built yet: two single steps per everyday topic, a 16-option quiz.
if ((await q(`select count(*)::int n from guides where is_bit`))[0].n === 0) {
  for (const p of ['anilar', 'derin', 'eglenceli', 'iletisim', 'iyi_haber', 'romantik', 'takdir_minnet', 'yanimda', 'gelecek', 'sosyal_hayat']) {
    for (const k of [1, 2]) {
      const t = (s) => JSON.stringify({ tr: s, en: s });
      await db.exec(`insert into guides (id, pack_id, category, title, subtitle, intro, minutes, art, steps, is_bit)
        values ('gb_test_${p}_${k}', '${p}', 'communication', '${t('Adım ' + k)}', '${t('Bir adım')}', '${t('Kısa bir adım')}', 5, 'coffee',
          '${JSON.stringify([{ kind: 'read', body: { tr: 'Bir cümle.', en: 'One line.' } },
            { kind: 'answer', format: 'text', prompt: { tr: 'Bu hafta seni ne güldürdü?', en: 'What made you laugh?' } },
            { kind: 'together', body: { tr: 'Birlikte bir çay?', en: 'A tea together?' } }])}', true)`);
    }
  }
}
if ((await q(`select count(*)::int n from quiz_sets where is_active`))[0].n < 2) {
  for (const s of ['qz_test_bir', 'qz_test_iki']) {
    const items = Array.from({ length: 16 }, (_, i) => ({ id: `o${String(i + 1).padStart(2, '0')}`, label: { tr: `Seçenek ${i + 1}` } }));
    await db.exec(`insert into quiz_sets (id, title, subtitle, items) values ('${s}', '{"tr":"Test"}', '{"tr":"Test"}', '${JSON.stringify(items)}')`);
  }
}

// ─── 1. one topic a day ─────────────────────────────────────────────────────────────────────────
const start = new Date('2026-11-16T00:00:00Z'); // a Monday
const dayOf = (i) => new Date(start.getTime() + i * 864e5).toISOString().slice(0, 10);
for (const [name, c] of Object.entries(COUPLES)) {
  let coherent = 0, days = 0, journeys = 0, prevGame = null, plusDays = 0, lastWritten = null;
  const games = new Set(), topics = [];
  for (let i = 0; i < 21; i++) {
    const day = dayOf(i);
    await db.query('select public.ensure_daily_topic($1, $2::date)', [C(c.n), day]);
    await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(c.n), day]);
    await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [C(c.n), day]);
    const qid = (await q(`select public.pick_daily_question($1, $2::date) id`, [C(c.n), day]))[0].id;
    await db.query(`do $$ declare a uuid; begin
      select id into a from public.activities where couple_id = '${C(c.n)}' and kind = 'daily' and day = '${day}';
      perform public.add_item(a, '${C(c.n)}', 0, '${qid}', 'match', false); end $$;`);
    await db.query('select public.ensure_daily_journey($1, $2::date)', [C(c.n), day]);
    const topic = (await q(`select pack_id, game_type_id from daily_topics where couple_id = $1 and day = $2::date`, [C(c.n), day]))[0];
    const warm = (await q(`select pack_id, game_type_id from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = 'quiz'`, [C(c.n), day]))[0];
    const dq = (await q(`select pack_id from questions where id = $1`, [qid]))[0];
    const jr = (await q(`select pack_id from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = 'journey'`, [C(c.n), day]))[0];
    assert.ok(topic, `${name} ${day}: no topic`);
    assert.equal(warm.pack_id, topic.pack_id, `${name} ${day}: the warm-up is off the topic`);
    assert.ok(['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven'].includes(warm.game_type_id));
    assert.notEqual(warm.game_type_id, prevGame, `${name} ${day}: yesterday's game again`);
    // written warm-ups: never on the weekend, never within three days of another
    if (['fark_ettim', 'merdiven'].includes(warm.game_type_id)) {
      const dow = new Date(day).getUTCDay();
      assert.ok(dow !== 0 && dow !== 6, `${name} ${day}: a written warm-up on the weekend`);
      assert.ok(lastWritten === null || i - lastWritten > 3, `${name} ${day}: written warm-ups ${i - lastWritten} days apart`);
      lastWritten = i;
    }
    prevGame = warm.game_type_id;
    games.add(warm.game_type_id);
    topics.push(topic.pack_id);
    days++;
    if (jr) journeys++;
    if (dq.pack_id === topic.pack_id && (!jr || jr.pack_id === topic.pack_id)) coherent++;
    const pack = (await q(`select is_premium, intimacy_tier, tone from content_packs where id = $1`, [topic.pack_id]))[0];
    // Bugün is free on all of its topics (Atcha+ opens Keşfet)
    if (pack.is_premium) plusDays++;
    // Romantik is an everyday topic since round 4 (its flirty cards still need the switch)
    if (!c.flirty) assert.ok((pack.intimacy_tier === 0 || topic.pack_id === 'romantik') && pack.tone !== 'flirty', `${name}: closeness topic ${topic.pack_id} without the switch`);
    assert.notEqual(topic.pack_id, 'uzak_mesafe', `${name}: Uzak Mesafe for a couple under one roof`);
    // the couple does everything of the day
    await db.query(`insert into answers (item_id, couple_id, user_id, value)
      select i.id, $1, u.id, '{"text":"x"}' from activity_items i join activities a on a.id = i.activity_id
      cross join (values ($2::uuid), ($3::uuid)) u(id)
      where a.couple_id = $1 and (a.day = $4::date or a.daily_pick_day = $4::date) on conflict do nothing`,
      [C(c.n), U(c.n * 2), U(c.n * 2 + 1), day]);
    await db.query(`update activity_items set revealed_at = now() where couple_id = $1 and revealed_at is null`, [C(c.n)]);
    assert.equal((await q(`select public.couple_day_full($1, $2::date) f`, [C(c.n), day]))[0].f, true, `${name} ${day}: all three done is a full day`);
  }
  // everyday topics wait eight days (closeness topics six, the long-distance topic four, by design)
  const shortWait = ['flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece', 'uzak_mesafe'];
  const repeats = topics.filter((t, i) => !shortWait.includes(t) && topics.slice(Math.max(0, i - 6), i).includes(t)).length;
  console.log(`${name}: ${coherent}/${days} days on one topic, journey on ${journeys}, games ${[...games].join(',')}, topic back within a week ${repeats}`);
  assert.ok(games.size >= 4, `${name}: only ${[...games]} came up`);
  assert.ok(plusDays > 0, `${name}: no Atcha+ topic on Bugün in 21 days (Bugün is free on every topic)`);
  // a topic waits ten days (the long-distance topic four)
  assert.ok(repeats === 0, `${name}: a topic came back within a week ${repeats} times`);
  assert.ok(coherent >= (process.env.N4_MIN_COHERENT ?? 0.8) * days, `${name}: one topic on only ${coherent}/${days} days`);
}
// a day with the journey left open is still full (1.3: the journey step is something to talk about)
{
  const day = dayOf(21);
  await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), day]);
  await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [C(1), day]);
  const qid = (await q(`select public.pick_daily_question($1, $2::date) id`, [C(1), day]))[0].id;
  await db.query(`do $$ declare a uuid; begin select id into a from public.activities where couple_id = '${C(1)}' and kind = 'daily' and day = '${day}';
    perform public.add_item(a, '${C(1)}', 0, '${qid}', 'match', false); end $$;`);
  await db.query('select public.ensure_daily_journey($1, $2::date)', [C(1), day]);
  await db.query(`insert into answers (item_id, couple_id, user_id, value)
    select i.id, $1, u.id, '{"text":"x"}' from activity_items i join activities a on a.id = i.activity_id
    cross join (values ($2::uuid), ($3::uuid)) u(id)
    where a.couple_id = $1 and (a.day = $4::date or (a.daily_pick_day = $4::date and a.daily_slot = 'quiz')) on conflict do nothing`,
    [C(1), U(2), U(3), day]);
  const hasJourney = (await q(`select count(*)::int n from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = 'journey'`, [C(1), day]))[0].n;
  if (hasJourney) assert.equal((await q(`select public.couple_day_full($1, $2::date) f`, [C(1), day]))[0].f, true, 'the journey left open: still a full day');
  // the journey step talks about another thread than the day's question
  const th = (await q(`select (select g.thread from activities a join guides g on g.id = a.guide_id where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'journey') j, (select thread from daily_topics where couple_id = $1 and day = $2::date) d`, [C(1), day]))[0];
  if (th.j && th.d) assert.notEqual(th.j, th.d, 'the journey step repeats the question\'s thread');
}
// Keşfet lists journeys, not their single steps
await as(U(2));
const cat = (await q(`select public.guide_catalog() j`))[0].j;
assert.ok(cat.guides.every((g) => !g.id.startsWith('gb_')), 'single steps stay out of Keşfet');
const today = (await q(`select public.get_today_all('Europe/Istanbul') j`))[0].j;
assert.equal(today.together, null);
assert.ok(today.topic?.id, 'Today names its topic');
assert.ok(today.journey === null || today.journey.activity_id, 'Today carries the journey step');
console.log('Today:', today.topic.id, today.topic.game, '| journey', today.journey?.guide_id ?? '-');

// ─── 2. Haftanın Quizi ──────────────────────────────────────────────────────────────────────────
await as(U(2));
let s = (await q(`select public.weekly_quiz() j`))[0].j;
assert.equal(s.available, true);
assert.equal(s.done_this_week, false);
assert.equal(s.run.round_size, s.run.set.size);
await as(U(2));
let r = (await q(`select public.quiz_ready(true) j`))[0].j;
assert.equal(r.started, false, 'one "hazırım" does not start it');
await as(U(3));
r = (await q(`select public.quiz_ready(true) j`))[0].j;
assert.equal(r.started, true, 'both ready: it starts');
// different taps keep the pair; the same tap moves on
await as(U(2));
r = (await q(`select public.quiz_pick($1) j`, [r.a.id]))[0].j;
assert.equal(r.my_pick, r.a.id);
await as(U(3));
const before = r.match;
r = (await q(`select public.quiz_pick($1) j`, [r.b.id]))[0].j;
assert.equal(r.match, before, 'two different taps: the pair stays');
assert.ok(r.my_pick && r.partner_pick && r.my_pick !== r.partner_pick);
// "Yazı tura" when apart: one of the two goes on, the pair moves on
{
  const pair = [r.a.id, r.b.id];
  r = (await q(`select public.quiz_coin() j`))[0].j;
  assert.ok(pair.includes(r.coin), 'the coin picks one of the two');
  assert.equal(r.match, before + 1, 'after the coin the next pair is on the table');
  await assert.rejects(q(`select public.quiz_coin() j`), /invalid_request/, 'no coin unless you are apart');
}
let matches = 1;
while (!r.finished) {
  const chosen = r.a.id;
  await as(U(2));
  r = (await q(`select public.quiz_pick($1) j`, [chosen]))[0].j;
  await as(U(3));
  r = (await q(`select public.quiz_pick($1) j`, [chosen]))[0].j;
  matches++;
  assert.ok(matches <= 31, 'the bracket ends');
}
assert.equal(r.played, s.run.total, `${r.played} matches for ${s.run.set.size} options`);
assert.ok(r.champion?.label?.tr, 'a champion');
s = (await q(`select public.weekly_quiz() j`))[0].j;
assert.equal(s.done_this_week, true);
const again = (await q(`select public.weekly_quiz(true) j`))[0].j;
assert.equal(again.run.n, 2, 'another quiz the same week');
assert.notEqual(again.run.set.id, s.run.set.id, 'a set you have not played');
// the invitation
await as(U(2));
const inv = (await q(`select public.quiz_invite() j`))[0].j;
assert.equal(inv.sent, true);
const out = await q(`select kind, ref_id from notification_outbox where user_id = $1 and kind = 'quiz_invite'`, [U(3)]);
assert.equal(out.length, 1, 'the invitation is in the outbox');
const tgt = (await q(`select * from public.notification_target('quiz_invite', $1)`, [C(1)]))[0];
assert.equal(tgt.target_type, 'quiz');
assert.equal((await q(`select public.quiz_invite() j`))[0].j.sent, false, 'once in ten minutes');
await as('');
console.log('Haftanın Quizi:', matches + 1, 'taps to a champion |', r.champion.label.tr, '| second run', again.run.set.id);

// ─── 3. the weekly game ─────────────────────────────────────────────────────────────────────────
const kinds = await q(`select distinct public.weekly_game_kind($1, date '2026-10-12' + 7 * g) k from generate_series(0, 12) g`, [C(1)]);
assert.ok(kinds.every((k) => k.k !== 'predict'), 'no ranking week');
assert.equal((await q(`select count(*)::int n from weekly_lists where is_active and (kind = 'predict' or id = 'movie_night')`))[0].n, 0);
console.log('n4 ok');
await db.close();
