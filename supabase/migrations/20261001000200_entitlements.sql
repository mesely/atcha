-- Premium entitlements.
--
-- Business rule: ONE partner purchases -> the COUPLE is premium.
-- Purchases are written exclusively by the `verify-purchase` and
-- `store-notifications` edge functions (service role) after server-side
-- validation with Apple / Google. Clients can never write here, and the app
-- never trusts a client-side "isPremium" flag: every premium-gated action is
-- re-checked in SQL with couple_is_premium().
--
-- Premium follows the purchaser: if they leave a couple, the old couple loses
-- premium and their next couple gains it.

create type public.purchase_platform as enum ('app_store', 'play_store');
create type public.purchase_status as enum ('active', 'grace', 'billing_retry', 'expired', 'cancelled', 'refunded', 'revoked');

create table public.purchases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  platform public.purchase_platform not null,
  product_id text not null check (char_length(product_id) <= 120),
  -- Apple originalTransactionId or Google purchase token (stable per subscription).
  store_ref text not null check (char_length(store_ref) <= 4096),
  status public.purchase_status not null,
  auto_renewing boolean not null default false,
  expires_at timestamptz,
  environment text not null default 'production' check (environment in ('production', 'sandbox')),
  verified_at timestamptz not null default now(),
  store_payload jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (platform, store_ref)
);

create index purchases_user on public.purchases (user_id);

create trigger purchases_touch before update on public.purchases
  for each row execute function public.touch_updated_at();

alter table public.purchases enable row level security;
-- No policies: not readable or writable by clients. Use my_entitlement().
revoke all on public.purchases from anon, authenticated;

create or replace function public.user_has_active_purchase(p_user uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from purchases p
    where p.user_id = p_user
      and p.status in ('active', 'grace', 'billing_retry', 'cancelled')
      and (p.expires_at is null or p.expires_at > now())
  )
$$;

-- 'cancelled' means auto-renew was turned off: access continues until expiry.
create or replace function public.couple_is_premium(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from couple_members m
    where m.couple_id = p_couple and m.left_at is null
      and public.user_has_active_purchase(m.user_id)
  )
$$;

-- What the app needs to render premium state. Never includes store payloads.
create or replace function public.my_entitlement() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_best purchases;
  v_owner uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  -- Me and my current partner (= the members of my couple). The caller's own
  -- purchase counts even between couples, so a purchaser is never shown the
  -- paywall for something they already pay for.
  select p.* into v_best
  from purchases p
  where (p.user_id = auth.uid() or p.user_id = public.partner_id())
    and p.status in ('active', 'grace', 'billing_retry', 'cancelled')
    and (p.expires_at is null or p.expires_at > now())
  order by (p.user_id = auth.uid()) desc, p.expires_at desc nulls first
  limit 1;
  v_owner := v_best.user_id;
  return jsonb_build_object(
    'is_premium', v_best.id is not null,
    'purchased_by_me', coalesce(v_owner = auth.uid(), false),
    'purchased_by_partner', v_owner is not null and v_owner <> auth.uid(),
    'product_id', v_best.product_id,
    'platform', v_best.platform,
    'status', v_best.status,
    'expires_at', v_best.expires_at,
    'will_renew', coalesce(v_best.auto_renewing, false) and v_best.status in ('active', 'grace', 'billing_retry')
  );
end $$;

revoke execute on function public.user_has_active_purchase(uuid) from public, anon, authenticated;
revoke execute on function public.my_entitlement() from public, anon;
revoke execute on function public.couple_is_premium(uuid) from public, anon;
