// 1.1 backend check on PGlite: every day has closeness in it (daily intimacy invariant).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v110/verify_today.mjs
//
// Five simulated couples over 30 days (from Monday 2026-08-31, so a recent relationship date is valid): the quiz round, the game
// round and the daily question are generated exactly as Today does, and for each day
//   * the couple's day holds at least one intimacy-tier activity within its ceiling,
//   * a tier above what the couple agreed to never shows up (adult only with both opt-ins
//     and a relationship older than two weeks, flirty only with the switch on),
//   * the same topic does not carry the closeness two days running, repeats stay low,
//   * the free plan keeps exactly one open experience and reaches the day's closeness often,
//   * no weekday maps to the "prediction" presentation, and none of the daily picks is one.
// Then the fallback: with no round able to carry closeness the daily question does.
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
  // opted in, together for a few days only: capped below the adult rung until day 14
  newCouple: { n: 5, premium: true, a: { flirty: true, intimate: true }, b: { flirty: true, intimate: true }, ceiling: 3,
    relationshipStart: '2026-08-29', capUntil: '2026-09-12' },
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
}

// ─── the content: tiers, the new pack, the flirty daily rows ─────────────────
const tiers = Object.fromEntries((await q(`select id, intimacy_tier t from public.content_packs where intimacy_tier > 0`)).map((r) => [r.id, r.t]));
assert.deepEqual(tiers, { romantik: 1, dokunus: 1, flortoz: 2, yakinlik: 3, arzu: 3, cesur_gece: 3 });
const dokunus = (await q(`select tone, is_premium, requires_intimate, locales, art from public.content_packs where id = 'dokunus'`))[0];
assert.deepEqual(dokunus, { tone: 'light', is_premium: false, requires_intimate: false, locales: ['tr'], art: 'flower' },
  'the closeness pack needs no consent and no Atcha+');
const perGame = Object.fromEntries((await q(`select coalesce(game_type_id, 'daily') g, count(*)::int n from public.questions
  where pack_id = 'dokunus' and is_active group by 1`)).map((r) => [r.g, r.n]));
for (const g of ['kac_kalp', 'sirala', 'this_or_that', 'red_green', 'who_more', 'predict', 'what_would_you_do']) {
  assert.ok(perGame[g] >= 6, `dokunus/${g}: ${perGame[g]}`);
}
assert.ok(perGame.hizli_tur >= 10 && perGame.daily >= 6, JSON.stringify(perGame));
assert.ok((await q(`select count(*)::int n from public.questions where pack_id = 'flortoz' and game_type_id is null and is_active`))[0].n >= 6,
  'the flirty pack has daily questions');
assert.equal((await q(`select count(*)::int n from public.questions where pack_id = 'dokunus' and (prompt::text ~* 'tahmin' or tone <> 'light' or risk <> 'R0')`))[0].n, 0);
// the ladder is enforced by the schema, not by good intentions
await assert.rejects(db.query(`insert into public.content_packs (id, title, description, tone, is_premium, sort_order, requires_intimate, intimacy_tier)
  values ('t_bad3', '{"tr":"x"}', '{"tr":"x"}', 'flirty', false, 999, false, 3)`), /content_packs_intimacy_tier_check/, 'tier 3 needs the opt-in flag');
await assert.rejects(db.query(`insert into public.content_packs (id, title, description, tone, is_premium, sort_order, requires_intimate, intimacy_tier)
  values ('t_bad2', '{"tr":"x"}', '{"tr":"x"}', 'light', false, 999, false, 2)`), /content_packs_intimacy_tier_check/, 'tier 2 is a flirty pack');

// ─── Thursday and the prediction presentation ────────────────────────────────
const kinds = (await q(`select extract(isodow from d)::int dow, public.daily_presentation_for(d::date)::text k
  from generate_series(date '2026-08-31', date '2026-09-06', interval '1 day') d order by 1`)).map((r) => r.k);
assert.deepEqual(kinds, ['check_in', 'question', 'would_you_rather', 'question', 'tiny_challenge', 'memory_prompt', 'conversation']);
assert.equal((await q(`select count(*)::int n from public.questions where presentation = 'prediction'`))[0].n, 0,
  'the 30 prediction-kind items are plain questions now');
assert.ok((await q(`select count(*)::int n from public.questions where game_type_id is null and is_active and presentation = 'question'`))[0].n >= 200);
assert.ok(!(await q(`select prompt ->> 'tr' p from public.questions where id in ('d_225','d_243')`)).some((r) => /tahmin/i.test(r.p)),
  'the two daily rows that framed a guess are rewritten');

