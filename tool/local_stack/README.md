# Local stack and end-to-end runs

A Supabase-compatible backend on this machine, plus the three layers of
tests that run against it.

## Portable Docker verification (macOS or Linux)

With Docker running, Node.js and the Supabase CLI on `PATH`, this starts a
separate `atcha-verification` project with real Storage and Edge APIs. It
applies every migration and the seed to a fresh database. The existing
`atcha` Supabase project and its data are preserved.

```sh
tool/local_stack/docker.sh start
export ATCHA_STACK_ENV="$PWD/tool/.stack/docker/env"
(cd backend_test && dart test)

# Backend tests add fixtures. Recreate only the verification project before UI tests.
tool/local_stack/docker.sh start
flutter test test_e2e --concurrency=1

tool/local_stack/docker.sh stop
```

The isolated API uses `127.0.0.1:55321`; Postgres uses `:55322`. Real email
codes are delivered to the dependency-free mail catcher on SMTP `:55325`
and HTTP `:55324`, with JSON messages under `tool/.stack/docker/mail/`.
The catcher binds all local interfaces so Docker can reach
`host.docker.internal`; stop the verification stack when finished.

Runtime state, logs, local keys and copied source all stay in the ignored
`tool/.stack/docker/` directory. The wrapper never inherits an existing
`supabase/functions/.env`; Apple/Google sign-in providers are disabled in
the isolated configuration. Store verification still executes the real
function and refuses with `503 store_not_configured` without credentials.
`SUPABASE_BIN` can select a CLI executable. Run one UI suite at a time on
macOS to avoid CPU contention and request timeouts in Docker.

Startup verifies real OTP delivery and its HTML template, signs in with
the emailed code, queries the Storage API, and checks the authenticated
purchase refusal. Cold-start template loading or edge compilation can
briefly time out; startup retries the complete proof up to three times,
then fails if any required service is still unavailable. Repeat these checks with
`node tool/local_stack/verify.mjs "$ATCHA_STACK_ENV"`; the script restricts
itself to localhost and prints outcomes without exposing keys or codes.

For the web smoke runner below, export the isolated stack's values before
building and launching it:

```sh
set -a
source "$ATCHA_STACK_ENV"
set +a
```

Edge function checks also need Deno on `PATH`:

```sh
cd supabase/functions
deno task check
deno task lint
deno fmt --check
deno task test
```

## The stack

```sh
tool/local_stack/start.sh        # fresh database: migrations + seed, all services
tool/local_stack/start.sh stop   # stop everything
```

