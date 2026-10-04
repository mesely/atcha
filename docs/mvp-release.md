# Atcha — launchable MVP

Scope decision (2026-10-04): ship a stable, coherent, test-backed MVP
instead of chasing a perfect release candidate. Nothing finished was
thrown away; the full-RC work that remains is listed under "Post-MVP
backlog". Detailed references stay where they were:
`docs/release-candidate.md` (store configuration and the external blocker
table), `docs/design-system.md`, `docs/asset-integration.md`.

## Build

| | |
|---|---|
| Branch | `claude/funny-davinci-32y33k` (mirrored on `claude/nice-lovelace-vu3r0g`) |
| Final commit | see `git log -1` on the branch; the verification below ran on `1501ebd` |
| Toolchain | Flutter 3.47.5 / Dart 3.13.4, Deno 2.9.6, Postgres 16, GoTrue v2.170.0, PostgREST v12.2.3, Storage API v1.19.3 |

## Verified core flows

| flow | evidence |
|---|---|
| Auth: sign in, email code, error/retry | widget + golden tests; E2E vertical slice; web smoke (real GoTrue, code from the mail catcher) |
| Partner connection: invite, enter code, join, already connected, connected moment | couple/onboarding tests; E2E invite edges; screenshot states on 3 devices × 2 themes |
| Today: question → answer → sealed → waiting → partner answered → reveal → reaction/save | today/question tests; E2E vertical slice; screenshot states |
| Play: hub, seven families, round flow, flagship "Beni Ne Kadar Tanıyorsun?" | play/rounds tests; E2E play; 190 round shots per theme |
| Premium: paywall, purchase pending/error/success, restore, entitlement from either partner | premium tests; E2E (the real `verify-purchase` refuses with 503 without store credentials; no premium is granted) |
| Memories: create, view, photo failure + retry | memories tests (incl. the fast-save race); E2E with the real Storage API |
| Settings/account: appearance, notifications, export, unlink (type *kaldır*), delete (type *sil*) | settings tests; backend + E2E account suites |

## Test results (actual)

| check | result (on `1501ebd`) |
|---|---|
| `flutter analyze` | no issues |
| `flutter test` | **886 passed**, 0 failed |
| Backend (`backend_test`, Storage API mode, Deno functions) | **227 passed**, 0 skipped |
| Deno (`supabase/functions`) | check, lint, fmt clean; **86 passed** |
| E2E (`test_e2e`, fresh seeded stack) | **17 passed** |
| Web release build | ok, `main.dart.js` 5.2 MB; service-role key not in the bundle |
| Web smoke (Playwright, Chromium) | **PASS**: welcome → email code → onboarding → Today |
| Android / iOS builds | not possible here (no Android SDK, no macOS); config checked in `docs/release-candidate.md` |

## Device QA (MVP matrix)

Small Android (360×780), iPhone 15 (393×852), web desktop (1440×900);
BORDO and GÜNEŞ; surfaces auth, onboarding, couple, today, answer, play,
rounds, premium, memories, settings.

| theme | surfaces | shots | failed | timed out |
|---|---|---|---|---|
| BORDO | 10/10 ok | 740 | 0 | 0 |
| GÜNEŞ | 10/10 ok | 740 | 0 | 0 |

An overflow or layout exception fails a shot, so "0 failed" means no
overflow on any of them. The full five-device × all-surface sweep is
post-MVP.

## Accessibility (2× text)

Fixed (each verified by a 2× render, most with a regression test in
`test/design/large_text_layout_test.dart`):

- Play guide shelf (content-sized instead of a fixed estimate), invite
  code row, Memories month divider and header, guide timer (the time no
  longer wraps out of its ring), date-idea sheet (now scrolls; its save
  action was unreachable), date-kind picker, would-you-rather halves and
  revealed short picks (stack at large text), family grid (one per row).
