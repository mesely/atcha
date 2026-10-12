-- Atcha HS 1.0.5 — core (PROGRESS.md "Atcha HS 1.0.5 — onaylı plan").
--
--  1. Answers: hearts scale 0–5 ("Kaç Kalp?") and the ranking format ("Sırala").
--  2. Items can be about one person (Tahmin Et, Bizim Quizimiz): target_user,
--     the other person's wording (prompt_other) and a hidden answer key that is
--     readable only once the item is revealed.
--  3. Bizim Quizimiz: a round built from the couple's own revealed answers and
--     memories.
--  4. Haftanın Düellosu: 64 options, "lider devam eder", one topic a week;
--     the partner's result stays sealed until both finished.
--  5. Kalplerle aylık yoklama: optional, five themes, no score.
--  6. Geçmiş: one day-by-day summary of what the couple did and found.
--  7. Couple identity (nickname, cover photo from their memories) and the
--     relationship stages of 1.0.5 (adds "committed" and "long_distance").
--  8. Seasons (GMT+3, Mediterranean climate): in-season items first.
--  9. Bugün order is fixed: quiz, game, question (the first is the free one).
-- 10. Tek telefon modu: a round for a person without a partner yet, played on
--     one phone; the result is kept and shows in Geçmiş once they link.
-- 11. Premium date ideas a free couple sees as locked covers.
begin;

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Answer formats
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.normalize_answer(
  p_format public.answer_format, p_options jsonb, p_value jsonb
) returns jsonb
language plpgsql immutable as $$
declare
  v_text text;
  v_num numeric;
  v_ids text[];
begin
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
      -- 0 is "no hearts" (Kaç Kalp?); the classic scale starts at 1 in the app.
      if v_num < 0 or v_num > 5 or v_num <> trunc(v_num) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('scale', v_num::int);
    when 'who' then
      if coalesce(p_value ->> 'who', '') not in ('me', 'partner') then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('who', p_value ->> 'who');
    when 'rank' then
      -- Every option exactly once, in the person's order.
      if coalesce(jsonb_typeof(p_value -> 'rank'), '') <> 'array' then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      select array_agg(e order by n) into v_ids
      from jsonb_array_elements_text(p_value -> 'rank') with ordinality r(e, n);
      if coalesce(cardinality(v_ids), 0) <> jsonb_array_length(p_options)
         or (select count(distinct e) from unnest(v_ids) e) <> cardinality(v_ids)
         or exists (select 1 from unnest(v_ids) e
                    where not exists (select 1 from jsonb_array_elements(p_options) o where o ->> 'id' = e)) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('rank', to_jsonb(v_ids));
  end case;
end $$;

-- Ranking questions carry 3–6 options like choices do.
do $$
declare v_name text;
begin
  for v_name in
    select conname from pg_constraint
    where conrelid = 'public.questions'::regclass and contype = 'c'
      and pg_get_constraintdef(oid) like '%jsonb_array_length(options)%'
  loop
    execute format('alter table public.questions drop constraint %I', v_name);
  end loop;
end $$;
alter table public.questions add constraint questions_options_shape check (
  (format in ('choice', 'binary') and jsonb_typeof(options) = 'array'
    and jsonb_array_length(options) between 2 and 6
    and (format <> 'binary' or jsonb_array_length(options) = 2))
  or (format = 'rank' and jsonb_typeof(options) = 'array' and jsonb_array_length(options) between 3 and 6)
  or (format not in ('choice', 'binary', 'rank') and options is null));

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Items about one person, hidden answer keys
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.questions add column if not exists prompt_other jsonb
  check (prompt_other is null or (jsonb_typeof(prompt_other) = 'object' and prompt_other ? 'tr'));
alter table public.activity_items add column if not exists target_user uuid references auth.users (id) on delete set null;
alter table public.activity_items add column if not exists prompt_other jsonb;

