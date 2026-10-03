# ATCHA architecture

Binding engineering contract. Change it deliberately, not incidentally.

## Decisions

| Area | Decision | Why |
|---|---|---|
| Backend | **Supabase** (Postgres + RLS, GoTrue auth, Storage, Edge Functions, pg_cron) | Relationship data is relational (couples, members, items, answers). The reveal rule and couple isolation are expressed once in SQL/RLS and enforced for every client path. Firebase rules can express isolation but not a "visible only when both rows exist" join cheaply. |
| State | **Riverpod 3** (`flutter_riverpod`), no code generation | Testable provider overrides, async state, no build_runner. |
| Routing | **go_router** with a redirect driven by session state | Declarative deep links (`/i/<code>` invites, notification targets). |
| Models | Hand-written immutable classes with `fromJson` | Small surface; no codegen. |
| Localization | `flutter gen-l10n`, ARB in `lib/l10n/`, **Turkish is the template locale** | No hardcoded UI strings. Content (questions) is localized in the database as `{"tr": …, "en": …}` maps. |
| Icons | `lucide_icons_flutter` | Thin line icons that suit the editorial monochrome; avoids the stock Material look. |
| Fonts | Instrument Serif (display) + Instrument Sans (UI), bundled (OFL) | Full Turkish coverage, no runtime font fetching. |
| Purchases | `in_app_purchase` + `verify-purchase` edge function | Store-localized prices; server-side receipt validation; entitlements live in Postgres. |
| Push | Outbox table → `push-dispatch` edge function → FCM HTTP v1 | Payloads carry `kind` + ids only; copy is rendered server-side; no sensitive content. |

## Repository layout

```
lib/
  main.dart                 entry: env → Supabase.initialize → ProviderScope → AtchaApp
  app/                      app.dart (MaterialApp.router), router.dart, env.dart
  core/                     cross-cutting infrastructure (no feature logic)
    supabase/               client provider, error mapping (PostgrestException → AppFailure)
    offline/                connectivity provider, persistent outbox for answer submission
    analytics/              Analytics interface + SupabaseAnalytics (first-party `track` RPC)
    text/                   Turkish-aware casing (`trUpper`), formatting helpers
    time/                   clock provider (injectable for tests)
  design/                   the design system — the ONLY place colors, type, spacing live
    tokens.dart             AtchaColors (ThemeExtension), AtchaSpace, AtchaRadius, AtchaMotion
    typography.dart         AtchaType
    theme.dart              buildTheme(Brightness)
    components/             reusable widgets (buttons, cards, question card, reveal, etc.)
  l10n/                     app_tr.arb (template), app_en.arb, generated output
  features/<feature>/
    data/                   repository (talks to Supabase), DTO parsing
    domain/                 immutable models, pure logic (state machines, scoring display)
    presentation/           screens, feature widgets, Riverpod notifiers
supabase/
  migrations/               schema, RLS, RPCs (source of truth for security)
  seed.sql                  curated Turkish content (game types, packs, questions, date ideas)
  functions/                Deno edge functions
tool/local_stack/           local Postgres + GoTrue + PostgREST stack for tests
backend_test/               Dart test package: integration + adversarial security tests over HTTP
test/                       Flutter unit/widget/golden tests
integration_test/           on-device flows
docs/                       this file, design-system.md, security.md, research/
```

Features: `auth`, `onboarding`, `couple` (session state, invite/link/unlink), `today`, `question` (answer composer, reveal, reactions), `play` (catalog, theme catalog, game session, results, prediction), `guides` (Rehberler), `saved` (saved reveals), `insights` (insights v2), `custom_question` (Kendi sorunu sor), `us` (timeline, milestones, insights), `memories`, `dates` (important dates + date ideas), `premium`, `settings` (incl. avatar upload), `notifications`.

## Rules

