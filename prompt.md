# Atcha HS 1.0.3 — FINAL: lead every category, ship the production APK

You are continuing Atcha HS (Flutter + Supabase couple app) on branch
`claude/atcha-1.0.3` in `/Users/selmanyilmaz/atcha-run`. This file is the
complete brief. Read it fully, then execute it end to end without asking
unless a step is genuinely impossible. The owner's language is Turkish; all
user-facing copy is Turkish first (English ARB kept in sync).

**Read first (in this order, skim what you already know):**
1. `PROGRESS.md` → sections "Category leadership plan" and "Production release 1.0.3 (build 10)".
2. `docs/1.0.3_REGRESSION_RECOVERY.md` (production state, defects, test numbers, environment traps).
3. `docs/1.0.3_COMPETITIVE_RESEARCH.md` (rubric, competitor evidence).
4. `docs/1.0.3_DAILY_INSIGHTS.md`, `docs/1.0.3_GUIDE_EVIDENCE.md`, `docs/research/deep-research-2026-10/2-iliski-bilimi-icerik.txt` (research base).

**Definition of done:** every work item below is implemented. Every acceptance
criterion is proven by a test, a reviewed render (BORDO + GÜNEŞ) or a hosted
probe. Production is upgraded forward-only. A new signed APK
(1.0.3, build 11) is audited. Docs are updated, everything is committed and
pushed with HEAD == upstream, and the final report contains the score table
in §9 with proof per category. Every category must meet its target in §1.

---

## 0. Non-negotiable rules

- Never `git reset --hard`, `git clean`, `git restore .`, or `git checkout .`. Logical commits. End commit messages with the attribution line the harness gives you.
- **Database:** forward-only migrations (`supabase/migrations/2026101000xxxx_*.sql`, next free number after `20261010001900`). Never edit an applied migration.
  - Production ref is `fbjmfrfafdmpanbmjhlj` (CLI is linked). Deploy with `supabase db push --linked` (**no `--include-seed`**).
  - Before deploying, run `python3 tool/deploy/verify_v103_upgrade.py` (fresh + 1.0.2 upgrade + content parity).
  - Afterwards, verify history with `tool/.stack/recovery/protected-history.sql`.
- **Production data:** never modify the owner couple's data. Use temporary accounts only (`*@atcha.test`, created with the admin API, removed through `delete_my_account` + admin delete). Afterwards confirm production counts return to baseline: 2 users, 11 couples, 157+ answers, 2 memories, 15 photos, 21+ messages, 0 test reports.
- **Content:** no fake statistics, no invented reviewers or experts, and no citation you have not verified (see §3.2).
- **Visual:** no decorative colorful emoji anywhere in normal UI (reaction picker and user content excepted). Every visual change is rendered and reviewed in **both** themes (BORDO = `red`, GÜNEŞ = `yellow`/`sun`).
- **Out of scope for now (owner):** store review, real-device verification, test data on a phone, iOS builds. Do not block on them, do not claim points for them, list them under "remaining".
- Keep everything already shipped working: notification semantics (opening ≠ answering, activation once, grouping, exact targets), partner-recency ordering, 72 h preview and free plan, memory reactions, account deletion.

## 1. Targets (rubric: `docs/1.0.3_COMPETITIVE_RESEARCH.md`)

| Category (weight) | Now | Target |
|---|---|---|
| Visual (15) | 11 | ≥ 13.5 |
| Ritual (12) | 10.5 | 12 |
| Content (12) | 9.5 | 12 |
| Conversation (10) | 8.5 | 10 |
| Memories (8) | 6 | 8 |
| Personalization (8) | 5 | ≥ 7.2 |
| Retention (8) | 4.5 | 8 |
| Widgets (7) | 0.5 | 7 (Android) |
| IA/UX (7) | 5.5 | 7 |
| Performance (4) | 2.5 | 4 |
| Accessibility (3) | 2.5 | 3 |
| Trust (3) | 3 | 3 |
| Premium (3) | 2 | 3 |

Rule: a category reaches target only when **all** of its acceptance criteria
(§2–§3) are proven.

## 2. Owner-requested changes (all mandatory)