| Service | Address | Notes |
|---|---|---|
| Gateway (Kong's role) | `http://127.0.0.1:54321` | `/auth/v1` → GoTrue, `/rest/v1` → PostgREST, `/storage/v1` → Storage API, `/functions/v1` → edge functions; answers CORS for the web build |
| Storage API (optional) | `127.0.0.1:5000` | `supabase/storage-api` from `$STACK_BIN/storage`; files under `tool/.stack/storage/` |
| Edge functions (optional) | `127.0.0.1:8000` | `verify-purchase` under Deno; no store credentials, so it answers 503 `store_not_configured` |
| GoTrue v2.170 | `127.0.0.1:9999` | email codes via SMTP below; password sign-ups autoconfirm |
| PostgREST v12 | `127.0.0.1:3000` | |
| Mail catcher SMTP | `127.0.0.1:54325` | `mail.mjs`, no dependencies |
| Mail catcher HTTP | `http://127.0.0.1:54324` | `/messages?to=`, `/code?to=`, `/templates/<name>.html` |
| Postgres 16 | `127.0.0.1:5432` | database `atcha` |

Keys and URLs land in `tool/.stack/env` (gitignored): `SUPABASE_URL`,
`SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `DATABASE_URL`, `MAIL_URL`,
`MAIL_DIR`, plus `STORAGE_MODE=api|stub` and
`FUNCTIONS_MODE=deno|none`, which say which optional services came up.

### Optional services

- **Storage API.** Put a built `supabase/storage-api` (the Node app from the
  `supabase/storage-api` image's `/app`) in `$STACK_BIN/storage` (default
  `/opt/stack/storage`). On musl/glibc mismatches, rebuild its native module:
  `npm rebuild fs-xattr --nodedir=<node headers>`. `start.sh` runs its
  migrations as the `supabase_storage_admin` role, then applies
  `storage_grants.sql`, then our migrations. Without it, `storage_stub.sql`
  creates just enough of the `storage` schema for the migrations, and
  storage policies are only checked in SQL. The storage tests in
  `backend_test/test/phase4_test.dart`, the avatar tests in
  `backend_test/test/phase5_test.dart` and `test_e2e/memories_test.dart`
  skip themselves when `STORAGE_MODE=stub`. A release run must show
  `STORAGE_MODE=api` and zero skipped tests.
- **Edge functions.** If `deno` is on the `PATH`, `verify-purchase` is served
  under `/functions/v1`. Behind a TLS-intercepting proxy, set
  `DENO_CERT=<ca bundle>`. The purchase E2E test skips itself when
  `FUNCTIONS_MODE=none`.

### Email codes

GoTrue sends real email through SMTP to the catcher, rendered from the same
templates `supabase/config.toml` uses (`supabase/templates/magic_link.html`,
`confirmation.html`, served to GoTrue by the catcher), with 6-digit codes.
Every message is kept as `tool/.stack/mail/<n>.eml` and `<n>.json`
(`to`, `subject`, `code`, `text`, `html`).

```sh
tool/local_stack/latest_code.sh someone@example.com   # waits up to 10 s
curl 'http://127.0.0.1:54324/code?to=someone@example.com'
```

Locally the per-address resend interval is 1 s (production: 60 s); set
`ATCHA_SMTP_MAX_FREQUENCY=60s` before `start.sh` to test the real one.

`start.sh` recreates the database: anything running against the stack at
that moment (another test run, the app) loses its data and sessions.
`backend_test` adds its own fixture content (prompts starting with `T `:
daily items in every format, guides `t_guide_*`, packs `t_*`); restart the
stack before a UI run if you want only the seeded content.

## Layer 1: backend integration and security tests

```sh
tool/local_stack/start.sh && (cd backend_test && dart test)
```

## Layer 2: real-backend Flutter E2E (`test_e2e/`)

The real `AtchaApp` (router, redirects, every repository, the outbox) in a
widget test, talking HTTP to the stack. User A is driven through the UI and
signs in with the code from the mail catcher; partners are second accounts
driven through the API.

```sh
tool/local_stack/start.sh
flutter test test_e2e            # not part of the default `flutter test`
```

| File | Covers |
|---|---|
| `vertical_slice_test.dart` | A: welcome → email code → name → date skipped → invite code → Today (state 0) → answer → locked; B joins with the code on A's screen → connected moment → state 2 → B answers → state 4 → reveal shows both → reaction → B reads it → Biz history. RLS checks: B sees none of A's rows before answering, A's UI never shows B's text before the reveal. |
| `offline_test.dart` | Answer sent offline: honest status, nothing on the server, offline banner; network back → outbox flushes → exactly one row and one request. Queued answer survives an app kill and lands on the next launch. |
| `invite_edges_test.dart` | Unknown, malformed and own codes through "Kodu gir"; an old link and another couple's invite after connecting. |
| `adversary_test.dart` | Double tap on "Gönder", back gesture right after it, offline token refresh, "sign out of all devices" elsewhere, links to another couple's item / a made-up id / a malformed id. |
| `play_test.dart` | Oyna → a prediction game → answer + guess per item in the UI; the partner plays through the API; waiting → results framed as discoveries; one `game_turn` / `game_results` push per round, never per item. |
| `memories_test.dart` | A memory with a photo that carries GPS/EXIF/XMP/comment: created in the UI, the stored object has none of it, the partner downloads it, an outsider is refused; edit; delete (confirmed) queues the file. Important dates added in the UI, seen by the partner, invisible to another couple. |
| `account_test.dart` | O-11 flirty opt-in private until both opt in (UI + every API path); premium as the server's word for the whole couple (partner's subscription unlocks, expiry locks); a purchase `verify-purchase` refuses is never completed; export content and isolation, then the explained, typed unlink closing the space for both; typed account deletion. |

How it works (`test_e2e/support/`): the binding's fake HTTP is switched off;
requests run in the root zone through `SwitchableNetwork`, which can "unplug"
the device (requests go to a closed port, as on a dead network); the app's
Supabase client is a plain `SupabaseClient` with PKCE and in-memory storage,
injected through `supabaseClientProvider`. Native billing is unavailable in
widget tests: the driver injects an unavailable store adapter; the purchase
scenario explicitly supplies transactions and still calls the real server
verifier. No App Store or Play purchase is simulated as a verified success.
`Driver.until` alternates real
time (sockets) with fake-clock frames. Screenshots with the real fonts land
in `test_e2e/screens/` (gitignored). The suite skips itself when
`tool/.stack/env` or the mail catcher is missing.

## Layer 3: web smoke run (Playwright + Chromium)

```sh
tool/local_stack/start.sh
source tool/.stack/env
flutter build web --no-web-resources-cdn \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web &

# Playwright lives outside the repo (or `npm install` in tool/e2e_web/,
# whose node_modules is gitignored):
mkdir -p /tmp/atcha-pw && (cd /tmp/atcha-pw && npm init -y >/dev/null && \
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install playwright@1.56)
PLAYWRIGHT_MODULES=/tmp/atcha-pw/node_modules \
PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers \
SHOTS_DIR=/tmp/atcha-e2e-web \
  node tool/e2e_web/smoke.mjs
```

`--no-web-resources-cdn` bundles CanvasKit; without it the page fetches it
from gstatic.com. The script turns on Flutter's semantics tree and drives
welcome → email → code (read from the mail catcher) → onboarding → invite →
Today, screenshotting each step. It exits non-zero on failure and lists
console errors and failed backend requests.
