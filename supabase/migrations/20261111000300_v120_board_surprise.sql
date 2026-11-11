-- Ateş Yolu, redesign: the dare squares offer a choice — the square's own dare, or a surprise Ateş card
-- (once). The only server change of the redesign; everything else is the same function.

-- The turn owner closes the square's event: done / alt (no-drink alternative) / sip / skip (always free, no
-- points) / redraw (another card of the same deck, once) / surprise (a dare square traded for a face-down Ateş
-- card, once) / ok (nothing to do). Then the next turn, an extra roll (a double, "Tekrar at") or the end.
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
  if p_action = 'surprise' then
    -- "Sürpriz kart": a dare square traded, once, for a face-down Ateş card
    if v_kind <> 'task' then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    select d.p_decks, d.p_card into v_game.decks, v_card from public.board_draw(v_game.decks, 'ates') d;
    v_game.event := jsonb_build_object('kind', 'card', 'square', v_game.event -> 'square', 'deck', 'ates',
      'card', v_card, 'alev', (select alev from board_cards where id = v_card), 'seat', v_seat,
      'surprise', true, 'redrawn', true);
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
