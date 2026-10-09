-- Atcha HS 1.0.3 — the Atcha+ access model.
--
-- One couple-level answer to "what may this couple use", decided here and
-- nowhere else (never by a device clock):
--
--   paid     a current member has an active verified purchase (unchanged:
--            user_has_active_purchase). Paid always wins.
--   preview  a newly linked couple's three days of full Atcha+: 72 hours
--            from the moment the couple became active (linked). One shared
--            window per couple, never one per partner, no card, no purchase,
--            nothing renews. A restored couple (the same two people again)
--            keeps its original window; a new couple gets its own.
--   free     linked, not paid, preview over.
--   solo     not linked yet (no partner): the pre-link experience is
--            unchanged; the preview starts when the partner joins.
--
-- couple_is_premium() — the single gate every RPC and policy already uses
-- (packs, guides, rounds, asked questions, premium date ideas) — now means
-- "paid or preview", so the preview is full Atcha+ everywhere at once.
-- Nothing is deleted when a preview ends: answers, sessions, results,
-- conversations, memories and saved plans stay readable; only new premium
-- content needs Atcha+ again.
--
-- What "free" locks (1.0.3 product model):
--   Today    the three experiences stay visible; exactly ONE is playable:
--            the first of the couple's server-decided daily order (the same
--            for both partners, see daily_order). Locked items cannot be
--            started; one a partner already started stays answerable.
--   Keşfet   optional rounds, guides, asked questions and new date-idea
--            saves need Atcha+. History (rounds, guides, plans you already
--            have) stays open.
--   Free forever: Anılar (also photos: the old 50-photo free cap is gone),
--   Konuş, Biz, settings, safety, personalization.
--
-- Existing linked couples at deploy time get the same 72-hour window from
-- the deploy, so nobody's Today locks overnight without notice.

alter table public.couples
  add column preview_started_at timestamptz,
  add column preview_expires_at timestamptz;
alter table public.couples add constraint couples_preview_window check (
  (preview_started_at is null) = (preview_expires_at is null)
  and (preview_expires_at is null or preview_expires_at > preview_started_at));

create or replace function public.preview_duration() returns interval
language sql immutable as $$ select interval '72 hours' $$;

-- The window opens the first time a couple becomes active (linked).
create or replace function public.couples_start_preview() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status = 'active' and new.preview_started_at is null
     and (tg_op = 'INSERT' or old.status is distinct from 'active') then
    new.preview_started_at := now();
    new.preview_expires_at := now() + public.preview_duration();
  end if;
  return new;
end $$;
create trigger couples_start_preview before insert or update of status on public.couples
  for each row execute function public.couples_start_preview();

update public.couples set preview_started_at = now(), preview_expires_at = now() + public.preview_duration()
where status = 'active' and preview_started_at is null;

create or replace function public.couple_has_paid(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from couple_members m
    where m.couple_id = p_couple and m.left_at is null
      and public.user_has_active_purchase(m.user_id)
  )
$$;

create or replace function public.couple_in_preview(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select preview_expires_at > now() from couples where id = p_couple), false)
$$;

