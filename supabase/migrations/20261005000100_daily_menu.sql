-- Today as the daily menu: besides the daily question, one pick from every
-- active game family and one optional guide, the same for both partners and
-- stable for the couple's calendar day.
--
-- A daily pick is an ordinary game activity holding ONE item, marked with
-- its day (activities.daily_pick_day). Answering, revealing, reactions and
-- outcomes are the existing game engine; get_session opens it like any round.
-- Picks are persisted once per (couple, day, game type), so a refresh, a
-- restart or the partner's phone all see the same pick.
--
-- Picks never count toward the free daily game limit and stay out of Play's
-- session list ("Sıra sende" is for rounds the couple started).

alter table public.activities add column if not exists daily_pick_day date;
alter table public.activities drop constraint if exists activities_daily_pick_is_game;
alter table public.activities add constraint activities_daily_pick_is_game
  check (daily_pick_day is null or kind = 'game');
create unique index if not exists activities_one_pick_per_family
  on public.activities (couple_id, daily_pick_day, game_type_id) where daily_pick_day is not null;

-- ─────────────────────────────────────────────────────────────────────────────
-- start_game: unchanged except that daily picks do not use up free rounds.
-- ─────────────────────────────────────────────────────────────────────────────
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
  select * into v_game from game_types where id = p_game_type and is_active;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_premium := public.couple_is_premium(v_couple);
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
      and (created_at at time zone (select timezone from couples where id = v_couple))::date = public.couple_day(v_couple)
  ) >= public.free_games_per_day() then
    raise exception 'free_limit_reached' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, game_type_id, pack_id, client_id, created_by)
  values (v_couple, 'game', v_game.id, p_pack, p_client_id, v_uid)
  returning id into v_activity;

  for v_q in
    select q.id
    from questions q join content_packs p on p.id = q.pack_id
    left join lateral (
      select count(*) as uses, max(i.created_at) as last_used
      from activity_items i where i.couple_id = v_couple and i.question_id = q.id
    ) u on true
    where q.is_active and p.is_active and q.game_type_id = v_game.id
      and (p_pack is null or q.pack_id = p_pack)
      and (not p.is_premium or v_premium)
      and (q.tone <> 'flirty' or public.couple_allows_flirty(v_couple))
    order by u.uses, u.last_used nulls first, random()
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

