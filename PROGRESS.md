# ATCHA — progress checkpoint

_Last updated: 2026-10-01. Branch: `claude/determined-maxwell-fzslsj`._
The full brief is in `prompt.md`. Binding contracts: `docs/architecture.md`, `docs/design-system.md`, `docs/research/synthesis.md`.

## Phase status

| Phase | Status |
|---|---|
| 1. Discovery: 23 reference screenshots analysed (Paired/Agapé/Between), synthesis written | **Done** |
| 2a. Backend: schema, RLS, RPCs, storage policies, seed content, edge functions, local test stack, security tests | **Done** |
| 2b. Flutter foundation: tokens, theme, full component library, l10n, core infra, router shell, golden harness | **Done** |
| 3. Vertical slice: welcome → auth → onboarding → invite/join → Today → answer → locked → reveal → reaction → history | **Next (not started)** |
| 4. Expansion: games/prediction UI, Us timeline, memories, insights, dates, premium, notifications, settings | Not started |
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
| Backend integration + security | `tool/local_stack/start.sh && (cd backend_test && dart test)` | **137 passed, 0 failed**, with and without the seed. The first run found 17 failures against the original migrations; all were fixed (log in `docs/security-test-report.md`). |
| Edge functions | `cd supabase/functions && deno task test` | **85 passed, 0 failed**. `deno check`, `deno lint` and `deno fmt --check` are clean. Store/FCM calls are mocked; nothing was run against real Apple/Google/FCM. |
| Flutter | `flutter test` | **131 passed**, including 39 golden comparisons |
| Flutter analyzer | `flutter analyze` | **No issues found**. Re-verified at checkpoint time. |
| Seed | `psql … -f supabase/seed.sql`, applied twice | Applies cleanly and is idempotent; the self-check block passes |

## Known issues / open items

- **Security items still open** (details in `docs/security-test-report.md`):
  - O-1: `normalize_invite_code` maps 0/1 to O/I, which are not in the code alphabet. It should map to nothing useful or be removed.
  - O-3: hosted GoTrue needs signup rate limits or CAPTCHA, because the invite rate limit is per account.
  - O-5: `track` has no rate limit.
  - O-6: `relationship_start` can be set directly, skipping the future-date check (add a trigger).
  - O-9: `open_count` is 0 on a day with no daily item.
- **Product decision pending (O-2):** when a user joins a partner, their solo-space memories are dropped; only today's answer carries over.
- **Storage policies** are tested in SQL only, because the local stack has no Storage API.
- **Visual weaknesses** flagged by the foundation agent:
  - Hidden-answer bars are faint.
  - The segmented control looks slightly Material.
  - 56 dp pills are heavy inside cards; use `compact` or tertiary there.
  - The "Oyna" dice icon is generic.
  - The Welcome screen needs a brand moment (couple mark forming).
  - The light scrim reads flat grey.
  - Dark accent `#C0566A` leans pink.
- **Not set up yet:** iOS Associated Domains entitlement, launcher icon, splash, Firebase client init for push, and `in_app_purchase` client integration.
- **External credentials missing** (documented, not invented): Supabase project URL/keys, Apple/Google sign-in, App Store / Play subscription products and API keys, FCM service account, `CRON_SECRET` + vault secrets.
- **Test fixture:** `supabase/functions/_shared/testing/fixtures/openssl_leaf_TEST_ONLY.p8` is a throwaway test key; secret scanners may flag it.
- **Client note:** hide pack `gunluk` (daily-only) from Play pack lists, because `start_game` would return `no_content`.

## Exact next steps

1. **Start the local stack** with `tool/local_stack/start.sh`. The app runs against it via `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…`, using the values in `tool/.stack/env`.
2. **Phase 3 vertical slice.** Build it in `lib/features/`, replacing `lib/app/placeholder_screens.dart`. Steps:
   1. `auth`: email OTP, plus Apple/Google OAuth buttons through Supabase.
   2. `onboarding`: name → start date → connect, with time-to-value under 90 s.
   3. `couple`: create, share, cancel and preview invites; accept with every error state; `/join/:code` deep link.
   4. `today`: the 7-state hero card from synthesis §4, driven by `get_today`.
   5. `question`: answer composer for text/choice/scale, submitted through the Outbox with a `client_id`.
   6. Locked state, then the reveal using `RevealPair` with `mark_opened`, then `ReactionBar` calling `react`.
   7. History via `timeline`, and `open_items`.
   8. Router redirect driven by `get_session_state`.
3. **Render and critique.** Golden screenshots of every slice screen at small/standard/large sizes, light/dark and 2× text. Run Visual Critic and HCI Critic agents on the actual PNGs; fix and re-render.
4. **End to end on web.** Build the web app and drive it with Playwright Chromium against the local stack, two users, through the full invite → answer → reveal flow.
5. **Phase 4.** Fan out feature agents (play/prediction, us/timeline + insights, memories with image_picker + compression + storage upload, dates, premium with `in_app_purchase` → `verify-purchase`, notifications, settings/export/unlink/delete).
6. **Close the open security items** O-1, O-6 and O-9, and decide O-2.
7. **Phases 5–6.** Polish, accessibility and performance passes, then independent final audits.
