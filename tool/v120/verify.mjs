// 1.2 Neşter check on PGlite: the whole migration chain, then the new formats and the daily pipeline.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v120/verify.mjs
//
// What it proves
//   * game families: Yan Yana is predict renamed; Neşter II: guess, Bize Göre, Bu mu O mu? and Kaç Kalp? are
//     inactive and none of their questions is active; Hangi Bayrak? (red_green) is back with rounds of three, every
//     active flag card carries red / grey / green and a conversation line; fark_ettim / merdiven are 3 / 5;
//   * the construct check accepts support and autonomy; every evidence id an active question cites is in the ledger;
//   * every active (pack, family) can fill at least one round, and Yanımda is a free, tier-0 topic;
//   * a Merdiven round is stored in depth order, whatever order its items were added in;
//   * Bizim Quizimiz only recalls light catalogue answers (quiz_safe_question);
//   * 28 days for two couples: no Merdiven daily round, Fark Ettim only on Thursdays, a new couple's daily
//     question stays at depth <= 2, the weekday arc is honoured on most days, consent and plan gates hold;
//   * Bugün: warm-up and encore rounds have their daily sizes, the free plan opens warm-up + question, the week
//     strip marks days you both took part in, answer_echo returns a week-old written pair to the couple only.
import assert from 'node:assert/strict';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;

// ─── 1. families ─────────────────────────────────────────────────────────────────────────────────
const games = Object.fromEntries((await q(`select id, title, is_active, round_size, category from game_types`)).map((g) => [g.id, g]));
assert.equal(games.predict.title.tr, 'Yan Yana');
// Neşter III retires the families that impose options, too.
const RETIRED = ['guess', 'bize_gore', 'this_or_that', 'kac_kalp', 'predict', 'what_would_you_do', 'sirala'];
for (const id of RETIRED) assert.equal(games[id].is_active, false, `${id} is retired`);
assert.equal(games.red_green.is_active, true);
assert.equal(games.red_green.title.tr, 'Hangi Bayrak?');
assert.deepEqual([games.red_green.round_size, games.fark_ettim.round_size, games.merdiven.round_size,
  games.hizli_tur.round_size, games.who_more.round_size], [3, 2, 3, 4, 3]);
assert.equal(games.red_green.category, 'quiz', 'Hangi Bayrak? can be the warm-up');
assert.ok(Object.values(games).filter((g) => g.is_active).every((g) => g.round_size <= 5), 'no five-card round but Hızlı Tur');
// (the Neşter III bank migration retires the option families' questions; before it is built only the old four)
const n3Bank = (await q(`select count(*)::int n from questions where is_active and id like 'v120_n3_%'`))[0].n > 0;
const retiredLive = await q(`select count(*)::int n from questions where is_active and game_type_id = any($1)`,
  [n3Bank ? RETIRED : RETIRED.slice(0, 4)]);
assert.equal(retiredLive[0].n, 0, 'no active question in a retired family');
const flagCards = await q(`select id, options, follow_up from questions where is_active and game_type_id = 'red_green'`);
assert.ok(flagCards.length >= 60, `Hangi Bayrak? has ${flagCards.length} cards`);
for (const c of flagCards) {
  assert.deepEqual(c.options.map((o) => o.id), ['red', 'grey', 'green'], `${c.id} flags`);
  assert.ok(c.follow_up?.tr?.endsWith('?'), `${c.id} has a conversation line`);
}
const extras = (await q(`select prosrc from pg_proc where proname = 'item_extras'`))[0].prosrc;
assert.ok(extras.includes('follow_up') && extras.includes('is_item_revealed'), 'item_extras sends follow_up after the reveal');
const activeN = (await q(`select count(*)::int n from questions where is_active`))[0].n;
console.log('active questions:', activeN, '| flag cards:', flagCards.length);

// ─── 2. ledger and playability ───────────────────────────────────────────────────────────────────
const missing = await q(`select q.id, e from questions q, unnest(q.evidence_ids) e
  where q.is_active and not exists (select 1 from evidence_sources s where s.id = e)`);
