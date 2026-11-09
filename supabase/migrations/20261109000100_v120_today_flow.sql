-- Atcha HS 1.2 — Bugün: one flow instead of three tasks (docs/release-1.2/ATCHA_1.2_BUGUN.md).
--
-- * The day is one path: a short warm-up (the quiz slot) leads into the day's question, the two
--   open together, the conversation follows. The game slot becomes an optional "bir tur daha".
--   Warm-up rounds are 3 cards (Hızlı Tur 5 quick pairs, Fark Ettim 2 notes); the encore is 3.
--   Small, finished sets are completed more often than five-card rounds (usage §1 of the doc), and
--   the way into a deeper question is a light, escalating start (Aron et al. 1997; Sprecher et al.
--   2013; Kardas, Kumar & Epley 2022).
-- * The free plan keeps the whole core path open every day (warm-up + question + reveal + talk);
--   Atcha+ opens the encore and Keşfet. The habit forms on the core path; the old "one of three"
--   split cut that path in half on two days out of three.
-- * get_today_all carries `week`: the seven days of this week (Monday first) and whether the two
--   of you both took part in something of that day. Not a streak: nothing breaks, nothing is
--   counted, the week starts empty every Monday (Silverman & Barasch 2022; Dai et al. 2014).
-- * answer_echo(): one of your own revealed daily answers from at least a week ago, both sides,
--   for Geçmiş (the loop's open end: a conversation that nothing remembered; 1.1 research §27.7).
-- Older clients ignore the new keys; the old `free_slot` key stays ('question').
begin;

create or replace function public.daily_round_size(p_game text, p_slot text) returns integer
language sql immutable set search_path = public as $$
  select case
    when p_slot = 'quiz' and p_game = 'hizli_tur' then 5
    when p_slot = 'quiz' and p_game = 'fark_ettim' then 2
    else 3 end
$$;
revoke all on function public.daily_round_size(text, text) from public, anon, authenticated;

-- The day's order is the path: warm-up, question, encore.
create or replace function public.daily_order(p_couple uuid, p_day date) returns text[]
language sql immutable as $$
  select array['quiz', 'question', 'game']
$$;

create or replace function public.today_access(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'state', public.couple_access(p_couple),
    'order', to_jsonb(public.daily_order(p_couple, p_day)),
    'free_slot', 'question',
    'free_slots', '["quiz", "question"]'::jsonb,
    'locked', case when public.couple_access(p_couple) = 'free' then '["game"]'::jsonb
                   else '[]'::jsonb end,
    'preview_expires_at', (select preview_expires_at from couples where id = p_couple))
$$;
revoke all on function public.today_access(uuid, date) from public, anon, authenticated;

create or replace function public.answers_respect_access() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_activity activities;
  v_slot text;
begin
  select a.* into v_activity from activity_items i join activities a on a.id = i.activity_id where i.id = new.item_id;
  if v_activity.kind = 'daily' then
    return new;
  elsif v_activity.daily_pick_day is not null then
    v_slot := v_activity.daily_slot;
  else
    return new;
  end if;
  if public.couple_access(v_activity.couple_id) = 'free'
     and v_slot = 'game'
     and not exists (select 1 from answers x join activity_items i on i.id = x.item_id
                     where i.activity_id = v_activity.id) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return new;
end $$;

-- This week, Monday first: did both of you take part in something of that day?
create or replace function public.today_week_json(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  with w as (
    select (p_day - (extract(isodow from p_day)::int - 1) + g)::date as d
    from generate_series(0, 6) g
  )
  select jsonb_build_object(
    'start', (select min(d) from w),
    'days', (select jsonb_agg(
      (w.d <= p_day and exists (
        select 1 from activities a
        join activity_items i on i.activity_id = a.id
        join answers x on x.item_id = i.id
        where a.couple_id = p_couple
          and ((a.kind = 'daily' and a.day = w.d) or a.daily_pick_day = w.d)
        group by a.id having count(distinct x.user_id) = 2))
      order by w.d) from w))
$$;
revoke all on function public.today_week_json(uuid, date) from public, anon, authenticated;

alter function public.get_today_all(text) rename to get_today_all_v110;
revoke all on function public.get_today_all_v110(text) from public, anon, authenticated;
create function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  j jsonb := public.get_today_all_v110(p_timezone);
  v_couple uuid := public.my_couple_id();
begin
  if v_couple is null then
    return j;
  end if;
  return j || jsonb_build_object('week', public.today_week_json(v_couple, public.couple_day(v_couple)));
end $$;
revoke all on function public.get_today_all(text) from public, anon;
grant execute on function public.get_today_all(text) to authenticated;

-- One of your revealed daily answers from at least a week ago, both sides, written answers only.
-- The same one all day (it changes with the couple's day). Null when there is none yet.
create or replace function public.answer_echo() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'activity_id', a.id, 'item_id', i.id, 'day', a.day, 'prompt', i.prompt,
    'mine', m.value ->> 'text', 'partner', p.value ->> 'text')
  from activities a
  join activity_items i on i.activity_id = a.id
  join answers m on m.item_id = i.id and m.user_id = auth.uid()
  join answers p on p.item_id = i.id and p.user_id <> auth.uid()
  where a.couple_id = public.my_couple_id()
    and a.kind = 'daily'
    and a.day <= public.couple_day(a.couple_id) - 7
    and i.format::text = 'text'
    and (i.revealed_at is not null or public.is_item_revealed(i.id))
    and length(trim(coalesce(m.value ->> 'text', ''))) >= 3
    and length(trim(coalesce(p.value ->> 'text', ''))) >= 3
  order by md5(a.couple_id::text || ':' || public.couple_day(a.couple_id)::text || ':' || i.id::text)
  limit 1
$$;
revoke all on function public.answer_echo() from public, anon;
grant execute on function public.answer_echo() to authenticated;

CREATE OR REPLACE FUNCTION public.ensure_daily_rounds(p_couple uuid, p_day date DEFAULT NULL::date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_day date := coalesce(p_day, public.couple_day(p_couple));
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_langs text[] := public.couple_languages(p_couple);
  v_ceiling integer := public.daily_intimacy_ceiling(p_couple, v_day);
  v_slot text;
  v_prev_game text;
  v_game game_types;
  v_pack text;
  v_activity uuid;
  v_q record;
  v_pos integer;
  -- The round that carries the day's intimacy item (quiz or game, decided per couple and day
  -- so it does not move in step with the topic rotation); the other one, processed second,
  -- keeps to everyday topics unless this one could not carry it.
  v_intimacy_slot text := case when abs(hashtextextended(p_couple::text || ':' || v_day::text, 111)) % 2 = 0
                               then 'game' else 'quiz' end;
  v_has_intimacy boolean;
  v_need boolean;
  v_prev_pack text;
  v_prev_tier integer;
  -- One day in three steps down from the highest rung the couple allows (a rhythm, not a
  -- ladder to climb every day); the others aim for the top.
  v_step_down boolean := abs(hashtextextended(p_couple::text || ':' || v_day::text, 110)) % 3 = 0;
  -- 1.2: the weekday's function (docs/release-1.2 §6) and how deep the day may go.
  -- 1.2 Bugün: the round is cut to daily_round_size (warm-up 3, encore 3); see the header.
  v_arc text[] := public.daily_arc(v_day);
  v_depth integer := public.daily_depth_ceiling(p_couple, v_day);
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('daily_rounds:' || p_couple::text || ':' || v_day::text, 0));

  -- Whichever of the two rounds still has unseen closeness questions carries it today: the
  -- hash decides only while both do (the quiz and the game draw on different families, and
  -- one side must not run dry while the other still has fresh rounds).
  if not exists (select 1 from public.daily_round_candidates(p_couple, v_day, v_intimacy_slot) c
                 join game_types g on g.id = c.game_type_id
                 where c.tier between 1 and v_ceiling and c.fresh_n >= g.round_size)
     and exists (select 1 from public.daily_round_candidates(p_couple, v_day,
                   case when v_intimacy_slot = 'quiz' then 'game' else 'quiz' end) c
                 join game_types g on g.id = c.game_type_id
                 where c.tier between 1 and v_ceiling and c.fresh_n >= g.round_size) then
    v_intimacy_slot := case when v_intimacy_slot = 'quiz' then 'game' else 'quiz' end;
  end if;

  -- Already carried today (a round made earlier in the day, or by an older server)?
  select exists (
    select 1 from activities a join content_packs p on p.id = a.pack_id
    where a.couple_id = p_couple and a.daily_pick_day = v_day and a.daily_slot is not null
      and p.intimacy_tier > 0) into v_has_intimacy;

  -- The last intimacy round of the previous two days: its topic and its rung.
  select a.pack_id, p.intimacy_tier into v_prev_pack, v_prev_tier
  from activities a join content_packs p on p.id = a.pack_id
  where a.couple_id = p_couple and a.daily_slot is not null
    and a.daily_pick_day between v_day - 2 and v_day - 1 and p.intimacy_tier > 0
  order by a.daily_pick_day desc, a.created_at desc limit 1;

  foreach v_slot in array (case when v_intimacy_slot = 'quiz' then array['quiz', 'game'] else array['game', 'quiz'] end) loop
    if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day
               and daily_slot = v_slot) then
      continue;
    end if;
    select a.game_type_id into v_prev_game
    from activities a
    where a.couple_id = p_couple and a.daily_slot = v_slot and a.daily_pick_day < v_day
    order by a.daily_pick_day desc limit 1;

    v_need := not v_has_intimacy;
    v_pack := null;
    select g.*, x.pack_id as pick_pack, x.tier as pick_tier into v_q
    from game_types g
    join public.daily_round_candidates(p_couple, v_day, v_slot) x on x.game_type_id = g.id
    where g.is_active and g.category = v_slot
      -- 1.2: Merdiven is chosen, never handed out; Fark Ettim is Thursday's (appreciation) round.
      and g.id <> 'merdiven'
      and (g.id <> 'fark_ettim' or extract(isodow from v_day) = 4)
    order by
      (x.lang_n < g.round_size),
      -- 1.1: the day's intimacy item before freshness: a topic whose questions were all seen
      -- still beats a day without it (the repeat-allowed fallback).
      (v_need and not (x.tier between 1 and v_ceiling)),
      -- Not the same topic two days running (while another one can carry it) ...
      (v_need and x.pack_id is not distinct from v_prev_pack),
      -- A pack that cannot fill a round with unseen questions waits for the others.
      (x.fresh_n < g.round_size),
      -- Once the day has its closeness, the other round keeps to everyday topics.
      (not v_need and x.tier > 0),
      -- ... aim for the highest allowed rung, or one rung below on a step-down day,
      (v_need and ((x.tier >= v_ceiling) = v_step_down)),
      -- ... and not the same kind of closeness as yesterday's.
      (v_need and x.tier is not distinct from v_prev_tier),
      -- 1.2: a round that can carry the weekday's function comes first.
      -least(1.0, (select count(*) from questions q where q.is_active and q.game_type_id = g.id and q.pack_id = x.pack_id
                    and q.construct = any(v_arc))::numeric / g.round_size),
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
    if v_q.pick_tier > 0 then
      v_has_intimacy := true;
    end if;

    insert into activities (couple_id, kind, game_type_id, pack_id, daily_pick_day, daily_slot)
    values (p_couple, 'game', v_game.id, v_pack, v_day, v_slot)
    returning id into v_activity;

    v_pos := 0;
    for v_q in
      select r.id from (
        select q.id, q.risk, (q.format = 'text') as is_text, coalesce(q.depth, 2) > v_depth as too_deep,
               not (q.construct = any(v_arc)) as off_arc, coalesce(u.uses, 0) as uses, u.last_used,
               not (q.prompt ?& v_langs) as no_lang,
               public.season_rank(q.cultural_tags, v_day) as season,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, coalesce(q.depth, 2) > v_depth,
                                           not (q.construct = any(v_arc)), public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           coalesce(u.uses, 0), u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join public.seen_questions(p_couple) u on u.question_id = q.id
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
          and public.content_fits(q.locales, v_langs)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.no_lang, (r.uses > 0), r.too_deep, r.off_arc, r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit public.daily_round_size(v_game.id, v_slot)
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $function$;
revoke execute on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

commit;
