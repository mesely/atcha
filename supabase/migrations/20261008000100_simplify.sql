-- Product simplification: Today is one question, one 5-item quiz and one
-- 5-item game; partner prediction is gone; a revealed activity opens a
-- conversation with emoji reactions; the couple's answer history is a feed.
--
--   1. Taxonomy. Two product categories on game families (quiz | game).
--      Families that only re-worded one interaction are merged: "Tahmin Et"
--      (guess) into the self-answer quiz (predict), "Hangisini Seçerdin?"
--      (would_you_rather) into "Bu mu, O mu?" (this_or_that). Questions are
--      moved, never deleted; the merged families stay as inactive rows so
--      history keeps its titles. Every family plays 5 items.
--   2. Prediction off. New items never allow a guess and never use the
--      predict mode; a guess is no longer required anywhere. Stored
--      predictions stay untouched (history), unused.
--   3. Daily rounds. Per couple and day: one quiz round and one game round,
--      each 5 items of ONE family and ONE pack (the topic), the same for both
--      partners, chosen on the server (deterministic for couple + day).
--   4. Conversations. discussion_messages per activity, readable and
--      writable only by a member who has answered every item of it.
--      Existing reaction notes become the first messages of their threads.
--   5. Reactions. activity_reactions: any number of distinct emoji per user
--      and activity, toggled. Existing single reactions are copied over.
--   6. History. discussion_history / get_discussion read it back.
--   7. Analytics. Event names for the new surfaces.
--
-- Old installed clients keep working: get_today, get_today_menu, react,
-- submit_answer (a prediction is still accepted where an item allows it)
-- and every existing RPC keep their shapes.

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Taxonomy
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.game_types add column if not exists category text not null default 'game';
alter table public.game_types drop constraint if exists game_types_category_check;
alter table public.game_types add constraint game_types_category_check check (category in ('quiz', 'game'));

update public.questions set game_type_id = 'predict' where game_type_id = 'guess';
update public.questions set game_type_id = 'this_or_that' where game_type_id = 'would_you_rather';

insert into public.game_types (id, title, subtitle, mode, round_size, sort_order, is_active, category) values
  ('predict', '{"tr": "Ne Kadar Benziyoruz?", "en": "How Alike Are We?"}'::jsonb,
   '{"tr": "Beş soru. İkiniz de kendiniz için cevaplayın, sonra yan yana görün.", "en": "Five questions. You each answer for yourself, then see them side by side."}'::jsonb,
   'match', 5, 10, true, 'quiz'),
  ('who_more', '{"tr": "Hangimiz Daha...?", "en": "Which of Us...?"}'::jsonb,
   '{"tr": "Beş soru: sen mi, o mu? İkiniz de seçin, sonra karşılaştırın.", "en": "Five questions: you or them? You both pick, then compare."}'::jsonb,
   'who', 5, 20, true, 'quiz'),
  ('this_or_that', '{"tr": "Bu mu, O mu?", "en": "This or That?"}'::jsonb,
   '{"tr": "Beş hızlı seçim. Aynı tarafta mısınız?", "en": "Five quick picks. Are you on the same side?"}'::jsonb,
   'match', 5, 30, true, 'game'),
  ('red_green', '{"tr": "Kırmızı Bayrak / Yeşil Bayrak", "en": "Red Flag / Green Flag"}'::jsonb,
   '{"tr": "Aynı konudan beş davranış. Hangi bayrağı kaldırırdınız?", "en": "Five behaviors on one topic. Which flag would you raise?"}'::jsonb,
   'match', 5, 40, true, 'game'),
  ('what_would_you_do', '{"tr": "Sen Olsan Ne Yapardın?", "en": "What Would You Do?"}'::jsonb,
   '{"tr": "Beş küçük senaryo. İkiniz de seçin, sonra karşılaştırın.", "en": "Five little scenarios. You both pick, then compare."}'::jsonb,
   'match', 5, 50, true, 'game'),
  ('guess', '{"tr": "Tahmin Et", "en": "Guess"}'::jsonb,
   '{"tr": "Küçük alışkanlıklar.", "en": "Little habits."}'::jsonb,
   'match', 5, 90, false, 'quiz'),
  ('would_you_rather', '{"tr": "Hangisini Seçerdin?", "en": "Would You Rather?"}'::jsonb,
   '{"tr": "İki seçenek, tek tercih.", "en": "Two options, one choice."}'::jsonb,
   'match', 5, 91, false, 'game')
