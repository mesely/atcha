-- Atcha HS 1.0.7 — languages and cultural fit at the content-model level.
--
-- Additive only: no content is rewritten or removed.
--  * profiles / device_tokens speak the seven app languages (registry tags:
--    tr, en, es, pt-BR, de, fr, uk).
--  * `locales text[]` on questions, packs, guides, date ideas and duel
--    topics: null means the content works in every culture (it is shown in
--    the reader's language, falling back to English, then Turkish); a list
--    keeps culture-bound content (bayram, kız isteme…) to couples whose
--    languages are all in it.
--  * Shared activities stay one activity: items keep their full language map
--    and each partner reads it in their own language. Selection prefers
--    content written in every language the couple uses.
--  * duel_topics gain `options_i18n` (language → the 64 options, same order),
--    so a pick index means the same option in every language.

alter table public.profiles drop constraint if exists profiles_locale_check;
alter table public.profiles add constraint profiles_locale_check
  check (locale in ('tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk'));
alter table public.device_tokens drop constraint if exists device_tokens_locale_check;
alter table public.device_tokens add constraint device_tokens_locale_check
  check (locale in ('tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk'));

alter table public.questions add column if not exists locales text[];
alter table public.content_packs add column if not exists locales text[];
alter table public.guides add column if not exists locales text[];
alter table public.date_ideas add column if not exists locales text[];
alter table public.duel_topics add column if not exists locales text[];
alter table public.duel_topics add column if not exists options_i18n jsonb;

comment on column public.questions.locales is
  'null: every culture. Otherwise only couples whose languages are all listed (culture-bound content).';

-- The languages a couple reads in (each active member's profile language).
create or replace function public.couple_languages(p_couple uuid) returns text[]
language sql stable security definer set search_path = public as $$
  select coalesce(array_agg(distinct coalesce(p.locale, 'tr') order by coalesce(p.locale, 'tr')), array['tr'])
  from couple_members m join profiles p on p.id = m.user_id
  where m.couple_id = p_couple and m.left_at is null
$$;

-- Content may be shown to a couple reading in p_langs.
create or replace function public.content_fits(p_locales text[], p_langs text[]) returns boolean
language sql immutable as $$
  select p_locales is null or p_locales @> p_langs
$$;

-- The caller's own language (solo rounds, catalogues before pairing).
create or replace function public.my_language() returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select locale from profiles where id = auth.uid()), 'tr')
$$;

revoke all on function public.couple_languages(uuid), public.my_language() from public, anon, authenticated;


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
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
      and (coalesce(q.presentation, 'question'::presentation_kind) <> 'tiny_challenge' or ctx.status = 'active')
      -- A question the couple skipped or marked "not for us" does not come back.
      and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
  ), usage as (
    select i.question_id, max(i.created_at) as last_used
    from activity_items i join activities a on a.id = i.activity_id
    where a.couple_id = p_couple and a.kind = 'daily'
    group by i.question_id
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
      select q.pack_id, count(*) filter (where q.prompt ?& v_langs) as lang_n
      from questions q join content_packs p on p.id = q.pack_id
      where q.game_type_id = g.id and q.is_active and p.is_active
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)
        and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      group by q.pack_id
      having count(*) filter (where q.risk is distinct from 'R2')
             + least(count(*) filter (where q.risk = 'R2'), 1) >= g.round_size
    ) x on true
    where g.is_active and g.category = v_slot
    order by
      (x.lang_n < g.round_size),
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
               not (q.prompt ?& v_langs) as no_lang,
               public.season_rank(q.cultural_tags, v_day) as season,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by not (q.prompt ?& v_langs), public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           u.uses, u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join lateral (
          select count(*) as uses, max(i.created_at) as last_used
          from activity_items i where i.couple_id = p_couple and i.question_id = q.id
        ) u on true
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
          and public.content_fits(q.locales, v_langs)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.no_lang, r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle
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
             (select count(*) from activity_items i where i.couple_id = p_couple and i.question_id = q.id) as uses
      from questions q join content_packs p on p.id = q.pack_id
      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)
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
    left join lateral (
      select count(*) as uses, max(i.created_at) as last_used
      from activity_items i where i.couple_id = p_couple and i.question_id = q.id
    ) u on true
    where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
      and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      and public.content_fits(q.locales, v_langs)
    order by not (q.prompt ?& v_langs), u.uses, u.last_used nulls first, random()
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
      select q.id, q.risk, u.uses, u.last_used, x.shuffle, not (q.prompt ?& v_langs) as no_lang,
             public.season_rank(q.cultural_tags, v_day) as season,
             row_number() over (partition by q.risk = 'R2'
                                order by not (q.prompt ?& v_langs), public.season_rank(q.cultural_tags, v_day), u.uses,
                                         u.last_used nulls first, x.shuffle) as nth
      from questions q join content_packs p on p.id = q.pack_id
      left join lateral (
        select count(*) as uses, max(i.created_at) as last_used
        from activity_items i where i.couple_id = v_couple and i.question_id = q.id
      ) u on true
      cross join lateral (select random() as shuffle) x
      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and (p_pack is null or q.pack_id = p_pack)
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)
        and (q.tone <> 'flirty' or public.couple_allows_flirty(v_couple))
    ) r
    where r.risk is distinct from 'R2' or r.nth = 1
    order by r.no_lang, r.season, r.uses, r.last_used nulls first, r.shuffle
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

