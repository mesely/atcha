-- ATCHA 1.2 — "Ateş Yolu": an original adults-only roll-and-move board game for the two partners, played live
-- on two phones (Keşfet; only for couples who both opened intimate content).
--
-- The server owns everything: who sits where, whose turn it is, the dice, the move, the square's event, the card
-- drawn (a shuffled deck per game, no repeats until it runs out), the points (alev) and the end. Clients only send
-- intentions with a request id (idempotent) and animate what the server decided. Realtime: a broadcast "changed"
-- ping on board:<couple>; the client then reads board_state (the row's seq orders the snapshots).
--
-- Test mode: a user on board_testers can open a game in which they hold both seats (p_seat chooses the seat);
-- nobody else can, whatever the client sends.
--
-- Content (texts) lives in the app (assets/board/board_content.json); the server knows each square's kind and
-- each card's deck and points (tool/v120/board/build_board.py writes both from tool/v120/board/content.json).

create table if not exists public.board_squares (
  idx smallint primary key check (idx between 0 and 39),
  kind text not null check (kind in ('start', 'rest', 'cage', 'gocage', 'deck', 'task', 'again', 'back', 'forward', 'swap')),
  deck text check (deck in ('ates', 'soru', 'cesaret', 'poz')),
  steps smallint,
  alev smallint not null default 0,
  check ((kind = 'deck') = (deck is not null))
);
alter table public.board_squares enable row level security;
revoke all on public.board_squares from anon, authenticated;

create table if not exists public.board_cards (
  id text primary key check (id ~ '^[a-z][0-9]{2,3}$'),
  deck text not null check (deck in ('ates', 'soru', 'cesaret', 'poz', 'final')),
  alev smallint not null default 1,
  is_active boolean not null default true
);
alter table public.board_cards enable row level security;
revoke all on public.board_cards from anon, authenticated;

-- Who may hold both seats (test mode). Server-side only; no policy reads or writes it from a client.
create table if not exists public.board_testers (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.board_testers enable row level security;
revoke all on public.board_testers from anon, authenticated;
insert into public.board_testers (user_id)
select id from auth.users where lower(email) = 'slmnylmz2002@gmail.com'
on conflict do nothing;

create table if not exists public.board_games (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid references public.couples (id) on delete cascade,
  user_a uuid not null references auth.users (id) on delete cascade,
  user_b uuid not null references auth.users (id) on delete cascade,
  test_mode boolean not null default false,
  status text not null default 'lobby' check (status in ('lobby', 'playing', 'finished', 'abandoned')),
  ready jsonb not null default '{}'::jsonb,
  target smallint not null default 30 check (target between 10 and 99),
  turn text check (turn in ('a', 'b')),
  phase text check (phase in ('roll', 'event', 'finished')),
  pos jsonb not null default '{"a": 0, "b": 0}'::jsonb,
  alev jsonb not null default '{"a": 0, "b": 0}'::jsonb,
  caged jsonb not null default '{"a": 0, "b": 0}'::jsonb,  -- 0 free; 1..2 = turns waited in Kafes (+1)
  roll jsonb,
  event jsonb,
  decks jsonb not null default '{}'::jsonb,
  rolls integer not null default 0,
  seq integer not null default 0,
  last_req jsonb not null default '{}'::jsonb,
  winner text check (winner in ('a', 'b')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  finished_at timestamptz,
  check (test_mode or user_a <> user_b)
);
create unique index if not exists board_games_one_live on public.board_games (couple_id)
  where status in ('lobby', 'playing') and not test_mode;
create unique index if not exists board_games_one_test on public.board_games (user_a)
  where status in ('lobby', 'playing') and test_mode;
alter table public.board_games enable row level security;
revoke all on public.board_games from anon, authenticated;
grant select on public.board_games to authenticated;
drop policy if exists board_games_read on public.board_games;
create policy board_games_read on public.board_games for select to authenticated
  using (auth.uid() = user_a or auth.uid() = user_b);

-- ─── helpers ────────────────────────────────────────────────────────────────────────────────────
create or replace function public.board_is_tester() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from board_testers where user_id = auth.uid())
$$;
revoke all on function public.board_is_tester() from public, anon;
grant execute on function public.board_is_tester() to authenticated;

-- The seat the caller acts in: their own, or (test mode, tester only) the one asked for.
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
  if auth.uid() = p_game.user_a then return 'a'; end if;
  if auth.uid() = p_game.user_b then return 'b'; end if;
  raise exception 'forbidden' using errcode = '42501';
end $$;
revoke all on function public.board_seat(board_games, text) from public, anon, authenticated;

create or replace function public.board_json(p_game board_games) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', p_game.id, 'status', p_game.status, 'test_mode', p_game.test_mode,
    'my_seat', case when p_game.test_mode then null
                    when auth.uid() = p_game.user_a then 'a' when auth.uid() = p_game.user_b then 'b' end,
    'seats', jsonb_build_object('a', p_game.user_a, 'b', p_game.user_b),
    'ready', p_game.ready, 'target', p_game.target, 'turn', p_game.turn, 'phase', p_game.phase,
    'pos', p_game.pos, 'alev', p_game.alev, 'caged', p_game.caged, 'roll', p_game.roll, 'event', p_game.event,
    'rolls', p_game.rolls, 'seq', p_game.seq, 'winner', p_game.winner,
    'updated_at', p_game.updated_at, 'finished_at', p_game.finished_at)
$$;
revoke all on function public.board_json(board_games) from public, anon, authenticated;

-- A shuffled order of every active card of every deck.
create or replace function public.board_new_decks() returns jsonb
language sql volatile security definer set search_path = public as $$
  select coalesce(jsonb_object_agg(d.deck, jsonb_build_object('order', d.ids, 'i', 0)), '{}'::jsonb)
  from (select deck, jsonb_agg(id order by random()) ids from board_cards where is_active group by deck) d
$$;
revoke all on function public.board_new_decks() from public, anon, authenticated;

-- The next card of a deck; a deck that runs out is shuffled again (never the card just drawn first).
create or replace function public.board_draw(inout p_decks jsonb, p_deck text, out p_card text)
language plpgsql volatile security definer set search_path = public as $$
declare
  v_order jsonb := p_decks -> p_deck -> 'order';
  v_i integer := coalesce((p_decks -> p_deck ->> 'i')::int, 0);
  v_last text;
begin
  if v_order is null or jsonb_array_length(v_order) = 0 then
    p_card := null;
    return;
  end if;
  if v_i >= jsonb_array_length(v_order) then
    v_last := v_order ->> (jsonb_array_length(v_order) - 1);
    select jsonb_agg(id order by (id = v_last), random()) into v_order from board_cards where is_active and deck = p_deck;
    v_i := 0;
  end if;
  p_card := v_order ->> v_i;
  p_decks := jsonb_set(p_decks, array[p_deck], jsonb_build_object('order', v_order, 'i', v_i + 1));
end $$;
revoke all on function public.board_draw(jsonb, text) from public, anon, authenticated;

-- Abandon games nobody touched for a day (so a new one can start).
create or replace function public.board_sweep(p_couple uuid, p_user uuid) returns void
language sql volatile security definer set search_path = public as $$
  update board_games set status = 'abandoned', phase = null, updated_at = now(), seq = seq + 1
  where status in ('lobby', 'playing') and updated_at < now() - interval '24 hours'
    and (couple_id = p_couple or user_a = p_user)
$$;
revoke all on function public.board_sweep(uuid, uuid) from public, anon, authenticated;

create or replace function public.board_live(p_test boolean) returns board_games
language sql stable security definer set search_path = public as $$
  select g.* from board_games g
  where g.status in ('lobby', 'playing') and g.test_mode = p_test
    and (case when p_test then g.user_a = auth.uid() else g.couple_id = public.my_couple_id() end)
  order by g.created_at desc limit 1
$$;
revoke all on function public.board_live(boolean) from public, anon, authenticated;

-- ─── the game ───────────────────────────────────────────────────────────────────────────────────
-- The current game (lobby or playing), else the last finished one in the last hour, else null.
create or replace function public.board_state(p_test boolean default false) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_game board_games;
begin
  v_game := public.board_live(p_test);
  if v_game.id is null then
    select g.* into v_game from board_games g
    where g.status = 'finished' and g.test_mode = p_test and g.finished_at > now() - interval '1 hour'
      and (auth.uid() = g.user_a or auth.uid() = g.user_b)
    order by g.finished_at desc limit 1;
  end if;
  return case when v_game.id is null then null else public.board_json(v_game) end;
end $$;
revoke all on function public.board_state(boolean) from public, anon;
grant execute on function public.board_state(boolean) to authenticated;

-- Opens the couple's game (or the tester's own test game): the one in progress, else a new lobby.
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
    if not coalesce(public.couple_allows_intimate(v_couple), false) then
      raise exception 'intimate_required' using errcode = 'P0001';
    end if;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('board:' || coalesce(v_couple::text, '') || ':' || auth.uid()::text
                                                 || ':' || p_test::text, 0));
  perform public.board_sweep(v_couple, auth.uid());
  v_game := public.board_live(p_test);
  if v_game.id is null then
    insert into board_games (couple_id, user_a, user_b, test_mode, target)
    values (v_couple, auth.uid(), case when p_test then auth.uid() else v_partner end, p_test,
            greatest(10, least(99, coalesce(p_target, 30))))
    returning * into v_game;
  end if;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_open(boolean, smallint) from public, anon;