create table if not exists public.item_keys (
  item_id uuid primary key references public.activity_items (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  value jsonb not null
);
alter table public.item_keys enable row level security;
-- No policies: read only through item_extras, after the reveal.
revoke all on public.item_keys from anon, authenticated;

-- What a viewer may know about an item beyond its content: who it is about
-- (relative to the viewer), the wording for the other person, and the
-- answer key once both have answered.
create or replace function public.item_extras(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce((
    select jsonb_strip_nulls(jsonb_build_object(
      'target', case when i.target_user is null then null
                     when i.target_user = auth.uid() then 'me' else 'partner' end,
      'prompt_other', i.prompt_other,
      'key', case when i.revealed_at is not null then (select k.value from item_keys k where k.item_id = i.id) end))
    from activity_items i
    where i.id = p_item and public.is_couple_member(i.couple_id)), '{}'::jsonb)
$$;
revoke all on function public.item_extras(uuid) from public, anon;
grant execute on function public.item_extras(uuid) to authenticated;

-- Tahmin Et items alternate between the two people: the person it is about
-- answers for themselves, the other one guesses.
create or replace function public.add_item(
  p_activity uuid, p_couple uuid, p_position int, p_question text, p_mode public.compare_mode, p_allow_prediction boolean
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
  v_other jsonb;
  v_first uuid;
begin
  insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
    allow_prediction, prompt, options, scale_labels, tone, presentation)
  select p_activity, p_couple, p_position, q.id, q.pack_id, q.format,
    case when p_mode = 'predict' then 'match'::public.compare_mode else p_mode end,
    false, q.prompt, q.options, q.scale_labels, q.tone,
    case when q.game_type_id is null then coalesce(q.presentation, 'question') end
  from questions q where q.id = p_question
  returning id into v_id;
  select prompt_other into v_other from questions where id = p_question;
  if v_other is not null then
    select coalesce(a.created_by, (select min(m.user_id::text)::uuid from couple_members m
                                   where m.couple_id = p_couple and m.left_at is null))
      into v_first from activities a where a.id = p_activity;
    update activity_items set prompt_other = v_other,
      target_user = case when p_position % 2 = 0 then v_first else (
        select m.user_id from couple_members m
        where m.couple_id = p_couple and m.left_at is null and m.user_id <> v_first limit 1) end
    where id = v_id;
  end if;
  return v_id;
end $$;
revoke execute on function public.add_item(uuid, uuid, int, text, public.compare_mode, boolean) from public, anon, authenticated;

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
        || public.item_status(i.id) || public.item_extras(i.id)
        order by i.position), '[]'::jsonb)
      from activity_items i where i.activity_id = v_activity.id
    )
  );
end $$;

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
            'revealed', i.revealed_at is not null) || public.item_answers_json(i.id) || public.item_extras(i.id)
          order by i.position), '[]'::jsonb)
        from activity_items i where i.activity_id = p_activity),
      'messages', case when v_can then (
        select coalesce(jsonb_agg(public.message_json(m) order by m.created_at, m.id), '[]'::jsonb)
        from (select * from discussion_messages where activity_id = p_activity
              order by created_at desc, id desc limit 40) m) else '[]'::jsonb end);
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Bizim Quizimiz
-- ─────────────────────────────────────────────────────────────────────────────
insert into public.game_types (id, title, subtitle, mode, round_size, sort_order, is_active, category) values
  ('bizim_quiz', '{"tr": "Bizim Quizimiz", "en": "Our Quiz"}'::jsonb,
   '{"tr": "Sorular sizden: eski cevaplarınız ve anılarınız. Ne kadarını hatırlıyorsunuz?", "en": "Made of you: your past answers and memories. How much do you remember?"}'::jsonb,
   'match', 5, 5, true, 'quiz')
on conflict (id) do update set title = excluded.title, subtitle = excluded.subtitle, mode = excluded.mode,
  round_size = excluded.round_size, sort_order = excluded.sort_order, is_active = excluded.is_active,
  category = excluded.category;

