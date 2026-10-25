-- Atcha 1.0.9 — the conversation-first core loop.
--
--   1. An optional note on an answer. It is a column of `answers`, so the
--      reveal rule that already guards the answer (RLS `answers_read`, and
--      the JSON builders below) guards the note too: your partner reads it
--      only once both of you answered.
--   2. Günün hâli: a one-tap state for the day, and a one-tap reply.
--   3. Bu akşam konuşalım: a revealed thread carried to the evening.
--   4. Konuş: "sıra sende" / "bu akşam" pins and an unread filter.
--   5. Pushes as a scarce channel: quiet kinds stay in the in-app inbox,
--      nothing is pushed to someone who is in the app right now, turns and
--      results are bundled, and a daily budget caps the rest. The ritual
--      reminder follows the hour the person actually answers.
--
-- Everything is additive: existing rows, answers and history are untouched;
-- 1.0.8 clients keep working (new keys are ignored, `submit_answer` keeps
-- its old arguments with `p_note` defaulting to null).

begin;

-- ─── 1. Notes ───────────────────────────────────────────────────────────────

alter table public.answers add column if not exists note text
  check (note is null or char_length(note) between 1 and 280);

drop function if exists public.submit_answer(uuid, jsonb, jsonb, uuid, text);

create or replace function public.submit_answer(
  p_item uuid, p_value jsonb, p_prediction jsonb default null, p_client_id uuid default null,
  p_question text default null, p_note text default null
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
  v_note text := nullif(btrim(p_note), '');
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if char_length(v_note) > 280 then
    raise exception 'invalid_answer' using errcode = '22023';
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
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(v_item.activity_id::text,0));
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

  -- p_note null keeps the note you already wrote; an empty note clears it.
  insert into answers (item_id, couple_id, user_id, value, prediction, client_id, note)
  values (v_item.id, v_item.couple_id, v_uid, v_value, v_prediction, v_client, v_note)
  on conflict (item_id, user_id) do update
    set value = excluded.value, prediction = coalesce(excluded.prediction, answers.prediction),
        client_id = excluded.client_id, updated_at = now(),
        note = case when p_note is null then answers.note else excluded.note end;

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
revoke all on function public.submit_answer(uuid, jsonb, jsonb, uuid, text, text) from public, anon;
grant execute on function public.submit_answer(uuid, jsonb, jsonb, uuid, text, text) to authenticated;

