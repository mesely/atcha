-- Ateş Yolu, redesign 2: a square that asks something offers two options, each one line; the player picks
-- one (pick0 / pick1), may ask once for two new ones (redraw), or passes (skip). Sürpriz kart is gone: a dare
-- square's second option is an Ateş card. The picture deck (p001…) is in 20261111000400.

-- Two options for a square: two different cards of a deck; a Cesaret card's dare or its no-drink version;
-- a dare square's own dare or an Ateş card. The player picks one.
create or replace function public.board_options(inout p_game board_games, p_deck text, p_square integer,
                                                p_square_alev integer)
language plpgsql volatile security definer set search_path = public as $$
declare
  v_a text;
  v_b text;
  v_opts jsonb;
begin
  if p_deck = 'task' then
    select d.p_decks, d.p_card into p_game.decks, v_b from public.board_draw(p_game.decks, 'ates') d;
    v_opts := jsonb_build_array(
      jsonb_build_object('square', p_square, 'alev', coalesce(p_square_alev, 1)),
      jsonb_build_object('card', v_b, 'deck', 'ates', 'alev', (select alev from board_cards where id = v_b)));
  elsif p_deck = 'cesaret' then
    select d.p_decks, d.p_card into p_game.decks, v_a from public.board_draw(p_game.decks, 'cesaret') d;
    v_opts := jsonb_build_array(
      jsonb_build_object('card', v_a, 'variant', 'dare', 'alev', (select alev from board_cards where id = v_a)),
      jsonb_build_object('card', v_a, 'variant', 'alt', 'alev', (select alev from board_cards where id = v_a)));
  else
    select d.p_decks, d.p_card into p_game.decks, v_a from public.board_draw(p_game.decks, p_deck) d;
    select d.p_decks, d.p_card into p_game.decks, v_b from public.board_draw(p_game.decks, p_deck) d;
    if v_b = v_a then
      select d.p_decks, d.p_card into p_game.decks, v_b from public.board_draw(p_game.decks, p_deck) d;
    end if;
    v_opts := jsonb_build_array(
      jsonb_build_object('card', v_a, 'alev', (select alev from board_cards where id = v_a)),
      jsonb_build_object('card', v_b, 'alev', (select alev from board_cards where id = v_b)));
  end if;
  p_game.event := jsonb_build_object('kind', 'choice', 'square', p_square, 'deck', p_deck, 'options', v_opts);
end $$;
revoke all on function public.board_options(board_games, text, integer, integer) from public, anon, authenticated;

-- The event of the square a seat lands on — a choice of two (cards drawn here). Moves (back/forward, swap, Kafes) are applied.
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
      p_game := public.board_options(p_game, v_sq.deck, p_to, null);
    when 'task' then
      p_game := public.board_options(p_game, 'task', p_to, v_sq.alev);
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
    -- two new options for the same square, once
    if v_kind <> 'choice' or coalesce((v_game.event ->> 'redrawn')::boolean, false) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    v_game := public.board_options(v_game, v_game.event ->> 'deck', (v_game.event ->> 'square')::int,
                                   (select alev from board_squares where idx = (v_game.event ->> 'square')::int));
    v_game.event := v_game.event || jsonb_build_object('redrawn', true, 'seat', v_seat);
    update board_games set decks = v_game.decks, event = v_game.event,
      last_req = last_req || jsonb_build_object(v_seat, p_request::text), seq = seq + 1, updated_at = now()
    where id = v_game.id returning * into v_game;
    return public.board_json(v_game);
  end if;
  if v_kind = 'choice' then
    -- pick0 / pick1: one of the two, done; sip: a Cesaret drunk instead; skip: always free
    if p_action in ('pick0', 'pick1') then
      v_gain := coalesce((v_game.event -> 'options' -> (case when p_action = 'pick1' then 1 else 0 end) ->> 'alev')::int, 1);
    elsif p_action = 'sip' and v_game.event ->> 'deck' = 'cesaret' then
      v_gain := 1;
    elsif p_action = 'skip' then
      v_gain := 0;
    else
      raise exception 'invalid_request' using errcode = '22023';
    end if;
  elsif v_kind in ('task', 'card') then
    -- an event of a game started before this version
    if p_action not in ('done', 'skip', 'alt', 'sip') then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    v_gain := case p_action when 'skip' then 0 when 'sip' then 1
                            else coalesce((v_game.event ->> 'alev')::int, 1) end;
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