create or replace function public.start_our_quiz(p_client_id uuid default null) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_activity uuid;
  v_item uuid;
  v_pos integer := 0;
  v_r record;
  v_names jsonb;
  v_months text[] := array['Ocak','Şubat','Mart','Nisan','Mayıs','Haziran','Temmuz','Ağustos','Eylül','Ekim','Kasım','Aralık'];
  v_month int;
  v_opts jsonb;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_activity := public.claim_activity_key(p_client_id, v_couple, 'game');
  if v_activity is not null then
    return v_activity;
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, game_type_id, pack_id, client_id, created_by)
  values (v_couple, 'game', 'bizim_quiz', null, p_client_id, v_uid)
  returning id into v_activity;

  -- a) "Hatırlıyor musun?": a structured answer one of you gave before. The
  --    person it is about answers again, the other one guesses; the key is
  --    the original answer. Two per person at most, freshest first.
  for v_r in
    select * from (
      select i.id, i.prompt, i.options, i.format, x.user_id, x.value,
             row_number() over (partition by x.user_id order by md5(i.id::text || v_activity::text)) as n
      from activity_items i
      join answers x on x.item_id = i.id
      join activities a on a.id = i.activity_id
      where i.couple_id = v_couple and i.revealed_at is not null and i.format in ('choice', 'binary')
        and a.game_type_id is distinct from 'bizim_quiz'
        and i.revealed_at > now() - interval '120 days'
    ) s where s.n <= 2
    order by md5(s.id::text || v_activity::text)
    limit 3
  loop
    insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone,
                                target_user, prompt_other)
    values (v_activity, v_couple, v_pos, v_r.format, 'match',
      jsonb_build_object('tr', 'Hatırlıyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna ne demiştin?',
                         'en', 'Remember? What did you say to “' || coalesce(v_r.prompt ->> 'en', v_r.prompt ->> 'tr') || '”?'),
      v_r.options, 'light', v_r.user_id,
      jsonb_build_object('tr', 'Bunu biliyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna partnerin ne demişti?',
                         'en', 'Do you know? What did your partner say to “' || coalesce(v_r.prompt ->> 'en', v_r.prompt ->> 'tr') || '”?'))
    returning id into v_item;
    insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, v_r.value);
    v_pos := v_pos + 1;
  end loop;

  -- b) "Bu cevap kimin?": an open answer you both already read.
  select coalesce(jsonb_agg(jsonb_build_object('id', m.user_id::text,
           'label', jsonb_build_object('tr', coalesce(nullif(btrim(p.display_name), ''), 'Biri'))) order by m.user_id), '[]'::jsonb)
    into v_names
  from couple_members m left join profiles p on p.id = m.user_id
  where m.couple_id = v_couple and m.left_at is null;
  if jsonb_array_length(v_names) = 2 then
    for v_r in
      select i.prompt, x.user_id, x.value ->> 'text' as body
      from activity_items i join answers x on x.item_id = i.id
      where i.couple_id = v_couple and i.revealed_at is not null and i.format = 'text'
        and char_length(x.value ->> 'text') between 8 and 160
      order by md5(i.id::text || x.user_id::text || v_activity::text)
      limit 1
    loop
      insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone)
      values (v_activity, v_couple, v_pos, 'choice', 'match',
        jsonb_build_object('tr', '“' || v_r.body || '” — bu cevap kimin? (' || (v_r.prompt ->> 'tr') || ')',
                           'en', '“' || v_r.body || '” — whose answer is this? (' || coalesce(v_r.prompt ->> 'en', v_r.prompt ->> 'tr') || ')'),
        v_names, 'light')
      returning id into v_item;
      insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, jsonb_build_object('choice', v_r.user_id::text));
      v_pos := v_pos + 1;
    end loop;
  end if;

  -- c) "Hangi ay?": one of your memories.
  for v_r in
    select m.title, m.happened_on from memories m
    where m.couple_id = v_couple
    order by md5(m.id::text || v_activity::text) limit 1
  loop
    v_month := extract(month from v_r.happened_on)::int;
    select jsonb_agg(jsonb_build_object('id', o::text, 'label', jsonb_build_object('tr', v_months[o])) order by o)
      into v_opts
    from (select v_month as o union
          select o from (select ((v_month - 1 + k) % 12) + 1 as o from unnest(array[2, 5, 9]) k) z) s;
    insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone)
    values (v_activity, v_couple, v_pos, 'choice', 'match',
      jsonb_build_object('tr', '“' || v_r.title || '” anımız hangi ayda?', 'en', 'Which month is our memory “' || v_r.title || '”?'),
      v_opts, 'light')
    returning id into v_item;
    insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, jsonb_build_object('choice', v_month::text));
    v_pos := v_pos + 1;
  end loop;

  -- Top up from older structured answers when the recent window was short.
  if v_pos < 5 then
    for v_r in
      select i.id, i.prompt, i.options, i.format, x.user_id, x.value
      from activity_items i join answers x on x.item_id = i.id
      join activities a on a.id = i.activity_id
      where i.couple_id = v_couple and i.revealed_at is not null and i.format in ('choice', 'binary')
        and a.game_type_id is distinct from 'bizim_quiz'
        and not exists (select 1 from activity_items q where q.activity_id = v_activity
                        and q.prompt ->> 'tr' like '%' || (i.prompt ->> 'tr') || '%')
      order by md5(i.id::text || x.user_id::text || v_activity::text)
      limit 5 - v_pos
    loop
      insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone,
                                  target_user, prompt_other)
      values (v_activity, v_couple, v_pos, v_r.format, 'match',
        jsonb_build_object('tr', 'Hatırlıyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna ne demiştin?'),
        v_r.options, 'light', v_r.user_id,
        jsonb_build_object('tr', 'Bunu biliyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna partnerin ne demişti?'))
      returning id into v_item;
      insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, v_r.value);
      v_pos := v_pos + 1;
    end loop;
  end if;

  if v_pos < 3 then
    -- Not enough shared history yet: nothing is created.
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  perform public.notify_partner('game_started', (select id from activity_items where activity_id = v_activity and position = 0));
  return v_activity;
end $$;
revoke execute on function public.start_our_quiz(uuid) from public, anon;
grant execute on function public.start_our_quiz(uuid) to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Haftanın Düellosu
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.duel_topics (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  title jsonb not null check (title ? 'tr'),
  options text[] not null check (cardinality(options) = 64),
  tone text not null default 'light' check (tone in ('light', 'romantic', 'flirty')),
  sort_order integer not null,
  is_active boolean not null default true
);
alter table public.duel_topics enable row level security;
revoke all on public.duel_topics from anon, authenticated;

create table if not exists public.duel_runs (
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  topic_id text not null references public.duel_topics (id),
  week date not null,
  progress jsonb not null default '{}'::jsonb check (pg_column_size(progress) < 16384),
  finished_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (couple_id, user_id, topic_id)
);
alter table public.duel_runs enable row level security;
revoke all on public.duel_runs from anon, authenticated;

-- Monday of the couple's current week (couple time zone; GMT+3 by default).
create or replace function public.couple_week(p_couple uuid) returns date
language sql stable security definer set search_path = public as $$
  select date_trunc('week', public.couple_day(p_couple))::date
