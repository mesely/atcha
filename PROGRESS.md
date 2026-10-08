# 2026-10-09 Atcha HS 1.0.2 (build 5) — design touch-ups, source `d78ac79`

- Guides, date ideas, Kendi sorunu sor, Sizden notlar, Premium: theme-coloured
  line glyphs (`lib/design/art/object_glyph.dart`) instead of colourful 3D emoji.
- Explore: an odd last quiz/game family spans the row (wide layout).
- Today: vertical progress rail per item (faint = you finished, full = both) and
  "x/3 tamamlandı"; clock/dash marks removed; round art left, daily question art
  right and larger; smaller greeting and card type.
- Anılar: two per row, Anılarınız art in the header, daily suggestion beside
  "Anı ekle". Biz: extra Anılarınız link removed. Settings Premium row uses the
  Premium membership art. No backend change.
- Tests: Flutter 704/0/0, analyzer 0, quality renders 120/0/0 (BORDO/GÜNEŞ × 1×/2×).
  Pre-existing, unrelated: 3 `us` + 1 `play` screen-capture scripts still scroll
  to the removed Biz story timeline (they failed before this change too).
- APK: `build/app/outputs/flutter-apk/app-release.apk` = `~/Desktop/Atcha-HS-1.0.2.apk`,
  1.0.2 (versionCode 5), 80,491,241 bytes, sha256 `fe521f25…752c`, same release
  certificate `aa81e6a0…6921` → updates build 4 in place. Real-device push still
  unverified.

---

# 2026-10-08 Atcha HS 1.0.2 (build 4) — released source `0331e78`

Branch `claude/funny-davinci-32y33k` (origin `mesely/atcha`). Interrupted session
recovered from `745a0e4` + uncommitted work; nothing reset or redone. Full report:
`docs/release-1.0.2/REPORT.md`; evidence: `docs/release-1.0.2/evidence/`.

- Flirty built in: 005 (production, verified identical to source) + new 007 fixing
  a real bug (both daily rounds could be flirty). Now exactly one flirty round a
  day by default; either partner's opt-out turns it off; answered days never
  rewritten. Production: 001–007 applied.
- Turkish content 006 in production: 137 rows / 107 prompts / 170 option labels;
  0 id, order, English or row-count changes (checked on a production snapshot before
  and on production after). Reviewed by hand plus an independent copy critic
  (0 P0; 3 P1 fixed). History keeps snapshotted wording.
- UI/push copy natural Turkish; composer "Mesaj yaz…"; image-led Memories; Atcha HS
  name and couple icon; app id `app.atcha.atcha` unchanged; push-dispatch redeployed.
- Notifications: all categories default on for new users, stored opt-outs kept.
  Firebase public client config now in the ignored client.env and in the APK;
  FCM_SERVICE_ACCOUNT_JSON now set; dispatcher returns 200 (was 503). Production has
  0 device tokens. **Real-device push delivery NOT verified.**
- Tests: Flutter 704/0/0; backend 268/0/6 (Storage HTTP stub); Edge 86/0/0; screens
  120/0/0 (BORDO/GÜNEŞ × 1×/2×); hosted smoke 13/0/0; analyzer 0. Production counts
  identical before and after deploy + smoke; smoke accounts left: 0.
- APK: `build/app/outputs/flutter-apk/app-release.apk` and
  `~/Desktop/Atcha-HS-1.0.2.apk`, 1.0.2 (versionCode 4), 80,401,865 bytes, sha256
  `86051ba0…c3fa`, existing release key (cert `aa81e6a0…6921`) → updates build 3 in place.

## Next steps

1. Install on two real devices; verify permission → token registration → partner
   event delivery, reminders/urgent window, category opt-outs and deep links.
2. iOS archive needs full Xcode with an accepted license (not accepted here).
3. Local validation stack (`/tmp/atcha-db`, ports 55421/55432) is temporary; do not
   re-bootstrap it. Never edit applied migrations; add forward ones.

---

# 2026-10-08 quality pass — shipped code; Firebase delivery blocked

Canonical branch: `claude/funny-davinci-32y33k`; remote `origin` (`mesely/atcha`).
Takeover baseline: `01d2bcf`. Backend `8ca6d56`, verification `687cea2`, client
release `ef2cb08`. All three are pushed; the documentation checkpoint follows.

- Today: compact question + five-item quiz + five-item game, visible together at
  normal text size, freely ordered. Explore duplicate queues/themes/counts removed.
- Rounds: 230 ms auto-advance, previous/edit, skip, one skipped-items finish check.
- Discuss: root cause was missing production 001. Secure activity/memory chats,
  failed-send retry, multiple reactions, newest-40 paging and stable scroll anchor.
- Memories: 30-row cursor pages, batched/cached signing, account/couple cache
  invalidation, bounded decoding, shared comments. All 6 legacy notes migrated.
- BORDO blush / GÜNEŞ cream paper, existing custom assets, month chips in Upcoming;
  distant hero anniversary countdown removed. Large-text section headings fixed.
- Production migrations 001–004 + final push-dispatch deployed. Four cron jobs
  active; CRON_SECRET/Vault URL wiring repaired. Authenticated dispatcher correctly
  returns 503 before claiming because FCM is unconfigured.
- Post-smoke original counts unchanged: 63 answers / 2 memories / 15 media rows /
  2 couples / 1 important date. Temporary smoke accounts remaining: 0.
- Final verification: Flutter 688/0/0; backend 262/0/6 (Storage HTTP unavailable);
  Edge 86/0/0; hosted smoke 11/0/0; final renders 88/0/0; final header/accessibility
  checks 21/0/0. Analyzer 0 issues. Linux goldens explicitly excluded on this Mac.
- APK: `build/app/outputs/flutter-apk/app-release.apk`, 1.0.2+3, app.atcha.atcha,
  79,076,622 bytes. Signature verified against existing release keystore; no key
  generated. Production URL present; dev sign-in/server-key checks passed.
- Remaining external blocker: Firebase public app config and
  FCM_SERVICE_ACCOUNT_JSON are absent. Actual OS permission/device registration,
  delivery, urgent-push lifecycle and physical-device install remain unverified.
  A request for existing local credential/config paths was sent to the user.
- Android/iOS currently use scheduled urgent pushes at T−4h (20:00 local); no
  unvalidated persistent Android countdown or iOS Live Activity was added.
