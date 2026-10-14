# Atcha HS 1.0.8 — subscription audit (Atcha+ )

Scope: the whole path from the paywall to the server rule, for **Google Play**
(the first store release) and the Apple code that already exists. Method: code
read of every hop, the Deno handler tests, the PGlite chain
(`tool/v108/verify.mjs`, section 10) and the previous 1.0.x store tests. No real
purchase can be made without a Play account and products, so the last hop
(real money, real store tokens) is listed as **not verified** below.

## The path

1. **Paywall** (`lib/features/premium/presentation/paywall_screen.dart`):
   Atcha+ page — plus rows, the free card, the two plans, restore, legal links
   (terms/privacy in the user's language), price shown from the store's own
   price string (never hard-coded).
2. **Store gateway** (`store_gateway.dart`, `in_app_purchase`): product ids
   `atcha_plus_monthly`, `atcha_plus_yearly` (`domain/store.dart`). Every update
   (new, restored, pending, failed, canceled) goes through one stream.
3. **Coordinator** (`purchase_coordinator.dart`): pending → "waiting for the
   store" notice; canceled → silent; error → mapped notice; purchased/restored →
   `verify-purchase`, and only after the server says OK is the transaction
   completed/acknowledged on the client.
4. **Edge function `verify-purchase`**: validates the token with Google (or the
   JWS with Apple), binds it to the caller, returns `my_entitlement`. There is no
   "trust the client" path. Errors: `invalid_receipt`, `unknown_product`,
   `receipt_in_use` (409, token already bound to another account),
   `purchase_pending`, `store_unavailable` (502), `store_not_configured` (503).
5. **Google specifics** (`_shared/google_play.ts`): acknowledges within the
   3-day window (otherwise Google refunds), state mapping fails closed:
   `ACTIVE→active`, `IN_GRACE_PERIOD→grace` (access until expiry),
   `ON_HOLD→billing_retry` (no access), `CANCELED→cancelled` (access until
   expiry), `EXPIRED→expired`, anything unknown→expired. RTDN
   `SUBSCRIPTION_REVOKED→revoked`; a voided purchase (refund/chargeback) →
   `refunded` unless Google still grants access.
6. **Edge function `store-notifications`**: Apple server notifications and
   Google RTDN (Pub/Sub push, audience-checked). 5xx = transient (stores retry),
   503 = not configured.
7. **Database**: `purchases` (no direct table access; SECURITY DEFINER RPCs only).
   `couple_is_premium(couple)` = any member has a purchase with status
   `active | grace | billing_retry | cancelled` **and** an unexpired `expires_at`
   (manual grants have no expiry), **or** the 72-hour preview. `couple_access`
   returns `paid | preview | free`. The server clock decides; the client never
   does.
8. **Client reads** `my_entitlement`; free = one Today experience and Keşfet
   locked; the weekly game, Bizim yılımız and the time capsule are free.

## What was tested (green)

| Rule | Where |
|---|---|
| Preview over and nothing paid → free | `verify.mjs` §10 |
| Expired purchase grants nothing | §10 |
| Refunded purchase grants nothing | §10 |
| Cancelled (auto-renew off) keeps access until expiry, for the couple | §10 |
| Either partner's purchase opens it for both; closes at expiry by server clock | §10 |
| Manual `private_beta` grant (no expiry) keeps the couple open | §10 |
| Handler validation, unknown product, receipt bound to another account, pending, store down, store not configured | `verify-purchase/handler_test.ts` |
| Notification parsing, bad signature/audience, retry codes | `store-notifications/handler_test.ts` |
| Google state mapping incl. hints | `_shared/google_play_test.ts` |
| Paywall states (price, pending, failed, nothing to restore, already plus) | `test/features/premium/*`, goldens in both themes |

## Not verified (needs Selman, cannot be done from here)

1. **Real Play purchase end to end.** Needs the Play Console account, the app in
   a test track, two subscription products with the exact ids above and a
   licence tester. Until then `verify-purchase` correctly answers **503
   store_not_configured** for Google (credentials are absent) — premium is
   never granted by mistake.
2. **Server secrets to set** (names only): `GOOGLE_SERVICE_ACCOUNT_JSON` (the
   service account allowed to read subscriptions in Play Console → API access),
   `GOOGLE_PACKAGE_NAME` (`app.atcha.atcha` — the application id of the signed build),
   `GOOGLE_PUBSUB_AUDIENCE` and `GOOGLE_PUBSUB_SERVICE_ACCOUNT` for RTDN,
   `ATCHA_PRODUCT_IDS` only if the ids differ.
3. **RTDN**: create the Pub/Sub topic and a push subscription to the
   `store-notifications` function URL, then set the topic in Play Console →
   Monetization setup.
4. **Apple** stays dormant until a paid Apple Developer account exists
   (`tool/ios/enable_paid_account.md`).

## Findings and decisions

- No path grants premium without a store check. Confirmed by reading
  `verify-purchase` and the DB function; the only non-store grant is the
  `manual` row, which has no client path.
- The couple's own `private_beta` grant is a manual row and is never touched by
  any 1.0.8 migration (checked with `couple_is_premium` before and after the
  dry-run; see PROGRESS.md for the production check).
- Two partners paying for the same couple would double-bill. Not blocked
  server-side (the stores cannot know); the paywall shows "already Atcha+" when
  the partner has paid, which covers the normal case.
- A partner leaving a couple loses the paid access of the other partner's
  purchase; the buyer keeps their own subscription. Intended.
- Restore: on Google, "restore" is a token re-send; tested up to the gateway,
  the server re-binds the same token to the same user (idempotent) and refuses
  another user's token (`receipt_in_use`).
- Price text always comes from the store; trial/intro offers are not promised in
  copy.