$$;
revoke all on function public.couple_week(uuid) from public, anon, authenticated;

create or replace function public.duel_week_topic(p_couple uuid, p_week date) returns text
language sql stable security definer set search_path = public as $$
  with eligible as (
    select t.id, row_number() over (order by t.sort_order, t.id) - 1 as n, count(*) over () as total
    from duel_topics t
    where t.is_active and (t.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
  )
  select id from eligible
  where n = ((((p_week - date '2026-10-12') / 7) % total) + total) % total
$$;
revoke all on function public.duel_week_topic(uuid, date) from public, anon, authenticated;

create or replace function public.duel_current() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_week date;
  v_topic duel_topics;
  v_mine duel_runs;
  v_partner duel_runs;
  v_both boolean;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_week := public.couple_week(v_couple);
  select * into v_topic from duel_topics where id = public.duel_week_topic(v_couple, v_week);
  if v_topic.id is null then
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  select * into v_mine from duel_runs where couple_id = v_couple and user_id = v_uid and topic_id = v_topic.id;
  select * into v_partner from duel_runs where couple_id = v_couple and user_id <> v_uid and topic_id = v_topic.id;
  v_both := v_mine.finished_at is not null and v_partner.finished_at is not null;
  return jsonb_build_object(
    'week', v_week,
    'topic', jsonb_build_object('id', v_topic.id, 'title', v_topic.title, 'tone', v_topic.tone,
                                'options', to_jsonb(v_topic.options)),
    'mine', case when v_mine.user_id is null then null else
      jsonb_build_object('progress', v_mine.progress, 'finished', v_mine.finished_at is not null) end,
    'partner_started', v_partner.user_id is not null,
    'partner_finished', v_partner.finished_at is not null,
    -- Sealed until both finished, like answers.
    'partner_progress', case when v_both then v_partner.progress end);
end $$;
revoke all on function public.duel_current() from public, anon;
grant execute on function public.duel_current() to authenticated;

create or replace function public.duel_save(p_topic text, p_progress jsonb, p_finished boolean default false)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_week date;
  v_run duel_runs;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_week := public.couple_week(v_couple);
  if p_topic is distinct from public.duel_week_topic(v_couple, v_week)
     or p_progress is null or jsonb_typeof(p_progress) <> 'object' or pg_column_size(p_progress) >= 16384
     or (p_finished and jsonb_typeof(p_progress -> 'champion') <> 'number') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  select * into v_run from duel_runs where couple_id = v_couple and user_id = v_uid and topic_id = p_topic for update;
  if v_run.finished_at is not null then
    -- A finished bracket is final.
    raise exception 'already_finished' using errcode = 'P0001';
  end if;
  insert into duel_runs (couple_id, user_id, topic_id, week, progress, finished_at)
  values (v_couple, v_uid, p_topic, v_week, p_progress, case when p_finished then now() end)
  on conflict (couple_id, user_id, topic_id) do update
    set progress = excluded.progress, finished_at = excluded.finished_at, updated_at = now();
  return public.duel_current();
end $$;
revoke all on function public.duel_save(text, jsonb, boolean) from public, anon;
grant execute on function public.duel_save(text, jsonb, boolean) to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. Kalplerle aylık yoklama
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.monthly_checkins (
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  month date not null,
  hearts jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (couple_id, user_id, month)
);
alter table public.monthly_checkins enable row level security;
revoke all on public.monthly_checkins from anon, authenticated;

create or replace function public.checkin_save(p_hearts jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_month date;
  v_keys text[] := array['yakinlik', 'destek', 'iletisim', 'zaman', 'eglence'];
  v_clean jsonb := '{}'::jsonb;
  k text;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  if p_hearts is null or jsonb_typeof(p_hearts) <> 'object' then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  foreach k in array v_keys loop
    if jsonb_typeof(p_hearts -> k) <> 'number' or (p_hearts ->> k)::numeric not between 0 and 5
       or (p_hearts ->> k)::numeric <> trunc((p_hearts ->> k)::numeric) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    v_clean := v_clean || jsonb_build_object(k, (p_hearts ->> k)::int);
  end loop;
  v_month := date_trunc('month', public.couple_day(v_couple))::date;
  insert into monthly_checkins (couple_id, user_id, month, hearts)
  values (v_couple, v_uid, v_month, v_clean)
  on conflict (couple_id, user_id, month) do update set hearts = excluded.hearts, updated_at = now();
  return public.checkin_overview();
end $$;
revoke all on function public.checkin_save(jsonb) from public, anon;
grant execute on function public.checkin_save(jsonb) to authenticated;

create or replace function public.checkin_overview() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_month date;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null then
    return null;
  end if;
  v_month := date_trunc('month', public.couple_day(v_couple))::date;
  return jsonb_build_object(
    'month', v_month,
    'mine', (select hearts from monthly_checkins where couple_id = v_couple and user_id = v_uid and month = v_month),
    'partner_done', exists (select 1 from monthly_checkins where couple_id = v_couple and user_id <> v_uid and month = v_month),
    -- Only months both of you filled in; the partner's hearts stay sealed until then.
    'history', coalesce((
      select jsonb_agg(jsonb_build_object('month', m.month, 'me', m.hearts, 'partner', p.hearts) order by m.month desc)
      from (select * from monthly_checkins where couple_id = v_couple and user_id = v_uid
            order by month desc limit 6) m
      join monthly_checkins p on p.couple_id = v_couple and p.month = m.month and p.user_id <> v_uid), '[]'::jsonb));
end $$;
revoke all on function public.checkin_overview() from public, anon;
grant execute on function public.checkin_overview() to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 10. Tek telefon modu (before Geçmiş, which lists these sessions)
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.solo_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  game_type_id text references public.game_types (id),
  played_at timestamptz not null default now(),
  payload jsonb not null check (jsonb_typeof(payload) = 'object' and pg_column_size(payload) < 65536)
);
create index if not exists solo_sessions_user on public.solo_sessions (user_id, played_at desc);
alter table public.solo_sessions enable row level security;
revoke all on public.solo_sessions from anon, authenticated;

-- A round for one phone: free, non-flirty packs only; nothing is stored
-- until the two of you finish (save_solo_session).
create or replace function public.solo_round(p_game_type text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_game game_types;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_game from game_types where id = p_game_type and is_active and id <> 'bizim_quiz';
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return jsonb_build_object(
    'game_type_id', v_game.id, 'title', v_game.title, 'mode', v_game.mode,
    'items', coalesce((
      select jsonb_agg(jsonb_build_object('id', q.id, 'format', q.format, 'prompt', q.prompt,
               'options', q.options, 'scale_labels', q.scale_labels, 'pack_id', q.pack_id,
               'prompt_other', q.prompt_other) order by n)
      from (
        select q.*, row_number() over (order by random()) as n
        from questions q join content_packs p on p.id = q.pack_id
        where q.is_active and p.is_active and not p.is_premium and q.game_type_id = v_game.id
          and q.tone <> 'flirty' and p.tone <> 'flirty' and q.risk is distinct from 'R2'
      ) q where q.n <= v_game.round_size), '[]'::jsonb));
end $$;
revoke all on function public.solo_round(text) from public, anon;
grant execute on function public.solo_round(text) to authenticated;

create or replace function public.save_solo_session(p_game_type text, p_payload jsonb) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_payload is null or jsonb_typeof(p_payload) <> 'object' or pg_column_size(p_payload) >= 65536
     or not exists (select 1 from game_types where id = p_game_type) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if (select count(*) from solo_sessions where user_id = auth.uid() and played_at > now() - interval '1 day') >= 40 then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;
  insert into solo_sessions (user_id, game_type_id, payload) values (auth.uid(), p_game_type, p_payload)
  returning id into v_id;
  return v_id;
end $$;
revoke all on function public.save_solo_session(text, jsonb) from public, anon;
grant execute on function public.save_solo_session(text, jsonb) to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. Geçmiş
-- ─────────────────────────────────────────────────────────────────────────────
-- Days, newest first, before p_before (couple time zone): what was revealed
-- (how many alike / different, one open answer the viewer learned from the
-- partner), which rounds and journeys were finished, and rounds played on
-- one phone before you linked. Memories and plans are merged by the app.
create or replace function public.history_days(p_before date default null, p_limit integer default 14)
returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_tz text;
  v_limit integer := least(greatest(coalesce(p_limit, 14), 1), 60);
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_tz := coalesce((select timezone from couples where id = v_couple), 'Europe/Istanbul');
  return (
    with members as (
      select m.user_id from couple_members m where m.couple_id = v_couple and m.left_at is null
      union select v_uid
    ), pairs as (
      select i.id, i.format, i.mode, i.prompt, i.activity_id,
             (i.revealed_at at time zone v_tz)::date as day, i.revealed_at,
             case when i.format = 'text' then null
                  when i.mode = 'who' then (x.value ->> 'who') <> (y.value ->> 'who')
                  else x.value = y.value end as same,
             case when x.user_id = v_uid then y.value else x.value end as partner_value
      from activity_items i
      join answers x on x.item_id = i.id
      join answers y on y.item_id = i.id and x.user_id < y.user_id
      where v_couple is not null and i.couple_id = v_couple and i.revealed_at is not null
    ), acts as (
      select a.id, a.kind, a.game_type_id, a.guide_id,
             coalesce(g.title, gd.title) as title, coalesce(g.category, 'guide') as category,
             (a.completed_at at time zone v_tz)::date as day, a.completed_at
      from activities a
      left join game_types g on g.id = a.game_type_id
      left join guides gd on gd.id = a.guide_id
      where v_couple is not null and a.couple_id = v_couple and a.completed_at is not null and a.kind <> 'daily'
    ), solo as (
      select s.id, s.game_type_id, s.payload, (s.played_at at time zone v_tz)::date as day, s.played_at
      from solo_sessions s where s.user_id in (select user_id from members)
    ), days as (
      select day from pairs union select day from acts union select day from solo
    ), picked as (
      select day from days where p_before is null or day < p_before order by day desc limit v_limit
    )
    select coalesce(jsonb_agg(jsonb_build_object(
      'day', d.day,
      'answered', (select count(*) from pairs p where p.day = d.day),
      'same', (select count(*) from pairs p where p.day = d.day and p.same),
      'different', (select count(*) from pairs p where p.day = d.day and p.same = false),
      'open', (select count(*) from pairs p where p.day = d.day and p.format = 'text'),
      'learned', (select jsonb_build_object('prompt', p.prompt, 'text', p.partner_value ->> 'text',
                                            'activity_id', p.activity_id, 'item_id', p.id)
                  from pairs p where p.day = d.day and p.format = 'text'
                    and char_length(coalesce(p.partner_value ->> 'text', '')) > 0
                  order by p.revealed_at desc limit 1),
      'activities', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'kind', a.kind,
                                'game_type_id', a.game_type_id, 'guide_id', a.guide_id,
                                'title', a.title, 'category', a.category) order by a.completed_at desc)
                              from acts a where a.day = d.day), '[]'::jsonb),
      'questions', coalesce((select jsonb_agg(distinct p.activity_id)
                             from pairs p join activities a on a.id = p.activity_id
                             where p.day = d.day and a.kind = 'daily'), '[]'::jsonb),
      'solo', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'game_type_id', s.game_type_id,
                           'payload', s.payload) order by s.played_at desc)
                        from solo s where s.day = d.day), '[]'::jsonb)
    ) order by d.day desc), '[]'::jsonb)
    from picked d
  );
