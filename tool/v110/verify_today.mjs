// 1.1 backend check on PGlite (daily intimacy), brought to 1.2 (Neşter IV: one topic a day).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v110/verify_today.mjs
//
// Five simulated couples over 30 days (from Monday 2026-08-31, so a recent relationship date is valid): the warm-up
// round and the daily question are generated exactly as Today does, and for each day
//   * one warm-up round on the day's topic, of its daily size, never yesterday's game,
//   * a tier above what the couple agreed to never shows up (adult only with both opt-ins
//     and a relationship older than two weeks, flirty and closeness topics only with the switch on),
//   * closeness topics come on the closeness evenings, the same topic does not come two days running, repeats stay low,
//   * the free plan keeps all of Today open,
//   * no weekday maps to the "prediction" presentation, and none of the daily picks is one.
// Then: with no closeness round left, the days are still made within consent.
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const U = (n) => `30000000-0000-0000-0000-0000000000${String(n).padStart(2, '0')}`;
const C = (n) => `40000000-0000-0000-0000-0000000000${String(n).padStart(2, '0')}`;
const q = async (sql, params = []) => (await db.query(sql, params)).rows;

// ─── configurations ──────────────────────────────────────────────────────────
//  premium: an active purchase · free: the preview is over · intimate/flirty per partner
const CONFIGS = {
  premiumBoth: { n: 1, premium: true, a: { flirty: true, intimate: true }, b: { flirty: true, intimate: true }, ceiling: 3 },
  freeBoth: { n: 2, premium: false, a: { flirty: true, intimate: true }, b: { flirty: true, intimate: true }, ceiling: 3 },
  freeFlirty: { n: 3, premium: false, a: { flirty: true, intimate: false }, b: { flirty: true, intimate: true }, ceiling: 2 },
  freeOff: { n: 4, premium: false, a: { flirty: false, intimate: false }, b: { flirty: true, intimate: true }, ceiling: 1 },
  // opted in, together for a few days only: capped below the adult rung until day 14.
  // 1.2: Today's topics (today_packs) read the cap on the couple's real day, so the relationship starts three
  // real days ago and every simulated day is capped; the rung opening is checked on today_packs below.
  newCouple: { n: 5, premium: true, a: { flirty: true, intimate: true }, b: { flirty: true, intimate: true }, ceiling: 3,
    relationshipDaysAgo: 3, capUntil: '9999-12-31' },
};
const DAYS = 30;
const start = new Date('2026-08-31T00:00:00Z');
const dayOf = (i) => new Date(start.getTime() + i * 864e5).toISOString().slice(0, 10);
const days = Array.from({ length: DAYS }, (_, i) => dayOf(i));

for (const [name, c] of Object.entries(CONFIGS)) {
  const a = U(c.n * 2), b = U(c.n * 2 + 1);
  await db.exec(`
    insert into auth.users (id, email) values ('${a}','${name}-a@x.test'),('${b}','${name}-b@x.test');
    insert into public.profiles (id, display_name, locale) values ('${a}','A ${name}','tr'),('${b}','B ${name}','tr')
      on conflict (id) do update set locale = 'tr';
    insert into public.couples (id, status, connected_at, relationship_start)
      values ('${C(c.n)}', 'active', now() - interval '90 days', ${c.relationshipStart ? `'${c.relationshipStart}'` : 'null'});
    insert into public.couple_members (couple_id, user_id) values ('${C(c.n)}','${a}'),('${C(c.n)}','${b}');
    insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
      ('${a}','${C(c.n)}',${c.a.flirty},${c.a.intimate}),('${b}','${C(c.n)}',${c.b.flirty},${c.b.intimate})
      on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = excluded.allow_flirty,
        allow_intimate = excluded.allow_intimate;
    update public.couples set preview_started_at = now() - interval '30 days', preview_expires_at = now() - interval '20 days'
      where id = '${C(c.n)}';`);
  if (c.premium) {
    await db.exec(`insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
      values ('${a}', 'play_store', 'atcha_plus_monthly', 'tok-${name}', 'active', true, now() + interval '400 days', 'production', '{}', now())`);
  }
  if (c.relationshipDaysAgo) {
    await db.exec(`update public.couples set relationship_start = public.couple_day(id) - ${c.relationshipDaysAgo} where id = '${C(c.n)}'`);
  }
}

