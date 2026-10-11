-- Weekly choice alignment; open answers stay neutral. BERT deferred.
begin;
create or replace function public.week_summary(p_couple uuid,p_week date) returns jsonb
language sql stable security definer set search_path=public as $$
 with bounds as (
  select timezone tz, p_week::timestamp at time zone timezone lo,
    (p_week+7)::timestamp at time zone timezone hi from couples where id=p_couple
 ), pairs as (
  select i.id,i.pack_id,i.format,i.mode,i.revealed_at,a.kind,a.game_type_id,
    (i.revealed_at at time zone b.tz)::date local_day,
    case when i.format='text' then null
      when i.mode='who' then (x.value->>'who')<>(y.value->>'who')
      else x.value=y.value end same,
    coalesce(a.game_type_id,a.kind::text) activity_key
  from activity_items i join activities a on a.id=i.activity_id cross join bounds b
  join answers x on x.item_id=i.id
  join answers y on y.item_id=i.id and x.user_id<y.user_id
  where i.couple_id=p_couple and i.revealed_at>=b.lo and i.revealed_at<b.hi
 ), done as (
  select a.* from activities a cross join bounds b
  where a.couple_id=p_couple and a.completed_at>=b.lo and a.completed_at<b.hi
 ), topics as (
  select pack_id,count(*) n,count(*) filter(where same=true) same,
    count(*) filter(where same=false) different,
    count(*) filter(where format='text') open_text
  from pairs group by pack_id
 ), format_stats as (
  select activity_key,count(*) answers,count(*) filter(where same=true) same,
    count(*) filter(where same=false) different,count(*) filter(where format='text') open_text
  from pairs group by activity_key
 ), format_catalog as (
  select id,title,sort_order from game_types where is_active
  union all select 'daily','{"tr":"Günün soruları","en":"Daily questions"}'::jsonb,100
  union all select 'guide','{"tr":"Yolculuklar","en":"Journeys"}'::jsonb,101
 )
 select jsonb_build_object(
  'week_start',p_week,'week_end',p_week+6,'week_end_at',(select hi from bounds),'timezone',(select tz from bounds),
  'answered_together',(select count(*) from pairs),
  'same',(select count(*) from pairs where same=true),
  'different',(select count(*) from pairs where same=false),
  'open_text',(select count(*) from pairs where format='text'),
  'games',(select count(*) from done where kind='game'),
  'journeys',(select count(*) from done where kind='guide'),
  'days',(select jsonb_agg(jsonb_build_object('day',d::date,'count',
       (select count(*) from pairs where local_day=d::date)) order by d)
       from generate_series(p_week::timestamp,(p_week+6)::timestamp,interval '1 day') d),
  'formats',(select coalesce(jsonb_agg(jsonb_build_object(
    'id',g.id,'title',g.title,'count',(select count(*) from done d where coalesce(d.game_type_id,d.kind::text)=g.id),
    'answers',coalesce(t.answers,0),'same',coalesce(t.same,0),
    'different',coalesce(t.different,0),'open_text',coalesce(t.open_text,0))
    order by g.sort_order,g.id),'[]'::jsonb)
    from format_catalog g left join format_stats t on t.activity_key=g.id),
  'topics',(select coalesce(jsonb_agg(jsonb_build_object('id',p.id,'title',p.title,
    'count',coalesce(t.n,0),'same',coalesce(t.same,0),'different',coalesce(t.different,0),
    'open_text',coalesce(t.open_text,0)) order by p.sort_order,p.id),'[]'::jsonb)
    from content_packs p left join topics t on t.pack_id=p.id where p.is_active),
  'custom_topic',(select jsonb_build_object('title','{"tr":"Kendi sorularınız","en":"Your questions"}'::jsonb,
    'count',n,'same',same,'different',different,'open_text',open_text) from topics where pack_id is null)
 )
$$;
revoke all on function public.week_summary(uuid,date) from public,anon,authenticated;

create or replace function public.local_weekly_text_pairs(p_limit integer default 3) returns jsonb
language sql stable security definer set search_path=public as $$select '[]'::jsonb$$;
create or replace function public.record_local_weekly_text(p_item uuid,p_verdict text) returns boolean
language sql security definer set search_path=public as $$select false$$;
update public.weekly_ai_consent set enabled=false where enabled;
notify pgrst,'reload schema';
commit;
