-- Couple space ("Biz"): memories, media, important dates, timeline, insights.

create type public.memory_category as enum ('moment', 'trip', 'date', 'home', 'milestone', 'other');
create type public.date_kind as enum ('anniversary', 'birthday', 'custom');

create table public.memories (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  created_by uuid references auth.users (id) on delete set null,
  title text not null check (char_length(btrim(title)) between 1 and 80),
  body text check (body is null or char_length(body) <= 2000),
  happened_on date not null check (happened_on >= date '1940-01-01'),
  location_label text check (location_label is null or char_length(location_label) <= 80),
  category public.memory_category not null default 'moment',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index memories_couple_date on public.memories (couple_id, happened_on desc, created_at desc);
create trigger memories_touch before update on public.memories
  for each row execute function public.touch_updated_at();

create table public.memory_media (
  id uuid primary key default gen_random_uuid(),
  memory_id uuid not null references public.memories (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  -- <couple_id>/<memory_id>/<uuid>.jpg inside the private `couple-media` bucket
  storage_path text not null unique,
  width integer check (width between 1 and 10000),
  height integer check (height between 1 and 10000),
  position smallint not null default 0,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);

create index memory_media_memory on public.memory_media (memory_id, position);
create index memory_media_couple on public.memory_media (couple_id);

create table public.important_dates (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  created_by uuid references auth.users (id) on delete set null,
  title text not null check (char_length(btrim(title)) between 1 and 60),
  date date not null check (date >= date '1900-01-01'),
  kind public.date_kind not null default 'custom',
  recurring boolean not null default true,
  created_at timestamptz not null default now()
);

create index important_dates_couple on public.important_dates (couple_id);

-- Storage objects removed from rows are deleted from the bucket by the
-- `media-janitor` edge function (deleting storage.objects rows in SQL would
-- orphan the underlying files).
create table public.media_deletion_queue (
  storage_path text primary key,
  bucket text not null default 'couple-media',
  queued_at timestamptz not null default now()
);
alter table public.media_deletion_queue enable row level security;
revoke all on public.media_deletion_queue from anon, authenticated;

create or replace function public.queue_media_deletion() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into media_deletion_queue (storage_path) values (old.storage_path) on conflict do nothing;
  return old;
end $$;
create trigger memory_media_queue_delete after delete on public.memory_media
  for each row execute function public.queue_media_deletion();

create or replace function public.free_photo_limit() returns integer
language sql immutable as $$ select 50 $$;

-- Enforces membership, path ownership and the free-tier photo limit.
create or replace function public.check_memory_media() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_memory memories;
begin
  select * into v_memory from memories where id = new.memory_id;
  if v_memory.id is null or v_memory.couple_id <> new.couple_id then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  -- Exactly <couple_id>/<memory_id>/<safe file name>, the same shape the
  -- storage policy accepts. A prefix match would let `../`, extra segments or
  -- other extensions through, and the path is later signed for download and
  -- handed to the service-role media janitor for deletion.
  if new.storage_path !~ ('^' || new.couple_id::text || '/' || new.memory_id::text
                          || '/[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp|heic)$') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if (select count(*) from memory_media where memory_id = new.memory_id) >= 10 then
    raise exception 'too_many_photos' using errcode = 'P0001';
  end if;
  if not public.couple_is_premium(new.couple_id)
     and (select count(*) from memory_media where couple_id = new.couple_id) >= public.free_photo_limit() then
    raise exception 'free_limit_reached' using errcode = 'P0001';
  end if;
  return new;
end $$;
create trigger memory_media_check before insert on public.memory_media
  for each row execute function public.check_memory_media();

-- Forces ownership columns so clients cannot spoof them: created_by is the
-- inserting user and never changes; couple_id never changes for a client.
--
-- Deliberately SECURITY INVOKER: current_user is then the role of the
-- statement. A client's UPDATE runs as `authenticated` and keeps couple_id;
-- only server-side code (security definer functions owned by the migration
-- role, i.e. carry_over_solo_space) can move a row to another couple.
create or replace function public.stamp_couple_row() returns trigger
language plpgsql set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := auth.uid();
  else
    new.created_by := old.created_by;
    if current_user in ('authenticated', 'anon') then
      new.couple_id := old.couple_id;
    end if;
  end if;
  return new;
end $$;
create trigger memories_stamp before insert or update on public.memories
  for each row execute function public.stamp_couple_row();
create trigger memory_media_stamp before insert on public.memory_media
  for each row execute function public.stamp_couple_row();
create trigger important_dates_stamp before insert or update on public.important_dates
  for each row execute function public.stamp_couple_row();

alter table public.memories enable row level security;
alter table public.memory_media enable row level security;
alter table public.important_dates enable row level security;

create policy memories_rw on public.memories for all to authenticated
  using (public.is_couple_member(couple_id)) with check (public.is_couple_member(couple_id));
create policy memory_media_read on public.memory_media for select to authenticated
  using (public.is_couple_member(couple_id));
create policy memory_media_insert on public.memory_media for insert to authenticated
  with check (public.is_couple_member(couple_id));
create policy memory_media_delete on public.memory_media for delete to authenticated
  using (public.is_couple_member(couple_id));
create policy important_dates_rw on public.important_dates for all to authenticated
  using (public.is_couple_member(couple_id)) with check (public.is_couple_member(couple_id));

revoke all on public.memories, public.memory_media, public.important_dates from anon;
revoke update on public.memory_media from authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- Joining a partner (O-2): the solo space's memories, their photo rows and
-- important dates move into the shared space instead of being deleted with
-- it. Called by accept_invite only (service-only; replaces the placeholder
-- from the core migration).
--
-- Photo objects keep their storage path `<solo couple>/<memory>/<file>`.
-- Storage access for such a path is granted through its memory_media row
-- (can_access_media_path): only active members of the couple that row now
-- belongs to can read or delete it. The solo couple id is deleted right
-- after this runs and ids are never reused, so the old prefix grants nobody.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.carry_over_solo_space(p_from uuid, p_to uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if p_from is null or p_to is null or p_from = p_to
     or (select status from couples where id = p_from) is distinct from 'solo' then
    return;
  end if;
  update memories set couple_id = p_to where couple_id = p_from;
  update memory_media set couple_id = p_to where couple_id = p_from;
  update important_dates set couple_id = p_to where couple_id = p_from;
  -- The joiner may have entered the start date during onboarding, on their
  -- solo couple. Keep it unless the shared space already has one.
  update couples t set relationship_start = f.relationship_start
  from couples f
  where t.id = p_to and f.id = p_from and t.relationship_start is null and f.relationship_start is not null;
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Timeline: revealed answers, completed games, memories and dates in one
-- keyset-paginated stream ordered by (at desc, id asc). Milestones are
-- derived client-side from couple dates and counts.
--
-- Cursor: the last row's (at, id) as (p_before, p_before_id). Many rows can
-- share one `at` (every memory of a day sits at 12:00 UTC), so `at` alone
-- would skip or repeat rows across a page boundary. Without p_before_id,
-- p_before is a plain exclusive bound on `at` (date-positioned reads, older
-- clients).
-- ─────────────────────────────────────────────────────────────────────────────
drop function if exists public.timeline(timestamptz, integer);
create or replace function public.timeline(
  p_before timestamptz default null, p_before_id uuid default null, p_limit integer default 30
)
returns jsonb
language sql stable security definer set search_path = public as $$
  with c as (select public.my_couple_id() as id),
  entries as (
    select 'answer' as type, i.id, i.revealed_at as at,
      jsonb_build_object('prompt', i.prompt, 'pack_id', i.pack_id, 'tone', i.tone, 'format', i.format,
        'day', a.day, 'activity_id', a.id) as data
    from activity_items i join activities a on a.id = i.activity_id, c
    where i.couple_id = c.id and a.kind = 'daily' and i.revealed_at is not null
    union all
    select 'game', a.id, a.completed_at,
      jsonb_build_object('game_type_id', a.game_type_id, 'pack_id', a.pack_id,
        'total', (select count(*) from activity_items i where i.activity_id = a.id))
    from activities a, c
    where a.couple_id = c.id and a.kind = 'game' and a.completed_at is not null
    union all
    select 'memory', m.id, (m.happened_on::timestamp + time '12:00') at time zone 'UTC',
      jsonb_build_object('title', m.title, 'body', left(m.body, 160), 'happened_on', m.happened_on,
        'location_label', m.location_label, 'category', m.category, 'created_by_me', m.created_by = auth.uid(),
        'cover_path', (select mm.storage_path from memory_media mm where mm.memory_id = m.id order by mm.position limit 1),
        'photo_count', (select count(*) from memory_media mm where mm.memory_id = m.id))
    from memories m, c
    where m.couple_id = c.id
  )
  select coalesce(jsonb_agg(jsonb_build_object('type', type, 'id', id, 'at', at, 'data', data) order by at desc, id), '[]'::jsonb)
  from (
    select * from entries
    where p_before is null
       or at < p_before
       or (p_before_id is not null and at = p_before and id > p_before_id)
    order by at desc, id
    limit least(greatest(p_limit, 1), 100)
  ) page
$$;

-- Descriptive monthly insights. Every number is a plain count of things the
-- couple did; nothing here estimates relationship quality.
create or replace function public.insights(p_month date default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_start date;
  v_end date;
begin
  if v_couple is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_start := date_trunc('month', coalesce(p_month, public.couple_day(v_couple)))::date;
  v_end := (v_start + interval '1 month')::date;
  return jsonb_build_object(
    'month', v_start,
    'answered_together', (
      select count(*) from activity_items i
      where i.couple_id = v_couple and i.revealed_at >= v_start and i.revealed_at < v_end),
    'daily_answered_together', (
      select count(*) from activity_items i join activities a on a.id = i.activity_id
      where i.couple_id = v_couple and a.kind = 'daily' and i.revealed_at >= v_start and i.revealed_at < v_end),
    'games_completed', (
      select count(*) from activities a
      where a.couple_id = v_couple and a.kind = 'game' and a.completed_at >= v_start and a.completed_at < v_end),
    'memories_added', (
      select count(*) from memories m where m.couple_id = v_couple and m.created_at >= v_start and m.created_at < v_end),
    'top_pack', (
      select i.pack_id from activity_items i
      where i.couple_id = v_couple and i.revealed_at >= v_start and i.revealed_at < v_end and i.pack_id is not null
      group by i.pack_id order by count(*) desc, i.pack_id limit 1),
    'same_choice', (
      select jsonb_build_object('same', count(*) filter (where (o ->> 'same')::boolean), 'total', count(*))
      from activity_items i, lateral public.item_outcome(i.id) o
      where i.couple_id = v_couple and i.revealed_at >= v_start and i.revealed_at < v_end
        and i.format <> 'text' and i.mode = 'match'),
    'predictions', (
      select jsonb_build_object(
        'hits', count(*) filter (where o ->> 'my_prediction' = 'hit') + count(*) filter (where o ->> 'partner_prediction' = 'hit'),
        'close', count(*) filter (where o ->> 'my_prediction' = 'close') + count(*) filter (where o ->> 'partner_prediction' = 'close'),
        'surprises', count(*) filter (where o ->> 'my_prediction' = 'miss') + count(*) filter (where o ->> 'partner_prediction' = 'miss'))
      from activity_items i, lateral public.item_outcome(i.id) o
      where i.couple_id = v_couple and i.revealed_at >= v_start and i.revealed_at < v_end and i.allow_prediction),
    'totals', jsonb_build_object(
      'answered_together', (select count(*) from activity_items i where i.couple_id = v_couple and i.revealed_at is not null),
      'games_completed', (select count(*) from activities a where a.couple_id = v_couple and a.kind = 'game' and a.completed_at is not null),
      'memories', (select count(*) from memories m where m.couple_id = v_couple),
      'photos', (select count(*) from memory_media mm where mm.couple_id = v_couple)
    )
  );
end $$;

revoke execute on function public.queue_media_deletion() from public, anon, authenticated;
revoke execute on function public.check_memory_media() from public, anon, authenticated;
revoke execute on function public.stamp_couple_row() from public, anon, authenticated;
revoke execute on function public.carry_over_solo_space(uuid, uuid) from public, anon, authenticated;
revoke execute on all functions in schema public from anon;
