// Sesli Yolculuklar check on PGlite (every migration, 20261208000300 included).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v140/journeys/verify_journeys.mjs
//
// What it proves
//   * every gs_ row of journeys.json is in the catalogue, active, and passes guide_steps_valid;
//   * no other journey stays active (g_kesintisiz_dinleme retires too: it scored under 85);
//   * the step contract: a bit is read, together, 1-2 answers (3-4 steps); a full journey is 4-6 steps with several
//     spoken rounds; no timers; hearts scales (if any) carry their labels; choice/binary options are well formed;
//   * at least four bits on every active topic and at least twenty full journeys;
//   * ensure_daily_journey finds a bit of the day's topic for every topic Bugün serves today, and for every one of
//     the thirty topics once today_packs opens them all; it prefers another thread than the day's;
//   * start_guide starts a full journey with one item per answer step.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { db, repo } from '../../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const exported = JSON.parse(fs.readFileSync(`${repo}/tool/v140/journeys/journeys.json`, 'utf8'));
const ids = exported.map((g) => g.id);

// ─── 1. the catalogue ──────────────────────────────────────────────────────────────────────────
const rows = await q(`select id, pack_id, is_bit, steps, public.guide_steps_valid(steps) ok, tone, title, subtitle, intro
  from guides where is_active order by id`);
assert.deepEqual(rows.map((r) => r.id).sort(), [...ids].sort(), 'the active catalogue is exactly the export');
for (const r of rows) {
  assert.equal(r.ok, true, `${r.id}: guide_steps_valid`);
  const kinds = r.steps.map((s) => s.kind);
  const answers = kinds.filter((k) => k === 'answer').length;
  const rounds = kinds.filter((k) => k === 'together').length;
  assert.equal(kinds[0], 'read', `${r.id}: starts with the setup`);
  if (r.is_bit) {
    assert.ok(r.steps.length >= 3 && r.steps.length <= 4 && rounds === 1 && kinds[1] === 'together'
      && answers >= 1 && answers <= 2, `${r.id}: bit shape ${kinds}`);
  } else {
    assert.ok(r.steps.length >= 4 && r.steps.length <= 6 && rounds >= 2 && answers >= 1 && answers <= 2,
      `${r.id}: full shape ${kinds}`);
  }
  for (const s of r.steps) {
    assert.ok(!('timer_seconds' in s), `${r.id}: a timer`);
    if (s.kind === 'together') assert.ok(s.title?.tr && s.body?.tr, `${r.id}: a round needs a title and a body`);
    if (s.format === 'scale') {
      assert.equal(s.scale_labels.kind, 'hearts', `${r.id}: hearts`);
      assert.ok(s.scale_labels.min.tr && s.scale_labels.max.tr, `${r.id}: heart labels`);
    }
    if (s.format === 'choice' || s.format === 'binary') {
      assert.ok(s.options.every((o, i) => o.id === 'abcdef'[i] && o.label.tr), `${r.id}: options`);
    }
  }
  for (const t of [r.title, r.subtitle, r.intro]) assert.ok(t.tr && t.tr.length > 2, `${r.id}: copy`);
}
const others = rows.filter((r) => !r.id.startsWith('gs_')).map((r) => r.id);
assert.deepEqual(others, [], 'every old journey retired');
console.log(`catalogue: ${rows.length} active journeys (${rows.filter((r) => r.is_bit).length} bits), all valid`);

// ─── 2. coverage ───────────────────────────────────────────────────────────────────────────────
const cover = await q(`select p.id, count(g.id) filter (where g.is_bit)::int bits, count(g.id) filter (where not g.is_bit)::int full
  from content_packs p left join guides g on g.pack_id = p.id and g.is_active where p.is_active group by p.id order by p.id`);
assert.equal(cover.length, 30, 'thirty active topics');
for (const c of cover) assert.ok(c.bits >= 4, `${c.id}: only ${c.bits} bits`);
const fulls = cover.reduce((a, c) => a + c.full, 0);
assert.ok(fulls >= 20, `only ${fulls} full journeys`);
console.log(`coverage: ${cover.map((c) => `${c.id} ${c.bits}/${c.full}`).join(', ')}`);

