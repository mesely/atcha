-- Atcha HS 1.1 — Bu Ay Biz (the monthly review) and its Kartpostal.
--
-- A couple looks back at a calendar month together: each partner answers a
-- few things alone, the answers open side by side once BOTH have finished, they
-- choose one thing to talk about (off the phone), each taps "Konuştuk" for
-- themselves, and the month ends as a sealed postcard.
--
-- Everything is RPC-only (RLS on, every grant revoked), like the time capsule:
--   * a partner's answers are returned only after both submitted (revealed_at),
--     and only for items BOTH answered and shared (reciprocal disclosure; a
--     skipped or private item never appears, and nothing says who skipped);
--   * "done" sets only your own done_at; the partner's is never returned, you
--     learn it only when the card is sealed (both done);
--   * the window is the LAST FIVE DAYS of a month plus two days of grace, in
--     Turkey's civil time (Europe/Istanbul). It gates writing private answers;
--     the conversation step and the card are never time-limited.
-- Item keys, kinds and option counts are mirrored from the Dart canonical list
-- (lib/features/monthly_review/domain/review_items.dart); a unit test compares
-- the two.
begin;

-- ─── the fixed list of items ────────────────────────────────────────────────
create table if not exists public.monthly_review_items (
  key text primary key,
  kind text not null check (kind in ('heart', 'text', 'choice')),
  options smallint not null default 0 check (options between 0 and 9),
  phase text not null check (phase in ('before', 'after')),
  max_chars smallint not null default 500 check (max_chars between 1 and 500),
  check ((kind = 'choice') = (options > 0))
);
alter table public.monthly_review_items enable row level security;
revoke all on public.monthly_review_items from anon, authenticated;

insert into public.monthly_review_items (key, kind, options, phase, max_chars) values
  ('rsp_02', 'heart', 0, 'before', 500), ('rsp_04', 'heart', 0, 'before', 500), ('rsp_08', 'choice', 5, 'before', 500),
  ('apr_01', 'heart', 0, 'before', 500), ('apr_03', 'text', 0, 'before', 500), ('apr_04', 'text', 0, 'before', 500),
  ('tme_01', 'heart', 0, 'before', 500), ('tme_02', 'heart', 0, 'before', 500), ('tme_03', 'text', 0, 'before', 500),
  ('tme_04', 'choice', 4, 'before', 500),
  ('sup_01', 'heart', 0, 'before', 500), ('sup_03', 'choice', 5, 'before', 500), ('sup_04', 'text', 0, 'before', 500),
  ('rep_01', 'heart', 0, 'before', 500), ('rep_05', 'heart', 0, 'before', 500), ('rep_09', 'text', 0, 'before', 500),
  ('aff_01', 'heart', 0, 'before', 500), ('aff_03', 'choice', 5, 'before', 500),
  ('aut_01', 'heart', 0, 'before', 500), ('aut_02', 'choice', 3, 'before', 500),
  ('lod_01', 'heart', 0, 'before', 500),
  ('ext_02', 'choice', 6, 'before', 500), ('ext_03', 'heart', 0, 'before', 500), ('ext_07', 'heart', 0, 'before', 500),
  ('dig_01', 'heart', 0, 'before', 500),
  ('fut_01', 'heart', 0, 'before', 500), ('fut_04', 'choice', 5, 'before', 500), ('fut_07', 'text', 0, 'before', 500),
  ('ply_02', 'text', 0, 'before', 500),
  ('opn_01', 'text', 0, 'before', 40), ('opn_02', 'text', 0, 'before', 500), ('opn_04', 'text', 0, 'before', 500),
  ('opn_12', 'text', 0, 'after', 160), ('opn_13', 'text', 0, 'after', 160),
  ('ctx_01', 'heart', 0, 'before', 500), ('ctx_04', 'heart', 0, 'before', 500), ('ctx_07', 'heart', 0, 'before', 500)
on conflict (key) do update
  set kind = excluded.kind, options = excluded.options, phase = excluded.phase, max_chars = excluded.max_chars;