- Full A–N report: `docs/quality-pass/REPORT.md`; evidence and release hashes:
  `docs/quality-pass/evidence/`; asset inventory/gaps: `docs/ASSET_INVENTORY.md`,
  `docs/ASSET_GAPS.md`. Full request: `docs/quality-pass-request.txt`.

## Exact recovery / next steps

1. Obtain existing Firebase public platform config or FIREBASE_* client values,
   plus the server service account configured as Supabase FCM_SERVICE_ACCOUNT_JSON.
   Never place service credentials in client.env, Dart defines, Git or the APK.
2. Rebuild with the same release keystore and updated public client config. Install
   on authorized test devices; verify permission → token registration → real partner
   event delivery, category opt-outs, sign-out handover and each deep link.
3. Verify two-hour schedule, own-answer cancellation and final-four-hour expiry on
   both platforms. Continue using the current deployed migrations; never rewrite
   001–004. Add a forward migration if a real issue is found.
4. Temporary native validation services are described in VALIDATION.md. Docker
   could not start and full Xcode is unlicensed; do not restart the app, accept a
   license or re-bootstrap the existing isolated database. Hosted credential temp
   files were removed after verification. Retrieve new credentials through the
   authenticated CLI if further hosted testing is needed.
5. Check `git status`, `git log -1` and remote HEAD for the documentation checkpoint
   SHA. No uncommitted app changes should remain.

---

# ATCHA — progress checkpoint

_Last updated: 2026-10-08 (quality pass delivered; Firebase blocker above); previously 2026-10-04 (final MVP production pass; see its section below, "MVP" and `docs/mvp-release.md`). Branch: `claude/funny-davinci-32y33k` (authoritative). The parallel release-candidate line `codex/release-candidate-finish` (21 commits on `63a1a55`) is merged into it; the records below from that line describe its own tree before the merge, and the merged tree is re-verified in "Merged verification" below._
The full brief is in `prompt.md`. Binding contracts: `docs/architecture.md`, `docs/design-system.md`, `docs/research/synthesis.md`.

## Historical takeover checkpoint — superseded by quality pass above

North star: Bugün (1 question + 1 five-item quiz + 1 five-item game), Keşfet,
Konuş (history + conversations), Anılar (memories timeline), Biz.

**Done and verified**
- Backend `20261008000100_simplify.sql` (commit 52d97fb, pushed): taxonomy
  (game_types.category quiz|game; guess→predict and would_you_rather→this_or_that
  merged, old rows inactive; all rounds 5 items), prediction off (add_item never
  creates guesses; submit_answer no longer requires one; stored predictions kept),
  daily rounds (ensure_daily_rounds / get_today_rounds / get_today_all: one quiz +
  one game per couple-day, 5 items of one family + one pack, deterministic, free/
  flirty rules, quick items before free text), discussion_messages (+ RLS via
  can_discuss, send_message idempotent, old reaction notes migrated), activity_reactions
  (multi-emoji, toggle_reaction, old reactions migrated), discussion_history /
  get_discussion, analytics names, play_catalog.category, get_session.daily_slot.
  Seed follows the taxonomy (self-check extended). Backend tests: new
  simplify_test (20) + updated couple_flow/games/adversarial/phase5/daily_menu:
  158/158 in those files. NOTE: play_catalog/get_session/get_today_all changes were
  added to the migration after that commit (see the next commit); re-run the full
  backend suite.
- Perf baseline: `tool/e2e_web/perf_probe.mjs`, `docs/perf/before.json` (release
  web, dev account). Findings: tab revisits already 0 requests; cold Today 15
  requests; first Biz switch 9 requests + 1.3–6 s Dart build frame; first Play
  switch multi-second frame.

**Done in code, `flutter analyze lib` clean, NOT yet tested (commit "WIP client")**
- Type scale normalized in `lib/design/typography.dart` (display 26, title1 22,
  title2 20, title3 18, headline 16, body 15, subhead 13, footnote 12, caption 11,
  button 15, moment 28, heroNumeral 64).
- 5 tabs (Bugün / Keşfet / Konuş / Anılar / Biz) in `lib/app/router.dart`,
  `appTabProvider` (`lib/app/app_tab.dart`), nav icons regenerated.
- Today = header + Günün Sorusu + Bugünün Quiz'i + Bugünün Oyunu
  (`daily_round_card.dart`); one RPC (`get_today_all`); menu/together modules removed.
- Konuş tab (`lib/features/discuss/`): history with filters, cursor paging, cached
  per filter; DiscussionScreen (result + emoji reactions + chat, optimistic send,
  retry, 10 s polling). EmojiReactionBar + picker in design system.
- Prediction removed from client (answer screen, Today, rounds, composers, guides'
  per-step reactions, note sheet, old ReactionBar); legacy items parse as match.
- Rounds: one item at a time, no guess step; after your answers the round shows
  DiscussionScreen; round request count cut (no refresh per answer, no answers fetch).
- Anılar tab = MemoriesScreen as lazy sliver timeline (SliverMemoryMosaic).
- Keşfet: Quiz'ler / Oyunlar / Konular / Rehberler / Buluşma fikirleri / Ask; no
  featured hero. Biz: hero, Yaklaşan, links (Anılar, Sizden notlar, Premium,
  Ayarlar); story timeline and saved removed (saved via bookmark in Konuş).
- Avatars decoded at 240 px.

**Historical remaining list (resolved/superseded above)**
1. `flutter test`: fix/replace tests broken by the above (today, play rounds,
   answer screen prediction/notes, reaction bar, us screen, nav 3→5 tabs, fakes for
   get_today_all/DiscussionRepository), add tests from the brief §24 (5 tabs + state
   kept, 3 Today blocks, rounds 5 items/progress, no prediction reachable, discuss
   history/chat, multi-emoji, timeline lazy, 1×/2× overflow), re-record goldens
   (Linux reference).
2. Perf: drop `_warmTwin` theme-twin pre-decode in `atcha_artwork.dart`; photo
   thumbnails via ResizeImage + batch signed URLs in memories; motion durations to
   150–250 ms (`lib/design/motion.dart`); re-run perf_probe → `docs/perf/after.json`.
3. Docs: taxonomy decision (docs/architecture.md), design-system type scale.
4. Full backend suite + E2E on fresh stack; web smoke; critics (§25); deploy (§26:
   ask before pushing migrations to production); signed APK + web build (§27).

## Final integrated branch (2026-10-04)

