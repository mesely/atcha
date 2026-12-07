-- 1.4: nothing to write in the warm-up.
--
-- * Merdiven is a ranking: four options, and each of you puts them on your own ladder, top to bottom
--   (format rank, answer {"rank": [ids]}). A ladder takes a little longer: two cards a round.
-- * Fark Ettim is hearts about each other: a question about the other one ("Bu hafta seni ne kadar
--   güldürdü?"), one to five hearts (format scale, scale_labels {"kind": "hearts", "min", "max"}). Hearts
--   are quick: three cards a round.
-- * The cards themselves come in 20261208000400_v140_warmup_bank.sql, which also switches the written
--   ones off. A round created before it may still hold written cards; the app still opens them.
-- * A topic no longer needs Merdiven cards on three depths: two unseen ladders make a round (the draw
--   still takes different depths first, and the ladder trigger still puts the lighter one first).
-- * Neither is a written game any more: the day's game no longer keeps them off weekends or to two a week.
begin;

-- ─── round sizes ────────────────────────────────────────────────────────────────────────────────
create or replace function public.daily_round_size(p_game text, p_slot text) returns integer
language sql immutable set search_path = public as $$
  select case p_game when 'hizli_tur' then 4 when 'merdiven' then 2 else 3 end
$$;
revoke all on function public.daily_round_size(text, text) from public, anon, authenticated;

-- Keşfet plays the same rounds (start_game draws game_types.round_size); the lines are the app's own
-- (gameLineMerdiven, gameLineFarkEttim), these are the catalogue's, without counts.
update public.game_types set round_size = 2,
  subtitle = subtitle || '{"tr": "Seçenekleri kendi merdivenine dizersin, bir numaran en üste. Sonra iki merdiven yan yana.", "en": "You line the options up on your own ladder, your number one on top. Then the two ladders side by side."}'::jsonb
  where id = 'merdiven';
update public.game_types set round_size = 3,
  subtitle = subtitle || '{"tr": "Onda fark ettiklerine kalp verirsin, o da sana.", "en": "You give hearts for what you noticed in them, and they do the same for you."}'::jsonb
  where id = 'fark_ettim';

-- ─── a topic can play a game ────────────────────────────────────────────────────────────────────
-- From 20261110000100_v120_nester4.sql, without Merdiven's three depths.
create or replace function public.topic_game_ok(p_couple uuid, p_pack text, p_game text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from game_types gt where gt.id = p_game and gt.is_active)
    and public.topic_fresh(p_couple, p_pack, p_game) >= public.daily_round_size(p_game, 'quiz')
$$;
revoke all on function public.topic_game_ok(uuid, text, text) from public, anon, authenticated;

-- ─── the shape of the cards ─────────────────────────────────────────────────────────────────────
-- An active Merdiven card is a ranking of four, an active Fark Ettim card a row of hearts. Checked when
-- a card is written or switched on (not on every update: the written cards stay as they are until the
-- bank switches them off). Presentation stays null for both, like every game card.
create or replace function public.check_warmup_shape() returns trigger
language plpgsql set search_path = public as $$
begin
  if not new.is_active then
    return new;
  end if;
  if new.game_type_id = 'merdiven' and not coalesce(
       new.format = 'rank' and jsonb_typeof(new.options) = 'array' and jsonb_array_length(new.options) = 4, false) then
    raise exception 'warmup_shape: % (Merdiven is a ranking of four options)', new.id using errcode = '23514';
  end if;
  if new.game_type_id = 'fark_ettim'
     and not coalesce(new.format = 'scale' and new.scale_labels ->> 'kind' = 'hearts', false) then
    raise exception 'warmup_shape: % (Fark Ettim is one to five hearts)', new.id using errcode = '23514';
  end if;
  return new;
end $$;
revoke all on function public.check_warmup_shape() from public, anon, authenticated;
drop trigger if exists questions_warmup_shape on public.questions;
create trigger questions_warmup_shape
  before insert or update of is_active, game_type_id, format, options, scale_labels on public.questions
  for each row execute function public.check_warmup_shape();

-- ─── the day's topic and its game ───────────────────────────────────────────────────────────────
-- From 20261110000100_v120_nester4.sql, with nothing written any more: Fark Ettim and Merdiven are tap games
-- like the rest (weekends too, no twice-a-week cap). Everything else is unchanged: never yesterday's game,
-- the least played this past week first.
create or replace function public.ensure_daily_topic(p_couple uuid, p_day date) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_pack text;
  v_game text;
  v_prev text;
  v_thread text;
  v_seen text[];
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

commit;