// ─── simulate the days ───────────────────────────────────────────────────────
const log = {}; // name -> day -> { rounds: [{slot, pack, game, tier, items}], question: {pack, tier, kind} }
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
        (select count(*)::int from activity_items i where i.activity_id = a.id) items,
        (select array_agg(i.question_id order by i.position) from activity_items i where i.activity_id = a.id) qs
      from activities a join content_packs p on p.id = a.pack_id
      where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot is not null order by a.daily_slot`, [id, day]);
    const question = (await q(`select i.question_id qid, i.pack_id pack, p.intimacy_tier tier, p.is_premium prem, p.requires_intimate adult, i.presentation::text kind
      from activities a join activity_items i on i.activity_id = a.id join content_packs p on p.id = i.pack_id
      where a.couple_id = $1 and a.kind = 'daily' and a.day = $2::date`, [id, day]))[0];
    log[name][day] = { rounds, question };
  }
}

const adultOk = (c, day) => c.a.intimate && c.b.intimate && c.a.flirty && c.b.flirty && (!c.capUntil || day >= c.capUntil);
const stats = {};
for (const [name, c] of Object.entries(CONFIGS)) {
  let intimacyDays = 0, adultDays = 0, adultItems = 0, sameTopic = 0, sameRung = 0, prev = null, prevTier = null;
  const ceilingOf = (day) => (c.capUntil && day < c.capUntil ? 2 : c.ceiling);
  const seen = new Map();
  let items = 0, intimacyItems = 0, intimacyRepeats = 0, repeats = 0;
  for (const day of days) {
    const { rounds, question } = log[name][day];
    assert.equal(rounds.length, 2, `${name} ${day}: a quiz and a game round`);
    for (const r of rounds) {
      assert.ok(r.items >= 5, `${name} ${day} ${r.slot}: ${r.items} items`);
      if (!c.premium) assert.ok(!r.prem, `${name} ${day}: Atcha+ pack ${r.pack} on the free plan`);
      // consent: nothing above what both agreed to
      assert.ok(r.tier <= ceilingOf(day), `${name} ${day}: ${r.pack} (tier ${r.tier}) above the ceiling ${ceilingOf(day)}`);
      if (r.adult || r.tier === 3) assert.ok(adultOk(c, day), `${name} ${day}: adult pack ${r.pack} without consent`);
      if (r.tier === 2) assert.ok(c.a.flirty && c.b.flirty, `${name} ${day}: flirty pack with the switch off`);
      for (const qid of r.qs) {
        const n = seen.get(qid) ?? 0;
        if (n > 0) { repeats++; if (r.tier > 0) intimacyRepeats++; }
        seen.set(qid, n + 1);
        items++;
        if (r.tier > 0) intimacyItems++;
      }
    }
    const inRange = rounds.filter((r) => r.tier >= 1 && r.tier <= ceilingOf(day));
    assert.ok(inRange.length >= 1, `${name} ${day}: no intimacy round (${rounds.map((r) => r.pack)})`);
    intimacyDays++;
    assert.equal(rounds.filter((r) => r.tier > 0).length, 1, `${name} ${day}: exactly one round carries it (${rounds.map((r) => r.pack)})`);
    const mine = inRange[0];
    if (mine.tier === 3) { adultDays++; adultItems += mine.items; }
    if (prev !== null && prev === mine.pack) sameTopic++;
    if (prevTier !== null && prevTier === mine.tier) sameRung++;
    prev = mine.pack; prevTier = mine.tier;
    // the daily question never goes past what was agreed either
    if (question) {
      assert.ok(question.tier <= ceilingOf(day), `${name} ${day}: question ${question.qid} above the ceiling`);
      if (!c.premium) assert.ok(!question.prem, `${name} ${day}: Atcha+ question on the free plan`);
      if (question.adult || question.tier === 3) assert.ok(adultOk(c, day), `${name} ${day}: adult question without consent`);
      assert.notEqual(question.kind, 'prediction', `${name} ${day}: prediction presentation`);
    }
  }
  assert.equal(intimacyDays, DAYS);
  stats[name] = { adultDays, sameTopic, sameRung, repeatRate: +(repeats / items).toFixed(3), intimacyRepeatRate: +(intimacyRepeats / intimacyItems).toFixed(3),
    packs: Object.fromEntries(days.map((d) => log[name][d].rounds.find((r) => r.tier > 0).pack).reduce((m, p) => m.set(p, (m.get(p) ?? 0) + 1), new Map())) };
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
assert.ok(days.some((d) => d >= CONFIGS.newCouple.capUntil && log.newCouple[d].rounds.some((r) => r.tier === 3)),
  'the adult rung opens once the relationship is two weeks old');
for (const d of days) for (const r of log.freeOff[d].rounds) assert.ok(r.tier < 2, `no flirty pack with the switch off: ${r.pack}`);

// adult content is part of the rhythm for a couple who asked for it, never the whole of it
assert.ok(stats.premiumBoth.adultDays >= 10 && stats.premiumBoth.adultDays <= 24, `premium+both adult days: ${stats.premiumBoth.adultDays}`);
assert.ok(stats.freeBoth.adultDays >= 4, `free+both adult days: ${stats.freeBoth.adultDays}`);
// repeats: an intimacy topic does not come back two days running while there is another, and the
// pool is wide enough that few questions are asked twice in a month
for (const name of ['premiumBoth', 'freeBoth', 'freeFlirty', 'newCouple']) {
  assert.ok(stats[name].sameTopic <= 2, `${name}: same topic on consecutive days ${stats[name].sameTopic}x`);
}
assert.ok(stats.freeOff.sameTopic <= 4, `freeOff: ${stats.freeOff.sameTopic}`);
for (const [name, s] of Object.entries(stats)) {
  assert.ok(s.repeatRate <= 0.12, `${name}: ${(s.repeatRate * 100).toFixed(1)}% of the day's items were asked before`);
}
assert.ok(stats.premiumBoth.intimacyRepeatRate <= 0.12 && stats.newCouple.intimacyRepeatRate <= 0.12);