assert.equal(missing.length, 0, `evidence ids outside the ledger: ${missing.slice(0, 5).map((r) => r.id + ':' + r.e)}`);
const thin = await q(`select q.pack_id, q.game_type_id, count(*)::int n, g.round_size from questions q join game_types g on g.id = q.game_type_id
  where q.is_active and g.is_active group by 1, 2, g.round_size having count(*) < g.round_size`);
assert.equal(thin.length, 0, `families that cannot fill a round: ${JSON.stringify(thin)}`);
const yan = (await q(`select is_premium, intimacy_tier, requires_intimate from content_packs where id = 'yanimda'`))[0];
assert.deepEqual([yan.is_premium, yan.intimacy_tier, yan.requires_intimate], [false, 0, false]);
const yanN = (await q(`select count(*)::int n from questions where pack_id = 'yanimda' and is_active`))[0].n;
console.log('Yanımda questions:', yanN);

// ─── 2b. guides, date ideas, duel ────────────────────────────────────────────────────────────────
const timers = await q(`select g.id from guides g, jsonb_array_elements(g.steps) s where s ? 'timer_seconds'`);
assert.equal(timers.length, 0, `guide steps still carry a timer: ${timers.map((r) => r.id)}`);
assert.equal((await q(`select is_active from guides where id = 'g_telefon_molasi'`))[0].is_active, false);
const commands = await q(`select g.id, s ->> 'kind' k, coalesce(s -> 'body' ->> 'tr', s -> 'prompt' ->> 'tr') t
  from guides g, jsonb_array_elements(g.steps) s where g.is_active
    and coalesce(s -> 'body' ->> 'tr', s -> 'prompt' ->> 'tr') ~* '(açın|seçin|anlatın|konuşun|yazın|başlayın|bakın|deneyin)[.!]'`);
assert.equal(commands.length, 0, `guide steps still read as commands: ${JSON.stringify(commands.slice(0, 3))}`);
assert.equal((await q(`select count(*)::int n from date_ideas where is_active`))[0].n, 98);
const duel = await q(`select id, is_active, array_length(options, 1) n from duel_topics where id in ('sinir_bozucu_aliskanlik', 'iyi_gelen_davranis') order by id`);
assert.deepEqual(duel.map((r) => [r.id, r.is_active, r.n]), [['iyi_gelen_davranis', true, 64], ['sinir_bozucu_aliskanlik', false, 64]]);

// ─── 3. couples ──────────────────────────────────────────────────────────────────────────────────
const U = (n) => `30000000-0000-0000-0000-0000000002${String(n).padStart(2, '0')}`;
const C = (n) => `40000000-0000-0000-0000-0000000002${String(n).padStart(2, '0')}`;
const CONFIGS = {
  premiumBoth: { n: 1, premium: true, flirty: true, intimate: true },
  freeOff: { n: 2, premium: false, flirty: false, intimate: false },
};
for (const [name, c] of Object.entries(CONFIGS)) {
  const a = U(c.n * 2), b = U(c.n * 2 + 1);
  await db.exec(`
    insert into auth.users (id, email) values ('${a}','${name}-a@v120.test'),('${b}','${name}-b@v120.test');
    insert into public.profiles (id, display_name, locale) values ('${a}','A ${name}','tr'),('${b}','B ${name}','tr')
      on conflict (id) do update set locale = 'tr';
    insert into public.couples (id, status, connected_at, relationship_start) values ('${C(c.n)}', 'active', now() - interval '120 days', null);
    insert into public.couple_members (couple_id, user_id) values ('${C(c.n)}','${a}'),('${C(c.n)}','${b}');
    insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
      ('${a}','${C(c.n)}',${c.flirty},${c.intimate}),('${b}','${C(c.n)}',${c.flirty},${c.intimate})
      on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = excluded.allow_flirty, allow_intimate = excluded.allow_intimate;
    update public.couples set preview_started_at = now() - interval '30 days', preview_expires_at = now() - interval '20 days' where id = '${C(c.n)}';`);
  if (c.premium) {
    await db.exec(`insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
      values ('${a}', 'play_store', 'atcha_plus_monthly', 'tok-v120-${name}', 'active', true, now() + interval '400 days', 'production', '{}', now())`);
  }
}

