-- ATCHA core: profiles, couples, membership, invites.
--
-- Security model (see docs/security.md):
--   * The couple is the security boundary. Every couple-owned row carries
--     couple_id and is readable only by *active* members of that couple
--     (couple_members.left_at is null).
--   * Leaving a couple sets left_at, which removes access to everything in it
--     immediately. A later couple always has a new id, so nothing can leak
--     across couples.
--   * Clients never write membership, couples or invites directly; all
--     state transitions go through security definer RPCs that validate input.

create extension if not exists pgcrypto with schema extensions;

-- ─────────────────────────────────────────────────────────────────────────────
-- Profiles
-- ─────────────────────────────────────────────────────────────────────────────
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 40),
  -- Client-writable, so it must name the owner's own object in the `avatars`
  -- bucket (same shape the storage policy accepts): it is signed for the
  -- partner and queued for service-role deletion when the account is deleted.
  avatar_path text check (avatar_path is null or avatar_path ~ ('^' || id::text || '/[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp)$')),
  locale text not null default 'tr' check (locale in ('tr', 'en')),
  -- Tone opt-ins. Sensitive registers stay hidden until *both* partners opt in.
  allow_flirty boolean not null default false,
  onboarded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

create trigger profiles_touch before update on public.profiles
  for each row execute function public.touch_updated_at();

-- A profile row is created for every new auth user.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(left(new.raw_user_meta_data ->> 'display_name', 40), ''))
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ─────────────────────────────────────────────────────────────────────────────
-- Couples & membership
-- ─────────────────────────────────────────────────────────────────────────────
create type public.couple_status as enum ('solo', 'active', 'ended');

create table public.couples (
  id uuid primary key default gen_random_uuid(),
  status public.couple_status not null default 'solo',
  relationship_start date check (relationship_start is null or relationship_start >= date '1940-01-01'),
  long_distance boolean not null default false,
  timezone text not null default 'Europe/Istanbul' check (char_length(timezone) <= 64),
  connected_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger couples_touch before update on public.couples
  for each row execute function public.touch_updated_at();

-- Members may edit `timezone` directly. An unknown zone would make
-- `now() at time zone …` throw for this couple (get_today) and abort the
-- hourly notification job for EVERY couple, so only IANA names are accepted.
create or replace function public.is_valid_timezone(p_tz text) returns boolean
language sql stable set search_path = pg_catalog as $$
  select p_tz is not null and exists (select 1 from pg_timezone_names where name = p_tz)
$$;

create or replace function public.check_couple_timezone() returns trigger
language plpgsql set search_path = public as $$
begin
  if not public.is_valid_timezone(new.timezone) then
    raise exception 'invalid_timezone' using errcode = '22023';
  end if;
  return new;
end $$;

create trigger couples_timezone_check before insert or update of timezone on public.couples
  for each row execute function public.check_couple_timezone();

-- The couple's own calendar day. Falls back to Europe/Istanbul for a zone
-- that is not valid (yet): BEFORE triggers run in name order, so this can be
-- evaluated before couples_timezone_check rejects the row.
create or replace function public.local_day(p_tz text) returns date
language sql stable set search_path = pg_catalog, public as $$
  select (now() at time zone case when public.is_valid_timezone(p_tz) then p_tz else 'Europe/Istanbul' end)::date
$$;

-- `relationship_start` is member-writable (column grant below), so the rule
-- complete_onboarding applies is enforced here for every write path: not
-- before 1940 and not after tomorrow in the couple's timezone (one day of
-- slack for clients whose clock or zone is ahead).
create or replace function public.check_relationship_start() returns trigger
language plpgsql set search_path = public as $$
begin
  if new.relationship_start is not null
     and (tg_op = 'INSERT' or new.relationship_start is distinct from old.relationship_start)
     and (new.relationship_start < date '1940-01-01'
          or new.relationship_start > public.local_day(new.timezone) + 1) then
    raise exception 'invalid_date' using errcode = '22023';
  end if;
  return new;
end $$;

create trigger couples_relationship_start_check before insert or update of relationship_start on public.couples
  for each row execute function public.check_relationship_start();