on conflict (id) do update set
  title = excluded.title, subtitle = excluded.subtitle, mode = excluded.mode,
  round_size = excluded.round_size, sort_order = excluded.sort_order,
  is_active = excluded.is_active, category = excluded.category;

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Prediction off
-- ─────────────────────────────────────────────────────────────────────────────
-- Every item is created here; whatever a caller asks for, a new item is never
-- a prediction item.
create or replace function public.add_item(
  p_activity uuid, p_couple uuid, p_position int, p_question text, p_mode public.compare_mode, p_allow_prediction boolean
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
    allow_prediction, prompt, options, scale_labels, tone, presentation)
  select p_activity, p_couple, p_position, q.id, q.pack_id, q.format,
    case when p_mode = 'predict' then 'match'::public.compare_mode else p_mode end,
    false, q.prompt, q.options, q.scale_labels, q.tone,
    case when q.game_type_id is null then coalesce(q.presentation, 'question') end
  from questions q where q.id = p_question
  returning id into v_id;
  return v_id;
end $$;
revoke execute on function public.add_item(uuid, uuid, int, text, public.compare_mode, boolean) from public, anon, authenticated;

-- Unchanged except that no item requires a guess any more (older predict
-- items in progress can be finished with an answer alone).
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
grant execute on function public.submit_answer(uuid, jsonb, jsonb, uuid) to authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Daily rounds
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.activities add column if not exists daily_slot text;
alter table public.activities drop constraint if exists activities_daily_slot_check;
alter table public.activities add constraint activities_daily_slot_check
  check (daily_slot is null or (daily_slot in ('quiz', 'game') and daily_pick_day is not null));

-- The single-item picks of the previous menu stay unique per family; the
-- new rounds are unique per slot.
drop index if exists public.activities_one_pick_per_family;
create unique index activities_one_pick_per_family
  on public.activities (couple_id, daily_pick_day, game_type_id)
  where daily_pick_day is not null and daily_slot is null;
create unique index if not exists activities_one_daily_round
  on public.activities (couple_id, daily_pick_day, daily_slot)
  where daily_slot is not null;

-- Today's quiz and game rounds for an active couple (no-op otherwise).
--
-- A round is one family + one pack with at least 5 eligible questions.
-- Order: a different family than the slot's previous round, then the pair
-- the couple has used least recently (never used first), then a hash of
-- couple, day and pair (deterministic, varies by day). Within the pair:
-- quick (structured) items before free text, then the couple's least-used
-- questions, then the same kind of hash. Free couples
-- draw from free packs; flirty needs mutual consent (pack and question).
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
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  -- One creator per couple and day; a concurrent request then finds the rows.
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
      having count(*) >= 5
    ) x on true
    where g.is_active and g.category = v_slot
    order by
      (g.id is not distinct from v_prev_game),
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
      select q.id
      from questions q join content_packs p on p.id = q.pack_id
      left join lateral (
        select count(*) as uses, max(i.created_at) as last_used
        from activity_items i where i.couple_id = p_couple and i.question_id = q.id
      ) u on true
      where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
        and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      order by (q.format = 'text'), u.uses, u.last_used nulls first,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id)
      limit 5
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $$;
revoke execute on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

-- Counts and status of one activity for the caller (booleans and counts
-- only, never content).
create or replace function public.activity_progress(p_activity uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'total', count(*),
    'my_answered', count(*) filter (where exists (
      select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid())),
    'partner_answered', count(*) filter (where exists (
      select 1 from answers x where x.item_id = i.id and x.user_id = public.partner_id())),
    'revealed', count(*) filter (where i.revealed_at is not null)
  )
  from activity_items i
  join activities a on a.id = i.activity_id
  where i.activity_id = p_activity and public.is_couple_member(a.couple_id)
$$;
revoke execute on function public.activity_progress(uuid) from public, anon, authenticated;


