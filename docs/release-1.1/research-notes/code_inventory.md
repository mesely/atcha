# Atcha code-truth inventory (read-only research for 1.1 planning)

Repo `/Users/selmanyilmaz/atcha-run`, branch `claude/atcha-1.0.8`, HEAD `8d30c13` (2026-10-26), `pubspec.yaml:4` = `1.0.9+41`.
Method: read code + migrations only (no docs as proof, no DB/network/build). Paths are repo-relative; `mig:` = `supabase/migrations/`.
Scale: 333 `.dart` files in `lib/`, 104 migrations (`20261001000100_core` -> `20261027000300_v110_topic_bonds`), 6 edge functions, ~1,780 ARB keys, 7 UI languages (tr, en, es, pt-BR, de, fr, uk; `lib/l10n/locale_registry.dart`).
Content numbers in section 6 come from a static parse of `seed.sql` + migration INSERT/UPDATE statements (not from the live DB): treat as +/- a few rows.

## 0. Ten things a PM should know first (all verified in code)

1. **Günün hâli (mood) and "Bu akşam konuşalım" are retired from the UI but fully alive on the server.** Tables, RPCs, push kinds, l10n strings and client repository remain; the widgets were deleted in build 35 (`git show 96aa1f5`: `lib/features/together/presentation/mood.dart` removed). Comments: `lib/features/together/presentation/us_strip.dart:12` ("retired from the interface in 1.0.9"), `lib/features/notifications/presentation/push_coordinator.dart:93-99` ("gone from the product"). Nothing calls `markTalkTopic`/`setMood` any more; their 1.0.9 analytics events cannot fire.
2. **iPhone gets only a local daily reminder by default.** Remote push is behind `--dart-define=IOS_REMOTE_PUSH=true` + `PUSH_ENABLED=true` (`lib/app/env.dart:30-42`, `lib/features/notifications/data/push_service.dart:185-194`); the iOS widget is behind `IOS_WIDGET_ENABLED` and the Xcode project has **zero** references to the `AtchaWidget` target (`ios/Runner.xcodeproj/project.pbxproj`; Swift source `ios/AtchaWidget/AtchaWidget.swift`, 329 lines, exists). Android: FCM push if `PUSH_ENABLED`; 3 widgets registered in `AndroidManifest.xml:53-64`.
3. **A streak-like counter exists** despite "no streak" wording elsewhere: Takvimimiz shows "Ritminiz: N gün" (consecutive couple-days on which the daily question was fully revealed; `mig:20261011003000_couple_calendar.sql:15-24`, `lib/features/us/calendar/calendar_screen.dart:82`, ARB `calendarDayStreak`). Year page shows "en uzun seriniz" (`best_streak`, `mig:20261018005400_v108_year.sql:50-57`). It is forgiving (anchor = yesterday if today is not yet done) and has no push, no loss UI.
4. **"Bu ay nasılız?" monthly check-in is implemented** (5 themes x 0-5 hearts, once a month, optional, partner values sealed until both filled, 6-month history, "one thing worth talking about"): `lib/features/us/weekly/monthly_checkin.dart`, `mig:20261012003200_v105_core.sql:518-591`. It sits **inside the weekly screen** (`weekly_screen.dart:541`). "Skip this month" is **device-local only** (`monthly_checkin.dart:101`); there is **no analytics event, no push, no artifact** for it.
5. **"Yolculuklar" in the UI = 44 single-session guides.** The multi-day `journeys` (3 rows, 14-day schema) have tables + RPCs (`journey_catalog`, `start_journey`, `mig:20261010002300_journeys.sql`) but **no client code** calls them.
6. **On-device BERT weekly semantics is a ghost**: server tables/RPCs (`weekly_ai_consent`, `answer_semantics`, `local_weekly_text_pairs`), a 137 MB `assets/models/weekly_bert/model.onnx` that is **untracked in git** (`git status`: `?? assets/models/`) and not in `pubspec.yaml`, zero inference code in `lib/`, and `WeeklyRepository.consent()` has no caller (`weekly_data.dart:56,83`). `mig:20261011002900_weekly_alignment.sql:1` says "BERT deferred". The edge function `weekly-semantics` is a 410 tombstone.
7. **No real expert review is recorded anywhere.** `reviewed_at` is never set by any migration/seed; every active question is `review_level='editorial'`. "Bu soru neden burada?" therefore shows only a construct blurb + one citation (`why_this_question.dart`).
8. **Analytics is thin on the 1.0.9 features**: 31 of 73 events declared in Dart are never emitted from `lib/` (list in 4.4). No events at all for check-in, capsule, year, weekly game, duel, bond stages, recommendations.
9. **Safety = one Settings screen**, no in-flow crisis detection (section 2/7). **No screen lock / biometric / FLAG_SECURE** anywhere (grep of `lib/`, `pubspec.yaml`, `Info.plist`, `AndroidManifest.xml`: none).
10. **`export_my_data()` is stale**: last defined in `mig:20261002000800_saved_items.sql:97`; it omits discussion messages, answer notes, moods, check-ins, capsules, weekly runs, duel runs, preferences and `allow_intimate`.

---

## 1. Routes and screens

Router: `lib/app/router.dart`. Redirect logic `sessionRedirect` (196-232): loading -> splash; signed out -> welcome/auth; not onboarded -> onboarding; join links (`/join/CODE`, `atcha://i/CODE`, `https://atcha.app/i/CODE`) allowed everywhere. Page transitions: all `MaterialPage` via `_page` (238).
Tabs: `StatefulShellRoute.indexedStack` (522-573) + `AppShell` (587). `AppTab { today, explore, discuss, timeline, us }` (`lib/app/app_tab.dart:4`). Labels `navToday/Explore/Discuss/Timeline/Us` = **Bugün, Keşfet, Konuş, Geçmiş, Biz** (`lib/l10n/app_tr.arb:217,1686-1688`).

### 1.1 Tabs
| Tab | Path | Screen file | What it does |
|---|---|---|---|
| Bugün | `/today` | `features/today/presentation/today_screen.dart` | Three invitations: Günün sorusu (dominant), Bugünün Quiz'i, Bugünün Oyunu; focus card + compact rows ordered by `TodayEntry.priority` (`widgets/today_loop.dart:87-96`), us-strip with partner presence, closure card, week-rhythm footer, "Layer 3" deep-time entry to Keşfet. Skip/"bize uygun değil" on the daily question. |
| Keşfet | `/play` (`?section=deep`) | `features/play/presentation/play_screen.dart` | BondHero (suggested topic + game), quick game families, topics shelf, then "Birlikte vaktiniz varsa": weekly game, Yolculuklar (guides) shelf, date-ideas shelf, capsule, Bizim yılımız (when visible), Kendi sorunu sor. Pre-link: solo-games shelf. |
| Konuş | `/discuss` | `features/discuss/presentation/discuss_screen.dart` | Everything answered together, newest first, filters all/question/quiz/game/unread; pins "Sıra sende" (`konus_row.dart:362`). |
| Geçmiş | `/memories` (`Routes.timeline`) | `features/memories/presentation/memories_screen.dart` | Couple story by month: memories as quilt + each day's answers + finished rounds + milestones/"1 yıl önce bugün"; tab root. |
| Biz | `/us` | `features/us/presentation/us_screen.dart` | The two of you + day count, `BizWeek` (week rhythm), upcoming important days, link rows: Geçmiş, Bizim yılımız (when visible), Zaman kapsülü, Takvimimiz, Atcha+. |