1. **Security lives in SQL.** The client never decides who may see what. Partner answers are fetched with a plain `select` on `answers`; RLS returns them only after both partners answered. Never add client-side "hide until revealed" logic as the gate (UI may additionally hide, but the gate is RLS).
2. **Writes that change shared state go through RPCs** (`submit_answer`, `react`, `start_game`, `create_invite`, `accept_invite`, `leave_couple`, `complete_onboarding`, …). Direct table writes are allowed only for `memories`, `memory_media` (insert/delete), `important_dates`, `profiles` (whitelisted columns), `couples` (whitelisted columns), `notification_prefs`, `device_tokens` — all RLS-guarded.
3. **Error mapping.** RPCs raise stable codes in the exception message (`invite_invalid`, `invite_expired`, `already_connected`, `already_revealed`, `premium_required`, `free_limit_reached`, `partner_required`, `rate_limited`, `not_found`, `invalid_answer`, …). `core/supabase/failure.dart` maps them to a sealed `AppFailure` with localized messages. Never show raw exception text.
4. **Offline.** Answer submission goes through the persistent outbox with a client-generated `client_id` (idempotency key). The UI shows "Gönderiliyor / Bağlantı bekleniyor" and never loses an answer. Reads cache the last good Today payload.
5. **No hardcoded UI strings, colors, font sizes, paddings or radii in feature code.** Use `context.l10n`, `context.colors`, `AtchaType`, `AtchaSpace`, `AtchaRadius`.
6. **No sensitive data in logs or analytics.** `Analytics.track(name, props)` accepts only whitelisted non-content keys (mirrors SQL `track`). No `print`/`debugPrint` in shipped code.
7. **Every async UI state is explicit:** loading (skeleton, never an infinite spinner), error (message + retry), empty, offline.
8. **Testability.** Repositories are providers; tests override them with in-memory fakes that live under `test/`. No fake implementations in `lib/`.

## Key backend contracts (RPC → JSON)