CREATE OR REPLACE FUNCTION public.solo_round(p_game_type text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_game game_types;
  v_langs text[] := array[public.my_language()];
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
        select q.*, row_number() over (order by not (q.prompt ?& v_langs), random()) as n
        from questions q join content_packs p on p.id = q.pack_id
        where q.is_active and p.is_active and not p.is_premium and q.game_type_id = v_game.id
          and q.tone <> 'flirty' and p.tone <> 'flirty' and q.risk is distinct from 'R2'
          and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
      ) q where q.n <= v_game.round_size), '[]'::jsonb));
end $function$;

CREATE OR REPLACE FUNCTION public.duel_week_topic(p_couple uuid, p_week date)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with eligible as (
    select t.id, row_number() over (order by t.sort_order, t.id) - 1 as n, count(*) over () as total
    from duel_topics t
    where t.is_active and (t.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
      and public.content_fits(t.locales, public.couple_languages(p_couple))
  )
  select id from eligible
  where n = ((((p_week - date '2026-10-12') / 7) % total) + total) % total
$function$;

CREATE OR REPLACE FUNCTION public.duel_match_json(p_match duel_matches)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select jsonb_build_object(
    'week', p_match.week,
    'topic', (select jsonb_build_object('id', t.id, 'title', t.title, 'tone', t.tone, 'options', to_jsonb(t.options), 'options_i18n', t.options_i18n)
              from duel_topics t where t.id = p_match.topic_id),
    'state', p_match.state,
    'joined_me', auth.uid() = any(p_match.joined),
    'joined_partner', exists (select 1 from unnest(p_match.joined) j where j <> auth.uid()),
    'my_pick', p_match.picks ->> auth.uid()::text,
    'partner_picked', exists (select 1 from jsonb_object_keys(p_match.picks) k where k <> auth.uid()::text),
    'partner_pick', (select p_match.picks ->> k from jsonb_object_keys(p_match.picks) k
                     where k <> auth.uid()::text limit 1),
    'conflict', p_match.conflict,
    'finished', p_match.finished_at is not null)
$function$;

CREATE OR REPLACE FUNCTION public.guide_catalog()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_couple uuid := public.my_couple_id();
  v_premium boolean;
  v_flirty boolean;
  v_langs text[];
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
  v_langs := case when v_couple is null then array[public.my_language()] else public.couple_languages(v_couple) end;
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
      where g.is_active and (g.tone <> 'flirty' or v_flirty) and public.content_fits(g.locales, v_langs)
    )
  );
end $function$;

CREATE OR REPLACE FUNCTION public.guide_of_the_day_raw(p_couple uuid, p_day date, p_skip text DEFAULT NULL::text)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select g.id from guides g
  where g.is_active
    and (g.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
    and (not g.is_premium or coalesce(public.couple_is_premium(p_couple), false))
    and g.id is distinct from p_skip
    and public.content_fits(g.locales, public.couple_languages(p_couple))
  order by not (g.title ?& public.couple_languages(p_couple)),
    md5(p_couple::text || ':' || p_day::text || ':' || g.id), g.id
  limit 1
$function$;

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
  v_langs text[];
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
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
      where p.is_active and (p.tone <> 'flirty' or v_flirty) and public.content_fits(p.locales, v_langs)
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
  v_langs text[];
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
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
          where p.is_active and (p.tone <> 'flirty' or v_flirty) and public.content_fits(p.locales, v_langs)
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