### W1 — Today: remove the redundant ready sentence
- **Change:** `lib/features/today/presentation/widgets/today_progress.dart`: the all-ready case (`'Bugünün sorusu, quiz ve oyun hazır.'` / `'Today’s question, quiz and game are ready.'`) shows **nothing**.
  - Other states stay as they are (one natural sentence, no counters or percentages).
  - "Bu soruyu geç" keeps its right-aligned position, with no empty gap where the sentence was.
- **Accept:** widget test for every state; goldens for Today in both themes.

### W2 — Persistent top-right actions: notification bell + profile avatars
- **Change:** one shared component (e.g. `lib/design/components/top_actions.dart`) placed by the tab shell (`lib/app/app_tab.dart` / router shell), **pinned** so it does not scroll away.
  - **Bugün, Keşfet, Konuş, Anılar:** `[bell] [avatar pair]` (the current Today avatars).
  - **Biz:** `[bell]` only.
  - Same position, size and spacing on every tab.
  - Bell shows an unread badge: dot, or a count up to "9+".
  - Semantics label: "Bildirimler, N okunmamış".
  - Tap targets ≥ 48 dp.
- **Accept:** widget test per tab (presence, pinned after scroll, Biz variant); goldens 1× and 2× text.

### W3 — In-app notification inbox (absorbs Keşfet's "Birlikte devam edin")
- **Server** (new forward migration):
  - **Data:** `notification_outbox` already stores every event per recipient, including events skipped for missing tokens. Add `inbox_state(user_id pk references auth.users on delete cascade, last_seen_at timestamptz)` with RLS on own rows and writes via RPC only.
  - **`my_inbox(p_before timestamptz default null, p_before_id uuid default null, p_limit int default 30)`:** returns the caller's events from the last 30 days, newest first, with keyset paging. Fields: id, kind, target_type, target_id, group_key, actor (partner first name), created_at, unread (`created_at > last_seen_at`).
    - Collapse message events per thread to one row with a count.
    - Exclude events whose target no longer exists, or return them with `target_type = section` so the client falls back.
  - **`mark_inbox_seen()`:** sets `last_seen_at = now()`.
  - **`inbox_unread_count()`.**
  - **Realtime:** a trigger on `notification_outbox` insert calls `bump_pulse(couple_id, 'inbox', id)`. The pulse stays opaque.
  - **Grants:** revoke from public/anon, grant to authenticated, definer functions with `search_path` set.
- **Client:** route `/notifications` (push it from the bell).
  - **Section "Sıra sende":** the content currently in Keşfet "Birlikte devam edin" (`lib/features/play/presentation/play_screen.dart` ~L264, `togetherTitle`; data from `list_sessions` with `latest_partner_action_at`).
    - Same data and Dürt action, plus the relative time of the partner's last real action (`lib/core/time/relative_activity_time.dart`: "Az önce", "3 dk önce", "8 saat önce", "Dün", "3 gün önce").
  - **Section "Son hareketler":** inbox rows grouped visually as **Mesajlar** and **Çift etkinlikleri** (same grouping as pushes; Dürt belongs to Çift etkinlikleri). Each row: actor, action sentence, relative time, unread dot.
  - **Tap:** routes with the **same exact-target mapping as push taps** (reuse the notification router; never parse text).
  - **Remove** the "Birlikte devam edin" section from Keşfet entirely.
  - Opening the inbox calls `mark_inbox_seen`.
  - The badge updates live from the `inbox` pulse.
- **Accept:**
  - Backend tests: own rows only; another couple sees nothing; anon refused; paging stable; collapse per thread; unread math; pulse emitted.
  - Widget tests: sections, relative time, routing per target_type, badge clears.
  - Hosted probe on production with temporary accounts: a partner message appears in the inbox and the badge count reaches the other partner via Realtime.

### W4 — No placeholder or "emoji" flash on art (Keşfet today, inbox after the move)
- **Root cause:**
  - Continue tiles render guides with `ArtObject(AtchaObject.forArtKey(...))`. These 3D object PNGs (`assets/art/objects/*`) look like colorful emoji.
  - `AtchaArt` (`lib/design/art/atcha_artwork.dart`) paints nothing until the WebP decodes, then pops in.
  - `hub_cards.dart` and `theme_screen.dart` pass an `ArtObject` as `fallback`.
