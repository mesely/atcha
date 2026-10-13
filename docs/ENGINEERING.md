# Atcha HS: engineering notes

Atcha is a two-person app: a Flutter client (Riverpod, go_router) on Supabase
(Postgres, Realtime, Storage, Edge Functions). These notes record the
engineering decisions the code actually makes, where they live, and the
measurements behind the 1.0.6 hardening pass. This is not the README.

---

## 1. Principles and patterns in the code

### Server-authoritative state
- **Where:** every shared action goes through a `SECURITY DEFINER` RPC that
  validates and decides: `submit_answer` → `normalize_answer`, `duel_pick`,
  `checkin_save`, `discussion_history`.
- **Why:** two phones act on the same data. If a client decided a result, the
  two phones could disagree.
- **Example:** in Haftanın Düellosu, `duel_pick` locks the couple's match
  row (`for update`) and drops stale taps from an older round (`p_next`).
  The round advances only when both picks are present and equal; different
  picks set `conflict` and the round stays open.
- **On the client:** `duel_screen.dart` shows only your own tap at once
  (`_myPending`). Your partner's side always comes from the server
  (`partner_pick`) and is never guessed.

### Observer: realtime signals carry no content
- **Where:** `lib/core/realtime/couple_pulse.dart` and
  `lib/core/realtime/broadcast_channels.dart`.
- **Couple pulse:** Postgres changes on the `couple_pulse` table name a
  *topic* (today, sessions, memories, inbox, …). The matching providers
  refetch. No content travels in the signal.
- **Broadcast:** short-lived phone-to-phone events: "typing", "the duel
  changed". The receiver refetches the authoritative state over RLS-checked
  RPCs.
- **Problem solved:** live updates without polling, and no private content
  in the realtime channel. The duel's old 4 s poll is now a 15 s fallback
  for a dropped channel only. Realtime does the work, and a (re)subscribe
  triggers a catch-up refetch.

### Clear lifecycle ownership: one shared channel per name
- **Where:** `BroadcastChannels` (one per Supabase client, through
  `broadcastChannelsProvider`), used by `SupabaseTypingChannel` and
  `SupabaseDuelSignal`.
- **What it does:** keeps one Realtime channel per name with a counted
  listener set. The last listener out removes the channel.
- **Problem solved:** before 1.0.6, each feature kept its own
  `name → channel` map. Reopening a screen on top of itself could
  subscribe twice, and a closing screen could remove a channel that the
  newer screen was still using.
- **Tests:** "reopening the duel never stacks subscriptions" and "one
  shared channel per name, released with the last listener" in
  `test/features/polish/v106_test.dart`.

### Single source of truth
- **Profile photos:** one resolver, `avatarImageProvider` (plus `my…` /
  `partner…`), in `features/session/presentation/avatar_providers.dart`.
  The duel's picker avatars use it too, falling back to the initial when
  there is no photo.
- **Stored memory photos:** `storedPhotoProvider` keys the image by its
  storage *path*, never by the signed URL. Re-signing therefore never
  invalidates the memory or disk cache.
- **Removed duplicate:** the old `photoUrlProvider` and its app-level
  prewarm loop duplicated that path and were removed.

### Request deduplication and caching
- **Signed avatar URLs:** `avatarUrlProvider` keeps each one for 45 minutes
  (the URLs live an hour). Scrolling back never re-signs, and an open
  screen never shows an expired link.
- **Image cache:** `main.dart` raises the image cache to 180 MB, because the
  default fills after about a dozen large photos.

### Image decode sizing
- **Avatars:** decoded through `ResizeImage` at `avatarDecodeWidth = 240` px
  (about 80 logical px × 3), never at the photo's own size.
- **Memory photos:** decoded at `photoDecodeWidth`. Only the zoomable viewer
  decodes the full photo.

### Lazy rendering
- **Where:** `guides_screen.dart` (Yolculuklar).
- **What changed:** the 40+ journey rows were in one eager column. They are
  now a `SliverList.builder` over pre-computed rows, built as they near the
  viewport, so their cover art decodes only then. The duplicate
  `IntrinsicHeight` passes of the old rows are gone.