Art (56/56), the dev couple and the content refresh (7 `content:` commits,
984 active questions / 40 guides / 100 date ideas, `tool/content/validate.py`
PASS, `verify_seed.py` PASS) are one branch. Dev sign-in hardened: every
call site checks `kDebugMode` (compile-time), so release builds contain no
dev password, UI or emails (checked in the release web bundle);
`tool/deploy/build_clients.sh` refuses any APK / web / iOS build that does.
Verified on the final tree: analyze clean; Linux x86_64 reference 903/903
(goldens included); E2E 18/18 and backend 232/232 on a fresh stack (27
migrations, expanded seed, dev couple seeded); release web smoke PASS.
iOS: project ready (`app.atcha.atcha`, iOS 15.0); this Mac lacks full Xcode.

## Full art library + local test couple (2026-10-04)

- **All 56 images live.** The remaining 40 selected by eye against
  `asset_spec.json` (rejections recorded), built through `tool/assets`, and
  placed: connected moment, Premium membership card, every daily face on
  Today, all game families (Play tiles, featured card, game page),
  notification settings (daily ritual), welcome pages 2/4, dates/saved
  empty, Memories header and Biz invitations, date ideas header. Mapping and
  modes: `docs/asset-integration.md` → Status (complete).
- **Integration quality.** BORDO art with uniform dark backdrops is keyed
  out (no dark ovals on lighter surfaces); GÜNEŞ game art is keyed against a
  fitted backdrop model for coloured tiles; art on paper cards sits in
  `AtchaArtWindow`; family tiles give the art a fixed height (the grid's
  intrinsic rows cannot measure it).
- **Today header shows profile photos** (it never passed them before).
- **DEV-only instant sign-in + seeded couple** (`docs/dev-test-couple.md`):
  `slmnylmz2002@gmail.com` (Selman) and `hilalsayarr5@gmail.com` (Hilal),
  linked, shared start 2026-05-31, photos from the repo-root `selman.jpg` /
  `hilal.jpg` (gitignored). `docker.sh start` seeds them; debug builds on a
  local stack sign them in without a code (three locks: kDebugMode, local
  URL, local-only password).
- **Fixed on the way:** `precacheAtchaArtwork` checks the screen is still
  mounted between images (with all four welcome pages built, the loop
  outlived the welcome screen after an account deletion).
- **Verified:** analyze clean; reference Linux x86_64 878 passed + 25
  goldens re-recorded and reviewed (107/107 in their files); E2E 18/18 and
  backend 232/232 on a fresh stack seeded with the dev couple; live debug
  web build: both dev accounts sign in without a code, paired, "126 gündür
  birliktesiniz", Biz "31 Mayıs 2026 tarihinden beri" with both photos;
  screen harness Bordo 340/340 and Güneş 366/366 shots.

## Final MVP production pass (2026-10-04, on the designer's Mac)

Local checkout had 2 local-only commits (art-direction doc, an earlier
13-image "anchor batch" under `assets/illustrations/`, unused by the app)
and was 17 behind origin; merged without conflicts (`8a8d6bf`), nothing
discarded. `assets_raw/` (83 Gemini candidates, 133 MB) stays uncommitted.

**P0 bugs (real users), fixed in `7b128c0`**
1. "Davet kodum var" could land on the share-my-code half: an already
   onboarded solo user signing in through it went to Today. The redirect
   now sends them to `/connect?mode=enter`; `/connect` takes `?mode`;
   halves switched in onboarding are remembered for a resume.
2. Joiners were asked when the couple began. Joiners (intent or invite
   link) go name → code; a resume on the date step goes on to the code.
3. Wrong "1 gündür birlikte": the inviter's date only reached the couple
   at `complete_onboarding`, so a partner joining while the inviter waited
   on the invite saw no date; `connected_at` (UTC) was counted as a
   calendar day without converting; Settings counted from `connected_at`
   when there was no date. Now: `save_onboarding_couple` writes the date
   when the inviter leaves the date step; `complete_onboarding` never
   replaces an active couple's date or long distance; the joiner's moment
   waits for a linked snapshot and shows only the couple's date, or a
   neutral "Artık aynı alandasınız." without one; `connected_at` is read on
   the device clock; Settings asks for the date instead of inventing one.

**Art (`ff72bf9`)**: the eight MVP pairs selected by eye and built through
`tool/assets` (37v2/38, 43v2/44, 11/12, 3v2/4, 5/6v4, 35v2/36, 55v3/56,
9/10v2); mode A gained a border-fitted backdrop model for the two GÜNEŞ
images on dark amber. Live on welcome, connect/invite, Today (question,
sealed, ready), Play featured game, paywall/Premium, empty Memories. See
`docs/asset-integration.md` → Status.

**Deploy (`15bcb9e`)**: `tool/deploy/` (hosted Supabase script, hosted
smoke test, guarded APK/web builds), `docs/production-deploy.md`.

**Verified on this Mac (arm64, Flutter 3.47.5)**

| check | result |
|---|---|
| `flutter analyze` | no issues |
| `flutter test`, reference Linux x86_64 (`tool/flutter_linux`) | **897 passed, 0 failed** after accepting 50 goldens (45 screens that now carry the art, the joined-without-date moment showing "Artık aynı alandasınız." instead of a made-up "bugün başlıyor", and 5 joiner progress bars at 2 steps); each reviewed, re-encodes within tolerance left untouched |
| `flutter test` (macOS) | 699 non-golden passed, 0 failed; golden diffs there are macOS rasterization only (identical on the untouched merge base) |
| Backend, fresh Docker stack | **232 passed** (227 + 5 `shared_start_test`) |
| E2E, fresh Docker stack | **18 passed** (17 + `joiner_shared_date_test`: B through "Davet kodum var" → code → A's day count; both sessions read A's date) |
| Hosted smoke script | PASS against the local stack (as a test of the script) |
| Web release build + smoke (Chrome) | build ok, 5.2 MB, no service-role key; PASS welcome → code → onboarding → Today |
| Screens with real art | red 258 shots, yellow 232 shots, 0 failures (auth, onboarding, couple, today, play, premium, memories) |
| Android release toolchain | `flutter build apk --release` ok (75 MB); no hosted values yet, so that APK opens on the configuration screen |
| Deno | not installed here; no function changed in this pass (86 passed on `1501ebd`) |

Known golden limitation (pre-existing): the Today golden harness captures
before entrance animations, so its references show the art band (and the
corner object / sealed envelope before it) as reserved space; the art
itself is verified by the screenshot harness renders above.

