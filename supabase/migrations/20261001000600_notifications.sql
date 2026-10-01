-- Notifications.
--
-- Privacy rules:
--   * The outbox stores a `kind` and opaque ids only. Never answer text,
--     memory text or anything the partner wrote.
--   * Push copy is rendered by the `push-dispatch` edge function from `kind`
--     (+ the partner's first name), e.g. "Hilal bugünün sorusunu cevapladı."
--   * At most one notification per kind and reference per recipient.
--   * Gentle reminders are opt-in (off by default).

create table public.device_tokens (
  token text primary key check (char_length(token) between 10 and 4096),
  user_id uuid not null references auth.users (id) on delete cascade,
  platform text not null check (platform in ('ios', 'android', 'web')),
  locale text not null default 'tr' check (locale in ('tr', 'en')),
  updated_at timestamptz not null default now()
);
create index device_tokens_user on public.device_tokens (user_id);

create table public.notification_prefs (
  user_id uuid primary key references auth.users (id) on delete cascade,
  daily_question boolean not null default true,
  partner_activity boolean not null default true,
  milestones boolean not null default true,
  gentle_reminder boolean not null default false,
  daily_hour smallint not null default 9 check (daily_hour between 6 and 22),
  reminder_hour smallint not null default 20 check (reminder_hour between 6 and 23),
  updated_at timestamptz not null default now()
);

create table public.notification_outbox (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in (
    'daily_ready', 'partner_answered', 'reveal_ready', 'partner_reacted', 'game_started',
    'partner_joined', 'partner_left', 'anniversary', 'milestone', 'gentle_reminder', 'premium_shared')),
  ref_id uuid,
  dedupe_key text not null,
  created_at timestamptz not null default now(),
  sent_at timestamptz,
  attempts smallint not null default 0,
  unique (user_id, dedupe_key)
);
create index notification_outbox_pending on public.notification_outbox (created_at) where sent_at is null;

alter table public.device_tokens enable row level security;
alter table public.notification_prefs enable row level security;
alter table public.notification_outbox enable row level security;

create policy device_tokens_own on public.device_tokens for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy notification_prefs_own on public.notification_prefs for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke all on public.notification_outbox from anon, authenticated;
revoke all on public.device_tokens, public.notification_prefs from anon;

create or replace function public.register_device(p_token text, p_platform text, p_locale text default 'tr') returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  -- A token moves with the device: re-registering under a new account takes it over.
  insert into device_tokens (token, user_id, platform, locale)
  values (p_token, auth.uid(), p_platform, coalesce(p_locale, 'tr'))
  on conflict (token) do update set user_id = excluded.user_id, platform = excluded.platform,
    locale = excluded.locale, updated_at = now();
end $$;

create or replace function public.pref_allows(p_user uuid, p_kind text) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when p_kind in ('daily_ready') then coalesce(p.daily_question, true)
    when p_kind in ('partner_answered', 'reveal_ready', 'partner_reacted', 'game_started') then coalesce(p.partner_activity, true)
    when p_kind in ('anniversary', 'milestone') then coalesce(p.milestones, true)
    when p_kind = 'gentle_reminder' then coalesce(p.gentle_reminder, false)
    else true
  end
  from (select 1) one left join notification_prefs p on p.user_id = p_user
$$;