- **Measured:** journey rows built on open went from 7 to 2 of 43. A test
  asserts the bound.

### Startup work in parallel
- **Where:** `main.dart`.
- **What it does:** `SharedPreferences.getInstance()`, the phone
  orientation lock and `Supabase.initialize` run side by side. The first
  frame waits only for what it needs.

### Offline outbox and idempotent writes
- **Where:** `lib/core/offline/outbox.dart`.
- **What it does:** writes made offline are queued, retried with backoff
  for transient failures, and parked (never auto-retried) when the server
  rejects them for good.
- **Why retries are safe:** answers carry a unique `client_id` and upsert
  on `(item_id, user_id)`, so a retried write is harmless.

### Least privilege / RLS
- **Couple scope:** every table is couple-scoped by RLS. RPCs derive the
  couple from `auth.uid()` via `my_couple_id()` and never take a couple id
  from the client.
- **Internal helpers:** functions such as `discussion_row`,
  `activity_recency` and `duel_match_json` are revoked from
  `anon`/`authenticated` and run only inside other RPCs.
- **Search path:** every `SECURITY DEFINER` function pins
  `search_path = public`.
- **Analytics:** a closed list of events with whitelisted property keys.
  Content is never sent.

### Graceful degradation
- **Missing client:** `NoTypingChannel`, `NoDuelSignal` and
  `SilentPulseSource` stand in when there is no Supabase client (config
  error, tests). The feature then works without live updates instead of
  failing.
- **Missing photo:** a photo that cannot be signed shows the initial, not
  an error.

### Backward-compatible data rules
- **Kaç Kalp scale:** 1.0.6 makes Kaç Kalp? 1–5 hearts. The server refuses
  a *new* 0 (`normalize_answer`), and `AnswerRules` refuses it on the
  client.
- **Old zeros:** stored zero answers are never rewritten, and
  `ScaleAnswer(0)` still parses and renders.
- **Check-in exception:** the monthly check-in keeps its explicit "Hiç"
  through its own RPC (`HeartsComposer(allowZero: true)`).

### KISS / YAGNI / DRY
- **Dead code removed:** in 1.0.6, the unused Insights screen and
  `daily_insight` (about 1,100 lines with tests) and 369 unused
  localization keys. gen-l10n is compile-time, so `flutter analyze` proves
  none were still referenced.
- **One broadcast implementation:** typing and the duel share it instead of
  two near-identical copies.
- **Not added, on purpose:** no repository/use-case layers beyond the
  existing `*Repository` classes over RPCs, no object pooling (no measured
  allocation hot path), and no extra singletons (Riverpod providers own
  lifetimes).

---

## 2. Measured performance (1.0.6)

### `discussion_history` (Konuşmalar list)

The largest DB consumer in production `pg_stat_statements` was
`discussion_history`: ~764 ms mean, 528 calls, ~403 s of total DB time.
Indexes already covered every path. Both problems were query *shape*:

1. **Recency computed twice per activity:** it called
   `activity_recency(a.id)` twice for every candidate activity, before the
   30-row limit.
   - **Fix:** aggregate the couple's answers and messages once
     (set-based) and run the per-row work only for returned rows.
2. **`partner_id()` evaluated per row:** inside `activity_recency`,
   `activity_progress` and `discussion_row`, the inline call ran once per
   event or item row. Each call is two `couple_members` lookups behind a
   `SECURITY DEFINER` boundary. Data access for 30 rows was 1.3 ms; the
   rest was this repeated call.
   - **Fix:** `(select public.partner_id())` becomes one InitPlan per call.
   - **Note:** a subquery joined in its place gets flattened back into
     per-row calls, which the first prototype showed.

Migration: `supabase/migrations/20261014004000_v106_discussion_perf.sql`.

Measured on production data, for the busiest real couple and the default
page (30 rows):