end $$;
revoke all on function public.history_days(date, integer) from public, anon;
grant execute on function public.history_days(date, integer) to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 7. Couple identity and stages
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.couples add column if not exists nickname text
  check (nickname is null or char_length(btrim(nickname)) between 1 and 40);
alter table public.couples add column if not exists cover_media uuid references public.memory_media (id) on delete set null;

create or replace function public.set_couple_identity(p_nickname text default null, p_cover uuid default null)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_name text := nullif(btrim(coalesce(p_nickname, '')), '');
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  if (v_name is not null and char_length(v_name) > 40)
     or (p_cover is not null and not exists (select 1 from memory_media where id = p_cover and couple_id = v_couple)) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  update couples set nickname = v_name, cover_media = p_cover where id = v_couple;
  return public.couple_context();
end $$;

create or replace function public.couple_context() returns jsonb
language sql stable security definer set search_path = public as $$
  select case when public.my_couple_id() is null then
    jsonb_build_object('stages', coalesce((select jsonb_build_array(stage) from relationship_preferences
                                           where user_id = auth.uid()), '[]'::jsonb))
  else (
    select jsonb_build_object(
      'nickname', c.nickname,
      'cover_path', (select mm.storage_path from memory_media mm where mm.id = c.cover_media),
      'cover_media', c.cover_media,
      'access', public.couple_access(c.id),
      'preview_expires_at', c.preview_expires_at,
      'stages', coalesce((select jsonb_agg(r.stage) from couple_members m
                          join relationship_preferences r on r.user_id = m.user_id
                          where m.couple_id = c.id and m.left_at is null and r.stage is not null), '[]'::jsonb))
    from couples c where c.id = public.my_couple_id())
  end
