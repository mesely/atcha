-- Account-level operations: onboarding profile, export, deletion, analytics.

-- One call for the onboarding "about us" step.
create or replace function public.complete_onboarding(
  p_display_name text, p_relationship_start date default null, p_long_distance boolean default null,
  p_timezone text default null
) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_name text := btrim(coalesce(p_display_name, ''));
  v_couple uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if char_length(v_name) < 1 or char_length(v_name) > 40 then
    raise exception 'invalid_name' using errcode = '22023';
  end if;
  update profiles set display_name = v_name, onboarded_at = coalesce(onboarded_at, now()) where id = auth.uid();
  v_couple := public.ensure_couple(p_timezone);
  -- Same rule as the couples_relationship_start_check trigger (which also
  -- guards direct column writes): 1940-01-01 … tomorrow in the couple's zone.
  if p_relationship_start is not null
     and (p_relationship_start > public.local_day((select timezone from couples where id = v_couple)) + 1
          or p_relationship_start < date '1940-01-01') then
    raise exception 'invalid_date' using errcode = '22023';
  end if;
  update couples set
    relationship_start = coalesce(p_relationship_start, relationship_start),
    long_distance = coalesce(p_long_distance, long_distance)
  where id = v_couple;
end $$;

-- Session bootstrap for the app router: who am I, am I onboarded, couple state.
create or replace function public.get_session_state() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'user_id', auth.uid(),
    'display_name', p.display_name,
    'onboarded', p.onboarded_at is not null,
    'locale', p.locale,
    'allow_flirty', p.allow_flirty,
    'couple', (
      select jsonb_build_object('id', c.id, 'status', c.status, 'relationship_start', c.relationship_start,
        'connected_at', c.connected_at, 'long_distance', c.long_distance, 'timezone', c.timezone,
        'flirty_enabled', public.couple_allows_flirty(c.id))
      from couples c where c.id = public.my_couple_id()
    ),
    'partner', (
      select jsonb_build_object('id', pp.id, 'display_name', pp.display_name, 'avatar_path', pp.avatar_path,
        'allow_flirty', pp.allow_flirty)
      from profiles pp where pp.id = public.partner_id()
    ),
    'pending_invite', (
      select jsonb_build_object('code', i.code, 'expires_at', i.expires_at)
      from invites i where i.created_by = auth.uid() and i.status = 'pending' and i.expires_at > now()
      order by i.created_at desc limit 1
    )
  )
  from profiles p where p.id = auth.uid()
$$;

-- Portable copy of everything the caller can see in their couple space.
create or replace function public.export_my_data() returns jsonb
language sql stable security definer set search_path = public as $$
  with c as (select public.my_couple_id() as id)
  select jsonb_build_object(
    'exported_at', now(),
    'profile', (select to_jsonb(p) - 'id' from profiles p where p.id = auth.uid()),
    'couple', (select jsonb_build_object('relationship_start', x.relationship_start, 'connected_at', x.connected_at)
               from couples x, c where x.id = c.id),
    'answers', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'date', coalesce(a.day::text, i.created_at::date::text),
        'prompt', i.prompt -> 'tr',
        'mine', (select x.value from answers x where x.item_id = i.id and x.user_id = auth.uid()),
        'my_prediction', (select x.prediction from answers x where x.item_id = i.id and x.user_id = auth.uid()),
        'partner', case when i.revealed_at is not null then
          (select x.value from answers x where x.item_id = i.id and x.user_id <> auth.uid()) end
      ) order by i.created_at), '[]'::jsonb)
      from activity_items i join activities a on a.id = i.activity_id, c
      where i.couple_id = c.id
        and (i.revealed_at is not null or exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid()))
    ),
    'memories', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'title', m.title, 'body', m.body, 'happened_on', m.happened_on, 'location', m.location_label,
        'category', m.category,
        'photos', (select coalesce(jsonb_agg(mm.storage_path order by mm.position), '[]'::jsonb)
                   from memory_media mm where mm.memory_id = m.id)
      ) order by m.happened_on), '[]'::jsonb)
      from memories m, c where m.couple_id = c.id
    ),
    'important_dates', (
      select coalesce(jsonb_agg(jsonb_build_object('title', d.title, 'date', d.date, 'kind', d.kind)), '[]'::jsonb)
      from important_dates d, c where d.couple_id = c.id
    )
  )
$$;