| Step | Time |
|---|---|
| Before (1.0.5 function) | ~500–535 ms |
| Set-based history only | ~320–365 ms |
| `discussion_row` alone for the 30 rows, before helper fix | ~320–370 ms |
| `activity_recency` × 30 | 120 → 32 ms |
| `activity_progress` × 30 | 58 → 32 ms |
| **After (both fixes), same transaction** | **~140–175 ms** (old: ~500–507 ms) |
| After deploy, `EXPLAIN ANALYZE` as `authenticated` | ~180–205 ms |

That is about 3× faster for the same output.

How the equivalence was verified, before deploying, in a rolled-back
production transaction:
- **Output:** the exact migration was applied and compared with the
  previous functions for both couple members and an uncoupled user, all
  four filters (`all`, `question`, `quiz`, `game`), the full list, the
  default page, and cursor-paged walks of 7. Result: 60/60 result sets
  identical.
- **Paging:** the paged walks add up to exactly the full list.
- **Isolation:** no row from another couple. An unauthenticated call and an
  invalid filter still raise.
- **Helpers:** `activity_recency` and `activity_progress` matched on all 96
  of the couple's activities.
- **Grants:** checked after deploy; unchanged.

### Client
- **Yolculuklar:** journey rows built on open went from 7 to 2 (of 43).
- **Duel refresh:** a 4 s periodic refetch became a Realtime refetch plus a
  15 s fallback.

---

## 3. HCI / design principles in the existing UI

Each note names where the principle is visible. Nothing here was
redesigned for 1.0.6.

- **Feedback / visibility of system status:**
  - *Duel:* each side shows the photo of whoever picked it, as soon as they
    pick. The status line says whose turn it is ("Hilal seçiyor…"), when you
    differ, and "Anlaştınız" before the next round.
  - *Typing:* the conversation shows "<partner> yazıyor" while the partner
    types.
  - *Offline outbox:* the answer screen shows a pending answer as queued,
    and a server-rejected one as failed with a retry, instead of dropping
    it.
- **Recognition over recall:**
  - *Duel:* faces on the chosen side instead of a text "partner picked A".
  - *Kaç Kalp?:* hearts rated 1/5 … 5/5 as filled glass hearts instead of
    a numeric scale.
- **Error prevention:**
  - *Sırala:* a ranking is a draft until "Sıralamam bu". Opening the round
    or rebuilding never submits.
  - *Kaç Kalp?:* the scale has no ambiguous zero.
- **Hick–Hyman Law (fewer, clearer choices):**
  - *Duel:* exactly two sides per round.
  - *Kaç Kalp?:* five hearts after removing "Hiç".
  - *Yolculuklar:* journeys are grouped under category headers, so the
    choice is made in small sets.
- **Fitts's Law:** the two duel sides are large side-by-side tap areas
  across the content width. Sırala offers drag handles *and* up/down arrow
  buttons (also exposed to screen readers as "Yukarı/Aşağı taşı").
- **Progressive disclosure:**
  - *Conversation rows:* a one-line preview of the latest message. The
    thread opens on tap.
  - *Duel results:* shown only when the bracket finishes.
- **Consistency:**
  - *Partners:* you always on the left in your own colour, your partner in
    rose (`AvatarRole.you` / `.partner`), across Duel, Konuşmalar and
    answers.
  - *Visual system:* one token set (`docs/design-system.md`).
- **Restrained glassmorphism:** `BackdropFilter` is used in only three
  places in the design system (`surfaces.dart` ×2, `feedback.dart`).
  Content surfaces are opaque paper, which keeps blur off scrolling lists.
- **Gestalt (proximity / common region):** a partner's photo sits *inside*
  the side they picked, so the pairing reads as one unit.

---

## 4. Languages and content (1.0.7)

### Interface: one registry, ARB, ICU
- **Registry:** `lib/l10n/locale_registry.dart` (`atchaLocales`) is the
  only list of languages: tr, en, es, pt-BR, de, fr, uk, each with a
  native name and a content depth (`full`: tr/en/es/pt-BR, `core`:
  de/fr/uk). MaterialApp, the picker, content selection and push copy read it.