- **Fix:**
  - (a) Never use `ArtObject` emoji-like objects as a fallback or loading state on the moved/Continue surfaces or catalog cards. Guides use the guide cover concept (§3.1 V2) or an existing `AtchaArtwork`.
  - (b) `AtchaArt` gets a `frameBuilder`: a theme-tinted rounded placeholder with the final size reserved, then a ≤ 120 ms fade.
  - (c) Precache: after the first frame, `precacheImage` the family artworks and guide covers at the decode bucket used by tiles (`atchaArtworkImage(... physicalWidth: 64*dpr)`) for the active theme. Re-run on theme change.
- **Accept:** widget test with an image provider that never completes, asserting no `ArtObject` and a placeholder of the final size; goldens of inbox and Keşfet.

### W5 — Contrast: soften the too-white paper
- **Problem:** the Today "Günün sorusu" card and similar paper surfaces are near-white and tiring.
- **Change:** fix at **token level** (`lib/design/tokens.dart`: `paper`, `paperTop/Bottom`, `paperHighlight` and anything feeding `colors.paper*`), not per widget.
  - BORDO: ivory tinted toward blush.
  - GÜNEŞ: ivory tinted toward cream/honey.
  - Target CIE L\* of paper surfaces **90–94** (today ≈ 97–98).
- **Scope:** grep every use of `colors.paper`, `Colors.white`, `ivory` and white-ish gradients, and render each affected screen.
- **Accept:** `test/design/contrast_test.dart` keeps WCAG AA (4.5:1 body, 3:1 large and UI) for every text/surface pair, including the new paper. Add a test asserting the L\* range. Reviewed contact sheets of all affected screens, both themes.

### W6 — Settings: simpler, faster
- **File:** `lib/features/settings/presentation/settings_screen.dart` (+ `profile_screen.dart`, `notification_settings_screen.dart`, `widgets/`).
- **Order:**
  1. **Profile card:** tap the avatar to open the photo picker directly (replace/remove there); tap the name to edit inline and save on done. **≤ 2 taps** for each.
  2. A plain **non-interactive** line under it, e.g. "Hilal ile 1.078 gündür birliktesiniz". No chevron, no ripple, not a button (today it looks like a setting).
  3. **Görünüm:** BORDO / GÜNEŞ segmented control right there (1 tap).
  4. **Bildirimler:** master switch plus per-category switches: Mesajlar, Çift etkinlikleri (incl. Dürt), Günlük hatırlatma (with time), Planlar ve önemli günler.
     - Add server-side category prefs if missing (forward migration on the existing notification prefs table). `enqueue_notification` / `push-dispatch` honor them, with tests.
     - Disabled categories still appear in the inbox; they are only not pushed.
  5. Atcha+.
  6. Gizlilik ve verilerim (export).
  7. Güvenlik ve destek.
  8. Yasal.
  9. **Hesabımı sil** at the bottom.
- **Remove "Bağlantıyı kaldır"** from the Settings list (owner).
  - Keep the capability as one low-emphasis row inside `safety_screen.dart` ("Partnerle bağlantıyı kaldır"). Someone may need to leave a partner safely without deleting their account; record this decision in the docs.
- **Accept:** widget tests for tap counts (theme 1 tap, name ≤ 2, photo ≤ 2, any notification category ≤ 2 from Settings); goldens both themes, 1× and 2×.

### W7 — Important Dates: balanced two-line titles
- **Change:** titles wrap to **2 lines** (ellipsis only after line 2). Every row has the same min height (two-line height at the current text scale).
  - Leading date badge and trailing countdown are vertically centered on the row.
  - One-line and two-line rows look equally balanced.
  - Same on the Biz "Yaklaşan" cards.
- **Accept:** golden with mixed 1- and 2-line titles at 1× and 2× text, both themes.

### W8 — "Bu, ilişkinizi nasıl güçlendirir?" per question set, with its research
See §3.2 for the full spec. Owner rules:
- The button sits **directly under the question**.
- It opens a sheet that names the research and theory behind the set.
- **Every set gets its own fitting article.** The same article must **never** appear for every question.