-- Write, change or clear the note on your own answer. Before the reveal it
-- stays sealed like the answer; after it your partner sees it at once.
create or replace function public.set_answer_note(p_item uuid, p_note text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_note text := nullif(btrim(p_note), '');
  v_couple uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if char_length(v_note) > 280 then
    raise exception 'invalid_answer' using errcode = '22023';
  end if;
  update answers x set note = v_note
  where x.item_id = p_item and x.user_id = v_uid and public.is_couple_member(x.couple_id)
  returning x.couple_id into v_couple;
  if v_couple is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform public.bump_pulse(v_couple, 'threads', p_item);
  return jsonb_build_object('note', v_note);
end $$;
revoke all on function public.set_answer_note(uuid, text) from public, anon;
grant execute on function public.set_answer_note(uuid, text) to authenticated;

create or replace function public.item_answers_json(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'mine', (select x.value from answers x where x.item_id = p_item and x.user_id = auth.uid()),
    'partner', case when public.is_item_revealed(p_item) then
      (select x.value from answers x where x.item_id = p_item and x.user_id = public.partner_id()) end)
  || jsonb_strip_nulls(jsonb_build_object(
    'mine_note', (select x.note from answers x where x.item_id = p_item and x.user_id = auth.uid()),
    'partner_note', case when public.is_item_revealed(p_item) then
      (select x.note from answers x where x.item_id = p_item and x.user_id = public.partner_id()) end))
$$;
revoke execute on function public.item_answers_json(uuid) from public, anon, authenticated;

create or replace function public.item_extras(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce((
    select jsonb_strip_nulls(jsonb_build_object(
      'target', case when i.target_user is null then null
                     when i.target_user = auth.uid() then 'me' else 'partner' end,
      'prompt_other', i.prompt_other,
      'key', case when i.revealed_at is not null then (select k.value from item_keys k where k.item_id = i.id) end,
      'mine_note', (select x.note from answers x where x.item_id = i.id and x.user_id = auth.uid()),
      'partner_note', case when i.revealed_at is not null or public.is_item_revealed(i.id) then
        (select x.note from answers x where x.item_id = i.id and x.user_id = public.partner_id()) end))
    from activity_items i
    where i.id = p_item and public.is_couple_member(i.couple_id)), '{}'::jsonb)
$$;
revoke all on function public.item_extras(uuid) from public, anon;
grant execute on function public.item_extras(uuid) to authenticated;

-- ─── 2. Günün hâli ──────────────────────────────────────────────────────────

create table if not exists public.daily_moods (
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  mood text not null check (mood in ('bright', 'good', 'calm', 'tired', 'heavy')),
  need text check (need in ('quiet', 'hug', 'talk', 'help', 'celebrate')),
  -- The partner's one-tap answer to this state.
  reply text check (reply in ('here', 'tonight', 'heart')),
  replied_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (couple_id, user_id, day)
);
alter table public.daily_moods enable row level security;
drop policy if exists daily_moods_read on public.daily_moods;
create policy daily_moods_read on public.daily_moods for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.daily_moods from anon;
revoke insert, update, delete on public.daily_moods from authenticated;
grant select on public.daily_moods to authenticated;

-- Today's two states, as the viewer may see them (both are the couple's).
create or replace function public.daily_moods_json(p_couple uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'mine', (select jsonb_build_object('mood', m.mood, 'need', m.need, 'reply', m.reply, 'at', m.updated_at)
             from daily_moods m where m.couple_id = p_couple and m.user_id = auth.uid()
               and m.day = public.couple_day(p_couple)),
    'partner', (select jsonb_build_object('mood', m.mood, 'need', m.need, 'reply', m.reply, 'at', m.updated_at)
                from daily_moods m where m.couple_id = p_couple and m.user_id = (select public.partner_id())
                  and m.day = public.couple_day(p_couple)))
  where public.is_couple_member(p_couple)
$$;
revoke all on function public.daily_moods_json(uuid) from public, anon, authenticated;

-- Set (or with a null mood, take back) your state for today.
create or replace function public.set_daily_mood(p_mood text, p_need text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_day date;
  v_before text;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_day := public.couple_day(v_couple);
  if p_mood is null then
    delete from daily_moods where couple_id = v_couple and user_id = v_uid and day = v_day;
  else
    if p_mood not in ('bright', 'good', 'calm', 'tired', 'heavy')
       or (p_need is not null and p_need not in ('quiet', 'hug', 'talk', 'help', 'celebrate')) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    select mood into v_before from daily_moods where couple_id = v_couple and user_id = v_uid and day = v_day;
    insert into daily_moods (couple_id, user_id, day, mood, need)
    values (v_couple, v_uid, v_day, p_mood, p_need)
    on conflict (couple_id, user_id, day) do update
      set mood = excluded.mood, need = excluded.need, updated_at = now(),
          -- A new state asks for a new reply.
          reply = case when daily_moods.mood = excluded.mood then daily_moods.reply end,
          replied_at = case when daily_moods.mood = excluded.mood then daily_moods.replied_at end;
    -- One quiet push a day at most, the first time you share.
    if v_before is null then
      perform public.enqueue_notification(public.partner_id(), 'partner_mood', null,
        'partner_mood:' || v_couple || ':' || v_day || ':' || v_uid);
    end if;
  end if;
  perform public.bump_pulse(v_couple, 'today', null);
  return public.daily_moods_json(v_couple);
end $$;
revoke all on function public.set_daily_mood(text, text) from public, anon;
grant execute on function public.set_daily_mood(text, text) to authenticated;

-- Answer your partner's state for today with one tap (null takes it back).
create or replace function public.reply_daily_mood(p_reply text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_partner uuid := public.partner_id();
  v_day date;
  v_found boolean;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or v_partner is null then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  if p_reply is not null and p_reply not in ('here', 'tonight', 'heart') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_day := public.couple_day(v_couple);
  update daily_moods set reply = p_reply, replied_at = case when p_reply is null then null else now() end
  where couple_id = v_couple and user_id = v_partner and day = v_day
  returning true into v_found;
  if v_found is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if p_reply is not null then
    perform public.enqueue_notification(v_partner, 'mood_reply', null,
      'mood_reply:' || v_couple || ':' || v_day || ':' || v_uid);
  end if;
  perform public.bump_pulse(v_couple, 'today', null);
  return public.daily_moods_json(v_couple);
end $$;
revoke all on function public.reply_daily_mood(text) from public, anon;
grant execute on function public.reply_daily_mood(text) to authenticated;

-- ─── 3. Bu akşam konuşalım ──────────────────────────────────────────────────

create table if not exists public.talk_topics (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  activity_id uuid not null references public.activities (id) on delete cascade,
  item_id uuid references public.activity_items (id) on delete cascade,
  created_by uuid not null references auth.users (id) on delete cascade,
  day date not null,
  talked_at timestamptz,
  talked_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);
create unique index if not exists talk_topics_one_open on public.talk_topics (activity_id) where talked_at is null;
create index if not exists talk_topics_couple on public.talk_topics (couple_id, created_at desc);
alter table public.talk_topics enable row level security;
drop policy if exists talk_topics_read on public.talk_topics;
create policy talk_topics_read on public.talk_topics for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.talk_topics from anon;
revoke insert, update, delete on public.talk_topics from authenticated;
grant select on public.talk_topics to authenticated;

-- One topic as the app shows it: where it came from, never an answer.
create or replace function public.talk_topic_json(t talk_topics) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', t.id, 'activity_id', t.activity_id, 'item_id', t.item_id, 'day', t.day,
    'created_at', t.created_at, 'talked_at', t.talked_at,
    'created_by_me', t.created_by = auth.uid(),
    'kind', a.kind, 'category', public.activity_category(a), 'game_type_id', a.game_type_id,
    'title', coalesce((select g.title from game_types g where g.id = a.game_type_id),
                      (select gd.title from guides gd where gd.id = a.guide_id)),
    'pack', (select jsonb_build_object('id', p.id, 'title', p.title, 'art', p.art)
             from content_packs p where p.id = a.pack_id),
    'prompt', coalesce((select i.prompt from activity_items i where i.id = t.item_id),
                       (select i.prompt from activity_items i where i.activity_id = a.id order by i.position limit 1)))
  from activities a where a.id = t.activity_id
$$;
revoke all on function public.talk_topic_json(talk_topics) from public, anon, authenticated;

-- Open topics, then those talked about in the last two days (newest first).
create or replace function public.talk_topics_json(p_couple uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(public.talk_topic_json(t) order by (t.talked_at is null) desc, t.created_at desc), '[]'::jsonb)
  from talk_topics t
  where t.id in (select s.id from talk_topics s
                 where s.couple_id = p_couple and public.is_couple_member(p_couple)
                   and (s.talked_at is null or s.talked_at > now() - interval '2 days')
                 order by (s.talked_at is null) desc, s.created_at desc limit 6)
$$;
revoke all on function public.talk_topics_json(uuid) from public, anon, authenticated;

create or replace function public.mark_talk_topic(p_activity uuid, p_item uuid default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_activity activities;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_activity from activities where id = p_activity;
  if v_activity.id is null or not public.is_couple_member(v_activity.couple_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- Only something you have both seen: a topic never hints at a sealed answer.
  if not exists (select 1 from activity_items i where i.activity_id = p_activity and i.revealed_at is not null
                   and (p_item is null or i.id = p_item)) then
    raise exception 'not_revealed' using errcode = 'P0001';
  end if;
  select id into v_id from talk_topics where activity_id = p_activity and talked_at is null;
  if v_id is null then
    if (select count(*) from talk_topics where couple_id = v_activity.couple_id and talked_at is null) >= 3 then
      raise exception 'limit_reached' using errcode = 'P0001';
    end if;
    insert into talk_topics (couple_id, activity_id, item_id, created_by, day)
    values (v_activity.couple_id, p_activity, p_item, v_uid, public.couple_day(v_activity.couple_id))
    returning id into v_id;
    perform public.enqueue_notification(public.partner_id(), 'talk_topic', p_activity, 'talk_topic:' || v_id);
  end if;
  perform public.bump_pulse(v_activity.couple_id, 'threads', p_activity);
  perform public.bump_pulse(v_activity.couple_id, 'today', p_activity);
  return (select public.talk_topic_json(t) from talk_topics t where t.id = v_id);
end $$;
revoke all on function public.mark_talk_topic(uuid, uuid) from public, anon;
grant execute on function public.mark_talk_topic(uuid, uuid) to authenticated;

-- "Konuştuk" (p_done true) or take the topic back (p_done false: removed).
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

-- ─── 4. Konuş ───────────────────────────────────────────────────────────────

-- Every conversation row also says whether it is tonight's topic.
alter function public.discussion_row(public.activities) rename to discussion_row_v108;
revoke all on function public.discussion_row_v108(public.activities) from public, anon, authenticated;
create function public.discussion_row(p_activity public.activities) returns jsonb
language sql stable security definer set search_path = public as $$
  select public.discussion_row_v108(p_activity) || jsonb_build_object(
    'talk_topic', (select jsonb_build_object('id', t.id, 'created_by_me', t.created_by = auth.uid(), 'day', t.day)
                   from talk_topics t where t.activity_id = p_activity.id and t.talked_at is null limit 1))
$$;
revoke all on function public.discussion_row(public.activities) from public, anon, authenticated;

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

-- What Konuş pins above the history: rounds and questions waiting for you
-- (your partner already answered; last 14 days) and tonight's topics.
create or replace function public.konus_pins() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_partner uuid := public.partner_id();
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or v_partner is null then
    return jsonb_build_object('turn', '[]'::jsonb, 'tonight', '[]'::jsonb);
  end if;
  return jsonb_build_object(
    'turn', (
      select coalesce(jsonb_agg(public.discussion_row(act) || jsonb_build_object('at', w.at) order by w.at desc), '[]'::jsonb)
      from (
        select a.id, max(x.updated_at) as at
        from activities a
        join activity_items i on i.activity_id = a.id
        join answers x on x.item_id = i.id and x.user_id = v_partner
        where a.couple_id = v_couple and a.created_at > now() - interval '14 days'
          and a.kind in ('daily', 'game', 'guide', 'custom')
          -- An item your partner answered that waits only for you.
          and exists (select 1 from activity_items j where j.activity_id = a.id and j.revealed_at is null
                        and exists (select 1 from answers z where z.item_id = j.id and z.user_id = v_partner)
                        and not exists (select 1 from answers y where y.item_id = j.id and y.user_id = v_uid)
                        and not exists (select 1 from activity_skips s where s.item_id = j.id and s.user_id = v_uid))
        group by a.id
        order by max(x.updated_at) desc
        limit 5) w
      join activities act on act.id = w.id),
    'tonight', public.talk_topics_json(v_couple));
end $$;
revoke all on function public.konus_pins() from public, anon;
grant execute on function public.konus_pins() to authenticated;

-- ─── 5. Today: the day's states and tonight's topics in the same call ──────

alter function public.get_today_all(text) rename to get_today_all_v108;
revoke all on function public.get_today_all_v108(text) from public, anon, authenticated;
create function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  j jsonb := public.get_today_all_v108(p_timezone);
  v_couple uuid := public.my_couple_id();
begin
  if v_couple is null then
    return j;
  end if;
  return j || jsonb_build_object(
    'moods', public.daily_moods_json(v_couple),
    'talk_topics', public.talk_topics_json(v_couple),
    'habit_hour', public.habit_hour(v_couple, auth.uid()));
end $$;
revoke all on function public.get_today_all(text) from public, anon;
grant execute on function public.get_today_all(text) to authenticated;

-- ─── 6. Pushes ──────────────────────────────────────────────────────────────

alter table public.notification_prefs add column if not exists reminder_auto boolean not null default true;

alter table public.notification_outbox drop constraint notification_outbox_delivery_status_check;
alter table public.notification_outbox add constraint notification_outbox_delivery_status_check check
 (delivery_status in ('queued','sent','skipped_sender','skipped_completed','skipped_disabled','skipped_stale',
                      'skipped_no_tokens','failed','invalid_token',
                      'skipped_quiet','skipped_present','skipped_bundled','skipped_budget'));

alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'game_nudge','guide_nudge','question_nudge','duel_invite','daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date','weekly_report','capsule_ready',
 'partner_mood','mood_reply','talk_topic','talk_reminder'));

create or replace function public.pref_allows(p_user uuid, p_kind text)
 returns boolean
 language sql
 stable security definer
 set search_path to 'public'
as $function$
 select coalesce(p.enabled,true) and case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message','talk_topic','talk_reminder') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone','important_date','capsule_ready') then coalesce(p.milestones,true)
 when p_kind='date_plan_reminder' then coalesce(p.date_plans,true)
 when p_kind in ('game_nudge','guide_nudge','question_nudge','duel_invite','partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered','partner_mood','mood_reply') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$function$;

create or replace function public.inbox_section(p_kind text)
 returns text
 language sql
 immutable
 set search_path to 'public'
as $function$
  select case
    when p_kind in ('discussion_message','memory_message','talk_topic') then 'messages'
    when p_kind in ('weekly_report','game_nudge','guide_nudge','question_nudge','duel_invite','partner_answered','reveal_ready',
                    'partner_reacted','game_started','game_turn','game_results','guide_started',
                    'guide_turn','guide_results','question_asked','question_answered','memory_added',
                    'partner_joined','premium_shared','partner_mood','mood_reply') then 'activity'
    when p_kind in ('date_plan_reminder','important_date','anniversary','milestone','capsule_ready') then 'dates'
  end
$function$;

alter function public.notification_target(text, uuid) rename to notification_target_v108;
revoke all on function public.notification_target_v108(text, uuid) from public, anon, authenticated;
create function public.notification_target(p_kind text, p_ref uuid, out target_type text, out target_id uuid, out group_key text)
 returns record
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
begin
  case
    when p_kind in ('partner_mood', 'mood_reply', 'talk_reminder') then
      target_type := 'today';
    when p_kind = 'talk_topic' then
      target_type := 'thread'; target_id := p_ref; group_key := 'talk:' || p_ref;
    else
      select n.target_type, n.target_id, n.group_key into target_type, target_id, group_key
      from public.notification_target_v108(p_kind, p_ref) n;
  end case;
end $function$;
revoke all on function public.notification_target(text, uuid) from public, anon, authenticated;

-- The hour this person usually answers (couple time zone, last 21 days,
-- on at least 5 different days), kept between 09:00 and 22:00. Null until
-- there is a habit to follow.
create or replace function public.habit_hour(p_couple uuid, p_user uuid) returns integer
language sql stable security definer set search_path = public as $$
  select least(greatest(h, 9), 22) from (
    select extract(hour from x.created_at at time zone coalesce(c.timezone, 'Europe/Istanbul'))::int as h,
           count(distinct (x.created_at at time zone coalesce(c.timezone, 'Europe/Istanbul'))::date) as days
    from answers x join couples c on c.id = x.couple_id
    where x.couple_id = p_couple and x.user_id = p_user and x.created_at > now() - interval '21 days'
    group by 1 order by count(*) desc, 1 desc limit 1) m
  where (select count(distinct (x.created_at at time zone coalesce(c.timezone, 'Europe/Istanbul'))::date)
         from answers x join couples c on c.id = x.couple_id
         where x.couple_id = p_couple and x.user_id = p_user and x.created_at > now() - interval '21 days') >= 5
$$;
revoke all on function public.habit_hour(uuid, uuid) from public, anon, authenticated;

-- Whether someone is using the app right now: an answer, a read, an opened
-- item or a screen event in the last few minutes. Only the dispatcher reads
-- it; it is never shown to the partner.
create or replace function public.recently_active(p_user uuid, p_window interval default interval '3 minutes') returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from analytics_events e where e.user_id = p_user and e.created_at > now() - p_window)
      or exists (select 1 from discussion_reads r where r.user_id = p_user and r.read_at > now() - p_window)
      or exists (select 1 from answers x where x.user_id = p_user and x.updated_at > now() - p_window)
      or exists (select 1 from item_views v where v.user_id = p_user and v.opened_at > now() - p_window)
