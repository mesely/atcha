-- Atcha HS 1.2 — the daily pipeline gets a weekly arc and a depth gate.
-- docs/release-1.2/ATCHA_1.2_NESTER.md §6.
--
--   Weekly arc (a lean, not a queue: an ordering key after language, consent and freshness):
--     Mon support · Tue curiosity · Wed play · Thu appreciation · Fri good news ·
--     Sat novelty / secure base · Sun meaning and repair.
--     Outside stress first (Neff & Karney 2009), positive lanes through the week (Gable et al.
--     2004; Algoe et al. 2010), novelty at the weekend (Aron et al. 2000; Coulter & Malouff 2013).
--   Depth gate: a couple with fewer than 30 answers opened together meets depth <= 2 in the
--     daily flow, then <= 3; a "bize uygun değil" in the last two days lowers it by one. Depth 4-5
--     never reaches the daily flow by chance (it was already rare; now it is ordered last).
--   Merdiven is never a daily round (it is chosen); Fark Ettim is the Thursday quiz.
-- Everything else (intimacy rung, no-repeat, topic balance, free slot) is the 1.1 body unchanged.
begin;

create or replace function public.daily_arc(p_day date) returns text[]
language sql immutable set search_path = public as $$
  select case extract(isodow from p_day)::int
    when 1 then array['support', 'responsiveness']
    when 2 then array['curiosity', 'self_disclosure']
    when 3 then array['play']
    when 4 then array['appreciation']
    when 5 then array['capitalization']
    when 6 then array['self_expansion', 'autonomy']
    else array['shared_meaning', 'repair'] end
$$;

create or replace function public.daily_depth_ceiling(p_couple uuid, p_day date) returns integer
language sql stable security definer set search_path = public as $$
  select greatest(1,
    (case when (select count(*) from activity_items i
                where i.couple_id = p_couple and i.revealed_at is not null) < 30 then 2 else 3 end)
    - (case when exists (select 1 from question_skips s where s.couple_id = p_couple and s.reason = 'not_for_us'
                         and s.day between p_day - 2 and p_day - 1) then 1 else 0 end))
$$;
revoke all on function public.daily_depth_ceiling(uuid, date) from public, anon, authenticated;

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
      limit v_game.round_size
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $function$;

CREATE OR REPLACE FUNCTION public.pick_daily_question(p_couple uuid, p_day date DEFAULT NULL::date)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with ctx as (
    select coalesce(p_day, public.couple_day(p_couple)) as day,
           (select c.status from couples c where c.id = p_couple) as status,
           public.couple_languages(p_couple) as langs
  ), lim as (
    select public.daily_intimacy_ceiling(p_couple, ctx.day) as ceiling,
           (ctx.status = 'active'
             and not public.daily_rounds_can_carry_intimacy(p_couple, ctx.day)) as need
    from ctx
  ), eligible as (
    select q.id, q.pack_id, q.construct, coalesce(q.depth, 2) as depth, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind,
           (q.prompt ?& ctx.langs) as has_lang, p.intimacy_tier as tier
    from questions q
    join content_packs p on p.id = q.pack_id
    cross join ctx
    cross join lim
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
      and public.content_fits(q.locales, ctx.langs) and public.content_fits(p.locales, ctx.langs)
      and (not p.is_premium or public.couple_is_premium(p_couple))
      and (not p.requires_intimate or public.couple_allows_intimate(p_couple))
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
      and p.intimacy_tier <= lim.ceiling
      and (coalesce(q.presentation, 'question'::presentation_kind) <> 'tiny_challenge' or ctx.status = 'active')
      -- A question the couple skipped or marked "not for us" does not come back.
      and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
  ), usage as (
    select s.question_id, s.last_used from public.seen_questions(p_couple) s
  ), exposure as (
    select q.pack_id, count(*) filter (where a.day >= (select day from ctx)-14) as recent_uses
    from activities a join activity_items i on i.activity_id=a.id join questions q on q.id=i.question_id
    where a.couple_id=p_couple and a.kind='daily' and a.day < (select day from ctx)
    group by q.pack_id
  )
  select coalesce(
    (select e.id from eligible e left join usage u on u.question_id = e.id
     where e.daily_rank <= 14 and u.last_used is null and e.has_lang
       and not (select need from lim)
     order by e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id left join exposure ex on ex.pack_id=e.pack_id cross join ctx
     order by not e.has_lang,
              -- 1.1: only when the day's rounds cannot carry closeness: a question that does.
              ((select need from lim) and not (e.tier between 1 and (select ceiling from lim))),
              -- 1.2: not deeper than this couple's day allows, then unseen, then the weekday's function.
              e.depth > public.daily_depth_ceiling(p_couple, ctx.day),
              u.last_used is not null,
              not (e.construct = any(public.daily_arc(ctx.day))),
              -- Recent small packs cannot displace the older curated catalog for a week.
              (e.id like 'v103_%' and exists (
                select 1 from activities a join activity_items i on i.activity_id=a.id
                where a.couple_id=p_couple and a.day>=ctx.day-6 and a.day<ctx.day
                  and i.question_id like 'v103_%')),
              e.kind <> public.daily_presentation_for(ctx.day),
              e.kind <> 'question',
              -- Affinity breaks near ties; it cannot outweigh a full extra recent exposure.
              coalesce(ex.recent_uses,0)-0.35*public.preference_affinity(p_couple,e.pack_id,e.construct,ctx.day),
              u.last_used nulls first, e.daily_rank, e.id
     limit 1))
$function$;
-- The weekday presentation follows the arc: Monday a check-in, Friday a conversation about the
-- week's good news, Saturday a small invitation to try something new, Sunday a memory.
create or replace function public.daily_presentation_for(p_day date) returns public.presentation_kind
language sql immutable set search_path = public as $$
  select (array['check_in', 'question', 'would_you_rather', 'question', 'conversation', 'tiny_challenge',
                'memory_prompt']::public.presentation_kind[])[extract(isodow from p_day)::int]
$$;

-- "Bu soru neden burada?" for the new topic and the two new constructs.
insert into public.content_set_evidence (set_type, set_id, evidence_id, applies) values
  ('pack', 'yanimda', 'falconier_2015', '{"tr": "Bu konu, zor günlerde birbirinize en çok neyin iyi geldiğini konuşmanız için.", "en": "This topic is for talking about what helps each of you most on hard days."}'),
  ('daily_construct', 'support', 'falconier_2015', '{"tr": "Bugünün sorusu, dışarıdan gelen yükü ve sana iyi gelen desteği konuşmaya davet ediyor.", "en": "Today''s question invites you to talk about outside pressure and the support that helps."}'),
  ('daily_construct', 'autonomy', 'deci_2006', '{"tr": "Bugünün sorusu, birbirinizin kendi alanına duyduğu ihtiyacı konuşmaya davet ediyor.", "en": "Today''s question invites you to talk about each other''s need for space of your own."}')
on conflict (set_type, set_id) do nothing;

commit;