grant execute on function public.board_open(boolean, smallint) to authenticated;

-- "Hazırım": the game starts when both seats are ready; the first player is drawn by the server.
create or replace function public.board_ready(p_game uuid, p_ready boolean default true, p_seat text default null)
returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_game board_games;
  v_seat text;
begin
  select * into v_game from board_games where id = p_game for update;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_seat := public.board_seat(v_game, p_seat);
  if v_game.status <> 'lobby' then
    return public.board_json(v_game);
  end if;
  v_game.ready := case when p_ready then v_game.ready || jsonb_build_object(v_seat, true) else v_game.ready - v_seat end;
  if v_game.ready ? 'a' and v_game.ready ? 'b' then
    v_game.status := 'playing';
    v_game.phase := 'roll';
    v_game.turn := case when random() < 0.5 then 'a' else 'b' end;
    v_game.decks := public.board_new_decks();
    v_game.event := jsonb_build_object('kind', 'first', 'seat', v_game.turn);
  end if;
  update board_games set ready = v_game.ready, status = v_game.status, phase = v_game.phase, turn = v_game.turn,
    decks = v_game.decks, event = v_game.event, seq = seq + 1, updated_at = now()
  where id = v_game.id returning * into v_game;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_ready(uuid, boolean, text) from public, anon;
