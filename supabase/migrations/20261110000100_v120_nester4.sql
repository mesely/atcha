-- Atcha HS 1.2 — Neşter IV (docs/release-1.2/ATCHA_1.2_NESTER_4.md).
--
-- Bugün is one topic a day, in three steps on that topic:
--   1. Isınma: a round from the topic, its game drawn at random each day among Hızlı Tur, Hangimiz Daha...?,
--      Hangi Bayrak?, Fark Ettim and Merdiven (never yesterday's game);
--   2. Günün sorusu: an open question from the topic;
--   3. Yolculuk: one single-question step of a journey on the topic (guides.is_bit; Keşfet keeps the full
--      journeys, the steps are hidden from its catalogue).
-- "Bu akşam birlikte" leaves Today (the owner meant the journeys); its tables and history stay.
--
-- Haftanın Quizi: a two-option elimination bracket of 16 or 32 relationship options, played live together:
-- each of you taps an option (your face appears on it, the partner's on theirs) and the option you both
-- tap goes on. One a week (more if you like), invitations through the existing notification pipeline.
-- The ranking week of Haftanın oyunu (films and series) is retired: the weekly game is the duel and the
-- auction, and the film list leaves the auction.
begin;

-- ─── journey steps ──────────────────────────────────────────────────────────────────────────────
alter table public.guides add column if not exists is_bit boolean not null default false;
-- Threads (Neşter IV, round 3): the sub-idea of a topic an item belongs to; a day is built from one thread,
-- and a thread waits before it comes back (tool/v120/q4/threads/<topic>.tsv).
alter table public.questions add column if not exists thread text;
alter table public.guides add column if not exists thread text;
alter table public.guides add column if not exists parent_guide text references public.guides (id);

-- A step of a journey is a guide activity picked for the day.
alter table public.activities drop constraint if exists activities_daily_slot_check;
alter table public.activities add constraint activities_daily_slot_check
  check (daily_slot is null or (daily_slot in ('quiz', 'game', 'journey') and daily_pick_day is not null));
alter table public.activities drop constraint if exists activities_daily_pick_is_game;
alter table public.activities add constraint activities_daily_pick_is_game
  check (daily_pick_day is null or kind = 'game' or (kind = 'guide' and daily_slot = 'journey'));

-- Today is free, its journey step included; Keşfet's journeys stay Atcha+.
create or replace function public.activities_respect_access() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if ((new.kind = 'game' and new.daily_pick_day is null) or (new.kind = 'guide' and new.daily_slot is null))
     and public.couple_access(new.couple_id) = 'free' then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return new;
end $$;
revoke all on function public.activities_respect_access() from public, anon, authenticated;

-- Keşfet's journeys: the full guides only.
create or replace function public.guide_catalog() returns jsonb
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
    'guides', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', g.id, 'pack_id', g.pack_id, 'category', g.category, 'title', g.title, 'subtitle', g.subtitle,
        'intro', g.intro, 'minutes', g.minutes, 'tone', g.tone, 'is_premium', g.is_premium,
        'locked', public.couple_access(v_couple) = 'free' or (g.is_premium and not v_premium), 'art', g.art,
        'step_count', jsonb_array_length(g.steps),
        'answer_count', (select count(*) from jsonb_array_elements(g.steps) s where s ->> 'kind' = 'answer'),
        'active_session', (
          select a.id from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is null
          order by a.created_at desc limit 1),
        'completed_count', (
          select count(*) from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is not null)
      ) order by case when v_premium then public.preference_affinity(v_couple, g.pack_id) else 0 end desc, g.sort_order, g.id), '[]'::jsonb)
      from guides g
      where g.is_active and not g.is_bit and (g.tone <> 'flirty' or v_flirty)
    )
  );
end $$;

-- ─── the day's topic ────────────────────────────────────────────────────────────────────────────
create table if not exists public.daily_topics (
  couple_id uuid not null references public.couples (id) on delete cascade,
  day date not null,
  pack_id text not null references public.content_packs (id),
  game_type_id text references public.game_types (id),
  thread text,
  primary key (couple_id, day)
);
alter table public.daily_topics add column if not exists thread text;
alter table public.daily_topics enable row level security;
drop policy if exists daily_topics_read on public.daily_topics;
create policy daily_topics_read on public.daily_topics for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.daily_topics from anon;
revoke insert, update, delete on public.daily_topics from authenticated;