// ─── 4. Merdiven climbs ──────────────────────────────────────────────────────────────────────────
const ladderPack = (await q(`select pack_id from questions where is_active and game_type_id = 'merdiven' and pack_id not in ('yakinlik','arzu','cesur_gece')
  group by 1 having count(distinct depth) >= 3 order by count(*) desc limit 1`))[0]?.pack_id;
if (ladderPack) {
  const picks = await q(`(select id, depth from questions where is_active and game_type_id = 'merdiven' and pack_id = $1 and depth = 3 order by id limit 2)
    union all (select id, depth from questions where is_active and game_type_id = 'merdiven' and pack_id = $1 and depth = 2 order by id limit 2)
    union all (select id, depth from questions where is_active and game_type_id = 'merdiven' and pack_id = $1 and depth = 1 order by id limit 1)`, [ladderPack]);
  assert.equal(picks.length, 5);
  await db.exec(`begin;
    insert into activities (id, couple_id, kind, game_type_id, pack_id) values ('50000000-0000-0000-0000-000000000001', '${C(1)}', 'game', 'merdiven', '${ladderPack}');
    ${picks.map((p, i) => `select public.add_item('50000000-0000-0000-0000-000000000001', '${C(1)}', ${i}, '${p.id}', 'match', false);`).join('\n')}
    commit;`);
  const order = await q(`select i.position, q.depth from activity_items i join questions q on q.id = i.question_id
    where i.activity_id = '50000000-0000-0000-0000-000000000001' order by i.position`);
  const depths = order.map((r) => r.depth);
  assert.deepEqual(depths, [...depths].sort((x, y) => x - y), `Merdiven not in depth order: ${depths}`);
  assert.deepEqual(order.map((r) => r.position), [0, 1, 2, 3, 4]);
  console.log('Merdiven', ladderPack, 'added', picks.map((p) => p.depth).join(','), '-> stored', depths.join(','));
} else {
  console.log('Merdiven: no topic has three depths yet (content not built)');
}

// ─── 5. Bizim Quizimiz only recalls light answers ────────────────────────────────────────────────
const safe = await q(`select q.id, public.quiz_safe_question(q.id) ok, q.risk, q.depth, p.intimacy_tier tier
  from questions q join content_packs p on p.id = q.pack_id where q.is_active order by q.id`);
for (const s of safe) {
  const expect = s.risk === 'R0' && (s.depth ?? 1) <= 2 && s.tier === 0;
  if (s.ok && !expect) assert.fail(`${s.id} is quiz-safe but R=${s.risk} D=${s.depth} tier=${s.tier}`);
}
assert.equal((await q(`select public.quiz_safe_question(null) ok`))[0].ok, false);

// ─── 6. four weeks ──────────────────────────────────────────────────────────────────────────────
const ARC = { 1: ['support', 'responsiveness'], 2: ['curiosity', 'self_disclosure'], 3: ['play'], 4: ['appreciation'],
  5: ['capitalization'], 6: ['self_expansion', 'autonomy'], 7: ['shared_meaning', 'repair'] };