### 1.2 Pushed routes (outside tabs)
| Path | Screen file | One line |
|---|---|---|
| `/` | `app/splash_screen.dart` | wordmark while session loads; retry offline |
| `/welcome` | `auth/presentation/welcome_screen.dart` | 4 story pages; "Başla" / "Davet kodum var" |
| `/auth`, `/auth/code` | `sign_in_screen.dart`, `verify_code_screen.dart` | email OTP (6 digits); Apple/Google only if build-flagged |
| `/onboarding` | `onboarding/presentation/onboarding_screen.dart` | 3 steps: name, start date (optional), connect; calls `complete_onboarding` (needs legal acceptance row) |
| `/connect` (`?mode=enter`) | `couple/presentation/connect_screen.dart` | manage/share invite or enter partner code |
| `/connected` | `couple/presentation/connected_moment.dart` | "Bağlandınız" moment (also inviter-side listener) |
| `/join/:code` | `couple/presentation/join_screen.dart` | invite link landing |
| `/answer/:itemId` | `question/presentation/answer_screen.dart` | compose -> locked -> reveal-ready -> revealed (reactions, note, ⓘ why, save) |
| `/open` | `question/presentation/open_items_screen.dart` | "Açık sorular" (older unanswered). **No in-app entry point found** (only router + a test harness). |
| `/discussion/:activityId` (`?focus=1`/`?recap=1`) | `discuss/presentation/discussion_screen.dart` | one activity's result + thread (messages, photos, reply, edit/delete, emoji reactions, typing) |
| `/play/game/:gameTypeId` | `play/presentation/game_screen.dart` | one family: "Karışık başla" + optional topic |
| `/play/session/:activityId` | `play/presentation/session_screen.dart` | round of 5 (10 for Hızlı Tur), becomes result screen |
| `/play/solo/:game` | `play/presentation/solo_round_screen.dart` | one-phone round before linking; kept in Geçmiş |
| `/play/themes`, `/play/theme/:packId` | `themes_screen.dart`, `theme_screen.dart` | all topics (sorted by bond stars) / one topic + its games + guides |
| `/play/duel` | `duel/duel_screen.dart` | Haftanın Düellosu (64 options, "lider devam eder" bracket = 63 picks, both phones pick each step and move on only when they agree; Realtime) |
| `/play/weekly` | `weekly_game/weekly_game_screen.dart` | Haftanın Tahmin Oyunu / Açık Artırması (played apart, revealed together) |
| `/play/ideas` | `dates/presentation/date_ideas_screen.dart` | 100 date ideas mosaic + facets + save/plan |
| `/play/plans/:planId` | `dates/presentation/plans/plan_screen.dart` | saved plan (when/where/photo/reminder) |
| `/guides`, `/guides/:id`, `/guides/session/:activityId` | `guides/presentation/*` | guide list, intro, step-by-step session (read / together / answer steps) |
| `/ask` | `custom_question/presentation/ask_screen.dart` | own question (text/hearts/choice/binary/rank), Atcha+ |
| `/dates` (`?focus=`) | `dates/presentation/important_dates_screen.dart` | anniversaries/birthdays/custom days with horizon distances |
| `/memories/new`, `/memories/:id`, `/:id/edit`, `/:id/photos/:i`, `/:id/discussion` | `memories/presentation/*` | editor (<=10 photos), journal-style detail, viewer, memory thread |
| `/saved` | `saved/presentation/saved_screen.dart` | Kaydedilenler: kept reveals; entry from Konuş only |
| `/notifications` (`Routes.inbox`) | `inbox/presentation/inbox_screen.dart` | bell: "sıra sende" + partner moves, routed by push table |
| `/us/week`, `/us/weeks/:reportId` | `us/weekly/weekly_screen.dart` | Bu hafta (tabs: Haftamız/Konular/Keşifler) + `MonthlyCheckinCard`; archived weekly reports |
| `/insights` | redirect -> `/us/week` (`router.dart:377`) | old insights route |
| `/us/calendar` | `us/calendar/calendar_screen.dart` | Takvimimiz: month grid, "Ritminiz: N gün", day entries |
| `/us/capsule` | `capsule/capsule_screen.dart` | Zaman kapsülü |
| `/us/year` (`?preview=1`) | `year/year_screen.dart` | Bizim yılımız cards (visible 20 Dec-15 Jan; preview param bypasses) |
| `/premium` (`?source=&then=1`) | `premium/presentation/paywall_screen.dart` | Atcha+ paywall |
| `/settings` | `settings/presentation/settings_screen.dart` | profile (compact), theme, language, question prefs, notifications panel, relationship, data, legal, account |
| `/settings/personalization` | `personalization/personalization_screen.dart` | optional stage + <=6 interests |
| `/settings/safety` | `settings/presentation/safety_screen.dart` | Destek ve güvenlik (see 2) |
| `/settings/report` | `safety/report_screen.dart` | private report (partner/activity/memory) |
| `/settings/notifications`, `/settings/profile` | standalone screens | **no navigation entry** (Settings embeds the panel/compact profile instead) |

Dead: `lib/app/placeholder_screens.dart` (only a test imports it). Dead widgets: `InsightsTeaser`, `MemoriesStrip`, `SavedTeaser` in `us/presentation/widgets/biz_sections.dart` (never instantiated).
Push/deep-link routing tables: `lib/features/notifications/domain/push_route.dart:54-116`; invite parsing `lib/app/deep_links.dart:4`.

---

## 2. Feature inventory (I = implemented, P = partial, D = dormant: backend only, A = absent)