### W9 — Realtime everywhere, proven
- **Surfaces that must update live without manual refresh:**
  - Today.
  - Konuş list ordering and unread state.
  - Every thread (Konuş thread, contextual conversation under items, memory thread): new messages and reactions.
  - Game, quiz and guide rounds: partner progress (e.g. "Hilal 2/5"), results opening when the partner finishes.
  - Inbox and badge.
  - Memories: new memory, photo, comment.
  - Plans.
- Use the existing opaque `couple_pulse` topics; add topics only if missing. A pulse refreshes **only** the affected provider (no full-list rebuilds).
- **Accept:**
  - Backend Realtime test per topic in `backend_test/test/v103_realtime_test.dart`. The existing test can time out under full-suite load: run Realtime tests with `--concurrency=1` or give them their own run, and fix the cause if possible.
  - Client tests: a fake pulse stream invalidates exactly the right providers.
  - **Hosted probe on production** (two temporary accounts): message, game answer, memory comment and inbox each reach the other partner. Record latency.
  - Probe pattern: a temporary Dart script in `backend_test/tool/` using `package:supabase`, keys from `tool/.stack/recovery/hosted-keys.json`, `delete_my_account` + admin delete in `finally`, printing errors **before** `exit()`. Delete the script afterwards.

### W10 — Android home-screen widget
- **Package:** `home_widget` (pin an exact stable version compatible with this Flutter/AGP; verify `flutter build apk` still passes).
- **Two widgets:**
  - **Small (2×2):** today's three experiences as three marks (yours done / both done / waiting) plus the partner's initial ring.
  - **Medium (4×2):** the latest meaningful partner action ("Hilal soruyu cevapladı · 8 saat önce") plus today's state plus a soft "Aç".
- **Privacy:** never answer or message text. Names are shown unless "Widget'ta isim göster" is off (setting under Bildirimler or Görünüm).
- **Theme:** follows the app theme (BORDO/GÜNEŞ backgrounds, same tokens).
- **Data:** written on Today load, on pulse, on inbox refresh, and in the FCM background handler (`firebase_messaging` data payload already carries kind/target/time). `updatePeriodMillis` ≥ 30 min re-renders relative time.
- **Tap:** deep link to Today or the exact target.
- **Accept:** release APK contains both receivers/providers and layouts; unit tests for the widget data serializer and privacy rules; widget picker preview images in both themes. No device check (out of scope).

## 3. Category work beyond W1–W10

### 3.1 Visual (≥ 13.5)
- **V1 Owner-generated assets.** The owner is producing these with an image model and will drop them into `assets_raw/v103_final/`:
  - Date idea categories: `idea_evde`, `idea_disarida`, `idea_yemek`, `idea_kultur`, `idea_doga`, `idea_romantik`, `idea_basit`, `idea_uzak`.
  - Guide covers: `guide_sohbet`, `guide_aksam`, `guide_hayaller`, `guide_onarim`.
  - App icon: `app_icon.png`.
  - Each art file comes as `_red.png` and `_sun.png`, 2048 px.
  - **Integration:** convert to WebP at the existing pipeline sizes (see `docs/asset-integration.md`): 720 px for tiles, 1440×960 for guide covers. Register in the art manifest. Map date ideas by their tags and guides by category.
  - **App icon:** adaptive icon (foreground + background + monochrome layer drawn by you as a vector of the two stones) and Android 12 splash (icon on `#340916` / `#FBF3E2`).
  - **If any file is missing:** use the closest existing `AtchaArtwork` (e.g. `ideasHero`, `conversation`), **never** the ✦ glyph. List what is missing in the report.
- **V2 Guide detail:** the cover scene replaces the single glyph box.
- **V3 Waiting state after your turn:** add the family artwork (sealed half), as on results.
- **V4 Android notification small icon:** draw `android/app/src/main/res/drawable/ic_stat_atcha.xml` (two concentric rings, single color). Set it with the accent color in the FCM default notification metadata in `AndroidManifest.xml`.
- **Accept:** contact-sheet review of every changed screen, both themes. 0 ✦ placeholders in catalog cards (grep the widget tree in tests). Goldens updated and reviewed.