$$;
revoke all on function public.recently_active(uuid, interval) from public, anon, authenticated;

-- How a push kind is weighed. high: someone did something for you (always
-- worth it, but bundled); medium: rituals and gentle news (budgeted);
-- low: nice to know (one a day); quiet: never pushed, in-app inbox only.
create or replace function public.push_tier(p_kind text) returns text
language sql immutable set search_path = public as $$
  select case
    when p_kind in ('game_started', 'guide_started') then 'quiet'
    when p_kind in ('discussion_message', 'memory_message', 'reveal_ready', 'game_results', 'guide_results',
                    'partner_answered', 'game_turn', 'guide_turn', 'question_asked', 'question_answered',
                    'talk_topic', 'talk_reminder', 'mood_reply', 'game_nudge', 'guide_nudge', 'question_nudge',
                    'duel_invite', 'capsule_ready', 'partner_joined', 'partner_left', 'premium_shared') then 'high'
    when p_kind in ('partner_reacted', 'memory_added') then 'low'
    else 'medium' end
$$;
revoke all on function public.push_tier(text) from public, anon, authenticated;

-- Pushes this person already received on the couple's day, by tier.
create or replace function public.pushes_today(p_user uuid, p_couple uuid, p_tiers text[]) returns integer
language sql stable security definer set search_path = public as $$
  select count(*)::integer from notification_outbox o
  where o.user_id = p_user and o.couple_id = p_couple and o.delivery_status = 'sent'
    and (o.sent_at at time zone coalesce((select timezone from couples where id = p_couple), 'Europe/Istanbul'))::date
        = public.couple_day(p_couple)
    and public.push_tier(o.kind) = any (p_tiers)