create table public.couple_members (
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  primary key (couple_id, user_id)
);

-- A user belongs to at most one couple at a time.
create unique index couple_members_one_active_per_user
  on public.couple_members (user_id) where left_at is null;
create index couple_members_couple_active on public.couple_members (couple_id) where left_at is null;

-- ── Helper functions (security definer so they can be used inside policies
--    without recursive RLS evaluation). They only ever answer questions about
--    the *calling* user.
create or replace function public.my_couple_id() returns uuid
language sql stable security definer set search_path = public as $$
  select couple_id from public.couple_members
  where user_id = auth.uid() and left_at is null
$$;

create or replace function public.is_couple_member(p_couple_id uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.couple_members
    where couple_id = p_couple_id and user_id = auth.uid() and left_at is null
  )
$$;

create or replace function public.partner_id() returns uuid
language sql stable security definer set search_path = public as $$
  select m.user_id from public.couple_members m
  where m.couple_id = public.my_couple_id() and m.user_id <> auth.uid() and m.left_at is null
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Invites
-- ─────────────────────────────────────────────────────────────────────────────
create type public.invite_status as enum ('pending', 'accepted', 'cancelled', 'expired', 'superseded');

create table public.invites (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  created_by uuid not null references auth.users (id) on delete cascade,
  code text not null unique check (code ~ '^[A-HJ-NP-Z2-9]{8}$'),
  status public.invite_status not null default 'pending',
  expires_at timestamptz not null default now() + interval '7 days',
  accepted_by uuid references auth.users (id) on delete set null,
  accepted_at timestamptz,
  created_at timestamptz not null default now()
);

create unique index invites_one_pending_per_couple on public.invites (couple_id) where status = 'pending';

-- Brute-force protection for invite codes.
create table public.invite_attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  succeeded boolean not null,
  created_at timestamptz not null default now()
);
create index invite_attempts_user_time on public.invite_attempts (user_id, created_at desc);

-- ─────────────────────────────────────────────────────────────────────────────
-- RLS
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.profiles enable row level security;
alter table public.couples enable row level security;
alter table public.couple_members enable row level security;
alter table public.invites enable row level security;
alter table public.invite_attempts enable row level security;

-- Profiles: yourself and your current partner only.
create policy profiles_select on public.profiles for select to authenticated
  using (id = auth.uid() or id = public.partner_id());
create policy profiles_update on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

-- Couples: members can read; members may edit the shared settings columns only.
create policy couples_select on public.couples for select to authenticated
  using (public.is_couple_member(id));
create policy couples_update on public.couples for update to authenticated
  using (public.is_couple_member(id)) with check (public.is_couple_member(id));

revoke insert, update, delete on public.couples from anon, authenticated;
grant update (relationship_start, long_distance, timezone) on public.couples to authenticated;

create policy couple_members_select on public.couple_members for select to authenticated
  using (public.is_couple_member(couple_id));
revoke insert, update, delete on public.couple_members from anon, authenticated;

-- Invites: the creator can see their own invites. Everything else is RPC.
create policy invites_select on public.invites for select to authenticated
  using (created_by = auth.uid());
revoke insert, update, delete on public.invites from anon, authenticated;

revoke all on public.invite_attempts from anon, authenticated;

revoke all on public.profiles from anon;
revoke insert, delete on public.profiles from authenticated;
revoke update on public.profiles from authenticated;
grant update (display_name, avatar_path, locale, allow_flirty) on public.profiles to authenticated;

revoke all on public.couples from anon;
revoke all on public.couple_members from anon;
revoke all on public.invites from anon;

-- ─────────────────────────────────────────────────────────────────────────────
-- RPCs: couple lifecycle
-- ─────────────────────────────────────────────────────────────────────────────

