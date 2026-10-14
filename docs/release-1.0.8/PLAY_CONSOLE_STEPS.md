# Atcha HS — Play Console steps for Selman (in order)

Everything below is manual by design (money, accounts, publishing). The build,
the listings, the legal pages and the graphics are ready; this is the order to
do the rest. Estimated clock time is mostly waiting (identity check, the 14-day
closed test).

## 0. Before you start

- Have ready: a Google account for the developer identity, a card for the
  one-time **US$25** fee, a government ID (Google verifies identity), a phone
  number, a physical address (shown publicly for paid-app/subscription
  developers unless you register as an individual with the address withheld —
  read the prompt).
- Decide the **contact email** for users and put it into the legal site
  (`tool/v108/site/config.json` → `contact_email`, then rebuild the site; today
  it is the placeholder `REPLACE_ME@your-domain`). Use an address that is not
  your personal one.

## 1. Create the developer account  (day 0)

1. https://play.google.com/console/signup → account type **Personal**
   (or Organization if you have a company/D-U-N-S number).
2. Pay the US$25 registration fee, complete the identity verification, verify
   the phone and device when asked. Approval can take a few days.
3. Personal accounts created after Nov 2023 must run a **closed test with at
   least 12 testers opted in for 14 continuous days** before they can apply for
   production (steps 8–9).

## 2. Create the app

Play Console → Create app: name **Atcha HS**, default language Turkish
(tr-TR), App (not game), **Free** (the app is free with an in-app
subscription), accept the declarations.

## 3. Play App Signing (do this at the first upload)

- Choose **Use Play App Signing** when you upload the first bundle. Google keeps
  the app-signing key; the key in `android/key.properties` becomes the **upload
  key**.
- The release APK currently shipped to testers (sideload) is signed with the
  upload key whose SHA-256 begins `AA:81:E6:A0…:69:21`. Google re-signs store
  builds with its own key, so **after the first upload**, copy the *App signing
  key certificate* SHA-256 from Play Console → Test and release → App
  integrity and:
  - add it to the assetlinks file (`site/.well-known/assetlinks.json`,
    `tool/v108/site/config.json` → `extra_sha256` (a list; keep `release_sha256` too, so both fingerprints are in
    the list: upload key for sideloaded builds and the Play signing key), then rebuild the site;
  - add it to Firebase (Project settings → Android app → SHA certificate
    fingerprints) so Google sign-in/FCM keep working on store builds.
- Never lose the upload key. Back up `android/key.properties` and the keystore
  somewhere outside the repo.

## 4. Publish the legal pages (needed before the questionnaires)

The pages live in `site/` (privacy, terms, delete-account, 7 languages).
Play needs **public URLs**.

1. Create a new **public** GitHub repo (e.g. `atcha-legal`), copy the contents of
   `site/` into it, enable Pages (branch `main`, root). The URL becomes
   `https://<user>.github.io/atcha-legal` — the default `base_url` in
   `tool/v108/site/config.json` assumes `mesely.github.io/atcha-legal`; change it
   if different and rebuild: `python3 tool/v108/site/build_site.py`.
2. If you own a domain (`atcha.app` is **not** resolving today, so universal
   invite links and `/.well-known/assetlinks.json` cannot be served from it
   yet), point it to the same pages later and update `base_url`.
3. Put the URLs into: Play Console → App content → **Privacy policy**
   (`…/privacy/en.html`, one URL; the pages link to the other languages) and the
   account-deletion URL (`…/delete/en.html`) in the Data safety form.

## 5. App content questionnaires (all required before any test track)

Play Console → Policy and programs → **App content**. Answers are prepared:

| Item | Answer / source |
|---|---|
| Privacy policy | URL from step 4 |
| App access | `REVIEW_ACCESS.md` (two demo accounts) |
| Ads | **No ads** |
| Content rating | `CONTENT_RATING.md` → **18+** |
| Target audience | **18 and over** only |
| Data safety | `DATA_SAFETY.md` |
| Government / news / health / financial features | None |
| Account deletion | in-app + web page |

## 6. Store listing

Main store listing → fill **tr-TR** (default) and add translations **en-US,
es-419, pt-BR, de-DE, fr-FR, uk**. Text from `docs/release-1.0.8/store/<lang>.json`
(`title`, `short_description`, `full_description`). Graphics:
- App icon 512×512: `store/graphics/icon-512.png`
- Feature graphic 1024×500: `store/graphics/feature-bordo.png` (use the same
  for all languages; `feature-gunes.png` is the light-theme variant)
- Phone screenshots: see `SCREENSHOTS.md` (take them from the signed build;
  never show intimacy-pack content)
Category: Lifestyle (or Social). Contact email = step 0, website = the legal site.

## 7. Subscription products (Monetization → Products → Subscriptions)

1. Needs a **payments profile** (merchant account): tax and bank details — your
   own, entered in Play Console, not by me.
2. Create two subscriptions with these exact **product IDs**:
   `atcha_plus_monthly` and `atcha_plus_yearly`; one base plan each (monthly:
   1 month auto-renewing; yearly: 1 year auto-renewing), prices of your
   choosing, **no free trial** (the app's copy promises none), grace period on
   (the server handles `IN_GRACE_PERIOD`), account hold on.
3. Activate both. The app reads prices from the store; nothing to edit in code.
4. Licence testing: Setup → License testing → add the 12+ testers' Gmail
   addresses and yours so they buy for free.

## 8. Server side of the subscription (see `SUBSCRIPTION_AUDIT.md`)

1. Google Cloud (the project linked to Play): create a **service account**,
   download its JSON key; in Play Console → Users and permissions → invite the
   service account email with **View financial data / Manage orders and
   subscriptions**.
2. Set the secrets (never commit the JSON):
   ```bash
   supabase secrets set GOOGLE_PACKAGE_NAME=app.atcha.atcha \
     GOOGLE_SERVICE_ACCOUNT_JSON="$(cat key.json)" --project-ref <ref>
   ```
3. **RTDN**: Google Cloud Pub/Sub → create topic `atcha-play-rtdn`, add a push
   subscription to `https://<ref>.functions.supabase.co/store-notifications`
   with an OIDC token (audience = that URL); set `GOOGLE_PUBSUB_AUDIENCE` and
   `GOOGLE_PUBSUB_SERVICE_ACCOUNT`; Play Console → Monetization setup → Real-time
   developer notifications → topic name → send a test notification.
4. Deploy the functions if not yet: `supabase functions deploy verify-purchase
   store-notifications`.

## 9. Closed test (the 14-day clock)

1. Test and release → **Testing → Closed testing** → create a track → upload
   `~/Desktop/son/Atcha-HS-1.0.8.aab` (the release bundle).
2. Add **at least 12 testers** (Gmail accounts) via an email list; share the
   opt-in link; they must accept and keep it installed. Use friends/family; ask
   them to open it now and then.
3. Send for review (first review can take a few days).
4. Keep the test running **14 days** with ≥ 12 opted-in testers. Fix anything
   they report in 1.0.9.

## 10. Production

After 14 days: Dashboard → "Apply for production" → answer the short
questionnaire (how you tested, what feedback you got) → wait for approval →
create the production release (same bundle or a newer versionCode) → roll out
(start with a staged %).

## Things that will block you if skipped

- No public privacy URL / no deletion URL → the Data safety form cannot be sent.
- Contact email still `REPLACE_ME@…` → pages must be rebuilt first.
- Product ids typed differently from `atcha_plus_monthly` / `atcha_plus_yearly`
  → purchases return `unknown_product`.
- Forgetting step 3's second fingerprint → Google sign-in fails only on store
  builds.