grant execute on function public.board_ready(uuid, boolean, text) to authenticated;

-- The event of the square a seat lands on (cards drawn here). Moves (back/forward, swap, Kafes) are applied.
create or replace function public.board_land(inout p_game board_games, p_seat text, p_to integer, p_depth integer default 0)
language plpgsql volatile security definer set search_path = public as $$
declare
  v_sq board_squares;
  v_card text;
  v_other text := case when p_seat = 'a' then 'b' else 'a' end;
  v_to integer;
  v_pos jsonb;
begin
  select * into v_sq from board_squares where idx = p_to;
  p_game.pos := jsonb_set(p_game.pos, array[p_seat], to_jsonb(p_to));
  case v_sq.kind
    when 'deck' then
      select d.p_decks, d.p_card into p_game.decks, v_card from public.board_draw(p_game.decks, v_sq.deck) d;
      p_game.event := jsonb_build_object('kind', 'card', 'square', p_to, 'deck', v_sq.deck, 'card', v_card,
                                         'alev', (select alev from board_cards where id = v_card));
    when 'task' then
      p_game.event := jsonb_build_object('kind', 'task', 'square', p_to, 'alev', v_sq.alev);
    when 'gocage' then
      p_game.pos := jsonb_set(p_game.pos, array[p_seat], to_jsonb(10));
      p_game.caged := jsonb_set(p_game.caged, array[p_seat], to_jsonb(1));
      p_game.event := jsonb_build_object('kind', 'gocage', 'square', p_to, 'to', 10);
    when 'swap' then
      v_pos := p_game.pos;
      p_game.pos := jsonb_build_object(p_seat, v_pos -> v_other, v_other, v_pos -> p_seat);
      p_game.event := jsonb_build_object('kind', 'swap', 'square', p_to);
    when 'again' then
      p_game.event := jsonb_build_object('kind', 'again', 'square', p_to);
    when 'back', 'forward' then
      if p_depth > 0 then
        p_game.event := jsonb_build_object('kind', 'rest', 'square', p_to);
      else
        v_to := ((p_to + case when v_sq.kind = 'back' then -v_sq.steps else v_sq.steps end) % 40 + 40) % 40;
        p_game := public.board_land(p_game, p_seat, v_to, 1);
        p_game.event := p_game.event || jsonb_build_object('via', jsonb_build_object('square', p_to, 'kind', v_sq.kind,
                                                                                     'steps', v_sq.steps));
      end if;
    else
      p_game.event := jsonb_build_object('kind', v_sq.kind, 'square', p_to);
  end case;
  p_game.event := p_game.event || jsonb_build_object('seat', p_seat);
