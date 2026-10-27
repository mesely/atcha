# ATCHA 1.1.0 (build 42) — implementation report

Branch `claude/atcha-1.0.8`. Baseline: the approved design board (`design-v2/ATCHA_1.1_DESIGN_BOARD.html`, commit `2174ea6`), with the product-manager overrides applied where they differ. Status of every inventory item is in [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md) (DONE / PARTIAL / DEFERRED / REJECTED).

Everything below is what is in the repository and what was measured. Where something was **not** observed (a real phone's screen, the real couple's data), it says so.

## 1. What changed

### Version and language
* `1.1.0+42` (`pubspec.yaml`, `lib/core/app_version.dart`).
* **Turkish only** in the UI. `lib/l10n/locale_registry.dart` exposes only `tr`; the other seven ARBs stay on disk (`shelvedAtchaLocales`) and the l10n architecture is untouched. The language row is gone from Settings. Tests that used a second language now iterate the shelved set directly.

### Design system
* **Navigation:** a solid shelf with a stitched edge and a raised paper tab for the active destination, each destination carrying its section hue (daily, play, talk, memories, shared). No blur, no per-frame cost.
* **Layout primitives** (`lib/design/components/`): `BalancedGrid` (a 3-option or odd grid never leaves a half-width orphan; the short last row stretches or centres), `IllustratedPanel` (art / text-safe / CTA-safe regions; the art yields at compact widths, so avatars never sit on text), `ProgressRailCell` (an accumulating vertical rail), `EditorialTile` and `AtchaShape` (primary = medallion, collection = rounded editorial rectangle, deep = larger scene card).
* **Documents:** `docs/design/ATCHA_MOTION.md` (new), `docs/design/ATCHA_ART_BIBLE.md` §17, `docs/design-system.md` "1.1 additions".
* Not done: the board's `AtTape`/`AtFelt`/`AtStage`/`AtPeek` as separate classes. Their jobs (paper, hue, stage, peeking pair) are covered by `PaperCard`, `LoveScene` and `PairBust` and the new primitives.

### Motion
* `AtchaMotion` duration classes (instant 90 / small 160 / standard 260 / major 520 ms) and easing classes (functional / expressive / shared); reduced motion honoured everywhere (cross-fade only, nothing perpetual).
* New or reworked moments, each covered by a widget test or a golden: tab change (`TabStack`: fade + 8 pt rise, tabs keep their state and scroll position), the Today progress rail line accumulating and its dot settling (no checkmark, no confetti), message send (rises once, then rests; reduced motion: simply there), unread dot shrinking away, the Monthly Review path filling and its seal. Reactions use the shared pop (`atchaPop`) beside the bubble. Answer sealed and the mutual reveal keep their 1.0.9 motion. Haptics through `AtchaHaptics`.

### Today
* One curated daily flow of three activities (question, quiz round, game round) on one accumulating **progress rail**; later activities are never demoted to "optional".
* **Mood ("Günün hâli") is gone from the UI**; its history is preserved server-side.
* **Every day carries at least one intimacy/sexuality activity** (curated, tasteful, consent-aware, non-coercive; gated by the existing consent tiers). It is a tested invariant (`tool/v110/verify_today.mjs`: every day of a 60-day horizon, flirty on / off / both partners, free plan included; the daily question carries it when a round cannot).
* Visible topic labels on the Mini Quiz and "O mu bu mu?" rows ("Romantik · 5 soru").
* A closure card ("Bugünün sohbeti") when all three are done; the Monthly Review line appears in its window.