-- ─── the reviews ────────────────────────────────────────────────────────────
-- One per couple and month. `plan` is the ordered list of items both partners
-- answer; the FIRST partner to start fixes it (so the two always see the same
-- items), later starts read it back.
create table if not exists public.monthly_reviews (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  month date not null check (month = date_trunc('month', month)::date),
  plan text[] not null check (cardinality(plan) between 3 and 10),
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  revealed_at timestamptz,
  topic_key text check (topic_key is null or topic_key = 'none' or topic_key ~ '^[a-z]{3}_[0-9]{2}$'),
  topic_by uuid references auth.users (id) on delete set null,
  topic_at timestamptz,
  unique (couple_id, month)
);
alter table public.monthly_reviews enable row level security;
revoke all on public.monthly_reviews from anon, authenticated;

-- Each partner's own progress: submitted (answers locked, sealed) and done
-- ("Konuştuk"). Never readable by the other partner.
create table if not exists public.monthly_review_members (
  review_id uuid not null references public.monthly_reviews (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  submitted_at timestamptz,
  done_at timestamptz,
  primary key (review_id, user_id)
);
alter table public.monthly_review_members enable row level security;
revoke all on public.monthly_review_members from anon, authenticated;

-- Sealed answers. A skipped item is a row with no value (so "steps passed" is
-- the same count whether an item was answered or skipped). `shared` false:
-- answered but kept to yourself. `starred`: "Bunu konuşmak isterim".
create table if not exists public.monthly_review_answers (
  review_id uuid not null references public.monthly_reviews (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  item_key text not null references public.monthly_review_items (key),
  skipped boolean not null default false,
  heart smallint check (heart between 0 and 5),
  body text check (body is null or char_length(body) between 1 and 500),
  choice smallint check (choice between 0 and 8),
  shared boolean not null default true,
  starred boolean not null default false,
  answered_at timestamptz not null default now(),
  primary key (review_id, user_id, item_key),
  check (num_nonnulls(heart, body, choice) = case when skipped then 0 else 1 end)
);
alter table public.monthly_review_answers enable row level security;
revoke all on public.monthly_review_answers from anon, authenticated;

-- The artifact: created when both have submitted (the answers opened), sealed
-- when both are done. Holds no words: those stay in the answers (KVKK export,
-- consent per answer).
create table if not exists public.monthly_cards (
  id uuid primary key default gen_random_uuid(),
  review_id uuid not null unique references public.monthly_reviews (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  month date not null,
  scene text not null,
  created_at timestamptz not null default now(),
  sealed_at timestamptz,
  unique (couple_id, month)
);
create index if not exists monthly_cards_couple on public.monthly_cards (couple_id, month desc);
alter table public.monthly_cards enable row level security;
revoke all on public.monthly_cards from anon, authenticated;

-- ─── time and the window ────────────────────────────────────────────────────
-- Tests move the clock with `set_config('atcha.monthly_now', '<timestamptz>', false)`.
-- The function is not callable by clients, and a client cannot set a setting.
create or replace function public.monthly_review_now() returns timestamptz
language sql stable set search_path = public as $$
  select coalesce(nullif(current_setting('atcha.monthly_now', true), '')::timestamptz, now())
$$;

-- The review window at an instant, in Turkey's civil time: the last five days
-- of a month (open), the first two days of the next (grace, for the month that
-- just ended), otherwise none. Mirrors ReviewWindow.of in Dart.
create or replace function public.monthly_review_window_at(p_now timestamptz) returns jsonb
language plpgsql stable set search_path = public as $$
declare
  t timestamp := p_now at time zone 'Europe/Istanbul';
  last_day int := extract(day from (date_trunc('month', t) + interval '1 month - 1 day'))::int;
  dom int := extract(day from t)::int;
  left_days int := last_day - dom + 1;
begin
  if left_days <= 5 then
    return jsonb_build_object('phase', 'open', 'month', date_trunc('month', t)::date, 'days_left', left_days);
  elsif dom <= 2 then
    return jsonb_build_object('phase', 'grace', 'month', (date_trunc('month', t) - interval '1 month')::date,
                              'days_left', 3 - dom);
  end if;
  return jsonb_build_object('phase', 'none', 'month', null, 'days_left', 0);
end $$;

create or replace function public.monthly_review_in_window(p_month date) returns boolean
language sql stable set search_path = public as $$
  select (w ->> 'phase') in ('open', 'grace') and (w ->> 'month')::date = p_month
  from (select public.monthly_review_window_at(public.monthly_review_now()) as w) x
$$;

-- One scene of the pair per calendar month (the 34 AtchaLove scenes; keep in
-- step with monthScenes in Dart).
create or replace function public.monthly_review_scene(p_month date) returns text
language sql immutable set search_path = public as $$
  select (array['blanket', 'forehead', 'kitchen', 'chase', 'earbuds', 'dance',
                'stars', 'walk', 'picnic', 'lying', 'umbrella', 'spoon'])[extract(month from p_month)::int]
$$;

-- ─── the state as one person sees it ────────────────────────────────────────
-- The only reader. Never returns the partner's answers before both submitted,
-- never an item either of you did not share, never the partner's done.
create or replace function public.monthly_review_json(p_couple uuid, p_uid uuid, p_month date) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  r monthly_reviews;
  v_me monthly_review_members;
  v_other uuid;
  v_card monthly_cards;
  v_window jsonb := public.monthly_review_window_at(public.monthly_review_now());
  v_revealed boolean;
  v_sealed boolean;
  v_partner jsonb := null;
  v_mine jsonb;
  v_their_rows jsonb := null;
begin
  select * into r from monthly_reviews where couple_id = p_couple and month = p_month;
  if r.id is null then
    return jsonb_build_object('month', p_month, 'window', v_window, 'exists', false);
  end if;
  select * into v_me from monthly_review_members where review_id = r.id and user_id = p_uid;
  select m.user_id into v_other from couple_members m
    where m.couple_id = p_couple and m.user_id <> p_uid and m.left_at is null;
  select * into v_card from monthly_cards where review_id = r.id;
  v_revealed := r.revealed_at is not null;
  v_sealed := v_card.id is not null and v_card.sealed_at is not null;

  select coalesce(jsonb_agg(jsonb_build_object(
      'key', a.item_key, 'skipped', a.skipped, 'heart', a.heart, 'body', a.body, 'choice', a.choice,
      'shared', a.shared, 'starred', a.starred) order by a.answered_at, a.item_key), '[]'::jsonb)
    into v_mine
    from monthly_review_answers a where a.review_id = r.id and a.user_id = p_uid;

  if v_revealed then
    -- Reciprocal: a partner's answer is returned only for an item you also
    -- answered and shared, and only if they shared it. Promises (the "after"
    -- items) are theirs to give: returned once the card is sealed.
    select coalesce(jsonb_agg(jsonb_build_object(
        'key', a.item_key, 'heart', a.heart, 'body', a.body, 'choice', a.choice, 'starred', a.starred)
        order by a.answered_at, a.item_key), '[]'::jsonb)
      into v_their_rows
      from monthly_review_answers a
      join monthly_review_items i on i.key = a.item_key
      where a.review_id = r.id and a.user_id = v_other and not a.skipped and a.shared
        and ((i.phase = 'before' and exists (
                select 1 from monthly_review_answers b
                where b.review_id = r.id and b.user_id = p_uid and b.item_key = a.item_key
                  and not b.skipped and b.shared))
             or (i.phase = 'after' and v_sealed));
  elsif v_me.submitted_at is not null then
    -- Only how far they are: steps passed (answered or skipped), nothing else.
    v_partner := jsonb_build_object('progress', (
      select count(*) from monthly_review_answers a
      join monthly_review_items i on i.key = a.item_key
      where a.review_id = r.id and a.user_id = v_other and i.phase = 'before'));
  end if;

  return jsonb_build_object(
    'month', r.month, 'window', v_window, 'exists', true, 'id', r.id, 'plan', to_jsonb(r.plan),
    'revealed_at', r.revealed_at,
    'me', jsonb_build_object(
      'started', v_me.user_id is not null,
      'submitted', v_me.submitted_at is not null, 'submitted_at', v_me.submitted_at,
      'done', v_me.done_at is not null, 'done_at', v_me.done_at),
    'partner', v_partner,
    'mine', v_mine,
    'theirs', v_their_rows,
    'topic', case when r.topic_key is null then null
                  else jsonb_build_object('key', r.topic_key, 'mine', r.topic_by = p_uid) end,
    'card', case when v_card.id is null then null else jsonb_build_object(
      'id', v_card.id, 'scene', v_card.scene,
      -- 0 until you tapped; 1 once you did; 2 when both did (sealed).
      'seal', case when v_me.done_at is null then 0 when v_sealed then 2 else 1 end,
      'sealed_at', case when v_sealed then v_card.sealed_at end) end);
end $$;

-- The card as the Biz collection lists it: the scene, the words both shared,
-- the topic, the promises once sealed. `seal` follows the same rule as above.
create or replace function public.monthly_card_json(p_card_id uuid, p_uid uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  p_card monthly_cards;
  r monthly_reviews;
  v_other uuid;
  v_me monthly_review_members;
  v_sealed boolean;
begin
  select * into p_card from monthly_cards where id = p_card_id;
  v_sealed := p_card.sealed_at is not null;
  select * into r from monthly_reviews where id = p_card.review_id;
  select m.user_id into v_other from couple_members m
    where m.couple_id = p_card.couple_id and m.user_id <> p_uid and m.left_at is null;
  select * into v_me from monthly_review_members where review_id = r.id and user_id = p_uid;
  return jsonb_build_object(
    'id', p_card.id, 'month', p_card.month, 'scene', p_card.scene, 'plan', to_jsonb(r.plan),
    'seal', case when v_me.done_at is null then 0 when v_sealed then 2 else 1 end,
    'sealed_at', case when v_sealed then p_card.sealed_at end,
    'topic', r.topic_key,
    'words', coalesce((
      select jsonb_agg(jsonb_build_object('mine', a.user_id = p_uid, 'text', a.body) order by (a.user_id = p_uid) desc)
      from monthly_review_answers a
      where a.review_id = r.id and a.item_key = 'opn_01' and not a.skipped and a.shared
        and a.user_id in (p_uid, v_other)
        and exists (select 1 from monthly_review_answers b
                    where b.review_id = r.id and b.user_id = p_uid and b.item_key = 'opn_01'
                      and not b.skipped and b.shared)), '[]'::jsonb),
    'promises', coalesce((
      select jsonb_agg(jsonb_build_object('mine', a.user_id = p_uid, 'key', a.item_key, 'text', a.body)
                       order by (a.user_id = p_uid) desc, a.item_key)
      from monthly_review_answers a
      where a.review_id = r.id and a.item_key in ('opn_12', 'opn_13') and not a.skipped and a.shared
        and (a.user_id = p_uid or (a.user_id = v_other and v_sealed))), '[]'::jsonb));
end $$;

-- ─── shared plumbing ────────────────────────────────────────────────────────
-- The signed-in member of an active couple, or an error.
create or replace function public.monthly_review_actor(out v_uid uuid, out v_couple uuid)
language plpgsql stable security definer set search_path = public as $$
begin
  v_uid := auth.uid();
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.my_couple_id();
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
end $$;

create or replace function public.monthly_review_check_month(p_month date) returns void
language plpgsql immutable set search_path = public as $$
begin
  if p_month is null or p_month <> date_trunc('month', p_month)::date then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
end $$;

-- Writes one answer (or a skip) after the rules; shared by save and submit.
create or replace function public.monthly_review_put(
  r monthly_reviews, p_uid uuid, p_key text, p_heart smallint, p_body text, p_choice smallint,
  p_skipped boolean, p_shared boolean, p_starred boolean) returns void
language plpgsql security definer set search_path = public as $$
declare
  d monthly_review_items;
  v_body text := nullif(btrim(coalesce(p_body, '')), '');
  v_skip boolean := coalesce(p_skipped, false);
begin
  select * into d from monthly_review_items where key = p_key;
  if d.key is null then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if d.phase = 'before' and not (p_key = any (r.plan)) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if d.phase = 'after' and r.revealed_at is null then
    raise exception 'not_revealed' using errcode = 'P0001';
  end if;
  -- An empty text is a skip.
  if d.kind = 'text' and v_body is null then
    v_skip := true;
  end if;
  if not v_skip then
    if d.kind = 'heart' and (p_heart is null or p_heart not between 0 and 5) then
      raise exception 'invalid_answer' using errcode = 'P0001';
    elsif d.kind = 'text' and char_length(v_body) > d.max_chars then
      raise exception 'invalid_answer' using errcode = 'P0001';
    elsif d.kind = 'choice' and (p_choice is null or p_choice < 0 or p_choice >= d.options) then
      raise exception 'invalid_answer' using errcode = 'P0001';
    end if;
  end if;
  insert into monthly_review_answers (review_id, user_id, item_key, skipped, heart, body, choice, shared, starred)
  values (r.id, p_uid, p_key, v_skip,
          case when not v_skip and d.kind = 'heart' then p_heart end,
          case when not v_skip and d.kind = 'text' then v_body end,
          case when not v_skip and d.kind = 'choice' then p_choice end,
          case when v_skip then true else coalesce(p_shared, true) end,
          case when v_skip or d.kind = 'text' or d.phase = 'after' then false else coalesce(p_starred, false) end)
  on conflict (review_id, user_id, item_key) do update
    set skipped = excluded.skipped, heart = excluded.heart, body = excluded.body, choice = excluded.choice,
        shared = excluded.shared, starred = excluded.starred, answered_at = now();
end $$;

-- ─── RPCs ───────────────────────────────────────────────────────────────────
-- Where things stand for [p_month], for the signed-in member.
create or replace function public.monthly_review_state(p_month date) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
begin
  perform public.monthly_review_check_month(p_month);
  return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
end $$;

-- Begins (or resumes) the review of [p_month]. Allowed in that month's window
-- only. The first partner to start fixes the plan; the second reads it back.
create or replace function public.monthly_review_start(p_month date, p_plan text[]) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
  r monthly_reviews;
  v_keys int;
begin
  perform public.monthly_review_check_month(p_month);
  perform pg_advisory_xact_lock(hashtextextended('monthly:' || a.v_couple::text || ':' || p_month::text, 0));
  select * into r from monthly_reviews where couple_id = a.v_couple and month = p_month;
  if r.id is null then
    if not public.monthly_review_in_window(p_month) then
      raise exception 'not_today' using errcode = 'P0001';
    end if;
    select count(*) into v_keys from monthly_review_items
      where phase = 'before' and key = any (coalesce(p_plan, '{}'));
    if p_plan is null or cardinality(p_plan) not between 3 and 10
       or v_keys <> cardinality(p_plan)
       or (select count(distinct k) from unnest(p_plan) k) <> cardinality(p_plan) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    insert into monthly_reviews (couple_id, month, plan, created_by)
    values (a.v_couple, p_month, p_plan, a.v_uid) returning * into r;
  end if;
  if not exists (select 1 from monthly_review_members where review_id = r.id and user_id = a.v_uid) then
    if not public.monthly_review_in_window(p_month) then
      raise exception 'not_today' using errcode = 'P0001';
    end if;
    insert into monthly_review_members (review_id, user_id) values (r.id, a.v_uid) on conflict do nothing;
  end if;
  return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
end $$;

-- Saves one step as you go (a draft until you submit). A skip is a row with no
-- value. After you submitted, your answers are sealed. [after] items (the
-- promises) can be written once the answers opened.
create or replace function public.monthly_review_save(
  p_month date, p_key text,
  p_heart smallint default null, p_body text default null, p_choice smallint default null,
  p_skipped boolean default false, p_shared boolean default true, p_starred boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
  r monthly_reviews;
  v_me monthly_review_members;
  d monthly_review_items;
begin
  perform public.monthly_review_check_month(p_month);
  perform pg_advisory_xact_lock(hashtextextended('monthly:' || a.v_couple::text || ':' || p_month::text, 0));
  select * into r from monthly_reviews where couple_id = a.v_couple and month = p_month;
  if r.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select * into v_me from monthly_review_members where review_id = r.id and user_id = a.v_uid;
  if v_me.user_id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select * into d from monthly_review_items where key = p_key;
  if d.phase = 'before' then
    if v_me.submitted_at is not null then
      raise exception 'already_answered' using errcode = 'P0001';
    end if;
    if not public.monthly_review_in_window(p_month) then
      raise exception 'not_today' using errcode = 'P0001';
    end if;
  end if;
  perform public.monthly_review_put(r, a.v_uid, p_key, p_heart, p_body, p_choice, p_skipped, p_shared, p_starred);
  return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
end $$;

-- Submits your answers (sealing them). [p_answers] (optional) carries every
-- step so a spotty connection loses nothing:
--   [{"key": "...", "heart": 4, "body": "...", "choice": 1, "skipped": false, "shared": true, "starred": false}]
-- Steps never sent count as skipped. Idempotent: submitting twice changes
-- nothing. When the partner has submitted too, the answers open and the card
-- is created.
create or replace function public.monthly_review_submit(p_month date, p_answers jsonb default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
  r monthly_reviews;
  v_me monthly_review_members;
  e jsonb;
  k text;
begin
  perform public.monthly_review_check_month(p_month);
  perform pg_advisory_xact_lock(hashtextextended('monthly:' || a.v_couple::text || ':' || p_month::text, 0));
  select * into r from monthly_reviews where couple_id = a.v_couple and month = p_month for update;
  if r.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  insert into monthly_review_members (review_id, user_id) values (r.id, a.v_uid) on conflict do nothing;
  select * into v_me from monthly_review_members where review_id = r.id and user_id = a.v_uid for update;
  if v_me.submitted_at is not null then
    return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
  end if;
  if not public.monthly_review_in_window(p_month) then
    raise exception 'not_today' using errcode = 'P0001';
  end if;
  if p_answers is not null then
    if jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) > 20 then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    for e in select * from jsonb_array_elements(p_answers) loop
      if (select phase from monthly_review_items where key = e ->> 'key') is distinct from 'before' then
        raise exception 'invalid_request' using errcode = '22023';
      end if;
      perform public.monthly_review_put(
        r, a.v_uid, e ->> 'key', (e ->> 'heart')::smallint, e ->> 'body', (e ->> 'choice')::smallint,
        coalesce((e ->> 'skipped')::boolean, false), coalesce((e ->> 'shared')::boolean, true),
        coalesce((e ->> 'starred')::boolean, false));
    end loop;
  end if;
  -- Steps never reached are skips (no value), so progress counts stay honest.
  foreach k in array r.plan loop
    insert into monthly_review_answers (review_id, user_id, item_key, skipped)
    values (r.id, a.v_uid, k, true) on conflict do nothing;
  end loop;
  update monthly_review_members set submitted_at = now() where review_id = r.id and user_id = a.v_uid;
  if r.revealed_at is null and exists (
       select 1 from monthly_review_members m
       where m.review_id = r.id and m.user_id <> a.v_uid and m.submitted_at is not null) then
    update monthly_reviews set revealed_at = now() where id = r.id;
    insert into monthly_cards (review_id, couple_id, month, scene)
    values (r.id, r.couple_id, r.month, public.monthly_review_scene(r.month))
    on conflict do nothing;
  end if;
  return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
end $$;

-- Either partner chooses what to talk about (or 'none'); the one who chooses
-- second can change it. Needs the answers to be open.
create or replace function public.monthly_review_choose_topic(p_month date, p_topic text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
  r monthly_reviews;
begin
  perform public.monthly_review_check_month(p_month);
  select * into r from monthly_reviews where couple_id = a.v_couple and month = p_month for update;
  if r.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if r.revealed_at is null then
    raise exception 'not_revealed' using errcode = 'P0001';
  end if;
  if p_topic is null or (p_topic <> 'none' and not (p_topic = any (r.plan))) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  update monthly_reviews set topic_key = p_topic, topic_by = a.v_uid, topic_at = now() where id = r.id;
  return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
end $$;

-- "Konuştuk": your own tap, never verified, never shown to the partner. When
-- both have tapped the card is sealed. Idempotent; not time-limited.
create or replace function public.monthly_review_done(p_month date) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
  r monthly_reviews;
begin
  perform public.monthly_review_check_month(p_month);
  perform pg_advisory_xact_lock(hashtextextended('monthly:' || a.v_couple::text || ':' || p_month::text, 0));
  select * into r from monthly_reviews where couple_id = a.v_couple and month = p_month for update;
  if r.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if r.revealed_at is null then
    raise exception 'not_revealed' using errcode = 'P0001';
  end if;
  update monthly_review_members set done_at = coalesce(done_at, now())
    where review_id = r.id and user_id = a.v_uid;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if (select count(*) from monthly_review_members m
      where m.review_id = r.id and m.done_at is not null) >= 2 then
    update monthly_cards set sealed_at = coalesce(sealed_at, now()) where review_id = r.id;
  end if;
  return public.monthly_review_json(a.v_couple, a.v_uid, p_month);
end $$;

-- The couple's cards, newest first, for the Biz collection. Only reviews whose
-- answers opened have a card.
create or replace function public.monthly_review_cards(p_limit integer default 36) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  a record := public.monthly_review_actor();
begin
  return coalesce((
    select jsonb_agg(public.monthly_card_json(c.id, a.v_uid) order by c.month desc)
    from (select id, month from monthly_cards where couple_id = a.v_couple
          order by month desc limit greatest(1, least(coalesce(p_limit, 36), 120))) c), '[]'::jsonb);
end $$;

revoke all on function public.monthly_review_now(), public.monthly_review_window_at(timestamptz),
  public.monthly_review_in_window(date), public.monthly_review_scene(date),
  public.monthly_review_json(uuid, uuid, date), public.monthly_card_json(uuid, uuid),
  public.monthly_review_actor(), public.monthly_review_check_month(date),
  public.monthly_review_put(monthly_reviews, uuid, text, smallint, text, smallint, boolean, boolean, boolean)
  from public, anon, authenticated;
revoke all on function public.monthly_review_state(date), public.monthly_review_start(date, text[]),
  public.monthly_review_save(date, text, smallint, text, smallint, boolean, boolean, boolean),
  public.monthly_review_submit(date, jsonb), public.monthly_review_choose_topic(date, text),
  public.monthly_review_done(date), public.monthly_review_cards(integer)
  from public, anon;
grant execute on function public.monthly_review_state(date), public.monthly_review_start(date, text[]),
  public.monthly_review_save(date, text, smallint, text, smallint, boolean, boolean, boolean),
  public.monthly_review_submit(date, jsonb), public.monthly_review_choose_topic(date, text),
  public.monthly_review_done(date), public.monthly_review_cards(integer)
  to authenticated;

-- ─── KVKK: export ───────────────────────────────────────────────────────────
-- export_my_data() keeps whatever earlier migrations put in it and adds the
-- monthly reviews: your own answers, and your partner's only where they are
-- yours to read (the answers opened, both shared).
do $$
begin
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                 where n.nspname = 'public' and p.proname = 'export_my_data_before_monthly') then
    alter function public.export_my_data() rename to export_my_data_before_monthly;
  end if;
end $$;
revoke all on function public.export_my_data_before_monthly() from public, anon, authenticated;

create or replace function public.export_my_data() returns jsonb
language sql stable security definer set search_path = public as $$
  select public.export_my_data_before_monthly() || jsonb_build_object('monthly_reviews', coalesce((
    select jsonb_agg(jsonb_build_object(
      'month', r.month,
      'topic', r.topic_key,
      'opened_at', r.revealed_at,
      'my_done_at', (select m.done_at from monthly_review_members m where m.review_id = r.id and m.user_id = auth.uid()),
      'card_scene', (select c.scene from monthly_cards c where c.review_id = r.id),
      'card_sealed_at', (select c.sealed_at from monthly_cards c where c.review_id = r.id),
      'mine', (select coalesce(jsonb_agg(jsonb_build_object(
                  'item', a.item_key, 'skipped', a.skipped, 'heart', a.heart, 'text', a.body, 'choice', a.choice,
                  'shared', a.shared, 'starred', a.starred) order by a.answered_at, a.item_key), '[]'::jsonb)
               from monthly_review_answers a where a.review_id = r.id and a.user_id = auth.uid()),
      'partner', case when r.revealed_at is null then '[]'::jsonb else (
                  select coalesce(jsonb_agg(jsonb_build_object(
                    'item', a.item_key, 'heart', a.heart, 'text', a.body, 'choice', a.choice) order by a.answered_at, a.item_key), '[]'::jsonb)
                  from monthly_review_answers a
                  where a.review_id = r.id and a.user_id <> auth.uid() and not a.skipped and a.shared
                    and (exists (select 1 from monthly_review_answers b
                                 where b.review_id = r.id and b.user_id = auth.uid() and b.item_key = a.item_key
                                   and not b.skipped and b.shared)
                         or (a.item_key in ('opn_12', 'opn_13')
                             and exists (select 1 from monthly_cards c where c.review_id = r.id and c.sealed_at is not null)))) end
    ) order by r.month)
    from monthly_reviews r where r.couple_id = public.my_couple_id()), '[]'::jsonb))
$$;
revoke all on function public.export_my_data() from public, anon;
grant execute on function public.export_my_data() to authenticated;

commit;
