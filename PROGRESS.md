# ATCHA — progress checkpoint

_Last updated: 2026-10-01. Branch: `claude/determined-maxwell-fzslsj`._
The full brief is in `prompt.md`. Binding contracts: `docs/architecture.md`, `docs/design-system.md`, `docs/research/synthesis.md`.

## Phase status

| Phase | Status |
|---|---|
| 1. Discovery: 23 reference screenshots analysed (Paired/Agapé/Between), synthesis written | **Done** |
| 2a. Backend: schema, RLS, RPCs, storage policies, seed content, edge functions, local test stack, security tests | **Done** |
| 2b. Flutter foundation: tokens, theme, full component library, l10n, core infra, router shell, golden harness | **Done** |
| 3. Vertical slice: welcome → auth → onboarding → invite/join → Today → answer → locked → reveal → reaction → history | **Done**. Verified end to end against the real local backend |
| 4. Expansion: games/prediction UI, memories, important dates, date ideas, premium, notifications, settings | **In progress**: 3 feature agents running (play+ideas, memories+dates, premium+settings+notifications) |
| 5–6. Polish, critic loops on rendered screens, final independent audits | Not started |

## Important decisions

- **Backend: Supabase.** Security is enforced in SQL/RLS, never in the client. The couple is the security boundary.
- **One engine for everything two partners answer.** Daily questions and game rounds are both `activities` → `activity_items` → `answers`, with one row per partner holding `value` plus an optional `prediction`.
  - **Reveal rule:** a partner's answer row is visible only once both active members have answered. This is an RLS policy on `answers`. Answers become immutable after reveal.
- **Couple lifecycle:**
  - Every user gets a "solo" couple at first launch, so they can answer before a partner joins.
  - Joining carries over today's answer if both people have the same question.
  - **Unlinking makes the shared space inaccessible to both partners immediately.** This is a lead override of the synthesis, which proposed read-only access. The space is kept 30 days so the same two people can restore it, then purged.
  - Account deletion purges the shared space immediately.
- **Premium:** one partner's verified purchase makes the whole couple premium (`couple_is_premium`). Entitlement is computed server-side only. Purchases are written only by the `verify-purchase` and `store-notifications` edge functions after real Apple/Google verification. There is no fake-success path, and missing credentials return 503.
  - **Free tier:** daily ritual, 2 games/day, 6 free packs (gunluk, eglenceli, romantik, anilar, derin, iletisim), 50 photos.
- **Notifications:** an outbox table feeds the `push-dispatch` edge function, which sends via FCM. Copy is rendered server-side from `kind` plus the partner's first name only, never answer content, and is neutral with no guilt.
- **Navigation:** 3 tabs, **Bugün / Oyna / Biz**. Profile and settings open from the couple mark. Premium is never a tab and never appears in a reveal.
- **Client stack:**
  - Flutter 3.47.5 / Dart 3.13.
  - Riverpod 3 without codegen, go_router 18, supabase_flutter 2.18, gen-l10n with Turkish as the template locale, Lucide icons.
  - Instrument Serif + Instrument Sans, bundled.
  - Session stored in flutter_secure_storage.
- **Visual identity:**
  - Monochrome tokens; accent `#7A1F2E` oxblood, at most one accent element visible at a time.
  - Partners are told apart by position (you first/left, filled avatar), never by colour.
- **Analytics:** first-party `track` RPC with a closed event list and a whitelist of property keys. Content is never sent.

## Files and architecture created

- `supabase/migrations/` — 9 migrations (100 core … 900 jobs). The RPC/JSON contracts are listed in `docs/architecture.md`.
- `supabase/seed.sql` — curated Turkish corpus, idempotent:
  - 7 game types, 16 packs, 426 questions (70 daily, 356 game), 41 date ideas.
  - Ends with a self-check block.
  - Guidelines: `docs/content-guidelines.md`.
- `supabase/functions/` — Deno edge functions `verify-purchase`, `store-notifications`, `push-dispatch`, `media-janitor`, plus `_shared/`. Also `config.toml` and `functions/.env.example`. See `docs/monetization.md`.
- `tool/local_stack/` — local Supabase-compatible stack: Postgres 16 + real GoTrue v2.170 + PostgREST v12.2.3 + a Node gateway on :54321.
  - Start it with `tool/local_stack/start.sh`. It writes its keys to `tool/.stack/env` (gitignored).
  - Docker image pulls are blocked in this sandbox, so `supabase start` is unavailable.
- `backend_test/` — Dart package: integration and adversarial security tests over real HTTP with real JWTs.
- `lib/` — Flutter foundation:
  - `app/` (env, app, router shell, deep links, placeholder screens)
  - `core/` (failure mapping, offline outbox, analytics, Turkish casing, secure session storage, clock, prefs)
  - `design/` (tokens, typography, theme, ~35 components)
  - `l10n/` (tr/en ARB)
