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

Features: `auth`, `onboarding`, `couple` (session state, invite/link/unlink), `today`, `question` (answer composer, reveal, reactions), `play` (catalog, game session, results, prediction), `us` (timeline, milestones, insights), `memories`, `dates` (important dates + date ideas), `premium`, `settings`, `notifications`.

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

- `get_session_state()` → `{user_id, display_name, onboarded, locale, allow_flirty, couple:{id,status:'solo'|'active'|'ended',relationship_start,connected_at,long_distance,timezone,flirty_enabled}, partner:{id,display_name,avatar_path}|null, pending_invite:{code,expires_at}|null}`. `allow_flirty` is the caller's own opt-in for the current couple; `flirty_enabled` is true only when both opted in. The partner's opt-in is never returned (O-11).
- `set_flirty_consent(p_allow)` → bool (whether flirty is now enabled for the couple); `my_flirty_consent()` → bool. Consent lives in `tone_consents` (own row readable only) and is scoped to one couple: a new partner starts from "no".
- `complete_onboarding(p_display_name, p_relationship_start, p_long_distance, p_timezone)`
- `create_invite()` → `[{code, expires_at}]`; `cancel_invite()`; `preview_invite(p_code)` → `[{inviter_name, expires_at}]`; `accept_invite(p_code)` → `[{couple_id, restored}]`; `leave_couple()`. Codes: 8 characters from `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (no 0/O/1/I). The server strips whitespace and dashes and uppercases, nothing else; anything else is `invite_invalid` and counts toward the rate limit, so the app validates the alphabet and length first (`isWellFormedInviteCode`). Accepting moves the joiner's solo memories (with photo rows) and important dates into the shared space, plus today's answer; older solo answers are discarded. On a restore, both partners' solo spaces are carried.
- `get_today(p_timezone)` → `{couple, me, partner, item:{id, activity_id, format:'text'|'choice'|'binary'|'scale'|'who', mode:'match'|'predict'|'who', allow_prediction, prompt:{tr,en}, options:[{id,label:{tr,en}}]|null, scale_labels, tone:'light'|'deep'|'flirty', pack_id, my_answered, partner_answered, revealed, revealed_at, my_opened, partner_opened}|null, open_count}`
- `open_items()` → list of items (same shape + `day`)
- `submit_answer(p_item, p_value, p_prediction, p_client_id)` → item status. Values: `{"text": "…"}`, `{"choice": "a"}`, `{"scale": 1..5}`, `{"who": "me"|"partner"}`.
- `select * from answers where item_id = …` → own row always; partner row only when revealed.
- `mark_opened(p_item)`, `react(p_item, p_kind:'heart'|'me_too'|'didnt_know'|'lets_talk'|null, p_note)`; reactions readable via `select` on `reactions` after reveal.
- `item_outcome(p_item)` → `{item_id, same, my_prediction:'hit'|'close'|'miss'|'pending'|null, partner_prediction, my_prediction_similarity, partner_prediction_similarity}` (revealed items only, else null). The similarities are pg_trgm scores 0–1 for free-text items: mine = my guess vs their answer; partner's = their guess about me vs my answer, shown while I judge it. UI shows them only as an "approximate" word, never a number. `judge_prediction(p_item, p_verdict:'exact'|'close'|'miss')`
- `start_game(p_game_type, p_pack, p_client_id)` → activity id; `get_session(p_activity)`; `list_sessions(p_limit)`
- `play_catalog()` → `{is_premium, free_games_per_day, games:[{id,title,subtitle,mode,round_size,packs:[{id,title,description,tone,is_premium,locked,question_count}]}], date_ideas:{available,locked}}`. Packs carry counts only, never question bodies; flirty packs appear only when the couple allows flirty; daily-only packs are left out.
- `set_date_idea_saved(p_idea, p_saved)`: saved ideas are couple-shared (`saved_date_ideas`, members read; writes via this RPC only). A premium idea for a free couple is `not_found`. Solo saves carry over on join.
- `timeline(p_before, p_before_id, p_limit)` → `[{type:'answer'|'game'|'memory'|'idea', id, at, data}]` (`idea`: a saved date idea, `data:{idea_id,title,saved_by_me}`, id derived from couple + idea), ordered by `at desc, id asc`. Next page: pass the last row's `at` and `id`. With `p_before` alone it is an exclusive bound on `at` (date positioning; the 2-argument call shape still works). `p_limit` is capped at 100.
- `insights(p_month)` → counts (descriptive only)
- `my_entitlement()` → `{is_premium, purchased_by_me, purchased_by_partner, product_id, platform, status, expires_at, will_renew}`
- Push payloads: `{kind, ref_id}`. Game rounds send `game_started`, one `game_turn` when the partner has answered every item, and one `game_results` when the round is revealed (never one per item). The app maps a tap to a route (`notifications/domain/push_route.dart`). Firebase is initialised only in builds with `--dart-define=PUSH_ENABLED=true`; other builds use `UnavailablePushService`.
- `register_device(p_token, p_platform, p_locale)`, `track(p_name, p_props)` (at most 300 events per user per rolling hour; the excess is dropped silently), `export_my_data()` (own profile and settings, the current couple's answers visible to the caller, memories, dates, saved ideas), `delete_my_account()`
- `couples.relationship_start` (direct column write or `complete_onboarding`): 1940-01-01 … tomorrow in the couple's timezone, else `invalid_date`.
- Purchases: the store stream is handled by one app-wide `PurchaseCoordinator` (`premium/data/purchase_coordinator.dart`): `verify-purchase` first, `completePurchase` only after a 200, then the entitlement is re-read. The entitlement is also re-read on app resume and when Settings or the paywall opens. Prices are always the store's localized strings.
- Photos: re-encoded on device (orientation applied), then `stripJpegMetadata` removes EXIF/GPS/XMP (APP1), APP3–15 and comments before upload to `couple-media/<couple>/<memory>/<id>.jpg`. Display uses 1-hour signed URLs.
