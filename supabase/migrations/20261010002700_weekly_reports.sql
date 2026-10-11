-- 1.0.4: Monday weeks in the couple timezone. Only revealed pairs enter stats.
begin;
create table public.weekly_reports (
 id uuid primary key default gen_random_uuid(),
 couple_id uuid not null references public.couples(id) on delete cascade,
 week_start date not null,
 timezone text not null,
 summary jsonb not null,
 created_at timestamptz not null default now(),
 unique(couple_id,week_start)
);
alter table public.weekly_reports enable row level security;
create policy weekly_reports_members on public.weekly_reports for select to authenticated
 using(public.is_couple_member(couple_id));
revoke all on public.weekly_reports from public,anon,authenticated;
grant select on public.weekly_reports to authenticated;
create table public.answer_semantics (
 item_id uuid primary key references public.activity_items(id) on delete cascade,
 couple_id uuid not null references public.couples(id) on delete cascade,
 verdict text not null check(verdict in ('similar','different','uncertain')),
 model text not null,
 created_at timestamptz not null default now()
);
alter table public.answer_semantics enable row level security;
-- Results are aggregated through the report RPC; the worker alone writes.
revoke all on public.answer_semantics from public,anon,authenticated;
grant all on public.answer_semantics to service_role;
create table public.weekly_ai_consent (
 user_id uuid primary key references auth.users(id) on delete cascade,
 couple_id uuid not null references public.couples(id) on delete cascade,
 enabled boolean not null default false
);
alter table public.weekly_ai_consent enable row level security;
revoke all on public.weekly_ai_consent from public,anon,authenticated;

create or replace function public.set_weekly_ai_consent(p_enabled boolean) returns void
language plpgsql security definer set search_path=public as $$
declare c uuid:=public.my_couple_id();
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if c is null then raise exception 'not_found' using errcode='P0002'; end if;
 insert into weekly_ai_consent values(auth.uid(),c,coalesce(p_enabled,false))
 on conflict(user_id) do update set couple_id=excluded.couple_id,enabled=excluded.enabled;
 perform public.bump_pulse(c,'sessions',null);
end $$;
revoke all on function public.set_weekly_ai_consent(boolean) from public,anon;
grant execute on function public.set_weekly_ai_consent(boolean) to authenticated;

-- Internal aggregate independent of caller identity; only wrappers below expose it.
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
    sem.verdict
  from activity_items i join activities a on a.id=i.activity_id cross join bounds b
  join answers x on x.item_id=i.id
  join answers y on y.item_id=i.id and x.user_id<y.user_id
  left join answer_semantics sem on sem.item_id=i.id
  where i.couple_id=p_couple and i.revealed_at>=b.lo and i.revealed_at<b.hi
 ), done as (
  select a.* from activities a cross join bounds b
  where a.couple_id=p_couple and a.completed_at>=b.lo and a.completed_at<b.hi
 ), topics as (
  select pack_id,count(*) n,count(*) filter(where same=true) same,
    count(*) filter(where same=false) different,
    count(*) filter(where verdict='similar') text_similar,
    count(*) filter(where verdict='different') text_different,
    count(*) filter(where format='text' and (verdict is null or verdict='uncertain')) text_uncertain
  from pairs group by pack_id
 )
 select jsonb_build_object(
  'week_start',p_week,'week_end',p_week+6,'week_end_at',(select hi from bounds),'timezone',(select tz from bounds),
  'answered_together',(select count(*) from pairs),
  'same',(select count(*) from pairs where same=true),
  'different',(select count(*) from pairs where same=false),
  'text_similar',(select count(*) from pairs where verdict='similar'),
  'text_different',(select count(*) from pairs where verdict='different'),
  'text_uncertain',(select count(*) from pairs where format='text' and (verdict is null or verdict='uncertain')),
  'games',(select count(*) from done where kind='game'),
  'journeys',(select count(*) from done where kind='guide'),
  'days',(select jsonb_agg(jsonb_build_object('day',d::date,'count',
       (select count(*) from pairs where local_day=d::date)) order by d)
       from generate_series(p_week::timestamp,(p_week+6)::timestamp,interval '1 day') d),
  'formats',(select coalesce(jsonb_agg(jsonb_build_object('id',t.game_type_id,'title',g.title,'count',t.n)
     order by t.n desc,t.game_type_id),'[]'::jsonb)
     from (select game_type_id,count(*) n from done where kind='game' group by game_type_id) t
     join game_types g on g.id=t.game_type_id),
  'topics',(select coalesce(jsonb_agg(jsonb_build_object('id',t.pack_id,'title',p.title,
      'count',t.n,'same',t.same,'different',t.different,'text_similar',t.text_similar,
      'text_different',t.text_different,'text_uncertain',t.text_uncertain) order by t.n desc,t.pack_id),'[]'::jsonb)
    from topics t left join content_packs p on p.id=t.pack_id)
 )
