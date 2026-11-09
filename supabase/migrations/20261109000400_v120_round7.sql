-- Atcha HS 1.2 — Neşter III, seventh round (after the sixth persona panel, docs/release-1.2/ATCHA_1.2_NESTER_3.md).
-- * together_ideas.motif: the mechanic of an idea (masaj, saklama, los_isik, ...). The same mechanic waits three
--   weeks; a long-distance couple's Saturday is their video date; couples in two homes never get ideas written
--   for long distance.
-- * The warm-up counts Hangi Bayrak? per calendar week and keeps closeness topics to two in seven days.
begin;

alter table public.together_ideas add column if not exists motif text not null default 'diger';

create or replace function public.pick_together(p_couple uuid, p_day date, p_not text default null,
                                                 p_seed integer default 0) returns text
language sql stable security definer set search_path = public as $$
  with c as (
    select coalesce(cp.long_distance, false) as far, public.couple_allows_flirty(p_couple) as flirty,
           extract(isodow from p_day)::int as dow, public.couple_lives_apart(p_couple) as apart
    from couples cp where cp.id = p_couple
  ), recent as (
    select t.kind, t.photo, d.day from daily_together d join together_ideas t on t.id = d.idea_id
    where d.couple_id = p_couple and d.day between p_day - 13 and p_day - 1
  )
  select t.id from together_ideas t cross join c
  where t.is_active and t.id is distinct from p_not
    -- two homes in one city: weekday evenings are on the phone, the weekend is out or anywhere, never one
    -- living room
    and (case when c.far then t.remote
              when c.apart then (case when c.dow in (6, 7) then t.setting not in ('evde', 'uzaktan')
                                      -- a weeknight: on the phone, or a short meet-up anywhere; never a
                                      -- video dinner date (fifth panel: "we can actually meet")
                                      -- (seventh and eighth panel: on a weeknight they are each at home, so it
                                      -- works on the phone, or it is a short meet-up; never a video dinner or a
                                      -- kitchen of their own)
                                      else (t.remote and t.kind <> 'flort' and t.motif not in ('mutfak', 'goruntulu'))
                                           or (t.setting = 'her_yerde' and t.minutes <= 20) end)
              else t.setting <> 'uzaktan' end)
    and (t.kind <> 'flort' or c.flirty)
    -- weekday evenings never send you out (fourth panel: a Tuesday chestnut walk in the cold); a flirty evening
    -- out can be a Friday (ninth panel: one came on a Wednesday)
    and (t.kind <> 'disari' or c.dow in (6, 7))
    and (t.setting <> 'disarida' or c.dow in (5, 6, 7))
  order by exists (select 1 from daily_together d where d.couple_id = p_couple and d.idea_id = t.id
                   and d.day > p_day - 60),
           -- Saturday goes out; Friday is the flirty evening of a couple that opened it; a long-distance
           -- couple's Saturday is their video date (seventh round)
           (c.dow = 6 and not c.far and t.kind <> 'disari'),
           (c.far and c.dow = 6 and not (t.kind = 'flort' or t.motif = 'goruntulu')),
           (c.flirty and c.dow = 5 and t.kind <> 'flort'),
           -- the same mechanic (a massage, a hidden note, lights off) waits three weeks (sixth and seventh panel)
           exists (select 1 from daily_together d join together_ideas x on x.id = d.idea_id
                   where d.couple_id = p_couple and d.day between p_day - 20 and p_day - 1
                     and x.motif = t.motif and t.motif <> 'diger'),
           -- the kind of the last two days waits
           exists (select 1 from recent r where r.kind = t.kind and r.day >= p_day - 2),
           -- photos once a fortnight, a talking idea once a week (the day's question is the talking part;
           -- second persona panel)
           -- (ninth panel: an idea that ends in a photo counts too)
           ((t.kind = 'foto' or t.photo) and exists (select 1 from recent r where r.kind = 'foto' or r.photo)),
           (t.kind = 'konus' and exists (select 1 from recent r where r.kind = 'konus' and r.day >= p_day - 6)),
           -- Saturday goes out (a long-distance couple: their call-date evening), weekday evenings stay in
           -- (third panel: dark, cold November evenings, children at home)
           (c.dow = 6 and not c.far and t.kind <> 'disari'),
           (c.dow not in (6, 7) and t.kind = 'disari'),
           -- a flirty evening on Friday (and a long-distance couple's Saturday), never on a weekday
           (t.kind = 'flort' and c.dow not in (5, 6)),
           (c.flirty and (c.dow = 5 or (c.far and c.dow = 6)) and t.kind <> 'flort'),
           (c.dow not in (6, 7) and t.minutes > 30),
           -- when everything that fits has been seen, the one seen longest ago (eighth panel: one idea four days
           -- running for a couple with a small pool)
           (select max(d.day) from daily_together d where d.couple_id = p_couple and d.idea_id = t.id) nulls first,
           md5(p_couple::text || ':' || p_day::text || ':' || p_seed::text || ':' || t.id)
  limit 1
$$;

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
  v_far boolean := coalesce((select long_distance from couples where id = p_couple), false);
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

    -- Neşter III: the warm-up is now the day's only round, so closeness is three evenings a week
    -- (Wednesday, Friday, Saturday) for a couple that opened flirty content and one (Saturday) for a
    -- couple that did not; the other days keep to everyday topics.
    v_need := not v_has_intimacy and (case when v_flirty then extract(isodow from v_day)::int in (3, 5, 6)
                                            else extract(isodow from v_day)::int = 6 end);
    v_pack := null;
    select g.*, x.pack_id as pick_pack, x.tier as pick_tier into v_q
    from game_types g
    join public.daily_round_candidates(p_couple, v_day, v_slot) x on x.game_type_id = g.id
    where g.is_active and g.category = v_slot
      -- 1.2: Merdiven is chosen, never handed out; Fark Ettim is Thursday's (appreciation) round.
      and g.id <> 'merdiven'
      -- 1.2 Neşter III: the warm-up is a quick game (Hızlı Tur, Hangimiz, Hangi Bayrak?);
      -- Fark Ettim is written, so it lives in Keşfet.
      and g.id <> 'fark_ettim'
      -- Touch cards are for a couple under one roof (a long-distance one gets Uzak Mesafe's).
      and not (v_far and x.pack_id = 'dokunus')
      -- Neşter III (second panel): the warm-up keeps to topics every couple lives. The ones that assume a
      -- stage of life (marriage, a wedding, in-laws, a shared home, work, money) and repair stay in Keşfet.
      and x.pack_id not in ('evlilik', 'dugun_nisan', 'kayin_aile', 'aile', 'gelenek_degerler', 'birlikte_yasam',
                            'bizim_evde', 'kariyer', 'para', 'para_hayat', 'onarim_baglanma',
                            -- fourth panel: jealousy on a quiet evening starts arguments
                            'kiskanclik', 'sinirlar')
      -- Uzak Mesafe is for a long-distance couple only (third panel: a couple under one roof got it).
      and (v_far or x.pack_id <> 'uzak_mesafe')
    order by
      (x.lang_n < g.round_size),
      -- Neşter III: freshness first. A pack that cannot fill a round with unseen questions waits
      -- for the others, even on a closeness evening (a seen card never comes back while new ones wait).
      (x.fresh_n < g.round_size),
      -- A topic waits ten days whatever the game (third and eighth panel); before the game rotation, which
      -- has three games to choose from while the topics are sixteen.
      exists (select 1 from activities a where a.couple_id = p_couple and a.pack_id = x.pack_id
              and a.daily_slot is not null and a.daily_pick_day between v_day - 9 and v_day - 1),
      -- Not yesterday's game, not this weekday's game of last week, and Hangi Bayrak? at most twice a
      -- week (the panel found it the longest).
      (g.id is not distinct from v_prev_game),
      exists (select 1 from activities a where a.couple_id = p_couple and a.daily_pick_day = v_day - 7
              and a.game_type_id = g.id and a.pack_id = x.pack_id),
      -- Hangi Bayrak? at most twice in a calendar week (Monday to Sunday: the panel counts weeks that way)
      (g.id = 'red_green' and ((select count(*) from activities a where a.couple_id = p_couple
         and a.game_type_id = 'red_green' and a.daily_pick_day >= date_trunc('week', v_day)::date
         and a.daily_pick_day < v_day) >= 2
         -- and in any seven days (eighth panel: three flags in five days across a week boundary)
         or (select count(*) from activities a where a.couple_id = p_couple and a.game_type_id = 'red_green'
             and a.daily_pick_day between v_day - 6 and v_day - 1) >= 2)),
      -- closeness topics at most twice in seven days, whatever the game (sixth panel: six bedroom warm-ups)
      (x.tier > 0 and (select count(*) from activities a join content_packs p on p.id = a.pack_id
         where a.couple_id = p_couple and a.daily_slot is not null and p.intimacy_tier > 0
           and a.daily_pick_day between v_day - 6 and v_day - 1) >= 2),
      -- sixth panel: no game three times in a week (Hangimiz came every second day)
      ((select count(*) from activities a where a.couple_id = p_couple and a.daily_slot is not null
         and a.game_type_id = g.id and a.daily_pick_day between v_day - 6 and v_day - 1) >= 3),
      (v_need and not (x.tier between 1 and v_ceiling)),
      -- Not the same topic two days running (while another one can carry it) ...
      (v_need and x.pack_id is not distinct from v_prev_pack),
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
revoke all on function public.pick_together(uuid, date, text, integer) from public, anon, authenticated;

commit;