-- Every signed-in user owns exactly one couple space, even before a partner
-- joins ("solo"). That lets the first answer be stored immediately.
create or replace function public.ensure_couple(p_timezone text default null) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select couple_id into v_couple from couple_members where user_id = v_uid and left_at is null;
  if v_couple is not null then
    return v_couple;
  end if;
  -- First launch often fires several requests at once; serialize them per
  -- user so they share one solo couple instead of failing on the unique index.
  perform pg_advisory_xact_lock(hashtextextended('ensure_couple:' || v_uid::text, 0));
  select couple_id into v_couple from couple_members where user_id = v_uid and left_at is null;
  if v_couple is not null then
    return v_couple;
  end if;
  insert into couples (status, timezone)
  values ('solo', case when public.is_valid_timezone(p_timezone) then p_timezone else 'Europe/Istanbul' end)
  returning id into v_couple;
  insert into couple_members (couple_id, user_id) values (v_couple, v_uid);
  return v_couple;
end $$;

-- Unambiguous alphabet: no 0/O, 1/I.
create or replace function public.generate_invite_code() returns text
language plpgsql volatile set search_path = public, extensions as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  bytes bytea := extensions.gen_random_bytes(8);
  result text := '';
begin
  for i in 0..7 loop
    result := result || substr(alphabet, (get_byte(bytes, i) % 32) + 1, 1);
  end loop;
  return result;
end $$;

-- Creates (or re-issues) the single pending invite for the caller's couple.
create or replace function public.create_invite() returns table (code text, expires_at timestamptz)
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid;
  v_code text;
begin
  v_couple := public.ensure_couple(null);
  if (select status from couples where id = v_couple) <> 'solo' then
    raise exception 'already_connected' using errcode = 'P0001';
  end if;
  update invites set status = 'superseded'
    where couple_id = v_couple and status = 'pending';
  loop
    v_code := public.generate_invite_code();
    begin
      insert into invites (couple_id, created_by, code) values (v_couple, v_uid, v_code);
      exit;
    exception when unique_violation then
      -- extremely unlikely collision: try another code
    end;
  end loop;
  return query select i.code, i.expires_at from invites i where i.code = v_code;
end $$;

create or replace function public.cancel_invite() returns void
language plpgsql security definer set search_path = public as $$
begin
  update invites set status = 'cancelled'
  where created_by = auth.uid() and status = 'pending';
end $$;

-- Accepts lower case, spaces and dashes ("k7qm-2xab"), nothing else. There
-- is no look-alike mapping: 0/O and 1/I are all outside the alphabet, so no
-- mapping could turn a typo into the intended code. The app validates the
-- alphabet and length before calling, so typos never reach the server.
create or replace function public.normalize_invite_code(p_code text) returns text
language sql immutable as $$
  select upper(regexp_replace(coalesce(p_code, ''), '[\s\-]', '', 'g'))
$$;

create or replace function public.is_well_formed_invite_code(p_code text) returns boolean
language sql immutable as $$
  select coalesce(p_code ~ '^[A-HJ-NP-Z2-9]{8}$', false)
$$;

create or replace function public.check_invite_rate_limit() returns void
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from invite_attempts
      where user_id = auth.uid() and not succeeded and created_at > now() - interval '1 hour') >= 10 then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;
end $$;

-- Failure exit for preview_invite / accept_invite.
--
-- A raised exception rolls back the whole request, including the
-- invite_attempts row that the rate limit counts, which would make brute
-- forcing free. Instead the failure is *returned*: PostgREST sends this body
-- with HTTP 400 (byte-identical to a raised `P0001` error, so clients see the
-- same PostgrestException message) but COMMITS the transaction, so the failed
-- attempt and any invite status change persist.
create or replace function public.invite_failure(p_code text, p_count_attempt boolean) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if p_count_attempt then
    insert into invite_attempts (user_id, succeeded) values (auth.uid(), false);
  end if;
  perform set_config('response.status', '400', true);
  return jsonb_build_object('code', 'P0001', 'message', p_code, 'details', null, 'hint', null);
end $$;