### 3.2 Ritual + Content (12 + 12): per-set evidence
- **Data model** (forward migration):
  - `evidence_sources(id text pk, authors text, year int, title text, venue text, doi text null, url text null, summary jsonb {tr,en}, applies jsonb {tr,en}, limits jsonb {tr,en})`.
  - Mapping `content_set_evidence(set_type text check in ('pack','guide','daily_construct'), set_id text, evidence_id text references evidence_sources, primary key(set_type,set_id))`.
  - Read RPC `set_evidence(p_item uuid)`: resolves item → set → source.
    - Game/quiz items use their pack.
    - Guide items use their guide.
    - Daily question items use `questions.construct`.
- **Uniqueness:** a test asserts **no two packs share a source** and no two daily constructs share a source. At least 25 packs plus the daily constructs in use each get a fitting, distinct source. Guides may reuse their pack's source only if no closer source exists; prefer distinct.
- **UI:** a text button "Bu, ilişkinizi nasıl güçlendirir?" **directly under the question** on the question detail, round/quiz/game item card and guide step. It opens a bottom sheet with:
  - "Ne diyor": 2–3 plain Turkish sentences.
  - "Bu sette nasıl kullanıyoruz": 1–2 sentences specific to the set.
  - "Sınırları": what the research does not show.
  - The full citation and a "Makaleyi aç" link (DOI/URL, opens externally).
  - No numbers or percentages unless quoted verbatim with the source.
  - Visible before answering; it must not reveal anything about the partner.
  - The existing ⓘ "Bu soru neden burada?" (`lib/features/question/presentation/widgets/why_this_question.dart`) stays item-level. Avoid duplicate visual weight: the new button is the primary entry, the ⓘ can live inside the sheet.
- **Candidate sources** (verify each via Crossref before use: `curl "https://api.crossref.org/works?query.bibliographic=<title>&rows=3"`; store the DOI only if title, year and first author match; drop anything you cannot verify):
  - Gable, Reis, Impett & Asher 2004, "What do you do when things go right?" (JPSP) → iyi haber / capitalization.
  - Algoe 2012, "Find, remind, and bind" (Social and Personality Psychology Compass) → takdir/minnet.
  - Gordon, Impett, Kogan, Oveis & Keltner 2012, "To have and to hold: Gratitude promotes relationship maintenance in intimate bonds" (JPSP) → teşekkür guides.
  - Aron, Melinat, Aron, Vallone & Bator 1997, "The experimental generation of interpersonal closeness" (PSPB) → derin sorular / tanışma.
  - Aron, Norman, Aron, McKenna & Heyman 2000, "Couples' shared participation in novel and arousing activities and experienced relationship quality" (JPSP) → macera / yeni deneyim / buluşma fikirleri.
  - Driver & Gottman 2004, "Daily marital interactions and positive affect during marital conflict among newlywed couples" (Family Process) → gündelik bağlantı / bids.
  - Gottman, Coan, Carrère & Swanson 1998, "Predicting marital happiness and stability from newlywed interactions" (Journal of Marriage and the Family) → onarım / çatışma.
  - Hazan & Shaver 1987, "Romantic love conceptualized as an attachment process" (JPSP) → bağlanma / güven.
  - Feeney & Collins 2001, "Predictors of caregiving in adult intimate relationships: An attachment theoretical perspective" (JPSP) → destek.
  - Laurenceau, Barrett & Pietromonaco 1998, "Intimacy as an interpersonal process" (JPSP) → açılma / yakınlık.
  - Reis, Clark & Holmes 2004, "Perceived partner responsiveness as an organizing construct in the study of intimacy and closeness" (Handbook of Closeness and Intimacy) → anlaşılmak.
  - Murray, Holmes & Griffin 1996, "The benefits of positive illusions" (JPSP) → partneri iyi görmek.
  - Slatcher 2010, "When Harry and Sally met Dick and Jane: Creating closeness between couples" (Personal Relationships) → arkadaşlar.
  - Bryant, Conger & Meehan 2001, "The influence of in-laws on change in marital success" (Journal of Marriage and Family) → aile / kayınlar.
  - Dew, Britt & Huston 2012, "Examining the relationship between financial issues and divorce" (Family Relations) → para.
  - Jiang & Hancock 2013, "Absence makes the communication grow fonder" (Journal of Communication) → uzak mesafe.
  - Montesi, Fauber, Gordon & Heimberg 2011, "The specific importance of communicating about sex to couples' sexual and overall relationship satisfaction" (JSPR) → flörtöz / intimacy (only for couples with mutual consent).
  - Aune & Wong 2002, "Antecedents and consequences of adult play in romantic relationships" (Personal Relationships) → eğlenceli / oyun.
  - Add more real sources as needed for remaining packs (check `content_packs` for the full list). Same verification.