-- The topics Today draws from, for this couple: the everyday ones, Uzak Mesafe for a long-distance couple,
-- the closeness ones for a couple that opened them.
create or replace function public.today_packs(p_couple uuid) returns text[]
language sql stable security definer set search_path = public as $$
  select array_agg(p.id order by p.id)
  from content_packs p
  where p.is_active
    and p.id in ('anilar', 'derin', 'eglenceli', 'iletisim', 'iyi_haber', 'romantik', 'sosyal_hayat',
                 'takdir_minnet', 'gelecek', 'yanimda', 'uzak_mesafe', 'flortoz', 'dokunus', 'yakinlik', 'arzu',
                 'cesur_gece')
    and (p.id <> 'uzak_mesafe' or coalesce((select long_distance from couples where id = p_couple), false))
    -- Bugün is free every day, on every one of its topics (Atcha+ opens the whole of Keşfet)
    -- Romantik is an everyday topic (its flirty cards still need the switch, item by item)
    and (p.intimacy_tier = 0 or p.id = 'romantik'
         or (p.intimacy_tier <= public.daily_intimacy_ceiling(p_couple, public.couple_day(p_couple))
             and public.couple_allows_flirty(p_couple)))
    and (not p.requires_intimate or public.couple_allows_intimate(p_couple))
    and (p.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
$$;
revoke all on function public.today_packs(uuid) from public, anon, authenticated;

-- How many cards a warm-up round has: Hızlı Tur 4, Fark Ettim 2 (written), the others 3.
create or replace function public.daily_round_size(p_game text, p_slot text) returns integer
language sql immutable set search_path = public as $$
  select case p_game when 'hizli_tur' then 4 when 'fark_ettim' then 2 else 3 end
$$;
revoke all on function public.daily_round_size(text, text) from public, anon, authenticated;

-- Unseen questions of a family in a pack, as this couple may see them.
create or replace function public.topic_fresh(p_couple uuid, p_pack text, p_game text) returns integer
language sql stable security definer set search_path = public as $$
  select count(*)::int from questions q
  where q.is_active and q.pack_id = p_pack
    and (case when p_game is null then q.game_type_id is null and q.daily_rank is not null
              else q.game_type_id = p_game end)
    and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
    and public.content_fits(q.locales, public.couple_languages(p_couple))
    and q.id not in (select u.question_id from public.seen_questions(p_couple) u where u.question_id is not null)
    and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
$$;
revoke all on function public.topic_fresh(uuid, text, text) from public, anon, authenticated;

create or replace function public.topic_fresh_bits(p_couple uuid, p_pack text) returns integer
language sql stable security definer set search_path = public as $$
  select count(*)::int from guides g
  where g.is_active and g.is_bit and g.pack_id = p_pack
    and (g.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
    and not exists (select 1 from activities a where a.couple_id = p_couple and a.guide_id = g.id)
$$;
revoke all on function public.topic_fresh_bits(uuid, text) from public, anon, authenticated;

-- A family can fill today's warm-up round of a topic with unseen cards (Merdiven: one step on each of its
-- three depths). The topic ranking and the game draw ask the same question, so a topic that wins the
-- ranking never falls back to replayed cards.
create or replace function public.topic_game_ok(p_couple uuid, p_pack text, p_game text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from game_types gt where gt.id = p_game and gt.is_active)
    and public.topic_fresh(p_couple, p_pack, p_game) >= public.daily_round_size(p_game, 'quiz')
    and (p_game <> 'merdiven' or (
      select count(distinct coalesce(q.depth, 2)) from questions q
      where q.is_active and q.pack_id = p_pack and q.game_type_id = 'merdiven'
        and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
        and public.content_fits(q.locales, public.couple_languages(p_couple))
        and q.id not in (select u.question_id from public.seen_questions(p_couple) u where u.question_id is not null)
        and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)) = 3)
$$;
revoke all on function public.topic_game_ok(uuid, text, text) from public, anon, authenticated;

-- The day's topic and its warm-up game, chosen once and kept (every step of the day reads it).
-- A topic that can fill all three steps with unseen content comes first; closeness topics only on the
-- closeness evenings (Wednesday, Friday, Saturday); a topic waits ten days; the game is drawn among the five
-- the topic can fill, never yesterday's, the written ones at most every fourth day, the least played first.
create or replace function public.ensure_daily_topic(p_couple uuid, p_day date) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_pack text;
  v_game text;
  v_prev text;
  v_thread text;
  v_seen text[];
  v_no_written boolean;
  v_dow integer := extract(isodow from p_day)::int;