$$;
revoke all on function public.set_couple_identity(text, uuid), public.couple_context() from public, anon;
grant execute on function public.set_couple_identity(text, uuid), public.couple_context() to authenticated;

-- Stages of 1.0.5: new / long-term / engaged or married / long distance.
-- The 1.0.3 values stay valid for rows saved before.
do $$
declare v_name text;
begin
  for v_name in
    select conname from pg_constraint
    where conrelid = 'public.relationship_preferences'::regclass and contype = 'c'
      and pg_get_constraintdef(oid) like '%stage%'
  loop
    execute format('alter table public.relationship_preferences drop constraint %I', v_name);
  end loop;
end $$;
alter table public.relationship_preferences add constraint relationship_preferences_stage_check
  check (stage in ('discovering', 'building', 'established', 'transition', 'committed', 'long_distance'));

create or replace function public.save_relationship_preferences(p_stage text default null, p_interests text[] default '{}') returns void
language plpgsql security definer set search_path=public as $$
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if (p_stage is not null and p_stage not in ('discovering','building','established','transition','committed','long_distance'))
    or p_interests is null or cardinality(p_interests)>6
    or exists (select 1 from unnest(p_interests) x where not exists(select 1 from content_packs p where p.id=x and p.is_active)) then
   raise exception 'invalid_request' using errcode='22023';
 end if;
 insert into relationship_preferences(user_id,stage,interests) values(auth.uid(),p_stage,array(select distinct x from unnest(p_interests) x order by x))
 on conflict(user_id) do update set stage=excluded.stage, interests=excluded.interests,updated_at=now();
end $$;
revoke all on function public.save_relationship_preferences(text,text[]) from public,anon;
grant execute on function public.save_relationship_preferences(text,text[]) to authenticated;

