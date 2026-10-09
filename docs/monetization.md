# Monetization

**Rule:** one partner subscribes, so the couple is premium. Purchases belong to the buyer (`public.purchases`, written only by edge functions). `couple_is_premium()` / `my_entitlement()` derive premium from current members' active purchases. The app never trusts a client-side `isPremium`.

## Products

| Product id | Type | Price (TR) |
|---|---|---|
| `atcha_plus_monthly` | auto-renewable, 1 month | ₺119,99 |
| `atcha_plus_yearly` | auto-renewable, 1 year, 7-day free trial for new subscribers | ₺699,99 |

The app sells only these two (`PremiumProducts` in `lib/features/premium/domain/store.dart`); prices always
come from the store. The server (`DEFAULT_PRODUCT_IDS` in `supabase/functions/_shared/purchases.ts`) also
accepts the pre-1.0.2 ids `atcha_premium_monthly` / `atcha_premium_yearly` so any earlier purchase still
restores. `ATCHA_PRODUCT_IDS` overrides the server list (list all four if you set it); other products are
rejected. Test plan: `docs/release-1.0.2/billing-test-plan.md`.

## Store setup

**App Store Connect**
1. One subscription group, "Atcha+", containing both products (enables upgrades/downgrades).
2. Users and Access → Integrations → In-App Purchase: generate a key; set `APPLE_ISSUER_ID`, `APPLE_KEY_ID`, `APPLE_PRIVATE_KEY` (.p8), `APPLE_BUNDLE_ID`.
3. App Information → App Store Server Notifications: set **Version 2** for both Production and Sandbox, pointing at the webhook URL below.

**Google Play Console**
1. Subscriptions `atcha_plus_monthly` and `atcha_plus_yearly`, one auto-renewing base plan each (yearly with a 7-day free-trial offer for new customers); enable grace period and account hold.
2. Create a Cloud service account and grant it "View financial data" and "Manage orders and subscriptions". Put its key in `GOOGLE_SERVICE_ACCOUNT_JSON` and set `GOOGLE_PACKAGE_NAME`.
3. Monetization setup → Real-time developer notifications: a Pub/Sub topic (Publisher: `google-play-developer-notifications@system.gserviceaccount.com`) with an authenticated **push** subscription to the webhook URL; audience = `GOOGLE_PUBSUB_AUDIENCE` (optionally pin `GOOGLE_PUBSUB_SERVICE_ACCOUNT`).

## Endpoints

| Function | URL | Auth |
|---|---|---|
| verify-purchase | `https://<ref>.supabase.co/functions/v1/verify-purchase` | user JWT |
| store-notifications | `https://<ref>.supabase.co/functions/v1/store-notifications` | Apple JWS chain / Google OIDC |
| push-dispatch, media-janitor | `…/functions/v1/<name>` | `x-atcha-cron-secret` |

Env vars: `supabase/functions/.env.example`. Cron jobs need Vault secrets `atcha_functions_url` and `atcha_cron_secret` (see `20261001000900_jobs.sql`).

## Entitlement flow

```
app purchase -> verify-purchase {platform, product_id, receipt}
  -> Apple Server API / Play subscriptionsv2 (authoritative; Apple JWS pinned to Root CA G3)
  -> bind store_ref to caller (409 if another user) -> upsert purchases -> Google ack
  -> my_entitlement() as caller -> {is_premium, purchased_by_me, purchased_by_partner, ...}
store webhook -> store-notifications -> re-fetch store API -> update purchases
purchase activates -> outbox premium_shared (partner) -> push-dispatch
```

Missing store credentials return `503 store_not_configured`; premium is never granted unverified.

## What the app must call

1. Show store prices from `queryProductDetails` (never hardcoded).
2. After a purchase or restore succeeds, call `verify-purchase` with `{platform, product_id, receipt}`:
   - iOS `receipt`: the StoreKit 2 signed transaction (`verificationData.serverVerificationData`).
   - Android `receipt`: the `purchaseToken`.
3. Call `completePurchase` **only after** a 200. (It also acknowledges on Android; the server does too.)
4. Render premium only from the response or `rpc('my_entitlement')`; refresh on start and resume.
5. Errors: `purchase_pending` (show "processing"), `receipt_in_use` (store account belongs to another ATCHA user), `invalid_receipt`, `store_unavailable` (retry later), `store_not_configured`.

## Restore

"Restore purchases" calls `restorePurchases()`, then sends each restored transaction to `verify-purchase`. A reference bound to the same user is refreshed; one bound to another ATCHA account returns 409 and premium does not move (support can reassign it). Deleting an account cascades its purchases, so a new account can claim the subscription.

## Cancellation semantics

| Store state | `status` | Premium |
|---|---|---|
| Renewing | `active` | yes |
| Auto-renew turned off | `cancelled` | until `expires_at` |
| Grace period | `grace` | until grace end |
| Billing retry / account hold | `billing_retry` | no |
| Expired / paused | `expired` | no |
| Refunded | `refunded` | no |
| Revoked | `revoked` | no |

- Premium follows the buyer: if they leave, the old couple loses it and their next couple gains it.
- When the partner of a premium couple subscribes too, no `premium_shared` push is sent.
- Cancelling never deletes data. Free-tier limits apply again to new actions, such as the photo limit.