$$;
revoke all on function public.pushes_today(uuid, uuid, text[]) from public, anon, authenticated;

-- Marks the due rows the budget holds back. The in-app inbox still lists
-- them (it reads the outbox, not the delivery), so nothing is lost on a
-- phone without push either.
create or replace function public.apply_push_budget() returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_n integer := 0;
  v_k integer;
  r record;
begin
  -- 1. Quiet kinds: inbox only.
  update notification_outbox o set sent_at = now(), claimed_until = null, delivery_status = 'skipped_quiet'
  where o.sent_at is null and public.push_tier(o.kind) = 'quiet';
  get diagnostics v_k = row_count; v_n := v_n + v_k;

  -- 2. In the app right now: the screen already shows it. A message waits
  --    only if you are reading that very thread.
  update notification_outbox o set sent_at = now(), claimed_until = null, delivery_status = 'skipped_present'
  where o.sent_at is null and o.deliver_after <= now()
    and (
      (o.kind in ('discussion_message', 'talk_topic') and exists (
         select 1 from discussion_reads dr where dr.user_id = o.user_id and dr.activity_id = o.ref_id
           and dr.read_at > now() - interval '2 minutes'))
      or (o.kind in ('partner_answered', 'game_turn', 'guide_turn', 'reveal_ready', 'game_results', 'guide_results',
                     'question_answered', 'partner_reacted', 'partner_mood', 'mood_reply')
          and public.recently_active(o.user_id)));
  get diagnostics v_k = row_count; v_n := v_n + v_k;

  -- 3. Bundling: one "your turn" and one "results" push per sitting. A
  --    second one inside 45 minutes waits in the inbox, unless you have
  --    been in the app since the first (then it is news again).
  update notification_outbox o set sent_at = now(), claimed_until = null, delivery_status = 'skipped_bundled'
  where o.sent_at is null and o.deliver_after <= now()
    and o.kind in ('partner_answered', 'game_turn', 'guide_turn', 'question_answered',
                   'reveal_ready', 'game_results', 'guide_results')
    and exists (
      select 1 from notification_outbox p
      where p.user_id = o.user_id and p.id <> o.id and p.delivery_status = 'sent'
        and p.sent_at > now() - interval '45 minutes'
        and (case when p.kind in ('reveal_ready', 'game_results', 'guide_results') then 'results' else 'turn' end)
          = (case when o.kind in ('reveal_ready', 'game_results', 'guide_results') then 'results' else 'turn' end)
        and not public.recently_active(o.user_id, now() - p.sent_at));
  get diagnostics v_k = row_count; v_n := v_n + v_k;

  -- 4. The daily budget for everything that is not "someone did something
  --    for you": at most three medium/low pushes a day, one of them low.
  --    Rows that are due together count against each other (earlier first).
  for r in
    select o.id, o.user_id, o.couple_id, public.push_tier(o.kind) as tier,
           count(*) over (partition by o.user_id order by o.created_at, o.id) - 1 as ahead,
           count(*) filter (where public.push_tier(o.kind) = 'low')
             over (partition by o.user_id order by o.created_at, o.id) as low_upto
    from notification_outbox o
    where o.sent_at is null and o.deliver_after <= now() and public.push_tier(o.kind) in ('medium', 'low')
    order by o.created_at, o.id
  loop
    if public.pushes_today(r.user_id, r.couple_id, array['medium', 'low']) + r.ahead >= 3
       or (r.tier = 'low' and public.pushes_today(r.user_id, r.couple_id, array['low']) + r.low_upto - 1 >= 1) then
      update notification_outbox set sent_at = now(), claimed_until = null, delivery_status = 'skipped_budget'
      where id = r.id;
      v_n := v_n + 1;
    end if;
  end loop;
  return v_n;