- `test/` — unit, widget and golden tests. Goldens are PNGs in `test/goldens/`, rendered with real fonts.
- `android/`, `ios/`, `web/` — platform scaffolds. Android intent filters are set for `https://atcha.app/i/<code>` and `atcha://i/<code>`; the iOS URL scheme is `atcha`.
- `docs/` — `architecture.md`, `design-system.md`, `security.md`, `security-test-report.md`, `monetization.md`, `content-guidelines.md`, and `research/` (paired, agape, between, synthesis).

## Tests already run (results as reported by the runs in this session)

| Suite | Command | Result |
|---|---|---|
| Backend integration + security | `tool/local_stack/start.sh && (cd backend_test && dart test)` | **157 passed, 0 failed**, with and without the seed. Round 1 found 17 failures against the original migrations; rounds 1–2 fixed S-01…S-13 (log in `docs/security-test-report.md`). |
| Edge functions | `cd supabase/functions && deno task test` | **85 passed, 0 failed**. `deno check`, `deno lint` and `deno fmt --check` are clean. Store/FCM calls are mocked; nothing was run against real Apple/Google/FCM. |
| Flutter | `flutter test` | **515 passed** (unit, widget, ~200 goldens), lead-verified after Phase 3 |
| Real-backend E2E | `tool/local_stack/start.sh && flutter test test_e2e` | **9 passed**, lead-verified on a fresh stack. Covers: two users, OTP sign-in via the SMTP catcher, onboarding, invite, answer, sealed partner answer, reveal, reaction, history, offline + restart outbox, invite edge cases, adversarial (double tap, session revoked, foreign item links) |
| Web smoke | `tool/e2e_web/smoke.mjs` (see `tool/local_stack/README.md`) | Pass in Chromium against the local stack (welcome → OTP → onboarding → Today). One web-only input issue open (below) |
| Flutter analyzer | `flutter analyze` | **No issues found**. Re-verified at checkpoint time. |
| Seed | `psql … -f supabase/seed.sql`, applied twice | Applies cleanly and is idempotent; the self-check block passes |

## Known issues / open items

- **Security items:** O-1, O-2 (lead decision: solo memories/photos/dates carry into the shared space; older unrevealed solo answers are discarded), O-5, O-6 and O-9 are closed. S-13 (concurrent join → raw 23505) is fixed. `item_outcome` has `partner_prediction_similarity`. `timeline` takes an `(at, id)` cursor. Details: `docs/security-test-report.md` (round 2).
  - Still open: O-3 (hosted GoTrue needs signup rate limits or CAPTCHA), O-4 (JWT expiry), plus the info items O-7, O-8, O-10 and O-11.
- **Storage policies** are tested in SQL only, because the local stack has no Storage API.
- **Visual:** the foundation-era weaknesses were fixed centrally (hidden-answer bars, segmented control, Oyna icon → puzzle, welcome brand moment, scrim, dark accent `#CC5D62`, invisible accent on the inverse hero). Still open: the CupertinoDatePicker grey selection band; the MediaTile "+N" slab.
- **Phase 3 follow-ups (scheduled for Phase 5 polish):**
  - The "Sen" avatar initial comes from the label, not the user's name.
  - Offline copy differs between Answer ("Çevrimdışı…") and Today ("Bağlantı bekleniyor").
  - Device vs couple timezone: answer screen "BUGÜN" label, closing line and some milestone dates use the device day instead of the couple's day.
  - The own-invite-code message is styled like an error.
  - Web with semantics on: the onboarding name field may ignore typing after the code screen until reload (engine-level).
- **Not set up yet:** iOS Associated Domains entitlement, launcher icon, splash.
- **External credentials missing** (documented, not invented): Supabase project URL/keys, Apple/Google sign-in, App Store / Play subscription products and API keys, FCM service account, `CRON_SECRET` + vault secrets.
- **Test fixture:** `supabase/functions/_shared/testing/fixtures/openssl_leaf_TEST_ONLY.p8` is a throwaway test key; secret scanners may flag it.
- **Client note:** hide pack `gunluk` (daily-only) from Play pack lists, because `start_game` would return `no_content`.

## Exact next steps

1. **Start the local stack** with `tool/local_stack/start.sh`. The app runs against it via `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…`, using the values in `tool/.stack/env`.
2. **Phase 4 (in progress).** Routes and stub screens exist in `lib/app/router.dart`; the entitlement contract is in `lib/features/premium/{domain,data}`. Feature agents own:
   - `lib/features/play` + `dates/date_ideas_*` (migration `…001000_play.sql`)
   - `lib/features/memories` + `dates/important_dates_*` (migration `…001100_memories.sql`)
   - `lib/features/{premium,settings,notifications}` (migration `…001200_settings.sql`, O-11 fix)
   When they report: lead-verify analyze, `flutter test`, backend suite, `flutter test test_e2e`; review the goldens; commit.
3. **Phase 5.** Polish pass including the Phase 3 follow-ups above. Independent Visual, HCI, accessibility, performance, content and security critic agents work on the rendered screens and the code. Also: launcher icon, adaptive icon, splash, iOS associated domains, release docs.
4. **Phase 6.** Independent final audits (product, visual, 7-principle, HCI, architecture, backend, security, privacy, accessibility, performance, localization, monetization, QA, release). Fix blockers and re-audit.