- **Strings:** `lib/l10n/app_<lang>.arb` (template `app_tr.arb`), compiled by
  `flutter gen-l10n` into `lib/l10n/generated/`. Plurals and selects are ICU
  (`{count, plural, =1{…} other{…}}`; Ukrainian one/few/many where a form
  must agree). `tool/v107/arb_add.py` adds a key to all seven files and
  checks placeholders.
- **Choice and persistence:** Ayarlar → Dil. `appLocaleProvider` keeps an
  explicit choice on the device (`app.locale`, survives sign-out) and syncs
  it to `profiles.locale`; null follows the phone. The picker shows
  `🇺🇦 Українська` — the only flag in the app.
- **Fallback:** the phone's language when Atcha speaks it, else English.
  Content resolves reader's language → English → Turkish (`resolveContent`),
  never a mix within one text and never a raw key.
- **Outside widgets:** `l10nForTag(tag)` gives strings for notifications,
  the Android/iOS widget labels (`widgetLabels`) and the iOS local reminder.
- **Names:** only Turkish inflects a partner's name (`turkishCase`:
  Hilal'le, Hilal'i). Every other language places the name in the
  nominative ("Name: …", "… · Name"); Ukrainian cases are never generated.
- **Terms:** `docs/terminology.md` (one word per concept per language).
- **Scripts:** the bundled Inter/Fraunces are Latin subsets. Six
  Cyrillic-only Inter instances (`InterCyrillic`, `InterCyrillicDisplay`,
  ~27 KB each, `tool/design/make_fonts.py <dir> assets/fonts cyrillic`) are
  the `fontFamilyFallback` of every type style, so Latin renders exactly as
  before and Ukrainian is set in Inter instead of the phone's font. Fraunces
  has no Cyrillic: Ukrainian headlines use Inter Display. A new script
  (Arabic, Persian, CJK) needs its own fallback family the same way.
- **Capitals:** `localUpper(context, text)` applies Turkish dotted/dotless i
  for Turkish readers only (`DEINE`, not `DEİNE`); a name's initial keeps
  `trUpper`.
- **No partial-language copy:** a smaller catalog falls back quietly
  (`resolveContent`); no language is labelled "core" or "coming soon".

### Content: one identity, many renderings
- **Stable identity:** a question, pack, game, guide, date idea or duel has
  one id. Languages live *inside* its jsonb maps (`prompt`, `options[].label`,
  `scale_labels`, `follow_up`, `title`, `description` …), so adding a
  language never creates a new item or touches history.
- **Three levels:**
  - *Global* (`locales is null`): any couple; shown in the reader's
    language with the fallback above.
  - *Culturally adapted:* same id and concept, the language's text adapts
    its example (Turkish coffee → café / cafezinho / Filterkaffee) where that
    is natural; ids and option ids stay, so answers stay comparable.
  - *Locale-bound* (`locales = {tr}`): bayram, kız isteme, takı, kayın
    scenarios, food duels… only reach couples whose languages are all in the
    list (`content_fits(locales, couple_languages(couple))`).
- **Selection prefers what the couple can read:** `pick_daily_question` and
  `ensure_daily_rounds` sort content written in every language the couple
  uses first (`prompt ?& langs`), then fall back.
- **Coverage (production, 1.0.7):** 1,760 active questions (in active
  packs); 1,424 global, 336 Turkey-bound. en 1,742 (the rest are
  Turkey-bound), es and pt-BR all 1,424 global; de, fr and uk a core of 879
  (274 daily, the game packs a normal week rotates through). Game names, 22 global packs, 9 global duels (64 options
  each), 44 guides, 100 date ideas and the evidence behind every ⓘ exist in
  all seven languages.
- **Pipeline:** sources in `tool/v107/content/`, builders
  `build_content_migration.py` (`--wave 2/3`), `build_catalog_migration.py`,
  `build_catalog_wave2.py` (`--evidence`). Every migration is additive
  (`||` into maps, `insert … on conflict do nothing`).