$$;
revoke all on function public.week_summary(uuid,date) from public,anon,authenticated;

create or replace function public.weekly_overview() returns jsonb
language plpgsql stable security definer set search_path=public as $$
declare c uuid:=public.my_couple_id(); w date;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if c is null then raise exception 'not_found' using errcode='P0002'; end if;
 w:=date_trunc('week',public.couple_day(c))::date;
 return jsonb_build_object('current',public.week_summary(c,w),
  'ai_mine',coalesce((select enabled from weekly_ai_consent where user_id=auth.uid() and couple_id=c),false),
  'ai_both',(select count(*)=2 from couple_members m join weekly_ai_consent a on a.user_id=m.user_id and a.couple_id=c and a.enabled where m.couple_id=c and m.left_at is null),
  'history',(select coalesce(jsonb_agg(jsonb_build_object('id',r.id,'week_start',r.week_start,'answered_together',r.summary->'answered_together') order by r.week_start desc),'[]'::jsonb)
   from (select * from weekly_reports where couple_id=c order by week_start desc) r));
end $$;
create or replace function public.weekly_report(p_id uuid) returns jsonb
language plpgsql stable security definer set search_path=public as $$
declare result jsonb;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 select summary||jsonb_build_object('report_id',id) into result from weekly_reports
 where id=p_id and couple_id=public.my_couple_id();
 if result is null then raise exception 'not_found' using errcode='P0002'; end if;
 return result;
end $$;
revoke all on function public.weekly_overview(),public.weekly_report(uuid) from public,anon;
grant execute on function public.weekly_overview(),public.weekly_report(uuid) to authenticated;

-- Worker input is capped, revealed and requires consent from both current members.
create or replace function public.pending_weekly_semantics(p_limit integer default 20) returns jsonb
language sql stable security definer set search_path=public as $$
 select coalesce(jsonb_agg(row_to_json(r)),'[]'::jsonb) from (
  select i.id,i.couple_id,i.prompt->>'tr' prompt,x.value->>'text' a,y.value->>'text' b
  from activity_items i join couples c on c.id=i.couple_id
  join answers x on x.item_id=i.id join answers y on y.item_id=i.id and x.user_id<y.user_id
  where c.status='active' and i.format='text' and i.revealed_at>now()-interval '14 days'
   and i.revealed_at is not null and not exists(select 1 from answer_semantics s where s.item_id=i.id)
   and (select count(*)=2 from couple_members m join weekly_ai_consent a on a.user_id=m.user_id and a.couple_id=c.id and a.enabled where m.couple_id=c.id and m.left_at is null)
   and not exists(select 1 from weekly_reports r where r.couple_id=c.id and
     (i.revealed_at at time zone c.timezone)::date between r.week_start and r.week_start+6)
  order by i.revealed_at limit least(greatest(p_limit,1),20)
 ) r
$$;
revoke all on function public.pending_weekly_semantics(integer) from public,anon,authenticated;
grant execute on function public.pending_weekly_semantics(integer) to service_role;

-- Re-check the reveal and mutual consent at write time (consent may be revoked).
create or replace function public.record_weekly_semantics(p_item uuid,p_verdict text,p_model text) returns void
language plpgsql security definer set search_path=public as $$
declare c uuid;
begin
 if p_verdict not in ('similar','different','uncertain') then raise exception 'invalid_request'; end if;
 select i.couple_id into c from activity_items i join couples x on x.id=i.couple_id
 where i.id=p_item and i.format='text' and i.revealed_at is not null and x.status='active';
 if c is null then return; end if;
 if (select count(*) from couple_members m join weekly_ai_consent a on a.user_id=m.user_id and a.couple_id=c and a.enabled
     where m.couple_id=c and m.left_at is null)<>2 then return; end if;
 insert into answer_semantics(item_id,couple_id,verdict,model) values(p_item,c,p_verdict,left(p_model,200))
 on conflict(item_id) do nothing;
 perform public.bump_pulse(c,'sessions',null);