begin
  select pack_id into v_pack from daily_topics where couple_id = p_couple and day = p_day;
  if v_pack is not null then
    return v_pack;
  end if;
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return null;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('daily_topic:' || p_couple::text || ':' || p_day::text, 0));
  select pack_id into v_pack from daily_topics where couple_id = p_couple and day = p_day;
  if v_pack is not null then
    return v_pack;
  end if;
  select game_type_id into v_prev from daily_topics where couple_id = p_couple and day = p_day - 1;
  v_no_written := v_dow in (6, 7)
    or exists (select 1 from daily_topics d where d.couple_id = p_couple and d.day between p_day - 3 and p_day - 1
               and d.game_type_id in ('fark_ettim', 'merdiven'))
    or (select count(*) from daily_topics d where d.couple_id = p_couple and d.day between p_day - 6 and p_day - 1
          and d.game_type_id in ('fark_ettim', 'merdiven')) >= 2;

  select t.p into v_pack
  from unnest(public.today_packs(p_couple)) t(p)
  join content_packs cp on cp.id = t.p
  order by
    -- all three steps can be filled with unseen things
    (public.topic_fresh(p_couple, t.p, null) = 0),
    (public.topic_fresh_bits(p_couple, t.p) = 0),
    not exists (select 1 from unnest(array['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']) f(g)
                where public.topic_game_ok(p_couple, t.p, f.g)),
    -- and a game other than yesterday's
    not exists (select 1 from unnest(array['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']) f(g)
                where f.g is distinct from v_prev and public.topic_game_ok(p_couple, t.p, f.g)),
    -- on a day with no written warm-up (the weekend, or one in the last three days, or two this week), a topic
    -- that can play a tap game other than yesterday's
    (v_no_written and not exists (select 1 from unnest(array['hizli_tur', 'who_more', 'red_green']) f(g)
                                  where f.g is distinct from v_prev and public.topic_game_ok(p_couple, t.p, f.g))),
    -- closeness topics only on their evenings (Wednesday, Friday, Saturday, when both opened them)
    (t.p in ('flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece')
       and not (v_dow in (3, 5, 6) and public.couple_allows_flirty(p_couple))),
    -- a topic waits eight days, a closeness topic six (so its evenings fill), a long-distance couple's own
    -- topic four
    exists (select 1 from daily_topics d where d.couple_id = p_couple and d.pack_id = t.p
            and d.day between p_day - (case when t.p = 'uzak_mesafe' then 3
                                            when t.p in ('flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece') then 5
                                            else 7 end) and p_day - 1),
    -- a long-distance couple's own topic comes back on its fifth day
    not (t.p = 'uzak_mesafe' and not exists (select 1 from daily_topics d where d.couple_id = p_couple
           and d.pack_id = t.p and d.day between p_day - 4 and p_day - 1)),
    -- and the closeness evenings prefer a closeness topic that has waited, two evenings a week at most
    (t.p not in ('flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece')
       and v_dow in (3, 5, 6) and public.couple_allows_flirty(p_couple)
       and (select count(*) from daily_topics d where d.couple_id = p_couple and d.day between p_day - 6 and p_day - 1
              and d.pack_id in ('flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece')) < 2),
    (t.p in ('flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece')
       and (select count(*) from daily_topics d where d.couple_id = p_couple and d.day between p_day - 6 and p_day - 1
              and d.pack_id in ('flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece')) >= 2),
    -- never the same topic on the same weekday as last week (no "Saturday is Cesur gece")
    exists (select 1 from daily_topics d where d.couple_id = p_couple and d.pack_id = t.p and d.day = p_day - 7),
    -- a topic away for two weeks comes first; otherwise the order is shuffled, never a fixed cycle
    coalesce((select max(d.day) from daily_topics d where d.couple_id = p_couple and d.pack_id = t.p), date '2000-01-01')
      >= p_day - 14,
    md5(p_couple::text || ':' || p_day::text || ':' || t.p)
  limit 1;
  if v_pack is null then
    return null;
  end if;

  -- The thread and the game together: a thread the topic has not had for a month, that can fill the day
  -- question, the journey step and the warm-up round with unseen things; then the game as before.
  v_seen := array(select u.question_id from public.seen_questions(p_couple) u where u.question_id is not null);
  select x.th, x.g into v_thread, v_game
  from (select th.th, f.g
        from (select q.thread th from questions q where q.is_active and q.pack_id = v_pack and q.thread is not null
              union
              select g.thread from guides g where g.is_active and g.is_bit and g.pack_id = v_pack and g.thread is not null) th
        cross join unnest(array['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']) f(g)
        where public.topic_game_ok(p_couple, v_pack, f.g)) x
  order by
    -- never yesterday's game
    (x.g is not distinct from v_prev),
    -- the written games (Fark Ettim, Merdiven): never on the weekend (the quiz is there), at most twice a
    -- week and never within three days of another; the tap games keep the warm-up quick
    (x.g in ('fark_ettim', 'merdiven') and (v_dow in (6, 7)
       or exists (select 1 from daily_topics d where d.couple_id = p_couple and d.day between p_day - 3 and p_day - 1
                  and d.game_type_id in ('fark_ettim', 'merdiven'))
       or (select count(*) from daily_topics d where d.couple_id = p_couple and d.day between p_day - 6 and p_day - 1
             and d.game_type_id in ('fark_ettim', 'merdiven')) >= 2)),
    exists (select 1 from daily_topics d where d.couple_id = p_couple and d.pack_id = v_pack and d.thread = x.th
            and d.day > p_day - 30),
    -- nor an idea the last three days had in another topic (zor_gunler_ve_cesaret after zor_anda_cesaret)
    exists (select 1 from daily_topics d
            cross join unnest(string_to_array(d.thread, '_')) a(w)
            join unnest(string_to_array(x.th, '_')) b(w) on b.w = a.w
            where d.couple_id = p_couple and d.day between p_day - 3 and p_day - 1 and length(a.w) >= 4),
    not exists (select 1 from questions q where q.is_active and q.pack_id = v_pack and q.thread = x.th
                and q.game_type_id is null and q.daily_rank is not null and not (q.id = any(v_seen))
                and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))),
    not exists (select 1 from guides g where g.is_active and g.is_bit and g.pack_id = v_pack and g.thread = x.th
                and (g.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
                and not exists (select 1 from activities a where a.couple_id = p_couple and a.guide_id = g.id)),
    (select count(*) from questions q where q.is_active and q.pack_id = v_pack and q.thread = x.th
       and q.game_type_id = x.g and not (q.id = any(v_seen))
       and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))) < public.daily_round_size(x.g, 'quiz'),
    -- the least played this past week
    (select count(*) from daily_topics d where d.couple_id = p_couple and d.game_type_id = x.g
       and d.day between p_day - 6 and p_day - 1),
    -- the most warm-up cards in the thread
    -(select count(*) from questions q where q.is_active and q.pack_id = v_pack and q.thread = x.th
        and q.game_type_id = x.g and not (q.id = any(v_seen))),
    md5(p_couple::text || ':' || p_day::text || ':thread:' || x.th || ':' || x.g)
  limit 1;
  if v_game is null then
    select f.g into v_game
    from unnest(array['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']) f(g)
    where public.topic_game_ok(p_couple, v_pack, f.g)
    order by (f.g is not distinct from v_prev),
             (f.g in ('fark_ettim', 'merdiven') and (v_dow in (6, 7)
                or exists (select 1 from daily_topics d where d.couple_id = p_couple and d.day between p_day - 3
                           and p_day - 1 and d.game_type_id in ('fark_ettim', 'merdiven'))
                or (select count(*) from daily_topics d where d.couple_id = p_couple and d.day between p_day - 6
                      and p_day - 1 and d.game_type_id in ('fark_ettim', 'merdiven')) >= 2)),
             (select count(*) from daily_topics d where d.couple_id = p_couple and d.game_type_id = f.g
                and d.day between p_day - 6 and p_day - 1),
             md5(p_couple::text || ':' || p_day::text || ':game:' || f.g)
    limit 1;
  end if;
  if v_game is null then
    -- Everything of the topic was seen: the topic stays, its game comes back with the cards seen longest ago.
    select f.g into v_game
    from unnest(array['hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']) f(g)
    join game_types gt on gt.id = f.g and gt.is_active
    where (select count(*) from questions q where q.is_active and q.pack_id = v_pack and q.game_type_id = f.g
             and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))) >= public.daily_round_size(f.g, 'quiz')
      and f.g <> 'merdiven'
    order by (f.g is not distinct from v_prev), md5(p_couple::text || ':' || p_day::text || ':game:' || f.g)
    limit 1;
  end if;

  insert into daily_topics (couple_id, day, pack_id, game_type_id, thread)
  values (p_couple, p_day, v_pack, v_game, v_thread)
  on conflict (couple_id, day) do nothing;
  return v_pack;
