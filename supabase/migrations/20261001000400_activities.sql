-- Activities engine: daily question + every game round share one model.
--
--   activities      — a daily question (kind = 'daily', one item) or a game
--                     session (kind = 'game', N items).
--   activity_items  — one prompt both partners answer. The question is
--                     snapshotted so history stays intact if content changes
--                     or premium lapses.
--   answers         — one row per partner per item: their own answer
--                     (`value`) and optionally a guess of the partner's answer
--                     (`prediction`).
--
-- THE REVEAL RULE (enforced by RLS, not by the app):
--   A partner's answer row is visible only once both active members of the
--   couple have answered that item. Before that, the API returns only your
--   own row, and status RPCs expose booleans, never content.
--   Answers are immutable after reveal so nobody can edit after seeing.

create extension if not exists pg_trgm with schema extensions;

create type public.activity_kind as enum ('daily', 'game');
create type public.reaction_kind as enum ('heart', 'me_too', 'didnt_know', 'lets_talk');
create type public.prediction_verdict as enum ('exact', 'close', 'miss');

create table public.activities (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  kind public.activity_kind not null,
  game_type_id text references public.game_types (id),
  pack_id text references public.content_packs (id),
  day date,
  client_id uuid unique,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  check ((kind = 'daily') = (day is not null)),
  check ((kind = 'game') = (game_type_id is not null))
);

create unique index activities_one_daily_per_day on public.activities (couple_id, day) where kind = 'daily';
create index activities_couple_created on public.activities (couple_id, created_at desc);

