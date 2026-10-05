# Production deploy: hosted Supabase + private-test clients

Atcha is Supabase-native. Production is **Flutter clients → one hosted
Supabase project** (Postgres, Auth, Storage, Realtime, RPC, Edge Functions),
deployed from `supabase/`. There is no second backend.

## MVP scope: what is required now, what can wait

For the first private MVP (two people, two devices, one shared space):

| | required now | can wait |
|---|---|---|
| Hosted project, migrations + content seed | ✔ | |
| Auth: email OTP (6-digit code), custom SMTP, OTP templates | ✔ | |
| Storage buckets (`couple-media`, `avatars`, private, created by migrations) | ✔ | |
| Edge functions deployed | ✔ (`verify-purchase` refuses safely) | store credentials |
| Apple / Google purchases | | ✔ the paywall shows "store unavailable" and its button is disabled; `verify-purchase` answers 503; no entitlement is ever granted |
| FCM / APNs push | | ✔ off unless built with `PUSH_ENABLED=true` |
| Sign in with Apple / Google | | ✔ hidden unless built with `AUTH_APPLE_ENABLED` / `AUTH_GOOGLE_ENABLED` |
| `CRON_SECRET` + Vault (scheduled push, media cleanup) | | ✔ jobs are no-ops until both Vault secrets exist |
| Store signing key, store listings, atcha.app pages | | ✔ |

## 1. Create the project (dashboard, you)

1. supabase.com → New project. Region close to the couple (e.g. `eu-central-1`).
2. Save the **database password** in your password manager.
3. Note the **project ref** (20 letters in the project URL).

## 2. Deploy the backend (your terminal)

```sh
supabase login
tool/deploy/supabase_production.sh <project-ref>
```

It links the project, shows a dry run, applies all migrations with
`--include-seed` (the content catalog: game types, packs, daily questions;
the app is empty without it), and deploys `verify-purchase`,
`store-notifications`, `push-dispatch` and `media-janitor` (JWT verification
per `supabase/config.toml`: on for `verify-purchase`, off for the three
server-called ones, which check their own secrets). It asks before each
change. It never runs `supabase config push`: the local `config.toml` is a
development config.

Secrets: only `CRON_SECRET` is offered (optional for the MVP). Store and
FCM credentials go in later with `supabase secrets set --env-file …`
(template: `supabase/functions/.env.example`). `SUPABASE_URL`,
`SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` are injected by
Supabase into functions automatically; never set or ship them yourself.

## 3. Auth (dashboard → Authentication)

The app signs in with a **6-digit email code** (`signInWithOtp` +
`verifyOTP(type: email)`), not a link. Hosted defaults must be changed:

- **Sign In / Providers → Email**: enabled; "Confirm email" on; email OTP
  length **6**; OTP expiry 3600 s.
- **Emails → SMTP Settings: custom SMTP is required.** Supabase's built-in
  sender only delivers to members of your Supabase organization and is
  heavily rate-limited, so your partner would never get a code. Any SMTP
  provider works (Resend, Postmark, Brevo, SES, or a Gmail app password).
  Sender e.g. `ATCHA <giris@yourdomain>`.
- **Emails → Templates**: both **Confirm signup** and **Magic Link** must
  show the code. Paste `supabase/templates/confirmation.html` and
  `supabase/templates/magic_link.html` (they use `{{ .Token }}`). Subjects:
  "ATCHA doğrulama kodun", "ATCHA giriş kodun".
- **URL Configuration**: Site URL `atcha://auth`; Redirect URLs
  `atcha://auth/callback`, `atcha://auth`, and your web origin if you host
  the web build (e.g. `https://atcha-web.pages.dev/**`).
- **Rate limits**: the defaults are fine for two people.
- Apple / Google providers: leave disabled for the MVP.

## 4. Verify the hosted project

```sh
cp tool/deploy/client.env.example tool/deploy/client.env   # fill URL + anon key
SUPABASE_SERVICE_ROLE_KEY=<from dashboard, this shell only> \
  node tool/deploy/hosted_smoke.mjs tool/deploy/client.env
```

Creates two confirmed throwaway users, checks that anon cannot call RPCs,
`get_session_state`, `save_onboarding_couple` → `create_invite` →
`preview_invite` → `accept_invite`, `complete_onboarding` by both (the
joiner without a date), that **both** read the inviter's
`relationship_start`, that Today gives them one shared question (proves the
seed), then deletes both users. The service-role key is read from the
environment for that run only. Storage policies and RLS are covered by
the backend suite against the same migrations (`backend_test/`).

## 5. Build the clients

```sh
tool/deploy/build_clients.sh apk    # build/app/outputs/flutter-apk/app-release.apk
tool/deploy/build_clients.sh web    # build/web
```

Only `SUPABASE_URL` and the anon/publishable key are compiled in; the script
refuses `sb_secret_…` keys, JWTs with `role: service_role`, and `http://`.

### Android signing