- `get_session_state()` → `{user_id, display_name, avatar_path, onboarded, locale, allow_flirty, couple:{id,status:'solo'|'active'|'ended',relationship_start,connected_at,long_distance,timezone,flirty_enabled}, partner:{id,display_name,avatar_path}|null, pending_invite:{code,expires_at}|null}`. `allow_flirty` is the caller's own opt-in for the current couple; `flirty_enabled` is true only when both opted in. The partner's opt-in is never returned (O-11).
- `set_flirty_consent(p_allow)` → bool (whether flirty is now enabled for the couple); `my_flirty_consent()` → bool. Consent lives in `tone_consents` (own row readable only) and is scoped to one couple: a new partner starts from "no".
- `complete_onboarding(p_display_name, p_relationship_start, p_long_distance, p_timezone)`
- `create_invite()` → `[{code, expires_at}]`; `cancel_invite()`; `preview_invite(p_code)` → `[{inviter_name, expires_at}]`; `accept_invite(p_code)` → `[{couple_id, restored}]`; `leave_couple()`. Codes: 8 characters from `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (no 0/O/1/I). The server strips whitespace and dashes and uppercases, nothing else; anything else is `invite_invalid` and counts toward the rate limit, so the app validates the alphabet and length first (`isWellFormedInviteCode`). Accepting moves the joiner's solo memories (with photo rows) and important dates into the shared space, plus today's answer; older solo answers are discarded. On a restore, both partners' solo spaces are carried.
- `get_today(p_timezone)` → `{couple, me, partner, item:{id, activity_id, format:'text'|'choice'|'binary'|'scale'|'who', mode:'match'|'predict'|'who', allow_prediction, prompt:{tr,en}, options:[{id,label:{tr,en}}]|null, scale_labels, tone:'light'|'deep'|'flirty', pack_id, presentation, follow_up:{tr,en}|null, my_answered, partner_answered, revealed, revealed_at, my_opened, partner_opened}|null, open_count}`. `presentation` is the daily format: `'question'|'prediction'|'would_you_rather'|'check_in'|'memory_prompt'|'tiny_challenge'|'conversation'` (see *Daily rotation* below). `follow_up` is non-null only once the item is revealed, and only for questions that have one.
- `open_items()` → list of items (same shape + `day`, without `follow_up`)
- `submit_answer(p_item, p_value, p_prediction, p_client_id)` → item status. Values: `{"text": "…"}`, `{"choice": "a"}`, `{"scale": 1..5}`, `{"who": "me"|"partner"}`.
- `select * from answers where item_id = …` → own row always; partner row only when revealed.
- `mark_opened(p_item)`, `react(p_item, p_kind:'heart'|'me_too'|'didnt_know'|'lets_talk'|'laugh'|null, p_note)`; reactions readable via `select` on `reactions` after reveal. Works the same for daily, game, guide and custom items.
- `item_outcome(p_item)` → `{item_id, same, my_prediction:'hit'|'close'|'miss'|'pending'|null, partner_prediction, my_prediction_similarity, partner_prediction_similarity, follow_up:{tr,en}|null}` (revealed items only, else null). The similarities are pg_trgm scores 0–1 for free-text items: mine = my guess vs their answer; partner's = their guess about me vs my answer, shown while I judge it. UI shows them only as an "approximate" word, never a number. `judge_prediction(p_item, p_verdict:'exact'|'close'|'miss')`
- `start_game(p_game_type, p_pack, p_client_id)` → activity id. A client id already used by this couple for a game returns that game (also when two taps race); one used by another couple, or for another activity kind, is `invalid_request`.
- `get_session(p_activity)` → `{id, kind:'daily'|'game'|'guide'|'custom', game_type_id, pack_id, day, created_at, completed_at, created_by_me, guide_id, guide:{id,title,subtitle,category,minutes,tone,art}|null, steps:[step + item_id]|null (guides), items:[{id, position, format, mode, allow_prediction, prompt, options, scale_labels, tone, pack_id, presentation, activity_id, outcome, …status}]}`
- `list_sessions(p_limit = 20, p_kind = 'game')` → `[{id, kind, game_type_id, pack_id, guide_id, created_at, completed_at, created_by_me, total, my_answered, partner_answered, guide:{title,art,category,minutes}|null, item:{id,prompt,format,options,…status}|null (custom)}]`, in progress first. `p_kind` is `'game'|'guide'|'custom'`, anything else `invalid_request`.
- `play_catalog()` → `{is_premium, free_games_per_day, games:[{id,title,subtitle,mode,round_size,packs:[{id,title,description,tone,is_premium,locked,question_count}]}], date_ideas:{available,locked}}`. Packs carry counts only, never question bodies; flirty packs appear only when the couple allows flirty; daily-only packs are left out.
- `set_date_idea_saved(p_idea, p_saved)`: saved ideas are couple-shared (`saved_date_ideas`, members read; writes via this RPC only). A premium idea for a free couple is `not_found`. Solo saves carry over on join.
- `timeline(p_before, p_before_id, p_limit, p_types)` → `[{type, id, at, data}]`, ordered by `at desc, id asc`. Next page: pass the last row's `at` and `id`. With `p_before` alone it is an exclusive bound on `at` (date positioning; the 2-argument call shape still works). `p_limit` is capped at 100. **`p_types` null returns only `answer|game|memory|idea`** (installed clients drop unknown rows and would read a short page as the end, N-03); a client that renders more passes e.g. `{answer,game,guide,ask,memory,idea,saved}`. Row data: `answer {prompt,pack_id,tone,format,day,activity_id,presentation}`; `game {game_type_id,pack_id,total}`; `guide {guide_id,title,art,category,total}` (a completed guide, id = activity); `ask {prompt,format,activity_id,asked_by_me}` (a revealed custom question, id = item); `memory {…}`; `idea {idea_id,title,saved_by_me}` (id derived from couple + idea); `saved {item_id,activity_id,kind,prompt,saved_by_me}` (id = saved row, at = saved_at). The Flutter `TimelineEntry` parser does not know the three new types yet: whoever renders them adds the subclasses and passes `p_types`.
- `insights(p_month)` → counts (descriptive only). Insights v2: `insights_overview()` below.
- `my_entitlement()` → `{is_premium, purchased_by_me, purchased_by_partner, product_id, platform, status, expires_at, will_renew}`
- Push payloads: `{kind, ref_id}`. Game rounds send `game_started`, one `game_turn` when the partner has answered every item, and one `game_results` when the round is revealed (never one per item). Guides do the same with `guide_started` / `guide_turn` / `guide_results` (ref: activity id). Custom questions send `question_asked` to the partner who was asked and `question_answered` to the asker when the partner answers first (ref: item id), then the usual `reveal_ready`. Reactions on a game or guide send at most one `partner_reacted` per activity, partner and day. `push_route.dart` opens `question_*` at `/answer/<item>`; `guide_*` open Today until a guide session route exists (then map them to it). The app maps a tap to a route (`notifications/domain/push_route.dart`). Firebase is initialised only in builds with `--dart-define=PUSH_ENABLED=true`; other builds use `UnavailablePushService`.
- `register_device(p_token, p_platform, p_locale)`, `track(p_name, p_props)` (at most 300 events per user per rolling hour; the excess is dropped silently), `export_my_data()` (own profile and settings, the current couple's answers visible to the caller, memories, dates, saved ideas, saved reveals `[{prompt, saved_at, saved_by_me, mine, partner}]`), `delete_my_account()` (also queues the avatar object)
- `couples.relationship_start` (direct column write or `complete_onboarding`): 1940-01-01 … tomorrow in the couple's timezone, else `invalid_date`.
- Purchases: the store stream is handled by one app-wide `PurchaseCoordinator` (`premium/data/purchase_coordinator.dart`): `verify-purchase` first, `completePurchase` only after a 200, then the entitlement is re-read. The entitlement is also re-read on app resume and when Settings or the paywall opens. Prices are always the store's localized strings.
- Photos: re-encoded on device (orientation applied), then `stripJpegMetadata` removes EXIF/GPS/XMP (APP1), APP3–15 and comments before upload to `couple-media/<couple>/<memory>/<id>.jpg`. Display uses 1-hour signed URLs.

## Round 4 contracts (productization pass)

Compact shapes; `{tr,en}` is a localized text, `…status` is `{my_answered, partner_answered, revealed, revealed_at, my_opened, partner_opened}` (booleans only). Every RPC needs a session; `anon` can call none of them.

**Daily rotation.** The first daily items are the onboarding run (`daily_rank` 1–14, served in rank order: gentle, under a minute, never flirty, four of them already in the new formats). After it, the weekday picks the format: Mon `check_in` · Tue `question` · Wed `would_you_rather` · Thu `prediction` · Fri `tiny_challenge` · Sat `memory_prompt` · Sun `conversation`. Unused items beat used ones; when a format runs dry, plain questions fill in. Tiny challenges wait until a partner has joined; flirty items need both partners' opt-in. Formats: `would_you_rather` = `binary`; `check_in` = `scale` with labels; `memory_prompt`, `tiny_challenge`, `conversation` = `text`; `prediction` = choice/scale/text. Every daily item is `mode:'match'`; `allow_prediction` is true only on `question` and `prediction` days (the guess is added after the answer, exactly as today). Game, guide and custom items have `presentation: null`. Dart: `ActivityItem.presentation` (`DailyPresentation`), `TodayPayload.followUp`, `ItemOutcome.followUp`.

**Guides** (`lib/features/guides`, `GuidesRepository`).
- `guide_catalog()` → `{is_premium, guides:[{id, pack_id, category:'conversation'|'appreciation'|'communication'|'trust'|'repair'|'ritual', title, subtitle, intro, minutes, tone, is_premium, locked, art, step_count, answer_count, active_session:uuid|null, completed_count}]}`. Never steps. Flirty guides are absent until both partners opted in. `intro` is the public teaser.
- `get_guide(p_guide)` → `{id, pack_id, category, title, subtitle, intro, minutes, tone, is_premium, art, steps:[step]}`; `premium_required` (locked), `tone_not_enabled` (flirty without mutual consent), `not_found`.
- A step: `{position, kind:'read', title?, body}` · `{position, kind:'together', title?, body, timer_seconds?}` · `{position, kind:'answer', title?, prompt, format:'text'|'choice'|'binary'|'scale', options?, scale_labels?}`. 3–7 steps, 1–4 answer steps.
- `start_guide(p_guide, p_client_id)` → activity id. Idempotent by client id (racing taps get one session). `partner_required`, `premium_required`, `tone_not_enabled`, `not_found`, `rate_limited` (20 starts per couple day). Each answer step becomes an `activity_items` row with `position` = the step's index; answering (outbox), reveal, reactions, outcomes and saving are the item RPCs above. The session keeps a snapshot of the steps (`get_session.steps`, answer steps with `item_id`), readable even if premium lapses later. A guide is complete (and on the timeline) when every answer step is revealed. `list_sessions(p_kind => 'guide')` lists them.

**Custom questions** (`lib/features/custom_question`, `CustomQuestionRepository`).
- `ask_partner(p_prompt, p_format = 'text', p_options = null, p_client_id)` → `{activity_id, item_id}`. Premium (`premium_required`), linked partner (`partner_required`). Prompt 3–200 characters after cleaning (control characters removed, whitespace folded); no `<` or `>`; `p_format` `text` (no options), `choice` (2–4) or `binary` (exactly 2) with options as a JSON array of strings, 1–60 characters each, distinct. Anything else `invalid_request`. 10 per couple day (`rate_limited`). Idempotent by client id. The item's `prompt` is `{tr: text, en: text}` (the asker's own words) and options are `[{id:'a'…, label:{tr,en}}]`. Both answer it like any item; `AskDraft.problem` mirrors these rules so the UI never sends a draft the server would refuse.
- `list_sessions(p_kind => 'custom')` lists them (`AskedQuestion`).

**Saved reveals** (`lib/features/saved`, `SavedItemsRepository`).
- `set_item_saved(p_item, p_saved)` → bool (the new state). Only a revealed item of the caller's couple; anything else `not_found`. Idempotent; concurrent saves end in one row.
- `list_saved_items(p_before, p_before_id, p_limit = 30)` → `[{id, item_id, activity_id, kind, day, game_type_id, guide_id, pack_id, presentation, format, mode, prompt, options, scale_labels, tone, revealed_at, saved_at, saved_by_me, mine:{value,prediction}, partner:{value,prediction}, outcome}]`, newest first; continue with the last row's `(saved_at, id)` (`SavedCursor.after`). Limit capped at 100.
- Couple-shared (either partner saves or unsaves). Lifecycle: unlinking hides them for both at once; the same two people restoring within 30 days get them back; a new partner never sees them; purged with the couple. Direct table writes are refused.

**Insights v2** (`lib/features/insights`, `InsightsRepository`).
- `insights_overview()` → `{first_answer:{item_id,prompt,at,day}|null, totals:{answered_together,daily,custom,games,guides,memories,photos,saved}, this_month:{month, answered_together, together_days:[date], games, guides, memories}, packs:[{pack_id,title,art,items_revealed,same:{same,total},predictions:{hit,close,miss}}], themes:{this_month:[{pack_id,title,count}], overall:[…]} (top 3 each), learned:{count, prediction_misses, didnt_know, recent:[{item_id,prompt,at,source:'prediction'|'reaction'}]}}`. Computed from revealed items only; predictions pooled for the couple; no scores, no streaks. `not_found` without a couple.

**Theme discovery** (`lib/features/play`, `PackCatalogRepository`).
- `pack_catalog()` → `{is_premium, packs:[{id, title, description, tone, is_premium, locked, art, question_count, guide_count, games:[{id,title,mode,round_size,question_count,full_round}]}]}`. Counts only. Flirty packs, and flirty-tone questions and guides inside other packs, are left out until both partners opted in. The daily-only pack is left out. "Pick a theme → pick a game": `start_game(game.id, pack.id, …)`; the theme's guides are `GuideCatalog.forPack(pack.id)`.

**Date ideas.** `date_ideas` rows gain `art` (a key from the art vocabulary) and `minutes` (rough duration); tags stay the fixed facet set (`evde, disarida, ucretsiz, dusuk_butce, orta_butce, romantik, eglenceli, yemek, kultur, uzak_mesafe, spontane, kisa`). Content packs carry `art` too. Dart: `DateIdea.art`, `DateIdea.minutes`.

**Art keys.** `is_art_key()` holds the shared vocabulary (`coffee, tea, breakfast, cooking, pizza, dessert, wine, picnic, sunset, stars, moon, beach, mountain, forest, bike, walk, train, car, map, museum, theatre, film, music, dance, book, letter, camera, plant, candle, boardgame, puzzle, sport, bath, videocall, gift, balloon, sparkles, home, tent, flower, palette, market`); `date_ideas.art`, `content_packs.art` and `guides.art` refuse anything else. Models keep the key as a `String`.

**Avatars** (`settings/data/avatar_repository.dart`, `AvatarRepository`). Client flow:
1. Pick a photo, re-encode it and strip its metadata (the memories `PhotoProcessor` pipeline; `avatarTargetSide` = 512 px is plenty). The bucket takes JPEG/PNG/WebP up to 2 MB (`maxAvatarBytes`; larger is a `PhotoProcessingException(tooLarge)` before any request).
2. `setAvatar` uploads to `avatars/<own user id>/<random>.jpg` (the storage policy refuses any other folder or name) and sets `profiles.avatar_path` with a direct update (a whitelisted column; the check constraint only accepts the caller's own folder). The previous object is queued for deletion by a trigger; pointing back at a queued object takes it off the queue.
3. Display with `signedUrl` (1 hour). Readable by the owner and the current partner only; an ex-partner loses access at unlink. Your own path comes from `get_session_state.avatar_path` (`20261002001400_session_avatar.sql`), the partner's from `get_session_state.partner.avatar_path` / `get_today.partner.avatar_path`.
4. `clearAvatar` sets `avatar_path` null (the object is queued). `delete_my_account` queues the current avatar.

**Analytics.** Six more event names (`guide_started`, `guide_completed`, `item_saved`, `question_asked`, `theme_opened`, `insights_viewed`) and two more property keys (`guide_id`, `presentation`, catalog identifiers only), mirrored in `AnalyticsEvent` / `AnalyticsProp`.

**Fakes** for widget tests live in `test/fakes/fake_guides_repository.dart` (`FakeGuidesRepository`, `GuideFixtures`) and `test/fakes/fake_round4_repositories.dart` (`FakeSavedItemsRepository`, `FakeInsightsRepository`, `FakePackCatalogRepository`, `FakeCustomQuestionRepository`, `FakeAvatarRepository`, `Round4Fixtures`), with realistic Turkish fixtures in the exact RPC shapes.
