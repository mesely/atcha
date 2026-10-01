-- Background jobs: media deletion leasing, the premium_shared notification,
-- and pg_cron schedules for the edge-function jobs.
--
-- Scheduling is optional: the pg_cron / pg_net blocks only run when those
-- extensions are available (hosted Supabase), so this migration also applies
-- cleanly to the plain-Postgres local test stack.
--
-- Hosted setup (once per project, values from the dashboard — never commit them):
--   select vault.create_secret('https://<project-ref>.supabase.co/functions/v1', 'atcha_functions_url');
--   select vault.create_secret('<same value as the CRON_SECRET function secret>', 'atcha_cron_secret');
-- Until both secrets exist, invoke_edge_function() is a no-op.

-- ─────────────────────────────────────────────────────────────────────────────
-- Media deletion queue: lease rows to the media-janitor function.
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.media_deletion_queue
  add column if not exists attempts integer not null default 0,
  add column if not exists claimed_until timestamptz;

create index if not exists media_deletion_queue_ready
  on public.media_deletion_queue (queued_at) where claimed_until is null;

-- Leases up to p_limit rows for 5 minutes. A row is deleted from the queue
-- only after Storage confirms the delete (complete_media_deletions), so a
-- crashed run is retried once the lease expires.
create or replace function public.claim_media_deletions(p_limit integer default 100)
returns table (storage_path text, bucket text)
language plpgsql security definer set search_path = public as $$
#variable_conflict use_column
begin
  return query
  with batch as (
    select q.storage_path from media_deletion_queue q
    where q.claimed_until is null or q.claimed_until < now()
    order by q.queued_at
    limit least(greatest(coalesce(p_limit, 100), 1), 1000)
    for update skip locked
  )
  update media_deletion_queue q
  set claimed_until = now() + interval '5 minutes', attempts = q.attempts + 1
  from batch
  where q.storage_path = batch.storage_path
  returning q.storage_path, q.bucket;
end $$;

create or replace function public.complete_media_deletions(p_paths text[]) returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_count integer;
begin
  delete from media_deletion_queue where storage_path = any (coalesce(p_paths, '{}'));
  get diagnostics v_count = row_count;
  return v_count;
end $$;

revoke execute on function public.claim_media_deletions(integer) from public, anon, authenticated;
revoke execute on function public.complete_media_deletions(text[]) from public, anon, authenticated;
grant execute on function public.claim_media_deletions(integer), public.complete_media_deletions(text[]) to service_role;

-- ─────────────────────────────────────────────────────────────────────────────
-- premium_shared: when a purchase starts granting access, tell the partner
-- ("{name} Premium'u ikiniz için açtı."). Once per purchase; skipped when the
-- partner already has their own active purchase.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.on_purchase_activated() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_partner uuid;
begin
  if new.status not in ('active', 'grace') or (new.expires_at is not null and new.expires_at <= now()) then
    return new;
  end if;
  if tg_op = 'UPDATE' and old.status in ('active', 'grace', 'billing_retry', 'cancelled')
     and (old.expires_at is null or old.expires_at > now()) then
    return new; -- renewal / plan change of an already-granting purchase
  end if;
  select other.user_id into v_partner
  from couple_members me
  join couple_members other on other.couple_id = me.couple_id and other.user_id <> me.user_id and other.left_at is null
  where me.user_id = new.user_id and me.left_at is null
  limit 1;
  if v_partner is not null and not public.user_has_active_purchase(v_partner) then
    perform public.enqueue_notification(v_partner, 'premium_shared', new.id, 'premium_shared:' || new.id);
  end if;
  return new;
end $$;

drop trigger if exists purchases_premium_shared on public.purchases;
create trigger purchases_premium_shared after insert or update of status, expires_at on public.purchases
  for each row execute function public.on_purchase_activated();

revoke execute on function public.on_purchase_activated() from public, anon, authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- Cron → edge function bridge (pg_net). Reads the functions base URL and the
-- shared cron secret from Supabase Vault; returns NULL (does nothing) when
-- pg_net, Vault or the secrets are missing.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.invoke_edge_function(p_name text) returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_url text;
  v_secret text;
  v_request bigint;
begin
  if p_name not in ('push-dispatch', 'media-janitor') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if to_regnamespace('net') is null or to_regclass('vault.decrypted_secrets') is null then
    return null;
  end if;
  execute 'select decrypted_secret from vault.decrypted_secrets where name = $1' into v_url using 'atcha_functions_url';
  execute 'select decrypted_secret from vault.decrypted_secrets where name = $1' into v_secret using 'atcha_cron_secret';
  if v_url is null or v_secret is null then
    return null;
  end if;
  execute 'select net.http_post(url := $1, body := $2, headers := $3, timeout_milliseconds := $4)'
    into v_request
    using rtrim(v_url, '/') || '/' || p_name,
          '{}'::jsonb,
          jsonb_build_object('Content-Type', 'application/json', 'x-atcha-cron-secret', v_secret),
          55000;
  return v_request;
end $$;

revoke execute on function public.invoke_edge_function(text) from public, anon, authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- Schedules (only where pg_cron / pg_net exist).
--   atcha-push-dispatch            every minute   push-dispatch
--   atcha-media-janitor            every 10 min   media-janitor
--   atcha-scheduled-notifications  hourly at :01  enqueue_scheduled_notifications()
--   atcha-purge-ended-couples      daily 03:17    purge_ended_couples()
-- cron.schedule() with an existing job name updates that job (idempotent).
-- ─────────────────────────────────────────────────────────────────────────────
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_net') then
    begin
      create extension if not exists pg_net;
    exception when others then
      raise notice 'pg_net not enabled: %', sqlerrm;
    end;
  end if;

  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    begin
      create extension if not exists pg_cron;
    exception when others then
      raise notice 'pg_cron not enabled: %', sqlerrm;
      return;
    end;
    perform cron.schedule('atcha-scheduled-notifications', '1 * * * *',
      'select public.enqueue_scheduled_notifications()');
    perform cron.schedule('atcha-purge-ended-couples', '17 3 * * *',
      'select public.purge_ended_couples()');
    perform cron.schedule('atcha-push-dispatch', '* * * * *',
      $job$select public.invoke_edge_function('push-dispatch')$job$);
    perform cron.schedule('atcha-media-janitor', '*/10 * * * *',
      $job$select public.invoke_edge_function('media-janitor')$job$);
  else
    raise notice 'pg_cron not available: schedule the jobs externally (see docs/monetization.md)';
  end if;
end $$;

revoke execute on all functions in schema public from anon;