// ─── 3. the day's journey step ─────────────────────────────────────────────────────────────────
const A = '31000000-0000-0000-0000-000000014001', B = '31000000-0000-0000-0000-000000014002';
const C = '41000000-0000-0000-0000-000000014001';
await db.exec(`
  insert into auth.users (id, email) values ('${A}','a@v140.test'),('${B}','b@v140.test');
  insert into public.profiles (id, display_name, locale) values ('${A}','A','tr'),('${B}','B','tr')
    on conflict (id) do update set locale = 'tr';
  insert into public.couples (id, status, connected_at) values ('${C}', 'active', now() - interval '200 days');
  insert into public.couple_members (couple_id, user_id) values ('${C}','${A}'),('${C}','${B}');
  insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
    ('${A}','${C}',true,true),('${B}','${C}',true,true)
    on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = true, allow_intimate = true;
  update public.couples set long_distance = true where id = '${C}';`);

let day = new Date('2027-01-04T00:00:00Z');
const nextDay = () => { day = new Date(day.getTime() + 864e5); return day.toISOString().slice(0, 10); };
const journeyFor = async (pack, thread = null) => {
  const d = nextDay();
  await q(`insert into daily_topics (couple_id, day, pack_id, thread) values ($1, $2::date, $3, $4)`, [C, d, pack, thread]);
  await q(`select public.ensure_daily_journey($1, $2::date)`, [C, d]);
  return (await q(`select g.id, g.pack_id, g.is_bit, g.thread from activities a join guides g on g.id = a.guide_id
    where a.couple_id = $1 and a.daily_pick_day = $2::date and a.daily_slot = 'journey'`, [C, d]))[0];
};

const served = (await q(`select unnest(public.today_packs($1)) p`, [C])).map((r) => r.p);
for (const p of served) {
  const g = await journeyFor(p);
  assert.ok(g && g.is_bit && g.pack_id === p && g.id.startsWith('gs_'), `Bugün ${p}: ${JSON.stringify(g)}`);
}
console.log(`Bugün today: a bit of the day's topic on all ${served.length} topics it serves`);

// every topic, once today_packs opens them all (the 1.4 Today agent widens it in its own migration)
await db.exec(`create or replace function public.today_packs(p_couple uuid) returns text[]
  language sql stable security definer set search_path = public as $$
  select array_agg(id order by id) from content_packs where is_active $$;`);
for (const c of cover) {
  const g = await journeyFor(c.id);
  assert.ok(g && g.is_bit && g.pack_id === c.id, `every topic ${c.id}: ${JSON.stringify(g)}`);
}
console.log(`every topic: ensure_daily_journey finds a bit on all ${cover.length}`);

// another thread than the day's
const th = (await q(`select pack_id, thread from guides where is_active and is_bit and pack_id = 'eglenceli' order by id limit 1`))[0];
const g = await journeyFor('eglenceli', th.thread);
assert.notEqual(g.thread, th.thread, 'the journey step takes another thread than the day');
console.log(`threads: the day on ${th.thread}, the journey step on ${g.thread}`);

// ─── 4. starting a full journey ────────────────────────────────────────────────────────────────
// the day steps above count as journeys started today (guide_starts_per_day); clear them first
await db.exec(`delete from activity_items where couple_id = '${C}'; delete from activities where couple_id = '${C}';`);
await db.exec(`select set_config('request.jwt.claim.sub', '${A}', false)`);
const full = (await q(`select id, steps from guides where id = 'gs_romantik_y01'`))[0];
const act = (await q(`select public.start_guide('gs_romantik_y01', gen_random_uuid()) id`))[0].id;
const items = await q(`select position, format, scale_labels from activity_items where activity_id = $1 order by position`, [act]);
const answerAt = full.steps.map((s, i) => (s.kind === 'answer' ? i : -1)).filter((i) => i >= 0);
assert.deepEqual(items.map((i) => i.position), answerAt, 'one item per answer step');
console.log(`start_guide: ${full.id} -> ${items.length} items (${items.map((i) => i.format).join(', ')})`);
// a bit with a choice step: the options reach the item
await db.exec(`delete from activity_items where couple_id = '${C}'; delete from activities where couple_id = '${C}';`);
const bit = (await q(`select id, steps from guides where id = 'gs_anilar_02'`))[0];
const act2 = (await q(`select public.start_guide('gs_anilar_02', gen_random_uuid()) id`))[0].id;
const items2 = await q(`select position, format from activity_items where activity_id = $1 order by position`, [act2]);
assert.deepEqual(items2.map((i) => i.format), bit.steps.filter((s) => s.kind === 'answer').map((s) => s.format), 'bit answers reach the items');
assert.ok(items2.some((i) => i.format === 'choice'), 'the choice step reaches the item');
console.log(`start_guide: ${bit.id} -> ${items2.length} items (${items2.map((i) => i.format).join(', ')})`);
console.log('OK');