Without `android/key.properties` the release APK is signed with the debug
key: fine for sideloading to your two phones. For a stable key (needed
before Play, and so updates install over each other), create one yourself
and keep it outside the repository:

```sh
keytool -genkeypair -v -keystore ~/keys/atcha-upload.jks -alias atcha \
  -keyalg RSA -keysize 2048 -validity 10000
```

then `android/key.properties` (gitignored):

```
storeFile=/Users/<you>/keys/atcha-upload.jks
storePassword=…
keyAlias=atcha
keyPassword=…
```

Switching from the debug-signed APK to this key needs one uninstall on
each phone.

### Install and the two-device check

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

(or send the APK to the phone and allow "install unknown apps"). Then:
A: Başla → email code → name → date → share the code. B: Davet kodum var
→ email code → name → enter A's code → Katıl → "N gündür birliktesiniz"
with A's date. Both: Today, answer, reveal, Memories, kill and relaunch
(the session persists).

## iOS: TestFlight (Selman's iPhone)

State of this repository: bundle id `app.atcha.atcha`, iOS 15.0 minimum,
automatic signing with no Team set yet, entitlements for Push
(`aps-environment`) and Associated Domains (`applinks:atcha.app`),
`ITSAppUsesNonExemptEncryption = false`, version from `pubspec.yaml`
(`1.0.0+1`). The Podfile is generated by Flutter on the first iOS build.

Requirements: full Xcode (not only the Command Line Tools), an **Apple
Developer Program** membership (paid; TestFlight needs it), and an App Store
Connect app record for `app.atcha.atcha`.

1. Install Xcode from the App Store, open it once (accept the license, let it
   install components), then:
   `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
   and `sudo xcodebuild -runFirstLaunch`. Check: `xcodebuild -version`.
2. developer.apple.com → Identifiers → App ID `app.atcha.atcha` (Xcode's
   automatic signing can create it). App Store Connect → My Apps → **+ New
   App**: iOS, name "Atcha", bundle id `app.atcha.atcha`, SKU `atcha-ios`.
3. `open ios/Runner.xcworkspace` → Runner target → Signing & Capabilities →
   Team: your team. Keep "Automatically manage signing".
4. Build: `tool/deploy/build_clients.sh ipa` (same client.env, same guards),
   or by hand with the same defines: `flutter build ipa --release
   --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…`.
5. Upload: open `build/ios/archive/Runner.xcarchive` (Xcode Organizer) →
   Distribute App → App Store Connect → Upload.
6. App Store Connect → the app → TestFlight → Internal Testing → **+** group
   "Ekip", add Selman's Apple ID (must be a user on the team), select the
   build once it has processed.
7. On the iPhone: install **TestFlight** from the App Store, accept the
   invite (email), Install.

## Web

`tool/deploy/build_clients.sh web` builds `build/web` against the same
project. Host it on any static HTTPS host (Cloudflare Pages, Netlify,
Vercel, Supabase Storage is not suitable for SPA routing) and add the
origin to the Auth redirect URLs. Web is a testing surface for the MVP, not
a blocker.

## macOS

The repository has no `macos/` Flutter target, and this machine's Xcode
installation is incomplete, so there is no native Mac app. On a Mac, use
the web build. A native target (`flutter create --platforms=macos .`, keychain
entitlements for `flutter_secure_storage`, network client entitlement,
signing) is post-MVP.

## Later migrations (production is live)

Production holds real couples: never reset it, never edit a migration that
is already deployed. A change ships as a new migration, pushed alone:

```sh
supabase db push --linked --dry-run   # must list only the new files
supabase db push --linked             # no --include-seed
```

Auth (SMTP, templates, OTP, providers, redirect URLs) is configured in the
dashboard and is not part of this; do not `supabase config push`.

## Private-beta Premium (manual entitlements)

Premium belongs to the couple: one active row in `purchases` for either
current member opens it for both (`couple_is_premium`, `my_entitlement`).
Leaving the couple ends the former partner's access; the row stays with
its owner. For testers there is a `manual` platform the store functions
never touch, granted and revoked with SQL (SQL editor, or the Management
API `database/query` endpoint). Find the user id in Authentication → Users.

Grant (idempotent):

```sql
insert into public.purchases
  (user_id, platform, product_id, store_ref, status, auto_renewing, environment)
values
  ('<user uuid>', 'manual', 'atcha_private_beta', 'private_beta:<user uuid>',
   'active', false, 'production')
on conflict (platform, store_ref) do update
  set status = 'active', expires_at = null;
```

Check:

```sql
select p.status, public.couple_is_premium(m.couple_id) as couple_premium
from public.purchases p
join public.couple_members m on m.user_id = p.user_id and m.left_at is null
where p.store_ref = 'private_beta:<user uuid>';
```

Revoke:

```sql
update public.purchases set status = 'revoked'
where platform = 'manual' and store_ref = 'private_beta:<user uuid>';
```

In the app a manual grant reads "Özel beta erişimi" and offers no
"Aboneliği yönet" (there is no store subscription behind it).