end $$;
revoke all on function public.ensure_daily_topic(uuid, date) from public, anon, authenticated;

-- ─── the warm-up: one round from the topic ──────────────────────────────────────────────────────
alter function public.ensure_daily_rounds(uuid, date) rename to ensure_daily_rounds_n3;
revoke all on function public.ensure_daily_rounds_n3(uuid, date) from public, anon, authenticated;

create function public.ensure_daily_rounds(p_couple uuid, p_day date default null) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_day date := coalesce(p_day, public.couple_day(p_couple));
  v_topic daily_topics;
  v_game game_types;
  v_activity uuid;
  v_q record;
  v_pos integer := 0;
  v_langs text[] := public.couple_languages(p_couple);
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_depth integer := public.daily_depth_ceiling(p_couple, v_day);
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day and daily_slot = 'quiz') then
    return;
  end if;
  perform public.ensure_daily_topic(p_couple, v_day);
  select * into v_topic from daily_topics where couple_id = p_couple and day = v_day;
  if v_topic.game_type_id is null then
    -- No topic can fill a round: the previous picker (any topic) keeps the day from going empty.
    perform public.ensure_daily_rounds_n3(p_couple, v_day);
    return;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('daily_rounds:' || p_couple::text || ':' || v_day::text, 0));
  if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day and daily_slot = 'quiz') then
    return;
  end if;
  select * into v_game from game_types where id = v_topic.game_type_id;

  insert into activities (couple_id, kind, game_type_id, pack_id, daily_pick_day, daily_slot)
  values (p_couple, 'game', v_game.id, v_topic.pack_id, v_day, 'quiz')
  returning id into v_activity;

  for v_q in
    select q.id from questions q
    left join public.seen_questions(p_couple) u on u.question_id = q.id
    where q.is_active and q.pack_id = v_topic.pack_id and q.game_type_id = v_game.id
      and (q.tone <> 'flirty' or v_flirty)
      and public.content_fits(q.locales, v_langs)
      and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
    order by (u.last_used is not null), u.last_used nulls first,
             -- Merdiven: one step on each depth, light first (a deferred trigger keeps the order)
             case when v_game.id = 'merdiven' then row_number() over (
               partition by (u.last_used is not null), coalesce(q.depth, 2)
               order by (q.thread is distinct from v_topic.thread),
                        md5(p_couple::text || ':' || v_day::text || ':' || q.id)) end,
             -- the day's thread
             (q.thread is distinct from v_topic.thread),
             case when v_game.id <> 'merdiven' then coalesce(q.depth, 2) > v_depth end,
             coalesce(q.depth, 2),
             md5(p_couple::text || ':' || v_day::text || ':' || q.id)
    limit public.daily_round_size(v_game.id, 'quiz')
  loop
    perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
    v_pos := v_pos + 1;
  end loop;
end $$;
revoke all on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

-- ─── the day's question: from the topic ─────────────────────────────────────────────────────────
alter function public.pick_daily_question(uuid, date) rename to pick_daily_question_arc;
revoke all on function public.pick_daily_question_arc(uuid, date) from public, anon, authenticated;