-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Conversations
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.discussion_messages (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.activities (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  client_id uuid not null unique,
  created_at timestamptz not null default now()
);
create index if not exists discussion_messages_activity on public.discussion_messages (activity_id, created_at);
create index if not exists discussion_messages_couple on public.discussion_messages (couple_id, created_at desc);
create index if not exists discussion_messages_user on public.discussion_messages (user_id, created_at desc);

-- A member may talk about (and react to) an activity once they have
-- answered every item of it: nothing said there can colour their own
-- answer, and a partner who has not answered yet reads nothing. Used by
-- the RLS policies below, so `authenticated` keeps execute (it only
-- answers about the caller's own couple).
create or replace function public.can_discuss(p_activity uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
      select 1 from activities a where a.id = p_activity and public.is_couple_member(a.couple_id))
    and exists (select 1 from activity_items i where i.activity_id = p_activity)
    and not exists (
      select 1 from activity_items i
      where i.activity_id = p_activity
        and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid()))
$$;

alter table public.discussion_messages enable row level security;
drop policy if exists discussion_messages_read on public.discussion_messages;
create policy discussion_messages_read on public.discussion_messages for select to authenticated
  using (public.is_couple_member(couple_id) and public.can_discuss(activity_id));
revoke all on public.discussion_messages from anon;
revoke insert, update, delete on public.discussion_messages from authenticated;

create or replace function public.message_json(m discussion_messages) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('id', m.id, 'activity_id', m.activity_id, 'user_id', m.user_id,
    'body', m.body, 'client_id', m.client_id, 'created_at', m.created_at, 'mine', m.user_id = auth.uid())
$$;

-- Sends a message to the thread of an activity. Idempotent by client id
-- (a retry returns the stored message). 1–1000 characters after trimming;
-- control characters other than line breaks are removed. At most 120
-- messages per user per hour.
create or replace function public.send_message(p_activity uuid, p_body text, p_client_id uuid)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_existing discussion_messages;
  v_activity activities;
  v_body text;
  v_row discussion_messages;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_client_id is null then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  select * into v_existing from discussion_messages where client_id = p_client_id;
  if v_existing.id is not null then
    if v_existing.user_id <> v_uid or v_existing.activity_id <> p_activity then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    return public.message_json(v_existing);
  end if;
  select * into v_activity from activities where id = p_activity;
  if v_activity.id is null or not public.can_discuss(p_activity) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_body := btrim(regexp_replace(coalesce(p_body, ''), '[\x01-\x09\x0B-\x1F\x7F]', '', 'g'));
  if char_length(v_body) < 1 or char_length(v_body) > 1000 then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if (select count(*) from (
        select 1 from discussion_messages
        where user_id = v_uid and created_at > now() - interval '1 hour' limit 120) recent) >= 120 then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;
  insert into discussion_messages (activity_id, couple_id, user_id, body, client_id)
  values (p_activity, v_activity.couple_id, v_uid, v_body, p_client_id)
  returning * into v_row;
  return public.message_json(v_row);
end $$;

-- Existing reaction notes are the first messages of their threads (the
-- words their author wrote, at the time they wrote them).
insert into public.discussion_messages (activity_id, couple_id, user_id, body, client_id, created_at)
select i.activity_id, r.couple_id, r.user_id, btrim(r.note),
       md5('reaction_note:' || r.item_id::text || ':' || r.user_id::text)::uuid, r.created_at
from public.reactions r join public.activity_items i on i.id = r.item_id
where r.note is not null and char_length(btrim(r.note)) between 1 and 1000
on conflict (client_id) do nothing;

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. Reactions
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.activity_reactions (
  activity_id uuid not null references public.activities (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  emoji text not null check (
    char_length(emoji) between 1 and 16
    and emoji ~ '[^\x01-\x7F]'
    and emoji !~ '[[:space:]<>"''\\]'),
  created_at timestamptz not null default now(),
  primary key (activity_id, user_id, emoji)
);
create index if not exists activity_reactions_couple on public.activity_reactions (couple_id);

alter table public.activity_reactions enable row level security;
drop policy if exists activity_reactions_read on public.activity_reactions;
create policy activity_reactions_read on public.activity_reactions for select to authenticated
  using (public.is_couple_member(couple_id) and public.can_discuss(activity_id));
revoke all on public.activity_reactions from anon;
revoke insert, update, delete on public.activity_reactions from authenticated;

-- [{emoji, count, mine, users: [user ids]}], most used first, then oldest.
create or replace function public.activity_reaction_summary(p_activity uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'emoji', s.emoji, 'count', s.n, 'mine', s.mine, 'users', s.users)
      order by s.n desc, s.first_at, s.emoji), '[]'::jsonb)
  from (
    select r.emoji, count(*) as n, bool_or(r.user_id = auth.uid()) as mine,
           jsonb_agg(r.user_id order by r.created_at) as users, min(r.created_at) as first_at
    from activity_reactions r
    join couple_members m on m.couple_id = r.couple_id and m.user_id = r.user_id and m.left_at is null
    where r.activity_id = p_activity
    group by r.emoji
  ) s
