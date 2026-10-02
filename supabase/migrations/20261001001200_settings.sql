-- Phase 4: settings, account controls and the private flirty opt-in (O-11).
--
-- O-11: `profiles.allow_flirty` was readable by the partner (profiles_select
-- returns the partner's row, and get_session_state echoed it), so a partner
-- learned that the other had opted in before deciding themselves. The opt-in
-- now lives in `tone_consents`, readable only by its owner. What a partner can
-- learn is the mutual result alone (`couple.flirty_enabled`), which exists
-- only once both said yes.
--
-- Consent is given to one relationship: a row names the couple it was given
-- in and counts only there. Joining a new partner (a new couple id) starts
-- from "no" again; restoring the same couple within 30 days keeps it.
--
-- Residual inference (accepted, documented in docs/security.md): someone who
-- opts in sees `flirty_enabled` turn true at once if the partner had already
-- opted in. That is mutual consent by definition: both opted in at that
-- moment, and the partner sees the same flag.

create table public.tone_consents (
  user_id uuid primary key references auth.users (id) on delete cascade,
  couple_id uuid not null references public.couples (id) on delete cascade,
  allow_flirty boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.tone_consents enable row level security;
create policy tone_consents_own on public.tone_consents for select to authenticated
  using (user_id = auth.uid());
revoke all on public.tone_consents from anon;
revoke insert, update, delete, truncate, trigger, references on public.tone_consents from authenticated;

-- Existing opt-ins move over, bound to the couple each person is in now.
insert into public.tone_consents (user_id, couple_id, allow_flirty)
select p.id, m.couple_id, true
from public.profiles p
join public.couple_members m on m.user_id = p.id and m.left_at is null
where p.allow_flirty
on conflict (user_id) do nothing;

-- Whether the caller has opted in within their current couple.
create or replace function public.my_flirty_consent() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((
    select t.allow_flirty from tone_consents t
    where t.user_id = auth.uid() and t.couple_id = public.my_couple_id()
  ), false)
$$;

-- Both active members opted in, each within this couple.
create or replace function public.couple_allows_flirty(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select count(*) = 2 and bool_and(coalesce(t.allow_flirty, false))
  from couple_members m
  left join tone_consents t on t.user_id = m.user_id and t.couple_id = m.couple_id
  where m.couple_id = p_couple and m.left_at is null
$$;
revoke execute on function public.couple_allows_flirty(uuid) from public, anon, authenticated;

-- Sets the caller's opt-in for their current couple. Returns the mutual
-- state (the only thing about the partner the caller may learn).
create or replace function public.set_flirty_consent(p_allow boolean) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(null);
  insert into tone_consents (user_id, couple_id, allow_flirty)
  values (auth.uid(), v_couple, coalesce(p_allow, false))
  on conflict (user_id) do update
    set couple_id = excluded.couple_id, allow_flirty = excluded.allow_flirty, updated_at = now();
  return public.couple_allows_flirty(v_couple);
end $$;

-- Session bootstrap without the partner's preference.
create or replace function public.get_session_state() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'user_id', auth.uid(),
    'display_name', p.display_name,
    'onboarded', p.onboarded_at is not null,
    'locale', p.locale,
    'allow_flirty', public.my_flirty_consent(),
    'couple', (
      select jsonb_build_object('id', c.id, 'status', c.status, 'relationship_start', c.relationship_start,
        'connected_at', c.connected_at, 'long_distance', c.long_distance, 'timezone', c.timezone,
        'flirty_enabled', public.couple_allows_flirty(c.id))
      from couples c where c.id = public.my_couple_id()
    ),
    'partner', (
      select jsonb_build_object('id', pp.id, 'display_name', pp.display_name, 'avatar_path', pp.avatar_path)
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

-- The column goes: every reader above was replaced first.
alter table public.profiles drop column allow_flirty;

-- ─────────────────────────────────────────────────────────────────────────────
-- Profile: a name, once onboarded, is never blank (it is how the partner is
-- addressed in copy and push). Direct column writes stay allowed.
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.profiles add constraint profiles_name_after_onboarding
  check (onboarded_at is null or char_length(btrim(display_name)) between 1 and 40);

-- ─────────────────────────────────────────────────────────────────────────────
-- Export: everything the caller can see in their couple space, plus their own
-- settings. Photos are listed by storage path; the app signs them when it
-- writes the export file.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.export_my_data() returns jsonb
language sql stable security definer set search_path = public as $$
  with c as (select public.my_couple_id() as id)
  select jsonb_build_object(
    'exported_at', now(),
    'profile', (select to_jsonb(p) - 'id' from profiles p where p.id = auth.uid()),
    'settings', jsonb_build_object(
      'allow_flirty', public.my_flirty_consent(),
      'notifications', (select to_jsonb(n) - 'user_id' from notification_prefs n where n.user_id = auth.uid())
    ),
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
      select coalesce(jsonb_agg(jsonb_build_object('title', d.title, 'date', d.date, 'kind', d.kind,
        'recurring', d.recurring) order by d.date), '[]'::jsonb)
      from important_dates d, c where d.couple_id = c.id
    ),
    'saved_date_ideas', (
      select coalesce(jsonb_agg(jsonb_build_object('title', di.title -> 'tr', 'saved_at', s.saved_at)
        order by s.saved_at), '[]'::jsonb)
      from saved_date_ideas s join date_ideas di on di.id = s.idea_id, c where s.couple_id = c.id
    )
  )
$$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.my_flirty_consent() to authenticated;
grant execute on function public.set_flirty_consent(boolean) to authenticated;
grant execute on function public.get_session_state() to authenticated;
grant execute on function public.export_my_data() to authenticated;