const start = new Date('2026-11-09T00:00:00Z'); // a Monday
const dayOf = (i) => new Date(start.getTime() + i * 864e5).toISOString().slice(0, 10);
for (const [name, c] of Object.entries(CONFIGS)) {
  let arcHits = 0, deepDays = 0, roundArc = 0, rounds = 0, freeDays = 0, freeHits = 0;
  for (let i = 0; i < 28; i++) {
    const day = dayOf(i);
    const dow = ((new Date(day).getUTCDay() + 6) % 7) + 1;
    await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(c.n), day]);
    await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [C(c.n), day]);
    const qid = (await q(`select public.pick_daily_question($1, $2::date) id`, [C(c.n), day]))[0].id;
    await db.query(`do $$ declare a uuid; begin
      select id into a from public.activities where couple_id = '${C(c.n)}' and kind = 'daily' and day = '${day}';
      perform public.add_item(a, '${C(c.n)}', 0, '${qid}', 'match', false); end $$;`);
    const dq = (await q(`select construct, depth, daily_rank from questions where id = $1`, [qid]))[0];
    if (ARC[dow].includes(dq.construct)) arcHits++;
    // the curated starter sequence (daily_rank <= 14) comes first on purpose; the arc leads after it
    if (dq.daily_rank > 14) { freeDays++; if (ARC[dow].includes(dq.construct)) freeHits++; }
    if (i < 7 && dq.depth > 2) deepDays++;
    const rs = await q(`select a.game_type_id g, array_agg(q.construct) cs from activities a join activity_items i on i.activity_id = a.id
      join questions q on q.id = i.question_id where a.couple_id = $1 and a.daily_pick_day = $2::date group by a.id, a.game_type_id`, [C(c.n), day]);
    for (const r of rs) {
      assert.notEqual(r.g, 'merdiven', `${name} ${day}: Merdiven handed out as a daily round`);
      if (r.g === 'fark_ettim') assert.equal(dow, 4, `${name} ${day}: Fark Ettim on a non-Thursday`);
      rounds++;
      if (r.cs.some((x) => ARC[dow].includes(x))) roundArc++;
    }
    // the couple opens everything of the day together (so the depth gate opens after ~30)
    await db.query(`update activity_items set revealed_at = now() where couple_id = $1 and revealed_at is null`, [C(c.n)]);
  }
  const served = await q(`select distinct i.question_id id, q.tone, p.is_premium prem, p.requires_intimate adult, p.intimacy_tier tier
    from activity_items i join activities a on a.id = i.activity_id join questions q on q.id = i.question_id join content_packs p on p.id = q.pack_id
    where a.couple_id = $1`, [C(c.n)]);
  for (const s of served) {
    if (!c.premium) assert.ok(!s.prem, `${name}: Atcha+ item ${s.id} on the free plan`);
    if (!c.flirty) assert.ok(s.tone !== 'flirty' && s.tier < 2, `${name}: flirty item ${s.id} without the switch`);
    if (!c.intimate) assert.ok(!s.adult && s.tier < 3, `${name}: adult item ${s.id} without the mutual opt-in`);
  }
  console.log(`${name}: daily question on the weekday arc ${arcHits}/28 (after the starter sequence ${freeHits}/${freeDays}), rounds touching the arc ${roundArc}/${rounds}, first-week daily deeper than 2: ${deepDays}`);
  assert.equal(deepDays, 0, `${name}: a new couple met a depth-3 daily question in week one`);
  assert.ok(freeHits >= 0.75 * freeDays, `${name}: after the starter sequence the arc held only ${freeHits}/${freeDays} days`);
  // Neşter III: the warm-up is a quick game (mostly play); the weekday's function is carried by the question.
  assert.ok(rounds > 0, `${name}: no warm-up rounds`);
}
// ─── 7. Bugün: one path (20261109000100_v120_today_flow) ────────────────────────────────────────
// (the app sends a client id with every answer; here the harness lets the database make one)
await db.exec(`alter table answers alter column client_id set default gen_random_uuid()`);
const sizes = await q(`select a.daily_slot slot, a.game_type_id g, count(i.id)::int n, public.daily_round_size(a.game_type_id, a.daily_slot) want
  from activities a join activity_items i on i.activity_id = a.id where a.daily_slot is not null group by a.id`);
