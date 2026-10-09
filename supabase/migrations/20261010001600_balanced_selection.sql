-- Forward selector recovery: preserve starter, consent, unused priority and existing snapshots.
begin;
create or replace function public.pick_daily_question(p_couple uuid, p_day date default null) returns text
language sql stable security definer set search_path = public as $$
  with ctx as (
    select coalesce(p_day, public.couple_day(p_couple)) as day,
           (select c.status from couples c where c.id = p_couple) as status
  ), eligible as (
    select q.id, q.pack_id, q.construct, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind
    from questions q
    join content_packs p on p.id = q.pack_id
    cross join ctx
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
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
     where e.daily_rank <= 14 and u.last_used is null
     order by e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id left join exposure ex on ex.pack_id=e.pack_id cross join ctx
     order by u.last_used is not null,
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
$$;
revoke execute on function public.pick_daily_question(uuid, date) from public, anon, authenticated;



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
      -- A full round: non-sensitive items plus at most one R2 item.
      having count(*) filter (where q.risk is distinct from 'R2')
             + least(count(*) filter (where q.risk = 'R2'), 1) >= 5
    ) x on true
    where g.is_active and g.category = v_slot
    order by
      -- The flirty slot prefers a flirty pack; the other slot avoids one.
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
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by (q.format = 'text'), u.uses, u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join lateral (
          select count(*) as uses, max(i.created_at) as last_used
          from activity_items i where i.couple_id = p_couple and i.question_id = q.id
        ) u on true
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      ) r
      -- At most one sensitive (R2) item per round (content_trust rule 2).
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit 5
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $$;
revoke execute on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

commit;