$$;

-- Adds ([p_on] true) or removes one emoji of the caller's on an activity.
-- Returns the activity's summary. At most 24 distinct emoji per person.
create or replace function public.toggle_reaction(p_activity uuid, p_emoji text, p_on boolean)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_activity activities;
  v_emoji text := btrim(coalesce(p_emoji, ''));
  v_first uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_activity from activities where id = p_activity;
  if v_activity.id is null or not public.can_discuss(p_activity) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if char_length(v_emoji) not between 1 and 16 or v_emoji !~ '[^\x01-\x7F]'
     or v_emoji ~ '[[:space:]<>"''\\]' then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if coalesce(p_on, true) then
    if (select count(*) from activity_reactions where activity_id = p_activity and user_id = v_uid
        and emoji <> v_emoji) >= 24 then
      raise exception 'rate_limited' using errcode = 'P0001';
    end if;
    insert into activity_reactions (activity_id, user_id, couple_id, emoji)
    values (p_activity, v_uid, v_activity.couple_id, v_emoji)
    on conflict do nothing;
    if found then
      select i.id into v_first from activity_items i where i.activity_id = p_activity order by i.position limit 1;
      perform public.notify_partner('partner_reacted', v_first);
    end if;
  else
    delete from activity_reactions where activity_id = p_activity and user_id = v_uid and emoji = v_emoji;
  end if;
  return public.activity_reaction_summary(p_activity);
end $$;

-- The single reaction each person had per item is now an emoji on the
-- item's activity.
insert into public.activity_reactions (activity_id, user_id, couple_id, emoji, created_at)
select i.activity_id, r.user_id, r.couple_id,
       case r.kind::text
         when 'heart' then '❤️' when 'me_too' then '🙌' when 'didnt_know' then '😮'
         when 'lets_talk' then '💬' when 'laugh' then '😂' else '❤️' end,
       min(r.created_at)
from public.reactions r join public.activity_items i on i.id = r.item_id
where r.kind is not null
group by 1, 2, 3, 4
on conflict do nothing;

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. History and one conversation
-- ─────────────────────────────────────────────────────────────────────────────
-- The product category of an activity: question (daily, own questions,
-- guides), quiz or game (from the family).
create or replace function public.activity_category(p_activity activities) returns text
language sql stable security definer set search_path = public as $$
  select case
    when p_activity.kind in ('daily', 'custom', 'guide') then 'question'
    else coalesce((select g.category from game_types g where g.id = p_activity.game_type_id), 'game')
  end
$$;

-- Both answers of an item for the caller: always their own, the partner's
-- only once revealed (the reveal rule).
create or replace function public.item_answers_json(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'mine', (select x.value from answers x where x.item_id = p_item and x.user_id = auth.uid()),
    'partner', case when public.is_item_revealed(p_item) then
      (select x.value from answers x where x.item_id = p_item and x.user_id = public.partner_id()) end)
$$;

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
    'last_message_at', (select max(m.created_at) from discussion_messages m where m.activity_id = p_activity.id)
  ) || public.activity_progress(p_activity.id)
  from couples c where c.id = p_activity.couple_id
$$;

-- The couple's conversation history: every activity the caller has
-- answered completely, newest activity first (the latest of: your answer,
-- the reveal, the last message). p_filter: all | question | quiz | game.
-- Next page: the last row's (at, id).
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
          (select max(m.created_at) from discussion_messages m where m.activity_id = a.id))
        from activity_items i
        left join answers x on x.item_id = i.id and x.user_id = auth.uid()
        where i.activity_id = a.id) as at
      from activities a
      where a.couple_id = v_couple
        and exists (select 1 from activity_items i where i.activity_id = a.id)
        and not exists (
          select 1 from activity_items i where i.activity_id = a.id
            and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid()))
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

