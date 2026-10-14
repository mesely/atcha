-- Atcha HS 1.0.8: the same question does not come back to the same people
-- until the pool is used up (daily, quizzes, games, Keşfet, Kaç Kalp, Sırala,
-- duel topics). Root cause on production: small packs (the flirty one is 10-15
-- questions) were picked again and again for a round while their questions
-- were already seen, and history stopped at the couple, so a person who joined
-- a new couple started over. Content ids and old answers are untouched.
begin;

-- One history: this couple's items, plus what each current member answered in
-- earlier couples. Newest use per question; internal only.
create or replace function public.seen_questions(p_couple uuid)
returns table (question_id text, uses integer, last_used timestamptz)
language sql stable security definer set search_path to 'public' as $$
  select s.question_id, sum(s.uses)::integer, max(s.last_used)
  from (
    select i.question_id, count(*) as uses, max(i.created_at) as last_used
    from activity_items i where i.couple_id = p_couple group by i.question_id
    union all
    select i.question_id, count(*), max(a.created_at)
    from couple_members m
    join answers a on a.user_id = m.user_id
    join activity_items i on i.id = a.item_id
    where m.couple_id = p_couple and m.left_at is null and i.couple_id <> p_couple
    group by i.question_id
  ) s
  group by s.question_id
$$;
revoke all on function public.seen_questions(uuid) from public, anon, authenticated;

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
  ), eligible as (
    select q.id, q.pack_id, q.construct, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind,
           (q.prompt ?& ctx.langs) as has_lang
    from questions q
    join content_packs p on p.id = q.pack_id
    cross join ctx
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
      and public.content_fits(q.locales, ctx.langs) and public.content_fits(p.locales, ctx.langs)
      and (not p.is_premium or public.couple_is_premium(p_couple))
      and (not p.requires_intimate or public.couple_allows_intimate(p_couple))
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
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
     order by e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id left join exposure ex on ex.pack_id=e.pack_id cross join ctx
     order by not e.has_lang,
              u.last_used is not null,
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

CREATE OR REPLACE FUNCTION public.ensure_daily_rounds(p_couple uuid, p_day date DEFAULT NULL::date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_day date := coalesce(p_day, public.couple_day(p_couple));
  v_premium boolean := coalesce(public.couple_is_premium(p_couple), false);
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_langs text[] := public.couple_languages(p_couple);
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
      select q.pack_id, count(*) filter (where q.prompt ?& v_langs) as lang_n,
             count(*) filter (where sq.question_id is null and q.risk is distinct from 'R2') as fresh_n
      from questions q join content_packs p on p.id = q.pack_id
      left join public.seen_questions(p_couple) sq on sq.question_id = q.id
      where q.game_type_id = g.id and q.is_active and p.is_active
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)
        and (not p.requires_intimate or public.couple_allows_intimate(p_couple))
        and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      group by q.pack_id
      having count(*) filter (where q.risk is distinct from 'R2')
             + least(count(*) filter (where q.risk = 'R2'), 1) >= g.round_size
    ) x on true
    where g.is_active and g.category = v_slot
    order by
      (x.lang_n < g.round_size),
      -- A pack that cannot fill a round with unseen questions waits for the others.
      (x.fresh_n < g.round_size),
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
        select q.id, q.risk, (q.format = 'text') as is_text, coalesce(u.uses, 0) as uses, u.last_used,
               not (q.prompt ?& v_langs) as no_lang,
               public.season_rank(q.cultural_tags, v_day) as season,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           coalesce(u.uses, 0), u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join public.seen_questions(p_couple) u on u.question_id = q.id
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
          and public.content_fits(q.locales, v_langs)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.no_lang, (r.uses > 0), r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit v_game.round_size
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $function$;