create table public.activity_items (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.activities (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  position smallint not null default 0,
  question_id text references public.questions (id) on delete set null,
  pack_id text,
  format public.answer_format not null,
  mode public.compare_mode not null,
  allow_prediction boolean not null default false,
  prompt jsonb not null,
  options jsonb,
  scale_labels jsonb,
  tone public.tone not null default 'light',
  revealed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (activity_id, position)
);

create index activity_items_couple on public.activity_items (couple_id, created_at desc);
create index activity_items_revealed on public.activity_items (couple_id, revealed_at desc) where revealed_at is not null;
create index activity_items_question on public.activity_items (couple_id, question_id);

create table public.answers (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.activity_items (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  value jsonb not null,
  prediction jsonb,
  client_id uuid not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (item_id, user_id)
);

create index answers_couple_user on public.answers (couple_id, user_id);

create table public.item_views (
  item_id uuid not null references public.activity_items (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  opened_at timestamptz not null default now(),
  primary key (item_id, user_id)
);

create table public.reactions (
  item_id uuid not null references public.activity_items (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  kind public.reaction_kind,
  note text check (note is null or char_length(note) between 1 and 280),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (item_id, user_id),
  check (kind is not null or note is not null)
);

-- Free-text predictions are judged by the person who was predicted.
create table public.prediction_verdicts (
  item_id uuid not null references public.activity_items (id) on delete cascade,
  predictor_id uuid not null references auth.users (id) on delete cascade,
  judge_id uuid not null references auth.users (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  verdict public.prediction_verdict not null,
  created_at timestamptz not null default now(),
  primary key (item_id, predictor_id)
);

-- ─────────────────────────────────────────────────────────────────────────────
-- Reveal predicate
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.item_answer_count(p_item uuid) returns integer
language sql stable security definer set search_path = public as $$
  select count(*)::int
  from answers a
  join couple_members m on m.couple_id = a.couple_id and m.user_id = a.user_id and m.left_at is null
  where a.item_id = p_item
$$;

-- Answers only for the caller's own couple, so it is no oracle for the
-- reveal state of other couples' items.
create or replace function public.is_item_revealed(p_item uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from activity_items i where i.id = p_item and public.is_couple_member(i.couple_id))
    and public.item_answer_count(p_item) >= 2
$$;
revoke execute on function public.item_answer_count(uuid) from public, anon, authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- RLS
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.activities enable row level security;
alter table public.activity_items enable row level security;
alter table public.answers enable row level security;
alter table public.item_views enable row level security;
alter table public.reactions enable row level security;
alter table public.prediction_verdicts enable row level security;

create policy activities_read on public.activities for select to authenticated
  using (public.is_couple_member(couple_id));
create policy items_read on public.activity_items for select to authenticated
  using (public.is_couple_member(couple_id));
create policy answers_read on public.answers for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (user_id = auth.uid() or public.is_item_revealed(item_id))
  );
create policy item_views_read on public.item_views for select to authenticated
  using (public.is_couple_member(couple_id));
create policy reactions_read on public.reactions for select to authenticated
  using (public.is_couple_member(couple_id) and public.is_item_revealed(item_id));
create policy verdicts_read on public.prediction_verdicts for select to authenticated
  using (public.is_couple_member(couple_id));

-- All writes go through the RPCs below.
revoke all on public.activities, public.activity_items, public.answers, public.item_views,
  public.reactions, public.prediction_verdicts from anon;
revoke insert, update, delete on public.activities, public.activity_items, public.answers,
  public.item_views, public.reactions, public.prediction_verdicts from authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- Validation (strict: this is a security boundary)
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.normalize_answer(
  p_format public.answer_format, p_options jsonb, p_value jsonb
) returns jsonb
language plpgsql immutable as $$
declare
  v_text text;
  v_num numeric;
begin
  -- Missing keys yield NULL, and `NULL <> 'string'` is not true, so every
  -- check coalesces: an empty `{}` must never count as an answer (it would
  -- trigger the reveal without the person answering).
  if p_value is null or jsonb_typeof(p_value) <> 'object' then
    raise exception 'invalid_answer' using errcode = '22023';
  end if;
  case p_format
    when 'text' then
      if coalesce(jsonb_typeof(p_value -> 'text'), '') <> 'string' then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      v_text := btrim(regexp_replace(p_value ->> 'text', '[\u0000-\u0008\u000B\u000C\u000E-\u001F]', '', 'g'));
      if coalesce(char_length(v_text), 0) < 1 or char_length(v_text) > 1000 then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('text', v_text);
    when 'choice', 'binary' then
      if coalesce(jsonb_typeof(p_value -> 'choice'), '') <> 'string' or not exists (
        select 1 from jsonb_array_elements(p_options) o where o ->> 'id' = p_value ->> 'choice'
      ) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('choice', p_value ->> 'choice');
    when 'scale' then
      if coalesce(jsonb_typeof(p_value -> 'scale'), '') <> 'number' then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      v_num := (p_value ->> 'scale')::numeric;
      if v_num < 1 or v_num > 5 or v_num <> trunc(v_num) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('scale', v_num::int);
    when 'who' then
      if coalesce(p_value ->> 'who', '') not in ('me', 'partner') then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('who', p_value ->> 'who');
  end case;
end $$;

-- Item status for the caller: booleans only, never answer content.
create or replace function public.item_status(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'item_id', i.id,
    'my_answered', exists (select 1 from answers a where a.item_id = i.id and a.user_id = auth.uid()),
    'partner_answered', exists (
      select 1 from answers a where a.item_id = i.id and a.user_id = public.partner_id()
    ),
    'revealed', public.is_item_revealed(i.id),
    'revealed_at', i.revealed_at,
    'my_opened', exists (select 1 from item_views v where v.item_id = i.id and v.user_id = auth.uid()),
    'partner_opened', exists (select 1 from item_views v where v.item_id = i.id and v.user_id = public.partner_id())
  )
  from activity_items i
  where i.id = p_item and public.is_couple_member(i.couple_id)
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Item creation helpers
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.add_item(
  p_activity uuid, p_couple uuid, p_position int, p_question text, p_mode public.compare_mode, p_allow_prediction boolean
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
    allow_prediction, prompt, options, scale_labels, tone)
  select p_activity, p_couple, p_position, q.id, q.pack_id, q.format, p_mode,
    p_allow_prediction and q.format <> 'who', q.prompt, q.options, q.scale_labels, q.tone
  from questions q where q.id = p_question
  returning id into v_id;
  return v_id;
end $$;

create or replace function public.couple_day(p_couple uuid) returns date
language sql stable security definer set search_path = public as $$
  select (now() at time zone coalesce((select timezone from couples where id = p_couple), 'Europe/Istanbul'))::date
$$;

create or replace function public.pick_daily_question(p_couple uuid) returns text
language sql stable security definer set search_path = public as $$
  with eligible as (
    select q.id, q.daily_rank
    from questions q
    join content_packs p on p.id = q.pack_id
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
      and (not p.is_premium or public.couple_is_premium(p_couple))
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
  ), usage as (
    select i.question_id, max(i.created_at) as last_used
    from activity_items i join activities a on a.id = i.activity_id
    where a.couple_id = p_couple and a.kind = 'daily'
    group by i.question_id
  )
  select e.id from eligible e left join usage u on u.question_id = e.id
  order by u.last_used nulls first, e.daily_rank, e.id
  limit 1
$$;

create or replace function public.ensure_daily(p_couple uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_day date := public.couple_day(p_couple);
  v_activity uuid;
  v_question text;
begin
  select id into v_activity from activities where couple_id = p_couple and kind = 'daily' and day = v_day;
  if v_activity is not null then
    return v_activity;
  end if;
  v_question := public.pick_daily_question(p_couple);
  if v_question is null then
    return null;
  end if;
  insert into activities (couple_id, kind, day, pack_id)
  values (p_couple, 'daily', v_day, (select pack_id from questions where id = v_question))
  on conflict (couple_id, day) where kind = 'daily' do nothing
  returning id into v_activity;
  if v_activity is null then
    -- A concurrent request created it first.
    select id into v_activity from activities where couple_id = p_couple and kind = 'daily' and day = v_day;
    return v_activity;
  end if;
  perform public.add_item(v_activity, p_couple, 0, v_question, 'match', true);
  return v_activity;
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Today: everything the Today screen needs in one round trip.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.get_today(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid;
  v_activity uuid;
  v_item activity_items;
  v_partner uuid;
  v_open integer;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(p_timezone);
  v_partner := public.partner_id();
  v_activity := public.ensure_daily(v_couple);
  select * into v_item from activity_items where activity_id = v_activity and position = 0;

  -- Same window as open_items(): earlier days only, so the count does not
  -- depend on whether today has an item (`i.id <> NULL` used to zero it).
  select count(*) into v_open
  from activity_items i join activities a on a.id = i.activity_id
  where a.couple_id = v_couple and a.kind = 'daily'
    and i.revealed_at is null
    and a.day < public.couple_day(v_couple)
    and a.day >= public.couple_day(v_couple) - 30;

  return jsonb_build_object(
    'couple', (
      select jsonb_build_object(
        'id', c.id, 'status', c.status, 'relationship_start', c.relationship_start,
        'connected_at', c.connected_at, 'timezone', c.timezone, 'long_distance', c.long_distance,
        'day', public.couple_day(c.id)
      ) from couples c where c.id = v_couple
    ),
    'me', (select jsonb_build_object('id', p.id, 'display_name', p.display_name, 'avatar_path', p.avatar_path)
           from profiles p where p.id = v_uid),
    'partner', (select jsonb_build_object('id', p.id, 'display_name', p.display_name, 'avatar_path', p.avatar_path)
                from profiles p where p.id = v_partner),
    'item', case when v_item.id is null then null else
      jsonb_build_object(
        'id', v_item.id, 'activity_id', v_item.activity_id, 'format', v_item.format, 'mode', v_item.mode,
        'allow_prediction', v_item.allow_prediction, 'prompt', v_item.prompt, 'options', v_item.options,
        'scale_labels', v_item.scale_labels, 'tone', v_item.tone, 'pack_id', v_item.pack_id
      ) || public.item_status(v_item.id)
    end,
    'open_count', v_open
  );
end $$;

-- Daily questions from the last 30 days that are not yet revealed. Never
-- framed as "missed"; they simply stay answerable.
create or replace function public.open_items() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(
    jsonb_build_object('id', i.id, 'day', a.day, 'prompt', i.prompt, 'format', i.format, 'tone', i.tone,
      'pack_id', i.pack_id, 'options', i.options, 'scale_labels', i.scale_labels,
      'allow_prediction', i.allow_prediction, 'mode', i.mode, 'activity_id', a.id)
      || public.item_status(i.id)
    order by a.day desc), '[]'::jsonb)
  from activity_items i join activities a on a.id = i.activity_id
  where a.couple_id = public.my_couple_id() and a.kind = 'daily' and i.revealed_at is null
    and a.day < public.couple_day(a.couple_id)
    and a.day >= public.couple_day(a.couple_id) - 30
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Answer submission
-- ─────────────────────────────────────────────────────────────────────────────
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
    if v_existing.user_id <> v_uid then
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
  if v_item.mode = 'predict' and v_prediction is null then
    raise exception 'prediction_required' using errcode = '22023';
  end if;

  if v_item.revealed_at is not null or public.is_item_revealed(v_item.id) then
    raise exception 'already_revealed' using errcode = 'P0001';
  end if;

  insert into answers (item_id, couple_id, user_id, value, prediction, client_id)
  values (v_item.id, v_item.couple_id, v_uid, v_value, v_prediction, v_client)
  on conflict (item_id, user_id) do update
    set value = excluded.value, prediction = excluded.prediction,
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

-- Notification hooks; real implementations live in the notifications migration.
create or replace function public.notify_partner(p_kind text, p_item uuid) returns void
language plpgsql security definer set search_path = public as $$ begin end $$;
create or replace function public.notify_user(p_user uuid, p_kind text, p_item uuid, p_silent boolean) returns void
language plpgsql security definer set search_path = public as $$ begin end $$;

create or replace function public.mark_opened(p_item uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_item activity_items;
begin
  select * into v_item from activity_items where id = p_item;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) or not public.is_item_revealed(p_item) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  insert into item_views (item_id, user_id, couple_id) values (p_item, auth.uid(), v_item.couple_id)
  on conflict do nothing;
end $$;

create or replace function public.react(p_item uuid, p_kind public.reaction_kind, p_note text default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_item activity_items;
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
begin
  select * into v_item from activity_items where id = p_item;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) or not public.is_item_revealed(p_item) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_note is not null and char_length(v_note) > 280 then
    raise exception 'invalid_answer' using errcode = '22023';
  end if;
  if p_kind is null and v_note is null then
    delete from reactions where item_id = p_item and user_id = auth.uid();
    return;
  end if;
  insert into reactions (item_id, user_id, couple_id, kind, note)
  values (p_item, auth.uid(), v_item.couple_id, p_kind, v_note)
  on conflict (item_id, user_id) do update set kind = excluded.kind, note = excluded.note, updated_at = now();
  perform public.notify_partner('partner_reacted', p_item);
end $$;

-- The predicted person judges a free-text guess about them.
create or replace function public.judge_prediction(p_item uuid, p_verdict public.prediction_verdict) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_item activity_items;
  v_partner uuid := public.partner_id();
begin
  select * into v_item from activity_items where id = p_item;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) or not public.is_item_revealed(p_item)
     or v_partner is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_item.format <> 'text' or not exists (
    select 1 from answers where item_id = p_item and user_id = v_partner and prediction is not null
  ) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  insert into prediction_verdicts (item_id, predictor_id, judge_id, couple_id, verdict)
  values (p_item, v_partner, auth.uid(), v_item.couple_id, p_verdict)
  on conflict (item_id, predictor_id) do update set verdict = excluded.verdict, created_at = now();
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Outcomes (computed only for revealed items, relative to the caller)
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.prediction_result(
  p_format public.answer_format, p_guess jsonb, p_actual jsonb, p_verdict public.prediction_verdict
) returns text
language sql immutable as $$
  select case
    when p_guess is null then null
    when p_format = 'text' then coalesce(
      case p_verdict when 'exact' then 'hit' when 'close' then 'close' when 'miss' then 'miss' end, 'pending')
    when p_format = 'scale' then case abs((p_guess ->> 'scale')::int - (p_actual ->> 'scale')::int)
      when 0 then 'hit' when 1 then 'close' else 'miss' end
    when p_guess = p_actual then 'hit'
    else 'miss'
  end
$$;

create or replace function public.item_outcome(p_item uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_item activity_items;
  v_me answers;
  v_partner answers;
  v_my_verdict prediction_verdict;
  v_their_verdict prediction_verdict;
  v_same boolean;
  v_hint real;
  v_partner_hint real;
begin
  select * into v_item from activity_items where id = p_item;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) or not public.is_item_revealed(p_item) then
    return null;
  end if;
  select * into v_me from answers where item_id = p_item and user_id = auth.uid();
  select * into v_partner from answers where item_id = p_item and user_id = public.partner_id();
  select verdict into v_my_verdict from prediction_verdicts where item_id = p_item and predictor_id = auth.uid();
  select verdict into v_their_verdict from prediction_verdicts where item_id = p_item and predictor_id = v_partner.user_id;

  v_same := case
    when v_item.format = 'text' then null
    when v_item.mode = 'who' then (v_me.value ->> 'who') <> (v_partner.value ->> 'who')
    else v_me.value = v_partner.value
  end;

  -- Lexical similarity only. Shown as an "approximate" hint, never a score.
  -- Mine: my guess vs their answer (while they judge it). Partner's: their
  -- guess about me vs my answer (shown next to my own verdict buttons).
  -- Both texts are already visible to the caller once revealed.
  if v_item.format = 'text' and v_me.prediction is not null then
    v_hint := extensions.similarity(lower(v_me.prediction ->> 'text'), lower(v_partner.value ->> 'text'));
  end if;
  if v_item.format = 'text' and v_partner.prediction is not null then
    v_partner_hint := extensions.similarity(lower(v_partner.prediction ->> 'text'), lower(v_me.value ->> 'text'));
  end if;

  return jsonb_build_object(
    'item_id', p_item,
    'same', v_same,
    'my_prediction', public.prediction_result(v_item.format, v_me.prediction, v_partner.value, v_my_verdict),
    'partner_prediction', public.prediction_result(v_item.format, v_partner.prediction, v_me.value, v_their_verdict),
    'my_prediction_similarity', v_hint,
    'partner_prediction_similarity', v_partner_hint
  );
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Games
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.free_games_per_day() returns integer
language sql immutable as $$ select 2 $$;

create or replace function public.start_game(p_game_type text, p_pack text default null, p_client_id uuid default null)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_game game_types;
  v_pack content_packs;
  v_activity uuid;
  v_premium boolean;
  v_pos integer := 0;
  v_q record;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_client_id is not null then
    select id into v_activity from activities where client_id = p_client_id and couple_id = v_couple;
    if v_activity is not null then
      return v_activity;
    end if;
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  select * into v_game from game_types where id = p_game_type and is_active;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_premium := public.couple_is_premium(v_couple);
  if p_pack is not null then
    select * into v_pack from content_packs where id = p_pack and is_active;
    if v_pack.id is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    if v_pack.is_premium and not v_premium then
      raise exception 'premium_required' using errcode = 'P0001';
    end if;
    if v_pack.tone = 'flirty' and not public.couple_allows_flirty(v_couple) then
      raise exception 'tone_not_enabled' using errcode = 'P0001';
    end if;
  end if;
  if not v_premium and (
    select count(*) from activities
    where couple_id = v_couple and kind = 'game'
      and (created_at at time zone (select timezone from couples where id = v_couple))::date = public.couple_day(v_couple)
  ) >= public.free_games_per_day() then
    raise exception 'free_limit_reached' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, game_type_id, pack_id, client_id, created_by)
  values (v_couple, 'game', v_game.id, p_pack, p_client_id, v_uid)
  returning id into v_activity;

  for v_q in
    select q.id
    from questions q join content_packs p on p.id = q.pack_id
    left join lateral (
      select count(*) as uses, max(i.created_at) as last_used
      from activity_items i where i.couple_id = v_couple and i.question_id = q.id
    ) u on true
    where q.is_active and p.is_active and q.game_type_id = v_game.id
      and (p_pack is null or q.pack_id = p_pack)
      and (not p.is_premium or v_premium)
      and (q.tone <> 'flirty' or public.couple_allows_flirty(v_couple))
    order by u.uses, u.last_used nulls first, random()
    limit v_game.round_size
  loop
    perform public.add_item(v_activity, v_couple, v_pos, v_q.id, v_game.mode, v_game.mode = 'predict');
    v_pos := v_pos + 1;
  end loop;

  if v_pos = 0 then
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  perform public.notify_partner('game_started', (select id from activity_items where activity_id = v_activity and position = 0));
  return v_activity;
end $$;

-- A session with per-item status and, once revealed, outcomes.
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
    'items', (
      select coalesce(jsonb_agg(
        jsonb_build_object('id', i.id, 'position', i.position, 'format', i.format, 'mode', i.mode,
          'allow_prediction', i.allow_prediction, 'prompt', i.prompt, 'options', i.options,
          'scale_labels', i.scale_labels, 'tone', i.tone, 'pack_id', i.pack_id,
          'outcome', public.item_outcome(i.id))
        || public.item_status(i.id)
        order by i.position), '[]'::jsonb)
      from activity_items i where i.activity_id = v_activity.id
    )
  );
end $$;

-- Game sessions for the Play tab: in progress first, then recent results.
create or replace function public.list_sessions(p_limit integer default 20) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(s order by (s ->> 'completed_at') is not null, s ->> 'created_at' desc), '[]'::jsonb)
  from (
    select jsonb_build_object(
      'id', a.id, 'game_type_id', a.game_type_id, 'pack_id', a.pack_id, 'created_at', a.created_at,
      'completed_at', a.completed_at, 'created_by_me', a.created_by = auth.uid(),
      'total', (select count(*) from activity_items i where i.activity_id = a.id),
      'my_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                       where i.activity_id = a.id and x.user_id = auth.uid()),
      'partner_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                       where i.activity_id = a.id and x.user_id = public.partner_id())
    ) as s
    from activities a
    where a.couple_id = public.my_couple_id() and a.kind = 'game'
    order by a.created_at desc
    limit least(greatest(p_limit, 1), 50)
  ) t
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Carry-over on joining (replaces the placeholder from the core migration)
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.carry_over_solo_answers(p_from uuid, p_to uuid, p_user uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_day date := public.couple_day(p_to);
  v_from_activity uuid;
  v_to_activity uuid;
  v_from_item activity_items;
  v_to_item activity_items;
begin
  select id into v_from_activity from activities where couple_id = p_from and kind = 'daily' and day = v_day;
  if v_from_activity is null then
    return;
  end if;
  select * into v_from_item from activity_items where activity_id = v_from_activity and position = 0;
  select id into v_to_activity from activities where couple_id = p_to and kind = 'daily' and day = v_day;
  if v_to_activity is null then
    -- The shared space has no question yet today: bring the joiner's over.
    update activities set couple_id = p_to where id = v_from_activity;
    update activity_items set couple_id = p_to where activity_id = v_from_activity;
    update answers set couple_id = p_to where item_id = v_from_item.id and user_id = p_user;
    return;
  end if;
  select * into v_to_item from activity_items where activity_id = v_to_activity and position = 0;
  if v_to_item.question_id = v_from_item.question_id
     and not exists (select 1 from answers where item_id = v_to_item.id and user_id = p_user) then
    update answers set item_id = v_to_item.id, couple_id = p_to
    where item_id = v_from_item.id and user_id = p_user;
    if (select count(*) from answers where item_id = v_to_item.id) >= 2 then
      update activity_items set revealed_at = now() where id = v_to_item.id;
      update activities set completed_at = now() where id = v_to_activity;
    end if;
  end if;
end $$;

revoke execute on function public.carry_over_solo_answers(uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.add_item(uuid, uuid, int, text, public.compare_mode, boolean) from public, anon, authenticated;
revoke execute on function public.ensure_daily(uuid) from public, anon, authenticated;
revoke execute on function public.pick_daily_question(uuid) from public, anon, authenticated;
revoke execute on function public.couple_day(uuid) from public, anon, authenticated;
revoke execute on function public.notify_partner(text, uuid) from public, anon, authenticated;
revoke execute on function public.notify_user(uuid, text, uuid, boolean) from public, anon, authenticated;
revoke execute on all functions in schema public from anon;
