-- Atcha HS 1.0.6 — Konuşmalar (discussion_history) query shape.
--
-- Production pg_stat_statements: discussion_history was the largest DB
-- consumer (~764 ms mean, 528 calls). Two shape problems, no missing index:
--
--  1. discussion_history called activity_recency(a.id) twice for every
--     candidate activity before the 30-row limit. Now the couple's answers
--     and messages are aggregated once (set-based), and the per-row work
--     (discussion_row) runs only for the rows returned.
--  2. activity_recency / activity_progress / discussion_row compared rows
--     with public.partner_id() inline, which Postgres evaluates per event or
--     item row (each call two couple_members lookups behind a SECURITY
--     DEFINER boundary). A scalar subquery makes it one InitPlan per call.
--
-- Output is unchanged (same keys, order, filters, cursor and couple scoping);
-- verified against the previous functions on production data in a
-- rolled-back transaction. Numbers: docs/ENGINEERING.md.

create or replace function public.activity_recency(p_activity uuid)
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
 select jsonb_build_object(
  'last_meaningful_activity_at', max(at),
  'latest_partner_action_at', max(at) filter (where actor = (select public.partner_id())),
  'latest_partner_action', (array_agg(action order by at desc) filter (where actor = (select public.partner_id())))[1])
 from (
  select x.updated_at at, x.user_id actor, 'answer' action from answers x join activity_items i on i.id = x.item_id where i.activity_id = p_activity
  union all select created_at, user_id, 'message' from discussion_messages where activity_id = p_activity
 ) events
 where exists (select 1 from activities a where a.id = p_activity and public.is_couple_member(a.couple_id))
$function$;

create or replace function public.activity_progress(p_activity uuid)
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select jsonb_build_object(
    'total', count(*),
    'my_answered', count(*) filter (where exists (
      select 1 from answers x where x.item_id = i.id and x.user_id = (select auth.uid()))),
    'my_completed', count(*) filter (where exists (select 1 from answers x where x.item_id = i.id and x.user_id = (select auth.uid()))
                                        or exists (select 1 from activity_skips s where s.item_id = i.id and s.user_id = (select auth.uid()))),
    'partner_completed', count(*) filter (where exists (select 1 from answers x where x.item_id = i.id and x.user_id = (select public.partner_id()))
                                             or exists (select 1 from activity_skips s where s.item_id = i.id and s.user_id = (select public.partner_id()))),
    'partner_answered', count(*) filter (where exists (
      select 1 from answers x where x.item_id = i.id and x.user_id = (select public.partner_id()))),
    'revealed', count(*) filter (where i.revealed_at is not null)
  )
  from activity_items i
  join activities a on a.id = i.activity_id
  where i.activity_id = p_activity and public.is_couple_member(a.couple_id)
$function$;