end $$;
revoke all on function public.record_weekly_semantics(uuid,text,text) from public,anon,authenticated;
grant execute on function public.record_weekly_semantics(uuid,text,text) to service_role;
create index memories_couple_gallery on public.memories(couple_id,happened_on desc,id);
create index activity_items_weekly on public.activity_items(couple_id,revealed_at) where revealed_at is not null;
create or replace function public.close_weekly_reports() returns integer
language plpgsql security definer set search_path=public as $$
declare c record; w date; last_week date; s jsonb; rid uuid; n integer:=0;
begin
 for c in select id,timezone,connected_at from couples where status='active' and connected_at is not null loop
  -- First run closes the last week; later runs catch up any missed weeks.
  last_week:=date_trunc('week',now() at time zone c.timezone)::date-7;
  select coalesce(max(week_start)+7,last_week) into w from weekly_reports where couple_id=c.id;
  while w<=last_week loop
  rid:=null;
  if (c.connected_at at time zone c.timezone)::date>w+6 then w:=w+7; continue; end if;
  if exists(select 1 from weekly_reports where couple_id=c.id and week_start=w) then w:=w+7; continue; end if;
  s:=public.week_summary(c.id,w);
  insert into weekly_reports(couple_id,week_start,timezone,summary) values(c.id,w,c.timezone,s)
    on conflict(couple_id,week_start) do nothing returning id into rid;
  if rid is null then w:=w+7; continue; end if;
  -- System event, no actor: don't accidentally skip one of the partners.
  insert into notification_outbox(user_id,couple_id,kind,ref_id,dedupe_key,deliver_after,expires_at)
   select user_id,c.id,'weekly_report',rid,'weekly-report:'||rid||':'||user_id,now(),now()+interval '7 days'
   from couple_members where couple_id=c.id and left_at is null
   on conflict(user_id,dedupe_key) do nothing;
  perform public.bump_pulse(c.id,'inbox',null);
  perform public.bump_pulse(c.id,'sessions',null);
  n:=n+1;
  w:=w+7;
  end loop;
 end loop;
 return n;
end $$;
revoke all on function public.close_weekly_reports() from public,anon,authenticated;
grant execute on function public.close_weekly_reports() to service_role;

alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'game_nudge','guide_nudge','question_nudge','daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date','weekly_report'));
create or replace function public.notification_target(p_kind text, p_ref uuid,
  out target_type text, out target_id uuid, out group_key text)
language plpgsql stable security definer set search_path = public as $$
declare
  v_activity activities;
begin
  case
    when p_kind='weekly_report' then
      target_type:='weekly_report'; target_id:=p_ref; group_key:='week:'||p_ref;
    when p_kind = 'discussion_message' then
      target_type := 'thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_message' then
      target_type := 'memory_thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_added' then
      target_type := 'memory'; target_id := p_ref;
    when p_kind in ('game_nudge','game_started', 'game_turn', 'game_results') then
      target_type := 'session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('guide_nudge','guide_started', 'guide_turn', 'guide_results') then
      target_type := 'guide_session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('question_nudge','partner_answered', 'reveal_ready', 'partner_reacted', 'question_asked', 'question_answered') then
      select a.* into v_activity from activity_items i join activities a on a.id = i.activity_id where i.id = p_ref;
      if v_activity.id is null then
        target_type := 'today';
      elsif p_kind = 'partner_reacted' and v_activity.kind in ('game', 'guide') then
        -- A reaction lives on the round's / guide's conversation.
        target_type := 'thread'; target_id := v_activity.id;
      elsif v_activity.kind = 'game' then
        target_type := 'session'; target_id := v_activity.id;
      elsif v_activity.kind = 'guide' then
        target_type := 'guide_session'; target_id := v_activity.id;
      else
        target_type := 'item'; target_id := p_ref;
      end if;
      if v_activity.id is not null then group_key := 'act:' || v_activity.id; end if;
    when p_kind = 'date_plan_reminder' then
      target_type := 'plan'; target_id := p_ref;
    when p_kind = 'important_date' then
      target_type := 'important_date'; target_id := p_ref;
    when p_kind in ('anniversary', 'milestone', 'partner_joined', 'partner_left') then
      target_type := 'us';
    when p_kind = 'premium_shared' then
      target_type := 'premium';
    else
      target_type := 'today';
  end case;