- **Copy rules:** natural modern Turkish; no therapy-bot tone; no promises ("ilişkinizi kurtarır" ✗). Use "…destekleyebilir", "…kolaylaştırabilir".
- **Content depth — "Yolculuklar" (Atcha+):** 3 multi-day journeys built from existing guides and questions only (no new unverified content):
  - "Yeniden yakınlaşmak", 5 days.
  - "Takdiri görünür kılmak", 5 days.
  - "Birlikte geleceği konuşmak", 5 days.
  - Each day opens one guide or set. Progress is server-side per couple. Never punish a missed day: no streaks, no warnings.
  - Data: `journeys`, `journey_steps`, `couple_journey_progress` with RLS, RPCs and tests.
  - UI: Keşfet section "Yolculuklar" with the evidence button on each journey.
- **Accept:**
  - Backend tests: mapping coverage, uniqueness, RPC access, journeys progress isolation.
  - Content validator extended.
  - Every shown citation present in `docs/1.0.3_EVIDENCE_SOURCES.md` with its Crossref match.
  - Widget tests for the button placement and sheet.
  - Renders in both themes.

### 3.3 Conversation (10)
- W9 realtime everywhere, plus W3 inbox.
- **Quote reply:** long-press a message → "Yanıtla" shows a quoted bar. Server: `reply_to uuid null` on `discussion_messages` (same thread only).
- **Reactions on individual messages:** long-press → quick reactions (existing picker set). Server table with RLS.
- **Photo messages in Konuş threads:** reuse `couple-media` storage path rules and the media janitor; ≤ 10 MB; re-encode like memory photos; signed URLs; deleted with the thread or account.
- **Accept:** backend tests (isolation, path validation, cascade, janitor queue); widget tests; hosted probe includes a quoted reply and a photo message.

### 3.4 Memories (8)
- **Galeri / Zaman çizelgesi toggle:** the timeline is grouped by year → month with counts and is lazily paged.
- **D-day counters:** on Important Dates and Biz "Yaklaşan" ("12 gün kaldı" / "1.078. gün"), balanced per W7.
- **Konuş photo → memory:** "Anılara ekle" on a photo message creates a memory with that photo.
- **Accept:** tests and renders.

### 3.5 Personalization (≥ 7.2)
- W6 quick access (theme, notifications, name, photo).
- Per-category notification prefs.
- Widget name privacy.
- **Keşfet "Size göre" row:** ordered softly by stage + interests (labelled "İlgi alanlarınıza göre"). Never hides anything.
- **Accept:** tests prove ordering is soft and private (partner can't read the other's prefs).

### 3.6 Retention (8)
- W3 inbox, W10 widget, per-category prefs, Dürt from the inbox, exact deep links (already shipped).
- **Accept:** as in W3/W10.

### 3.7 IA/UX (7)
- W1, W2, W3 (single home for "Sıra sende"), W6, W7.
- Remove any remaining duplicate entry points.
- Terminology stays canonical (Atcha+, Konu, Rehber, Yolculuk, Buluşma fikri).

### 3.8 Performance (4)
- W4 precache and placeholders.
- Pulses refresh only the affected providers.
- Lists stay lazy.
- Images decode at bucket sizes.
- No animation > 300 ms on navigation paths.
- **Accept:** tests that count provider rebuilds on a pulse (only the targeted one rebuilds); no `Image` without `cacheWidth`/bucketed provider in new code (grep check in a test).

