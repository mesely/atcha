// Simulates one couple for N days and counts repeated questions per flow.
// ATCHA_MAX_MIGRATION=20261017004800 gives the 1.0.7 baseline.
import { db } from './pg.mjs';
const A = '20000000-0000-0000-0000-00000000000a';
const B = '20000000-0000-0000-0000-00000000000b';
const couple = '10000000-0000-0000-0000-000000000001';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test');
insert into public.couples (id, status, connected_at) values ('${couple}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${couple}','${A}'),('${couple}','${B}');`);
const days = Number(process.env.DAYS ?? 120);
const start = new Date('2026-10-12T00:00:00Z');
for (let d = 0; d < days; d++) {
  const day = new Date(start.getTime() + d * 864e5).toISOString().slice(0, 10);
  await db.exec(`select public.ensure_daily_rounds('${couple}', '${day}')`);
  await db.exec(`insert into public.activities (couple_id, kind, day) values ('${couple}','daily','${day}')`);
  await db.exec(`do $$ declare a uuid; q text; begin
    select id into a from public.activities where couple_id='${couple}' and kind='daily' and day='${day}';
    q := public.pick_daily_question('${couple}', '${day}');
    if q is not null then perform public.add_item(a, '${couple}', 0, q, 'match', false); end if; end $$;`);
}
const r = (await db.query(`
with u as (select a.kind, coalesce(a.daily_slot,'-') slot, i.question_id, count(*) n
  from activity_items i join activities a on a.id=i.activity_id where i.couple_id=$1 group by 1,2,3)
select kind, slot, sum(n)::int items, count(*)::int distinct_q, sum(n-1)::int repeats from u group by 1,2 order by 1,2`, [couple])).rows;
console.log(JSON.stringify({ days, migration: process.env.ATCHA_MAX_MIGRATION ?? 'all', rows: r }));
if (process.env.POOL) {
  console.log((await db.query(`select g.category, count(*)::int pool, count(*) filter (where p.is_premium)::int premium_in_pool, count(*) filter (where q.risk='R2')::int r2
   from questions q join content_packs p on p.id=q.pack_id join game_types g on g.id=q.game_type_id
   where q.is_active and p.is_active and public.content_fits(q.locales, public.couple_languages('${couple}')) group by 1`)).rows);
  console.log((await db.query(`select public.couple_is_premium('${couple}') p`)).rows);
}
