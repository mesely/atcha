// 1.1 content wave check on PGlite: the three v112 content migrations replayed on top of the whole chain.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v112/verify_content.mjs
//
// What it proves
//   * the migrations add exactly the rows tool/v112/content/*.txt describes, additively (SQL is insert ... on conflict
//     do nothing only: no pack, game, function, policy or existing row is touched);
//   * every row is valid for its game family and format (option counts, hearts labels, check-in labels, rank 4-5 ...),
//     Turkish only, short, complete metadata, evidence ids from the ledger;
//   * no repeats: no v112 prompt equals (or nearly equals) another active question in any game, nor another v112 row;
//   * intimacy items sit in the right tier: flirty tone only in tier 2 and 3 packs, sexual communication only there,
//     adult-tier rows only in packs that need the mutual opt-in;
//   * the packs, the game families and the free/Atcha+ split are exactly what they were;
//   * every (pack, game) the wave touched can fill a round, and the thin bond-building topics reached 60+ items;
//   * a 45-day simulation for four couples (premium both opted in, free both opted in, free flirty only, free all off)
//     never serves a pack above the plan or the consent level, and the new daily rows do get picked.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
// The 1.2 Neşter (20261108000200) retires some v112 rows on purpose: this check replays the chain up to the v112 wave.
process.env.ATCHA_MAX_MIGRATION ??= '20261029001200';
const { db, repo } = await import('../v108/pg.mjs');

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const norm = (t) => t.toLowerCase().replace(/[^\p{L}\p{N}\s]/gu, ' ').replace(/\s+/g, ' ').trim();
const STOP = new Set(['bir', 'bu', 'mi', 'mı', 'mu', 'mü', 've', 'da', 'de', 'ne', 'en', 'çok', 'daha', 'ile', 'için', 'gibi', 'her',
  'o', 'ben', 'sen', 'biz', 'sana', 'bana', 'beni', 'seni', 'bize', 'hangisi', 'hangimiz']);
const stems = (t) => new Set(norm(t).split(' ').filter((w) => !STOP.has(w) && w.length > 2).map((w) => w.slice(0, 5)));
const jaccard = (a, b) => { let i = 0; for (const x of a) if (b.has(x)) i++; return i / (a.size + b.size - i || 1); };