-- The stage now also leans towards the packs that fit it (still soft: every
-- third day neutral, never a hard filter).
create or replace function public.preference_affinity(p_couple uuid,p_pack text,p_construct text default null,p_day date default null) returns numeric
language sql stable security definer set search_path=public as $$
 select case when extract(doy from coalesce(p_day,public.couple_day(p_couple)))::int % 3 = 0 then 0 else
 coalesce(avg(least(1.0,
   case when p_pack=any(r.interests) then 0.6 else 0 end +
   case when (r.stage='discovering' and p_pack in ('eglenceli','romantik','anilar','sosyal_hayat','iyi_haber'))
     or (r.stage in ('established','building') and p_pack in ('derin','iletisim','takdir_minnet','bizim_evde','onarim_baglanma'))
     or (r.stage='committed' and p_pack in ('dugun_nisan','kayin_aile','para_hayat','gelecek','evlilik','aile','gelenek_degerler','birlikte_yasam'))
     or (r.stage='long_distance' and p_pack in ('uzak_mesafe','iletisim','romantik'))
     or (r.stage='transition' and p_pack in ('onarim_baglanma','iletisim','sinirlar')) then 0.3 else 0 end +
   case when (r.stage='discovering' and p_construct in ('curiosity','self_disclosure'))
     or (r.stage in ('building','committed') and p_construct in ('shared_meaning','self_expansion','family_boundaries'))
     or (r.stage='established' and p_construct in ('appreciation','capitalization'))
     or (r.stage in ('transition','long_distance') and p_construct in ('responsiveness','repair')) then 0.2 else 0 end)),0) end
 from couple_members m left join relationship_preferences r on r.user_id=m.user_id
 where m.couple_id=p_couple and m.left_at is null
$$;
revoke all on function public.preference_affinity(uuid,text,text,date) from public,anon,authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 8. Seasons (GMT+3, Mediterranean climate)
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.season_tags(p_day date) returns text[]
language sql immutable as $$
  select array_remove(array[
    case when extract(month from p_day) in (12, 1, 2) then 'mevsim:kis'
         when extract(month from p_day) in (3, 4, 5) then 'mevsim:ilkbahar'
         when extract(month from p_day) in (6, 7, 8) then 'mevsim:yaz'
         else 'mevsim:sonbahar' end,
    case when extract(month from p_day) = 2 and extract(day from p_day) <= 14 then 'ozel:sevgililer' end,
    case when (extract(month from p_day) = 12 and extract(day from p_day) >= 15)
           or (extract(month from p_day) = 1 and extract(day from p_day) <= 2) then 'ozel:yilbasi' end,
    -- Ramazan and Kurban Bayramı (with arife and the week around them).
    case when p_day between date '2027-03-05' and date '2027-03-14'
           or p_day between date '2027-05-12' and date '2027-05-22'
           or p_day between date '2028-02-22' and date '2028-03-02'
           or p_day between date '2028-04-30' and date '2028-05-10' then 'ozel:bayram' end,
    case when extract(month from p_day) in (7, 8) then 'ozel:tatil' end
  ], null)
$$;

-- 0 in season, 1 not seasonal, 2 for another season: never hidden, only later.
create or replace function public.season_rank(p_tags text[], p_day date) returns integer
language sql immutable as $$
  select case
    when not exists (select 1 from unnest(coalesce(p_tags, '{}')) t where t like 'mevsim:%' or t like 'ozel:%') then 1
    when coalesce(p_tags, '{}') && public.season_tags(p_day) then 0
    else 2 end
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- 9. Bugün: quiz, game, question — the least effort first
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.daily_order(p_couple uuid, p_day date) returns text[]
language sql immutable as $$
  select array['quiz', 'game', 'question']
$$;