// ─── the free plan: one open experience, and it is the closeness round ───────
let freeIntimacy = {};
for (const name of ['freeBoth', 'freeFlirty', 'freeOff']) {
  freeIntimacy[name] = 0;
  for (const d of days) {
    const acc = (await q(`select public.today_access($1, $2::date) a`, [C(CONFIGS[name].n), d]))[0].a;
    assert.equal(acc.state, 'free');
    assert.equal(acc.locked.length, 2, `${name} ${d}: one open experience`);
    assert.ok(!acc.locked.includes(acc.free_slot));
    const carrier = log[name][d].rounds.find((r) => r.tier > 0).slot;
    const other = log[name][d].rounds.find((r) => r.tier === 0).slot;
    assert.equal(acc.free_slot, carrier, `${name} ${d}: the open round carries the closeness`);
    assert.ok(acc.locked.includes(other) && acc.locked.includes('question'), 'the everyday round and the question stay closed');
    freeIntimacy[name]++;
  }
}
console.log('free plan, days the open round is the closeness round:', JSON.stringify(freeIntimacy));
// a paying couple has nothing locked
assert.deepEqual((await q(`select public.today_access($1, $2::date) a`, [C(1), days[0]]))[0].a.locked, []);

// ─── idempotence and the repair of a day an older server made ───────────────
const before = (await q(`select count(*)::int n from activities where couple_id = $1 and daily_slot is not null`, [C(1)]))[0].n;
await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), days[5]]);
assert.equal((await q(`select count(*)::int n from activities where couple_id = $1 and daily_slot is not null`, [C(1)]))[0].n, before, 'a second call adds nothing');
// a day where the intimacy round is missing (made by an older server, or deleted): the missing round carries it
const lostDay = days[9];
const carrier = log.premiumBoth[lostDay].rounds.find((r) => r.tier > 0).slot;
await db.query(`delete from activity_items where activity_id in (select id from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = $3)`, [C(1), lostDay, carrier]);
await db.query(`delete from activities where couple_id = $1 and daily_pick_day = $2::date and daily_slot = $3`, [C(1), lostDay, carrier]);
await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(1), lostDay]);
assert.ok((await q(`select p.intimacy_tier t from activities a join content_packs p on p.id = a.pack_id where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot is not null order by p.intimacy_tier desc limit 1`, [C(1), lostDay]))[0].t >= 1,
  'a re-created day still has closeness');

// ─── the fallback: no round can carry closeness, so the daily question does ──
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
  assert.ok(rounds.every((r) => r.t === 0), 'everyday rounds only');
  await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [FB.c, day]);
  const picked = (await q(`select public.pick_daily_question($1, $2::date) id`, [FB.c, day]))[0].id;
  await db.query(`select public.add_item((select id from activities where couple_id = $1 and kind = 'daily' and day = $2::date), $1, 0, $3, 'match', false)`, [FB.c, day, picked]);
  const row = (await q(`select q.pack_id, p.intimacy_tier t from questions q join content_packs p on p.id = q.pack_id where q.id = $1`, [picked]))[0];
  assert.ok(row.t >= 1 && row.t <= 2, `day ${day}: the question carries closeness (${row.pack_id})`);
  fb.push(row.pack_id);
}
console.log('daily question as the carrier when the rounds cannot:', fb.join(', '));

console.log('daily intimacy ok');
process.exit(0);
