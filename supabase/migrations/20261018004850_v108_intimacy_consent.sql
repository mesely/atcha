-- Atcha HS 1.0.8 — the closeness pack ("Yakınlık") is adult content, so it
-- needs more than the flirty switch: a separate opt-in from each partner,
-- off by default, and the pack only reaches a couple when BOTH said yes (the
-- same mutual rule as flirty content; nothing about the partner's choice is
-- revealed beyond the shared result). Packs carry `requires_intimate`.
begin;

alter table public.tone_consents add column if not exists allow_intimate boolean not null default false;
alter table public.content_packs add column if not exists requires_intimate boolean not null default false;

create or replace function public.my_intimate_consent() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((
    select t.allow_intimate from tone_consents t
    where t.user_id = auth.uid() and t.couple_id = public.my_couple_id()
  ), false)
$$;

create or replace function public.couple_allows_intimate(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select count(*) = 2 and bool_and(coalesce(t.allow_intimate, false))
  from couple_members m
  left join tone_consents t on t.user_id = m.user_id and t.couple_id = m.couple_id
  where m.couple_id = p_couple and m.left_at is null
$$;
revoke execute on function public.couple_allows_intimate(uuid) from public, anon, authenticated;

-- The caller's own choice for their current couple; returns whether it is
-- now mutual (the only thing about the partner the caller may learn).
create or replace function public.set_intimate_consent(p_allow boolean) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(null);
  insert into tone_consents (user_id, couple_id, allow_intimate)
  values (auth.uid(), v_couple, coalesce(p_allow, false))
  on conflict (user_id) do update
    set allow_intimate = excluded.allow_intimate,
        -- a new couple starts from "no": consent never travels with a person
        couple_id = excluded.couple_id,
        updated_at = now(),
        allow_flirty = case when tone_consents.couple_id = excluded.couple_id then tone_consents.allow_flirty else true end;
  return public.couple_allows_intimate(v_couple);
end $$;

create or replace function public.intimate_state() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'mine', public.my_intimate_consent(),
    'mutual', coalesce(public.couple_allows_intimate(public.my_couple_id()), false))
$$;

revoke all on function public.my_intimate_consent(), public.set_intimate_consent(boolean), public.intimate_state()
  from public, anon;
grant execute on function public.my_intimate_consent(), public.set_intimate_consent(boolean), public.intimate_state()
  to authenticated;

commit;
