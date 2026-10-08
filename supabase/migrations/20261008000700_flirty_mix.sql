-- One flirty round a day, not two.
--
-- 20261008000500 made the flirty slot prefer a flirty pack but left the other
-- slot free to land on one too, so some days both rounds were flirty. The
-- other slot now avoids flirty packs (it still takes one if nothing else is
-- left). Rounds that already exist are not touched. Forward-only.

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
      -- The flirty slot prefers a flirty pack; the other slot avoids one.
      (case when v_slot is not distinct from v_flirty_slot
        then (select p.tone from content_packs p where p.id = x.pack_id) is distinct from 'flirty'
        else (select p.tone from content_packs p where p.id = x.pack_id) is not distinct from 'flirty' end),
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
