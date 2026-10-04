# Release candidate

State of Atcha as a store release, from a release-build audit of this tree
plus the work that followed it. What the repository can do is done;
what needs accounts, keys or hosting outside it is listed as an
**EXTERNAL RELEASE BLOCKER**, never faked.

## Build matrix

| target | in this container | notes |
|---|---|---|
| Web | **builds** (`flutter build web --release`, exit 0) | `main.dart.js` ≈ 5.2 MB (1.5 MB gzip); icon fonts tree-shaken; the anon key is in the bundle (expected), the service-role key is not |
| Android | not buildable here (no Android SDK) | config checked as well-formed; build on a machine with the SDK |
| iOS | not buildable here (needs macOS + Xcode) | plist/entitlements checked with `plistlib` |

Build a release (production values are external):

```sh
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon key> \
  --dart-define=PUSH_ENABLED=true \
  --dart-define=FIREBASE_API_KEY=… --dart-define=FIREBASE_APP_ID=<android app id> \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=… --dart-define=FIREBASE_PROJECT_ID=…
# iOS: flutter build ipa with the same defines and the iOS FIREBASE_APP_ID.
# Optional: PRIVACY_POLICY_URL, TERMS_URL (default https://atcha.app/privacy, /terms),
# AUTH_APPLE_ENABLED / AUTH_GOOGLE_ENABLED when those providers are set up.
```

Without the Supabase defines the app shows a configuration screen; without
the Firebase defines (or platform config files) push reports itself
unavailable. Nothing falls back to made-up credentials.

## Done in the repository

- **Identity**: `app.atcha.atcha` on both platforms (it cannot change after
  the first upload); display name "Atcha"; version from `pubspec.yaml`
  (`1.0.0+1`).
- **Icons and splash**: `tool/brand/make_icons.py` draws the two-circle
  mark on the BORDO world and writes every launcher icon (Android legacy,
  adaptive and monochrome; the full iOS set, opaque; web favicon, 192,
  512, maskable). The splash is wine `#360B1A` with the mark on Android
  (including the Android 12 splash API) and iOS: no white flash.
- **Android**: INTERNET declared; backups off and data-extraction rules
  keep the encrypted session out of cloud backups and device transfers
  (it can't be decrypted elsewhere); `atcha://auth/callback` returns from
  OAuth and email links; verified App Links for `https://atcha.app/i/`;
  release signing reads `android/key.properties` (gitignored) when present.
- **iOS**: Turkish purpose strings for the photo library, camera and
  microphone; `CFBundleLocalizations` tr/en; non-exempt encryption false;
  `remote-notification` background mode; entitlements for push
  (`aps-environment`) and `applinks:atcha.app`; iPhone portrait only.
- **Orientation**: phones are locked upright at startup on every platform
  (the layouts are designed in portrait); tablets and desktop rotate.
- **Push**: `PUSH_ENABLED` plus either the four `FIREBASE_*` defines or
  the platform config files; otherwise `UnavailablePushService` (no fake
  token, the server's push-dispatch also refuses without its key).
- **Legal**: Privacy Policy and Terms of Use links on the paywall (with the
  auto-renew terms, restore and manage), the sign-in screen and Settings.
- **Web**: `lang="tr"`, names, wine theme color.
- **Store ids in `.env.example`** match the app (`app.atcha.atcha`).

## EXTERNAL RELEASE BLOCKERS

Each needs an account, a key or hosting outside this repository. The code
fails closed without them.

| blocker | what is missing | what the app/server does meanwhile |
|---|---|---|
| **Store signing** | Android upload keystore + Play App Signing; Apple team, distribution certificate, profiles with Push, Associated Domains, IAP | release builds fall back to the debug key (stores reject them); iOS can't be archived |
| **Hosted production Supabase** | the project; migrations and seed applied; the four functions deployed; `CRON_SECRET` and the vault secrets `atcha_functions_url`, `atcha_cron_secret`; custom SMTP for the sign-in code email; auth redirect URLs; signup rate limit or CAPTCHA | without defines the app shows its config screen; cron functions return 503 |
| **Apple purchase validation** | subscriptions `atcha_premium_monthly` / `atcha_premium_yearly`; the In-App Purchase key (`APPLE_ISSUER_ID`, `APPLE_KEY_ID`, `APPLE_PRIVATE_KEY`, `APPLE_BUNDLE_ID`); App Store Server Notifications V2 → `store-notifications` | `verify-purchase` returns 503 `store_not_configured`; no premium is granted and the transaction is not finished, so StoreKit re-delivers it |
| **Google Play validation** | the products; `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_PACKAGE_NAME`; an RTDN Pub/Sub push subscription (`GOOGLE_PUBSUB_AUDIENCE`) | same 503; the purchase is not acknowledged (Play refunds it after 3 days) |
| **FCM** | a Firebase project; the per-platform app ids (defines) or config files; `FCM_SERVICE_ACCOUNT_JSON` on the server | push unavailable in the app; `push-dispatch` returns 503 before touching the outbox |
| **APNs** | an APNs auth key uploaded to Firebase; Push capability on the App ID | no pushes on iOS |
| **atcha.app hosting** | `/.well-known/assetlinks.json` (release SHA-256), `apple-app-site-association`, the privacy and terms pages, Play's account-deletion web URL | invite links open in the browser; legal links open pages that don't exist yet |
| **OAuth providers** (only if enabled) | Apple / Google credentials in Supabase | the buttons are hidden unless `AUTH_*_ENABLED` |
| **Store metadata** | App Privacy labels and Play Data Safety (email, user content and photos, first-party product analytics, purchases), age rating, store screenshots, review notes with two paired demo accounts | — |

## Security and privacy rules (unchanged by any visual work)

The private flirty-consent model (the partner only learns whether consent
is mutual), relationship scoping, storage isolation, signed memory-photo
URLs, metadata stripping, export isolation, server-side purchase
verification, queued launch purchases, premium refresh, notification
routing, the unlink safeguard (type **kaldır**) and the delete-account
safeguard (type **sil**) are enforced in the backend and covered by the
backend, Deno and E2E suites. No UI simplification weakened a backend
rule.

## Art library status

The 56 bespoke images are not in the repository yet (they live on the
designer's machine; `tool/assets/push_asset_sources.sh` brings them in).
The pipeline, registry, widgets, tests and fallback wiring are in place
(`docs/asset-integration.md`); every wired screen shows its previous art
until the files are built.

## Verification

_Filled in by the final verification run; see PROGRESS.md._