create or replace function public.enqueue_notification(p_user uuid, p_kind text, p_ref uuid, p_dedupe text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if p_user is null or not public.pref_allows(p_user, p_kind) then
    return;
  end if;
  insert into notification_outbox (user_id, kind, ref_id, dedupe_key)
  values (p_user, p_kind, p_ref, p_dedupe)
  on conflict (user_id, dedupe_key) do nothing;
end $$;

create or replace function public.notify_partner(p_kind text, p_item uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_partner uuid := public.partner_id();
begin
  perform public.enqueue_notification(
    v_partner, p_kind, p_item,
    p_kind || ':' || coalesce(p_item::text, public.my_couple_id()::text || ':' || now()::date::text));
end $$;

create or replace function public.notify_user(p_user uuid, p_kind text, p_item uuid, p_silent boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  -- The person who completes a reveal is in the app already; no push.
  if p_silent then
    return;
  end if;
  perform public.enqueue_notification(p_user, p_kind, p_item, p_kind || ':' || coalesce(p_item::text, ''));
end $$;

-- Hourly job (pg_cron): daily question ready, opt-in reminders, anniversaries.
create or replace function public.enqueue_scheduled_notifications() returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_count integer := 0;
  r record;
begin
  for r in
    select m.user_id, c.id as couple_id, (now() at time zone c.timezone) as local_now,
      coalesce(p.daily_hour, 9) as daily_hour, coalesce(p.reminder_hour, 20) as reminder_hour
    from couples c
    join couple_members m on m.couple_id = c.id and m.left_at is null
    left join notification_prefs p on p.user_id = m.user_id
    where c.status in ('solo', 'active')
  loop
    if extract(hour from r.local_now) = r.daily_hour then
      perform public.enqueue_notification(r.user_id, 'daily_ready', null, 'daily_ready:' || r.local_now::date);
      v_count := v_count + 1;
    end if;
    if extract(hour from r.local_now) = r.reminder_hour and not exists (
      select 1 from activities a join activity_items i on i.activity_id = a.id
      join answers x on x.item_id = i.id and x.user_id = r.user_id
      where a.couple_id = r.couple_id and a.kind = 'daily' and a.day = r.local_now::date
    ) then
      perform public.enqueue_notification(r.user_id, 'gentle_reminder', null, 'gentle_reminder:' || r.local_now::date);
    end if;
    if extract(hour from r.local_now) = r.daily_hour and exists (
      select 1 from important_dates d
      where d.couple_id = r.couple_id and d.recurring
        and extract(month from d.date) = extract(month from r.local_now)
        and extract(day from d.date) = extract(day from r.local_now)
        and d.date < r.local_now::date
    ) then
      perform public.enqueue_notification(r.user_id, 'anniversary', null, 'anniversary:' || r.local_now::date);
    end if;
  end loop;
  return v_count;
end $$;

-- Partner joined → the inviter hears about it.
create or replace function public.on_member_joined() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.enqueue_notification(m.user_id, 'partner_joined', new.couple_id, 'partner_joined:' || new.couple_id || ':' || new.user_id)
  from couple_members m
  where m.couple_id = new.couple_id and m.user_id <> new.user_id and m.left_at is null;
  return new;
end $$;
create trigger couple_members_joined after insert on public.couple_members
  for each row execute function public.on_member_joined();

-- Called by the push-dispatch function (service role) to claim a batch.
create or replace function public.claim_notifications(p_limit integer default 100)
returns table (id bigint, user_id uuid, kind text, ref_id uuid, partner_name text, tokens jsonb)
language plpgsql security definer set search_path = public as $$
begin
  return query
  with batch as (
    select o.id from notification_outbox o
    where o.sent_at is null and o.attempts < 5 and o.created_at > now() - interval '1 day'
    order by o.created_at
    limit p_limit
    for update skip locked
  ), upd as (
    update notification_outbox o set attempts = o.attempts + 1
    from batch where o.id = batch.id
    returning o.*
  )
  select upd.id, upd.user_id, upd.kind, upd.ref_id,
    (select p.display_name from couple_members me
      join couple_members other on other.couple_id = me.couple_id and other.user_id <> me.user_id and other.left_at is null
      join profiles p on p.id = other.user_id
      where me.user_id = upd.user_id and me.left_at is null limit 1),
    (select coalesce(jsonb_agg(jsonb_build_object('token', t.token, 'platform', t.platform, 'locale', t.locale)), '[]'::jsonb)
      from device_tokens t where t.user_id = upd.user_id)
  from upd;
end $$;

create or replace function public.mark_notification_sent(p_id bigint) returns void
language sql security definer set search_path = public as $$
  update notification_outbox set sent_at = now() where id = p_id
$$;

revoke execute on function public.enqueue_notification(uuid, text, uuid, text) from public, anon, authenticated;
revoke execute on function public.enqueue_scheduled_notifications() from public, anon, authenticated;
revoke execute on function public.claim_notifications(integer) from public, anon, authenticated;
revoke execute on function public.mark_notification_sent(bigint) from public, anon, authenticated;
revoke execute on function public.pref_allows(uuid, text) from public, anon, authenticated;
revoke execute on function public.on_member_joined() from public, anon, authenticated;
revoke execute on function public.notify_partner(text, uuid) from public, anon, authenticated;
revoke execute on function public.notify_user(uuid, text, uuid, boolean) from public, anon, authenticated;
grant execute on function public.claim_notifications(integer), public.mark_notification_sent(bigint) to service_role;
revoke execute on all functions in schema public from anon;
