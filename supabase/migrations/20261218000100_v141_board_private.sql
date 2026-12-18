-- Atchapoly is private: only the accounts on board_players reach it, and only together.
--
--   * board_players is an allowlist of user ids, kept on the server; clients can neither read nor write it.
--   * board_allowed() is the one question the app asks before it shows the game's row: true only when the caller
--     is on the list and their partner, if they have one, is too.
--   * board_games refuses any write from anyone else. The rule sits on the table, so every function that opens,
--     joins, rolls, resolves or leaves a game has it, and so will the next one.
--   * Reading follows the same rule: board_state answers null and the row policy shows nothing.
-- Everyone else keeps the rest of the app as it is.

create table if not exists public.board_players (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.board_players enable row level security;
revoke all on public.board_players from anon, authenticated;

-- The couple the game was made for: the tester and the partner in their active couple.
insert into public.board_players (user_id)
select t.user_id from public.board_testers t
union
select other.user_id
from public.board_testers t
join public.couple_members mine on mine.user_id = t.user_id and mine.left_at is null
join public.couples c on c.id = mine.couple_id and c.status = 'active'
join public.couple_members other on other.couple_id = c.id and other.left_at is null
on conflict do nothing;

create or replace function public.board_allowed() returns boolean
language sql stable security definer set search_path = public as $$
  select auth.uid() is not null
     and exists (select 1 from board_players where user_id = auth.uid())
     and (public.partner_id() is null
          or exists (select 1 from board_players where user_id = public.partner_id()))
$$;
revoke all on function public.board_allowed() from public, anon;
grant execute on function public.board_allowed() to authenticated;

-- No signed-in user means the server's own work (a migration, a cleanup), never a client.
create or replace function public.board_guard() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.board_allowed() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return new;
end $$;
revoke all on function public.board_guard() from public, anon, authenticated;

drop trigger if exists board_games_guard on public.board_games;
create trigger board_games_guard before insert or update on public.board_games
  for each row execute function public.board_guard();

drop policy if exists board_games_read on public.board_games;
create policy board_games_read on public.board_games for select to authenticated
  using ((auth.uid() = user_a or auth.uid() = user_b) and public.board_allowed());

create or replace function public.board_state(p_test boolean default false) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_game board_games;
begin
  if not public.board_allowed() then
    return null;
  end if;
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