-- One activity's result and conversation:
--   { …discussion_row, can_discuss,
--     items: [{id, position, prompt, format, mode, options, scale_labels,
--              presentation, revealed, mine, partner}],
--     messages: [message] (oldest first, the latest 300) }
-- Without can_discuss (not every item answered yet) items carry only your
-- own answers and there are no messages or reactions.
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
              order by created_at desc, id desc limit 300) m) else '[]'::jsonb end);
end $$;

create or replace function public.daily_round_json(p_couple uuid, p_day date, p_slot text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'slot', a.daily_slot, 'activity_id', a.id, 'game_type_id', g.id, 'category', g.category,
    'title', g.title, 'subtitle', g.subtitle, 'mode', g.mode,
    'completed_at', a.completed_at,
    'pack', (select jsonb_build_object('id', p.id, 'title', p.title, 'tone', p.tone,
                                       'is_premium', p.is_premium, 'art', p.art)
             from content_packs p where p.id = a.pack_id),
    'first_prompt', (select i.prompt from activity_items i where i.activity_id = a.id order by i.position limit 1),
    'message_count', (select count(*) from discussion_messages m where m.activity_id = a.id)
  ) || public.activity_progress(a.id)
  from activities a join game_types g on g.id = a.game_type_id
  where a.couple_id = p_couple and a.daily_pick_day = p_day and a.daily_slot = p_slot
$$;

-- The two daily rounds (also part of get_today_all).
--   { …get_today, rounds: { day, partner_required, quiz: round|null,
--                           game: round|null } }
-- A round: { slot, activity_id, game_type_id, category, title, subtitle,
--   mode, completed_at, pack {id,title,tone,is_premium,art}, first_prompt,
--   message_count, total, my_answered, partner_answered, revealed }.
create or replace function public.get_today_rounds(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
  v_day date;
  v_active boolean;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(p_timezone);
  v_day := public.couple_day(v_couple);
  v_active := (select status from couples where id = v_couple) = 'active';
  perform public.ensure_daily_rounds(v_couple, v_day);
  return jsonb_build_object(
    'day', v_day,
    'is_premium', coalesce(public.couple_is_premium(v_couple), false),
    'partner_required', not v_active,
    'quiz', public.daily_round_json(v_couple, v_day, 'quiz'),
    'game', public.daily_round_json(v_couple, v_day, 'game'));
end $$;

-- Today in one round trip:
--   { …get_today, rounds: get_today_rounds,
--     answers: [{item_id, user_id, value, updated_at}] (the daily item's rows
--       the caller may read: their own, the partner's once revealed),
--     discussion: {reactions, message_count} | null (once the caller may
--       talk about today's question) }
create or replace function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_today jsonb := coalesce(public.get_today(p_timezone), '{}'::jsonb);
  v_item uuid := nullif(v_today -> 'item' ->> 'id', '')::uuid;
  v_activity uuid := nullif(v_today -> 'item' ->> 'activity_id', '')::uuid;
begin
  return v_today || jsonb_build_object(
    'rounds', public.get_today_rounds(p_timezone),
    'answers', (
      select coalesce(jsonb_agg(jsonb_build_object('item_id', x.item_id, 'user_id', x.user_id,
               'value', x.value, 'updated_at', x.updated_at) order by x.created_at), '[]'::jsonb)
      from answers x
      where v_item is not null and x.item_id = v_item
        and public.is_couple_member(x.couple_id)
        and (x.user_id = auth.uid() or public.is_item_revealed(v_item))),
    'discussion', case when v_activity is not null and public.can_discuss(v_activity) then
      jsonb_build_object(
        'reactions', public.activity_reaction_summary(v_activity),
        'message_count', (select count(*) from discussion_messages m where m.activity_id = v_activity))
      end);
end $$;

-- play_catalog: unchanged except that each family carries its product
-- category (quiz | game), so Keşfet groups them without a client table.
create or replace function public.play_catalog() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_premium boolean;
  v_flirty boolean;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
  return jsonb_build_object(
    'is_premium', v_premium,
    'free_games_per_day', public.free_games_per_day(),
    'games', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'mode', g.mode,
        'round_size', g.round_size, 'category', g.category,
        'packs', (
          select coalesce(jsonb_agg(jsonb_build_object(
            'id', p.id, 'title', p.title, 'description', p.description, 'tone', p.tone,
            'is_premium', p.is_premium, 'locked', p.is_premium and not v_premium,
            'question_count', x.n
          ) order by p.sort_order, p.id), '[]'::jsonb)
          from content_packs p
          join lateral (
            select count(*) as n from questions q
            where q.pack_id = p.id and q.game_type_id = g.id and q.is_active
          ) x on x.n > 0
          where p.is_active and (p.tone <> 'flirty' or v_flirty)
        )
      ) order by g.sort_order, g.id), '[]'::jsonb)
      from game_types g where g.is_active
    ),
    'date_ideas', jsonb_build_object(
      'available', (select count(*) from date_ideas d where d.is_active and (not d.is_premium or v_premium)),
      'locked', (select count(*) from date_ideas d where d.is_active and d.is_premium and not v_premium)
    )
  );
