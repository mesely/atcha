-- The relationship start date is shared couple data, never a per-user
-- onboarding answer.
--
-- 1. complete_onboarding no longer overwrites the shared couple: on an
--    active couple a non-null relationship_start stays as it is, and
--    long_distance is left to Settings. (A joiner finishing onboarding with
--    their own draft used to replace the inviter's date.)
-- 2. save_onboarding_couple lets the inviter's onboarding write the date
--    (and long distance) to their couple as soon as they leave the date
--    step, before any invite exists, so a partner who joins while the
--    inviter is still on the invite screen already sees the real date.

create or replace function public.complete_onboarding(
  p_display_name text, p_relationship_start date default null, p_long_distance boolean default null,
  p_timezone text default null
) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_name text := btrim(coalesce(p_display_name, ''));
  v_couple uuid;
  v_status couple_status;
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
  select status into v_status from couples where id = v_couple for update;
  if v_status = 'active' then
    -- Shared: fill a missing date, never replace one.
    update couples set relationship_start = coalesce(relationship_start, p_relationship_start)
    where id = v_couple;
  else
    update couples set
      relationship_start = coalesce(p_relationship_start, relationship_start),
      long_distance = coalesce(p_long_distance, long_distance)
    where id = v_couple;
  end if;
end $$;

-- The onboarding "about us" step, saved when the user leaves it. On the
-- caller's own (solo) couple the answer is written as given (null clears a
-- date picked earlier in the same onboarding); on an active couple it only
-- fills a missing date.
create or replace function public.save_onboarding_couple(
  p_relationship_start date default null, p_long_distance boolean default null,
  p_timezone text default null
) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
  v_status couple_status;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(p_timezone);
  if p_relationship_start is not null
     and (p_relationship_start > public.local_day((select timezone from couples where id = v_couple)) + 1
          or p_relationship_start < date '1940-01-01') then
    raise exception 'invalid_date' using errcode = '22023';
  end if;
  select status into v_status from couples where id = v_couple for update;
  if v_status = 'active' then
    update couples set relationship_start = coalesce(relationship_start, p_relationship_start)
    where id = v_couple;
  else
    update couples set
      relationship_start = p_relationship_start,
      long_distance = coalesce(p_long_distance, long_distance)
    where id = v_couple;
  end if;
end $$;

revoke execute on function public.save_onboarding_couple(date, boolean, text) from public, anon;
grant execute on function public.save_onboarding_couple(date, boolean, text) to authenticated;