create function public.pick_daily_question(p_couple uuid, p_day date default null) returns text
language sql stable security definer set search_path = public as $$
  with ctx as (select coalesce(p_day, public.couple_day(p_couple)) as day),
  topic as (select t.pack_id, t.thread from daily_topics t, ctx where t.couple_id = p_couple and t.day = ctx.day)
  select coalesce(
    (select q.id from questions q
     join topic on topic.pack_id = q.pack_id
     cross join ctx
     where q.is_active and q.game_type_id is null and q.daily_rank is not null
       and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
       and public.content_fits(q.locales, public.couple_languages(p_couple))
       and q.id not in (select u.question_id from public.seen_questions(p_couple) u where u.question_id is not null)
       and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
     order by coalesce(q.depth, 2) > public.daily_depth_ceiling(p_couple, ctx.day),
              -- the day's thread
              (q.thread is distinct from topic.thread),
              not (q.construct = any(public.daily_arc(ctx.day))),
              md5(p_couple::text || ':' || ctx.day::text || ':' || q.id)
     limit 1),
    public.pick_daily_question_arc(p_couple, p_day))
$$;
revoke all on function public.pick_daily_question(uuid, date) from public, anon, authenticated;

-- ─── the journey step ───────────────────────────────────────────────────────────────────────────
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
           -- the day's thread
           (g.thread is distinct from (select t.thread from daily_topics t where t.couple_id = p_couple and t.day = p_day)),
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

create or replace function public.daily_journey_json(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'activity_id', a.id, 'guide_id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'minutes', g.minutes,
    'art', g.art, 'completed_at', a.completed_at,
    'parent_title', (select pg.title from guides pg where pg.id = g.parent_guide),
    'pack', (select jsonb_build_object('id', p.id, 'title', p.title) from content_packs p where p.id = a.pack_id),
    'first_prompt', (select i.prompt from activity_items i where i.activity_id = a.id order by i.position limit 1)
  ) || public.activity_progress(a.id)
  from activities a join guides g on g.id = a.guide_id
  where a.couple_id = p_couple and a.daily_pick_day = p_day and a.daily_slot = 'journey'
$$;
revoke all on function public.daily_journey_json(uuid, date) from public, anon, authenticated;

-- ─── a full day: warm-up, question, journey ─────────────────────────────────────────────────────
create or replace function public.couple_day_full(p_couple uuid, p_day date) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
        select 1 from activities a join activity_items i on i.activity_id = a.id join answers x on x.item_id = i.id
        where a.couple_id = p_couple and a.kind = 'daily' and a.day = p_day
        group by a.id having count(distinct x.user_id) = 2)
     and not exists (
        -- every step of the day that exists is done by both
        select 1 from activities a
        where a.couple_id = p_couple and a.daily_pick_day = p_day and a.daily_slot in ('quiz', 'journey')
          and (select count(*) from activity_items i where i.activity_id = a.id) * 2
              > (select count(*) from answers x join activity_items j on j.id = x.item_id where j.activity_id = a.id))
$$;
revoke all on function public.couple_day_full(uuid, date) from public, anon, authenticated;

create or replace function public.today_access(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'state', public.couple_access(p_couple),
    'order', to_jsonb(public.daily_order(p_couple, p_day)),
    'free_slot', 'question',
    'free_slots', '["quiz", "question", "journey"]'::jsonb,
    'locked', '[]'::jsonb,
    'preview_expires_at', (select preview_expires_at from couples where id = p_couple))
$$;

-- Today in one round trip: the topic is fixed before anything of the day is made.
create or replace function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  j jsonb;
  v_couple uuid := public.my_couple_id();
  v_day date;
begin
  if v_couple is not null and (select status from couples where id = v_couple) = 'active' then
    perform public.ensure_daily_topic(v_couple, public.couple_day(v_couple));
  end if;
  j := public.get_today_all_v120(p_timezone);
  v_couple := public.my_couple_id();
  if v_couple is null then
    return j;
  end if;
  v_day := public.couple_day(v_couple);
  perform public.ensure_daily_journey(v_couple, v_day);
  return j || jsonb_build_object(
    'week', public.today_week_json(v_couple, v_day),
    'rhythm', public.couple_rhythm(v_couple, v_day),
    'month_days', public.couple_month_days(v_couple, v_day),
    'together', null,
    'journey', public.daily_journey_json(v_couple, v_day),
    'topic', (select jsonb_build_object('id', p.id, 'title', p.title, 'game', t.game_type_id)
              from daily_topics t join content_packs p on p.id = t.pack_id
              where t.couple_id = v_couple and t.day = v_day));
end $$;
revoke all on function public.get_today_all(text) from public, anon;
grant execute on function public.get_today_all(text) to authenticated;

-- ─── Haftanın Quizi ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.quiz_sets (
  id text primary key check (id ~ '^qz_[a-z0-9_]{2,40}$'),
  title jsonb not null check (title ? 'tr'),
  subtitle jsonb not null check (subtitle ? 'tr'),
  -- [{id, label{tr}}], 16 or 32
  items jsonb not null check (jsonb_typeof(items) = 'array' and jsonb_array_length(items) in (16, 32)),
  sort_order integer not null default 0,
  is_active boolean not null default true
);
alter table public.quiz_sets enable row level security;
revoke all on public.quiz_sets from anon, authenticated;