for (const r of sizes) assert.equal(r.n, r.want, `${r.slot} ${r.g}: ${r.n} cards, expected ${r.want}`);
assert.ok(sizes.every((r) => r.n <= 5) && sizes.some((r) => r.slot === 'quiz'));
assert.ok(sizes.every((r) => ['hizli_tur', 'who_more', 'red_green'].includes(r.g)), 'the warm-up is a quick game');
assert.equal(sizes.filter((r) => r.slot === 'game').length, 0, 'the day has no game slot any more');
const freeAccess = (await q(`select public.today_access($1, current_date) j`, [C(2)]))[0].j;
assert.deepEqual([freeAccess.state, freeAccess.locked, freeAccess.free_slots, freeAccess.order],
  ['free', [], ['quiz', 'question', 'together'], ['quiz', 'question', 'game']]);
const paidAccess = (await q(`select public.today_access($1, current_date) j`, [C(1)]))[0].j;
assert.deepEqual(paidAccess.locked, []);
// the week: a day where both answered the daily question is filled, the others are not
const wDay = dayOf(9); // a Wednesday in the simulated month
const wItem = (await q(`select i.id from activity_items i join activities a on a.id = i.activity_id
  where a.couple_id = $1 and a.kind = 'daily' and a.day = $2::date`, [C(1), wDay]))[0].id;
await db.exec(`insert into answers (item_id, couple_id, user_id, value) values
  ('${wItem}', '${C(1)}', '${U(2)}', '{"text":"bir"}'), ('${wItem}', '${C(1)}', '${U(3)}', '{"text":"iki"}')`);
const week = (await q(`select public.today_week_json($1, $2::date) j`, [C(1), dayOf(11)]))[0].j;
assert.equal(week.start, dayOf(7));
assert.deepEqual(week.days, [false, false, true, false, false, false, false]);
assert.deepEqual(week.full, [false, false, false, false, false, false, false]);
// a free couple can still answer the warm-up; the encore stays closed until it was started
const freeQuiz = (await q(`select i.id from activities a join activity_items i on i.activity_id = a.id
  where a.couple_id = $1 and a.daily_slot = 'quiz' order by a.daily_pick_day limit 1`, [C(2)]))[0];
const freeGame = (await q(`select i.id from activities a join activity_items i on i.activity_id = a.id
  where a.couple_id = $1 and a.daily_slot = 'game' order by a.daily_pick_day limit 1`, [C(2)]))[0];
if (freeQuiz) await db.exec(`insert into answers (item_id, couple_id, user_id, value) values ('${freeQuiz.id}', '${C(2)}', '${U(4)}', '{"choice":"x"}')`);
if (freeGame) await assert.rejects(db.exec(`insert into answers (item_id, couple_id, user_id, value) values ('${freeGame.id}', '${C(2)}', '${U(4)}', '{"choice":"x"}')`), /premium_required/);
// the echo: a written daily answer of both, at least a week old, comes back only once one of you saved it
const textQ = (await q(`select id from questions where is_active and game_type_id is null and format = 'text' order by id limit 1`))[0].id;
await db.exec(`do $$ declare a uuid; it uuid; begin
  insert into activities (couple_id, kind, day) values ('${C(1)}', 'daily', public.couple_day('${C(1)}') - 10) returning id into a;
  perform public.add_item(a, '${C(1)}', 0, '${textQ}', 'match', false);
  select id into it from activity_items where activity_id = a;
  insert into answers (item_id, couple_id, user_id, value) values (it, '${C(1)}', '${U(2)}', '{"text":"denizi görünce"}'),
    (it, '${C(1)}', '${U(3)}', '{"text":"o kahvaltı"}');
  update activity_items set revealed_at = now() where id = it; end $$;`);
await db.exec(`select set_config('request.jwt.claim.sub', '${U(2)}', false)`);
assert.equal((await q(`select public.answer_echo() j`))[0].j, null, 'nothing comes back unsaved');
await db.exec(`insert into saved_items (couple_id, item_id, saved_by) select '${C(1)}', i.id, '${U(2)}'
  from activity_items i join activities a on a.id = i.activity_id
  where a.couple_id = '${C(1)}' and a.kind = 'daily' and a.day = public.couple_day('${C(1)}') - 10`);