-- Lets the joining partner confirm whose invite this is before accepting.
-- Returns only the inviter's display name: [{inviter_name, expires_at}].
-- Failed lookups count toward the rate limit so codes cannot be enumerated.
create or replace function public.preview_invite(p_code text)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_inv invites;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  perform public.check_invite_rate_limit();
  -- Malformed input can never match, so it skips the lookup, but it still
  -- counts: the server cannot tell a typo from a probe, and the app never
  -- sends one (it validates the alphabet first).
  if not public.is_well_formed_invite_code(public.normalize_invite_code(p_code)) then
    return public.invite_failure('invite_invalid', true);
  end if;
  select * into v_inv from invites where code = public.normalize_invite_code(p_code);
  if v_inv.id is null or v_inv.status <> 'pending' or v_inv.expires_at <= now() then
    return public.invite_failure('invite_invalid', true);
  end if;
  if v_inv.created_by = auth.uid() then
    raise exception 'invite_own' using errcode = 'P0001';
  end if;
  return (select jsonb_build_array(jsonb_build_object('inviter_name', p.display_name, 'expires_at', v_inv.expires_at))
          from profiles p where p.id = v_inv.created_by);
end $$;

-- Joins the inviter's couple. Handles: invalid/expired/cancelled codes, own
-- invite, already-connected users on either side, concurrent acceptance,
-- restoring a recently ended couple of the same two people, and carrying
-- solo content into the shared space (O-2, lead decision):
--   * memories (with their photo rows) and important dates of every solo
--     space that closes are moved into the shared space; they are the
--     owner's own content (carry_over_solo_space);
--   * today's solo answer moves to the same question in the shared space
--     (carry_over_solo_answers);
--   * older unrevealed solo answers were never shared and are discarded with
--     the solo space.
--
-- Returns [{couple_id, restored}]; failures are returned via invite_failure()
-- (see above) so failed attempts are recorded.
create or replace function public.accept_invite(p_code text)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_inv invites;
  v_target uuid;
  v_inviter uuid;
  v_my_couple uuid;
  v_my_status couple_status;
  v_previous uuid;
  v_restored boolean := false;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  perform public.check_invite_rate_limit();
  if not public.is_well_formed_invite_code(public.normalize_invite_code(p_code)) then
    return public.invite_failure('invite_invalid', true);
  end if;
  -- One join per user at a time (same key as ensure_couple). Two invites
  -- accepted at once lock different target couples; without this the loser
  -- failed on the active-membership unique index with a raw 23505.
  perform pg_advisory_xact_lock(hashtextextended('ensure_couple:' || v_uid::text, 0));

  select * into v_inv from invites where code = public.normalize_invite_code(p_code) for update;
  if v_inv.id is null then
    return public.invite_failure('invite_invalid', true);
  end if;
  if v_inv.status = 'pending' and v_inv.expires_at <= now() then
    update invites set status = 'expired' where id = v_inv.id;
    return public.invite_failure('invite_expired', true);
  end if;
  if v_inv.status <> 'pending' then
    return public.invite_failure('invite_invalid', true);
  end if;
  if v_inv.created_by = v_uid then
    raise exception 'invite_own' using errcode = 'P0001';
  end if;

  v_target := v_inv.couple_id;
  v_inviter := v_inv.created_by;

  -- Lock the target couple to serialize concurrent joins.
  perform 1 from couples where id = v_target for update;
  if (select status from couples where id = v_target) <> 'solo'
     or (select count(*) from couple_members m where m.couple_id = v_target and m.left_at is null) <> 1
     or not exists (select 1 from couple_members m where m.couple_id = v_target and m.user_id = v_inviter and m.left_at is null) then
    update invites set status = 'expired' where id = v_inv.id;
    return public.invite_failure('invite_unavailable', false);
  end if;

  select m.couple_id, c.status into v_my_couple, v_my_status
  from couple_members m join couples c on c.id = m.couple_id
  where m.user_id = v_uid and m.left_at is null;
  if v_my_status = 'active' then
    raise exception 'already_connected' using errcode = 'P0001';
  end if;

  -- Same two people re-linking within the 30-day retention window get their
  -- previous space back instead of a new one.
  select c.id into v_previous
  from couples c
  where c.status = 'ended' and c.ended_at > now() - interval '30 days'
    and exists (select 1 from couple_members a where a.couple_id = c.id and a.user_id = v_uid)
    and exists (select 1 from couple_members b where b.couple_id = c.id and b.user_id = v_inviter)
    and (select count(*) from couple_members x where x.couple_id = c.id) = 2
  order by c.ended_at desc
  limit 1;

  if v_previous is not null then
    -- Close both solo spaces (carrying their content over) and reopen the
    -- shared one.
    if v_my_couple is not null then
      perform public.carry_over_solo_answers(v_my_couple, v_previous, v_uid);
      perform public.carry_over_solo_space(v_my_couple, v_previous);
    end if;
    perform public.carry_over_solo_answers(v_target, v_previous, v_inviter);
    perform public.carry_over_solo_space(v_target, v_previous);
    update couple_members set left_at = now()
      where user_id in (v_uid, v_inviter) and left_at is null;
    delete from couples where id in (v_target, v_my_couple) and status = 'solo';
    update couple_members set left_at = null where couple_members.couple_id = v_previous;
    update couples set status = 'active', ended_at = null, connected_at = coalesce(connected_at, now())
      where id = v_previous;
    v_target := v_previous;
    v_restored := true;
  else
    if v_my_couple is not null then
      perform public.carry_over_solo_answers(v_my_couple, v_target, v_uid);
      perform public.carry_over_solo_space(v_my_couple, v_target);
      update couple_members set left_at = now() where couple_members.couple_id = v_my_couple and user_id = v_uid;
      delete from couples where id = v_my_couple and status = 'solo';
    end if;
    insert into couple_members (couple_id, user_id) values (v_target, v_uid);
    update couples set status = 'active', connected_at = now() where id = v_target;
  end if;

  update invites set status = 'accepted', accepted_by = v_uid, accepted_at = now() where id = v_inv.id;
  update invites set status = 'superseded'
    where invites.couple_id in (v_my_couple, v_target) and status = 'pending';
  insert into invite_attempts (user_id, succeeded) values (v_uid, true);

  return jsonb_build_array(jsonb_build_object('couple_id', v_target, 'restored', v_restored));
