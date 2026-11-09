// Neşter III: what Bugün actually serves, day by day, to three kinds of couple (PGlite, every migration).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v120/simulate_days.mjs <out.json> [days]
// For each couple and day: the weekday, the warm-up (family, topic, cards), the day's question and tonight's
// together idea, exactly as ensure_daily_rounds / pick_daily_question / pick_together choose them. The couple
// "does" everything of each day, so tomorrow's choices see today's history (no-repeat, depth gate).
import fs from 'node:fs';
import { db } from '../v108/pg.mjs';

const out = process.argv[2] ?? 'days.json';
const DAYS = Number(process.argv[3] ?? 14);
const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const t = (v) => (v && typeof v === 'object' ? v.tr ?? '' : v ?? '');
const U = (n) => `31000000-0000-0000-0000-0000000003${String(n).padStart(2, '0')}`;
const C = (n) => `41000000-0000-0000-0000-0000000003${String(n).padStart(2, '0')}`;
const COUPLES = {
  // P1-like: premium, flirty and intimate both opted in
  premium_open: { n: 1, premium: true, flirty: true, intimate: true, far: false },
  // a free couple who keep it everyday
  free_everyday: { n: 2, premium: false, flirty: false, intimate: false, far: false },
  // long distance, premium, flirty but not intimate
  long_distance: { n: 3, premium: true, flirty: true, intimate: false, far: true },
  // same city, two homes (Neşter III: an engaged couple, students), free, flirty opened
  apart_city: { n: 4, premium: false, flirty: true, intimate: false, far: false, apart: true },
};
for (const [name, c] of Object.entries(COUPLES)) {
  const a = U(c.n * 2), b = U(c.n * 2 + 1);
  await db.exec(`
    insert into auth.users (id, email) values ('${a}','${name}-a@sim.test'),('${b}','${name}-b@sim.test');
    insert into public.profiles (id, display_name, locale) values ('${a}','A','tr'),('${b}','B','tr')
      on conflict (id) do update set locale = 'tr';
    insert into public.couples (id, status, connected_at, long_distance) values ('${C(c.n)}', 'active', now() - interval '200 days', ${c.far});
    insert into public.couple_members (couple_id, user_id) values ('${C(c.n)}','${a}'),('${C(c.n)}','${b}');
    insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
      ('${a}','${C(c.n)}',${c.flirty},${c.intimate}),('${b}','${C(c.n)}',${c.flirty},${c.intimate})
      on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = excluded.allow_flirty, allow_intimate = excluded.allow_intimate;
    update public.couples set preview_started_at = now() - interval '60 days', preview_expires_at = now() - interval '50 days' where id = '${C(c.n)}';`);
  if (c.apart) {
    await db.exec(`insert into public.relationship_preferences (user_id, lives_apart) values ('${a}', true)
      on conflict (user_id) do update set lives_apart = true`);
  }
  if (c.premium) {
    await db.exec(`insert into public.purchases (user_id, platform, product_id, store_ref, status, auto_renewing, expires_at, environment, store_payload, verified_at)
      values ('${a}', 'play_store', 'atcha_plus_monthly', 'tok-sim-${name}', 'active', true, now() + interval '400 days', 'production', '{}', now())`);
  }
}
await db.exec(`alter table answers alter column client_id set default gen_random_uuid()`);
const DOW = ['', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
const start = new Date('2026-11-16T00:00:00Z'); // a Monday
const result = {};
for (const [name, c] of Object.entries(COUPLES)) {
  const days = [];
  for (let i = 0; i < DAYS; i++) {
    const day = new Date(start.getTime() + i * 864e5).toISOString().slice(0, 10);
    const dow = ((new Date(day).getUTCDay() + 6) % 7) + 1;
    await db.query('select public.ensure_daily_rounds($1, $2::date)', [C(c.n), day]);
    await db.query(`insert into public.activities (couple_id, kind, day) values ($1, 'daily', $2::date)`, [C(c.n), day]);
    const qid = (await q(`select public.pick_daily_question($1, $2::date) id`, [C(c.n), day]))[0].id;
    if (qid) {
      await db.query(`do $$ declare a uuid; begin
        select id into a from public.activities where couple_id = '${C(c.n)}' and kind = 'daily' and day = '${day}';
        perform public.add_item(a, '${C(c.n)}', 0, '${qid}', 'match', false); end $$;`);
    }
    await db.query('select public.ensure_daily_together($1, $2::date)', [C(c.n), day]);
    const question = qid ? (await q(`select q.prompt, q.pack_id, q.construct, q.depth from questions q where q.id = $1`, [qid]))[0] : null;
    const rounds = await q(`select a.daily_slot slot, a.game_type_id g, a.pack_id, g.title gt, p.title pt,
        json_agg(json_build_object('p', i.prompt, 'o', i.options, 'talk', qq.follow_up) order by i.position) items
      from activities a join game_types g on g.id = a.game_type_id join content_packs p on p.id = a.pack_id
      join activity_items i on i.activity_id = a.id left join questions qq on qq.id = i.question_id
      where a.couple_id = $1 and a.daily_pick_day = $2::date group by a.id, g.title, p.title`, [C(c.n), day]);
    const tg = (await q(`select t.title, t.body, t.minutes, t.setting, t.photo from daily_together d
      join together_ideas t on t.id = d.idea_id where d.couple_id = $1 and d.day = $2::date`, [C(c.n), day]))[0];
    days.push({
      day, weekday: DOW[dow],
      warmup: rounds.map((r) => ({
        family: t(r.gt), topic: t(r.pt),
        cards: r.items.map((it) => ({
          prompt: t(it.p),
          options: r.g === 'red_green' ? ['Kırmızı bayrak', 'Gri bayrak', 'Yeşil bayrak'] : (it.o ?? []).map((o) => t(o.label)),
          ...(it.talk ? { talk: t(it.talk) } : {}),
        })),
      })),
      question: question ? { prompt: t(question.prompt), topic: question.pack_id, depth: question.depth } : null,
      together: tg ? { title: t(tg.title), body: t(tg.body), minutes: tg.minutes, setting: tg.setting, photo: tg.photo } : null,
    });
    // the couple does all of it: both answer, the items open, tonight's idea is done
    await db.query(`insert into answers (item_id, couple_id, user_id, value)
      select i.id, $1, u.id, '{"text":"x"}' from activity_items i join activities a on a.id = i.activity_id
      cross join (values ($2::uuid), ($3::uuid)) u(id)
      where a.couple_id = $1 and (a.day = $4::date or a.daily_pick_day = $4::date)
      on conflict do nothing`, [C(c.n), U(c.n * 2), U(c.n * 2 + 1), day]);
    await db.query(`update activity_items set revealed_at = now() where couple_id = $1 and revealed_at is null`, [C(c.n)]);
    await db.query(`update daily_together set done_at = now(), done_by = $2 where couple_id = $1 and day = $3::date`, [C(c.n), U(c.n * 2), day]);
  }
  result[name] = days;
  console.log(name, days.length, 'days;', days.filter((d) => d.warmup.length).length, 'with a warm-up;',
    days.filter((d) => d.together).length, 'with tonight together');
}
fs.writeFileSync(out, JSON.stringify(result, null, 1));
console.log('written', out);
await db.close();