-- Paid or preview: the existing gate, extended (not a parallel system).
create or replace function public.couple_is_premium(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select public.couple_has_paid(p_couple) or public.couple_in_preview(p_couple)
$$;

create or replace function public.couple_access(p_couple uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when p_couple is null then 'solo'
    when public.couple_has_paid(p_couple) then 'paid'
    when public.couple_in_preview(p_couple) then 'preview'
    when (select status from couples where id = p_couple) = 'active' then 'free'
    else 'solo' end
$$;
revoke all on function public.couple_has_paid(uuid), public.couple_in_preview(uuid), public.couple_access(uuid)
  from public, anon, authenticated;

-- The day's order of Bugün's three experiences: the same for both partners
-- (couple + couple-day, nothing from a device), stable for the day, varying
-- across days. The first available one is the free one.
create or replace function public.daily_order(p_couple uuid, p_day date) returns text[]
language sql immutable as $$
  select case (abs(hashtextextended(p_couple::text || ':' || p_day::text, 103)) % 6)::int
    when 0 then array['question', 'quiz', 'game']
    when 1 then array['question', 'game', 'quiz']
    when 2 then array['quiz', 'question', 'game']
    when 3 then array['quiz', 'game', 'question']
    when 4 then array['game', 'question', 'quiz']
    else array['game', 'quiz', 'question'] end
$$;

-- The free one of a day: the first slot of the order that exists that day
-- (a missing round — no partner, nothing to pick — passes the turn on).
create or replace function public.daily_free_slot(p_couple uuid, p_day date) returns text
language sql stable security definer set search_path = public as $$
  select s from unnest(public.daily_order(p_couple, p_day)) with ordinality o(s, n)
  where (s = 'question' and exists (select 1 from activities a where a.couple_id = p_couple and a.kind = 'daily' and a.day = p_day))
     or (s <> 'question' and exists (select 1 from activities a where a.couple_id = p_couple
                                     and a.daily_pick_day = p_day and a.daily_slot = s))
  order by n limit 1
$$;
revoke all on function public.daily_free_slot(uuid, date) from public, anon, authenticated;

-- What Bugün shows about access (part of get_today_all).
create or replace function public.today_access(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'state', public.couple_access(p_couple),
    'order', to_jsonb(public.daily_order(p_couple, p_day)),
    'free_slot', public.daily_free_slot(p_couple, p_day),
    'locked', case when public.couple_access(p_couple) = 'free' then
      coalesce((select jsonb_agg(s) from unnest(public.daily_order(p_couple, p_day)) s
                where s is distinct from public.daily_free_slot(p_couple, p_day)), '[]'::jsonb)
      else '[]'::jsonb end,
    'preview_expires_at', (select preview_expires_at from couples where id = p_couple))
$$;
revoke all on function public.today_access(uuid, date) from public, anon, authenticated;

create or replace function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_today jsonb := coalesce(public.get_today(p_timezone), '{}'::jsonb);
  v_item uuid := nullif(v_today -> 'item' ->> 'id', '')::uuid;
  v_activity uuid := nullif(v_today -> 'item' ->> 'activity_id', '')::uuid;
  v_rounds jsonb := public.get_today_rounds(p_timezone);
  v_couple uuid := public.my_couple_id();
begin
  return v_today || jsonb_build_object(
    'rounds', v_rounds,
    'access', public.today_access(v_couple, public.couple_day(v_couple)),
    'answers', (
      select coalesce(jsonb_agg(jsonb_build_object('item_id', x.item_id, 'user_id', x.user_id,
               'value', x.value, 'updated_at', x.updated_at) order by x.created_at), '[]'::jsonb)
      from answers x
      where v_item is not null and x.item_id = v_item
        and public.is_couple_member(x.couple_id)
        and (x.user_id = auth.uid() or public.is_item_revealed(v_item))),
    'discussion', case when v_activity is not null and public.can_discuss(v_activity) then
      jsonb_build_object(
        'reactions', public.activity_reaction_summary(v_activity),
        'message_count', (select count(*) from discussion_messages m where m.activity_id = v_activity))
      end);
end $$;

-- Enforcement for Today: an answer to a locked experience is refused unless
-- the couple already started it (while it was open to them).
create or replace function public.answers_respect_access() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_activity activities;
  v_slot text;
  v_day date;
begin
  select a.* into v_activity from activity_items i join activities a on a.id = i.activity_id where i.id = new.item_id;
  if v_activity.kind = 'daily' then
    v_slot := 'question'; v_day := v_activity.day;
  elsif v_activity.daily_pick_day is not null then
    v_slot := v_activity.daily_slot; v_day := v_activity.daily_pick_day;
  else
    return new;
  end if;
  if public.couple_access(v_activity.couple_id) = 'free'
     and v_slot is distinct from public.daily_free_slot(v_activity.couple_id, v_day)
     and not exists (select 1 from answers x join activity_items i on i.id = x.item_id
                     where i.activity_id = v_activity.id) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return new;
end $$;
create trigger answers_respect_access before insert on public.answers
  for each row execute function public.answers_respect_access();

-- Enforcement for Keşfet: a free couple cannot start an optional round or
-- a guide (Today's rounds are created by the server with their pick day).
create or replace function public.activities_respect_access() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if ((new.kind = 'game' and new.daily_pick_day is null) or new.kind = 'guide')
     and public.couple_access(new.couple_id) = 'free' then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return new;
end $$;
create trigger activities_respect_access before insert on public.activities
  for each row execute function public.activities_respect_access();
revoke all on function public.answers_respect_access(), public.activities_respect_access(), public.couples_start_preview()
  from public, anon, authenticated;

-- New date-idea saves are discovery (Atcha+); plans you already saved stay
-- yours to read and edit (save_date_plan on an existing row skips this).
create or replace function public.idea_saveable(p_couple uuid, p_idea text) returns boolean
language plpgsql stable security definer set search_path = public as $$
begin
  if public.couple_access(p_couple) = 'free' then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return exists (select 1 from date_ideas d where d.id = p_idea and d.is_active
                 and (not d.is_premium or public.couple_is_premium(p_couple)));
end $$;
revoke all on function public.idea_saveable(uuid, text) from public, anon, authenticated;

-- Anılar is free: memory photos have no Atcha+ cap any more (10 per memory
-- stays, a layout limit).
create or replace function public.check_memory_media() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_memory memories;
begin
  select * into v_memory from memories where id = new.memory_id;
  if v_memory.id is null or v_memory.couple_id <> new.couple_id then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if new.storage_path !~ ('^' || new.couple_id::text || '/' || new.memory_id::text
                          || '/[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp|heic)$') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if (select count(*) from memory_media where memory_id = new.memory_id) >= 10 then
    raise exception 'too_many_photos' using errcode = 'P0001';
  end if;
  return new;
end $$;

-- my_entitlement: unchanged fields, plus the couple's access and preview
-- window. is_premium stays "may use Atcha+ now" (paid or preview);
-- is_paid says whether a purchase is behind it.
create or replace function public.my_entitlement() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_best purchases;
  v_owner uuid;
  v_couple uuid := public.my_couple_id();
  v_access text;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select p.* into v_best
  from purchases p
  where (p.user_id = auth.uid() or p.user_id = public.partner_id())
    and p.status in ('active', 'grace', 'billing_retry', 'cancelled')
    and (p.expires_at is null or p.expires_at > now())
  order by (p.user_id = auth.uid()) desc, p.expires_at desc nulls first
  limit 1;
  v_owner := v_best.user_id;
  v_access := case when v_best.id is not null then 'paid' else public.couple_access(v_couple) end;
  return jsonb_build_object(
    'is_premium', v_access in ('paid', 'preview'),
    'is_paid', v_best.id is not null,
    'access', v_access,
    'preview_started_at', (select preview_started_at from couples where id = v_couple),
    'preview_expires_at', (select preview_expires_at from couples where id = v_couple),
    'purchased_by_me', coalesce(v_owner = auth.uid(), false),
    'purchased_by_partner', v_owner is not null and v_owner <> auth.uid(),
    'product_id', v_best.product_id,
    'platform', v_best.platform,
    'status', v_best.status,
    'expires_at', v_best.expires_at,
    'will_renew', coalesce(v_best.auto_renewing, false) and v_best.status in ('active', 'grace', 'billing_retry')
  );
end $$;

-- The partner's app hears a preview start (and a purchase, see
-- purchases_pulse) through the couple pulse.
create or replace function public.pulse_on_preview() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.preview_expires_at is distinct from old.preview_expires_at then
    perform public.bump_pulse(new.id, 'access', null);
  end if;
  return new;
end $$;
create trigger couples_preview_pulse after update on public.couples
  for each row execute function public.pulse_on_preview();
revoke all on function public.pulse_on_preview() from public, anon, authenticated;