end $$;
revoke all on function public.board_land(board_games, text, integer, integer) from public, anon, authenticated;

-- The turn owner rolls; the server draws both dice and resolves the move and the square.
create or replace function public.board_roll(p_game uuid, p_request uuid, p_seat text default null) returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_game board_games;
  v_seat text;
  v_d1 integer := 1 + floor(random() * 6)::int;
  v_d2 integer := 1 + floor(random() * 6)::int;
  v_from integer;
  v_to integer;
  v_path jsonb;
  v_caged integer;
  v_bonus boolean := false;
begin
  select * into v_game from board_games where id = p_game for update;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_seat := public.board_seat(v_game, p_seat);
  if p_request is not null and v_game.last_req ->> v_seat = p_request::text then
    return public.board_json(v_game);  -- the same tap again (retry, double tap): nothing new
  end if;
  if v_game.status <> 'playing' or v_game.phase <> 'roll' then
    raise exception 'wrong_phase' using errcode = 'P0001';
  end if;
  if v_game.turn <> v_seat then
    raise exception 'not_your_turn' using errcode = 'P0001';
  end if;
  v_from := (v_game.pos ->> v_seat)::int;
  v_caged := (v_game.caged ->> v_seat)::int;
  if v_caged > 0 and v_d1 <> v_d2 and v_caged < 3 then
    -- still in Kafes: a double frees you, else you wait (two turns at most)
    v_game.caged := jsonb_set(v_game.caged, array[v_seat], to_jsonb(v_caged + 1));
    v_game.event := jsonb_build_object('kind', 'cage_wait', 'square', 10, 'seat', v_seat, 'waited', v_caged);
    v_to := v_from;
    v_path := '[]'::jsonb;
  else
    v_game.caged := jsonb_set(v_game.caged, array[v_seat], to_jsonb(0));
    v_to := (v_from + v_d1 + v_d2) % 40;
    select jsonb_agg((v_from + s) % 40 order by s) into v_path from generate_series(1, v_d1 + v_d2) s;
    if v_from + v_d1 + v_d2 >= 40 then
      v_bonus := true;  -- passing or landing on Başlangıç
      v_game.alev := jsonb_set(v_game.alev, array[v_seat], to_jsonb((v_game.alev ->> v_seat)::int + 2));
    end if;
    v_game := public.board_land(v_game, v_seat, v_to);
    if v_bonus then
      v_game.event := v_game.event || jsonb_build_object('start_bonus', 2);
    end if;
  end if;
  v_game.rolls := v_game.rolls + 1;
  v_game.roll := jsonb_build_object('n', v_game.rolls, 'seat', v_seat, 'd1', v_d1, 'd2', v_d2, 'from', v_from,
    'to', v_to, 'path', v_path, 'double', v_d1 = v_d2 and v_caged = 0, 'at', now());
  v_game.phase := 'event';
  update board_games set pos = v_game.pos, alev = v_game.alev, caged = v_game.caged, decks = v_game.decks,
    event = v_game.event, roll = v_game.roll, rolls = v_game.rolls, phase = v_game.phase,
    last_req = last_req || jsonb_build_object(v_seat, p_request::text), seq = seq + 1, updated_at = now()
  where id = v_game.id returning * into v_game;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_roll(uuid, uuid, text) from public, anon;
grant execute on function public.board_roll(uuid, uuid, text) to authenticated;

-- The turn owner closes the square's event: done / alt (no-drink alternative) / sip / skip (always free, no
-- points) / redraw (another card of the same deck, once) / ok (nothing to do). Then the next turn, an extra roll
-- (a double, "Tekrar at") or the end.
create or replace function public.board_resolve(p_game uuid, p_action text, p_request uuid, p_seat text default null)
returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_game board_games;
  v_seat text;
  v_kind text;
  v_gain integer := 0;
  v_card text;
  v_again boolean;
