-- Atcha HS 1.0.3 — one realtime signal per couple ("pulse").
--
-- The app had no Supabase Realtime at all: partner progress reached the other
-- phone only by polling a few open screens. Instead of subscribing to every
-- content table (answers, activities, purchases …, each with its own RLS and
-- payload exposure), the database bumps one tiny row per couple and topic
-- whenever something shared changes. The client keeps ONE channel on
-- `couple_pulse` filtered by its couple and refreshes what the topic names.
--
-- A row carries no content: the topic, a version counter, the id of the
-- thing that changed (an activity, a plan) and when. Members of the couple
-- may read their rows (Realtime applies this policy per subscriber); nobody
-- writes them directly.
--
-- Topics:
--   today     the daily question or a daily round changed (answer, reveal)
--   sessions  an Explore round, guide or custom question was started,
--             answered, revealed or completed (Keşfet "Birlikte devam edin",
--             guide/round screens)
--   plans     a saved date plan changed
--   access    the couple's Atcha+ access changed (purchase, preview)
--   memories  a memory was added (Anılar)

create table public.couple_pulse (
  couple_id uuid not null references public.couples (id) on delete cascade,
  topic text not null check (topic in ('today', 'sessions', 'plans', 'access', 'memories')),
  version bigint not null default 1,
  ref_id uuid,
  actor_id uuid,
  updated_at timestamptz not null default now(),
  primary key (couple_id, topic)
);

alter table public.couple_pulse enable row level security;
create policy couple_pulse_read on public.couple_pulse for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.couple_pulse from anon;
revoke insert, update, delete, truncate, trigger, references on public.couple_pulse from authenticated;

create or replace function public.bump_pulse(p_couple uuid, p_topic text, p_ref uuid default null) returns void
language sql security definer set search_path = public as $$
  insert into couple_pulse (couple_id, topic, ref_id, actor_id)
  select p_couple, p_topic, p_ref, auth.uid() where p_couple is not null
  on conflict (couple_id, topic) do update
    set version = couple_pulse.version + 1, ref_id = excluded.ref_id,
        actor_id = excluded.actor_id, updated_at = now()
$$;
revoke all on function public.bump_pulse(uuid, text, uuid) from public, anon, authenticated;

-- The topic an activity's changes belong to: Today's question and its two
-- daily rounds are "today"; everything optional is "sessions".
create or replace function public.activity_pulse_topic(p_activity uuid) returns text
language sql stable security definer set search_path = public as $$
  select case when a.kind = 'daily' or a.daily_pick_day is not null then 'today' else 'sessions' end
  from activities a where a.id = p_activity
$$;
revoke all on function public.activity_pulse_topic(uuid) from public, anon, authenticated;

create or replace function public.pulse_on_activity() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.bump_pulse(new.couple_id,
    case when new.kind = 'daily' or new.daily_pick_day is not null then 'today' else 'sessions' end,
    new.id);
  return new;
end $$;
create trigger activities_pulse after insert or update of completed_at on public.activities
  for each row execute function public.pulse_on_activity();

create or replace function public.pulse_on_answer() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_activity uuid;
begin
  select activity_id into v_activity from activity_items where id = new.item_id;
  perform public.bump_pulse(new.couple_id, public.activity_pulse_topic(v_activity), v_activity);
  return new;
end $$;
create trigger answers_pulse after insert or update of value on public.answers
  for each row execute function public.pulse_on_answer();

create or replace function public.pulse_on_reveal() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.revealed_at is not null and old.revealed_at is null then
    perform public.bump_pulse(new.couple_id, public.activity_pulse_topic(new.activity_id), new.activity_id);
  end if;
  return new;
end $$;
create trigger activity_items_pulse after update of revealed_at on public.activity_items
  for each row execute function public.pulse_on_reveal();

create or replace function public.pulse_on_memory() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.bump_pulse(new.couple_id, 'memories', new.id);
  return new;
end $$;
create trigger memories_pulse after insert on public.memories
  for each row execute function public.pulse_on_memory();

-- A purchase (or its renewal, expiry, refund) changes the access of the
-- buyer's current couple: the partner's app unlocks or locks without a
-- restart.
create or replace function public.pulse_on_purchase() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.bump_pulse(m.couple_id, 'access', null)
  from couple_members m where m.user_id = new.user_id and m.left_at is null;
  return new;
end $$;
create trigger purchases_pulse after insert or update on public.purchases
  for each row execute function public.pulse_on_purchase();

revoke all on function public.pulse_on_activity(), public.pulse_on_answer(), public.pulse_on_reveal(),
  public.pulse_on_memory(), public.pulse_on_purchase() from public, anon, authenticated;

-- Hosted Supabase has the `supabase_realtime` publication; the local test
-- stack does not run Realtime, so the table is only added where it exists.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.couple_pulse;
  end if;
end $$;