-- Rounds now use their family's size (Hızlı Tur is ten quick picks) and put
-- in-season items first.
create or replace function public.ensure_daily_rounds(p_couple uuid, p_day date default null)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_day date := coalesce(p_day, public.couple_day(p_couple));
  v_premium boolean := coalesce(public.couple_is_premium(p_couple), false);
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_slot text;
  v_prev_game text;
  v_game game_types;
  v_pack text;
  v_activity uuid;
  v_q record;
  v_pos integer;
  v_flirty_slot text := case when v_flirty then
    case when (v_day - date '2026-01-01') % 2 = 0 then 'game' else 'quiz' end end;
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('daily_rounds:' || p_couple::text || ':' || v_day::text, 0));

  foreach v_slot in array array['quiz', 'game'] loop
    if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day
               and daily_slot = v_slot) then
      continue;
    end if;
    select a.game_type_id into v_prev_game
    from activities a
    where a.couple_id = p_couple and a.daily_slot = v_slot and a.daily_pick_day < v_day
    order by a.daily_pick_day desc limit 1;

    v_pack := null;
    select g.*, x.pack_id as pick_pack into v_q
    from game_types g
    join lateral (
      select q.pack_id
      from questions q join content_packs p on p.id = q.pack_id
      where q.game_type_id = g.id and q.is_active and p.is_active
        and (not p.is_premium or v_premium)
        and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      group by q.pack_id
      having count(*) filter (where q.risk is distinct from 'R2')
             + least(count(*) filter (where q.risk = 'R2'), 1) >= g.round_size
    ) x on true
    where g.is_active and g.category = v_slot
    order by
      (case when v_slot is not distinct from v_flirty_slot
        then (select p.tone from content_packs p where p.id = x.pack_id) is distinct from 'flirty'
        else (select p.tone from content_packs p where p.id = x.pack_id) is not distinct from 'flirty' end),
      (x.pack_id in ('onarim_baglanma','takdir_minnet','iyi_haber') and exists (
        select 1 from activities a join activity_items i on i.activity_id=a.id
        where a.couple_id=p_couple and coalesce(a.day,a.daily_pick_day)>=v_day-6
          and coalesce(a.day,a.daily_pick_day)<=v_day and i.question_id like 'v103_%')),
      (g.id is not distinct from v_prev_game),
      (select count(*) from activities a where a.couple_id=p_couple and a.pack_id=x.pack_id
        and a.daily_pick_day>=v_day-14 and a.daily_pick_day<v_day)
        -0.35*public.preference_affinity(p_couple,x.pack_id,null,v_day),
      (select max(a.created_at) from activities a
        where a.couple_id = p_couple and a.game_type_id = g.id and a.pack_id = x.pack_id) nulls first,
      md5(p_couple::text || ':' || v_day::text || ':' || v_slot || ':' || g.id || ':' || x.pack_id)
    limit 1;
    if not found then
      continue;
    end if;
    select * into v_game from game_types where id = v_q.id;
    v_pack := v_q.pick_pack;

    insert into activities (couple_id, kind, game_type_id, pack_id, daily_pick_day, daily_slot)
    values (p_couple, 'game', v_game.id, v_pack, v_day, v_slot)
    returning id into v_activity;

    v_pos := 0;
    for v_q in
      select r.id from (
        select q.id, q.risk, (q.format = 'text') as is_text, u.uses, u.last_used,
               public.season_rank(q.cultural_tags, v_day) as season,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           u.uses, u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join lateral (
          select count(*) as uses, max(i.created_at) as last_used
          from activity_items i where i.couple_id = p_couple and i.question_id = q.id
        ) u on true
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit v_game.round_size
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $$;
revoke execute on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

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
  v_day date;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_game_type = 'bizim_quiz' then
    return public.start_our_quiz(p_client_id);
  end if;
  v_activity := public.claim_activity_key(p_client_id, v_couple, 'game');
  if v_activity is not null then
    return v_activity;
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  select * into v_game from game_types where id = p_game_type and is_active;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_premium := public.couple_is_premium(v_couple);
  v_day := public.couple_day(v_couple);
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
    where couple_id = v_couple and kind = 'game' and daily_pick_day is null
      and (created_at at time zone (select timezone from couples where id = v_couple))::date = v_day
  ) >= public.free_games_per_day() then
    raise exception 'free_limit_reached' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, game_type_id, pack_id, client_id, created_by)
  values (v_couple, 'game', v_game.id, p_pack, p_client_id, v_uid)
  returning id into v_activity;

  for v_q in
    select r.id from (
      select q.id, q.risk, u.uses, u.last_used, x.shuffle,
             public.season_rank(q.cultural_tags, v_day) as season,
             row_number() over (partition by q.risk = 'R2'
                                order by public.season_rank(q.cultural_tags, v_day), u.uses,
                                         u.last_used nulls first, x.shuffle) as nth
      from questions q join content_packs p on p.id = q.pack_id
      left join lateral (
        select count(*) as uses, max(i.created_at) as last_used
        from activity_items i where i.couple_id = v_couple and i.question_id = q.id
      ) u on true
      cross join lateral (select random() as shuffle) x
      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and (p_pack is null or q.pack_id = p_pack)
        and (not p.is_premium or v_premium)
        and (q.tone <> 'flirty' or public.couple_allows_flirty(v_couple))
    ) r
    where r.risk is distinct from 'R2' or r.nth = 1
    order by r.season, r.uses, r.last_used nulls first, r.shuffle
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
revoke execute on function public.start_game(text, text, uuid) from public, anon;
grant execute on function public.start_game(text, text, uuid) to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 11. Locked date ideas (covers only, never the body)
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.locked_date_ideas() returns jsonb
language sql stable security definer set search_path = public as $$
  select case when auth.uid() is null or public.couple_is_premium(public.my_couple_id()) then '[]'::jsonb
  else coalesce((
    select jsonb_agg(jsonb_build_object('id', d.id, 'title', d.title, 'art', d.art, 'tags', to_jsonb(d.tags),
                                        'budget', d.budget, 'minutes', d.minutes) order by d.sort_order, d.id)
    from date_ideas d where d.is_active and d.is_premium), '[]'::jsonb) end
$$;
revoke all on function public.locked_date_ideas() from public, anon;
grant execute on function public.locked_date_ideas() to authenticated;

notify pgrst, 'reload schema';
commit;