-- ─────────────────────────────────────────────────────────────────────────────
-- list_sessions: unchanged except that daily picks are not listed (they live
-- on Today).
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.list_sessions(p_limit integer default 20, p_kind text default 'game') returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if coalesce(p_kind, '') not in ('game', 'guide', 'custom') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  return (
    select coalesce(jsonb_agg(s order by (s ->> 'completed_at') is not null, s ->> 'created_at' desc), '[]'::jsonb)
    from (
      select jsonb_build_object(
        'id', a.id, 'kind', a.kind, 'game_type_id', a.game_type_id, 'pack_id', a.pack_id,
        'guide_id', a.guide_id, 'created_at', a.created_at,
        'completed_at', a.completed_at, 'created_by_me', a.created_by = auth.uid(),
        'total', (select count(*) from activity_items i where i.activity_id = a.id),
        'my_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                         where i.activity_id = a.id and x.user_id = auth.uid()),
        'partner_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                         where i.activity_id = a.id and x.user_id = public.partner_id()),
        'guide', (select jsonb_build_object('title', g.title, 'art', g.art, 'category', g.category, 'minutes', g.minutes)
                  from guides g where g.id = a.guide_id),
        'item', case when a.kind = 'custom' then (
          select jsonb_build_object('id', i.id, 'prompt', i.prompt, 'format', i.format, 'options', i.options)
                 || public.item_status(i.id)
          from activity_items i where i.activity_id = a.id and i.position = 0) end
      ) as s
      from activities a
      where a.couple_id = public.my_couple_id() and a.kind::text = p_kind and a.daily_pick_day is null
      order by a.created_at desc
      limit least(greatest(coalesce(p_limit, 20), 1), 50)
    ) t
  );
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- The picks themselves.
-- ─────────────────────────────────────────────────────────────────────────────
-- Creates today's missing picks for an active couple (one per active game
-- family). The pack is drawn first, uniformly among the packs that still
-- have eligible questions for that family and preferring packs not yet used
-- by today's other picks, so the menu spans themes; within it, the couple's
-- least-used question. Free couples draw from free packs only; flirty
-- content needs mutual consent whatever the plan.
create or replace function public.ensure_daily_picks(p_couple uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_day date := public.couple_day(p_couple);
  v_premium boolean := coalesce(public.couple_is_premium(p_couple), false);
  v_flirty boolean := public.couple_allows_flirty(p_couple);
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
    order by u.uses, u.last_used nulls first, random()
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
end $$;

-- A guide for the couple and day, deterministic (so both partners and every
-- refresh agree) and eligible (active, consent, plan). Ordered by a hash of
-- couple, day and guide, so the choice moves from day to day.
create or replace function public.guide_of_the_day_raw(p_couple uuid, p_day date, p_skip text default null)
returns text
language sql stable security definer set search_path = public as $$
  select g.id from guides g
  where g.is_active
    and (g.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
    and (not g.is_premium or coalesce(public.couple_is_premium(p_couple), false))
    and g.id is distinct from p_skip
  order by md5(p_couple::text || ':' || p_day::text || ':' || g.id), g.id
  limit 1
$$;

-- Today's guide, never yesterday's (when there is anything else to show).
create or replace function public.guide_of_the_day(p_couple uuid, p_day date) returns text
language sql stable security definer set search_path = public as $$
  select coalesce(
    public.guide_of_the_day_raw(p_couple, p_day, public.guide_of_the_day_raw(p_couple, p_day - 1)),
    public.guide_of_the_day_raw(p_couple, p_day))
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- get_today_menu: the daily menu for the caller's couple. Companion to
-- get_today (the daily question stays there).
--
--   { day, is_premium, partner_required,
--     games: [{ game_type_id, title, subtitle, mode, sort_order,
--               activity_id, pack {id, title, tone, is_premium},
--               item {id, format, prompt, options, scale_labels, tone,
--                     mode, allow_prediction, pack_id, …item_status} }],
--     guide: { id, title, subtitle, category, minutes, tone, art,
--              is_premium, active_session } | null }
--
-- A solo couple gets the families without picks (partner_required = true):
-- games need two.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.get_today_menu(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
  v_day date;
  v_active boolean;
  v_guide text;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(p_timezone);
  v_day := public.couple_day(v_couple);
  v_active := (select status from couples where id = v_couple) = 'active';
  perform public.ensure_daily_picks(v_couple);
  v_guide := public.guide_of_the_day(v_couple, v_day);
  return jsonb_build_object(
    'day', v_day,
    'is_premium', coalesce(public.couple_is_premium(v_couple), false),
    'partner_required', not v_active,
    'games', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'game_type_id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'mode', g.mode,
          'sort_order', g.sort_order, 'activity_id', a.id,
          'pack', (select jsonb_build_object('id', p.id, 'title', p.title, 'tone', p.tone, 'is_premium', p.is_premium)
                   from content_packs p where p.id = a.pack_id),
          'item', (
            select jsonb_build_object('id', i.id, 'activity_id', i.activity_id, 'format', i.format,
              'mode', i.mode, 'allow_prediction', i.allow_prediction, 'prompt', i.prompt,
              'options', i.options, 'scale_labels', i.scale_labels, 'tone', i.tone, 'pack_id', i.pack_id)
              || public.item_status(i.id)
            from activity_items i where i.activity_id = a.id and i.position = 0))
        order by g.sort_order, g.id), '[]'::jsonb)
      from game_types g
      left join activities a on a.couple_id = v_couple and a.daily_pick_day = v_day and a.game_type_id = g.id
      where g.is_active and (a.id is not null or not v_active)
    ),
    'guide', (
      select jsonb_build_object('id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'category', g.category,
        'minutes', g.minutes, 'tone', g.tone, 'art', g.art, 'is_premium', g.is_premium,
        'active_session', (
          select a.id from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is null
          order by a.created_at desc limit 1))
      from guides g where g.id = v_guide)
  );
end $$;

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.ensure_daily_picks(uuid) from authenticated;
revoke execute on function public.guide_of_the_day_raw(uuid, date, text) from authenticated;
revoke execute on function public.guide_of_the_day(uuid, date) from authenticated;
grant execute on function public.start_game(text, text, uuid) to authenticated;
grant execute on function public.list_sessions(integer, text) to authenticated;
grant execute on function public.get_today_menu(text) to authenticated;
