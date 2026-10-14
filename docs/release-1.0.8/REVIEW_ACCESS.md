# Atcha HS 1.0.8 — reviewer access (Play "App access")

Google (and later Apple) reviewers cannot receive an email code, so the app has
a **guarded review sign-in** for exactly two disposable demo accounts. It is not
a back door: it is off until two server secrets exist, only accepts the emails
in `REVIEW_ACCOUNTS`, and removing the secrets turns it off again.

## How it works

- Edge function `review-login` (`supabase/functions/review-login`,
  `verify_jwt = false`): `POST { email, passphrase }`.
  - `503 not_configured` when the secrets are missing (the default, today).
  - `401 unauthorized` for any wrong email or passphrase (same answer, constant
    time comparison of the SHA-256 of the passphrase).
  - `429` after 8 tries in 10 minutes from one place.
  - `200 { token_hash, type: 'magiclink' }` for a listed account with the right
    passphrase; the app exchanges it with `verifyOTP`. The token is single use.
- On the sign-in screen, under the legal links, there is a small
  "Store review sign-in" text button. It opens a passphrase field for the email
  already typed in the form. It is in release builds, but does nothing without
  the server secrets (the server answers 503, the app shows a plain error).
- Nothing is stored in the repository: the passphrase and the two emails live
  only as Supabase secrets and in the Play Console "App access" box.

## What Selman does (once, before the closed-test submission)

Everything here uses real accounts and secrets, so it is deliberately manual.

1. Create **two demo users** in Supabase Auth (Dashboard → Authentication →
   Users → "Add user", auto-confirm), e.g. `review.a@<your-domain>` and
   `review.b@<your-domain>` (any two inbox-less addresses you control).
2. Sign in as each once from a test phone/emulator so the profile exists, make
   them a couple (invite flow) and answer a few things so the reviewer sees real
   screens. Do **not** use your own account or Hilal's.
3. Pick a long random passphrase (≥ 20 characters). Compute its hash locally:
   ```bash
   printf '%s' 'THE-PASSPHRASE' | shasum -a 256 | cut -d' ' -f1
   ```
4. Set the secrets (never commit them):
   ```bash
   supabase secrets set REVIEW_ACCOUNTS='review.a@…,review.b@…' \
     REVIEW_PASSPHRASE_SHA256='<hash from step 3>' --project-ref <ref>
   supabase functions deploy review-login --project-ref <ref>
   ```
5. Put in Play Console → App content → **App access** → "All or some
   functionality is restricted":
   - Instructions: *"On the sign-in screen, type the account email, scroll to
     the bottom and tap 'Store review sign-in', enter the passphrase and tap
     'Sign in'. The two demo accounts are already paired; use review.a first.
     No email code is needed."* (The button label is localized; in English it
     reads "Store review sign-in".)
   - The two emails and the passphrase.
6. After approval (or if the passphrase leaks) rotate: change the passphrase
   hash, or run `supabase secrets unset REVIEW_ACCOUNTS REVIEW_PASSPHRASE_SHA256`
   to turn the sign-in off. Delete the two demo users when no longer needed.

## Test coverage

`supabase/functions/review-login/handler_test.ts` (Deno): unconfigured → 503,
wrong passphrase / unlisted email / missing token → 401, rate limit → 429,
success → token, no secret in logs. `test/features/auth/sign_in_flow_test.dart`
covers the client side.