// ─── the content: tiers, the new pack, the flirty daily rows ─────────────────
const tiers = Object.fromEntries((await q(`select id, intimacy_tier t from public.content_packs where intimacy_tier > 0`)).map((r) => [r.id, r.t]));
assert.deepEqual(tiers, { romantik: 1, dokunus: 1, flortoz: 2, yakinlik: 3, arzu: 3, cesur_gece: 3 });
const dokunus = (await q(`select tone, is_premium, requires_intimate, locales, art from public.content_packs where id = 'dokunus'`))[0];
assert.deepEqual(dokunus, { tone: 'light', is_premium: false, requires_intimate: false, locales: ['tr'], art: 'flower' },
  'the closeness pack needs no consent and no Atcha+');
const perGame = Object.fromEntries((await q(`select coalesce(game_type_id, 'daily') g, count(*)::int n from public.questions
  where pack_id = 'dokunus' and is_active group by 1`)).map((r) => [r.g, r.n]));
// 1.2 (Neşter III): the families that impose options are retired and the bank was rewritten; Dokunuş keeps
// warm-up rounds in the active games (no daily question of its own), Flörtöz a couple of daily questions.
const games = Object.fromEntries((await q(`select id, round_size from public.game_types where is_active`)).map((r) => [r.id, r.round_size]));
const dokunusGames = Object.keys(perGame).filter((g) => g !== 'daily');
assert.ok(dokunusGames.length >= 3 && dokunusGames.every((g) => g in games), JSON.stringify(perGame));
for (const g of dokunusGames) {
  const want = (await q(`select public.daily_round_size($1, 'quiz') n`, [g]))[0].n;
  assert.ok(perGame[g] >= want, `dokunus/${g}: ${perGame[g]}`);
}
assert.ok((await q(`select count(*)::int n from public.questions where pack_id = 'flortoz' and game_type_id is null and is_active`))[0].n >= 2,
  'the flirty pack has daily questions');
// (active rows: 1.2 retired older Dokunuş rows; what is live stays light, R0 and free of guessing)
assert.equal((await q(`select count(*)::int n from public.questions where pack_id = 'dokunus' and is_active and (prompt::text ~* 'tahmin' or tone not in ('light', 'deep') or risk <> 'R0')`))[0].n, 0);
// the ladder is enforced by the schema, not by good intentions
await assert.rejects(db.query(`insert into public.content_packs (id, title, description, tone, is_premium, sort_order, requires_intimate, intimacy_tier)
  values ('t_bad3', '{"tr":"x"}', '{"tr":"x"}', 'flirty', false, 999, false, 3)`), /content_packs_intimacy_tier_check/, 'tier 3 needs the opt-in flag');
await assert.rejects(db.query(`insert into public.content_packs (id, title, description, tone, is_premium, sort_order, requires_intimate, intimacy_tier)
  values ('t_bad2', '{"tr":"x"}', '{"tr":"x"}', 'light', false, 999, false, 2)`), /content_packs_intimacy_tier_check/, 'tier 2 is a flirty pack');

// ─── Thursday and the prediction presentation ────────────────────────────────
const kinds = (await q(`select extract(isodow from d)::int dow, public.daily_presentation_for(d::date)::text k
  from generate_series(date '2026-08-31', date '2026-09-06', interval '1 day') d order by 1`)).map((r) => r.k);
// 1.2 (v120_daily_arc): the weekday follows the arc — Friday a conversation, Saturday a small invitation, Sunday a memory.
assert.deepEqual(kinds, ['check_in', 'question', 'would_you_rather', 'question', 'conversation', 'tiny_challenge', 'memory_prompt']);
assert.equal((await q(`select count(*)::int n from public.questions where presentation = 'prediction'`))[0].n, 0,
  'the 30 prediction-kind items are plain questions now');