// ─── 1. the migrations are additive inserts, and the source count matches ────────────────────────
const dir = path.join(repo, 'supabase/migrations');
const migs = fs.readdirSync(dir).filter((f) => /^202610290010|^202610290011|^202610290012/.test(f) && f.includes('v112_content'));
assert.deepEqual(migs.sort(), ['20261029001000_v112_content_bond.sql', '20261029001100_v112_content_life.sql', '20261029001200_v112_content_closeness.sql'].sort());
for (const f of migs) {
  const sql = fs.readFileSync(path.join(dir, f), 'utf8').replace(/\$j\$.*?\$j\$/gs, '$j$$j$').replace(/^--.*$/gm, '');
  const stmts = sql.split(';').map((s) => s.trim()).filter(Boolean);
  assert.equal(stmts[0], 'begin');
  assert.equal(stmts.at(-1), 'commit');
  const mid = stmts.slice(1, -1);
  assert.equal(mid.length, 1, `${f}: one insert`);
  assert.match(mid[0], /^insert into public\.questions \(/);
  assert.match(mid[0], /on conflict \(id\) do nothing$/);
  assert.ok(!/\b(update|delete|drop|alter|create|truncate|grant|revoke)\b/i.test(mid[0].replace(/'(?:[^']|'')*'/g, "''")), `${f}: only an insert`);
}
const srcDir = path.join(repo, 'tool/v112/content');
const expectedIds = fs.readdirSync(srcDir).filter((f) => f.endsWith('.txt'))
  .flatMap((f) => fs.readFileSync(path.join(srcDir, f), 'utf8').split('\n').filter((l) => l.startsWith('# v112_')).map((l) => l.slice(2).split(' ')[0]));
assert.equal(new Set(expectedIds).size, expectedIds.length, 'source ids are unique');

const rows = await q(`select q.*, p.tone ptone, p.is_premium prem, p.requires_intimate adult, p.intimacy_tier tier
  from public.questions q join public.content_packs p on p.id = q.pack_id where q.id like 'v112\\_%' order by q.id`);
assert.deepEqual(rows.map((r) => r.id).sort(), [...expectedIds].sort(), 'the database holds exactly the source rows');
assert.ok(rows.length >= 340, `${rows.length} new items`);
assert.ok(rows.every((r) => r.is_active));

// ─── 2. every row is valid for its family ────────────────────────────────────────────────────────
const ledger = new Set((await q(`select id from public.evidence_sources`)).map((r) => r.id));
const CONSTRUCTS = new Set(['curiosity', 'self_disclosure', 'responsiveness', 'capitalization', 'appreciation', 'self_expansion',
  'empathic_accuracy', 'repair', 'sexual_communication', 'shared_meaning', 'family_boundaries', 'play']);
const EFFECTS = new Set(['merak', 'neşe', 'duyarlılık', 'yakınlık', 'hayal', 'onarım', 'flört', 'takdir']);
const FOLLOW = new Set(['curiosity', 'validate', 'capitalize', 'action', 'none']);
const FORMAT = { kac_kalp: 'scale', sirala: 'rank', this_or_that: 'binary', hizli_tur: 'binary', red_green: 'binary', who_more: 'who' };
const bad = [];
const ranks = new Set();
for (const r of rows) {
  const w = (m) => bad.push(`${r.id}: ${m}`);
  const daily = r.game_type_id === null;
  const opts = r.options ?? [];
  if (JSON.stringify(Object.keys(r.prompt)) !== '["tr"]') w('prompt is Turkish only');
  if (!r.prompt.tr || r.prompt.tr.length > 140) w(`prompt length ${r.prompt.tr?.length}`);
  if (/[{}]|TODO|\?\?|partner|tahmin/i.test([r.prompt.tr, ...opts.map((o) => o.label?.tr ?? '')].join(' | '))) w('leftover or banned word');
  if (JSON.stringify(r.locales) !== '["tr"]') w('locales');
  if (!CONSTRUCTS.has(r.construct) || r.construct === 'empathic_accuracy') w(`construct ${r.construct}`);
  if (!(r.depth >= 1 && r.depth <= 4)) w(`depth ${r.depth}`);
  if (!['R0', 'R1'].includes(r.risk)) w(`risk ${r.risk}`);
  if (r.depth >= 3 && r.risk !== 'R1') w('depth 3+ is R1');
  if (!EFFECTS.has(r.target_effect)) w(`target_effect ${r.target_effect}`);
  if (!FOLLOW.has(r.followup_type)) w(`followup ${r.followup_type}`);
  if (!r.evidence_ids.every((e) => ledger.has(e))) w(`evidence ${r.evidence_ids}`);
  if (r.review_level !== 'editorial' || r.reviewed_by !== null || r.reviewed_at !== null) w('no claimed human review');
  if (r.is_active !== true || r.follow_up !== null) w('active, no follow_up text');
  if (!['light', 'deep', 'flirty'].includes(r.tone)) w('tone');
  if (r.tone === 'flirty' && r.tier < 2) w('flirty outside tier 2/3');
  if (r.tier >= 2 && r.tone !== 'flirty') w('tier 2/3 rows are flirty');
  if (r.construct === 'sexual_communication' && r.tier < 2) w('sexual_communication outside tier 2/3');
  if (r.tier === 3 && !r.adult) w('tier 3 without the mutual opt-in');
  if (r.tone === 'flirty' && r.tier === 2 && r.intensity !== 'low') w('tier 2 flirty is low intensity');
  if (r.tone === 'flirty' && !['low', null].includes(r.intensity)) w('intensity');
  for (const o of opts) {
    const l = o.label?.tr;
    if (!l || l.length > 48 || JSON.stringify(Object.keys(o.label)) !== '["tr"]') w(`option ${JSON.stringify(o)}`);
  }
  if (new Set(opts.map((o) => o.label?.tr)).size !== opts.length) w('repeated option');
  if (daily) {
    if (!(r.daily_rank >= 5001)) w('daily rank');
    if (ranks.has(r.daily_rank)) w('daily rank repeated');
    ranks.add(r.daily_rank);
    if (!['question', 'check_in', 'would_you_rather', 'tiny_challenge', 'memory_prompt', 'conversation'].includes(r.presentation)) w(`presentation ${r.presentation}`);
    if (r.presentation === 'check_in' && !(r.format === 'scale' && r.scale_labels?.min?.tr && r.scale_labels?.max?.tr && opts.length === 0)) w('check_in shape');
    if (r.presentation === 'would_you_rather' && !(r.format === 'binary' && opts.length === 2)) w('would_you_rather shape');
    if (['tiny_challenge', 'memory_prompt', 'conversation'].includes(r.presentation) && !(r.format === 'text' && opts.length === 0)) w(`${r.presentation} shape`);
    if (r.presentation === 'question' && r.format === 'choice' && !(opts.length >= 3 && opts.length <= 5)) w('daily choice 3-5');
    if (r.presentation === 'question' && !['text', 'choice'].includes(r.format)) w('question format');
  } else {
    if (r.daily_rank !== null || r.presentation !== null) w('only daily rows carry a rank and a presentation');
    if (FORMAT[r.game_type_id] && r.format !== FORMAT[r.game_type_id]) w(`${r.game_type_id} is ${FORMAT[r.game_type_id]}`);
    if (r.game_type_id === 'kac_kalp' && !(r.scale_labels?.kind === 'hearts' && opts.length === 0 && /[.]$/.test(r.prompt.tr))) w('hearts statement');
    if (r.game_type_id === 'sirala' && !(opts.length >= 4 && opts.length <= 5)) w('rank 4-5');
    if (['this_or_that', 'hizli_tur'].includes(r.game_type_id) && opts.length !== 2) w('either-or has two');
    if (r.game_type_id === 'red_green' && JSON.stringify(opts.map((o) => o.id)) !== '["red","green"]') w('red/green options');
    if (r.game_type_id === 'who_more' && !(opts.length === 0 && r.prompt.tr.startsWith('Hangimiz'))) w('who_more shape');
    if (r.game_type_id === 'what_would_you_do' && !(r.format === 'choice' && opts.length >= 3 && opts.length <= 5)) w('wwyd 3-5');
    if (r.game_type_id === 'predict' && !((r.format === 'choice' && opts.length >= 3 && opts.length <= 5) || (r.format === 'text' && opts.length === 0))) w('predict shape');
    if (!['predict', 'kac_kalp', 'hizli_tur', 'who_more', 'this_or_that', 'red_green', 'sirala', 'what_would_you_do'].includes(r.game_type_id)) w('game family');
  }
}
assert.deepEqual(bad, [], bad.slice(0, 12).join('\n'));

// ─── 3. no repeats, in any game ──────────────────────────────────────────────────────────────────
const all = await q(`select id, pack_id, prompt ->> 'tr' p from public.questions where is_active and prompt ? 'tr'`);
const byNorm = new Map();
for (const r of all) byNorm.set(norm(r.p), [...(byNorm.get(norm(r.p)) ?? []), r.id]);
for (const r of rows) assert.equal(byNorm.get(norm(r.prompt.tr)).length, 1, `${r.id}: same prompt as ${byNorm.get(norm(r.prompt.tr))}`);
const others = all.map((r) => ({ id: r.id, s: stems(r.p) }));
for (const r of rows) {
  const s = stems(r.prompt.tr);
  if (s.size < 4) continue;
  for (const o of others) if (o.id !== r.id && o.s.size >= 4) assert.ok(jaccard(s, o.s) < 0.8, `${r.id} is nearly ${o.id}`);
}

// ─── 4. packs, games and the plan split are untouched ────────────────────────────────────────────
const packs = Object.fromEntries((await q(`select id, is_premium, requires_intimate, intimacy_tier, tone, is_active from public.content_packs`))
  .map((p) => [p.id, [p.is_premium, p.requires_intimate, p.intimacy_tier, p.tone, p.is_active]]));
assert.equal(Object.keys(packs).length, 29, '29 packs, none added');
const free = Object.entries(packs).filter(([, v]) => !v[0]).map(([k]) => k).sort();
assert.deepEqual(free, ['anilar', 'arzu', 'bizim_evde', 'derin', 'dokunus', 'eglenceli', 'flortoz', 'gunluk', 'iletisim', 'iyi_haber', 'kayin_aile',
  'onarim_baglanma', 'romantik', 'sinirlar', 'takdir_minnet'], 'which packs are free is unchanged');
assert.deepEqual(Object.entries(packs).filter(([, v]) => v[1]).map(([k]) => k).sort(), ['arzu', 'cesur_gece', 'yakinlik']);
assert.deepEqual(Object.entries(packs).filter(([, v]) => v[2] > 0).map(([k, v]) => `${k}:${v[2]}`).sort(),
  ['arzu:3', 'cesur_gece:3', 'dokunus:1', 'flortoz:2', 'romantik:1', 'yakinlik:3']);
const games = Object.fromEntries((await q(`select id, round_size, is_active from public.game_types`)).map((g) => [g.id, `${g.round_size}${g.is_active ? '' : '-off'}`]));
assert.deepEqual(games, { predict: '5', kac_kalp: '5', hizli_tur: '10', guess: '5-off', who_more: '5', this_or_that: '5', red_green: '5',
  sirala: '5', what_would_you_do: '5', would_you_rather: '5-off', bizim_quiz: '5' });
// the new rows live where the plan says
for (const r of rows) assert.equal(r.prem, packs[r.pack_id][0]);

// ─── 5. every touched (pack, game) can fill a round; the thin bond topics reached 60+ ─────────────
const counts = await q(`select pack_id, coalesce(game_type_id, 'daily') g,
  count(*) filter (where id not like 'v112\\_%')::int before, count(*) filter (where id like 'v112\\_%')::int added
  from public.questions where is_active group by 1, 2`);
for (const c of counts.filter((c) => c.added > 0 && c.g !== 'daily')) {
  assert.ok(c.before + c.added >= (c.g === 'hizli_tur' ? 10 : 5), `${c.pack_id}/${c.g}: ${c.before + c.added}`);
}
const totals = Object.fromEntries((await q(`select pack_id, count(*)::int n from public.questions where is_active group by 1`)).map((r) => [r.pack_id, r.n]));
for (const p of ['takdir_minnet', 'iyi_haber', 'onarim_baglanma']) assert.ok(totals[p] >= 60, `${p}: ${totals[p]}`);
const tally = (f) => Object.entries(rows.reduce((a, r) => ((a[f(r)] = (a[f(r)] ?? 0) + 1), a), {})).sort().map(([k, v]) => `${k}:${v}`).join(' ');
console.log('added', rows.length);
console.log('by game ', tally((r) => r.game_type_id ?? 'daily'));
console.log('by format', tally((r) => r.format));
console.log('by tier  ', tally((r) => r.tier));
console.log('by construct', tally((r) => r.construct));
console.log('by depth ', tally((r) => r.depth), '| by risk', tally((r) => r.risk), '| by tone', tally((r) => r.tone));
console.log('packs    ', tally((r) => r.pack_id));

// ─── 6. forty-five days for four couples ─────────────────────────────────────────────────────────
const U = (n) => `30000000-0000-0000-0000-0000000001${String(n).padStart(2, '0')}`;
const C = (n) => `40000000-0000-0000-0000-0000000001${String(n).padStart(2, '0')}`;
const CONFIGS = {
  premiumBoth: { n: 1, premium: true, flirty: true, intimate: true },
  freeBoth: { n: 2, premium: false, flirty: true, intimate: true },
  freeFlirty: { n: 3, premium: false, flirty: true, intimate: false },
  freeOff: { n: 4, premium: false, flirty: false, intimate: false },
};
for (const [name, c] of Object.entries(CONFIGS)) {
  const a = U(c.n * 2), b = U(c.n * 2 + 1);
  await db.exec(`
    insert into auth.users (id, email) values ('${a}','${name}-a@x.test'),('${b}','${name}-b@x.test');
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
      values ('${a}', 'play_store', 'atcha_plus_monthly', 'tok-${name}', 'active', true, now() + interval '400 days', 'production', '{}', now())`);
  }
}
const start = new Date('2026-11-02T00:00:00Z');
const dayOf = (i) => new Date(start.getTime() + i * 864e5).toISOString().slice(0, 10);
const surfaced = new Set();
for (const [name, c] of Object.entries(CONFIGS)) {
  for (let i = 0; i < 45; i++) {
    const day = dayOf(i);
    await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(c.n), day]);
    await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [C(c.n), day]);
    await db.query(`do $$ declare a uuid; qid text; begin
      select id into a from public.activities where couple_id = '${C(c.n)}' and kind = 'daily' and day = '${day}';
      qid := public.pick_daily_question('${C(c.n)}', '${day}');
      if qid is not null then perform public.add_item(a, '${C(c.n)}', 0, qid, 'match', false); end if; end $$;`);
  }
  const served = await q(`select distinct i.question_id id, q.tone, p.is_premium prem, p.requires_intimate adult, p.intimacy_tier tier
    from activity_items i join activities a on a.id = i.activity_id join questions q on q.id = i.question_id join content_packs p on p.id = q.pack_id
    where a.couple_id = $1`, [C(c.n)]);
  for (const s of served) {
    if (!c.premium) assert.ok(!s.prem, `${name}: Atcha+ item ${s.id} on the free plan`);
    if (!c.flirty) assert.ok(s.tone !== 'flirty' && s.tier < 2, `${name}: flirty item ${s.id} without the switch`);
    if (!c.intimate) assert.ok(!s.adult && s.tier < 3, `${name}: adult item ${s.id} without the mutual opt-in`);
    if (s.id.startsWith('v112_')) surfaced.add(s.id);
  }
}
assert.ok(surfaced.size >= 8, `only ${surfaced.size} v112 items surfaced in 180 couple-days`);
console.log('served new items in the simulation:', surfaced.size);
console.log('v112 content ok');
await db.close();