begin
  select * into v_game from board_games where id = p_game for update;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_seat := public.board_seat(v_game, p_seat);
  if p_request is not null and v_game.last_req ->> v_seat = p_request::text then
    return public.board_json(v_game);
  end if;
  if v_game.status <> 'playing' or v_game.phase <> 'event' then
    raise exception 'wrong_phase' using errcode = 'P0001';
  end if;
  if v_game.turn <> v_seat then
    raise exception 'not_your_turn' using errcode = 'P0001';
  end if;
  v_kind := v_game.event ->> 'kind';
  if p_action = 'redraw' then
    if v_kind <> 'card' or coalesce((v_game.event ->> 'redrawn')::boolean, false) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    select d.p_decks, d.p_card into v_game.decks, v_card from public.board_draw(v_game.decks, v_game.event ->> 'deck') d;
    v_game.event := v_game.event || jsonb_build_object('card', v_card, 'redrawn', true,
                                                       'alev', (select alev from board_cards where id = v_card));
    update board_games set decks = v_game.decks, event = v_game.event,
      last_req = last_req || jsonb_build_object(v_seat, p_request::text), seq = seq + 1, updated_at = now()
    where id = v_game.id returning * into v_game;
    return public.board_json(v_game);
  end if;
  if v_kind in ('task', 'card') then
    if p_action not in ('done', 'skip', 'alt', 'sip')
       or (p_action in ('alt', 'sip') and v_game.event ->> 'deck' is distinct from 'cesaret') then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    v_gain := case p_action when 'done' then coalesce((v_game.event ->> 'alev')::int, 1)
                            when 'alt' then coalesce((v_game.event ->> 'alev')::int, 1)
                            when 'sip' then 1 else 0 end;
  elsif p_action <> 'ok' then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_game.alev := jsonb_set(v_game.alev, array[v_seat], to_jsonb((v_game.alev ->> v_seat)::int + v_gain));
  if (v_game.alev ->> v_seat)::int >= v_game.target then
    select d.p_decks, d.p_card into v_game.decks, v_card from public.board_draw(v_game.decks, 'final') d;
    v_game.status := 'finished';
    v_game.phase := 'finished';
    v_game.winner := v_seat;
    v_game.event := jsonb_build_object('kind', 'final', 'seat', v_seat, 'card', v_card, 'gain', v_gain,
                                       'action', p_action);
  else
    v_again := v_kind = 'again' or (coalesce((v_game.roll ->> 'double')::boolean, false) and v_kind <> 'gocage');
    v_game.phase := 'roll';
    if not v_again then
      v_game.turn := case when v_seat = 'a' then 'b' else 'a' end;
    end if;
    v_game.event := jsonb_build_object('kind', 'resolved', 'seat', v_seat, 'action', p_action, 'gain', v_gain,
      'of', v_game.event, 'again', v_again);
  end if;
  update board_games set alev = v_game.alev, status = v_game.status, phase = v_game.phase, winner = v_game.winner,
    turn = v_game.turn, event = v_game.event, decks = v_game.decks,
    finished_at = case when v_game.status = 'finished' then now() end,
    last_req = last_req || jsonb_build_object(v_seat, p_request::text), seq = seq + 1, updated_at = now()
  where id = v_game.id returning * into v_game;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_resolve(uuid, text, uuid, text) from public, anon;
grant execute on function public.board_resolve(uuid, text, uuid, text) to authenticated;

-- Leaving: the game ends for both (nothing is lost; a new one can start).
create or replace function public.board_leave(p_game uuid) returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_game board_games;
begin
  select * into v_game from board_games where id = p_game for update;
  if v_game.id is null or (auth.uid() is distinct from v_game.user_a and auth.uid() is distinct from v_game.user_b) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_game.status in ('lobby', 'playing') then
    update board_games set status = 'abandoned', phase = null, seq = seq + 1, updated_at = now()
    where id = v_game.id returning * into v_game;
  end if;
  return public.board_json(v_game);
end $$;
revoke all on function public.board_leave(uuid) from public, anon;
grant execute on function public.board_leave(uuid) to authenticated;