- Core titles never break inside a word: the Today prompt, the answer
  screen question, the guide intro and the featured game ease their
  display scale back (never below 1×) until the longest word fits
  (`AtchaType.wordSafeDisplayScaler`, plain `TextPainter` measuring).
- Today's sealed line puts *Düzenle* under it at large text.

Status: the 2× pass on iPhone 15 + 360 pt Android ran on every surface;
after the fixes there is no overflow and no unreachable action. Known
non-blocking: some secondary states still wrap awkwardly at 2×, and
scrolled content is cut on a straight line at pinned bottom actions
(see backlog). 1× layouts are unchanged (all goldens at 1× that changed
were reviewed).

## Artwork

The eight MVP pairs are live in both themes (selection, processing and
placement: `docs/asset-integration.md` → Status; per-ID record:
`docs/final-asset-selection.md`):

| pair | where |
|---|---|
| #37/38 Welcome | welcome story page 1 |
| #43/44 Invite / connect | connect screen, onboarding invite, solo invites, join preview |
| #11/12 Daily question | Today, question face, before both answered |
| #3/4 Waiting / sealed | Today, your answer sealed |
| #5/6 Reveal | Today, ready to open; welcome story page 3 |
| #35/36 Know Your Partner | Play featured game |
| #55/56 Atcha Plus hero | paywall, Premium active |
| #9/10 Empty memories | Memories empty |

The other 40 images are post-MVP (fallbacks render meanwhile).

## Hosted backend and clients

`docs/production-deploy.md`: required-now vs can-wait, the hosted deploy
(`tool/deploy/supabase_production.sh`), Auth (custom SMTP and the OTP code
templates are required), the hosted smoke test, and the guarded APK/web
builds (`tool/deploy/build_clients.sh`). Purchases stay disabled without
store credentials (the paywall shows the store as unavailable and grants
nothing).

## Independent visual critic (one pass)

No P0 in either theme. P1s:

| finding | outcome |
|---|---|
| Free-limit game state: "Başla" still primary, "Premium'a bak" floating | **fixed**: the way forward is the single primary action |
| BORDO tab bar washes grey over cream cards (reveal), low-contrast labels | **fixed**: wine backing on the dark world |
| Content cut on a straight line at pinned bottom actions (paywall benefits, invite code card, game topic picker, ask composer) | deferred: a scrim was tried and made a visible seam; the right fix is content scrolling under the footer with a fade, a shared-layout change |
| Web: progress bar full-width over a narrow column; Today vs Play column widths differ; floating tab bar over tile text | deferred (web is secondary for MVP) |

## Release hygiene

- No `localhost` or debug prints in `lib/`; no service-role key in the
  web bundle (checked against the stack's key); without Supabase defines
  the app shows its configuration screen.
- Purchases are verified server-side only; without store credentials the
  function refuses (503) and no entitlement is granted.

## EXTERNAL RELEASE BLOCKERS

Unchanged from `docs/release-candidate.md`: store signing (Android upload
key, Apple team/certificates/profiles), hosted production Supabase
(project, migrations, functions, cron secret, SMTP, redirect URLs), Apple
and Google purchase validation credentials, FCM + APNs, atcha.app hosting
(assetlinks, AASA, privacy and terms pages, account-deletion URL), store
metadata. Android and iOS builds are not possible in this container (no
SDK / no macOS).

## Post-MVP backlog

- Integrate the remaining 40 bespoke images (other daily faces, game
  families, connected moment, welcome pages 2 and 4, dates/saved/ideas,
  memories hero) and #3/#5 on the answer screen.
- Pinned-footer layouts: let content scroll under the actions with a fade
  (critic P1, paywall first view especially).
- Web: one content width across tabs; progress bar width; tab bar overlap.
- Exhaustive five-device × all-surface sweep in both themes.
- 2× typography on rare secondary states; a shared intrinsic-safe
  word-safe text component if more sites need it.
- Further critic rounds and P2 polish; theme parity on low-priority
  screens; secondary animation/haptics polish.