end $$;

create or replace function public.inbox_section(p_kind text) returns text
language sql immutable set search_path = public as $$
  select case
    when p_kind in ('discussion_message','memory_message') then 'messages'
    when p_kind in ('weekly_report','game_nudge','guide_nudge','question_nudge','partner_answered','reveal_ready',
                    'partner_reacted','game_started','game_turn','game_results','guide_started',
                    'guide_turn','guide_results','question_asked','question_answered','memory_added',
                    'partner_joined','premium_shared') then 'activity'
    when p_kind in ('date_plan_reminder','important_date','anniversary','milestone') then 'dates'
  end
$$;
revoke all on function public.inbox_section(text) from public, anon, authenticated;

-- Whether the event's exact destination still exists.
create or replace function public.inbox_target_available(p_type text, p_id uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when p_type in ('thread','session','guide_session') then exists (select 1 from activities a where a.id = p_id)
    when p_type = 'weekly_report' then exists(select 1 from weekly_reports where id=p_id)
    when p_type = 'item' then exists (select 1 from activity_items i where i.id = p_id)
    when p_type in ('memory','memory_thread') then exists (select 1 from memories m where m.id = p_id)
    when p_type = 'plan' then exists (select 1 from saved_date_ideas s where s.plan_id = p_id)
    when p_type = 'important_date' then exists (select 1 from important_dates d where d.id = p_id)
    else true end
$$;
revoke all on function public.inbox_target_available(text, uuid) from public, anon, authenticated;


create or replace function public.invoke_edge_function(p_name text) returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_url text;
  v_secret text;
  v_request bigint;
begin
  if p_name not in ('push-dispatch', 'media-janitor', 'weekly-semantics') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if to_regnamespace('net') is null or to_regclass('vault.decrypted_secrets') is null then
    return null;
  end if;
  execute 'select decrypted_secret from vault.decrypted_secrets where name = $1' into v_url using 'atcha_functions_url';
  execute 'select decrypted_secret from vault.decrypted_secrets where name = $1' into v_secret using 'atcha_cron_secret';
  if v_url is null or v_secret is null then
    return null;
  end if;
  execute 'select net.http_post(url := $1, body := $2, headers := $3, timeout_milliseconds := $4)'
    into v_request
    using rtrim(v_url, '/') || '/' || p_name,
          '{}'::jsonb,
          jsonb_build_object('Content-Type', 'application/json', 'x-atcha-cron-secret', v_secret),
          55000;
  return v_request;
end $$;

revoke execute on function public.invoke_edge_function(text) from public, anon, authenticated;


do $$ begin
 if exists(select 1 from pg_extension where extname='pg_cron') then
  perform cron.schedule('atcha-weekly-reports','5 * * * *','select public.close_weekly_reports()');
  perform cron.schedule('atcha-weekly-semantics','*/10 * * * *', 'select public.invoke_edge_function(''weekly-semantics'')');
 end if;
end $$;
-- Closed metadata schema for background widget updates; no answer text.
create or replace function public.widget_week_stats(p_couple uuid) returns jsonb
language plpgsql stable security definer set search_path=public as $$
declare s jsonb;
begin
 s:=public.week_summary(p_couple,date_trunc('week',public.couple_day(p_couple))::date);
 return jsonb_build_object('start',s->'week_start','end_at',s->'week_end_at',
  'answers',s->'answered_together','games',s->'games','same',s->'same','different',s->'different');
end $$;
revoke all on function public.widget_week_stats(uuid) from public,anon,authenticated;
grant execute on function public.widget_week_stats(uuid) to service_role;
commit;
