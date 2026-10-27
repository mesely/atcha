-- Atcha HS 1.1 — "Konuşalım mı?": a conversation intention shared by the couple.
--
-- A talk topic used to be a revealed activity carried to the evening. It is
-- now a light, topic-first intention: a short free-text TOPIC ("Hafta sonunu
-- konuşalım"), a TIME ("21.00'da konuşalım mı?"), both, or just the result it
-- came from. Any one of the three is enough. The couple shares it (the
-- partner sees it and is told once), at most three are open at a time, and
-- one tap on "Konuştuk" closes it. Nothing here turns red or counts as late.
--
--   * talk_topics.activity_id becomes optional; + topic_text, at_time
--   * create_talk_topic(p_topic, p_at, p_activity, p_item)
--   * talk_topic_json / talk_topics_json work without an activity; the open
--     ones come first, the soonest time first
--   * mark_talk_topic (old clients) and finish_talk_topic keep working
--   * the hourly job reminds at/after the chosen time, once per person; the
--     daily "tonight's topics" reminder stays for topics without a time
--   * a free topic's notification opens Konuş (target 'discuss'), as does the
--     reminder
--   * export_my_data() includes the caller's own topics (KVKK)
begin;

-- ─── 1. Table ───────────────────────────────────────────────────────────────

alter table public.talk_topics alter column activity_id drop not null;
alter table public.talk_topics add column if not exists topic_text text;
alter table public.talk_topics add column if not exists at_time timestamptz;

alter table public.talk_topics drop constraint if exists talk_topics_topic_text_check;
alter table public.talk_topics add constraint talk_topics_topic_text_check
  check (topic_text is null or (topic_text = btrim(topic_text) and char_length(topic_text) between 1 and 140));

alter table public.talk_topics drop constraint if exists talk_topics_something_check;
alter table public.talk_topics add constraint talk_topics_something_check
  check (activity_id is not null or topic_text is not null or at_time is not null);

-- Reminders look for open topics that carry a time.
create index if not exists talk_topics_open_time on public.talk_topics (at_time)
  where talked_at is null and at_time is not null;

-- ─── 2. One topic as the app shows it ───────────────────────────────────────
-- Where it came from (when it came from somewhere), never an answer.

create or replace function public.talk_topic_json(t talk_topics) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', t.id, 'activity_id', t.activity_id, 'item_id', t.item_id, 'day', t.day,
    'created_at', t.created_at, 'talked_at', t.talked_at,
    'created_by_me', t.created_by = auth.uid(),
    'topic_text', t.topic_text, 'at_time', t.at_time,
    'kind', a.kind,
    'category', case when a.id is null then null else public.activity_category(a) end,
    'game_type_id', a.game_type_id,
    'title', case when a.id is null then null else
      coalesce((select g.title from game_types g where g.id = a.game_type_id),
               (select gd.title from guides gd where gd.id = a.guide_id)) end,
    'pack', (select jsonb_build_object('id', p.id, 'title', p.title, 'art', p.art)
             from content_packs p where p.id = a.pack_id),
    'prompt', case when a.id is null then null else
      coalesce((select i.prompt from activity_items i where i.id = t.item_id),
               (select i.prompt from activity_items i where i.activity_id = a.id order by i.position limit 1)) end)
  from (select 1) one left join activities a on a.id = t.activity_id
$$;
revoke all on function public.talk_topic_json(talk_topics) from public, anon, authenticated;

-- Open topics (the soonest time first, then the newest), then those talked
-- about in the last two days (newest first).
create or replace function public.talk_topics_json(p_couple uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(public.talk_topic_json(t)
           order by (t.talked_at is null) desc,
                    (case when t.talked_at is null then t.at_time end) asc nulls last,
                    t.created_at desc), '[]'::jsonb)
  from talk_topics t
  where t.id in (select s.id from talk_topics s
                 where s.couple_id = p_couple and public.is_couple_member(p_couple)
                   and (s.talked_at is null or s.talked_at > now() - interval '2 days')
                 order by (s.talked_at is null) desc,
                          (case when s.talked_at is null then s.at_time end) asc nulls last,
                          s.created_at desc
                 limit 6)
$$;
revoke all on function public.talk_topics_json(uuid) from public, anon, authenticated;

-- ─── 3. Saving one ──────────────────────────────────────────────────────────

