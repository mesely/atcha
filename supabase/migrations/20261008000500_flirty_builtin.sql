-- Flirty content is built in.
--
-- Until now it needed both partners to opt in, and its main pack was premium,
-- so nobody saw it. It is now on unless a partner explicitly turns it off
-- (set_flirty_consent(false) still writes an opt-out that is respected), the
-- 'flortoz' pack is part of the free catalog, and when the couple allows it
-- one of the two daily rounds comes from a flirty pack. The daily question
-- keeps its own rotation. Forward-only; no data is rewritten.

alter table public.tone_consents alter column allow_flirty set default true;

update public.content_packs set is_premium = false where id = 'flortoz';

create or replace function public.my_flirty_consent() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((
    select t.allow_flirty from tone_consents t
    where t.user_id = auth.uid() and t.couple_id = public.my_couple_id()
  ), true)
$$;

create or replace function public.couple_allows_flirty(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select count(*) = 2 and bool_and(coalesce(t.allow_flirty, true))
  from couple_members m
  left join tone_consents t on t.user_id = m.user_id and t.couple_id = m.couple_id
  where m.couple_id = p_couple and m.left_at is null
$$;
revoke execute on function public.couple_allows_flirty(uuid) from public, anon, authenticated;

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
  -- With flirty content allowed, one round a day is drawn from a flirty
  -- pack: the game on even days, the quiz on odd ones.
  v_flirty_slot text := case when v_flirty then
    case when (v_day - date '2026-01-01') % 2 = 0 then 'game' else 'quiz' end end;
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
      (v_slot is not distinct from v_flirty_slot
        and (select p.tone from content_packs p where p.id = x.pack_id) is distinct from 'flirty'),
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