### Removed
KADES, crisis-resource cards, "Hızlı çık", "Tahmin Et" (guessing your partner's answer), mood in the active UI. Settings → Destek ve güvenlik keeps the report flow, the legal text and "bağlantıyı kaldır". The server never stores a new guess (open items stop allowing one); every old answer, verdict and outcome stays readable and exportable (KVKK). What deliberately stays: *Ne Kadar Benziyoruz?* (both answer for themselves), the weekly ranking game (stored as kind `predict` for compatibility), *Bizim Quizimiz* (a memory quiz). A global search finds no active Tahmin flow; `test/features/removed_features_test.dart` and `tool/v110/verify_prediction_retired.mjs` keep it that way.

### Keşfet
Category shape system and a visual-balance pass (topics as medallions, collections as editorial rectangles, deep topics as scene cards); a "Sıradaki adım" card with a selective "Neden bu?" sheet (rules + metadata, not a model); Journeys explain themselves ("Bir konuya birkaç adımda, birlikte. Ara verip sonra devam edebilirsiniz.") and every card has fixed slots for duration and step count; the Bu Ay Biz entry sits at the top in its window, calm, no countdown. Not built: duration filter chips.

### Bu Ay Biz (monthly review)
* Window: the last five days of each month (Europe/Istanbul), plus a quiet two-day grace; tested across 28/29/30/31-day months, the year change and a missed or incomplete previous month (`review_window_test.dart`, `verify_monthly.mjs`).
* Real-life-first: a 37-item pool by modality (hearts 18, choices 7, open 9, one word, two requests written after the talk); no relationship health score, no agreement-based scoring, descriptive outputs only. Answers are sealed until both finish (sealed-until-both, reciprocal disclosure); **"Yaptık"** is independent of the answers; a half and a full seal.
* Outputs: the month's postcard (two words and a scene), **Hatıralarımız** (the deck), and year-screen postcards. Mementos are evidence-aligned and limited to three kinds; there is deliberately no consistency badge (it would read as a streak).
* Backend: `20261028004000_v110_monthly_review.sql` — five RPC-only tables with RLS and no grants, seven RPCs, `export_my_data()` extended by chaining.
* Not done: realtime partner progress (a 20 s poll while waiting), the year-book print/export.

### Konuş, chat and results
* List grammar: avatar left, content centre, **time top-right** on every row (Konuş, inbox, rounds).
* **Topic-first, lightweight future conversation:** "21.00'da konuşalım mı?" — a topic and/or a time, not a task manager (up to three open topics, one per result; the partner is told once; a reminder at the chosen time without doubling the daily one; free plan included).
* Chat: distinct, harmonious, non-gendered bubble tones; reactions grouped (one large emoji, two or three grouped, compact beyond that, bubble width never distorted); the thread opens on the newest message (or at the unread line), a subtle jump-to-latest; unread → read.
* Result screens: the partner faces keep a little more air, vertical position independent of text length, both sides equal; the **chat input is on the result itself** (no "Bu soruyu konuşun" button) and keeps its result context. Weekly and duel results have no chat yet.

### Biz and History
History (Geçmiş) layout is unchanged (approved). Biz leads with the month, drops percentages and zero-metrics (`weekly_screen` shows counts, not grades), keeps upcoming dates, adds Hatıralarımız.

### Avatars and art
91 files in `assets/atcha/cast/` (4.7 MB): 34 couple scenes, 12 expressions, 4 busts, 39 topic medallions, 4 avatars, imported by `tool/v110/art/import_pair.py` with a baked contact shadow. The art is AI-generated (accepted), likeness-matched to the real couple, no third-party logos or copied art. Filenames are stable, so a later illustrator set drops in without code. Not done: the board's ~130 original icons and ~100 paper-cut objects; Phosphor icons and Fluent object PNGs remain (and their licence entries).

### Recommendations
Pareto level: rules over metadata (stage, intimacy tier, recent topics, half-finished topics), explained selectively. No model, no profile, no new analytics except one talk-topic event.

## 2. Performance (iPhone 12, profile build, scripted scroll; fixture data)

| | frames over 16.7 ms | worst raster | 1.0.9 |
|---|---:|---:|---|
| Bugün scroll | 0 of 400 | 3.4 ms | 3 of 398 |
| Keşfet first open | 7 of 31 | 28 ms raster, 12.9 ms build | build once 340 ms |
| Keşfet scroll | 1 of 249 | 27 ms (one frame) | 2 of 219 |
| Konuş scroll | 0 of 398 | 2.7 ms | 1 of 400 |
| Geçmiş first open / scroll | 2 of 31 (52 ms raster once) / 0 of 399 | 52 / 13 ms | 0 of 399 |
| Biz scroll | 2 of 284 | 16.6 ms | 0 of 334 |
| Tab switching | **8 of 491** | 17.5 ms | 0 of 489 |

Reading: scrolling is as smooth as 1.0.9 or smoother, Biz is no longer a raster problem (p90 raster 3.3 ms), and Keşfet's first open no longer builds for 340 ms. **One regression:** tab switching drops a frame (about 17–18 ms) on roughly every other change; it comes from the new cross-fade of a whole page. Geçmiş's first open decodes the photo grid once (one 52 ms raster). Not profiled: a low-end Android device, the real couple's data.

## 3. Tests and checks

Final numbers are under "Results" below. Intentional design changes that updated existing tests: Turkish-only expectations (`app_shell_test`, widget labels, notification body), weekly counts instead of percentages, the month card leading Biz, the safety screen without helplines, the removal of prediction goldens. Goldens regenerated on macOS and reviewed as PNGs: nav, Today, Keşfet, discuss, question, play rounds, Biz, Bu Ay Biz, auth, couple, onboarding, settings, gallery.

Critical invariants that are tested: Monthly Review window logic (28/29/30/31 days, year change, Europe/Istanbul, completed / incomplete previous month); a daily intimacy activity every day; no active Tahmin flow; sealed-until-both for monthly answers and talk topics; `BalancedGrid` never leaves a half-width orphan; the thread opens on the newest message; reduced motion shows no movement.

## 4. Backend

Six forward-only migrations, all verified on PGlite (the whole chain replays) and then **applied to production on 27 Oct 2026 with the owner's go-ahead** (`supabase db push --linked`, no seed): `20261028001000` daily intimacy, `001100` intimacy content, `002000` Tahmin retired, `003000` talk topics for everyone, `003100` talk analytics, `004000` Bu Ay Biz. A dry-run afterwards reports "Remote database is up to date". Nothing is dropped or rewritten; history stays.

## 5. CI

`ci.yml` now runs every PGlite verifier (v105, v108, v109, v109 adult, v109 bonds, v110 today / talk / monthly / prediction-retired) plus the Deno checks (99 tests); format, analyze, tests (goldens skipped on Linux), l10n freshness and the build validation are unchanged.

## 6. Builds

* iPhone 12: Release build `app.atcha.atcha` **1.1.0 (42)** installed over the existing app with `xcrun devicectl` and launched (process alive). A system permission prompt left over from the profile run was on the screen; it needs a tap on the phone.
* Android: signed release APK, package `app.atcha.atcha`, versionName 1.1.0, versionCode 42, v2 signature verified, certificate SHA-256 `aa81e6a0…6921` (the same key as earlier builds), ABIs arm64-v8a and armeabi-v7a (a plugin also ships x86_64 libraries), 74,806,222 bytes. Built by `tool/deploy/build_clients.sh apk`, which also proves the dev-only sign-in is compiled out. File: `~/Desktop/son/Atcha-HS-1.1.0.apk` (the previous APK moved to `~/Desktop/Atcha-eski-apklar/`).

## 7. Honest scorecard (same rubric as DEEP_RESEARCH §10.6)

Paired scores are from the earlier static screenshots and were **not** re-observed. Atcha "b42" scores are my own, from goldens, a simulator run on fixture data and the iPhone profile run; the physical phone's screen was **not** inspected, and the ranges (±6) still apply. The target of 91 was not used to set any number.

| Criterion | Paired | Atcha b41 | Atcha b42 |
|---|---:|---:|---:|
| Pure visual | 70 | 77 | 80 |
| Art direction | 65 | 80 | 83 |
| Composition | 74 | 76 | 80 |
| Hierarchy | 76 | 78 | 80 |
| Typography | 74 | 80 | 80 |
| Colour | 80 | 68 | 74 |
| Imagery | 68 | 74 | 80 |
| Spacing | 70 | 76 | 78 |
| Craftsmanship | 74 | 76 | 77 |
| Brand | 68 | 76 | 80 |
| Human warmth | 66 | 80 | 84 |
| Premium polish | 62 | 74 | 77 |
| Interaction UX (L) | 72 | 76 | 78 |
| IA | 76 | 68 | 73 |
| Discoverability | 72 | 66 | 70 |
| Emotional UX | 68 | 78 | 82 |
| Partner-state UX | 80 | 78 | 82 |
| Accessibility | 60 | 82 | 82 |
| Performance perception (L) | 70 | 74 | 75 |
| **Overall UI/UX** | **70** | **76** | **80** |
| **Product experience** | **76** | **66** | **71** |

Why not higher: the icon and object families are still the old mixed sets (craft and polish), Keşfet's first open and tab switching still drop frames, the real phone UI and real data were not reviewed by me, Paired's breadth and public proof (product experience) are unchanged.

## 8. Known limitations

* Icons (Phosphor / Material) and object art (Fluent PNGs) are not replaced; licence entries stay.
* Tab switching drops about one frame per two changes on an iPhone 12 (profile build).
* Monthly Review: partner progress is polled every 20 s while waiting, not realtime; `ext_03`, `ext_07` and `ctx_07` are never served (no opt-in / engaged / married data yet); `monthly_checkin.dart` (the old hearts check-in) is unmounted but still in the tree, and `v107_lock_test` still imports it.
* The `dokunus` topic shares the `yakinlik` medallion.
* Weekly and duel results have no chat; Keşfet has no duration chips; no Küçük jest; no year-book export.
* The onboarding invite card is partly covered by the pinned button on the smallest preview size until scrolled (unchanged from 1.0.9).
* The physical iPhone's screen could not be driven from here; the simulator and the profile run used fixture data.
* The other seven languages are shelved, not updated.

## Results

| Check | Result |
|---|---|
| `dart format` (lib, test, tool) | clean |
| `dart analyze` (whole project) | no issues |
| `flutter test --exclude-tags e2e`, goldens skipped (what CI runs) | **1,569 passed, 0 failed** |
| Golden comparison on macOS, every golden-using file (22 files) | all pass after regeneration |
| `flutter gen-l10n` + `git diff --exit-code lib/l10n/generated` | clean |
| PGlite verifiers (v105, v108, v109 ×3, v110 ×4) | all pass; the whole migration chain replays |
| Deno edge functions: `check`, `lint`, `test` | 99 passed |
| Production | 6 migrations applied, dry-run says "up to date" |

Failures met on the way, and what they were: two weekly-screen tests still expected percentages (the screen now shows counts: updated on purpose); 43 golden images differed (new cast, nav shelf, Keşfet, rounds: regenerated and looked at); the four failures present at the start of the run (English-device shell test, home-widget labels, a year-share timing test, a notification body test) came from the Turkish-only change or from load and were fixed. Pre-existing failures left: none. Deferred tests: the `e2e` tag (needs a local Supabase stack) was not run; `test_e2e` was only edited so it still compiles.

The GitHub CI run for the pushed commit is checked after the push (see the final report).
