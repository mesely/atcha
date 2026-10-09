begin;
-- Candidate only: persisted answers/messages define activation and partner recency.
-- No navigation timestamp, historical deletion or production deployment.
create or replace function public.activity_recency(p_activity uuid) returns jsonb
language sql stable security definer set search_path=public as $$
 select jsonb_build_object(
  'last_meaningful_activity_at', max(at),
  'latest_partner_action_at', max(at) filter (where actor=public.partner_id()),
  'latest_partner_action', (array_agg(action order by at desc) filter (where actor=public.partner_id()))[1])
 from (
  select x.updated_at at,x.user_id actor,'answer' action from answers x join activity_items i on i.id=x.item_id where i.activity_id=p_activity
  union all select created_at,user_id,'message' from discussion_messages where activity_id=p_activity
 ) events
 where exists(select 1 from activities a where a.id=p_activity and public.is_couple_member(a.couple_id))
$$;
revoke all on function public.activity_recency(uuid) from public,anon,authenticated;
create index if not exists answers_recency on public.answers(item_id,user_id,updated_at desc);
create or replace function public.notify_partner(p_kind text, p_item uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_partner uuid := public.partner_id();
  v_activity activities;
  v_prefix text;
begin
  if p_item is not null then
    select a.* into v_activity
    from activity_items i join activities a on a.id = i.activity_id
    where i.id = p_item;
  end if;

  if v_activity.kind in ('game', 'guide') then
    v_prefix := v_activity.kind::text;
    if p_kind in ('game_started', 'guide_started') then
      -- start_game/start_guide only allocate a snapshot, not participation.
      return;
    elsif v_activity.completed_at is null and p_kind in ('partner_answered','reveal_ready') and (select count(*) from answers x join activity_items i on i.id=x.item_id where i.activity_id=v_activity.id and x.user_id=auth.uid())=1 then
      perform public.enqueue_notification(
        v_partner, v_prefix || '_started', v_activity.id, v_prefix || '_started:' || v_activity.id || ':' || auth.uid());
    end if;
    if p_kind = 'partner_answered' then
      if (select count(*) from answers x join activity_items i on i.id=x.item_id where i.activity_id=v_activity.id and x.user_id=auth.uid()) > 1 and not exists (
        select 1 from activity_items i
        where i.activity_id = v_activity.id
          and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid())
      ) then
        perform public.enqueue_notification(
          v_partner, v_prefix || '_turn', v_activity.id, v_prefix || '_turn:' || v_activity.id || ':' || auth.uid());
      end if;
    elsif p_kind = 'reveal_ready' then
      if not exists (
        select 1 from activity_items i where i.activity_id = v_activity.id and i.revealed_at is null
      ) then
        perform public.enqueue_notification(
          v_partner, v_prefix || '_results', v_activity.id, v_prefix || '_results:' || v_activity.id);
      end if;
    elsif p_kind = 'partner_reacted' then
      perform public.enqueue_notification(
        v_partner, 'partner_reacted', p_item,
        'partner_reacted:' || v_activity.id || ':' || auth.uid() || ':' || public.couple_day(v_activity.couple_id));
    end if;
    return;
  end if;

  if v_activity.kind = 'custom' then
    if p_kind = 'question_asked' then
      perform public.enqueue_notification(v_partner, 'question_asked', p_item, 'question_asked:' || p_item);
    elsif p_kind = 'partner_answered' then
      if v_activity.created_by is distinct from auth.uid() then
        perform public.enqueue_notification(v_partner, 'question_answered', p_item, 'question_answered:' || p_item);
      end if;
    elsif p_kind in ('reveal_ready', 'partner_reacted') then
      perform public.enqueue_notification(v_partner, p_kind, p_item, p_kind || ':' || p_item);
    end if;
    return;
  end if;

  perform public.enqueue_notification(
    v_partner, p_kind, p_item,
    p_kind || ':' || coalesce(p_item::text, public.my_couple_id()::text || ':' || now()::date::text));
end $$;
drop trigger activities_pulse on public.activities;
create trigger activities_pulse after update of completed_at on public.activities
 for each row when (new.completed_at is distinct from old.completed_at) execute function public.pulse_on_activity();
create or replace function public.pulse_on_message() returns trigger
language plpgsql security definer set search_path=public as $$
begin
 if new.activity_id is not null then perform public.bump_pulse(new.couple_id,public.activity_pulse_topic(new.activity_id),new.activity_id); end if;
 return new;
