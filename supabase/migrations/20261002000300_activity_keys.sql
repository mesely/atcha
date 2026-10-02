-- Idempotency keys for activities (start_game, start_guide, ask_partner).
--
-- S-18 (found in this pass): start_game looked the client_id up only within
-- the caller's couple, then inserted. Two taps racing with the same key both
-- missed the lookup, and the loser hit `activities_client_id_key` as a raw
-- 23505 (schema names to the client, the S-10 class). A key that another
-- couple had already used failed the same way. claim_activity_key()
-- serializes callers per key and answers in stable codes:
--   * key unused                   → null (the caller creates the activity)
--   * key used by this couple for  → that activity id (a retry)
--     this kind
--   * key used by another couple,  → invalid_request (never another couple's
--     or for another kind            id, never a raw constraint error)
-- The advisory lock is held until commit, so the second of two concurrent
-- calls sees the first one's row.

create or replace function public.claim_activity_key(p_client_id uuid, p_couple uuid, p_kind public.activity_kind)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_row activities;
begin
  if p_client_id is null then
    return null;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('activity_key:' || p_client_id::text, 0));
  select * into v_row from activities where client_id = p_client_id;
  if v_row.id is null then
    return null;
  end if;
  if v_row.couple_id is distinct from p_couple or v_row.kind <> p_kind then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  return v_row.id;
end $$;

-- start_game, unchanged except for the key handling above.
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
    where couple_id = v_couple and kind = 'game'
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

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.claim_activity_key(uuid, uuid, public.activity_kind) from authenticated;
grant execute on function public.start_game(text, text, uuid) to authenticated;
