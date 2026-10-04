# Local test couple and dev-only instant sign-in

For testing on this machine only: two real accounts that are already a
couple, and a way into either of them without an email code.

| | Selman | Hilal |
|---|---|---|
| email | `slmnylmz2002@gmail.com` | `hilalsayarr5@gmail.com` |
| couple | linked to each other (active) | |
| shared `relationship_start` | 2026-05-31 (the couples row, read by both) | |
| photo | `selman.jpg` (repo root) | `hilal.jpg` (repo root) |

## Use it

```sh
tool/local_stack/docker.sh start          # fresh local stack, seeds the couple
set -a; source tool/.stack/docker/env; set +a
flutter run -d chrome --web-port 8080 \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"
```

On the email screen ("Başla"), either:

* tap **Selman olarak gir** / **Hilal olarak gir** in the DEV box, or
* type one of the two emails and press **Kodu gönder**: it signs in at once,
  no code is sent.

To be both at once, open the second one in another browser (or a private
window): sessions are per browser. Any other email still gets a code
(`curl "http://127.0.0.1:55324/code?to=<email>"`).

Re-seed at any time (idempotent; restores the link, the date and the
photos): `node tool/local_stack/seed_dev_couple.mjs`.
`ATCHA_SKIP_DEV_COUPLE=1 tool/local_stack/docker.sh start` skips it;
`ATCHA_DEV_FORCE_AVATARS=1` re-uploads the photos; `ATCHA_DEV_PHOTOS_DIR`
points at another folder with `selman.jpg` / `hilal.jpg`.

## How the seed works (`tool/local_stack/seed_dev_couple.mjs`)

1. Refuses any backend that is not on this machine.
2. Creates or updates the two accounts through the GoTrue admin API
   (service-role key from the local env file): confirmed, with the local-only
   password. That is the only use of the service-role key.
3. Everything else runs as the two users with the anon key, like the app:
   Selman `complete_onboarding` with 2026-05-31 → `create_invite` → Hilal
   `accept_invite` → both `complete_onboarding`. Then the couple's
   `relationship_start` is set to 2026-05-31 (a member-writable column), so
   it holds even if the two were linked before.
4. Photos: resized to 512 px and stripped of metadata (Python Pillow, like
   the app's photo processor), uploaded to `avatars/<uid>/<random>.jpg`,
   then `profiles.avatar_path` is set: the exact path and policy the app
   uses, so every surface that shows profile photos shows them.
5. Checks that both sessions see the same partner and date.

`docker.sh start` runs it after the stack verifies; a failure there never
fails the stack. The photos are gitignored (personal; never pushed).

## How the dev sign-in is locked (`lib/features/auth/data/dev_sign_in.dart`)

All three must hold:

1. **Debug build.** `kDebugMode` is a compile-time constant, false in
   profile and release, so the shortcut and its UI are compiled out of every
   store and web release build.
2. **Local backend.** `SUPABASE_URL` must be 127.0.0.1, localhost, ::1,
   `*.localhost` or the Android emulator host 10.0.2.2. A debug build
   pointed at a hosted project never offers it.
3. **A local-only password.** `signInWithPassword` with a password that only
   the seed sets, only on the local stack. Hosted accounts sign in with email
   codes and have no such password, so even a modified build opens nothing
   there.

Every call site tests `kDebugMode` itself (the sign-in screen's branch, the
DEV box, and `SupabaseAuthRepository.devSignIn`, which also re-checks the
local backend before it touches the account list). Being a compile-time
constant, it lets the release compiler delete those branches outright:
a release build contains neither the password, the DEV text, nor the two
email addresses. `tool/deploy/build_clients.sh` proves this on every APK and
web build it produces and refuses to finish if any of them is found.

Tests: `test/features/auth/dev_sign_in_test.dart` (locks, both entry paths,
and the default-off behaviour where the same emails get a code like
anyone).