// (1.2 Neşter III: a smaller, rewritten daily bank of plain questions)
assert.ok((await q(`select count(*)::int n from public.questions where game_type_id is null and is_active and presentation = 'question'`))[0].n >= 60);
assert.ok(!(await q(`select prompt ->> 'tr' p from public.questions where id in ('d_225','d_243')`)).some((r) => /tahmin/i.test(r.p)),
  'the two daily rows that framed a guess are rewritten');

// ─── simulate the days ───────────────────────────────────────────────────────
// 1.2 (Neşter IV): Bugün is one topic a day — a warm-up round from the topic (slot 'quiz'), the day's
// question from the topic, a journey step. The 1.1 "every day carries closeness in one of two rounds"
// rule is gone: closeness topics come on the closeness evenings (Wednesday, Friday, Saturday) for a
// couple that turned them on. The consent ceiling, the plan and the no-prediction rules still hold.
const log = {}; // name -> day -> { rounds: [{slot, pack, game, tier, items}], topic, question: {pack, tier, kind} }
for (const [name, c] of Object.entries(CONFIGS)) {
  const id = C(c.n);
  log[name] = {};
  for (const day of days) {
    await db.query('select public.ensure_daily_rounds($1, $2::date)', [id, day]);
    await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [id, day]);
    await db.query(`do $$ declare a uuid; qid text; begin
      select id into a from public.activities where couple_id = '${id}' and kind = 'daily' and day = '${day}';
      qid := public.pick_daily_question('${id}', '${day}');
      if qid is not null then perform public.add_item(a, '${id}', 0, qid, 'match', false); end if; end $$;`);
    const rounds = await q(`select a.daily_slot slot, a.pack_id pack, a.game_type_id game, p.intimacy_tier tier, p.is_premium prem, p.requires_intimate adult,
        p.tone, (select count(*)::int from activity_items i where i.activity_id = a.id) items,
        public.daily_round_size(a.game_type_id, a.daily_slot) want,
        (select array_agg(i.question_id order by i.position) from activity_items i where i.activity_id = a.id) qs
      from activities a join content_packs p on p.id = a.pack_id
      where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot is not null order by a.daily_slot`, [id, day]);
    const topic = (await q(`select pack_id, game_type_id from daily_topics where couple_id = $1 and day = $2::date`, [id, day]))[0];
    const question = (await q(`select i.question_id qid, i.pack_id pack, p.intimacy_tier tier, p.is_premium prem, p.requires_intimate adult, i.presentation::text kind
      from activities a join activity_items i on i.activity_id = a.id join content_packs p on p.id = i.pack_id
      where a.couple_id = $1 and a.kind = 'daily' and a.day = $2::date`, [id, day]))[0];
    log[name][day] = { rounds, topic, question };
  }
}