CREATE OR REPLACE FUNCTION public.ensure_daily_picks(p_couple uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_day date := public.couple_day(p_couple);
  v_premium boolean := coalesce(public.couple_is_premium(p_couple), false);
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_langs text[] := public.couple_languages(p_couple);
  v_used text[];
  v_game game_types;
  v_pack text;
  v_question text;
  v_activity uuid;
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  -- One creator per couple and day; the other request then finds the rows.
  perform pg_advisory_xact_lock(hashtextextended('daily_picks:' || p_couple::text || ':' || v_day::text, 0));
  select coalesce(array_agg(pack_id), '{}') into v_used
  from activities where couple_id = p_couple and daily_pick_day = v_day;

  for v_game in select * from game_types where is_active order by sort_order, id loop
    if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day
               and game_type_id = v_game.id) then
      continue;
    end if;
    with eligible as (
      select q.id, q.pack_id,
             coalesce(sq.uses, 0) as uses
      from questions q join content_packs p on p.id = q.pack_id
      left join public.seen_questions(p_couple) sq on sq.question_id = q.id
      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)
        and (not p.requires_intimate or public.couple_allows_intimate(p_couple))
        and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
    )
    select e.pack_id into v_pack
    from eligible e
    group by e.pack_id
    order by (e.pack_id = any(v_used)), min(e.uses), random()
    limit 1;
    if v_pack is null then
      continue;
    end if;
    select q.id into v_question
    from questions q join content_packs p on p.id = q.pack_id
    left join public.seen_questions(p_couple) u on u.question_id = q.id
    where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
      and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      and public.content_fits(q.locales, v_langs)
    order by not (q.prompt ?& v_langs), coalesce(u.uses, 0), u.last_used nulls first, random()
    limit 1;
    if v_question is null then
      continue;
    end if;
    insert into activities (couple_id, kind, game_type_id, pack_id, daily_pick_day)
    values (p_couple, 'game', v_game.id, v_pack, v_day)
    returning id into v_activity;
    perform public.add_item(v_activity, p_couple, 0, v_question, v_game.mode, v_game.mode = 'predict');
    v_used := v_used || v_pack;
  end loop;
end $function$;

CREATE OR REPLACE FUNCTION public.start_game(p_game_type text, p_pack text DEFAULT NULL::text, p_client_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
  v_langs text[];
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
  v_langs := public.couple_languages(v_couple);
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
    if v_pack.requires_intimate and not public.couple_allows_intimate(v_couple) then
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
      select q.id, q.risk, coalesce(u.uses, 0) as uses, u.last_used, x.shuffle, not (q.prompt ?& v_langs) as no_lang,
             public.season_rank(q.cultural_tags, v_day) as season,
             row_number() over (partition by q.risk = 'R2'
                                order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, public.season_rank(q.cultural_tags, v_day), coalesce(u.uses, 0),
                                         u.last_used nulls first, x.shuffle) as nth
      from questions q join content_packs p on p.id = q.pack_id
      left join public.seen_questions(v_couple) u on u.question_id = q.id
      cross join lateral (select random() as shuffle) x
      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and (p_pack is null or q.pack_id = p_pack)
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)
        and (not p.requires_intimate or public.couple_allows_intimate(v_couple))
        and (q.tone <> 'flirty' or public.couple_allows_flirty(v_couple))
    ) r
    where r.risk is distinct from 'R2' or r.nth = 1
    order by r.no_lang, (r.uses > 0), r.season, r.uses, r.last_used nulls first, r.shuffle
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
end $function$;