create or replace function public.create_talk_topic(
  p_topic text default null,
  p_at timestamptz default null,
  p_activity uuid default null,
  p_item uuid default null
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_topic text := nullif(btrim(regexp_replace(coalesce(p_topic, ''), '\s+', ' ', 'g')), '');
  v_activity activities;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- Any one of the three is enough; none is nothing.
  if v_topic is null and p_at is null and p_activity is null then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if v_topic is not null and char_length(v_topic) > 140 then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  -- A time is a plan for the next days: not long gone, not far off.
  if p_at is not null and (p_at < now() - interval '10 minutes' or p_at > now() + interval '30 days') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if p_item is not null and p_activity is null then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if p_activity is not null then
    select * into v_activity from activities where id = p_activity;
    if v_activity.id is null or v_activity.couple_id <> v_couple then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    -- Only something you have both seen: a topic never hints at a sealed answer.
    if not exists (select 1 from activity_items i where i.activity_id = p_activity and i.revealed_at is not null
                     and (p_item is null or i.id = p_item)) then
      raise exception 'not_revealed' using errcode = 'P0001';
    end if;
    -- The same result already carries an open topic: it takes the new words and
    -- time, and nobody is told twice.
    select id into v_id from talk_topics where activity_id = p_activity and talked_at is null;
    if v_id is not null then
      update talk_topics set topic_text = coalesce(v_topic, topic_text), at_time = coalesce(p_at, at_time),
                             item_id = coalesce(p_item, item_id)
      where id = v_id;
      perform public.bump_pulse(v_couple, 'threads', p_activity);
      perform public.bump_pulse(v_couple, 'today', p_activity);
      return (select public.talk_topic_json(t) from talk_topics t where t.id = v_id);
    end if;
  end if;
  if (select count(*) from talk_topics where couple_id = v_couple and talked_at is null) >= 3 then
    raise exception 'limit_reached' using errcode = 'P0001';
  end if;
  insert into talk_topics (couple_id, activity_id, item_id, created_by, day, topic_text, at_time)
  values (v_couple, p_activity, p_item, v_uid, public.couple_day(v_couple), v_topic, p_at)
  returning id into v_id;
  -- Your partner hears about it once (the reference opens the thread when there
  -- is one, Konuş when there is not).
  perform public.enqueue_notification(public.partner_id(), 'talk_topic', coalesce(p_activity, v_id), 'talk_topic:' || v_id);
  perform public.bump_pulse(v_couple, 'threads', p_activity);
  perform public.bump_pulse(v_couple, 'today', p_activity);
  return (select public.talk_topic_json(t) from talk_topics t where t.id = v_id);
end $$;
revoke all on function public.create_talk_topic(text, timestamptz, uuid, uuid) from public, anon;
grant execute on function public.create_talk_topic(text, timestamptz, uuid, uuid) to authenticated;

-- "Konuştuk" (p_done true) or take the topic back (p_done false: removed).
-- A free topic has no thread to refresh.
create or replace function public.finish_talk_topic(p_id uuid, p_done boolean default true) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_topic talk_topics;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_topic from talk_topics where id = p_id;
  if v_topic.id is null or not public.is_couple_member(v_topic.couple_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if p_done then
    update talk_topics set talked_at = coalesce(talked_at, now()), talked_by = coalesce(talked_by, auth.uid())
    where id = p_id;
  else
    delete from talk_topics where id = p_id;
  end if;
  perform public.bump_pulse(v_topic.couple_id, 'threads', v_topic.activity_id);
  perform public.bump_pulse(v_topic.couple_id, 'today', v_topic.activity_id);
end $$;
revoke all on function public.finish_talk_topic(uuid, boolean) from public, anon;
grant execute on function public.finish_talk_topic(uuid, boolean) to authenticated;

-- ─── 4. Where a notification opens ──────────────────────────────────────────
-- A topic carried from a result still opens that thread. A free topic (its
-- reference is the topic itself) and every reminder open Konuş, where the
-- saved intentions live.

alter function public.notification_target(text, uuid) rename to notification_target_v110talk;
revoke all on function public.notification_target_v110talk(text, uuid) from public, anon, authenticated;
create function public.notification_target(p_kind text, p_ref uuid, out target_type text, out target_id uuid, out group_key text)
 returns record
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
begin
  case
    when p_kind = 'talk_reminder' then
      target_type := 'discuss';
    when p_kind = 'talk_topic' and not exists (select 1 from public.activities a where a.id = p_ref) then
      target_type := 'discuss'; group_key := 'talk:' || p_ref;
    else
      select n.target_type, n.target_id, n.group_key into target_type, target_id, group_key
      from public.notification_target_v110talk(p_kind, p_ref) n;
  end case;
end $function$;
revoke all on function public.notification_target(text, uuid) from public, anon, authenticated;

-- ─── 5. Reminders ───────────────────────────────────────────────────────────
-- The hourly scheduler (v109) with one change: a topic that carries a time is
-- reminded at/after that time, once for each of you, instead of with the daily
-- "tonight's topics" reminder (which stays for topics without a time).

create or replace function public.enqueue_scheduled_notifications() returns integer
language plpgsql security definer set search_path=public as $$
declare r record; v_day date; v_hour integer; v_item uuid; v_added integer:=0;
 v_main integer; d record;
begin
 for r in select m.user_id,c.id,c.status,c.timezone,c.relationship_start,(now() at time zone c.timezone) local_now,
   coalesce(p.reminder_hour,20) reminder_hour, coalesce(p.reminder_auto,true) reminder_auto
  from couples c join couple_members m on m.couple_id=c.id and m.left_at is null
  left join notification_prefs p on p.user_id=m.user_id
  where c.status in ('solo','active')
 loop
  v_day:=r.local_now::date;v_hour:=extract(hour from r.local_now)::integer;
  v_main:=least(greatest(case when r.reminder_auto then coalesce(public.habit_hour(r.id,r.user_id),r.reminder_hour)
                              else r.reminder_hour end,8),22);
  if v_hour=v_main and r.status='active' then
   -- Today's question first; else the first of today's rounds you have not touched.
   select i.id into v_item from activities a join activity_items i on i.activity_id=a.id
    where a.couple_id=r.id and (a.daily_pick_day=v_day or (a.kind='daily' and a.day=v_day))
      and not exists(select 1 from answers x where x.item_id=i.id and x.user_id=r.user_id)
    order by (a.kind='daily') desc, i.position limit 1;
   if v_item is not null
    and not exists(select 1 from answers x join activity_items i on i.id=x.item_id
                   join activities a on a.id=i.activity_id
                   where x.user_id=r.user_id and a.couple_id=r.id
                     and (a.daily_pick_day=v_day or (a.kind='daily' and a.day=v_day)))
    and public.habit_pushes_today(r.user_id,r.id,v_day)<1 then
    perform public.enqueue_notification(r.user_id,'gentle_reminder',v_item,'daily-reminder:'||r.id||':'||v_day||':main');
    v_added:=v_added+1;
   end if;
   if exists(select 1 from talk_topics t where t.couple_id=r.id and t.talked_at is null and t.at_time is null
               and t.day>=v_day-1) then
    perform public.enqueue_notification(r.user_id,'talk_reminder',null,'talk-reminder:'||r.id||':'||v_day);
    v_added:=v_added+1;
   end if;
  end if;
  -- A chosen time: at that hour (the next tick after it), once per topic and
  -- person, for six hours at most. Nothing for a topic already talked about.
  if r.status='active' then
   for d in select t.id from talk_topics t
     where t.couple_id=r.id and t.talked_at is null and t.at_time is not null
       and t.at_time<=now() and t.at_time>now()-interval '6 hours'
   loop
    perform public.enqueue_notification(r.user_id,'talk_reminder',null,'talk-at:'||d.id);
    v_added:=v_added+1;
   end loop;
  end if;
  if v_hour=10 then
   for d in select id from important_dates where couple_id=r.id and
     (date=v_day or (recurring and to_char(date,'MM-DD')=to_char(v_day,'MM-DD') and date<v_day))
   loop
    perform public.enqueue_notification(r.user_id,'important_date',d.id,'important-date:'||d.id||':'||v_day);
   end loop;
   if r.relationship_start<v_day and to_char(r.relationship_start,'MM-DD')=to_char(v_day,'MM-DD') then
    perform public.enqueue_notification(r.user_id,'anniversary',null,'anniversary:'||r.id||':'||v_day);
   end if;
   for d in select plan_id,plan_date from saved_date_ideas
     where couple_id=r.id and plan_when='date' and remind and plan_date=v_day+1
   loop
    perform public.enqueue_notification(r.user_id,'date_plan_reminder',d.plan_id,'plan:'||d.plan_id||':'||d.plan_date);
   end loop;
  end if;
 end loop;
 return v_added;
end $$;
revoke all on function public.enqueue_scheduled_notifications() from public, anon, authenticated;

-- ─── 6. Your data (KVKK) ────────────────────────────────────────────────────
-- Your own intentions are part of the export.

alter function public.export_my_data() rename to export_my_data_v110talk;
revoke all on function public.export_my_data_v110talk() from public, anon, authenticated;
create function public.export_my_data() returns jsonb
language sql stable security definer set search_path = public as $$
  select public.export_my_data_v110talk() || jsonb_build_object(
    'talk_topics', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', t.id, 'topic_text', t.topic_text, 'at_time', t.at_time, 'created_at', t.created_at,
        'talked_at', t.talked_at, 'activity_id', t.activity_id) order by t.created_at), '[]'::jsonb)
      from talk_topics t where t.created_by = auth.uid()))
$$;
revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated;

commit;