end $$;
revoke all on function public.apply_push_budget() from public, anon, authenticated;

alter function public.claim_notifications(integer) rename to claim_notifications_v108;
revoke all on function public.claim_notifications_v108(integer) from public, anon, authenticated;
create function public.claim_notifications(p_limit integer default 100)
returns table(id bigint, user_id uuid, kind text, ref_id uuid, partner_name text, tokens jsonb,
              target_type text, target_id uuid, group_key text, bundle_count integer, couple_id uuid, event_at timestamptz,
              activity_id uuid, question_id text, couple_day date, resource_type text, resource_id uuid)
language plpgsql security definer set search_path = public as $$
begin
  perform public.apply_push_budget();
  return query select * from public.claim_notifications_v108(p_limit);
end $$;
revoke all on function public.claim_notifications(integer) from public, anon, authenticated;
grant execute on function public.claim_notifications(integer) to service_role;

-- The hourly scheduler: the ritual reminder at your own hour (the hour you
-- usually answer, unless you chose one), at most one a day; and, at the
-- same hour, one reminder of tonight's topics.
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
   if exists(select 1 from talk_topics t where t.couple_id=r.id and t.talked_at is null and t.day>=v_day-1) then
    perform public.enqueue_notification(r.user_id,'talk_reminder',null,'talk-reminder:'||r.id||':'||v_day);
    v_added:=v_added+1;
   end if;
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

