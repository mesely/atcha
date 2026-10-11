-- Calendar reads only the authenticated couple's revealed prompts and events.
-- Completion markers are daily-question rounds, never optional paid rounds.
create or replace function public.couple_calendar(
  p_month date default null, p_day date default null, p_offset integer default 0
) returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_c uuid := public.my_couple_id(); v_tz text; v_today date;
  v_month date; v_day date; v_anchor date; v_streak integer := 0; v_result jsonb;
begin
  if auth.uid() is null or v_c is null then raise exception 'partner_required'; end if;
  select timezone into v_tz from couples where id=v_c;
  v_today := (now() at time zone v_tz)::date;
  v_month := date_trunc('month',coalesce(p_month,p_day,v_today))::date;
  v_day := coalesce(p_day,case when v_month=date_trunc('month',v_today)::date then v_today else v_month end);
  if v_month < date '1940-01-01' or v_month > date_trunc('month',v_today)::date
     or v_day < v_month or v_day >= (v_month+interval '1 month')::date or v_day>v_today
     or p_offset<0 or p_offset>100000 then raise exception 'invalid_date'; end if;
  v_anchor := case when exists(select 1 from activities a where a.couple_id=v_c
    and a.kind='daily' and a.day=v_today and a.completed_at is not null
    and exists(select 1 from activity_items i where i.activity_id=a.id)
    and not exists(select 1 from activity_items i where i.activity_id=a.id and i.revealed_at is null))
    then v_today else v_today-1 end;
  select count(*) into v_streak from (
    select a.day, row_number() over(order by a.day desc) rn from activities a
    where a.couple_id=v_c and a.kind='daily' and a.day<=v_anchor and a.completed_at is not null
      and exists(select 1 from activity_items i where i.activity_id=a.id)
      and not exists(select 1 from activity_items i where i.activity_id=a.id and i.revealed_at is null)
  ) d where day=v_anchor-(rn::integer-1);
  with bounds as (
    select v_month::timestamp at time zone v_tz lo,
      (v_month+interval '1 month')::timestamp at time zone v_tz hi
  ), events as (
    select 'answer' type, i.id, i.revealed_at at,
      jsonb_build_object('prompt',i.prompt,'activity_id',a.id,'kind',a.kind) data
    from activity_items i join activities a on a.id=i.activity_id, bounds b
    where i.couple_id=v_c and a.couple_id=v_c and i.revealed_at>=b.lo and i.revealed_at<b.hi
    union all
    select 'memory',m.id,m.created_at,jsonb_build_object('title',m.title,'happened_on',m.happened_on)
    from memories m,bounds b where m.couple_id=v_c and m.created_at>=b.lo and m.created_at<b.hi
    union all
    select a.kind::text,a.id,a.completed_at,
      jsonb_build_object('title',coalesce(g.title,j.title),'activity_id',a.id)
    from activities a left join game_types g on g.id=a.game_type_id left join guides j on j.id=a.guide_id,bounds b
    where a.couple_id=v_c and a.kind in ('game','guide') and a.completed_at>=b.lo and a.completed_at<b.hi
  ), days as (
    select (e.at at time zone v_tz)::date as day,count(*) n from events e group by 1
  ), completed as (
    select a.day from activities a where a.couple_id=v_c and a.kind='daily'
      and a.day>=v_month and a.day<(v_month+interval '1 month')::date and a.day<=v_today
      and a.completed_at is not null and exists(select 1 from activity_items i where i.activity_id=a.id)
      and not exists(select 1 from activity_items i where i.activity_id=a.id and i.revealed_at is null)
  ), day_events as (select * from events where (at at time zone v_tz)::date=v_day),
  page as (select * from day_events order by at desc,id offset p_offset limit 100)
  select jsonb_build_object('today',v_today,'month',v_month,'selected',v_day,'streak',v_streak,
    'today_complete',v_anchor=v_today,
    'days',coalesce((select jsonb_agg(jsonb_build_object('day',d.day,'count',d.n)) from days d),'[]'::jsonb),
    'completed',coalesce((select jsonb_agg(day order by day) from completed),'[]'::jsonb),
    'entries',coalesce((select jsonb_agg(jsonb_build_object('type',type,'id',id,'at',at,'data',data) order by at desc,id) from page),'[]'::jsonb),
    'has_more',(select count(*) from day_events)>p_offset+100) into v_result;
  return v_result;
end $$;
revoke all on function public.couple_calendar(date,date,integer) from public,anon;
grant execute on function public.couple_calendar(date,date,integer) to authenticated;