end $$;

-- Placeholders replaced in later migrations (they need tables defined there).
create or replace function public.notify_partner(p_kind text, p_item uuid) returns void
language plpgsql security definer set search_path = public as $$ begin end $$;

create or replace function public.carry_over_solo_answers(p_from uuid, p_to uuid, p_user uuid) returns void
language plpgsql security definer set search_path = public as $$ begin end $$;

create or replace function public.carry_over_solo_space(p_from uuid, p_to uuid) returns void
language plpgsql security definer set search_path = public as $$ begin end $$;

-- Ends the couple for both members. The shared space becomes inaccessible to
-- both immediately; it is kept for 30 days only so the same two people can
-- restore it, then purged by purge_ended_couples().
create or replace function public.leave_couple() returns void
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
begin
  if v_couple is null then
    return;
  end if;
  perform 1 from couples where id = v_couple for update;
  perform public.notify_partner('partner_left', null);
  if (select status from couples where id = v_couple) = 'solo' then
    -- Nothing shared exists; just reset the solo space.
    delete from couples where id = v_couple;
  else
    update couple_members set left_at = now() where couple_id = v_couple and left_at is null;
    update couples set status = 'ended', ended_at = now() where id = v_couple;
    update invites set status = 'cancelled' where couple_id = v_couple and status = 'pending';
  end if;
end $$;

create or replace function public.purge_ended_couples() returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_count integer;
begin
  delete from couples where status = 'ended' and ended_at < now() - interval '30 days';
  get diagnostics v_count = row_count;
  delete from invite_attempts where created_at < now() - interval '7 days';
  return v_count;
end $$;

revoke execute on function public.purge_ended_couples() from public, anon, authenticated;
revoke execute on function public.carry_over_solo_answers(uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.carry_over_solo_space(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.check_relationship_start() from public, anon, authenticated;
revoke execute on function public.check_invite_rate_limit() from public, anon, authenticated;
revoke execute on function public.invite_failure(text, boolean) from public, anon, authenticated;
revoke execute on function public.check_couple_timezone() from public, anon, authenticated;
revoke execute on function public.generate_invite_code() from public, anon, authenticated;
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on all functions in schema public from anon;
