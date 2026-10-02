-- Insights v2: descriptive, explainable, computed only from what the couple
-- did together.
--
-- insights_overview() reads ONLY revealed items of the caller's current
-- couple (revealed_at is set in the same statement that stores the second
-- answer) and outcomes through item_outcome(), which returns null for
-- anything sealed. A sealed answer therefore cannot move any number.
-- Prediction results are pooled for the couple: never a score, never one
-- partner against the other. No streaks: "days you both answered" is a
-- plain list of days this month.

create or replace function public.insights_overview() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_tz text;
  v_month date;
  v_next date;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select timezone into v_tz from couples where id = v_couple;
  v_month := date_trunc('month', public.couple_day(v_couple))::date;
  v_next := (v_month + interval '1 month')::date;

  return (
    with rev as (
      select i.id, i.pack_id, i.format, i.mode, i.prompt, i.revealed_at, a.kind,
        (i.revealed_at at time zone v_tz)::date as local_day
      from activity_items i join activities a on a.id = i.activity_id
      where i.couple_id = v_couple and i.revealed_at is not null
    ), outc as (
      select r.*, public.item_outcome(r.id) as o from rev r
    ), stats as (
      select o.pack_id,
        count(*) as revealed,
        count(*) filter (where o.local_day >= v_month and o.local_day < v_next) as revealed_month,
        count(*) filter (where o.format <> 'text' and o.mode = 'match' and o.o ->> 'same' = 'true') as same,
        count(*) filter (where o.format <> 'text' and o.mode = 'match' and o.o ->> 'same' is not null) as same_total,
        count(*) filter (where o.o ->> 'my_prediction' = 'hit') + count(*) filter (where o.o ->> 'partner_prediction' = 'hit') as hit,
        count(*) filter (where o.o ->> 'my_prediction' = 'close') + count(*) filter (where o.o ->> 'partner_prediction' = 'close') as closes,
        count(*) filter (where o.o ->> 'my_prediction' = 'miss') + count(*) filter (where o.o ->> 'partner_prediction' = 'miss') as miss
      from outc o
      where o.pack_id is not null
      group by o.pack_id
    ), learned as (
      select o.id, o.prompt, o.revealed_at as at, 'prediction' as source, 0 as prio
      from outc o
      where o.o ->> 'my_prediction' = 'miss' or o.o ->> 'partner_prediction' = 'miss'
      union all
      select r.id, r.prompt, max(x.updated_at), 'reaction', 1
      from rev r join reactions x on x.item_id = r.id and x.couple_id = v_couple
      where x.kind = 'didnt_know'
      group by r.id, r.prompt
    ), learned_items as (
      select distinct on (l.id) l.* from learned l order by l.id, l.prio
    )
    select jsonb_build_object(
      'first_answer', (
        select jsonb_build_object('item_id', r.id, 'prompt', r.prompt, 'at', r.revealed_at, 'day', r.local_day)
        from rev r order by r.revealed_at, r.id limit 1),
      'totals', jsonb_build_object(
        'answered_together', (select count(*) from rev),
        'daily', (select count(*) from rev where kind = 'daily'),
        'custom', (select count(*) from rev where kind = 'custom'),
        'games', (select count(*) from activities a
                  where a.couple_id = v_couple and a.kind = 'game' and a.completed_at is not null),
        'guides', (select count(*) from activities a
                   where a.couple_id = v_couple and a.kind = 'guide' and a.completed_at is not null),
        'memories', (select count(*) from memories m where m.couple_id = v_couple),
        'photos', (select count(*) from memory_media mm where mm.couple_id = v_couple),
        'saved', (select count(*) from saved_items s join activity_items i on i.id = s.item_id
                  where s.couple_id = v_couple and i.revealed_at is not null)
      ),
      'this_month', jsonb_build_object(
        'month', v_month,
        'answered_together', (select count(*) from rev where local_day >= v_month and local_day < v_next),
        'together_days', (
          select coalesce(jsonb_agg(d order by d), '[]'::jsonb)
          from (select distinct local_day as d from rev where local_day >= v_month and local_day < v_next) t),
        'games', (select count(*) from activities a
                  where a.couple_id = v_couple and a.kind = 'game'
                    and (a.completed_at at time zone v_tz)::date >= v_month
                    and (a.completed_at at time zone v_tz)::date < v_next),
        'guides', (select count(*) from activities a
                   where a.couple_id = v_couple and a.kind = 'guide'
                     and (a.completed_at at time zone v_tz)::date >= v_month
                     and (a.completed_at at time zone v_tz)::date < v_next),
        'memories', (select count(*) from memories m
                     where m.couple_id = v_couple and m.happened_on >= v_month and m.happened_on < v_next)
      ),
      'packs', (
        select coalesce(jsonb_agg(jsonb_build_object(
          'pack_id', s.pack_id, 'title', p.title, 'art', p.art, 'items_revealed', s.revealed,
          'same', jsonb_build_object('same', s.same, 'total', s.same_total),
          'predictions', jsonb_build_object('hit', s.hit, 'close', s.closes, 'miss', s.miss)
        ) order by s.revealed desc, s.pack_id), '[]'::jsonb)
        from stats s join content_packs p on p.id = s.pack_id),
      'themes', jsonb_build_object(
        'this_month', (
          select coalesce(jsonb_agg(jsonb_build_object('pack_id', t.pack_id, 'title', t.title, 'count', t.n)
            order by t.n desc, t.pack_id), '[]'::jsonb)
          from (select s.pack_id, p.title, s.revealed_month as n from stats s join content_packs p on p.id = s.pack_id
                where s.revealed_month > 0 order by s.revealed_month desc, s.pack_id limit 3) t),
        'overall', (
          select coalesce(jsonb_agg(jsonb_build_object('pack_id', t.pack_id, 'title', t.title, 'count', t.n)
            order by t.n desc, t.pack_id), '[]'::jsonb)
          from (select s.pack_id, p.title, s.revealed as n from stats s join content_packs p on p.id = s.pack_id
                order by s.revealed desc, s.pack_id limit 3) t)
      ),
      'learned', jsonb_build_object(
        'count', (select count(*) from learned_items),
        'prediction_misses', (select coalesce(sum(s.miss), 0) from stats s)
          + (select count(*) filter (where o.o ->> 'my_prediction' = 'miss')
                  + count(*) filter (where o.o ->> 'partner_prediction' = 'miss')
             from outc o where o.pack_id is null),
        'didnt_know', (select count(*) from rev r join reactions x on x.item_id = r.id and x.couple_id = v_couple
                       where x.kind = 'didnt_know'),
        'recent', (
          select coalesce(jsonb_agg(jsonb_build_object('item_id', l.id, 'prompt', l.prompt, 'at', l.at, 'source', l.source)
            order by l.at desc, l.id), '[]'::jsonb)
          from (select * from learned_items order by at desc, id limit 5) l)
      )
    )
  );
end $$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.insights_overview() to authenticated;