### 3.9 Accessibility (3)
- New surfaces have semantics labels, ≥ 48 dp targets, 2× text goldens, reduce-motion respected, and contrast tests including the new paper tones.

### 3.10 Trust (3)
- Evidence sheets cite verified sources only, with "Sınırları".
- The widget never shows answer or message text.
- The unlink capability stays reachable inside Güvenlik.

### 3.11 Premium (3)
- **Paywall shows the real split:**
  - Free forever: Anılar, Konuş (incl. photos), Biz, the evidence explanations, the widget, one Today experience after the preview.
  - Atcha+: all Today experiences, Keşfet rounds and guides, Yolculuklar, custom questions.
- Couple-shared, the 72 h preview state, a visible "Satın alımları geri yükle".
- **Accept:** widget tests for preview, free and paid states; renders both themes.

## 4. Backend checklist for every new migration
- RLS on new tables. Revoke from public/anon. Definer functions with `set search_path = public`.
- No `SECURITY DEFINER` function executable by anon. Realtime publishes only `couple_pulse`.
- Cascades on account deletion. Run `backend_test/test/v103_account_deletion_test.dart` and extend it to the new tables (inbox_state, message replies/reactions/photos, journeys progress, evidence is global).
- Update `tool/deploy/quality_smoke.mjs` with the new contracts: inbox, set_evidence, journeys, message reply/photo, notification category prefs. It must keep failing loudly on cleanup errors.

## 5. Environment facts (save time)

- **Toolchain paths:**
  - Flutter: `/Users/selmanyilmaz/development/flutter/bin` (add to PATH).
  - Deno: `tool/.stack/bin/deno`.
  - Node 20: `/opt/homebrew/opt/node@20/bin/node`.
- **Host `flutter test` fails** (the Xcode license is not accepted, so the `objective_c` native hook breaks). Run tests in Docker:
  - Functional (fast, stable): `ATCHA_FLUTTER_SDK=/Users/selmanyilmaz/development/flutter ATCHA_FLUTTER_PLATFORM=linux/arm64 ATCHA_FLUTTER_CONCURRENCY=3 tool/flutter_linux/run.sh --exclude-tags golden`.
  - Goldens: reference platform amd64, `ATCHA_FLUTTER_STATE=$PWD/tool/.stack/linux_flutter tool/flutter_linux/run.sh --tags golden [--update-goldens]`.
    - The emulated container **can hang** (0 % CPU). Watch log growth and stop/restart if stalled.
    - `--update-goldens` writes into `tool/.stack/linux_flutter/work`; copy changed PNGs back into the repo and **review them** (contact sheets) before committing.
    - Every golden test file must carry `@Tags(['golden'])`.
  - A "file not found" right after rsync is a transient Docker file-sharing glitch: retry once.
- **Screen renders:** `SCREENS_DEVICES=iphone15 SCREENS_OUT=<dir> tool/flutter_linux/run.sh --dart-define=SCREENS_THEME=yellow|red screens_test/<file>_screens_test.dart`.
- **Backend tests:**
  - Local verification stack: Docker project `atcha-verification` (start with `ATCHA_SKIP_DEV_COUPLE=1 tool/local_stack/docker.sh` if it is down).
  - Run: `cd backend_test && ATCHA_STACK_ENV=../tool/.stack/docker/env dart test`.
  - Apply a new migration to the running stack: `docker exec -i supabase_db_atcha-verification psql -U postgres -d postgres -v ON_ERROR_STOP=1 < file.sql`.
- **Edge functions:** `cd supabase/functions && ../../tool/.stack/bin/deno task test && ... task check && deno lint && deno fmt --check`. Deploy only functions whose code changed: `supabase functions deploy <fn> --project-ref fbjmfrfafdmpanbmjhlj --use-api`.
- **Hosted smoke:** `ATCHA_SMOKE_URL=https://fbjmfrfafdmpanbmjhlj.supabase.co ATCHA_SMOKE_KEYS=tool/.stack/recovery/hosted-keys.json node tool/deploy/quality_smoke.mjs`.
- **Disk:** keep ≥ 5 GB free; delete only your own temporary DBs/copies.
- **Tooling failures:** `strings` is blocked by the Xcode license (use Python for binary search). WebSearch/WebFetch may fail in this harness; use the built-in browser for reading pages.

