-- Atcha HS 1.0.8 — Bizim yılımız: the couple's year in numbers, visible only
-- from 20 December to 15 January (in the couple's own calendar). Counts and
-- days only: no answer text, no names, no photos leave the server in it.
begin;

create or replace function public.year_in_review(p_preview boolean default false) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_tz text;
  v_today date;
  v_year integer;
  v_from date;
  v_to date;
  v_start date;
  v_games jsonb;
  v_streak integer;
  v_days integer;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  select timezone, coalesce(relationship_start, connected_at::date) into v_tz, v_start from couples where id = v_couple;
  v_today := public.couple_day(v_couple);
  v_year := case
    when v_today >= make_date(extract(year from v_today)::int, 12, 20) then extract(year from v_today)::int
    when v_today <= make_date(extract(year from v_today)::int, 1, 15) then extract(year from v_today)::int - 1
  end;
  if v_year is null and not p_preview then
    return jsonb_build_object('visible', false);
  end if;
  v_year := coalesce(v_year, extract(year from v_today)::int);
  v_from := make_date(v_year, 1, 1);
  v_to := make_date(v_year + 1, 1, 1);

  select coalesce(jsonb_agg(jsonb_build_object('game', t.game_type_id, 'n', t.n, 'title', t.title) order by t.n desc), '[]'::jsonb)
  into v_games
  from (select a.game_type_id, g.title, count(*) as n from activities a join game_types g on g.id = a.game_type_id
        where a.couple_id = v_couple and a.kind = 'game' and a.game_type_id is not null
          and (a.created_at at time zone v_tz)::date >= v_from and (a.created_at at time zone v_tz)::date < v_to
        group by a.game_type_id, g.title order by count(*) desc limit 3) t;

  -- Longest run of days on which either of you answered something.
  with d as (
    select distinct (a.created_at at time zone v_tz)::date as day from answers a
    where a.couple_id = v_couple and (a.created_at at time zone v_tz)::date >= v_from
      and (a.created_at at time zone v_tz)::date < v_to
  ), g as (select day, day - (row_number() over (order by day))::int as grp from d)
  select coalesce(max(n), 0), coalesce(sum(n), 0) into v_streak, v_days
  from (select count(*)::int as n from g group by grp) s;

  return jsonb_build_object(
    'visible', true, 'preview', v_year is not null and not (
      v_today >= make_date(extract(year from v_today)::int, 12, 20) or v_today <= make_date(extract(year from v_today)::int, 1, 15)),
    'year', v_year,
    'days_together', greatest((least(v_today, v_to - 1) - v_start), 0),
    'days_this_year', greatest((least(v_today, v_to - 1) - greatest(v_start, v_from)) + 1, 0),
    'answers', (select count(*) from answers a where a.couple_id = v_couple
                and (a.created_at at time zone v_tz)::date >= v_from and (a.created_at at time zone v_tz)::date < v_to),
    'answers_mine', (select count(*) from answers a where a.couple_id = v_couple and a.user_id = auth.uid()
                and (a.created_at at time zone v_tz)::date >= v_from and (a.created_at at time zone v_tz)::date < v_to),
    'rounds', (select count(*) from activities a where a.couple_id = v_couple and a.kind in ('daily', 'game')
               and (a.created_at at time zone v_tz)::date >= v_from and (a.created_at at time zone v_tz)::date < v_to),
    'top_games', v_games,
    'weekly_games', (select count(*) from duel_matches m where m.couple_id = v_couple and m.finished_at is not null
                     and m.week >= v_from and m.week < v_to)
                  + (select count(*) from weekly_runs r where r.couple_id = v_couple and r.finished_at is not null
                     and r.week >= v_from and r.week < v_to),
    'memories', (select count(*) from memories m where m.couple_id = v_couple and m.happened_on >= v_from and m.happened_on < v_to),
    'photos', (select count(*) from memory_media mm join memories m on m.id = mm.memory_id
               where mm.couple_id = v_couple and m.happened_on >= v_from and m.happened_on < v_to),
    'active_days', v_days,
    'best_streak', v_streak,
    'busiest_weekday', (select extract(isodow from (a.created_at at time zone v_tz))::int
                        from answers a where a.couple_id = v_couple
                          and (a.created_at at time zone v_tz)::date >= v_from and (a.created_at at time zone v_tz)::date < v_to
                        group by 1 order by count(*) desc, 1 limit 1),
    'busiest_month', (select extract(month from (a.created_at at time zone v_tz))::int
                      from answers a where a.couple_id = v_couple
                        and (a.created_at at time zone v_tz)::date >= v_from and (a.created_at at time zone v_tz)::date < v_to
                      group by 1 order by count(*) desc, 1 limit 1));
end $$;
revoke all on function public.year_in_review(boolean) from public, anon;
grant execute on function public.year_in_review(boolean) to authenticated;

commit;