- **Verification:** `tool/v105/verify.mjs` (PGlite, whole migration chain)
  asserts a tr+en couple shares one daily pick, can never reach Turkey-bound
  content, a German couple is steered to German content, catalog names
  exist in every language, couples stay isolated. Each production deploy
  ran first in an aborted transaction comparing Turkish/English text,
  option ids, metadata and history counts before/after.

### Two partners, two languages
Selection is per couple, never per person: both partners get the same
question id, the same round and the same duel. Each phone renders the item
in its own language from the same row; answers attach to the same
`activity_items` row, options are compared by id (and duel picks by
index), so "same" / "different" is language-independent. A couple's
languages (`couple_languages`) steer selection toward content written in
both.

### What is never translated
Memories, messages, custom questions, written answers and comments are the
couple's own words. They are stored and shown exactly as written: no
machine translation, no server rewriting, nothing sent to a third party.

### Performance of the language layer
- Generated localizations are compiled code; only the active locale's class
  is instantiated. No catalogue is fetched at start-up.
- Content rows carry their language maps (a few hundred bytes per item);
  the client never loads "all languages" separately.
- Production timings (busiest couple, 100 activities, warm):
  `pick_daily_question` ≈ 3 ms, `pack_catalog` ≈ 19 ms, `couple_languages`
  < 0.1 ms, `discussion_history` 139–171 ms (1.0.6: 140–205 ms — no
  regression). First call on a cold connection: 165–255 ms (plan caching).

## 5. 1.0.7 lock: patterns added in the final pass

- **Today's art (`AtchaArtwork.forToday`):** each topic mood has three looks
  (`topicVariants`). The question, quiz and game ask in that fixed order and
  each takes its topic's first look no earlier card took, falling back to
  the family art. Pure function of the day's pack ids: same art on every
  rebuild, no state, no flicker; only the three chosen images are decoded
  (64 px buckets). The question's own screen uses the same first look.
- **Round drafts:** in a game round a pick is a draft (`AnswerDraftStore`,
  per user and item, survives a restart) until "Gönder" on the last card;
  then every new or changed answer goes through the outbox. Going back can
  change any answer that has not opened; `submit_answer` stays the judge
  (it refuses once an item is revealed). Quick picks still move on by
  themselves except on the last card.
- **Messages:** swipe right to reply (row-local drag state, implicit spring
  back, no controller per message), long press for Copy / Reply / Edit /
  Delete. Edit and delete are your own messages only (`edit_message`,
  `delete_message`, migration 4800): delete is for both of you, replies keep
  their place without the quote, a change pulses the open thread on the
  existing channel; the pulse trigger never blocks a cascade.
- **Geçmiş:** a conversation appears only when one of you saved it
  (`savedConversationDays`); the day's finished activities stay as history.
- **Results:** Kaç Kalp? answers are the five glass hearts (`HeartsAnswer`),
  the number in semantics only; the duel result is the shared champion with
  both photos; "Bu ay nasılız?" is actionable in every state on the same
  `checkin_*` RPCs.

## 6. Platforms: what works where (1.0.7)

| Capability | Android | iPhone (free account, today) | iPhone (paid account) |
|---|---|---|---|
| Remote push (partner answered, messages…) | FCM, working | not available | ready: `IOS_REMOTE_PUSH=true` + APNs key (`tool/ios/enable_paid_account.md`) |
| Daily reminder | server push | local notification, 7 languages | remote or local |
| Home-screen widget | working, 7 languages (live text from ARB; picker name, description and first frame from `res/values-*`), no private text | not available (App Groups) | WidgetKit target ready (`ios/AtchaWidget`), same labels |
| Crash reporting | Crashlytics (release, type + stack only) | started in release with the iOS Firebase app id (no entitlement needed); no report seen in the console yet | same |
| Everything else | same app | same app | same app |

Nothing in this table claims more than was run: Android widget/push were
built and checked on Android; WidgetKit and APNs have not run on a device.