create or replace function public.discussion_row(p_activity activities)
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  select jsonb_build_object(
    'id', p_activity.id, 'kind', p_activity.kind, 'category', public.activity_category(p_activity),
    'daily_slot', p_activity.daily_slot,
    'day', coalesce(p_activity.day, p_activity.daily_pick_day,
                    (p_activity.created_at at time zone coalesce(c.timezone, 'Europe/Istanbul'))::date),
    'created_at', p_activity.created_at, 'completed_at', p_activity.completed_at,
    'game_type_id', p_activity.game_type_id,
    'title', coalesce(
      (select g.title from game_types g where g.id = p_activity.game_type_id),
      (select gd.title from guides gd where gd.id = p_activity.guide_id)),
    'guide_id', p_activity.guide_id,
    'pack', (select jsonb_build_object('id', p.id, 'title', p.title, 'tone', p.tone, 'art', p.art)
             from content_packs p where p.id = p_activity.pack_id),
    'prompt', (select i.prompt from activity_items i where i.activity_id = p_activity.id
               order by i.position limit 1),
    'item', case when (select count(*) from activity_items i where i.activity_id = p_activity.id) = 1 then (
      select jsonb_build_object('id', i.id, 'format', i.format, 'mode', i.mode, 'options', i.options,
               'scale_labels', i.scale_labels, 'presentation', i.presentation, 'prompt', i.prompt,
               'revealed', i.revealed_at is not null)
             || public.item_answers_json(i.id)
      from activity_items i where i.activity_id = p_activity.id) end,
    'same', (
      select jsonb_build_object('same', count(*) filter (where s.same), 'total', count(*))
      from (
        select case when i.format = 'who' then (mine.value ->> 'who') is distinct from (theirs.value ->> 'who')
                    else mine.value = theirs.value end as same
        from activity_items i
        join answers mine on mine.item_id = i.id and mine.user_id = (select auth.uid())
        join answers theirs on theirs.item_id = i.id and theirs.user_id = (select public.partner_id())
        where i.activity_id = p_activity.id and i.revealed_at is not null and i.format <> 'text'
      ) s),
    'reactions', public.activity_reaction_summary(p_activity.id),
    'message_count', (select count(*) from discussion_messages m where m.activity_id = p_activity.id),
    'last_message_at', (select max(m.created_at) from discussion_messages m where m.activity_id = p_activity.id),
    -- 1.0.3: the newest message as a one-line preview (in-app only; pushes
    -- never carry message text) and whether the partner wrote since you
    -- last opened the thread.
    'last_message', (select jsonb_build_object('body', left(m.body, 140), 'mine', m.user_id = auth.uid(),
                                               'at', m.created_at)
                     from discussion_messages m where m.activity_id = p_activity.id
                     order by m.created_at desc, m.id desc limit 1),
    'unread', exists (select 1 from discussion_messages m
                      where m.activity_id = p_activity.id and m.user_id <> auth.uid()
                        and m.created_at > coalesce((select r.read_at from discussion_reads r
                                                      where r.activity_id = p_activity.id and r.user_id = auth.uid()),
                                                     '-infinity'::timestamptz))
  ) || public.activity_progress(p_activity.id) || public.activity_recency(p_activity.id) || jsonb_build_object('unread_count',(select count(*) from discussion_messages m where m.activity_id=p_activity.id and m.user_id<>auth.uid() and m.created_at>coalesce((select read_at from discussion_reads where activity_id=p_activity.id and user_id=auth.uid()),'-infinity'::timestamptz)))
  from couples c where c.id = p_activity.couple_id
$function$;

create or replace function public.discussion_history(p_filter text default 'all', p_before timestamptz default null,
                                                      p_before_id uuid default null, p_limit integer default 30)
 returns jsonb
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_partner uuid := public.partner_id();
  v_filter text := coalesce(p_filter, 'all');
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_filter not in ('all', 'question', 'quiz', 'game') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if v_couple is null then
    return '[]'::jsonb;
  end if;
  return (
    -- Every answer and message on the couple's activities, read once: the
    -- latest event per activity and the partner's latest (what
    -- activity_recency gives one activity at a time).
    with events as (
      select i.activity_id, x.updated_at as at, x.user_id as actor, true as answer
      from activities a
      join activity_items i on i.activity_id = a.id
      join answers x on x.item_id = i.id
      where a.couple_id = v_couple
      union all
      select m.activity_id, m.created_at, m.user_id, false
      from activities a
      join discussion_messages m on m.activity_id = a.id
      where a.couple_id = v_couple
    ), recency as (
      select activity_id,
             coalesce(max(at) filter (where actor = v_partner), max(at)) as at
      from events
      group by activity_id
      having bool_or(answer)
    ), mine as (
      select a as act, a.id, r.at
      from activities a
      join recency r on r.activity_id = a.id
      where a.couple_id = v_couple
        and not exists (
          select 1 from activity_items i where i.activity_id = a.id
            and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = v_uid)
            and not exists (select 1 from activity_skips s where s.item_id = i.id and s.user_id = v_uid))
    ), filtered as (
      select * from mine m
      where (v_filter = 'all' or public.activity_category(m.act) = v_filter)
        and (p_before is null or m.at < p_before or (m.at = p_before and p_before_id is not null and m.id > p_before_id))
      order by m.at desc, m.id
      limit least(greatest(coalesce(p_limit, 30), 1), 100)
    )
    select coalesce(jsonb_agg(public.discussion_row(f.act) || jsonb_build_object('at', f.at)
                              order by f.at desc, f.id), '[]'::jsonb)
    from filtered f
  );
end $function$;