const WARMUPS = ['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven'];
const adultOk = (c, day) => c.a.intimate && c.b.intimate && c.a.flirty && c.b.flirty && (!c.capUntil || day >= c.capUntil);
const flirtyOk = (c) => c.a.flirty && c.b.flirty;
const evening = (day) => [3, 5, 6].includes(((new Date(day).getUTCDay() + 6) % 7) + 1);
const stats = {};
for (const [name, c] of Object.entries(CONFIGS)) {
  let adultDays = 0, closeDays = 0, closeOnEvenings = 0, eveningsWithClose = 0, evenings = 0, sameTopic = 0, prev = null, prevGame = null;
  const ceilingOf = (day) => (c.capUntil && day < c.capUntil ? 2 : c.ceiling);
  const seen = new Map();
  let items = 0, intimacyItems = 0, intimacyRepeats = 0, repeats = 0;
  for (const day of days) {
    const { rounds, topic, question } = log[name][day];
    assert.equal(rounds.length, 1, `${name} ${day}: one warm-up round`);
    const r = rounds[0];
    assert.equal(r.slot, 'quiz', `${name} ${day}: the warm-up slot`);
    assert.ok(WARMUPS.includes(r.game), `${name} ${day}: ${r.game}`);
    assert.equal(r.items, r.want, `${name} ${day} ${r.game}: ${r.items} items`);
    assert.ok(topic && topic.pack_id === r.pack, `${name} ${day}: the warm-up is on the day's topic`);
    assert.notEqual(r.game, prevGame, `${name} ${day}: yesterday's game again`);
    prevGame = r.game;
    // 1.2 Neşter IV: Bugün is free on every one of its topics (Atcha+ opens Keşfet), so a free couple may get an Atcha+ topic here.
    // consent: nothing above what both agreed to
    // 1.2 Neşter IV: Romantik is an everyday topic (its flirty cards still follow the switch)
    assert.ok(r.tier <= ceilingOf(day) || r.pack === 'romantik', `${name} ${day}: ${r.pack} (tier ${r.tier}) above the ceiling ${ceilingOf(day)}`);
    if (r.adult || r.tier === 3) assert.ok(adultOk(c, day), `${name} ${day}: adult pack ${r.pack} without consent`);
    if (r.tier === 2 || r.tone === 'flirty') assert.ok(flirtyOk(c), `${name} ${day}: flirty pack with the switch off`);
    // 1.2: closeness topics only for a couple that turned closeness on
    // Neşter IV: Romantik is an everyday topic (its flirty cards still need the switch)
    if (r.tier > 0 && r.pack !== 'romantik') assert.ok(flirtyOk(c), `${name} ${day}: closeness topic ${r.pack} without the switch`);
    for (const qid of r.qs) {
      const n = seen.get(qid) ?? 0;
      if (n > 0) { repeats++; if (r.tier > 0) intimacyRepeats++; }
      seen.set(qid, n + 1);
      items++;
      if (r.tier > 0) intimacyItems++;
    }
    // 1.2 Neşter IV: the closeness topics are these five; Romantik is an everyday topic.
    const close = ['flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece'].includes(r.pack);
    if (evening(day)) { evenings++; if (close) eveningsWithClose++; }
    if (close) { closeDays++; if (evening(day)) closeOnEvenings++; }
    if (r.tier === 3) adultDays++;
    if (prev !== null && prev === r.pack) sameTopic++;
    prev = r.pack;
    // the daily question never goes past what was agreed either
    if (question) {
      assert.ok(question.tier <= ceilingOf(day) || question.pack === 'romantik', `${name} ${day}: question ${question.qid} above the ceiling`);
      // 1.2 Neşter IV: the day question may come from an Atcha+ topic too (Bugün is free).
      if (question.adult || question.tier === 3) assert.ok(adultOk(c, day), `${name} ${day}: adult question without consent`);
      assert.notEqual(question.kind, 'prediction', `${name} ${day}: prediction presentation`);
    }
  }
  stats[name] = { adultDays, closeDays, closeOnEvenings, eveningsWithClose, evenings, sameTopic,
    repeatRate: +(repeats / items).toFixed(3), intimacyRepeatRate: intimacyItems ? +(intimacyRepeats / intimacyItems).toFixed(3) : 0,
    packs: Object.fromEntries(days.map((d) => log[name][d].rounds[0].pack).reduce((m, p) => m.set(p, (m.get(p) ?? 0) + 1), new Map())) };
}
console.log(JSON.stringify(stats));
if (process.env.TIMELINE) {
  for (const name of Object.keys(CONFIGS)) {
    console.log(name);
    for (const d of days) console.log(' ', d, log[name][d].rounds.map((r) => `${r.slot}:${r.pack}/${r.game}(${r.tier})`).join('  '), '| q:', log[name][d].question?.pack);
  }
}