create table if not exists public.quiz_runs (
  couple_id uuid not null references public.couples (id) on delete cascade,
  week date not null,
  n smallint not null default 1,
  set_id text not null references public.quiz_sets (id),
  current jsonb not null,                       -- this round's options in play, in pairs
  next jsonb not null default '[]'::jsonb,      -- the ones that went on
  match smallint not null default 0,            -- which pair of this round
  picks jsonb not null default '{}'::jsonb,     -- user id -> option id for the pair on the table
  history jsonb not null default '[]'::jsonb,   -- [{size, a, b, winner}]
  ready jsonb not null default '{}'::jsonb,     -- user id -> when they said "hazırım"
  invited_by uuid references auth.users (id) on delete set null,
  invited_at timestamptz,
  started_at timestamptz,
  finished_at timestamptz,
  champion text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (couple_id, week, n)
);
alter table public.quiz_runs enable row level security;
revoke all on public.quiz_runs from anon, authenticated;

create table if not exists public.quiz_invites (
  user_id uuid primary key references auth.users (id) on delete cascade,
  sent_at timestamptz not null
);
alter table public.quiz_invites enable row level security;
revoke all on public.quiz_invites from anon, authenticated;

create or replace function public.quiz_week(p_couple uuid) returns date
language sql stable security definer set search_path = public as $$
  select date_trunc('week', public.couple_day(p_couple))::date
$$;
revoke all on function public.quiz_week(uuid) from public, anon, authenticated;

create or replace function public.quiz_run_json(p_run quiz_runs) returns jsonb
language sql stable security definer set search_path = public as $$
  with s as (select * from quiz_sets where id = p_run.set_id),
  label as (select x ->> 'id' as id, x -> 'label' as label from s, jsonb_array_elements(s.items) x)
  select jsonb_build_object(
    'week', p_run.week, 'n', p_run.n,
    'set', (select jsonb_build_object('id', s.id, 'title', s.title, 'subtitle', s.subtitle,
                                      'size', jsonb_array_length(s.items)) from s),
    'round_size', jsonb_array_length(p_run.current),
    'match', p_run.match,
    'matches_in_round', jsonb_array_length(p_run.current) / 2,
    'played', jsonb_array_length(p_run.history),
    'total', (select jsonb_array_length(s.items) - 1 from s),
    'a', case when p_run.finished_at is null then (select jsonb_build_object('id', l.id, 'label', l.label) from label l
              where l.id = p_run.current ->> (p_run.match * 2)) end,
    'b', case when p_run.finished_at is null then (select jsonb_build_object('id', l.id, 'label', l.label) from label l
              where l.id = p_run.current ->> (p_run.match * 2 + 1)) end,
    'my_pick', p_run.picks ->> auth.uid()::text,
    'partner_pick', p_run.picks ->> public.partner_id()::text,
    'ready_me', p_run.ready ? auth.uid()::text,
    'ready_partner', p_run.ready ? coalesce(public.partner_id()::text, ''),
    'invited_by_me', p_run.invited_by = auth.uid(),
    'invited_by_partner', p_run.invited_by is not null and p_run.invited_by <> auth.uid(),
    'invited_at', p_run.invited_at,
    'started', p_run.started_at is not null,
    'finished', p_run.finished_at is not null,
    'champion', (select jsonb_build_object('id', l.id, 'label', l.label) from label l where l.id = p_run.champion),
    -- the final went to a coin ("Yazı tura seçti", not "İkinizin birlikte seçtiği")
    'final_coin', p_run.finished_at is not null and coalesce((p_run.history -> -1 ->> 'coin')::boolean, false),
    'path', (select coalesce(jsonb_agg(jsonb_build_object('size', h ->> 'size', 'winner',
                       (select l.label from label l where l.id = h ->> 'winner')) order by o), '[]'::jsonb)
             from jsonb_array_elements(p_run.history) with ordinality t(h, o)
             where p_run.champion is not null and (h ->> 'winner') = p_run.champion))
$$;
revoke all on function public.quiz_run_json(quiz_runs) from public, anon, authenticated;