| Feature | St. | Where / notes |
|---|---|---|
| Daily ritual (question + quiz + game) | I | Question: `pick_daily_question` (`mig:20261018004900_v108_no_repeat.sql:30`); quiz+game: `ensure_daily_rounds` (latest `mig:20261027000200_v109_adult_daily.sql:5`) creates 2 rounds/day (slot `quiz` and `game`, 5 items; Hızlı Tur 10). 7-weekday presentation kinds `check_in, question, would_you_rather, prediction, tiny_challenge, memory_prompt, conversation` (`mig:20261002000200_daily_formats.sql:76`). Starter: first unseen `daily_rank<=14` questions go first. Skip once per day (`skip_daily_question`, `mig:20261009000700_content_trust.sql:249`). |
| Sealed reveal | I | `answers_read` RLS + `is_item_revealed` (`mig:20261001000400_activities.sql:114-123`); answers editable until reveal, then `already_revealed` (`submit_answer` latest `mig:20261025005700_v109_core.sql:28`). Offline outbox `core/offline/outbox.dart`, `question/data/answer_outbox.dart`. |
| Game formats (active) | I | `game_types`: predict "Ne Kadar Benziyoruz?" (quiz), who_more "Hangimiz Daha...?" (quiz), kac_kalp "Kaç Kalp?" (quiz, 0-5 hearts), hizli_tur "Hızlı Tur" (quiz, 10), bizim_quiz "Bizim Quizimiz" (quiz, built from the couple's own history; `start_our_quiz` `mig:20261012003200_v105_core.sql:255`), this_or_that "Bu mu, O mu?", red_green "Kırmızı/Yeşil Bayrak", what_would_you_do "Sen Olsan Ne Yapardın?", sirala "Sırala" (rank). `guess` deactivated (`mig:20261013003500_v105_fixes.sql:15`), `would_you_rather` inactive. Answer formats: text, choice, binary, scale, who, rank (`answer_format` enum). Partner-prediction removed from product (`question/domain/activity_item.dart:248`). |
| Weekly game / duel | I | 3-week rotation duel -> Tahmin (predict ranking of 10) -> Açık Artırma (budget auction), fixed by date (`weekly_game_kind`, `mig:20261018005100_v108_weekly_game.sql:~45`); free for all. Duel: 24 topics x 64 options (`duel_topics`), `duel_matches`, Realtime broadcast. Weekly lists: 10 (`weekly_lists`, sources/licences in `source`). |
| Guides ("Yolculuklar") | I | 44 guides (`guides`, steps jsonb; 5-15 min); `start_guide`, `get_guide`; sessions are `activities.kind='guide'`. 3 DB `journeys` multi-day: **D** (no client). |
| Date ideas / plans | I | 100 `date_ideas` (seed.sql), save + plan (`saved_date_ideas` with plan_id/venue/photo/plan_when/remind; `save_date_plan`), day-before reminder 10:00 (`enqueue_scheduled_notifications`). 3 ideas retired from browsing (`dates/domain/date_idea.dart:154`). Premium ideas gated (`locked_date_ideas`). |
| Zaman kapsülü | I | `mig:20261018005300_v108_capsule.sql`; <=1000 chars + 1 photo, seal 30 days-2 years, no table access (RLS on, all grants revoked), server-side lock, opens into a memory, `capsule_ready` push, cron `:07`. |
| Bizim yılımız | I (seasonal) | `year_in_review(p_preview)` counts only; visible 20 Dec-15 Jan; shareable single card image ("share_card_*" events never emitted). |
| Memories (Anılar in Geçmiş) | I | `memories`, `memory_media` (<=10 photos, metadata-stripped JPEG, `photo_processor.dart`), categories (moment/trip/date/home/milestone/other), memory thread + emoji reactions, "bu gün" resurfacing (`memory_resurfacing`), "Belki..." suggestions (`memory_suggestions.dart`, 1/hour). |
| Important dates / calendar | I | `important_dates` (anniversary/birthday/custom, recurring), `couple_calendar` RPC (month grid, streak, entries). |
| Topics + bond stages | I | `TopicBond` (`play/domain/topic_bond.dart:35`), RPC `topic_bonds` (`mig:20261027000300_v110_topic_bonds.sql:8`, counts revealed items per pack), 5 stages Merak/Yakınlık/Güven/Güvenli üs/Derin bağ shown as 5 stars (`hub/bond_blocks.dart`), topics page sorted by stars (`hub/theme_providers.dart:~47`). Details in section 8. |
| Günün hâli (mood) | **D** | server: `daily_moods`, `set_daily_mood`, `reply_daily_mood`, `partner_mood`/`mood_reply` push kinds (`mig:20261025005700_v109_core.sql:164-270`); client: domain + repo + payload parse only; UI removed. |
| Presence "Şu an buradayız" | I | Realtime Presence channel `together:<couple>` (`together/data/presence.dart`), shares only a surface id (`item:`/`activity:`/`app`), nothing stored, per-device switch in Settings (`settings_screen.dart:330`, default on). |
| Note on an answer | I | `answers.note` <=280, sealed with the answer, `set_answer_note`; `NoteBox` (`together/presentation/notes.dart:12`). |
| "Bu akşam konuşalım" | **D** | server: `talk_topics`, `mark_talk_topic`, `finish_talk_topic`, `konus_pins.tonight`, `talk_topic`/`talk_reminder` pushes; client UI removed; `KonusPinsSection` shows only `turn` ("Sıra sende"), `konus_row.dart:371`. |
| Reactions | I | emoji (non-ASCII, <=16 chars) on activities `activity_reactions` via `toggle_reaction`; on messages `message_reactions`; on memories `memory_reactions`. Legacy `reactions` table (heart/me_too/didnt_know/lets_talk/laugh + 280-char note) still exists. |
| Dürt (nudge) | I | `nudge_activity` (`mig:20261010001300_meaningful_activity.sql`): only if you answered and partner hasn't; 6 h cooldown per sender, max 2 per couple day, respects `partner_activity` pref. UI `notifications/presentation/widgets/activity_nudge.dart`. |
| Custom questions (Ask) | I (Atcha+) | `ask_partner` (`mig:20261013003800_v105_ask_formats.sql`): text/hearts/choice/binary/rank, 3-200 chars, options 2-4 (rank 3-6), `custom_questions_per_day()=10`. |
| Atcha+ paywall | I | products `atcha_plus_monthly`/`atcha_plus_yearly` (`premium/domain/store.dart:8`); access model paid / 72 h preview from link / free / solo (`mig:20261010000600_atcha_plus_access.sql`); free = exactly one of Today's three playable (`daily_free_slot`; since v105 `daily_order` is the constant `['quiz','game','question']` -> first existing = quiz, `mig:20261012003200_v105_core.sql:873`), Keşfet rounds/guides/ask/new date-idea saves locked; Konuş/Geçmiş/Biz/weekly game/safety free. Verify via `verify-purchase` + `store-notifications` edge functions; partner shares one subscription; `manual` platform for beta grants. |
| Safety / crisis surfaces | P | One screen: Settings -> "Destek ve güvenlik" (`safety_screen.dart:22`, linked at `settings_screen.dart:387`). Text (tr): "Atcha HS bir terapi ya da danışmanlık hizmeti değildir... puanlamaz, teşhis koymaz."; "Kendini güvende hissetmiyorsan... Bu ekranı açtığını partnerin görmez; hiçbir bildirim gitmez."; region-based call rows from `helplinesByCountry` (`helplines.dart:39`): TR 112 / ALO 183 / KADES app; also US, GB, DE, AT, FR, ES, AR, CO, BR, UA, MX, CA, PT; unknown region -> generic text, never a guessed number. "Hızlı çık" button (-> /today). Private report (`safety_reports`, reasons harassment/coercion/sexual/spam/other, 20/day cap, no partner notification); thread menu "Bildir" (`discussion_screen.dart:780`). Unlink flow with typed word. **No** crisis keyword/self-harm detection, no 'yardım hattı' surface inside answer/compose flows, no event (`safety_screen_opened` declared, never emitted, by design). R3 questions can't be active (constraint). |
| Personalization | I | `relationship_preferences` (stage: discovering/established/committed/long_distance; old building/transition still accepted; <=6 interests = pack ids), private per person, combined softly server-side (section 8). Couple identity: nickname + cover photo (`set_couple_identity`). |
| Tone consents | I | Flirty: per-person `tone_consents.allow_flirty` (default true after `mig:20261008000500`), both must be on (`couple_allows_flirty`). Intimacy: `allow_intimate` default false, **both** must opt in (`couple_allows_intimate`, `mig:20261018004850_v108_intimacy_consent.sql`); packs yakinlik, arzu, cesur_gece have `requires_intimate`. Settings switches at `settings_screen.dart:285,293`. |
| Widgets | P | Android I (small, medium "bu hafta", memory; `android/.../AtchaWidgetProvider.kt`, `home_widget` 0.10.0, closed privacy snapshot `home_widget/widget_snapshot.dart:5`). iOS: code ready, **no Xcode target**, flag-off (point 2 in section 0). |
| Notification settings | I | embedded panel `settings/presentation/widgets/notification_preferences_panel.dart` (section 5). |
| Weekly report | I | `weekly_reports` closed hourly by cron (`close_weekly_reports`, `mig:20261010002700_weekly_reports.sql:166`), `weekly_report` push, archive list in `/us/week`; counts: shared answers, games, journeys(=guides), same/different choice split per topic, open-text kept neutral. |
| Monthly review / "Bu ay nasılız?" | P | Check-in I (section 0 point 4). Month summary RPCs `insights` / `insights_overview` exist; `usInsightsProvider` feeds only milestone `answersTogether` (`us_providers.dart:346`); `insightsOverviewProvider` has **no consumer**; `InsightsTeaser` dead. No monthly review screen/artifact. |
| Birlikte ritim | I | `WeekRhythm` (`us/weekly/week_rhythm.dart:1-12`): days this week with a jointly opened answer, open dot = "quiet", copy says nothing carries over. Shown on Today footer (`today_loop.dart:429`), Biz (`biz_week.dart:102`), weekly screen. `rhythm_*` analytics events never emitted. |
| Streak / "Ritminiz" | P | calendar + year only (section 0 point 3). No streak push/freeze/repair UI. |
| Milestones | I | derived, none asked: story start, linked day, 100th... day, anniversaries, 10/25/50... answers together, first answer, "1 yıl önce bugün" (`us/domain/milestones.dart:12-40`), shown in Geçmiş timeline + `milestone` push kind (no producer found after v109). |
| Badges / achievements / XP / levels / trophies | A | greps (`badge|rozet|achievement|xp|level|trophy|leaderboard|gamif`) find only UI chrome (`CountBadge`, icons). |
| Explainability | P | ⓘ "Bu soru neden burada?" (`question_context`: construct text + 1 citation of `evidence_sources` grade A-D with "shows/limits"; `answer_screen.dart:485`) and "Bu etkinlik ilişkinizi güçlendirmeye nasıl yardım ediyor?" (`StrengthenLink`, `content_set_evidence`, `discussion_result.dart:123`). Not a per-user "why this was recommended". |
| Saved reveals | I | `saved_items` (star on reveal), `/saved`. |
| Solo / one-phone mode | I | `solo_round`, `save_solo_session`; starter answers carry over on join. |
| Offline | I | outbox for answers, drafts, cached Biz/entitlement. |

---

## 3. Database model

### 3.1 Core tables (key columns / RLS stance)
- `profiles(id, display_name<=40, avatar_path, locale in 7 langs, onboarded_at)` — select self+partner; update display_name/avatar_path/locale only (`mig:20261001000100_core.sql:18,205-225`). `allow_flirty` column was dropped (`...settings.sql:106`).
- `couples(id, status solo|active|ended, relationship_start, long_distance, timezone, connected_at, ended_at, preview_started/expires_at, nickname, cover_media)` — members select; update only 3 columns directly; rest via RPC.
- `couple_members(couple_id,user_id,joined_at,left_at)` — unique active per user; RPC-only writes. `invites(code 8 chars,status,expires 7d)`, `invite_attempts` (no access).
- `tone_consents(user_id, couple_id, allow_flirty, allow_intimate)` — own row select; RPC writes.
- `relationship_preferences(user_id, stage, interests[])` — own select, RPC write. `legal_acceptances(user_id, terms_version, privacy_version, adult_confirmed)` — own select, RPC (`accept_legal`, version `2026-10-09`).
- `game_types(id,title,subtitle,mode,round_size,category quiz|game,is_active)`, `content_packs(id,title,description,tone,is_premium,requires_intimate,locales,art)` — select active for authenticated.
- **`questions`**: `id, pack_id, game_type_id (null = daily pool), format, prompt jsonb{lang}, options jsonb[{id,label{lang}}], scale_labels, prompt_other, follow_up jsonb, tone light|deep|flirty, daily_rank, presentation, is_active, locales text[]` + metadata (`mig:20261009000200_content_metadata.sql:11-30`): `construct` (12: curiosity, self_disclosure, responsiveness, capitalization, appreciation, self_expansion, empathic_accuracy, repair, sexual_communication, shared_meaning, family_boundaries, play), `depth 1-5`, `risk R0-R3`, `target_effect text`, `cultural_tags[]`, `intensity`, `score_policy`, `followup_type curiosity|validate|capitalize|action|none`, `review_level editorial|science|clinical|safety`, `evidence_ids[]`, `reviewed_by`, `reviewed_at`, `content_version`. Constraints: no active R3; flirty only low intensity (`:33-37`). **RLS `questions_read`: any signed-in user can SELECT active rows (premium packs only for premium couples)** (`mig:20261001000300_content.sql:106`), so metadata is client-readable.
- `evidence_sources(id,citation,doi,url,grade A-D,shows{lang},limits{lang})` (~45 rows: 12 in `content_metadata.sql:54`, ~33 more in `20261010002100_set_evidence.sql`) — select all authenticated; `content_set_evidence(set_type pack|daily_construct|guide_category|guide, set_id, evidence_id, applies)`.
- `guides(id,pack_id,category,title,subtitle,intro,minutes,tone,is_premium,steps jsonb,art,locales)`, `journeys`/`journey_steps`/`couple_journeys` (D), `date_ideas(title,body,tags[],budget,minutes,is_premium,locales)`, `duel_topics(id,title,options[64],options_i18n,tone,source)`, `weekly_lists(kind predict|auction,items[10],budget,source)`.
- **Activities**: `activities(id,couple_id,kind daily|game|guide|custom,game_type_id,pack_id,day,daily_pick_day,daily_slot,guide_id,completed_at)`, `activity_items(activity_id,position,question_id,pack_id,format,mode,prompt,options,tone,presentation,target_user,prompt_other,revealed_at)` (question snapshot), `answers(item_id,user_id,value,prediction,note,client_id)`, `item_views`, `item_keys` (hidden key for Bizim Quiz), `activity_skips`, `question_skips(couple,question,reason skip|not_for_us)` (no policies = RPC only), `activity_nudges`, `discussion_messages(activity_id|memory_id,body<=1000,reply_to,photo_path,edited_at)`, `discussion_reads`, `activity_reactions`, `message_reactions`, `memory_reactions`, `reactions`(legacy), `prediction_verdicts`(legacy).
  RLS: all couple-owned reads need `is_couple_member`; **answers visible to the partner only when `is_item_revealed` (both answered)**; writes RPC-only (`revoke insert,update,delete`).
- **Space**: `memories(title<=80,body<=2000,happened_on,location_label,category)` and `important_dates` — direct member read/write via `memories_rw`/`important_dates_rw`; `memory_media`; `saved_date_ideas` (plans); `saved_items`; `time_capsules` (zero client access); `media_deletion_queue` (service).
- **Together/1.0.9**: `daily_moods(couple,user,day,mood bright|good|calm|tired|heavy,need,reply)` — couple-readable (not sealed); `talk_topics`; `monthly_checkins(couple,user,month,hearts jsonb{yakinlik,destek,iletisim,zaman,eglence})` — **no policy / all revoked, only via `checkin_*` RPCs, partner hearts sealed until both filled**; `weekly_reports(summary jsonb)`; `weekly_runs`, `duel_runs`, `duel_matches`, `duel_invites`, `solo_sessions`, `inbox_state`, `inbox_resolutions`, `couple_pulse(topic)`.
- **Notifications**: `device_tokens(token,platform,locale)`, `notification_prefs`, `notification_outbox` (section 5).
- **Commerce**: `purchases(platform app_store|play_store|manual, product_id, status, expires_at, environment)`.
- **Analytics**: `analytics_events(user_id,couple_id,name,props,created_at)` — RLS on, **all grants revoked** (write via `track` only); `experiment_arms(couple_id,experiment,arm)`.
- **Safety**: `safety_reports` (no policy; private).
- Absent: any `badge`, `artifact`, `memento`, `monthly_report`, `insight` **table** (month summary is computed live in `insights()`/`insights_overview()`); no `answers` history/versioning (an answer cannot be re-asked/compared over time).
- Storage: buckets `avatars`, `couple-media`, policies via `can_access_media_path` (`mig:20261001000700_storage.sql`, capsule rule in `v108_capsule.sql:35`).

### 3.2 RPCs clients call (`lib/` `.rpc(...)`, verified by grep; 72 distinct + helpers)
Session/couple: `get_session_state, complete_onboarding, save_onboarding_couple, cancel_invite, leave_couple, delete_my_account, export_my_data, accept_legal, couple_context, set_couple_identity, set_flirty_consent, set_intimate_consent, intimate_state, save_relationship_preferences`.
Daily/play: `get_today, get_today_all, skip_daily_question, question_context, set_evidence, play_catalog, pack_catalog, topic_bonds, guide_catalog, start_game, start_guide, get_guide, get_session, list_sessions, skip_round_items, solo_round, save_solo_session, ask_partner, open_items, nudge_activity`.
Answer/convo: `submit_answer, item_status, mark_opened, set_answer_note, discussion_history, get_discussion, discussion_message_page, send_message, send_rich_message, edit_message, delete_message, mark_discussion_read, toggle_reaction, toggle_message_reaction, toggle_memory_reaction, konus_pins, set_item_saved, list_saved_items`.
Weekly/space: `weekly_game, weekly_game_submit, weekly_game_vote, duel_match, duel_join, duel_pick, duel_invite, capsule_state/begin/seal/delete/open, couple_calendar, weekly_overview, weekly_report, checkin_overview, checkin_save, insights, insights_overview, timeline, history_days, memory_resurfacing, year_in_review, save_date_plan, set_date_idea_saved, locked_date_ideas`.
Misc: `track, my_entitlement, my_inbox, inbox_unread_count, mark_inbox_seen, complete_inbox_entry, mark_notification_opened, unregister_device, submit_safety_report`.
**Dormant (granted, no client caller):** `set_daily_mood, reply_daily_mood, mark_talk_topic, finish_talk_topic` (client repo methods exist, UI gone), `journey_catalog, start_journey, set_weekly_ai_consent, local_weekly_text_pairs, record_local_weekly_text, experiment_arm`.
Edge functions: `push-dispatch` (cron every minute, FCM), `verify-purchase`, `store-notifications` (Apple ASSN v2 / Google RTDN), `media-janitor` (cron */10), `review-login` (two store-reviewer demo accounts, passphrase-gated), `weekly-semantics` (410 tombstone). Cron (pg_cron): hourly `enqueue_scheduled_notifications` (:01), `close_weekly_reports` (:05), capsule notifications (:07), daily `purge_ended_couples` (03:17).
Realtime: `couple_pulse` postgres_changes (topics today/sessions/plans/access/memories/inbox/threads; no content), Presence `together:<id>`, Broadcast (typing, duel changes) (`core/realtime/*`).

---

## 4. Analytics

### 4.1 Mechanism
First-party only: client `SupabaseAnalytics.track` -> RPC `track(p_name, p_props)` (`lib/core/analytics/analytics.dart:179-205`, `mig:20261009000600_measurement.sql:38-71`). Unknown names are silently dropped (`exception when check_violation`); 300 events/user/hour cap; properties filtered to whitelist, scalars only, JSON text <=64 chars. No third-party analytics SDK; Crashlytics only (type + stack, never messages: `core/crash/crash_reporter.dart:12`). `recently_active()` reuses `analytics_events` as a presence signal for push suppression (`mig:...v109_core.sql:625`).
### 4.2 Allowed property keys (whitelist, `measurement.sql:51-54`)
`game_type, pack_id, source, platform, step, format, product_id, count, guide_id, presentation, category, slot, question_id, channel, status, trigger, variant, widget, kind, route, length_bucket, days_bucket, experiment`. Of these, the client **never sends** `question_id`, `platform`, `channel`, `trigger`, `variant`, `widget`, `route`, `length_bucket`, `days_bucket`, `experiment` (sent today: `format, source, game_type, pack_id, guide_id, slot, product_id, presentation, category, step, status, kind, count`).
### 4.3 Closed event list = 78 names (`mig:20261025005700_v109_core.sql:801-820`)
onboarding_started/completed; partner_invite_created/shared, partner_connected; daily_activity_opened, activity_answered, reveal_completed, reaction_added/removed, game_started/completed, memory_created, premium_viewed, purchase_started/completed/cancelled/restored, notification_opened, date_idea_saved, guide_started/completed, item_saved, question_asked, theme_opened, insights_viewed, today_question_opened/answered, today_quiz_opened/completed, today_game_opened/completed, explore_activity_opened, discussion_message_sent, round_item_answered/skipped, round_completed, memory_comment_sent, timeline_opened, discuss_opened; starter_question_viewed, starter_answer_submitted, invite_link_opened, first_open_with_invite, waiting_room_viewed, pair_completed, joint_reveal, first_joint_reveal, notification_permission_prompted/result, deep_link_landed, widget_added/tapped, rhythm_day_completed/repaired/paused, question_skipped, content_not_for_us, why_this_question_opened, safety_screen_opened, paywall_viewed, trial_started, purchase_verified, share_card_created/shared, unpair_completed, account_deleted, content_reported, partner_blocked; **1.0.9:** mood_set, mood_replied, talk_topic_marked, talk_topic_done, answer_note_added, together_seen, together_reveal, deep_time_opened, konus_pin_opened.
Server-only writers (not in Dart enum): `pair_completed` (trigger on couples), `joint_reveal`, `first_joint_reveal` (trigger on answers insert, `measurement.sql:74-135`), `purchase_verified`/`account_deleted` (names allowed, **no writer found**). Server also writes `starter_answer_submitted` and, in `skip_daily_question`, `question_skipped`/`content_not_for_us` **with `question_id`**.
### 4.4 Declared but never emitted from `lib/` (31)
daily_activity_opened, question_asked, insights_viewed, explore_activity_opened, starter_question_viewed, starter_answer_submitted(server does it), invite_link_opened, first_open_with_invite, notification_permission_prompted/result, deep_link_landed, widget_added/tapped, rhythm_day_completed/repaired/paused, question_skipped & content_not_for_us (server does it), safety_screen_opened (by design), paywall_viewed, trial_started, share_card_created/shared, unpair_completed, content_reported, partner_blocked, mood_set, mood_replied, talk_topic_marked, talk_topic_done, together_seen. Emitted call sites live in `lib/features/{today,play,question,discuss,guides,premium,notifications,memories,couple,onboarding,dates}` (grep `AnalyticsEvent.` outside `core/analytics`).
### 4.5 Views (schema `analytics`, no grants to REST roles; service role / SQL only; `measurement.sql:175-236`)
`couple_daily_facts` (joint_reveals, messages, memories, active_partners per couple/day), `w3c_weekly` (couples with >=3 joint-reveal days in a week), `funnel` (accounts, starter_answers, inviters, pairs, activated_pairs, d7_pairs), `pair_retention` (cohort by first_joint_reveal; d1, d7 = days 7-13, d30 = days 30-36), `push_funnel` (per kind, 30 d: queued / provider_accepted / opened / suppressed / failed), `paywall_funnel` (views / started / purchases per week). Plus `public.metrics_daily_mutual` (service role).
### 4.6 NOT measurable today (for a monthly review or recommendation evaluation)
- Check-in: no event for shown/started/saved/skipped; skip is a local SharedPreferences key; completion only from `monthly_checkins` rows (count by month, no timing, no per-theme trend table).
- Recommendations: no exposure/accept event for BondHero or "Sıradaki konu"; `game_started` carries `game_type` + `pack_id` only (no `source` such as bond suggestion vs grid); `question_id` is never sent, `construct/risk/depth/stage` are not in the whitelist -> must be joined server-side from `activity_items.question_id` -> `questions`.
- Selector effect: no log of which affinity score/stage/interest influenced a pick; `preference_affinity` is deterministic but unlogged; `experiment_arm` is **never called** (no A/B possible today).
- Explanation value: `why_this_question_opened` has no question/construct id.
- Retention beyond joint reveal: no monthly cohort view; `pair_retention` windows are narrow single-week buckets; no stage/bond progression view; no churn/unpair funnel (`unpair_completed` unemitted); no widget, deep-link, notification-permission or share funnels (events unemitted).
- Content quality: no per-question skip/helpful signal except `question_skips` (reason skip|not_for_us, daily only); no rating.
- Journeys/check-in/capsule/year/weekly-game/duel/bond use: zero events (only joint_reveal side-effects when answers are inserted).
- iPhone push funnel is empty by construction (local reminders only; `push_funnel` reads `notification_outbox`).

---

## 5. Notification architecture

- **Pipeline**: DB triggers/RPCs call `enqueue_notification(user, kind, ref, dedupe)` (`mig:20261009000300_notification_policy.sql:~30`): skips self/own pref (`pref_allows`), requires an active solo/active couple, `expires_at` 110 min (reminders) / 6 h (partner_answered, reveal_ready) / 1 day, `deliver_after` +20 s for reactions & messages. Cron every minute `push-dispatch` -> `claim_notifications` (v109 wrapper runs `apply_push_budget()` first, `v109_core.sql:730`) -> FCM (`_shared/fcm.ts`, copy `_shared/push_copy.ts`, 34 kinds x 7 languages; copy has partner first name only, never content).
- **Kinds (outbox check, `v109_core.sql:535-545`)**: game_nudge, guide_nudge, question_nudge, duel_invite, daily_ready, partner_answered, reveal_ready, partner_reacted, game_started, game_turn, game_results, guide_started, guide_turn, guide_results, question_asked, question_answered, partner_joined, partner_left, anniversary, milestone, gentle_reminder, daily_urgent, premium_shared, discussion_message, memory_added, memory_message, date_plan_reminder, important_date, weekly_report, capsule_ready, partner_mood, mood_reply, talk_topic, talk_reminder. No producer found after v109 for `daily_ready`, `daily_urgent`, `milestone`; `partner_mood/mood_reply/talk_topic` only producible via dormant RPCs.
- **Tiers & budgets (`push_tier`, `apply_push_budget`, `v109_core.sql:637-726`)**: `quiet` (game_started, guide_started) never pushed, inbox only; `high` (someone did something for you: messages, reveal_ready, results, partner_answered, turns, nudges, duel_invite, capsule_ready, joined/left, premium_shared, talk/mood reply) always allowed but bundled; `low` (partner_reacted, memory_added) max 1/day; `medium` (everything else: reminders, anniversary, milestone, important_date, date_plan_reminder, weekly_report, partner_mood) with low together **max 3 medium+low pushes per couple day**. Suppressions: `skipped_present` (recipient active in the last 3 min, or reading that very thread within 2 min), `skipped_bundled` (one "your turn" and one "results" push per 45 min unless the user has been in the app since), plus `skipped_quiet/budget/disabled/stale/completed/sender/no_tokens`.
- **Habit reminders**: `enqueue_scheduled_notifications` (hourly :01, `v109_core.sql:745`) sends one `gentle_reminder` at the user's hour = `habit_hour` (modal answering hour in last 21 days, >=5 distinct days, clamped 09-22) unless the user picked a fixed hour (prefs hours 9/13/18/20, default 20, valid 8-22); only if they have not answered today's rounds and `habit_pushes_today<1`; cancelled when the user answers (`on_answer_cancel_reminders`). 10:00 local: important dates, anniversary, plan-tomorrow reminders. `weekly_report` from the hourly close job; `capsule_ready` from the :07 job.
- **Quiet hours**: no night-time delivery gate in `claim_notifications`/`push-dispatch` (verified by reading both). "Quiet" is (a) reminder hour clamped to 08-22, (b) `quiet` tier. Partner-event pushes can arrive at any hour.
- **Local vs remote**: iPhone default `IosLocalNotifications` (daily reminder at habit/pref hour, icon badge count, `planTonight` now always disabled), no tokens registered; with `IOS_REMOTE_PUSH`+`PUSH_ENABLED` FCM/APNs. Android: `FirebasePushService` when `PUSH_ENABLED`, else `UnavailablePushService`. Widgets refresh from data pushes (`atchaBackgroundMessage` -> `updateWidgetFromPush`).
- **User prefs** (`notification_prefs`): master `enabled`, `partner_activity` ("activities"), `messages`, `memories`, `reactions`, `date_plans`, `gentle_reminder` + `reminder_hour`/`reminder_auto`; `daily_question`, `milestones` columns exist and are honoured by `pref_allows` but have no toggle in `notification_preferences_panel.dart`. No per-kind snooze, no do-not-disturb schedule.
- **Inbox** (`/notifications`): reads the outbox (so suppressed rows still appear), `inbox_section` messages/activity/dates, completion resolution, unread badge via `couple_pulse` topic `inbox`.

---

## 6. Content / question architecture

### 6.1 Daily selection (no-repeat selector)
- `seen_questions(couple)` (`mig:20261018004900_v108_no_repeat.sql:12-27`): union of this couple's items and what each **current member** answered in earlier couples (history follows the person).
- `pick_daily_question` (`:30-81`): eligible = active, game_type null, has `daily_rank`, language fit (`content_fits(locales, couple_languages)`), premium/intimate/flirty gates, `tiny_challenge` only if active couple, not in `question_skips`. Order: (1) first unseen of `daily_rank<=14` (starter sequence) with all couple languages present; else (2) ordered by: written-in-all-couple-languages first, unseen before seen, v103 cooldown (small new packs can't displace the old catalog 7 days), weekday presentation match, non-`question` kinds after, `recent_pack_uses(14d) - 0.35*preference_affinity`, least-recently-used, daily_rank.
- `ensure_daily_rounds` (`v109_adult_daily.sql:5`): per slot (`quiz`,`game`), chooses a (game type, pack) with enough fresh unseen non-R2 questions, avoids yesterday's game type, balances pack use over 14 days minus `0.35*affinity`; on the **flirty day-slot** (`(day-2026-01-01)%2=0` -> game else quiz, only when both allow flirty) prefers an `requires_intimate` pack if both opted in, else a flirty pack; the other slot avoids flirty packs. Items per round: unseen first, seasonal tags (`season_rank` over `mevsim:*`/`ozel:*` cultural tags) first, text format last, **at most one R2 item per round**.
- `start_game` (`:261`): user-picked family/pack; free couples limited by `free_games_per_day()=2` on non-daily rounds; same R2 and unseen-first rules; `bizim_quiz` routes to `start_our_quiz`.

### 6.2 How packs / topics / games relate
Pack (`content_packs`, called "konu/topic" in UI) x game family (`game_types`) = question set (`questions.pack_id` + `game_type_id`). `game_type_id null` = daily-question pool (`gunluk` + per-topic daily items). Topic page lists families that have >=1 question; a family needs >=`round_size` fresh questions in a pack to be pickable for the daily round. Guides hang off a pack (`guides.pack_id`) and a `guide_category` (ritual, conversation, communication, trust, appreciation, repair). `play_catalog` / `pack_catalog` / `guide_catalog` are the catalog RPCs; they apply the flirty/intimate filters and, for premium couples only, sort by `preference_affinity`.
Adult gating: flirty tone needs both partners' `allow_flirty`; packs `yakinlik` (premium), `arzu`, `cesur_gece` (premium) have `requires_intimate` (both `allow_intimate`, default off); R3 forbidden; flirty items low intensity only. `arzu`/`cesur_gece` are **Turkish-only** (`loc=tr`), 60 questions each.

### 6.3 Content volume (static parse; 28 packs, 2,267 active questions)
By family: daily 466, predict 434, this_or_that 337, what_would_you_do 248, who_more 234, red_green 173, kac_kalp 159, hizli_tur 111, sirala 105. Tone: light 1,453 / deep 556 / flirty 258. Format: binary 665, choice 576, text 423, scale 264, who 234, rank 105. **All active questions carry construct/risk/depth/follow-up metadata** (risk R0 1,493 / R1 655 / R2 119 / R3 0); ~980 link >=1 `evidence_ids`. Languages: all 7 = 1,265; tr+en+es+pt-BR = 541; tr+en = 325; tr only = 136 (120 adult + 16). Other content: 44 guides, 100 date ideas, 24 duel topics (15 in v105 + 9 in v108) x 64 options, 10 weekly lists, 3 journeys, ~45 evidence sources.
Per pack (active questions; premium flag from inserts/updates): gunluk 162 · eglenceli 150 · romantik 146 · bizim_evde 129 · iletisim 112 · derin 109 · kayin_aile 107 · para_hayat 105 (P) · sinirlar 101 · gelenek_degerler 98 (P) · dugun_nisan 93 (P) · yakinlik 86 (P, intimate) · anilar 79 · sosyal_hayat 75 (P) · gelecek 73 (P) · uzak_mesafe 66 (P) · aile 63 (P) · kiskanclik 61 (P) · kariyer 60 (P) · arzu 60 (intimate) · cesur_gece 60 (P, intimate) · para 59 (P) · evlilik 57 (P) · birlikte_yasam 54 (P) · flortoz 47 · onarim_baglanma 19 · takdir_minnet 18 · iyi_haber 18. (Game-by-pack matrix: parse of `tool`-free read; recompute from `supabase/seed.sql` + the migrations below.) `bizim_evde`, `dugun_nisan`, `gelenek_degerler` and bayram/kız-isteme/memleket/nikah-tagged items are `locales=['tr']` (`mig:20261015004200_v107_question_content.sql:7-10`).

### 6.4 Where the content lives (Turkish source + all locales)
There is **no JSON content file in the repo that is the runtime source**. The DB is filled by SQL:
1. `supabase/seed.sql` (3,981 lines; upserts, applied with `--include-seed` by `tool/deploy/supabase_production.sh:46-48`): 981 base questions (`d_*`, `pr_*`, `wyr_*`, `tot_*`, `who_*`, `rg_*`, `wwyd_*`, `gs_*`, `k_*`, `v103_*`), `game_types`, `content_packs`, 100 date ideas, 40 guides, journeys. Seed text predates later migration edits for some rows; migrations ran afterwards on prod, so **do not treat seed.sql as equal to production**.
2. Content migrations (INSERT ... `prompt jsonb`): `20261009000400_kultur_paketi.sql` (480 k_*), `20261010001100_focused_content.sql` (35 v103), `20261012003300_v105_content.sql` (226), `20261016004400_v107_content_wave2.sql` (35), `20261018005000_v108_content.sql` (276), `20261026005800_v109_content.sql` (114), `20261027000100_v109_adult.sql` (120). Metadata back-fill for the base catalog: `20261009000500_content_tags.sql` (generated from `tool/content/metadata/*.json`).
3. Other-language text is **merged by UPDATE**: `20261015004200_v107_question_content.sql` (1,394 `prompt = prompt || {es,pt-BR,de,fr,uk}` updates), `20261016004700_v107_english_polish.sql` (en), `20261008000600_turkish_copy.sql` (137 tr fixes), catalog titles `20261015004300`/`20261016004500`, evidence text `20261016004600`.
4. **Exact export of every question in all locales = a DB query**, not a file read. Existing recipe: `tool/v107/export_content.py` runs `supabase db query --linked -o json` on `select id, pack_id, game_type_id, format, daily_rank, prompt, options, scale_labels, prompt_other, follow_up, cultural_tags from questions where is_active` (needs the linked prod project; **it omits** tone, construct, depth, risk, target_effect, followup_type, evidence_ids, locales, intensity, review_* -> add them to the select). `tool/v108/audit_content.py catalog.json` consumes that export (near-duplicates, missing translations per language, tone/risk consistency). Offline alternative: replay all migrations in PGlite (`tool/v108/pg.mjs`, `ATCHA_PGLITE=<path>`) then SELECT. Signed-in clients can also SELECT `questions` directly under `questions_read` (premium packs only if premium couple). Option labels live inside `options[].label{lang}`; scale labels in `scale_labels`; guide steps in `guides.steps`; date idea text in `date_ideas.title/body`.

### 6.5 Tooling
`tool/v109/`: `build_content.py` (writes `20261026005800_v109_content.sql` from `content/group_{a,b,c}.txt`, thin-combination fill), `add_strings.py` (adds UI strings to every ARB + regenerates l10n), `verify.mjs` (PGlite checks of notes, mood, tonight, pins, push budget), `verify_adult.mjs` (adult packs only for mutual opt-in, one adult round/day), `verify_bonds.mjs` (`topic_bonds` isolation), `art/` (pair/cast art), `content/adult/{arzu,cesur_gece}.txt` + `fixes.json` (source of `v109_adult.sql`, no builder script found in repo), `context/thin_combos.json`.
`tool/v108/`: `build_content.py` (-> `v108_content.sql` from `content/*.txt`), `build_no_repeat.py` (-> `v108_no_repeat.sql`), `audit_content.py`, `repeat_sim.mjs` (simulates repeats over N days), `verify.mjs`, `pg.mjs` (PGlite harness), `duel/` (Wikidata fetch + 64-option topics), `weekly/` (Wikidata/Netflix-Top10 lists), `art/`, `site/`, `store/`.
Older: `tool/v107` (7-language translation pipeline, `export_content.py`), `tool/content` (editorial audit, `validate.py`, kultur pack writer/critic JSON, metadata tagging JSON), `tool/analytics`, `tool/deploy`, `tool/screenshots`.

---

## 7. Privacy / security posture visible in code

- **Sealed reveal enforced by RLS**, not app: partner's answer row (and note) invisible until `item_answer_count>=2`; `item_answers_json`, `item_extras` use `is_item_revealed` (`v109_core.sql:~95-140`); hearts check-in sealed until both filled; weekly games reveal both rosters only after both submit; capsule content has no read path before the date.
- **Couple = security boundary**: all rows carry `couple_id`; `is_couple_member` uses `left_at is null`; leaving revokes access instantly; new couple gets new id; consent never travels (`set_intimate_consent` resets on new couple). Default-deny: all RPCs `revoke ... from public, anon`.
- **Analytics content-free** (4.1-4.2): no answer/message/note text, no names, no mood or note content; widget snapshot is a closed schema (`widget_snapshot.dart:5,130`); push copy only partner first name; crash reports scrubbed to type+stack.
- **Presence**: foreground-only, nothing persisted, no last-seen, per-device off switch.
- **Photos**: picked images re-encoded with all metadata (incl. location) stripped before upload (`memories/data/photo_processor.dart`, `settings/presentation/profile_screen.dart` doc); private buckets, short-lived signed URLs; capsule photo path unreadable until opened.
- **Auth/session**: Supabase session + PKCE verifier in Keychain/Keystore (`core/supabase/secure_session_storage.dart`). Email OTP; Apple/Google behind build flags. `review-login` is a passphrase-gated token for two disposable reviewer accounts only.
- **Legal gate**: adult (18+) + terms/privacy version `2026-10-09` accepted server-side before `complete_onboarding` (`mig:20261010001000_safety_legal.sql`); texts hosted externally (`Env.privacyPolicyUrl` -> `mesely.github.io/atcha-legal`). **KVKK** appears only in a code comment (`safety_screen.dart:19`); no in-app KVKK notice/consent text in `lib/` or `supabase/`.
- **Deletion**: Settings -> delete account (typed word) -> `delete_my_account()` purges the couple immediately, queues storage objects, notifies partner (`partner_left`), deletes auth user (cascades). Unlink (`leave_couple`) -> couple `ended`, restorable by the same two people within 30 days, then `purge_ended_couples` (daily 03:17). No retention job for `analytics_events`, `notification_outbox`, `discussion_messages` found (only `invite_attempts` 7 days).
- **Export**: Settings -> export JSON (`export_my_data`, stale, see section 0 point 10); also offered before unlink.
- **Screen lock**: absent (no local_auth, no biometric, no PIN, no FLAG_SECURE/app-switcher blur).
- **Moderation**: reports are private and not shown to partner; no admin/review UI in repo (rows only).
- **Known soft spots**: `questions` metadata (risk tiers) is client-readable; `daily_moods` rows are readable by both partners by design; `evidence/why` sheet claims no reviewer (correct, none exists).

---

## 8. Recommendation / personalization logic that exists today

All server-side except the Keşfet suggester. No ML; no user-visible "because you..." text.
1. **Affinity** `preference_affinity(couple, pack, construct, day)` (`mig:20261012003200_v105_core.sql:820-837`): average over the two members of `min(1, 0.6 if pack in interests + 0.3 if stage-fits-pack + 0.2 if stage-fits-construct)`; **returns 0 on every 3rd day of year** (`doy % 3 = 0`) to stay neutral. Stage map: discovering -> eglenceli, romantik, anilar, sosyal_hayat, iyi_haber (& curiosity/self_disclosure); established/building -> derin, iletisim, takdir_minnet, bizim_evde, onarim_baglanma (& appreciation/capitalization); committed -> dugun_nisan, kayin_aile, para_hayat, gelecek, evlilik, aile, gelenek_degerler, birlikte_yasam (& shared_meaning/self_expansion/family_boundaries); long_distance -> uzak_mesafe, iletisim, romantik (& responsiveness/repair); transition -> onarim_baglanma, iletisim, sinirlar. Used as `-0.35*affinity` in daily question and daily round ordering (a soft tie-breaker that cannot outweigh one recent extra exposure), and as sort key in `pack_catalog`/`guide_catalog` **only for premium couples**.
2. **No-repeat / unseen-first** (6.1) is the main "recommendation".
3. **Starter sequence**: `daily_rank<=14` first. **Weekday presentation** rotation. **Season** (`season_tags`, GMT+3 Mediterranean) prefers seasonal-tagged items in season, pushes out-of-season to the end.
4. **Flirty slot** alternation and adult-pack preference (6.1).
5. **Language fit**: prefers content written in every language the couple uses; falls back en then tr (`content_fits`, `couple_languages`).
6. **Bond suggestion** `suggestBond` (`play/domain/topic_bond.dart:138-190`, UI `hub/bond_blocks.dart:~147,330`): from unlocked packs with a full round; if the user just played topic T, restrict to its kin list `bondKin[T]` (27 hand-written entries, `:93`); score = `weight * (0.5 + hash01(seed))` where weight = 1, +1 if started, +2 if <=6 questions to next stage, -0.7 if at the deepest stage; seed = 8-hour block + nudge counter + pack id (stable for 8 h, "başka öner" re-rolls); game picked by hash among full-round families. Stage thresholds `TopicBond.thresholdsFor(total)` (`:35`): base 0/6/16/32/60 questions answered together, scaled to `[0, .08, .2, .4, .7] * total` with >=2 more per stage so small topics are finishable. `topic_bonds()` counts **revealed items per pack across daily, games, guides** (`coalesce(item.pack_id, activity.pack_id)`).
7. **Today focus order** (`today_loop.dart:87-96`): ready-to-open 100, partner already answered 90/86/85, own half-done 76/75, fresh question 70, quiz 62, game 61; waiting 20; done 10; locked -1.
8. **Monthly check-in "talk about this" hint** (`monthly_checkin.dart:~225`): theme with max `2*|mine-partner| + (10-sum)/10`.
9. **Memory "Belki..."** suggestion pool, 1/hour (`memory_suggestions.dart`); **memory resurfacing** by calendar day (`memory_resurfacing`); **"1 yıl önce bugün"** milestone.
10. **Not present**: collaborative/behavioural scoring from answers, use of `depth`, `risk`, `target_effect`, `followup_type`, `follow_up` in selection or UI (client parses `follow_up` into models but nothing renders it; conversation starters are 3 static strings `konusStarterWhy/DidntKnow/Remind`, `discussion_screen.dart:548`), reaction/skip-based learning, per-couple exposure of constructs.

---

## 9. TODO / FIXME / deferred / retired markers

`grep -E "TODO|FIXME|HACK|XXX"` over `lib/`, `supabase/`, `tool/deploy`: **no matches**. Soft markers (file:line):
- `supabase/migrations/20261011002900_weekly_alignment.sql:1` "BERT deferred"; `20261010002800_local_bert.sql:1` "1.0.14: BERT runs on the phone" (no client code; model untracked).
- `lib/features/together/presentation/us_strip.dart:12` Günün hâli retired from UI; `lib/features/notifications/presentation/push_coordinator.dart:94` "Bu akşam konuşalım is gone from the product".
- `lib/features/question/domain/activity_item.dart:248` partner prediction removed; `lib/features/play/domain/play_catalog.dart:162-164` family `guess` retired; `lib/features/personalization/couple_context.dart:10` stages `building`/`transition` no longer offered; `lib/features/dates/domain/date_idea.dart:154` 3 retired ideas.
- `lib/app/env.dart:34-42` iOS widget and iOS remote push gated on paid Apple account (`tool/ios/enable_paid_account.md`).
- `lib/features/play/data/pack_catalog_repository.dart` `bonds()` swallows errors "older server".
- `supabase/functions/weekly-semantics/index.ts` 410 "analysis_moved_to_device" tombstone.
- Orphans: `/open`, `/settings/notifications`, `/settings/profile` routes; `InsightsTeaser`/`MemoriesStrip`/`SavedTeaser`; `insightsOverviewProvider`; `placeholder_screens.dart`.
- `lib/features/home_widget/` iOS faces written but unreachable in current build.
(No `1.1` string found in `lib/` or `supabase/`.)

---

## 10. Candidate 1.1 concepts: Implemented / Partial / Absent

| Concept | Status | Evidence / gap |
|---|---|---|
| Monthly review (summary of the month) | **Partial** | check-in card + live `insights()` counts + weekly archive exist; no month screen, no month push, no saved monthly artifact, `insights_overview` unused (4.6, section 2) |
| Relationship check-in questions | **Implemented** (hearts, 5 themes, monthly) | `monthly_checkin.dart`; no free-text/quality questions, no reminders, skip local-only, no analytics |
| Monthly memento / artifact | **Absent** | no table/RPC/screen; year page share card is the only generated artefact (seasonal, unmeasured) |
| Badges / achievements | **Absent** | milestones are text rows; streak-ish "Ritminiz" only |
| Recommendation engine | **Partial** | rules above (affinity, no-repeat, bond kin); no learning, no logging, no explanation per recommendation |
| Explainable "why this question" | **Partial** | ⓘ sheet + StrengthenLink show construct blurb and 1 citation (~45 sources in `evidence_sources`); no per-user reasoning; not shown on Today before answering |
| Expert-review metadata | **Partial (schema only)** | columns `review_level/reviewed_by/reviewed_at` + protocol doc `docs/content/uzman-inceleme-protokolu.md`; zero real reviews recorded; UI prints reviewer only if recorded |
| Then-vs-now re-ask | **Absent** (adjacent: Bizim Quizimiz recall quiz) | no longitudinal comparison of the same question; answers aren't versioned; quiz uses choice/binary from last 120 days (`start_our_quiz`) |
| Screen lock | **Absent** | no biometric/PIN/secure-flag code |
| Mood history | **Dormant** | `daily_moods` rows kept per day (history in DB), no UI, no export, no trend |
| Small gesture (Küçük jest) | **Absent** (adjacent: Dürt nudge, `tiny_challenge` daily presentation, 3 reply chips of retired mood feature) | no "gesture" object/RPC; `grep` for jest/gesture finds nothing relevant |
| Widgets on iOS | **Partial (code only)** | `ios/AtchaWidget/AtchaWidget.swift` + Dart snapshot writer; no Xcode target; `IOS_WIDGET_ENABLED` off; needs paid account |

### Handy anchors for 1.1 work
- Add an analytics migration by extending the name list in a new migration (pattern: drop/add `analytics_events_name_check`, see `v109_core.sql:801`) and the Dart enum; new prop keys also need the `track()` whitelist rewrite (`measurement.sql:51`).
- New RPCs must `revoke ... from public, anon` and grant to `authenticated` (privilege-hardening note `mig:20261001000800_account.sql:~190`).
- Content changes must be written to **both** a new migration and `supabase/seed.sql` (seed is re-applied by the deploy script).
- Free/paid gating for any new surface goes through `couple_is_premium` / `couple_access` (`mig:20261010000600`).