// consent boundaries, stated once more over the raw rows
for (const name of ['freeFlirty', 'freeOff']) {
  for (const d of days) for (const r of log[name][d].rounds) assert.ok(r.tier < 3 && !r.adult, `${name}: ${r.pack}`);
}
for (const d of days.filter((x) => x < CONFIGS.newCouple.capUntil)) {
  for (const r of log.newCouple[d].rounds) assert.ok(r.tier < 3, `new couple ${d}: ${r.pack}`);
}
// the adult rung opens once the relationship is two weeks old
const adultTopics = async () => (await q(`select count(*)::int n from unnest(public.today_packs($1)) t(p)
  join content_packs cp on cp.id = t.p where cp.intimacy_tier = 3`, [C(5)]))[0].n;
assert.equal(await adultTopics(), 0, 'a three-day-old relationship gets no adult topic');
await db.exec(`update public.couples set relationship_start = public.couple_day(id) - 20 where id = '${C(5)}'`);
assert.ok(await adultTopics() > 0, 'the adult rung opens once the relationship is two weeks old');
// 1.2: without the switch the day's topic is an everyday one (closeness topics only for a couple that opened them)
for (const d of days) for (const r of log.freeOff[d].rounds) assert.ok(r.tier === 0 || r.pack === 'romantik', `no closeness topic with the switch off: ${r.pack}`);

// closeness is part of the rhythm for a couple who asked for it, on its evenings, never the whole of it
for (const name of ['premiumBoth', 'freeBoth', 'freeFlirty', 'newCouple']) {
  const s = stats[name];
  // (a topic waits ten days first, so a free plan with three closeness topics cannot fill every evening)
  assert.ok(s.eveningsWithClose >= s.evenings / 2, `${name}: closeness on ${s.eveningsWithClose} of ${s.evenings} closeness evenings`);
  assert.ok(s.closeOnEvenings >= 0.7 * s.closeDays, `${name}: ${s.closeDays - s.closeOnEvenings} of ${s.closeDays} closeness days off its evenings`);
  assert.ok(s.closeDays <= days.length / 2, `${name}: closeness on ${s.closeDays} of ${days.length} days`);
}
assert.ok(stats.premiumBoth.adultDays >= 3, `premium+both adult days: ${stats.premiumBoth.adultDays}`);
assert.ok(stats.freeBoth.adultDays >= 2, `free+both adult days: ${stats.freeBoth.adultDays}`);
// repeats: a topic does not come back two days running while there is another (a topic waits ten days),
// and few warm-up cards are asked twice in a month
for (const [name, s] of Object.entries(stats)) {
  assert.ok(s.sameTopic <= 2, `${name}: same topic on consecutive days ${s.sameTopic}x`);
  assert.ok(s.repeatRate <= 0.12, `${name}: ${(s.repeatRate * 100).toFixed(1)}% of the day's items were asked before`);
}
assert.ok(stats.premiumBoth.intimacyRepeatRate <= 0.12 && stats.newCouple.intimacyRepeatRate <= 0.12);

// ─── the free plan: Today is open (1.2: warm-up, question and journey step, nothing locked) ──
for (const name of ['freeBoth', 'freeFlirty', 'freeOff']) {
  for (const d of days) {
    const acc = (await q(`select public.today_access($1, $2::date) a`, [C(CONFIGS[name].n), d]))[0].a;
    assert.equal(acc.state, 'paid', '1.4: everything is open to everyone');
    assert.deepEqual(acc.locked, [], `${name} ${d}: nothing of Today is locked`);
    assert.deepEqual(acc.free_slots, ['quiz', 'question', 'journey']);
  }
}
// a paying couple has nothing locked
assert.deepEqual((await q(`select public.today_access($1, $2::date) a`, [C(1), days[0]]))[0].a.locked, []);