end $$;

-- get_session: unchanged except daily_pick_day and daily_slot (a round of
-- Today), so the client can tell Today's quiz and game from Keşfet rounds.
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
          'outcome', public.item_outcome(i.id))
        || public.item_status(i.id)
        order by i.position), '[]'::jsonb)
      from activity_items i where i.activity_id = v_activity.id
    )
  );
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- 7. Analytics
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.analytics_events drop constraint if exists analytics_events_name_check;
alter table public.analytics_events add constraint analytics_events_name_check check (name in (
  'onboarding_started', 'onboarding_completed', 'partner_invite_created', 'partner_invite_shared',
  'partner_connected', 'daily_activity_opened', 'activity_answered', 'reveal_completed', 'reaction_added',
  'game_started', 'game_completed', 'memory_created', 'premium_viewed', 'purchase_started',
  'purchase_completed', 'purchase_cancelled', 'purchase_restored', 'notification_opened', 'date_idea_saved',
  'guide_started', 'guide_completed', 'item_saved', 'question_asked', 'theme_opened', 'insights_viewed',
  'today_question_opened', 'today_question_answered', 'today_quiz_opened', 'today_quiz_completed',
  'today_game_opened', 'today_game_completed', 'explore_activity_opened', 'discussion_message_sent',
  'reaction_removed', 'timeline_opened', 'discuss_opened'));

create or replace function public.track(p_name text, p_props jsonb default '{}'::jsonb) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_clean jsonb := '{}'::jsonb;
  v_key text;
  v_val jsonb;
begin
  if auth.uid() is null then
    return;
  end if;
  if (select count(*) from (
        select 1 from analytics_events
        where user_id = auth.uid() and created_at > now() - interval '1 hour'
        limit 300) recent) >= 300 then
    return;
  end if;
  for v_key, v_val in select * from jsonb_each(coalesce(p_props, '{}'::jsonb)) loop
    if v_key in ('game_type', 'pack_id', 'source', 'platform', 'step', 'format', 'product_id', 'count',
                 'guide_id', 'presentation', 'category', 'slot')
       and jsonb_typeof(v_val) in ('string', 'number', 'boolean')
       and char_length(v_val::text) <= 64 then
      v_clean := v_clean || jsonb_build_object(v_key, v_val);
    end if;
  end loop;
  insert into analytics_events (user_id, couple_id, name, props)
  values (auth.uid(), public.my_couple_id(), p_name, v_clean);
exception when check_violation then
  return;
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Grants
-- ─────────────────────────────────────────────────────────────────────────────
revoke execute on all functions in schema public from public, anon;
revoke execute on function public.message_json(public.discussion_messages) from authenticated;
revoke execute on function public.activity_reaction_summary(uuid) from authenticated;
revoke execute on function public.activity_category(public.activities) from authenticated;
revoke execute on function public.item_answers_json(uuid) from authenticated;
revoke execute on function public.discussion_row(public.activities) from authenticated;
revoke execute on function public.daily_round_json(uuid, date, text) from authenticated;
grant execute on function public.send_message(uuid, text, uuid) to authenticated;
grant execute on function public.toggle_reaction(uuid, text, boolean) to authenticated;
grant execute on function public.discussion_history(text, timestamptz, uuid, integer) to authenticated;
grant execute on function public.get_discussion(uuid) to authenticated;
grant execute on function public.get_today_rounds(text) to authenticated;
grant execute on function public.get_today_all(text) to authenticated;
grant execute on function public.play_catalog() to authenticated;
grant execute on function public.get_session(uuid) to authenticated;
grant execute on function public.track(text, jsonb) to authenticated;