-- The couple's quiz this week (made on first look). p_new starts another one once this week's is finished.
create or replace function public.weekly_quiz(p_new boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_week date;
  v_run quiz_runs;
  v_set quiz_sets;
  v_n smallint;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_week := public.quiz_week(v_couple);
  perform pg_advisory_xact_lock(hashtextextended('quiz:' || v_couple::text, 0));
  select * into v_run from quiz_runs where couple_id = v_couple and week = v_week order by n desc limit 1;
  if v_run.couple_id is null or (p_new and v_run.finished_at is not null) then
    v_n := coalesce(v_run.n, 0) + 1;
    select s.* into v_set from quiz_sets s
    where s.is_active
    order by exists (select 1 from quiz_runs r where r.couple_id = v_couple and r.set_id = s.id),
             (select max(r.created_at) from quiz_runs r where r.couple_id = v_couple and r.set_id = s.id) nulls first,
             s.sort_order, md5(v_couple::text || ':' || v_week::text || ':' || v_n || ':' || s.id)
    limit 1;
    if v_set.id is null then
      return jsonb_build_object('available', false);
    end if;
    insert into quiz_runs (couple_id, week, n, set_id, current)
    values (v_couple, v_week, v_n, v_set.id,
            (select jsonb_agg(x ->> 'id' order by md5(v_couple::text || ':' || v_week::text || ':' || v_n || ':' || (x ->> 'id')))
             from jsonb_array_elements(v_set.items) x))
    returning * into v_run;
  end if;
  return jsonb_build_object('available', true,
    'done_this_week', exists (select 1 from quiz_runs r where r.couple_id = v_couple and r.week = v_week
                              and r.finished_at is not null),
    'more', exists (select 1 from quiz_sets s where s.is_active
                    and not exists (select 1 from quiz_runs r where r.couple_id = v_couple and r.set_id = s.id)),
    'run', public.quiz_run_json(v_run));
end $$;
revoke all on function public.weekly_quiz(boolean) from public, anon;
grant execute on function public.weekly_quiz(boolean) to authenticated;

-- A short look for Keşfet: is this week's quiz done, and its title (makes nothing).
create or replace function public.weekly_quiz_summary() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'done_this_week', exists (select 1 from quiz_runs r where r.couple_id = public.my_couple_id()
                              and r.week = public.quiz_week(public.my_couple_id()) and r.finished_at is not null),
    'in_progress', exists (select 1 from quiz_runs r where r.couple_id = public.my_couple_id()
                           and r.week = public.quiz_week(public.my_couple_id())
                           and r.started_at is not null and r.finished_at is null),
    'champion', (select (select x -> 'label' from quiz_sets s, jsonb_array_elements(s.items) x
                         where s.id = r.set_id and x ->> 'id' = r.champion)
                 from quiz_runs r where r.couple_id = public.my_couple_id()
                   and r.week = public.quiz_week(public.my_couple_id()) and r.finished_at is not null
                 order by r.n desc limit 1))
$$;
revoke all on function public.weekly_quiz_summary() from public, anon;
grant execute on function public.weekly_quiz_summary() to authenticated;

-- "Hazırım": you are here and ready; the bracket starts when both are.
create or replace function public.quiz_ready(p_ready boolean default true) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_run quiz_runs;
begin
  select * into v_run from quiz_runs where couple_id = v_couple and week = public.quiz_week(v_couple)
  order by n desc limit 1 for update;
  if v_run.couple_id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  update quiz_runs set
    ready = case when p_ready then ready || jsonb_build_object(auth.uid()::text, now()) else ready - auth.uid()::text end,
    started_at = coalesce(started_at, case when p_ready and (ready ? coalesce(public.partner_id()::text, '')) then now() end),
    updated_at = now()
  where couple_id = v_run.couple_id and week = v_run.week and n = v_run.n
  returning * into v_run;
  return public.quiz_run_json(v_run);
end $$;
revoke all on function public.quiz_ready(boolean) from public, anon;
grant execute on function public.quiz_ready(boolean) to authenticated;

-- Your tap on the pair on the table. When you both tap the same option it goes on; when you tap
-- different ones, both faces stay until one of you changes (you agree, the app never decides).
create or replace function public.quiz_pick(p_option text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_partner text := coalesce(public.partner_id()::text, '');
  v_run quiz_runs;
  v_a text;
  v_b text;
begin
  select * into v_run from quiz_runs where couple_id = v_couple and week = public.quiz_week(v_couple)
  order by n desc limit 1 for update;
  if v_run.couple_id is null or v_run.finished_at is not null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_a := v_run.current ->> (v_run.match * 2);
  v_b := v_run.current ->> (v_run.match * 2 + 1);
  if p_option is distinct from v_a and p_option is distinct from v_b then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_run.picks := v_run.picks || jsonb_build_object(auth.uid()::text, p_option);
  if (v_run.picks ->> v_partner) = p_option then
    v_run.history := v_run.history || jsonb_build_array(jsonb_build_object(
      'size', jsonb_array_length(v_run.current), 'a', v_a, 'b', v_b, 'winner', p_option));
    v_run.next := v_run.next || to_jsonb(p_option);
    v_run.picks := '{}'::jsonb;
    v_run.match := v_run.match + 1;
    if v_run.match * 2 >= jsonb_array_length(v_run.current) then
      v_run.current := v_run.next;
      v_run.next := '[]'::jsonb;
      v_run.match := 0;
      if jsonb_array_length(v_run.current) = 1 then
        v_run.champion := v_run.current ->> 0;
        v_run.finished_at := now();
      end if;
    end if;
  end if;
  update quiz_runs set current = v_run.current, next = v_run.next, match = v_run.match, picks = v_run.picks,
    history = v_run.history, champion = v_run.champion, finished_at = v_run.finished_at,
    started_at = coalesce(started_at, now()), updated_at = now()
  where couple_id = v_run.couple_id and week = v_run.week and n = v_run.n
  returning * into v_run;
  return public.quiz_run_json(v_run);
end $$;
revoke all on function public.quiz_pick(text) from public, anon;
grant execute on function public.quiz_pick(text) to authenticated;

-- "Yazı tura": when you tapped different options and would rather not argue, either of you may toss a
-- coin. Only possible while you are apart on the pair; the coin, not the app's taste, picks one of the two.
create or replace function public.quiz_coin() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_partner text := coalesce(public.partner_id()::text, '');
  v_run quiz_runs;
  v_a text;
  v_b text;
  v_win text;
begin
  select * into v_run from quiz_runs where couple_id = v_couple and week = public.quiz_week(v_couple)
  order by n desc limit 1 for update;
  if v_run.couple_id is null or v_run.finished_at is not null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if (v_run.picks ->> auth.uid()::text) is null or (v_run.picks ->> v_partner) is null
     or (v_run.picks ->> auth.uid()::text) = (v_run.picks ->> v_partner) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_a := v_run.current ->> (v_run.match * 2);
  v_b := v_run.current ->> (v_run.match * 2 + 1);
  v_win := case when random() < 0.5 then v_a else v_b end;
  v_run.history := v_run.history || jsonb_build_array(jsonb_build_object(
    'size', jsonb_array_length(v_run.current), 'a', v_a, 'b', v_b, 'winner', v_win, 'coin', true));
  v_run.next := v_run.next || to_jsonb(v_win);
  v_run.picks := '{}'::jsonb;
  v_run.match := v_run.match + 1;
  if v_run.match * 2 >= jsonb_array_length(v_run.current) then
    v_run.current := v_run.next;
    v_run.next := '[]'::jsonb;
    v_run.match := 0;
    if jsonb_array_length(v_run.current) = 1 then
      v_run.champion := v_run.current ->> 0;
      v_run.finished_at := now();
    end if;
  end if;
  update quiz_runs set current = v_run.current, next = v_run.next, match = v_run.match, picks = v_run.picks,
    history = v_run.history, champion = v_run.champion, finished_at = v_run.finished_at, updated_at = now()
  where couple_id = v_run.couple_id and week = v_run.week and n = v_run.n
  returning * into v_run;
  return public.quiz_run_json(v_run) || jsonb_build_object('coin', v_win);
end $$;
revoke all on function public.quiz_coin() from public, anon;
grant execute on function public.quiz_coin() to authenticated;

-- "Hilal'i davet et": one more kind on the notification pipeline, at most once in ten minutes.
alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'game_nudge','guide_nudge','question_nudge','duel_invite','daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date','weekly_report','capsule_ready',
 'partner_mood','mood_reply','talk_topic','talk_reminder','quiz_invite'));