// ─── idempotence and the repair of a day an older server made ───────────────
const before = (await q(`select count(*)::int n from activities where couple_id = $1 and daily_slot is not null`, [C(1)]))[0].n;
await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), days[5]]);
assert.equal((await q(`select count(*)::int n from activities where couple_id = $1 and daily_slot is not null`, [C(1)]))[0].n, before, 'a second call adds nothing');
// a day whose warm-up is missing (made by an older server, or deleted): it is made again, on the day's topic
const lostDay = days[9];
const lost = log.premiumBoth[lostDay];
await db.query(`delete from activity_items where activity_id in (select id from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = 'quiz')`, [C(1), lostDay]);
await db.query(`delete from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = 'quiz'`, [C(1), lostDay]);
await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), lostDay]);
const remade = (await q(`select a.pack_id, a.game_type_id from activities a where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'quiz'`, [C(1), lostDay]));
assert.equal(remade.length, 1, 'the warm-up is made again');
assert.deepEqual([remade[0].pack_id, remade[0].game_type_id], [lost.topic.pack_id, lost.topic.game_type_id], 'on the day\'s topic and game');

// ─── no closeness rounds left: the days go on within consent ────────────────
// (1.1 made the daily question carry the closeness when no round could; 1.2 dropped "every day carries
// closeness" — the day's question follows the day's topic — so what remains is that such a day is still
// made, from an everyday topic, and nothing past what the couple agreed to reaches it.)
const FB = { a: U(40), b: U(41), c: C(40) };
await db.exec(`
  insert into auth.users (id, email) values ('${FB.a}','fb-a@x.test'),('${FB.b}','fb-b@x.test');
  insert into public.profiles (id, display_name, locale) values ('${FB.a}','A fb','tr'),('${FB.b}','B fb','tr') on conflict (id) do nothing;
  insert into public.couples (id, status, connected_at) values ('${FB.c}', 'active', now() - interval '90 days');
  insert into public.couple_members (couple_id, user_id) values ('${FB.c}','${FB.a}'),('${FB.c}','${FB.b}');
  insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values ('${FB.a}','${FB.c}',true,false),('${FB.b}','${FB.c}',true,false)
    on conflict (user_id) do update set couple_id = excluded.couple_id;
  update public.couples set preview_started_at = now() - interval '30 days', preview_expires_at = now() - interval '20 days' where id = '${FB.c}';`);
assert.equal((await q(`select public.daily_rounds_can_carry_intimacy($1, date '2026-09-01') ok`, [FB.c]))[0].ok, true);
// remove the round questions of every closeness pack (the daily rows stay): the rounds cannot carry it any more
await db.exec(`update public.questions set is_active = false where game_type_id is not null
  and pack_id in (select id from public.content_packs where intimacy_tier > 0)`);
assert.equal((await q(`select public.daily_rounds_can_carry_intimacy($1, date '2026-09-01') ok`, [FB.c]))[0].ok, false);
const fb = [];
for (let i = 0; i < 6; i++) {
  const day = dayOf(40 + i);
  await db.query('select public.ensure_daily_rounds($1, $2::date)', [FB.c, day]);
  const rounds = await q(`select p.intimacy_tier t from activities a join content_packs p on p.id = a.pack_id where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot is not null`, [FB.c, day]);
  assert.equal(rounds.length, 1, `day ${day}: a warm-up round`);
  assert.ok(rounds.every((r) => r.t === 0), 'everyday rounds only');
  await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [FB.c, day]);
  const picked = (await q(`select public.pick_daily_question($1, $2::date) id`, [FB.c, day]))[0].id;
  assert.ok(picked, `day ${day}: a daily question`);
  await db.query(`select public.add_item((select id from activities where couple_id = $1 and kind = 'daily' and day = $2::date), $1, 0, $3, 'match', false)`, [FB.c, day, picked]);
  const row = (await q(`select q.pack_id, p.intimacy_tier t, p.is_premium prem, p.requires_intimate adult from questions q join content_packs p on p.id = q.pack_id where q.id = $1`, [picked]))[0];
  assert.ok(row.t <= 2 && !row.adult, `day ${day}: the question stays within consent (1.2 Neşter IV: an Atcha+ topic is free on Bugün) (${row.pack_id})`);
  fb.push(row.pack_id);
}
console.log('daily questions when the closeness rounds are gone:', fb.join(', '));

console.log('daily today ok');
process.exit(0);
