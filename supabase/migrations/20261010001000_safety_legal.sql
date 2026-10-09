-- Candidate: private reporting and versioned adult/Terms acceptance.
-- Reports have no couple read policy and emit no partner pulse/notification.
create table public.safety_reports (
 id uuid primary key default gen_random_uuid(),
 reporter_id uuid references auth.users(id) on delete set null,
 couple_id uuid references public.couples(id) on delete set null,
 reported_user_id uuid references auth.users(id) on delete set null,
 target_kind text not null check(target_kind in ('partner','activity','memory')),
 target_id uuid,
 reason text not null check(reason in ('harassment','coercion','sexual','spam','other')),
 detail text check(char_length(detail)<=2000),
 created_at timestamptz not null default now()
);
alter table public.safety_reports enable row level security;
revoke all on public.safety_reports from public,anon,authenticated;
create index safety_reports_rate on public.safety_reports(reporter_id,created_at);
create function public.submit_safety_report(p_kind text,p_target uuid default null,p_reason text default 'other',p_detail text default null) returns uuid
language plpgsql security definer set search_path=public as $$
declare c uuid:=public.my_couple_id(); partner uuid:=public.partner_id(); result uuid;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if c is null or not public.is_couple_member(c) then raise exception 'not_found' using errcode='P0002'; end if;
 if p_kind='partner' then
   if partner is null then raise exception 'not_found' using errcode='P0002'; end if;
 elsif p_kind='activity' then
   if not exists(select 1 from activities where id=p_target and couple_id=c) then raise exception 'not_found' using errcode='P0002'; end if;
 elsif p_kind='memory' then
   if not exists(select 1 from memories where id=p_target and couple_id=c) then raise exception 'not_found' using errcode='P0002'; end if;
 else raise exception 'invalid_request' using errcode='22023'; end if;
 if p_reason not in ('harassment','coercion','sexual','spam','other') or p_reason is null
    or char_length(coalesce(p_detail,''))>2000 then raise exception 'invalid_request' using errcode='22023'; end if;
 -- Serialize this user's submissions so concurrent requests cannot bypass the cap.
 perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text,103));
 if (select count(*) from safety_reports where reporter_id=auth.uid() and created_at>now()-interval '1 day')>=20 then
   raise exception 'rate_limited' using errcode='P0001';
 end if;
 insert into safety_reports(reporter_id,couple_id,reported_user_id,target_kind,target_id,reason,detail)
 values(auth.uid(),c,partner,p_kind,case when p_kind='partner' then partner else p_target end,p_reason,nullif(btrim(p_detail),'')) returning id into result;
 return result;
end $$;
revoke all on function public.submit_safety_report(text,uuid,text,text) from public,anon;
grant execute on function public.submit_safety_report(text,uuid,text,text) to authenticated;

create table public.legal_acceptances (
 user_id uuid primary key references auth.users(id) on delete cascade,
 terms_version text not null, privacy_version text not null,
 adult_confirmed boolean not null check(adult_confirmed),
 accepted_at timestamptz not null default now()
);
alter table public.legal_acceptances enable row level security;
create policy legal_own on public.legal_acceptances for select to authenticated using(user_id=auth.uid());
revoke all on public.legal_acceptances from anon;
revoke insert,update,delete on public.legal_acceptances from authenticated;
grant select on public.legal_acceptances to authenticated;
create function public.accept_legal(p_adult boolean,p_terms_version text,p_privacy_version text) returns void
language plpgsql security definer set search_path=public as $$
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if p_adult is distinct from true or p_terms_version is distinct from '2026-10-09' or p_privacy_version is distinct from '2026-10-09' then
   raise exception 'invalid_request' using errcode='22023'; end if;
 insert into legal_acceptances(user_id,terms_version,privacy_version,adult_confirmed)
 values(auth.uid(),p_terms_version,p_privacy_version,true)
 on conflict(user_id) do update set terms_version=excluded.terms_version,privacy_version=excluded.privacy_version,accepted_at=now();
end $$;
revoke all on function public.accept_legal(boolean,text,text) from public,anon;
grant execute on function public.accept_legal(boolean,text,text) to authenticated;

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
  if not exists(select 1 from legal_acceptances where user_id=auth.uid() and adult_confirmed and terms_version='2026-10-09') then
    raise exception 'legal_acceptance_required' using errcode='P0001';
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