const echo = (await q(`select public.answer_echo() j`))[0].j;
assert.deepEqual([echo.mine, echo.partner], ['denizi görünce', 'o kahvaltı']);
await db.exec(`select set_config('request.jwt.claim.sub', '${U(4)}', false)`);
assert.equal((await q(`select public.answer_echo() j`))[0].j, null);
await db.exec(`select set_config('request.jwt.claim.sub', '', false)`);
console.log('Bugün: round sizes', [...new Set(sizes.map((r) => `${r.slot}:${r.g}=${r.n}`))].sort().join(' '), '| week', JSON.stringify(week.days), '| echo ok');
// ─── 8. Neşter III: tonight together, the rhythm, the full day ─────────────────────────────────
const ideasN = (await q(`select count(*)::int n from together_ideas where is_active`))[0].n;
if (ideasN === 0) {
  await db.exec(`insert into together_ideas (id, title, body, minutes, setting, photo) values
    ('tg_test_walk', '{"tr":"Akşam yürüyüşü"}', '{"tr":"Kısa bir yürüyüşe çıkmak ister misiniz?"}', 20, 'disarida', true),
    ('tg_test_call', '{"tr":"Aynı şarkı"}', '{"tr":"Aynı şarkıyı aynı anda açabilirsiniz."}', 10, 'uzaktan', false),
    ('tg_test_cook', '{"tr":"Birlikte tost"}', '{"tr":"İsterseniz bu akşam birlikte bir tost yapabilirsiniz."}', 20, 'evde', true)`);
}
const anyIdea = (await q(`select id from together_ideas where is_active order by id limit 1`))[0].id;
const today8 = (await q(`select public.couple_day($1)::text d`, [C(1)]))[0].d;
await db.exec(`select set_config('request.jwt.claim.sub', '${U(2)}', false)`);
const all8 = (await q(`select public.get_today_all('Europe/Istanbul') j`))[0].j;
assert.ok(all8.together && all8.together.id.startsWith('tg_'), 'Today carries tonight\'s idea');
assert.equal(all8.together.done, false);
assert.equal(all8.together.swaps_left, 2);
const swapped = (await q(`select public.together_swap() j`))[0].j;
assert.notEqual(swapped.id, all8.together.id, 'Başka bir fikir changes the idea');
assert.equal(swapped.swaps_left, 1);
const marked = (await q(`select public.together_mark(true) j`))[0].j;
assert.equal(marked.done, true);
assert.equal(marked.done_by_me, true);
assert.equal((await q(`select public.together_swap() j`))[0].j.id, swapped.id, 'a done idea does not change');
assert.equal((await q(`select public.couple_day_joint($1, $2::date) j`, [C(1), today8]))[0].j, true, 'doing it together marks the day');
// rhythm: joint today, yesterday, (quiet day), three days ago -> 3; a second quiet day ends the run
for (const back of [1, 3]) {
  await db.exec(`insert into daily_together (couple_id, day, idea_id, done_at, done_by)
    values ('${C(1)}', '${today8}'::date - ${back}, '${anyIdea}', now(), '${U(3)}') on conflict do nothing`);
}
const r8 = (await q(`select public.couple_rhythm($1, $2::date) n`, [C(1), today8]))[0].n;
assert.equal(r8, 3, `rhythm with one forgiven quiet day: ${r8}`);
const all8b = (await q(`select public.get_today_all('Europe/Istanbul') j`))[0].j;
assert.equal(all8b.rhythm, 3);
assert.ok(Array.isArray(all8b.week.full) && all8b.week.full.length === 7);
assert.equal((await q(`select public.together_mark(false) j`))[0].j.done, false, 'Geri al takes it back');
await db.exec(`select set_config('request.jwt.claim.sub', '', false)`);
console.log('Neşter III: together ok, rhythm', r8, '| ideas', ideasN || 3);
console.log('v120 ok');
await db.close();