CREATE OR REPLACE FUNCTION public.pack_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_couple uuid := public.my_couple_id();
  v_premium boolean;
  v_flirty boolean;
  v_intimate boolean;
  v_langs text[];
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
  v_intimate := v_couple is not null and public.couple_allows_intimate(v_couple);
  v_langs := case when v_couple is null then array[public.my_language()] else public.couple_languages(v_couple) end;
  return jsonb_build_object(
    'is_premium', v_premium,
    'packs', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', p.id, 'title', p.title, 'description', p.description, 'tone', p.tone,
        'is_premium', p.is_premium, 'locked', public.couple_access(v_couple) = 'free' or (p.is_premium and not v_premium), 'art', p.art,
        'question_count', x.questions, 'guide_count', x.guides, 'games', x.games
      ) order by case when v_premium then public.preference_affinity(v_couple, p.id) else 0 end desc, p.sort_order, p.id), '[]'::jsonb)
      from content_packs p
      cross join lateral (
        select
          (select count(*) from questions q join game_types g on g.id = q.game_type_id
            where q.pack_id = p.id and q.is_active and g.is_active and (q.tone <> 'flirty' or v_flirty)
              and public.content_fits(q.locales, v_langs)) as questions,
          (select count(*) from guides gd
            where gd.pack_id = p.id and gd.is_active and (gd.tone <> 'flirty' or v_flirty)
              and public.content_fits(gd.locales, v_langs)) as guides,
          (select coalesce(jsonb_agg(jsonb_build_object(
              'id', g.id, 'title', g.title, 'mode', g.mode, 'round_size', g.round_size,
              'question_count', n.n, 'full_round', n.n >= g.round_size
            ) order by g.sort_order, g.id), '[]'::jsonb)
            from game_types g
            cross join lateral (
              select count(*) as n from questions q
              where q.pack_id = p.id and q.game_type_id = g.id and q.is_active and (q.tone <> 'flirty' or v_flirty)
                and public.content_fits(q.locales, v_langs)
            ) n
            where g.is_active and n.n > 0) as games
      ) x
      where p.is_active and (p.tone <> 'flirty' or v_flirty) and (not p.requires_intimate or v_intimate) and public.content_fits(p.locales, v_langs)
        and (x.questions > 0 or x.guides > 0)
    )
  );
end $function$;

CREATE OR REPLACE FUNCTION public.play_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_couple uuid := public.my_couple_id();
  v_premium boolean;
  v_flirty boolean;
  v_intimate boolean;
  v_langs text[];
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
  v_intimate := v_couple is not null and public.couple_allows_intimate(v_couple);
  v_langs := case when v_couple is null then array[public.my_language()] else public.couple_languages(v_couple) end;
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
              and public.content_fits(q.locales, v_langs)
          ) x on x.n > 0
          where p.is_active and (p.tone <> 'flirty' or v_flirty) and (not p.requires_intimate or v_intimate) and public.content_fits(p.locales, v_langs)
        )
      ) order by g.sort_order, g.id), '[]'::jsonb)
      from game_types g where g.is_active
    ),
    'date_ideas', jsonb_build_object(
      'available', (select count(*) from date_ideas d where d.is_active and (not d.is_premium or v_premium)
                     and public.content_fits(d.locales, v_langs)),
      'locked', (select count(*) from date_ideas d where d.is_active and d.is_premium and not v_premium
                  and public.content_fits(d.locales, v_langs))
    )
  );
end $function$;

CREATE OR REPLACE FUNCTION public.duel_week_topic(p_couple uuid, p_week date)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  -- Topics this couple has not had come first, in the usual rotation order;
  -- once all were played, the one played longest ago. Stable for a given
  -- couple and week: only weeks before p_week count, and a match that
  -- already exists for this week keeps its topic.
  select coalesce(
    (select m.topic_id from duel_matches m where m.couple_id = p_couple and m.week = p_week limit 1),
    (select t.id
     from duel_topics t
     left join (select topic_id, max(week) as last_week from duel_matches
                where couple_id = p_couple and week < p_week group by topic_id) h on h.topic_id = t.id
     where t.is_active and (t.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
       and public.content_fits(t.locales, public.couple_languages(p_couple))
     order by h.last_week nulls first,
              (((row_number() over (order by t.sort_order, t.id) - 1
                 - ((p_week - date '2026-10-12') / 7)) % count(*) over ()) + count(*) over ()) % count(*) over (),
              t.sort_order, t.id
     limit 1))
$function$;

commit;