create or replace function public.quiz_invite() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_partner uuid := public.partner_id();
  v_last timestamptz;
  v_run quiz_runs;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or v_partner is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(v_uid::text || ':quiz_invite', 0));
  select * into v_run from quiz_runs where couple_id = v_couple and week = public.quiz_week(v_couple)
  order by n desc limit 1;
  if v_run.couple_id is not null then
    update quiz_runs set invited_by = v_uid, invited_at = now(),
      ready = ready || jsonb_build_object(v_uid::text, now()), updated_at = now()
    where couple_id = v_run.couple_id and week = v_run.week and n = v_run.n;
  end if;
  select sent_at into v_last from quiz_invites where user_id = v_uid;
  if v_last > now() - interval '10 minutes' then
    return jsonb_build_object('sent', false, 'available_at', v_last + interval '10 minutes');
  end if;
  insert into quiz_invites (user_id, sent_at) values (v_uid, now())
  on conflict (user_id) do update set sent_at = excluded.sent_at;
  if public.pref_allows(v_partner, 'quiz_invite') then
    perform public.enqueue_notification(v_partner, 'quiz_invite', v_couple,
      'quiz_invite:' || v_uid || ':' || floor(extract(epoch from now()) / 600)::bigint);
  end if;
  return jsonb_build_object('sent', true, 'available_at', now() + interval '10 minutes');
end $$;
revoke all on function public.quiz_invite() from public, anon;
grant execute on function public.quiz_invite() to authenticated;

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
 when p_kind in ('game_nudge','guide_nudge','question_nudge','duel_invite','quiz_invite','partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered','partner_mood','mood_reply') then coalesce(p.partner_activity,true)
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
    when p_kind in ('weekly_report','game_nudge','guide_nudge','question_nudge','duel_invite','quiz_invite','partner_answered','reveal_ready',
                    'partner_reacted','game_started','game_turn','game_results','guide_started',
                    'guide_turn','guide_results','question_asked','question_answered','memory_added',
                    'partner_joined','premium_shared','partner_mood','mood_reply') then 'activity'
    when p_kind in ('date_plan_reminder','important_date','anniversary','milestone','capsule_ready') then 'dates'
  end
$function$;

alter function public.notification_target(text, uuid) rename to notification_target_v120quiz;
revoke all on function public.notification_target_v120quiz(text, uuid) from public, anon, authenticated;
create function public.notification_target(p_kind text, p_ref uuid, out target_type text, out target_id uuid, out group_key text)
 returns record
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
begin
  if p_kind = 'quiz_invite' then
    target_type := 'quiz'; target_id := p_ref; group_key := 'quiz';
    return;
  end if;
  select n.target_type, n.target_id, n.group_key into target_type, target_id, group_key
  from public.notification_target_v120quiz(p_kind, p_ref) n;
end $function$;
revoke all on function public.notification_target(text, uuid) from public, anon, authenticated;

-- ─── Haftanın oyunu: no ranking week, no films ──────────────────────────────────────────────────
create or replace function public.weekly_game_kind(p_couple uuid, p_week date) returns text
language sql immutable as $$
  select (array['duel', 'auction'])[1 + ((((p_week - date '2026-10-12') / 7) % 2) + 2) % 2]
$$;
update public.weekly_lists set is_active = false where kind = 'predict' or id = 'movie_night';

commit;