-- Deletes the caller's account and personal data.
--   * A shared couple space can never be restored once a member is gone, so
--     it is purged immediately (photos are queued for bucket deletion).
--   * Recently ended couples the caller belonged to are purged too.
--   * The partner is notified that the space was closed.
create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = public, auth as $$
declare
  v_uid uuid := auth.uid();
  v_avatar text;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  perform public.notify_partner('partner_left', null);
  select avatar_path into v_avatar from profiles where id = v_uid;
  if v_avatar is not null then
    insert into media_deletion_queue (storage_path, bucket) values (v_avatar, 'avatars') on conflict do nothing;
  end if;
  delete from couples c where exists (
    select 1 from couple_members m where m.couple_id = c.id and m.user_id = v_uid
  );
  delete from auth.users where id = v_uid;
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- First-party, privacy-conscious analytics.
-- Event names are a closed set; properties are a small whitelist of
-- non-content keys. Raw answers, memory text and photos can never be sent.
-- ─────────────────────────────────────────────────────────────────────────────
create table public.analytics_events (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users (id) on delete cascade,
  couple_id uuid references public.couples (id) on delete set null,
  name text not null check (name in (
    'onboarding_started', 'onboarding_completed', 'partner_invite_created', 'partner_invite_shared',
    'partner_connected', 'daily_activity_opened', 'activity_answered', 'reveal_completed', 'reaction_added',
    'game_started', 'game_completed', 'memory_created', 'premium_viewed', 'purchase_started',
    'purchase_completed', 'purchase_cancelled', 'purchase_restored', 'notification_opened', 'date_idea_saved')),
  props jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index analytics_events_name_time on public.analytics_events (name, created_at);
create index analytics_events_user_time on public.analytics_events (user_id, created_at desc);
alter table public.analytics_events enable row level security;
revoke all on public.analytics_events from anon, authenticated;

create or replace function public.track(p_name text, p_props jsonb default '{}'::jsonb) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_clean jsonb := '{}'::jsonb;
  v_key text;
  v_val jsonb;
begin
  if auth.uid() is null then
    return;
  end if;
  -- Per-user cap (O-5): at most 300 events per rolling hour. The app sends a
  -- handful per session, so anything beyond is a bug or abuse and is dropped
  -- silently (tracking must never fail the user's action).
  if (select count(*) from (
        select 1 from analytics_events
        where user_id = auth.uid() and created_at > now() - interval '1 hour'
        limit 300) recent) >= 300 then
    return;
  end if;
  for v_key, v_val in select * from jsonb_each(coalesce(p_props, '{}'::jsonb)) loop
    if v_key in ('game_type', 'pack_id', 'source', 'platform', 'step', 'format', 'product_id', 'count')
       and jsonb_typeof(v_val) in ('string', 'number', 'boolean')
       and char_length(v_val::text) <= 64 then
      v_clean := v_clean || jsonb_build_object(v_key, v_val);
    end if;
  end loop;
  insert into analytics_events (user_id, couple_id, name, props)
  values (auth.uid(), public.my_couple_id(), p_name, v_clean);
exception when check_violation then
  -- Unknown event names are dropped rather than failing the user's action.
  return;
end $$;

-- Product health metrics (service role / dashboard only). Meaningful couple
-- activity, not screen time.
create or replace view public.metrics_daily_mutual with (security_invoker = true) as
  select i.revealed_at::date as day, count(distinct i.couple_id) as couples_with_mutual_answer,
    count(*) as items_revealed
  from public.activity_items i where i.revealed_at is not null
  group by 1;
revoke all on public.metrics_daily_mutual from anon, authenticated;

revoke execute on function public.delete_my_account() from public, anon;

-- ─────────────────────────────────────────────────────────────────────────────
-- Privilege hardening for everything defined so far. Later migrations must
-- keep revoking from `public, anon` for each new function (defaults below
-- cover functions created by this role from now on).
--
-- Postgres grants EXECUTE on every new function to PUBLIC, and every role
-- (anon included) is a member of PUBLIC, so the per-migration
-- `revoke … from anon` alone left all RPCs callable without a session.
-- authenticated / service_role keep their explicit grants.
revoke execute on all functions in schema public from public, anon;
-- The PUBLIC default is global; a per-schema ALTER DEFAULT cannot remove it.
alter default privileges revoke execute on functions from public;
alter default privileges in schema public revoke execute on functions from anon;
-- TRUNCATE ignores RLS; TRIGGER / REFERENCES are never needed by clients.
revoke truncate, trigger, references on all tables in schema public from anon, authenticated;
alter default privileges in schema public revoke truncate, trigger, references on tables from anon, authenticated;