end $$;
create trigger messages_pulse after insert on public.discussion_messages for each row execute function public.pulse_on_message();
revoke all on function public.pulse_on_message() from public,anon,authenticated;
create or replace function public.list_sessions(p_limit integer default 20, p_kind text default 'game') returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if coalesce(p_kind, '') not in ('game', 'guide', 'custom') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  return (
    select coalesce(jsonb_agg(s order by (s ->> 'completed_at') is not null, coalesce(s ->> 'latest_partner_action_at',s ->> 'last_meaningful_activity_at') desc, s ->> 'id'), '[]'::jsonb)
    from (
      select jsonb_build_object(
        'id', a.id, 'kind', a.kind, 'game_type_id', a.game_type_id, 'pack_id', a.pack_id,
        'guide_id', a.guide_id, 'created_at', a.created_at,
        'completed_at', a.completed_at, 'created_by_me', a.created_by = auth.uid(),
        'total', (select count(*) from activity_items i where i.activity_id = a.id),
        'my_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                         where i.activity_id = a.id and x.user_id = auth.uid()),
        'partner_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                         where i.activity_id = a.id and x.user_id = public.partner_id()),
        'guide', (select jsonb_build_object('title', g.title, 'art', g.art, 'category', g.category, 'minutes', g.minutes)
                  from guides g where g.id = a.guide_id),
        'item', case when a.kind = 'custom' then (
          select jsonb_build_object('id', i.id, 'prompt', i.prompt, 'format', i.format, 'options', i.options)
                 || public.item_status(i.id)
          from activity_items i where i.activity_id = a.id and i.position = 0) end
      ) || public.activity_recency(a.id) as s
      from activities a
      where a.couple_id = public.my_couple_id() and a.kind::text = p_kind
        and exists(select 1 from answers x join activity_items i on i.id=x.item_id where i.activity_id=a.id)
      order by coalesce((public.activity_recency(a.id)->>'latest_partner_action_at')::timestamptz,(public.activity_recency(a.id)->>'last_meaningful_activity_at')::timestamptz) desc,a.id
      limit least(greatest(coalesce(p_limit, 20), 1), 50)
    ) t
  );
end $$;
create or replace function public.discussion_history(
  p_filter text default 'all', p_before timestamptz default null, p_before_id uuid default null,
  p_limit integer default 30
) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_filter text := coalesce(p_filter, 'all');
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_filter not in ('all', 'question', 'quiz', 'game') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if v_couple is null then
    return '[]'::jsonb;
  end if;
  return (
    with mine as (
      select a as act, a.id, coalesce((public.activity_recency(a.id)->>'latest_partner_action_at')::timestamptz,(public.activity_recency(a.id)->>'last_meaningful_activity_at')::timestamptz) as at
      from activities a
      where a.couple_id = v_couple
        and exists (select 1 from answers x join activity_items i on i.id=x.item_id where i.activity_id=a.id)
        and not exists (
          select 1 from activity_items i where i.activity_id = a.id
            and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid())
            and not exists (select 1 from activity_skips s where s.item_id=i.id and s.user_id=auth.uid()))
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
end $$;
create or replace function public.discussion_row(p_activity activities) returns jsonb
language sql stable security definer set search_path = public as $$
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
        join answers mine on mine.item_id = i.id and mine.user_id = auth.uid()
        join answers theirs on theirs.item_id = i.id and theirs.user_id = public.partner_id()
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
$$;
create table public.activity_nudges (
 activity_id uuid not null references public.activities(id) on delete cascade,
 actor_id uuid not null references auth.users(id) on delete cascade,
 nudged_at timestamptz not null default now(), primary key(activity_id,actor_id)
);
alter table public.activity_nudges enable row level security;
revoke all on public.activity_nudges from public,anon,authenticated;
create or replace function public.nudge_activity(p_activity uuid) returns jsonb
language plpgsql security definer set search_path=public as $$
declare a activities; p uuid:=public.partner_id(); last_at timestamptz; target uuid; kind text;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text||':nudge',0));
 select * into a from activities where id=p_activity and public.is_couple_member(couple_id) for update;
 if a.id is null or p is null then raise exception 'not_found' using errcode='P0002'; end if;
 if a.completed_at is not null or not exists(select 1 from activity_items i join answers x on x.item_id=i.id where i.activity_id=a.id and x.user_id=auth.uid())
 or not exists(select 1 from activity_items i where i.activity_id=a.id and not exists(select 1 from answers x where x.item_id=i.id and x.user_id=p) and not exists(select 1 from activity_skips s where s.item_id=i.id and s.user_id=p)) then
 raise exception 'nudge_not_eligible' using errcode='P0001'; end if;
 select max(nudged_at) into last_at from activity_nudges where actor_id=auth.uid();
 if last_at>now()-interval '6 hours' then return jsonb_build_object('sent',false,'available_at',last_at+interval '6 hours'); end if;
 -- At most two deliberate nudges per couple day; respects partner_activity preference.
 if (select count(*) from notification_outbox o where o.actor_id=auth.uid() and o.kind in ('game_nudge','guide_nudge','question_nudge') and (created_at at time zone (select timezone from couples where id=a.couple_id))::date=public.couple_day(a.couple_id))>=2 then return jsonb_build_object('sent',false,'daily_limit',true); end if;
 if not public.pref_allows(p,'game_turn') then return jsonb_build_object('sent',false,'disabled',true); end if;
 select i.id into target from activity_items i where i.activity_id=a.id order by position limit 1;
 kind:=case when a.kind='game' then 'game_nudge' when a.kind='guide' then 'guide_nudge' else 'question_nudge' end;
 if a.kind in ('game','guide') then target:=a.id; end if;
 insert into activity_nudges values(a.id,auth.uid(),now()) on conflict(activity_id,actor_id) do update set nudged_at=excluded.nudged_at;
 perform public.enqueue_notification(p,kind,target,kind||':'||a.id||':'||auth.uid()||':'||floor(extract(epoch from now())/21600)::bigint);
 return jsonb_build_object('sent',true,'available_at',now()+interval '6 hours');
