-- Atchapoly on one phone or two (1.2.0+58).
--   * A new game is "local": the phone that opened it plays both seats (the two partners' names, one screen).
--   * The partner can join from their own phone at any time (board_join); from then on each phone plays its
--     own seat only, and the opener can no longer act for the partner.
--   * The game no longer needs the intimate pack: any connected couple can open it.
-- Games already in progress stay two-phone games (local = false).

alter table public.board_games add column if not exists local boolean not null default false;

-- The seat the caller acts in: their own; the opener of a local game, the seat it asks for; the partner of a
-- local game must join first. (The tester-only test mode keeps its rules.)
create or replace function public.board_seat(p_game board_games, p_seat text) returns text
language plpgsql stable security definer set search_path = public as $$
begin
  if p_game.test_mode then
    if auth.uid() is distinct from p_game.user_a or not public.board_is_tester() then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if p_seat is null or p_seat not in ('a', 'b') then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    return p_seat;
  end if;
  if auth.uid() = p_game.user_a then
    if p_game.local and p_seat in ('a', 'b') then
      return p_seat;
    end if;
    return 'a';
  end if;
  if auth.uid() = p_game.user_b then
    if p_game.local then
      raise exception 'join_first' using errcode = 'P0001';
    end if;
    return 'b';
  end if;
  raise exception 'forbidden' using errcode = '42501';
end $$;
revoke all on function public.board_seat(board_games, text) from public, anon, authenticated;

create or replace function public.board_json(p_game board_games) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', p_game.id, 'status', p_game.status, 'test_mode', p_game.test_mode, 'local', p_game.local,
    'my_seat', case when p_game.test_mode then null
                    when auth.uid() = p_game.user_a then 'a' when auth.uid() = p_game.user_b then 'b' end,
    'seats', jsonb_build_object('a', p_game.user_a, 'b', p_game.user_b),
    'ready', p_game.ready, 'target', p_game.target, 'turn', p_game.turn, 'phase', p_game.phase,
    'pos', p_game.pos, 'alev', p_game.alev, 'caged', p_game.caged, 'roll', p_game.roll, 'event', p_game.event,
    'rolls', p_game.rolls, 'seq', p_game.seq, 'winner', p_game.winner,
    'updated_at', p_game.updated_at, 'finished_at', p_game.finished_at)
$$;
revoke all on function public.board_json(board_games) from public, anon, authenticated;

-- Opens the couple's game: the one in progress, else a new local lobby on this phone.
create or replace function public.board_open(p_test boolean default false, p_target smallint default 30)
returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_partner uuid := public.partner_id();
  v_game board_games;
begin
  if auth.uid() is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_test and not public.board_is_tester() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not p_test then
    if v_couple is null or v_partner is null
       or (select status from couples where id = v_couple) is distinct from 'active' then
      raise exception 'partner_required' using errcode = 'P0001';
    end if;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('board:' || coalesce(v_couple::text, '') || ':' || auth.uid()::text
                                                 || ':' || p_test::text, 0));
  perform public.board_sweep(v_couple, auth.uid());
  v_game := public.board_live(p_test);
  if v_game.id is null then
    insert into board_games (couple_id, user_a, user_b, test_mode, local, target)
    values (v_couple, auth.uid(), case when p_test then auth.uid() else v_partner end, p_test, not p_test,
            greatest(10, least(99, coalesce(p_target, 30))))
    returning * into v_game;
  end if;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_open(boolean, smallint) from public, anon;
grant execute on function public.board_open(boolean, smallint) to authenticated;

-- The partner joins a local game from their own phone: from now on each phone plays its own seat.
create or replace function public.board_join(p_game uuid) returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_game board_games;
begin
  select * into v_game from board_games where id = p_game for update;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_game.test_mode or auth.uid() is distinct from v_game.user_b then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_game.local and v_game.status in ('lobby', 'playing') then
    update board_games set local = false, seq = seq + 1, updated_at = now()
    where id = v_game.id returning * into v_game;
  end if;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_join(uuid) from public, anon;
grant execute on function public.board_join(uuid) to authenticated;
