# Atcha HS 1.0.2 (build 7) — final report

Build 7 (final 1.0.2) = build 6 + Today touch-ups: the daily question title in Inter semibold 18
(was Fraunces Light 24), tighter cards, "Bu soruyu geç" on the progress line, and the three cards fit
on one phone screen without scrolling (test on 393×852 and 360×690). APK 1.0.2 (7), 80,671,465 bytes,
sha256 `8bce6320…c0f7`, same certificate, updates builds 5 and 6 in place. Flutter 721/0/0.
Backend, migrations and Edge Functions unchanged since build 6.


Branch `claude/funny-davinci-32y33k`. Evidence: `docs/release-1.0.2/evidence/build6.json`.

## A. Recovery

- Starting HEAD `70297e9`, equal to upstream. The interrupted session had already committed most of
  the work it described (culture pack incl. `bizim_evde`, G1–G4 tags, `rg_aile_04` retirement,
  skip/"Bu soru neden burada?" migration, R2 rules, flirty-free seed flag): `f158d8d`…`70297e9`.
- Uncommitted at takeover: Atcha+ product ids and paywall copy (store.dart, paywall, l10n, purchases.ts,
  .env.example, one Deno test, account_test) and the failed docs agent's partial output (KVKK inventory,
  billing plan, expert protocol, store listings). `docs/release-1.0.2/deeplinks/` was empty;
  `store/age-rating.md` was referenced but missing.
- Kept, reviewed and finished; nothing reset or discarded. `tool/content/kultur/CRITIC_BRIEF.md` is the
  committed critic brief (tooling doc), not a temp file.

## B. Content

| Item | Status |
|---|---|
| `bizim_evde` | 80 items, `validate_kultur.py` PASS, in production |
| G3 | 257 rows: expected 257, present 257, added 0, remaining 0 (critical: `rg_aile_04` → retired) |
| G4 | 312 rows: expected 312, present 312, added 0, remaining 0 (critical: `rg_kiskanclik_03` → retired) |
| All tags | 985 live rows in g1–g4, 480 culture rows from the pack sources; 0 active rows without risk/construct |
| `text[]` parser | `tool/screenshots/gen_seed_fixtures.py` now parses PostgreSQL array literals (quotes, escapes, NULL, spaces) and `array[...]` constructors properly, rejects malformed input; 21 regression tests (`test_gen_seed_fixtures.py`); audit/fixture output byte-identical |
| Owner example 2 | `k_sn_pr_02` Turkish is the owner's sentence word for word; English aligned with example 1 |
| `build_content.py` | deterministic (two runs, no diff) |

## C. Red/green

`rg_aile_04` and `rg_kiskanclik_03` are inactive (rows kept; old rounds still resolve). `aile` has 10
live red/green items; every red/green pack keeps ≥5 live items; ids `red`/`green` everywhere; no
duplicate complete items (validator). Backend test: retired items never appear in new rounds.

## D. Daily-question features

- Skip / "Bize göre değil": server-authoritative (`skip_daily_question`), once per couple per day, only
  before anyone answered, swaps the item in place for both partners, skipped question never returns.
- **Fixed race:** an answer written for the skipped question (open screen or offline outbox) was stored
  against the replacement. `submit_answer(p_question)` now refuses it with `question_changed`; old
  builds unaffected.
- "Bu soru neden burada?": `question_context` returns construct, follow-up kind, review level and
  evidence; no risk tier, no reviewer unless a real review is recorded.
- R2 rules (report 2): (1) R2 items leave the daily pool; (2) at most one R2 per round, daily or pack.
  Both pinned by backend tests.

## E. Seed / flirty

The fresh chain failed on the seed's own integrity check, which still treated the flirty pack as
premium. Fixed in the seed (no assertion weakened). Flirty is free locally and in production.

## F. Payments

Canonical: `atcha_plus_monthly`, `atcha_plus_yearly` (app). Server also accepts `atcha_premium_*`
(restore compatibility only). Production has no `ATCHA_PRODUCT_IDS` override. Live store validation
is blocked: no Apple/Google store credentials in production, store products not created.

## G. Documentation

| Item | Status |
|---|---|
| Expert protocol `docs/content/uzman-inceleme-protokolu.md` | COMPLETE (no expert review has happened) |
| KVKK inventory `docs/release-1.0.2/kvkk-veri-envanteri.md` | COMPLETE (engineering inventory, not legal advice) |
| Payment test plan `docs/release-1.0.2/billing-test-plan.md` | COMPLETE (live sandbox runs blocked) |
| Store / ASO `docs/release-1.0.2/store/` | COMPLETE (URLs and demo accounts are placeholders) |
| Deep links `docs/release-1.0.2/deeplinks/` | COMPLETE (files ready; publishing on atcha.app blocked) |

## H. Tests

| Suite | Passed | Failed | Skipped |
|---|---|---|---|
| Content validators (validate.py, validate_kultur.py) | 2 | 0 | 0 |
| Seed parser (Python) | 21 | 0 | 0 |
| Flutter unit/widget (`--exclude-tags golden`) | 719 | 0 | 0 |
| Backend (isolated local stack, fresh DB) | 297 | 0 | 6 |
| Edge (Deno) | 90 | 0 | 0 |
| Fresh migration chain + seed | 1 | 0 | 0 |
| Upgrade path on production catalog | 1 | 0 | 0 |
| Hosted smoke (production) | 19 | 0 | 0 |

Skips: 6 backend Storage HTTP tests (stub storage locally; hosted smoke covers real storage).
Goldens are Linux references, not run on this Mac. Five `today` screen-capture scenarios (and the
known `us`/`play` ones) target a removed Today module; they failed before this work (WS13).

## I. Production

7 migrations (`20261009000100`…`000700`) applied after dry run; `verify-purchase` v5,
`store-notifications` v5, `push-dispatch` v8 deployed. Content after: 1,465 questions, 1,463 active,
R3 0, untagged 0, R2 in daily pool 0. Hosted smoke 19/0, smoke accounts left 0.

## J. Data safety

Before → after deploy → after smoke: users, couples, answers, activities/items, messages, reactions,
memories (2), memory_media (15), important dates, purchases (1), notification state all identical.
Storage objects went 16 → 18 with the two smoke photos and back to 16 when `media-janitor` removed
them (09:50 UTC run); deletion queue empty.

## K. APK

`build/app/outputs/flutter-apk/app-release.apk` = `~/Desktop/Atcha-HS-1.0.2.apk`; 1.0.2 (6);
80,671,465 bytes; sha256 `bcfefab1…48ff`; `app.atcha.atcha`; v2-signed with the existing certificate
`aa81e6a0…6921`; Android resources and assets identical to build 5 (name, icon); production URL only;
no server credentials. Same package + same certificate + higher versionCode → installs over build 5
without uninstalling (not tried on a physical device).

## M. Remaining

**Blocking for store release:** Report/Block for user content + Terms/18+ acceptance (Apple 1.2,
Google UGC); store products and store credentials; publishing `assetlinks.json` / AASA on atcha.app;
Apple team id; iOS build (Xcode license); real-device push check; KVKK lawyer review; Supabase region.

**Non-blocking:** paywall eyebrow still says "Atcha Premium" while the product is "Atcha+"; seven
screen-capture scripts target removed UI (WS13); `notification_outbox` and `analytics_events` have no
time-based retention; Play Install Referrer not implemented.

**Not started (PROGRESS plan):** WS4 Birlikte Ritim, WS5 widget, WS9 share cards, WS10 memory value,
WS11 journeys, WS2.4 "Daha cesur sorular" opt-in, WS3.6 emulator push run.
