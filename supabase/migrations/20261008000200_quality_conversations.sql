-- Additive: keep all activities, answers (including predictions), messages and media.
-- Generalize the existing message store to a memory context.
alter table public.discussion_messages alter column activity_id drop not null;
alter table public.discussion_messages add column memory_id uuid references public.memories(id) on delete cascade;
alter table public.discussion_messages add constraint discussion_context check (num_nonnulls(activity_id, memory_id) = 1);
create index discussion_messages_memory on public.discussion_messages(memory_id, created_at desc, id desc);

create or replace function public.can_discuss_memory(p_memory uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from memories m where m.id = p_memory and public.is_couple_member(m.couple_id))
$$;
drop policy discussion_messages_read on public.discussion_messages;
create policy discussion_messages_read on public.discussion_messages for select to authenticated
using (public.is_couple_member(couple_id) and
  (public.can_discuss(activity_id) or public.can_discuss_memory(memory_id)));

create or replace function public.message_json(m discussion_messages) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('id',m.id,'activity_id',coalesce(m.activity_id,m.memory_id),
    'memory_id',m.memory_id,'user_id',m.user_id,'body',m.body,'client_id',m.client_id,
    'created_at',m.created_at,'mine',m.user_id=auth.uid())
$$;

-- The same validation, rate limit and idempotent retry for both contexts.
create or replace function public.send_context_message(p_activity uuid, p_memory uuid, p_body text, p_client_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_existing discussion_messages; v_row discussion_messages; v_couple uuid; v_body text;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
  if p_client_id is null or num_nonnulls(p_activity,p_memory)<>1 then raise exception 'invalid_request' using errcode='22023'; end if;
  -- Serialize retries of the same client id, including simultaneous sends.
  perform pg_advisory_xact_lock(hashtextextended(p_client_id::text,0));
  if (p_activity is not null and not public.can_discuss(p_activity)) or
     (p_memory is not null and not public.can_discuss_memory(p_memory)) then
    raise exception 'not_found' using errcode='P0002';
  end if;
  select * into v_existing from discussion_messages where client_id=p_client_id;
  if v_existing.id is not null then
    if v_existing.user_id<>auth.uid() or v_existing.activity_id is distinct from p_activity or v_existing.memory_id is distinct from p_memory then
      raise exception 'invalid_request' using errcode='22023';
    end if;
    return public.message_json(v_existing);
  end if;
  v_body:=btrim(regexp_replace(coalesce(p_body,''),'[\x01-\x09\x0B-\x1F\x7F]','','g'));
  if char_length(v_body) not between 1 and 1000 then raise exception 'invalid_request' using errcode='22023'; end if;
  if (select count(*) from (select 1 from discussion_messages where user_id=auth.uid() and created_at>now()-interval '1 hour' limit 120) r)>=120 then
    raise exception 'rate_limited' using errcode='P0001'; end if;
  v_couple:=public.my_couple_id();
  insert into discussion_messages(activity_id,memory_id,couple_id,user_id,body,client_id)
  values(p_activity,p_memory,v_couple,auth.uid(),v_body,p_client_id) returning * into v_row;
  return public.message_json(v_row);
end $$;
create or replace function public.send_message(p_activity uuid,p_body text,p_client_id uuid) returns jsonb
language sql security definer set search_path = public as $$ select public.send_context_message(p_activity,null,p_body,p_client_id) $$;
create or replace function public.send_memory_message(p_memory uuid,p_body text,p_client_id uuid) returns jsonb
language sql security definer set search_path = public as $$ select public.send_context_message(null,p_memory,p_body,p_client_id) $$;

-- Cursor paging is stable even when several messages share a timestamp.
create or replace function public.discussion_message_page(p_activity uuid default null,p_memory uuid default null,
 p_before timestamptz default null,p_before_id uuid default null,p_limit integer default 40) returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if num_nonnulls(p_activity,p_memory)<>1 or
   (p_activity is not null and not public.can_discuss(p_activity)) or
   (p_memory is not null and not public.can_discuss_memory(p_memory)) then raise exception 'not_found' using errcode='P0002'; end if;
 return (select coalesce(jsonb_agg(public.message_json(m) order by m.created_at,m.id),'[]'::jsonb) from
  (select * from discussion_messages where (activity_id=p_activity or memory_id=p_memory)
   and (p_before is null or created_at<p_before or (created_at=p_before and id<p_before_id))
   order by created_at desc,id desc limit least(greatest(coalesce(p_limit,40),1),100)) m);
end $$;
create or replace function public.get_memory_discussion(p_memory uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare m memories;
begin
 if not public.can_discuss_memory(p_memory) then raise exception 'not_found' using errcode='P0002'; end if;
 select * into m from memories where id=p_memory;
 return jsonb_build_object('id',m.id,'kind','custom','category','question','day',m.happened_on,
  'title',jsonb_build_object('tr',m.title,'en',m.title),'can_discuss',true,'items','[]'::jsonb,
  'reactions','[]'::jsonb,'total',0,'my_answered',0,'partner_answered',0,'revealed',0,
  'message_count',(select count(*) from discussion_messages where memory_id=m.id),
  'messages',public.discussion_message_page(p_memory=>m.id));
end $$;

-- Deliberately skipped round items are recorded separately: never forge an answer,
-- never reveal a partner answer on a skipped item.
create table public.activity_skips (
 item_id uuid not null references public.activity_items(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(item_id,user_id));
alter table public.activity_skips enable row level security;
create policy activity_skips_own on public.activity_skips for select to authenticated using
 (user_id=auth.uid() and exists(select 1 from activity_items i where i.id=item_id and public.is_couple_member(i.couple_id)));
revoke all on public.activity_skips from anon;
revoke insert,update,delete on public.activity_skips from authenticated;
create or replace function public.skip_round_items(p_activity uuid,p_items uuid[]) returns void
language plpgsql security definer set search_path = public as $$
begin
 if not exists(select 1 from activities where id=p_activity and kind='game' and public.is_couple_member(couple_id)) then
  raise exception 'not_found' using errcode='P0002'; end if;
 if cardinality(p_items)>5 or exists(select 1 from unnest(p_items) k where not exists(select 1 from activity_items where id=k and activity_id=p_activity)) then
  raise exception 'invalid_request' using errcode='22023'; end if;
 insert into activity_skips(item_id,user_id) select k,auth.uid() from unnest(p_items) k
 where not exists(select 1 from answers where item_id=k and user_id=auth.uid()) on conflict do nothing;
end $$;
create or replace function public.can_discuss(p_activity uuid) returns boolean
language sql stable security definer set search_path = public as $$
 select exists(select 1 from activities where id=p_activity and public.is_couple_member(couple_id))
 and exists(select 1 from activity_items where activity_id=p_activity)
 and not exists(select 1 from activity_items i where i.activity_id=p_activity
  and not exists(select 1 from answers where item_id=i.id and user_id=auth.uid())
  and not exists(select 1 from activity_skips where item_id=i.id and user_id=auth.uid()))
$$;

revoke all on function public.send_context_message(uuid,uuid,text,uuid) from public,anon,authenticated;
revoke all on function public.can_discuss_memory(uuid),public.send_memory_message(uuid,text,uuid),
 public.discussion_message_page(uuid,uuid,timestamptz,uuid,integer),public.get_memory_discussion(uuid),public.skip_round_items(uuid,uuid[]) from public,anon;
grant execute on function public.can_discuss_memory(uuid),public.send_memory_message(uuid,text,uuid),
 public.discussion_message_page(uuid,uuid,timestamptz,uuid,integer),public.get_memory_discussion(uuid),public.skip_round_items(uuid,uuid[]) to authenticated;

create or replace function public.get_discussion(p_activity uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_activity activities;
  v_can boolean;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_activity from activities where id = p_activity;
  if v_activity.id is null or not public.is_couple_member(v_activity.couple_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_can := public.can_discuss(p_activity);
  return public.discussion_row(v_activity)
    || jsonb_build_object(
      'can_discuss', v_can,
      'reactions', case when v_can then public.activity_reaction_summary(p_activity) else '[]'::jsonb end,
      'items', (
        select coalesce(jsonb_agg(jsonb_build_object(
            'id', i.id, 'position', i.position, 'prompt', i.prompt, 'format', i.format, 'mode', i.mode,
            'options', i.options, 'scale_labels', i.scale_labels, 'presentation', i.presentation,
            'revealed', i.revealed_at is not null) || public.item_answers_json(i.id)
          order by i.position), '[]'::jsonb)
        from activity_items i where i.activity_id = p_activity),
      'messages', case when v_can then (
        select coalesce(jsonb_agg(public.message_json(m) order by m.created_at, m.id), '[]'::jsonb)
        from (select * from discussion_messages where activity_id = p_activity
              order by created_at desc, id desc limit 40) m) else '[]'::jsonb end);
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
      select a as act, a.id, (
        select greatest(
          max(x.created_at),
          max(i.revealed_at),
          (select max(m.created_at) from discussion_messages m where m.activity_id = a.id),
          (select max(s.created_at) from activity_skips s join activity_items si on si.id=s.item_id where si.activity_id=a.id and s.user_id=auth.uid()))
        from activity_items i
        left join answers x on x.item_id = i.id and x.user_id = auth.uid()
        where i.activity_id = a.id) as at
      from activities a
      where a.couple_id = v_couple
        and exists (select 1 from activity_items i where i.activity_id = a.id)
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


create or replace function public.get_session(p_activity uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_activity activities;
begin
  select * into v_activity from activities where id = p_activity;
  if v_activity.id is null or not public.is_couple_member(v_activity.couple_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return jsonb_build_object(
    'id', v_activity.id, 'kind', v_activity.kind, 'game_type_id', v_activity.game_type_id,
    'pack_id', v_activity.pack_id, 'day', v_activity.day, 'created_at', v_activity.created_at,
    'completed_at', v_activity.completed_at, 'created_by_me', v_activity.created_by = auth.uid(),
    'guide_id', v_activity.guide_id,
    'daily_pick_day', v_activity.daily_pick_day, 'daily_slot', v_activity.daily_slot,
    'guide', (
      select jsonb_build_object('id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'category', g.category,
        'minutes', g.minutes, 'tone', g.tone, 'art', g.art)
      from guides g where g.id = v_activity.guide_id),
    'steps', case when v_activity.kind = 'guide' then (
      select coalesce(jsonb_agg(
        s || jsonb_build_object('item_id',
          (select i.id from activity_items i where i.activity_id = v_activity.id and i.position = (s ->> 'position')::int))
        order by (s ->> 'position')::int), '[]'::jsonb)
      from jsonb_array_elements(coalesce(v_activity.guide_steps, '[]'::jsonb)) s) end,
    'items', (
      select coalesce(jsonb_agg(
        jsonb_build_object('id', i.id, 'position', i.position, 'format', i.format, 'mode', i.mode,
          'allow_prediction', i.allow_prediction, 'prompt', i.prompt, 'options', i.options,
          'scale_labels', i.scale_labels, 'tone', i.tone, 'pack_id', i.pack_id,
          'presentation', i.presentation, 'activity_id', i.activity_id,
          'my_skipped', exists(select 1 from activity_skips s where s.item_id=i.id and s.user_id=auth.uid()),
          'outcome', public.item_outcome(i.id))
        || public.item_status(i.id)
        order by i.position), '[]'::jsonb)
      from activity_items i where i.activity_id = v_activity.id
    )
  );
end $$;


alter table public.analytics_events drop constraint if exists analytics_events_name_check;
alter table public.analytics_events add constraint analytics_events_name_check check (name in (
  'onboarding_started', 'onboarding_completed', 'partner_invite_created', 'partner_invite_shared',
  'partner_connected', 'daily_activity_opened', 'activity_answered', 'reveal_completed', 'reaction_added',
  'game_started', 'game_completed', 'memory_created', 'premium_viewed', 'purchase_started',
  'purchase_completed', 'purchase_cancelled', 'purchase_restored', 'notification_opened', 'date_idea_saved',
  'guide_started', 'guide_completed', 'item_saved', 'question_asked', 'theme_opened', 'insights_viewed',
  'today_question_opened', 'today_question_answered', 'today_quiz_opened', 'today_quiz_completed',
  'today_game_opened', 'today_game_completed', 'explore_activity_opened', 'discussion_message_sent',
  'round_item_answered','round_item_skipped','round_completed','memory_comment_sent','reaction_removed', 'timeline_opened', 'discuss_opened'));


-- Participation counts include intentional skips; answers and reveal stay private.
create or replace function public.activity_progress(p_activity uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'total', count(*),
    'my_answered', count(*) filter (where exists (
      select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid())),
    'my_completed', count(*) filter (where exists(select 1 from answers x where x.item_id=i.id and x.user_id=auth.uid()) or exists(select 1 from activity_skips s where s.item_id=i.id and s.user_id=auth.uid())),
    'partner_completed', count(*) filter (where exists(select 1 from answers x where x.item_id=i.id and x.user_id=public.partner_id()) or exists(select 1 from activity_skips s where s.item_id=i.id and s.user_id=public.partner_id())),
    'partner_answered', count(*) filter (where exists (
      select 1 from answers x where x.item_id = i.id and x.user_id = public.partner_id())),
    'revealed', count(*) filter (where i.revealed_at is not null)
  )
  from activity_items i
  join activities a on a.id = i.activity_id
  where i.activity_id = p_activity and public.is_couple_member(a.couple_id)
$$;

-- Old stored predictions survive edits from the simplified client.
create or replace function public.submit_answer(
  p_item uuid, p_value jsonb, p_prediction jsonb default null, p_client_id uuid default null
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
