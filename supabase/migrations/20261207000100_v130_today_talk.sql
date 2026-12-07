-- 1.3 Bugün: the day is the warm-up game and the day's question. The journey step stays on the card as
-- something to talk about tonight (nothing to answer in the app), so a full day no longer waits on it, and it
-- is drawn from another thread of the day's topic than the question, so the two never say the same thing.

create or replace function public.couple_day_full(p_couple uuid, p_day date) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
        select 1 from activities a join activity_items i on i.activity_id = a.id join answers x on x.item_id = i.id
        where a.couple_id = p_couple and a.kind = 'daily' and a.day = p_day
        group by a.id having count(distinct x.user_id) = 2)
     and not exists (
        -- the warm-up, when the day has one, is done by both
        select 1 from activities a
        where a.couple_id = p_couple and a.daily_pick_day = p_day and a.daily_slot = 'quiz'
          and (select count(*) from activity_items i where i.activity_id = a.id) * 2
              > (select count(*) from answers x join activity_items j on j.id = x.item_id where j.activity_id = a.id))
$$;
revoke all on function public.couple_day_full(uuid, date) from public, anon, authenticated;

create or replace function public.ensure_daily_journey(p_couple uuid, p_day date) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_pack text;
  v_g guides;
  v_activity uuid;
  v_step record;
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = p_day and daily_slot = 'journey') then
    return;
  end if;
  v_pack := public.ensure_daily_topic(p_couple, p_day);
  perform pg_advisory_xact_lock(hashtextextended('daily_journey:' || p_couple::text || ':' || p_day::text, 0));
  if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = p_day and daily_slot = 'journey') then
    return;
  end if;
  select g.* into v_g from guides g
  where g.is_active and g.is_bit
    and (g.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
    and g.pack_id = any(public.today_packs(p_couple))
  order by (g.pack_id is distinct from v_pack),
           exists (select 1 from activities a where a.couple_id = p_couple and a.guide_id = g.id),
           -- the day's topic, but another thread than the question and the warm-up: something else to talk about
           (g.thread is not distinct from (select t.thread from daily_topics t where t.couple_id = p_couple and t.day = p_day)),
           md5(p_couple::text || ':' || p_day::text || ':' || g.id)
  limit 1;
  if v_g.id is null then
    return;
  end if;
  insert into activities (couple_id, kind, guide_id, pack_id, guide_steps, daily_pick_day, daily_slot)
  values (p_couple, 'guide', v_g.id, v_g.pack_id, public.guide_steps_out(v_g.steps), p_day, 'journey')
  returning id into v_activity;
  for v_step in
    select s, (o - 1)::int as position
    from jsonb_array_elements(v_g.steps) with ordinality t(s, o)
    where s ->> 'kind' = 'answer'
    order by o
  loop
    insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
      allow_prediction, prompt, options, scale_labels, tone, presentation)
    values (v_activity, p_couple, v_step.position, null, v_g.pack_id, (v_step.s ->> 'format')::answer_format,
      'match', false, v_step.s -> 'prompt', nullif(v_step.s -> 'options', 'null'::jsonb),
      nullif(v_step.s -> 'scale_labels', 'null'::jsonb), v_g.tone, null);
  end loop;
end $$;
revoke all on function public.ensure_daily_journey(uuid, date) from public, anon, authenticated;

-- Konuş: a conversation moves up with its latest moment, whoever it was (it used to wait for the partner's
-- move, so a row could sit under older ones while showing a newer time).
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
  v_filter text := coalesce(p_filter, 'all');
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_filter not in ('all', 'question', 'quiz', 'game', 'unread') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if v_couple is null then
    return '[]'::jsonb;
  end if;
  return (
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
             max(at) as at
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
      where (v_filter = 'all'
             or (v_filter = 'unread' and exists (
                   select 1 from discussion_messages dm
                   where dm.activity_id = m.id and dm.user_id <> v_uid
                     and dm.created_at > coalesce((select r.read_at from discussion_reads r
                                                   where r.activity_id = m.id and r.user_id = v_uid), '-infinity'::timestamptz)))
             or public.activity_category(m.act) = v_filter)
        and (p_before is null or m.at < p_before or (m.at = p_before and p_before_id is not null and m.id > p_before_id))
      order by m.at desc, m.id
      limit least(greatest(coalesce(p_limit, 30), 1), 100)
    )
    select coalesce(jsonb_agg(public.discussion_row(f.act) || jsonb_build_object('at', f.at)
                              order by f.at desc, f.id), '[]'::jsonb)
    from filtered f
  );
end $function$;