end $$;
revoke all on function public.nudge_activity(uuid) from public,anon;
grant execute on function public.nudge_activity(uuid) to authenticated;
create or replace function public.pref_allows(p_user uuid,p_kind text) returns boolean
language sql stable security definer set search_path=public as $$
 select case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone','important_date') then coalesce(p.milestones,true)
 when p_kind='date_plan_reminder' then coalesce(p.date_plans,true)
 when p_kind in ('game_nudge','guide_nudge','question_nudge','partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$$;
alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'game_nudge','guide_nudge','question_nudge','daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date'));
create or replace function public.notification_target(p_kind text, p_ref uuid,
  out target_type text, out target_id uuid, out group_key text)
language plpgsql stable security definer set search_path = public as $$
declare
  v_activity activities;
begin
  case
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
update public.notification_outbox o set sent_at=now(),delivery_status='skipped_stale',claimed_until=null
 where o.sent_at is null and o.kind in ('game_started','guide_started') and not exists(select 1 from activity_items i join answers x on x.item_id=i.id where i.activity_id=o.ref_id);

create or replace function public.submit_answer(
  p_item uuid, p_value jsonb, p_prediction jsonb default null, p_client_id uuid default null,
  p_question text default null
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_item activity_items;
  v_existing answers;
  v_value jsonb;
  v_prediction jsonb;
  v_client uuid := coalesce(p_client_id, gen_random_uuid());
  v_count integer;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;

  -- Idempotent retry: the same client_id returns the current state unchanged.
  select * into v_existing from answers where client_id = v_client;
  if v_existing.id is not null then
    if v_existing.user_id <> v_uid or v_existing.item_id <> p_item or not public.is_couple_member(v_existing.couple_id) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    return public.item_status(v_existing.item_id);
  end if;

  select * into v_item from activity_items where id = p_item for update;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) then
    -- Same error for "does not exist" and "not yours": no ID probing.
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- Serialize participation across different items, so concurrent first answers produce exactly one activation event.
  perform pg_advisory_xact_lock(hashtextextended(v_item.activity_id::text,0));
  -- The daily question was skipped after this answer was written.
  if p_question is not null and v_item.question_id is distinct from p_question then
    raise exception 'question_changed' using errcode = 'P0001';
  end if;

  v_value := public.normalize_answer(v_item.format, v_item.options, p_value);
  if p_prediction is not null and jsonb_typeof(p_prediction) <> 'null' then
    if not v_item.allow_prediction then
      raise exception 'invalid_answer' using errcode = '22023';
    end if;
    v_prediction := public.normalize_answer(v_item.format, v_item.options, p_prediction);
  end if;

  if v_item.revealed_at is not null or public.is_item_revealed(v_item.id) then
    raise exception 'already_revealed' using errcode = 'P0001';
  end if;

  insert into answers (item_id, couple_id, user_id, value, prediction, client_id)
  values (v_item.id, v_item.couple_id, v_uid, v_value, v_prediction, v_client)
  on conflict (item_id, user_id) do update
    set value = excluded.value, prediction = coalesce(excluded.prediction, answers.prediction),
        client_id = excluded.client_id, updated_at = now();

  v_count := public.item_answer_count(v_item.id);
  if v_count >= 2 then
    update activity_items set revealed_at = now() where id = v_item.id;
    update activities a set completed_at = now()
      where a.id = v_item.activity_id and a.completed_at is null
        and not exists (select 1 from activity_items i where i.activity_id = a.id and i.revealed_at is null);
    perform public.notify_partner('reveal_ready', v_item.id);
    perform public.notify_user(v_uid, 'reveal_ready', v_item.id, true);
  else
    perform public.notify_partner('partner_answered', v_item.id);
  end if;

  return public.item_status(v_item.id);
end $$;

commit;