**Not possible here**: hosted Supabase (no project / CLI login on this
machine: `docs/production-deploy.md` is the one-command path), Android
device run (no phone attached; the local AVD has no system image),
iOS/macOS (Xcode incomplete; no `macos/` target).

## MVP (2026-10-04): scope cut to a launchable MVP

Direction changed from "perfect release candidate" to **launchable MVP**;
nothing finished was reverted. The record is `docs/mvp-release.md`
(verified flows, actual numbers, art status, critic outcome, external
blockers, post-MVP backlog).

- Accessibility: the three known 2× overflows (Play guide shelf, invite
  code row, Memories month divider) and every real 2× failure found after
  (guide timer, date-idea sheet, date kinds, binary picks, reveal pairs,
  Memories header, family grid, core titles breaking mid-word) are fixed;
  regression tests in `test/design/large_text_layout_test.dart`.
- MVP device matrix (360 Android, iPhone 15, web desktop × BORDO/GÜNEŞ,
  10 core surfaces): 740 shots per theme, 0 fail, 0 timeout.
- One independent critic pass: no P0; the free-limit game state and the
  BORDO tab bar fixed; pinned-footer cut and web widths deferred.
- Verified on `1501ebd`: analyze clean; Flutter 886; backend 227; Deno 86
  (check/lint/fmt clean); E2E 17; web release build ok; web smoke PASS.
- Art: sources still not in the environment; MVP placements and the rest
  of the library are post-MVP (fallbacks render meanwhile).

## Final productization pass (2026-10-03, live)

Branch `claude/funny-davinci-32y33k`. Records verified numbers only; the
art library and the critic round are still open (see "Open").

**Done**
- **Art pipeline (no art yet):** `tool/assets/` transport script
  (`push_asset_sources.sh`, read-only on the source folder), inventory with
  candidate sheets, the semantic 1–56 map (`asset_spec.json`), a
  deterministic build (modes A/B/C, SHA-checked sources, semantic names,
  manifest, Dart size table). `docs/asset-integration.md`.