-- ─── 7. Measurement (names only; no mood, note or topic content) ───────────

alter table public.analytics_events drop constraint if exists analytics_events_name_check;
alter table public.analytics_events add constraint analytics_events_name_check check (name in (
  'onboarding_started', 'onboarding_completed', 'partner_invite_created', 'partner_invite_shared',
  'partner_connected', 'daily_activity_opened', 'activity_answered', 'reveal_completed', 'reaction_added',
  'game_started', 'game_completed', 'memory_created', 'premium_viewed', 'purchase_started',
  'purchase_completed', 'purchase_cancelled', 'purchase_restored', 'notification_opened', 'date_idea_saved',
  'guide_started', 'guide_completed', 'item_saved', 'question_asked', 'theme_opened', 'insights_viewed',
  'today_question_opened', 'today_question_answered', 'today_quiz_opened', 'today_quiz_completed',
  'today_game_opened', 'today_game_completed', 'explore_activity_opened', 'discussion_message_sent',
  'round_item_answered', 'round_item_skipped', 'round_completed', 'memory_comment_sent', 'reaction_removed',
  'timeline_opened', 'discuss_opened',
  'starter_question_viewed', 'starter_answer_submitted', 'invite_link_opened', 'first_open_with_invite',
  'waiting_room_viewed', 'pair_completed', 'joint_reveal', 'first_joint_reveal',
  'notification_permission_prompted', 'notification_permission_result', 'deep_link_landed',
  'widget_added', 'widget_tapped', 'rhythm_day_completed', 'rhythm_repaired', 'rhythm_paused',
  'question_skipped', 'content_not_for_us', 'why_this_question_opened', 'safety_screen_opened',
  'paywall_viewed', 'trial_started', 'purchase_verified', 'share_card_created', 'share_card_shared',
  'unpair_completed', 'account_deleted', 'content_reported', 'partner_blocked',
  -- 1.0.9
  'mood_set', 'mood_replied', 'talk_topic_marked', 'talk_topic_done', 'answer_note_added',
  'together_seen', 'together_reveal', 'deep_time_opened', 'konus_pin_opened'));

commit;