## 6. Verification order
1. Analyzer clean.
2. Flutter functional (arm64), 0 failures.
3. Backend full suite plus the Realtime file alone.
4. Edge tests, check, lint, fmt.
5. Content validator + selector simulation (`backend_test/test/v103_selection_test.dart`).
6. `verify_v103_upgrade.py` (fresh + upgrade + parity).
7. Deploy migrations and changed functions to production.
8. Hosted smoke (3 consecutive passes) + Realtime/inbox/message probes; baseline counts restored.
9. Goldens regenerated, reviewed, then verified without `--update-goldens`.
10. Feedback renders (`screens_test/feedback_screens_test.dart`) plus renders of every new screen, both themes, reviewed.
11. APK build and audit (§7).

Classify every failure as STALE EXPECTATION or REAL REGRESSION. Never delete a test unless the feature it covers was removed by design; say so in the commit.

## 7. APK (production, no test mode)
- Version `1.0.3+11` in `pubspec.yaml`.
- Build with `PATH=/Users/selmanyilmaz/development/flutter/bin:$PATH tool/deploy/build_clients.sh apk`. It reads the gitignored `tool/deploy/client.env` (hosted URL, anon key, public Firebase config) and refuses server keys and dev markers.
- **Audit:**
  - Identity: `app.atcha.atcha`, label "Atcha HS", 1.0.3 (11), certificate SHA-256 `aa81e6a05c7b159f91803defba798c6574c3172753f4286051bef71bb0ed6921` via build-tools `aapt2` + `apksigner`.
  - Search the unzipped APK (Python, not `strings`) for: localhost/127.0.0.1/10.0.2.2/192.168./local ports, service_role, private keys, DB URLs, FCM service account, cron secret, test e-mails, dev sign-in. Explain every hit (known benign: engine `127.0.0.1`, dev-sign-in host check literal, Supabase SDK `sb_secret_` guard).
  - Widget receivers present.
- **Copies:** rename the existing `~/Desktop/Atcha-HS-1.0.3.apk` (build 10) to `~/Desktop/Atcha-HS-1.0.3-build10.apk`, then copy the new one to `~/Desktop/Atcha-HS-1.0.3.apk`. Record bytes and sha256.
- **Drive + e-mail:**
  - If the Claude in Chrome extension is connected and signed in as `slmnylmz2002@gmail.com`: upload to My Drive root as `Atcha-HS-1.0.3.apk`, access **restricted** (private), and do not delete earlier files.
    - The extension's upload tool caps at 10 MB. Serve the APK from `127.0.0.1` with CORS and `Access-Control-Allow-Private-Network: true` headers, fetch it inside the Drive page and set it on Drive's file input through `DataTransfer`.
  - Then send from and to `slmnylmz2002@gmail.com`, subject **"Atcha HS 1.0.3 — Production APK"**, with the private link.
  - Otherwise leave both to the owner, with the ready-to-paste text in the report.

## 8. Docs, commit, push
- Update `PROGRESS.md`: the leadership-plan table gets the final scores and proof. Also update `docs/1.0.3_REGRESSION_RECOVERY.md` (new migrations, probes, tests) and `docs/1.0.3_COMPETITIVE_RESEARCH.md` (new scores and why).
- Create `docs/1.0.3_EVIDENCE_SOURCES.md` (every source, Crossref match, the sets it serves).
- Logical commits; push; `git rev-parse HEAD` == `git rev-parse @{u}`; clean tree. Never commit secrets, temporary DBs, scratch scripts or build outputs.

## 9. Final report (Turkish, concise)
- **A.** What changed per W1–W10 and §3 (one line each).
- **B.** Migrations deployed, data preservation proof.
- **C.** Realtime probe results per surface (latency).
- **D.** Tests table: suite | passed | failed | notes.
- **E.** Score table vs Paired, Agapé, Between, Widgetable, with **proof per category**. Every category must meet its §1 target; if one does not, say so plainly and why.
- **F.** APK facts.
- **G.** Drive/e-mail status.
- **H.** Git.
- **I.** Remaining items: store review, device checks, iOS, missing owner assets if any.