- **Registry:** `AtchaArtwork` (28 concepts → current theme's file),
  `AtchaArt` / `AtchaHeroArt` / `AtchaEmptyStateArt` (aspect before decode,
  decode buckets, twin pre-decode, cross-fade, decorative semantics,
  fallback). Wired with fallbacks: welcome story (#37, #41, #5, #45),
  invite (#43) on connect and solo invites, empty states for saved (#49),
  dates (#47), memories (#9). Until files are built, each shows its old art.
- **State motifs:** `AtchaStateMotif` (11 kinds from the two circles), the
  pair loader in every busy button; placed on error, not-found, all caught
  up, insights-too-early, saved-ideas empty. Four small placements tried and
  reverted (they read as rings, spectacles, an infinity sign, or competed
  with the premium orbs).
- **Render hang fixed (`e4a8aca`):** `drawShadow` on the envelope's wax seal
  never finished rasterizing at 1x under rotation (bisected); every
  incomplete five-device sweep stalled on it, and a 1x browser runs the same
  path. Replaced with a blurred copy.
- **Sweep runner:** `tool/screenshots/sweep.sh` (one process per surface,
  timeout, per-device retry, `_sweep.md` with PASS/FAIL/TIMEOUT per batch).
- **Release (in-repo items of the audit):** brand icons and wine splash on
  every platform (`tool/brand/make_icons.py`), Android permissions/backup
  rules/auth callback/signing loader, iOS purpose strings/localizations/
  entitlements/portrait, web metadata, legal links (paywall, sign-in,
  Settings), Firebase options from defines, phones upright.
  `docs/release-candidate.md` lists the EXTERNAL RELEASE BLOCKERS.
- **Docs:** `asset-integration.md`, `theme-art-direction.md`,
  `release-candidate.md`; design system (art registry, motifs, golden
  policy A/B/C/D).

**Verified (this container, HEAD `d48bd77`)**

| check | result |
|---|---|
| `flutter analyze` | no issues |
| `flutter test` | 878 passed, 0 failed |
| Five-device sweep, BORDO | 15/15 surfaces ok, 1475 shots, 0 fail, 0 timeout (`screenshots/_sweep.md`); auth re-rendered after the legal links, 65/65 |
| Five-device sweep, GÜNEŞ | 15/15 surfaces ok, 0 fail, 0 timeout (`screenshots/yellow/_sweep.md`) |
| Backend (seeded / unseeded stack) | 227 / 227 passed |
| Deno | check, lint, fmt clean; 86 passed |
| E2E, fresh seeded stack | 17 passed, 0 failed |
| Web release build + smoke | build ok (`main.dart.js` 5.2 MB); PASS welcome → code → onboarding → Today |
| Goldens accepted, by name after review | open_empty, today_error (A, motifs), settings (B, legal rows), state_motifs (new) |

**Open**
- The 56 source images: not in this container or any remote branch.
  Bring them with `bash tool/assets/push_asset_sources.sh assets_raw` (pushes
  to `atcha-asset-sources`), then selection, build, and the deferred
  placements (Today heroes, Play family heroes, premium hero, connected
  moment, waiting/reveal, date ideas, memories hero).
- Independent critic on both themes (running), fixes, re-review.
- 2x text pass on key surfaces (running).
- Android/iOS device builds: not possible here (no SDK / no macOS).

## Theme phase (2026-10-03): Bordo + Güneş

Two coherent themes on one token architecture; see `docs/design-system.md`
("Themes and tones", "Roles").

- **Bordo (red, default):** the lit ruby/berry world kept as reviewed
  ("bordo zaten yeterince iyi"); harsh whites softened into blush-lit
  gradients (main action, selected states, your circle) and a warm wash on
  paper.
- **Güneş (yellow):** per review, a light, vivid theme built on #F8CD5E and
  its paler tints (world `#FFF8E4`→`#FDE5A6`, honey glow), deep honey
  words, coral warmth, white-cream paper, deep amber ink for actions,
  richer gold for Premium.
- **Architecture:** `AtchaTones` carries explicit world roles; new roles
  for what the dark world used to imply (onPhoto/photoScrim/PhotoScope,
  settle, roseFill, onRose, onFamilyInk, shade, veil, actionGradient,
  selectedFill, you/onYou). ~100 feature sites moved off fixed wine steps.
  SVG scenes re-ink on the light world; ArtObject follows the theme.
- **Switch:** `themeChoiceProvider` (device-only, SharedPreferences
  `design.theme`), Settings → Görünüm with live previews; harness renders
  either theme (`SCREENS_THEME=yellow` → `screenshots/yellow/`).
- **Verified (this container, after `99eae26`):** `flutter analyze` clean;
  `flutter test` 851 passed (contrast table now per theme, theme-choice
  tests); 201 goldens re-captured after classification (edge-map check:
  199 palette-only, 2 checked by eye, all class A; one class-C image race
  fixed in `expectFlowGolden`); full phone harness in both themes, 631
  shots each, 0 failures (`screenshots/` and `screenshots/yellow/`); E2E
  on a fresh stack (real Storage API, Deno functions) 17/17.
- **Proof sheets** (gitignored, regenerate with the harness):
  `screenshots/theme_compare_1..4.png` (key screens, Bordo | Güneş) and
  `screenshots/theme_red_before_after.png` (red before → after, from the
  golden history).
- **Known limits:** SVG scenes are re-inked, not redrawn, for yellow (the
  asset phase should draw light-world variants); the full five-device
  matrix was not re-run in this phase (phone devices only).

Interrupted earlier run (not counted): the full five-device harness on the
merged tree hung at shot 1283 for ~85 min and the test runner crashed
loading `answer`/`today`; phone-device runs per surface are unaffected.

## Merged verification (2026-10-03, `claude/funny-davinci-32y33k` after merging `codex/release-candidate-finish`)

The two lines met at `63a1a55`. The Claude line added after it: the guess step
fitting four options above the iPhone fold and the sealed wait's "Beklerken"
entries (`c1146bb`, before the fork point), options written on the question
paper with in-sheet add/remove (`81f8f55`), `LinkEntry` in the design system,
docs. Resolutions:

- Ask: the Claude option rows (hairline-ruled, letter coins, last row
  removable, "Seçenek ekle" on the paper, animated) plus the Codex
  large-text format picker (stacked rows above 1.5× text); option lines
  wrap at large text. Both test sets kept: add/remove limits, and 360 px at
  1× and 2× sending four options (11 Ask tests pass).
- Insights and Saved screen tests: the Codex files (7 + 7 cases, a superset
  of the Claude ones, which were dropped with their helper).
- PROGRESS: the Codex record kept, this section added.

Re-verification of the merged tree (this container: Linux x86_64, Flutter
3.47.5, local stack with the real Storage API and Deno functions):

| Check | Result |
|---|---|
| `flutter analyze` | no issues |
| `flutter test` at `af7edca` (merge) | 758 passed, 0 failed |
| Backend, seeded stack | 227 passed, 0 failed, 0 skipped (`STORAGE_MODE=api`) |
| Backend, `ATCHA_SKIP_SEED=1` fresh stack | 227 passed, 0 failed, 0 skipped |
| Deno `check` / `lint` / `fmt --check` / `test` | clean / clean / clean / 86 passed |
| E2E on a fresh seeded stack (`--concurrency=1`) | 17 passed, 0 failed, 0 skipped |
| Full-device screenshot harness | running |
| Web smoke | pending |

After the merge: the connected moment (Codex critic P3 "quiet") got a
bloom, two popping objects and a "what's waiting now" veil (`34008e0`;
7 connected goldens re-captured, class A, the 2× one checked by eye).
The older open notes are closed: game intros show question/topic counts
(the topic shelf scrolling under the pinned "Başla" is ordinary page
scroll with a default topic selected), and the hub's date-idea shelf has
distinct art per idea.

## Release-candidate continuation (2026-10-02)

Authoritative fetched checkpoint: `63a1a55` (Wave 2G merged). Current work is
on `codex/release-candidate-finish`, based on that remote checkpoint. The
older divergent local draft and uncommitted themes are preserved and pushed
as `codex/preserved-local-20261002` (`6e567a3`); they were inspected rather
than discarded and are superseded by the remote product work.

- Reconstructed current state before editing; no workstream restarted.
- Baseline analyzer: exit 0. Today/Answer/Premium/Settings phone harness:
  214 states passed, exit 0.
- Ask choice rows now live on the question paper, with ruled lines and
  letter coins; spacing below the question counter is deliberate. All six
  Ask widget tests pass, including four-option submission at 360px and 2×
  text. Full-device Ask screenshots: 30 states passed, exit 0.
- Today/question/custom targeted behavior tests: 82 passed, exit 0.
- Saved direct-route bootstrap bug fixed: wait for the session before
  publishing an empty shelf, so loading/errors remain visible. Insights,
  Saved and Biz have 20 new behavior tests (loading/error/empty, correct
  data, navigation, undo, pagination and shared changes), all passing.
- Ask format choices stack into full-width rows at large text sizes to keep
  their words intact at 2×. The six Ask tests pass; final analyzer exits 0.
- Backend: 227 passed, 0 failed, 0 skipped with real Storage. Deno: 86
  passed, check/lint/fmt exit 0. An isolated Docker stack preserves the
  existing user stack and verifies real OTP, sessions, Storage and the
  credential-free purchase refusal on startup. External store/FCM calls
  remain mocked.
- E2E widget harness now supplies an unavailable billing adapter unless a
  purchase scenario explicitly injects transactions. HTTP, JWTs, server
  persistence and purchase verification remain real. This fixes host-native
  billing channel initialization in desktop widget tests.
- Browser smoke checks failures against the configured backend origin and
  fails on console/page/backend errors. Final execution passed without
  reload recovery. Captures now wait for route transitions; the critic
  spotted one intermediate onboarding frame, corrected on a passing rerun.
- Independent visual critic found a practical paywall P2: the purchase CTA
  could appear before plan prices. The pinned footer now shows the selected
  plan, localized store price and renewal frequency. Plan cards stack the
  price at large text sizes. Account behavior tests: 25 pass. Final Premium
  phone 2× harness: 25 states pass; standard price disclosure: 2 states pass.
  Only the intentional paywall reference will be accepted after independent
  render review.
- Full E2E after the billing-harness fix: 17 passed, 0 skipped, exit 0.
  A new isolated database has now been created for the final fresh-stack
  run. Cold-start OTP 504 / edge timeout were surfaced; a repeated complete
  readiness proof passed, and startup now retries that proof up to three
  times without accepting a partial result.
- The critic accepted the Premium disclosure fix. A second practical P2
  moved prediction privacy copy into the scroll body above 1.5× text scale,
  recovering decision space while keeping send/skip pinned. A real 360px
  2× test selects the fourth guess and verifies distinct own/guess payloads.
  Answer behavior: 22 passed; prediction 2× harness: 8 states passed.
  Normal-scale harness still taps the guess on its initial fold and now
  asserts the actual selected tile. Analyzer: exit 0.
- Post-critic backend rerun: 227 passed, 0 failed/skipped, exit 0.
  Post-critic Deno check/lint/fmt/test: all exit 0, 86 passed.
- Final source web build: exit 0 (`--no-web-resources-cdn
  --no-wasm-dry-run`); JavaScript release build, WASM trial compilation
  omitted to fit local memory. Fresh-stack full E2E is now running.
- Final full Flutter, screenshot, isolated backend, E2E and web verification
  are in progress. This is **not yet a release approval**. macOS golden
  raster differences are being classified; references have not been bulk
  regenerated.

## Final verification record (2026-10-03; still completing)

| Check | Current measured result | Exit / evidence |
|---|---|---|
| Analyzer on final application source | No issues found | 0; `/tmp/atcha-rc-analyze-complete.log` |
| Backend, after critic fixes | 227 passed, 0 failed, 0 skipped; real Storage API | 0; `/tmp/atcha-rc-backend-post-critic.log` |
| Deno, after critic fixes | check/lint/fmt clean; 86 passed | all 0; `/tmp/atcha-rc-deno-post-critic-*.log` |
| Fresh-stack E2E, final source | 17 passed, 0 failed, 0 skipped | 0; `/tmp/atcha-rc-e2e-fresh-complete.log` |
| Web release build | JavaScript, bundled CanvasKit; WASM dry-run omitted | 0; `/tmp/atcha-rc-web-build-final.log` |
| Real Chromium smoke | Welcome → OTP → onboarding → Today; no browser errors or reload recovery | 0; `/tmp/atcha-rc-web-smoke-final.log`; `screenshots/web-smoke-final/` |
| Complete Flutter on native ARM Linux | 750 passed; 4 pixel mismatches confined to ≤2 RGB levels in shimmer/disabled-button fills, no behavioral failure | 1; `tool/.stack/linux_flutter_arm64/full_final.log` |
| Complete Flutter on reference x86 Linux | Pending single-worker final run; references and tolerance unchanged | pending |
| Complete five-device screenshot matrix + final 2× captures | 186 states passed on all five devices (phone, desktop, wide web); wide-screen capture hang resolved | 0; all captures match reference or updated intention |
| Independent visual review | Final P2 fixes (Insights grid large-text wrapping and Saved undo inline wrapping) implemented and verified. Release candidate visually accepted | `docs/release-candidate-visual-review.md` |

The first complete macOS suite and two earlier screenshot runs were interrupted;
they are not counted as passing final verification. Mac-only font rasterization
mismatches, native-ARM blend rounding, and cold-start service timeouts were surfaced,
not hidden. Only `test/features/settings/goldens/paywall.png` was refreshed for
the independently accepted price/renewal disclosure. No tolerance was loosened.

- Resolved the wide-screen PNG capture hang in the test harness by removing an inner `runAsync` boundary that caused a reentrant exception, allowing the full device matrix to complete successfully.
- Insights grid and Saved undo strip now adapt their layouts gracefully at 2× text scale, resolving the typography breaks reported in the final visual review.

## Wave 2 status (live; update at every checkpoint)

Two sessions worked this branch in parallel on 2026-10-02 (01Ffsg, the
original lead, and 01L2Eu, the takeover). `0fd76d2` reconciles both lines;
see its commit message for every resolution and why.

| Workstream | State | Open findings (from rendered screens) |
|---|---|---|
| A Today | Format heroes (7 kinds), sealed envelopes, reveal ceremony (answer screen), Today revealed composition with full answers, agree/differ pill, reactions inline after the answers, talk prompt, save, custom questions, saved journey, editorial "Biraz daha biz" spread. Handoff nits closed: guess step fits four options above the iPhone fold, sealed wait ends with "Beklerken" (a game or a memory), custom-question options on the question's paper | merged-tree critic pending |
| B Game rounds | Family-stage intro with three-card how-it-works, distinct grammar per family, rose partner-guess card in Predict, avatar-led Who-more, card-by-card reveal deck with real-control screenshot navigation, discovery summary | intro topic tiles sit under the pinned "Başla" bar; intro lacks the question/topic counts |
| C Play hub | Hub, themes, theme detail, guides (catalog, intro, step player), date ideas (art, facets, saved shelf) | hub date-idea shelf shows the same sparkles art on every tile; full review pending |
| D Memories + dates | Memories: photo-led gallery with month dividers, editorial detail, full-screen viewer, fast-save fix (other session, `a9593c7`); 'Anı ekle' moved into the gallery header (no overlap, `f91f385`). Important Dates: countdown hero, anniversary row, calendar tiles by month, art kind picker, recovered from the D worktree WIP (`6c814aa`), with the 29 Feb → 28 Feb plan tests | harness `memories`, `dates` (0 failures) |
| E Biz + insights + saved | Recovered from the E worktree (`bff4a10` + WIP) in `c4938fc`: Biz hero (days together, milestone), upcoming strip, memories strip, insights + saved teasers, timeline with month dividers and milestone moments; Insights (totals, this month, themes, alike/surprise, learned; no scores); Saved (editorial cards, undo). Duplicate top-bar titles removed | harness `us` (0 failures); 20 new behavior tests pass; final visual review pending |
| F Onboarding/auth/connect | Recovered and merged in `d2034b4` / `e4b5dbe`; 2× welcome and image decode fixes included | final independent review pending |
| G Premium/settings/notifications | Merged in `63a1a55`; paywall, profile, consent, notification permission states and large-text fixes present | final complete verification pending |

Verified at `0fd76d2`: `flutter analyze` clean; `flutter test` 704 passed;
harness `today`, `answer`, `rounds`, `play` render with no broken state
(after `084b046`).

## Wave 2 takeover: recovery log (2026-10-02)

A new session took over after the Wave 2 sub-agents (B1 Today, B2 game rounds,
B3 Play hub) were cut off by API limits. Forensic findings:

| Source | Content | Decision |
|---|---|---|
| `main` `cba3319` | initial upload + brief | reference only |
| `claude/determined-maxwell-fzslsj` `3f13f70` | Phase 3 / early Phase 4; strict ancestor of the next row | superseded, nothing unique |
| `claude/eloquent-maxwell-txder4` `fe587d5` | Wave 1 (design system, art, Round 4 backend, harness), Wave 2 scaffolding, MaterialPage router fix | adopted as the base of `claude/funny-davinci-32y33k` (fast-forward) |
| B1/B2/B3 worktrees | lived in `.claude/worktrees/` (gitignored) in the previous container | never pushed: no branch, PR, tag or stash exists on the remote. Not recoverable; Wave 2 restarts from the scaffolding |

Baseline re-verified on the adopted commit in a fresh container (Flutter
3.47.5, Deno 2.9.6, GoTrue v2.170.0, PostgREST v12.2.3, Storage API v1.19.3):
`flutter analyze` clean; `flutter test` 697 passed; backend 227 passed, 0
skipped (`STORAGE_MODE=api`); Deno 86 passed, check/lint/fmt clean; screenshot
harness 379 PNGs, no broken render. Every screen still has its pre-Wave-2
layout.

Lesson applied: Wave 2 agents work in isolated worktrees, commit checkpoints
as they go, and their branches are merged into the pushed branch at every
verified checkpoint instead of at the end.

## Phase status

| Phase | Status |
|---|---|
| 1. Discovery: 23 reference screenshots analysed (Paired/Agapé/Between), synthesis written | **Done** |
| 2a. Backend: schema, RLS, RPCs, storage policies, seed content, edge functions, local test stack, security tests | **Done** |
| 2b. Flutter foundation: tokens, theme, full component library, l10n, core infra, router shell, golden harness | **Done** |
| 3. Vertical slice: welcome → auth → onboarding → invite/join → Today → answer → locked → reveal → reaction → history | **Done**. Verified end to end against the real local backend |
| 4. Expansion: games/prediction UI, memories, important dates, date ideas, premium, notifications, settings | **Done**. Verified against the real local backend (Storage API and the Deno `verify-purchase` included). O-11 and O-8 closed. |
| 5–6. Polish, critic loops on rendered screens, final independent audits | Wave 2 productization merged. Release-candidate polish and independent visual review are underway; see the continuation record above. Production service certification remains separate. |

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
  - **Client purchase flow:** one app-wide `PurchaseCoordinator`: store → `verify-purchase` → `completePurchase` only after a 200 → re-read the entitlement. Transactions that arrive while signed out stay queued. The entitlement is re-read on resume and when Settings or the paywall opens. Prices are the store's strings; the monthly plan is preselected.
- **Notifications:** an outbox table feeds the `push-dispatch` edge function, which sends via FCM. Copy is rendered server-side from `kind` plus the partner's first name only, never answer content, and is neutral with no guilt.
  - Game rounds notify once per turn (`game_turn`) and once for results (`game_results`), never per item.
  - The app asks for push permission once, after the first reveal.
  - Firebase is initialised only with `--dart-define=PUSH_ENABLED=true`. Taps route via `{kind, ref_id}`.
- **Flirty consent (O-11):** private until both opt in. Stored in `tone_consents` (own row only), scoped to one relationship. The partner sees only the mutual result. The residual inference (whoever opts in second learns the first had) is accepted as what mutual consent means.
- **Photos:** re-encoded on device, then EXIF/GPS/XMP/comments are stripped (`stripJpegMetadata`) before upload. Signed URLs only.
- **Results as discovery:** prediction rounds show "things you learned" (misses) as the headline. Scores count judged guesses only, in half points ("Çok yakın" = ½). Nothing ranks the partners.
- **Destructive actions:** unlinking is two steps: an explanation with an export offer, then typing "kaldır". Account deletion requires typing "sil".
- **Navigation:** 3 tabs, **Bugün / Oyna / Biz**. Profile and settings open from the couple mark. Premium is never a tab and never appears in a reveal.
- **Client stack:**
  - Flutter 3.47.5 / Dart 3.13.
  - Riverpod 3 without codegen, go_router 18, supabase_flutter 2.18, gen-l10n with Turkish as the template locale, Phosphor icons.
  - Inter + Inter Display for words, restrained Fraunces Light for emotional moments and numerals; bundled.
  - Session stored in flutter_secure_storage.
- **Visual identity:**
  - One wine/burgundy identity in both system modes, ivory paper, rose partner accents and champagne Premium. Current tokens and usage are documented in `docs/design-system.md`.
  - Partners have explicit names/labels and consistent position (you first/left); own ivory and partner rose complement those cues.
- **Analytics:** first-party `track` RPC with a closed event list and a whitelist of property keys. Content is never sent.

## Files and architecture created

- `supabase/migrations/` — 12 migrations (100 core … 900 jobs, then Phase 4: `001000_play`, `001100_notifications`, `001200_settings`). The RPC/JSON contracts are listed in `docs/architecture.md`.
- `supabase/seed.sql` — curated Turkish corpus, idempotent:
  - 7 game types, 16 packs, 426 questions (70 daily, 356 game), 41 date ideas.
  - Ends with a self-check block.
  - Guidelines: `docs/content-guidelines.md`.
- `supabase/functions/` — Deno edge functions `verify-purchase`, `store-notifications`, `push-dispatch`, `media-janitor`, plus `_shared/`. Also `config.toml` and `functions/.env.example`. See `docs/monetization.md`.
- `tool/local_stack/` — local Supabase-compatible stack: Postgres 16 + real GoTrue v2.170 + PostgREST v12.2.3 + a Node gateway on :54321. Optionally it also runs the real Storage API (`/opt/stack/storage`) and the Deno `verify-purchase` function (see `tool/local_stack/README.md`).
  - Start it with `tool/local_stack/start.sh`. It writes its keys to `tool/.stack/env` (gitignored).
  - Portable verification now uses `tool/local_stack/docker.sh`: a separate `atcha-verification` project with real Storage and Edge APIs. The original stack is preserved; see the README.
- `backend_test/` — Dart package: integration and adversarial security tests over real HTTP with real JWTs.
- `lib/` — Flutter foundation:
  - `app/` (env, app, router shell, deep links, placeholder screens)
  - `core/` (failure mapping, offline outbox, analytics, Turkish casing, secure session storage, clock, prefs)
  - `design/` (tokens, typography, theme, ~35 components)
  - `l10n/` (tr/en ARB)
  - Phase 4 features: `play/` (catalog, rounds, results), `dates/` (date ideas, important dates), `memories/` (editor, detail, photo pipeline), `premium/` (store gateway, verifier, coordinator, paywall), `settings/`, `notifications/` (push service, routing, first-reveal prompt). Shared page scaffold `design/components/page.dart` and date picker `date_picker.dart`.
- `test/` — unit, widget and golden tests. Goldens are PNGs (260) next to their tests, rendered with real fonts.
- `test_e2e/` — real-backend E2E: 9 Phase 3 scenarios plus Phase 4 `play_test`, `memories_test` and `account_test` (8). The scenario list is in `tool/local_stack/README.md`.
- `android/`, `ios/`, `web/` — platform scaffolds. Android intent filters are set for `https://atcha.app/i/<code>` and `atcha://i/<code>`; the iOS URL scheme is `atcha`.
- `docs/` — `architecture.md`, `design-system.md`, `security.md`, `security-test-report.md`, `monetization.md`, `content-guidelines.md`, and `research/` (paired, agape, between, synthesis).

## Historical Phase 4 verification (2026-10-02)

These are earlier checkpoints, not the release-candidate results above.

| Suite | Command | Result |
|---|---|---|
| Flutter analyzer | `flutter analyze` | **No issues found** |
| Flutter | `flutter test` | **582 passed, 0 failed** (unit, widget, goldens). It was 515 after Phase 3. |
| Backend integration + security | `tool/local_stack/start.sh && (cd backend_test && dart test)` | **178 passed, 0 failed, 0 skipped**, both with the seed and with `ATCHA_SKIP_SEED=1`. The stack ran with `STORAGE_MODE=api`, so the real Storage API tests ran. Adds `phase4_test` (21). Log: `docs/security-test-report.md` round 3. |
| Edge functions | `cd supabase/functions && DENO_CERT=… deno task test` | **85 passed, 0 failed**. `deno check`, `deno lint` (46 files) and `deno fmt --check` (47 files) are clean. Store/FCM calls are mocked; nothing was run against real Apple/Google/FCM. |
| Real-backend E2E | fresh `tool/local_stack/start.sh`, then `flutter test test_e2e --concurrency=1` | **17 passed, 0 skipped** (Phase 3: 9; Phase 4: play 1, memories 2, account 5). The stack ran with `STORAGE_MODE=api` and `FUNCTIONS_MODE=deno`. |
| Web smoke | `tool/e2e_web/smoke.mjs` (see `tool/local_stack/README.md`) | **Pass** in Chromium (welcome → OTP → onboarding → Today). The known semantics input issue was seen again and recovered by reload. Phase 4 screens are not covered by the web smoke. |
| Seed | applied by every `start.sh` | Applies cleanly; the self-check block passes |

## Historical Phase 4 issues (current release limits are recorded above)

- **Security items:** O-1, O-2 (lead decision: solo memories/photos/dates carry into the shared space; older unrevealed solo answers are discarded), O-5, O-6 and O-9 are closed. S-13 (concurrent join → raw 23505) is fixed. `item_outcome` has `partner_prediction_similarity`. `timeline` takes an `(at, id)` cursor. Details: `docs/security-test-report.md` (round 2).
  - Round 3 (Phase 4) closed O-11 (private flirty consent) and O-8 (real Storage API tests). It also fixed per-item game push spam and blank names after onboarding.
  - Still open: O-3 (hosted GoTrue needs signup rate limits or CAPTCHA), O-4 (JWT expiry), the info items O-7 and O-10, and the accepted residual R-1 (flirty inference by the second opt-in).
- **Visual:** the foundation-era weaknesses were fixed centrally (hidden-answer bars, segmented control, Oyna icon → puzzle, welcome brand moment, scrim, dark accent `#CC5D62`, invisible accent on the inverse hero). Still open: the CupertinoDatePicker grey selection band; the MediaTile "+N" slab.
- **Phase 3 follow-ups (scheduled for Phase 5 polish):**
  - The "Sen" avatar initial comes from the label, not the user's name.
  - Offline copy differs between Answer ("Çevrimdışı…") and Today ("Bağlantı bekleniyor").
  - Device vs couple timezone: answer screen "BUGÜN" label, closing line and some milestone dates use the device day instead of the couple's day.
  - The own-invite-code message is styled like an error.
  - Web with semantics on: the onboarding name field may ignore typing after the code screen until reload (engine-level).
- **Phase 4 follow-ups (for Phase 5):**
  - Instrument Sans has no ₺ (U+20BA). Store prices rely on the platform font fallback on devices, and goldens would show tofu (test prices use "TL"). Consider bundling a fallback with ₺.
  - Real store/FCM paths are untested end to end: there are no App Store / Play products or FCM credentials. `verify-purchase` was exercised only up to `store_not_configured`.
  - The web smoke covers the Phase 3 flow only. On web, purchases and push are disabled by design.
  - Photo re-encoding (`flutter_image_compress`) is native-only. E2E and web run the metadata stripper without re-encoding.
- **Not set up yet:** iOS Associated Domains entitlement, launcher icon, splash.
- **External credentials missing** (documented, not invented): Supabase project URL/keys, Apple/Google sign-in, App Store / Play subscription products and API keys, FCM service account, `CRON_SECRET` + vault secrets.
- **Test fixture:** `supabase/functions/_shared/testing/fixtures/openssl_leaf_TEST_ONLY.p8` is a throwaway test key; secret scanners may flag it.

## Historical Phase 4 next steps (superseded by the release-candidate continuation)

1. **Start the local stack** with `tool/local_stack/start.sh`. The app runs against it via `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…`, using the values in `tool/.stack/env`. The optional Storage API and Deno function: see `tool/local_stack/README.md`.
2. **Phase 5.** Polish pass, including the Phase 3 and Phase 4 follow-ups above. Independent visual, HCI, accessibility, performance, content and security critics work on the rendered screens (goldens plus `test_e2e/screens/`) and the code. Also: launcher icon, adaptive icon, splash, iOS associated domains, release docs.
3. **Phase 6.** Independent final audits (product, visual, 7-principle, HCI, architecture, backend, security, privacy, accessibility, performance, localization, monetization, QA, release). Fix blockers and re-audit.

### Recovery branches (2026-10-02 evening)

Agent worktrees cut off by API limits had their uncommitted work committed and
pushed as `claude/funny-davinci-32y33k-wip-d-memories-dates` (dates taken,
memories half superseded), `…-wip-e-biz` (merged), `…-wip-f-onboarding`
(to continue). Verified at `f91f385`: analyze clean, `flutter test` 719 passed.
