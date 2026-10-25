# Atcha v1.0.9 Competitive Audit

Status: **canonical plan for v1.0.9.** Analysis and specification only; nothing in
`lib/`, `supabase/` or production was changed to write it.
Date: 25 Oct 2026. Baseline: branch `claude/atcha-1.0.8`, build 1.0.8 (32).
Competitor: Paired (17 screenshots, iOS, app version 26.42.0, taken 25 Oct 2026).

Evidence tags used throughout:

- **[P: file]**: Paired screenshot in `~/Desktop/paired_ss/`
- **[A: path]**: Atcha code, docs or rendered goldens/previews in this repo
- **[U: …]**: real Atcha usage, read-only aggregates from production
- **[I]**: inference. It is labelled as such and should be checked before anyone relies on it.

> **1.0.9 decisions that override this audit** (manager, 25 Oct 2026; see
> `ATCHA_V1.0.9_RESCORE.md`):
> Geçmiş stays a separate tab (item #9 not built); Günün karesi and Küçük jest are not
> built (v1.1); no paid-Apple dependency (item #7 dropped; iOS degrades to realtime,
> refresh-on-open, a badge and local reminders); the owner uses Android *and* iOS.

---

## 1. Executive Summary

**The scores.** Paired currently beats Atcha.

| | Paired | Atcha 1.0.8 |
|---|---:|---:|
| UI/UX weighted score | **74** | **67** |
| Design-principles average | 73 | 73 |
| Product weighted score | **72** | **66** |
| **Overall competitive score** (45 % UI/UX + 55 % product) | **73** | **66** |

The 1.0.7 internal benchmark in `PROGRESS.md` (Atcha 76, Paired 69) was desk research
on a rubric that weighted Turkey fit, memories and date features heavily. Three things
were not available to it, and this audit reverses its verdict:

- 20 days of real usage;
- the 17 Paired screens;
- the fact that this same couple ran an unbroken **24-day Paired streak** over the same
  period [P: IMG_9210].

**Where Atcha is behind.** Atcha is not losing on craft. Its design system is more
disciplined than Paired's, and the design-principles average is a tie. Atcha loses on
four product decisions:

1. **Partner presence is text, not faces.**
   - Paired puts both partners' photos, with a check each, on every shared item
     [P: IMG_9196, IMG_9206].
   - Atcha's Today cards say "Hilal cevapladı" in a status line.
   - A full presence component was built and is never mounted: `TodayHero`,
     `PresenceLine`, `FaceInvite`, `SealedPair` and `TwoVoices`, about 1.6k lines in
     `lib/features/today/presentation/widgets/`, are reachable only through
     `TodayHeroSkeleton`.
2. **The daily loop optimises answer volume, not conversation.**
   - In steady state (16–25 Oct) each partner answered ≈ 13 items a day.
   - The day's open question, the item that reliably turns into a two-sided
     conversation, was completed on only **3 of 10 days**.
   - Today orders it last: `const ['quiz', 'game', 'question']` in
     `today_screen.dart`.
   - Paired asks for **one** activity a day, and that one activity produced a long,
     two-sided chat thread [P: IMG_9207].
3. **The return trigger is broken and noisy at the same time.**
   - Pushes ran at 7–8 per user per day in steady state, mostly game mechanics
     (`game_started`, `game_turn`, `game_results`). Partners opened about one a day.
   - Since 8 Oct no "today is ready" push has gone out [U: `daily_ready` = 7 in total].
   - Selman uses Atcha on **both Android and iOS** (corrected after the audit: it had
     inferred an iPhone-only phone). Atcha has no remote push on iOS, and there will be
     no paid Apple Developer Program account, so on iOS the partner's actions cannot
     pull him back through a push; the return trigger there must come from the app
     itself (see the 1.0.9 correction below) [U + A].
4. **Too many surfaces for two people to use.**
   - Atcha 1.0.8 ships 13 game types, a weekly duel, a weekly game, guides, journeys,
     date ideas, date plans, Ask, a time capsule, a year page, memories, albums, a
     calendar, important dates, a weekly report, insights, saved items and an inbox,
     over five tabs that copy Paired's five tabs one for one.
   - In steady state the couple used **Today, the round results and their threads**.
   - Everything else had zero or near-zero use: the weekly game (0), capsule (0),
     journeys (0), saved items (0) and date plans (0); guides were used only in the
     first week.

**Where Atcha is genuinely ahead:**

- privacy and fair monetization: no ads, a real free plan, no content in analytics,
  mutual consent for intimacy;
- Turkish cultural fit and seven languages;
- a sealed reveal for every format;
- relational results ("what we learned", not scores);
- accessibility engineering;
- a distinctive, ownable visual identity (wine, ivory paper, glass objects).

Paired has real weaknesses as well:

- truncated titles everywhere in Explore [P: IMG_9200–9202, IMG_9205];
- a premium crown on almost every card;
- a ₺999 workbook upsell [P: IMG_9204];
- stock pet photos mixed into a flat-illustration system [P: IMG_9197].

**The smallest set of highest-leverage changes for v1.0.9:**

1. **Faces on everything shared.** Mount the presence that already exists on Today
   cards, Konuş rows and results.
2. **Re-order Today around conversation.** The next undone item becomes the focal
   paper. The question is no longer last, completed items collapse, and a finished
   round ends with a conversation prompt, not a "done" state.
3. **Rebuild the notification rhythm:**
   - one morning signal;
   - one "your turn" per round instead of three mechanics pushes;
   - one evening reminder at the couple's real hour (19:00 for this couple);
   - remote push on iOS (needs the paid Apple account).
4. **Konuş as the heart.** Faces, last-message previews, a "Sıra sende" filter and a
   first-message prompt on every result.
5. **Merge Geçmiş into Biz, four tabs instead of five.** This kills Biz's empty
   first-screen band and the Konuş/Geçmiş overlap, and it stops Atcha looking like
   "Paired, but burgundy".

Plus five new features, all cheap relative to their relationship value:

- **Günün hâli**: a one-tap daily check-in;
- **Şu an buradayız**: live co-presence and live reveal;
- **Bu akşam konuşalım**: carry an answer into tonight;
- **Küçük jest**: a weekly act built from the partner's own answers;
- **Günün karesi**: a sealed daily photo pair that grows Geçmiş. This one is the
  first to cut.

**Projection.** If the work is implemented well, the projected scores are
**UI/UX ≈ 74, product ≈ 73, overall ≈ 73**: parity with Paired, not a lead. Atcha would
still trail on:

- content breadth and expert framing;
- streak-strength retention;
- figure-ground colour contrast;
- iOS platform reach, until the Apple account exists.

---

## 2. Evidence & Methodology

### 2.1 Sources

| Source | What was read | Limits |
|---|---|---|
| **P** | All 17 screenshots `IMG_9196`–`IMG_9212` (1170×2532, iOS), viewed one by one | No onboarding, no answer flow, no reveal screen, no paywall plan page, no notifications. Paired functionality not shown in these screens is **not credited**. |
| **A** | Router and tabs (`lib/app/router.dart`, `app_tab.dart`), screens in `lib/features/*/presentation`, `docs/design-system.md`, `docs/design-direction.md`, `docs/terminology.md`, `PROGRESS.md` (1.0.3–1.0.8), `docs/release-1.0.8/*`, and the rendered goldens and previews (`test/features/*/goldens`, `test/goldens`, `docs/previews/v104–v108`) | The goldens use fixture data. Some goldens predate 1.0.8. The app was not run on a device for this audit. |
| **U** | Production Supabase (linked project, the repo's own `supabase db query --linked` path from `tool/analytics/README.md`). Every query ran inside `begin transaction read only … commit` and selected **aggregates, counts, timestamps and enums only** (no answer text, message text, memory titles or photos) | N = 1 couple, and one partner is the developer. See §2.2. |

### 2.2 How to read the usage data

The data covers one couple (couple id `8e138476…`, paired 5 Oct 2026), both partners
signed in, from 5 Oct to 25 Oct 16:55 (Istanbul time). That is 20.7 days. Both
partners have the beta premium grant (`atcha_private_beta`), so neither ever hit a free
limit.

The period splits into two phases, and the split matters:

- **Phase 1, build and QA (5–15 Oct).** Selman shipped 1.0.3 → 1.0.8 in these days.
  On some days he opened Konuş 21 times and Geçmiş 24 times, which is QA behaviour,
  not use.
- **Phase 2, steady state (16–25 Oct).** No commits after 14 Oct. This is the cleanest
  read of how Atcha lives in a real relationship.

Most conclusions use **phase 2**.

Other caveats:

- **Small N.** This is a small-N, qualitative behavioural case study. Patterns are
  used to find leaks, not to estimate population rates. Nothing is recommended for
  deletion only because two people did not use it.
- **Platforms.** Both device tokens are Android. Selman's token was last refreshed on
  14 Oct, a day he worked on the emulator (PROGRESS 1.0.8). **Correction:** the audit
  first read his Paired screenshots and the install notes as "his phone is an iPhone".
  The owner uses both platforms, so the truthful statement is only: on iOS Atcha has
  local notifications only (README), and that will not change (no paid Apple account).
- **The 1.0.8 install is unverified.** Weekly game, capsule and year have zero rows.
  The server migrations are applied, but whether build 32 reached both phones is
  **INSUFFICIENT EVIDENCE**. Those features are classed TOO EARLY TO KNOW, not UNUSED.
- **Sessions** = runs of events (answers, messages, analytics events) with gaps under
  30 minutes.

### 2.3 Privacy

No private text is reproduced. `IMG_9207` (a Paired chat) and `IMG_9208` (photos) are
discussed structurally only. User names appear only as S (Selman, the account owner)
and H (his partner), and only where needed.

### 2.4 Scoring method

- **0–100 per criterion.** Weights are set *before* scoring and justified in §8.
- **Insufficient evidence.** Criteria where Paired evidence is missing (onboarding,
  empty states) are marked **INSUFFICIENT EVIDENCE** and left out of *both* products'
  weighted totals. The weights are renormalised over what remains, so an absence does
  not punish or reward either product.
- **Precision.** Scores are rounded to whole numbers. A 2–3 point gap is within
  judgement noise.

---

## 3. Paired Screenshot Inventory

| File | Screen / flow | Layout and components | Engagement mechanism | Strengths | Weaknesses |
|---|---|---|---|---|---|
| IMG_9196 | **Home** (top) | <ul><li>34 pt bold "Home"</li><li>Pills top right: "Gift for you", a flame with 24</li><li>A dashed "add widget" tile</li><li>"Daily Activities": a **vertical rail** with a filled check, then hollow circles, beside three pastel cards</li><li>Cards: Quiz "Hosting Together" (peach, **both partners' photos with check badges**); Check-In (periwinkle, crown); Question (lilac, crown, truncated)</li><li>Floating pill tab bar, five labelled tabs, unread badge 1 on Discuss</li><li>Bottom: partly visible free-limit message</li></ul> | <ul><li>Shared streak</li><li>Daily rail with progress</li><li>Both faces as completion proof</li><li>Free limit of one activity a day</li></ul> | Instant partner state; colour-coded type; one clear task | <ul><li>Top third is a lone widget tile on empty navy (wasted space)</li><li>Two of three items locked</li><li>Check-In card is about 2.5× the quiz card's height for less content</li></ul> |
| IMG_9197 | Home (scrolled) | <ul><li>Sticky "Try Paired Premium" banner **overlapping** the collapsed header</li><li>"Recommended Packs: For you and Hilal", "See all"</li><li>Two-column stacked-deck cards with **stock pet and object photos**, "6 Questions", a crown on every card</li></ul> | Personalised shelf, premium pressure | Personal "for you and Hilal" framing | <ul><li>Stock pets clash with the illustration system</li><li>Clickbait titles ("6 Frisky Questions")</li><li>Banner collides with the header</li></ul> |
| IMG_9198 | **Explore** | <ul><li>Big title and search circle</li><li>Horizontal category icons: Questions, Games, Packs, Quizzes, Secret Missions (the last one clipped)</li><li>"Activities by area" list cards (Communication, Conflict, Sex & Intimacy, LGBTQ+, Connection…) with right-bleeding illustrations</li></ul> | Browse by relationship area | Strong information scent: areas map to couples' real problems | Five category icons plus areas plus more is a large choice set (Hick); clipped last icon |
| IMG_9199 | Explore (scrolled) | <ul><li>"For you and Hilal": life-stage cards (Newly Dating, Loving Long-Distance), full pastel</li><li>"Paired experts" carousel: headshots and credentials (therapist, Relate)</li></ul> | Personalisation by stage; authority | Credibility; stage framing | <ul><li>Experts read as marketing, with no direct action</li><li>Life-stage choice not obviously tied to Home</li></ul> |
| IMG_9200 | Area detail (Communication) | <ul><li>Full-bleed cream header with a paragraph and illustration</li><li>Segmented All / Unanswered / Answered</li><li>Rows: square thumbnail, outlined type chip, **truncated title** ("Calm Discus…", "How do you…", "What's som…")</li><li>A crown on every row</li></ul> | Progress filter (unanswered) | Clear header colour coding per area | **Titles truncated to 2–3 words** destroy information scent; nearly everything locked |
| IMG_9201 | Games list | Same row pattern; **four rows titled "You or me?…"** | — | Consistent component | Rows indistinguishable; only the thumbnails differ |
| IMG_9202 | Packs list | Pink header, rows "Recharge Yo…", "Protect Your…", "Navigating…" | — | — | Same truncation failure |
| IMG_9203 | Secret Missions | <ul><li>Purple header; centred art</li><li>"Try Secret Missions: unlock secret missions every week to surprise and delight your partner"</li><li>CTA "Start your 7-day free trial"</li></ul> | Paywall as empty state | Lovely concept: surprises for the partner | A whole feature is only a paywall |
| IMG_9204 | Workbooks upsell | Modal: "Add Workbooks to your plan", PDF bundle, ~~₺1499,97~~ ₺999,99, "33 % OFF", one-time payment, sample pages | Upsell beyond the subscription | Clear pricing | Heavy commercial pressure inside a relationship app |
| IMG_9205 | Tips | Pink header, "relationship tips designed by leading experts"; rows with **the same expert headshot repeated**, truncated titles, crowns | Expert content | Expert framing | Visual monotony; truncation; locked |
| IMG_9206 | **Discuss inbox** | <ul><li>Title and bookmark counter (0)</li><li>Filter chips: **All / Your turn / Unread / Chat (1) / partner's name**</li><li>Rows: thumbnail, type chip, **full multi-line title**, **last-message preview "Partner: …" / "You: …"**, date, **both faces with checks**, unread dot and "1 new message"</li></ul> | Unread and your-turn pull; social proof of the partner | **Best screen in the corpus**: presence, recency, turn-taking and preview in one row | Thumbnails reuse generic couple illustrations |
| IMG_9207 | Activity chat thread | <ul><li>Title, bookmark, share, close</li><li>Two-colour bubbles (own lilac, partner pink)</li><li>"Unread" divider</li><li>Input "Send a chat message"</li></ul> | Conversation attached to an activity | Long, two-sided, real conversation in one thread (private content not reproduced) | Plain chat; no link back to the answers inside the thread view |
| IMG_9208 | **Timeline** | <ul><li>Big title</li><li>Dismissible prompt "A time you achieved a goal with [partner]: Add a memory"</li><li>Year header</li><li>Two-column **photo grid** with date badges and titles; full-width cover; "Became a couple"</li><li>Floating + button</li></ul> | Memory prompts; nostalgia | <ul><li>Photo-first</li><li>Date badges scan fast</li><li>The prompt card solves the blank page</li></ul> | Dense photo walls with overlaid text; no conversation cue on memories |
| IMG_9209 | **Us** (top) | <ul><li>Lavender header, overlapping couple photos with a camera edit badge</li><li>"selman & Hilal", "Together since May 31, 2026"</li><li>Counter: 0 years / 4 months / 25 days</li><li>"Still in sync after 14,700,000 heartbeats."</li><li>Insights card (blurred, locked)</li></ul> | Identity; novelty stat | Warm couple identity | The heartbeat stat is gimmicky; insights locked behind blur |
| IMG_9210 | Us (scrolled) | <ul><li>"Unlock Relationship Insights" CTA</li><li>**Activity**: per-partner rows for activities completed (27 / 27), current streak (24 / 24), couple games won</li><li>**Special Dates**: anniversary "Set by Hilal", "In 7 months", gift art, "+ Add special date"</li></ul> | <ul><li>Parallel stats per partner</li><li>Streak</li></ul> | <ul><li>Mutuality made visible (both columns)</li><li>"Set by [partner]" attribution</li></ul> | Stats invite comparison; premium CTA again |
| IMG_9211 | Settings (top) | <ul><li>Grouped list rows with outline icons</li><li>Account (About you, About your relationship)</li><li>Subscription; Store (Gift cards)</li><li>Preferences (Personalized topics, Notifications, Add widget, Appearance and haptics, Language, **Screen lock**)</li></ul> | — | Complete and clear grouping; screen lock is a real privacy feature | Store and gift cards in settings |
| IMG_9212 | Settings (bottom) | <ul><li>Contact support, Copy Paired ID, Clear cache, **Crisis helplines**</li><li>Legal; Follow us on Instagram, TikTok, YouTube</li><li>Log out; version 26.42.0</li></ul> | Social follow | Crisis helplines are responsible | Social-media rows are noise |

### 3.1 Paired's design system (reverse-engineered)

| Dimension | Paired |
|---|---|
| Base / surfaces | <ul><li>Deep navy-violet world</li><li>Cards one step lighter violet with a **1 px lighter outline** (flat, no shadows)</li></ul> |
| Colour as information | **Pastel fills code the content type and area**: peach, periwinkle, lilac, cream, dusty pink. Dark-navy chips sit on pastel; outlined chips sit on dark rows. Violet/lavender for action and selection. |
| Margins and rhythm | <ul><li>≈ 17–18 pt side margins</li><li>≈ 24 pt between cards, ≈ 40 pt between sections</li><li>Lists ≈ 84 pt thumbnails at ≈ 120 pt row pitch</li></ul> |
| Radius | ≈ 20 pt on cards, fully round pills, ≈ 16 pt on thumbnails |
| Typography | <ul><li>One geometric sans</li><li>≈ 34 pt bold page titles, ≈ 22 pt section heads, ≈ 20 pt card titles, ≈ 17 pt body, ≈ 13 pt chips</li><li>Heavy weights dominate</li></ul> |
| CTA hierarchy | <ul><li>Lavender filled pill for the main CTA (trial, add date)</li><li>Underlined "See all" text links</li><li>Circular icon buttons top right</li></ul> |
| Icons | One outline line family; filled violet for the active tab; a crown badge for premium |
| Imagery | <ul><li>Flat vector illustration with diverse people (limited palette)</li><li>The couple's own photos (avatars, timeline)</li><li>Inconsistently, stock pet photos and expert headshots</li></ul> |
| Page composition | <ul><li>Tab roots: big left title and right pills</li><li>Detail pages: **full-bleed pastel header band** (title, description, illustration) over a dark list</li></ul> |
| Navigation | Five-tab floating pill bar, labels always on, selected tab in a lighter pill, badge on Discuss |
| Density | Low to medium; about three content units per screen |

---

## 4. Atcha Current-State Inventory

### 4.1 Navigation and screens (code truth)

Five tabs (`AppTab { today, explore, discuss, timeline, us }`; labels
`navToday/navExplore/navDiscuss/navTimeline/navUs`):

| Tab | Turkish label | Screen | Contents |
|---|---|---|---|
| Today | **Bugün** | `TodayScreen` | Greeting and date; progress line with "Bu soruyu geç"; three railed cards in server order: today's quiz, today's game (five items each) and the day's question (ivory paper, family art). Waiting room before a partner joins. Explore CTA once all three are done. |
| Explore | **Keşfet** | `PlayScreen` | Weekly game or duel entry; Quizzes (two families); Games; Topics shelf; Guides and journeys; Date ideas shelf; "Kendi sorunu sor" (Atcha+); free-plan note. **No page title.** |
| Talk | **Konuş** | `DiscussScreen` → `DiscussionScreen` | Answered items, newest first; filter (Tümü / Sorular / Quiz / Oyunlar); "Kaydedilenler"; each row opens the result and its thread. Threads support reply, copy, edit and delete. |
| History | **Geçmiş** | `MemoriesScreen` | Month-grouped memories mosaic, per-day answer summaries ("6 sorudan 4'ünde aynı"), albums, "Anı ekle" in the header. |
| Us | **Biz** | `UsScreen` | Names, faces, serif day count, "Bu hafta biz" card (shared answers / games / journeys, Birlikte ritim), "Takvimimiz", upcoming important dates; entries to the capsule and year page. |

**These five tabs mirror Paired's Home / Explore / Discuss / Timeline / Us one for
one.** `docs/design-direction.md` still says "Three tabs, kept on purpose", which is
documentation drift.

Pushed screens (router):

- the answer, seal, reveal and reaction flow: `AnswerScreen`, `RevealCeremony`,
  `ReactionBar`, reaction prompts such as "İyi haberi büyüt";
- round sessions and results: `SessionScreen`, `GameScreen`, `discussion_result.dart`;
- guides and journeys: `GuideScreen`, `GuideSessionScreen`;
- dates: `DateIdeasScreen` and the plan editor, important dates, the calendar
  (`/us/calendar`), the week page (`/us/week`, with tabs Bu hafta biz / Konular /
  Öğrendiklerimiz);
- weekly games and seasonal pages: `DuelScreen`, `WeeklyGameScreen` (Tahmin, Açık
  Artırma), `CapsuleScreen`, `YearScreen` (20 Dec–15 Jan);
- memories: editor, detail, photo viewer;
- account and support: Ask (custom question), Inbox, Saved, Settings, Notifications,
  Safety, Profile, Personalization, Paywall;
- auth and onboarding: auth, onboarding, connect, join, connected moment.

### 4.2 Design system

From `docs/design-system.md`:

- **Two themes, one language.** Bordo (deep wine) is the default; Güneş (honey/cream)
  is the light alternative, chosen per device.
- **Materials:** wine world with grain and glows; **ivory paper** for the focal thing
  (`PaperCard`); glass for chrome; rose for the partner; champagne for premium.
- **Type:** Inter and Inter Display (display 36, title1 30, title2 24, title3 20,
  headline 17, body 16/24), plus restrained Fraunces Light for moments and the day
  count.
- **Space and shape:** 4-pt scale, gutter **24**, section gap 40; radii 8 / 12 / 18 /
  28 / 36.
- **Icons and art:** Phosphor (one family). Art is Gemini-made **3D glass objects**,
  56+ pieces in both themes.
- **Motion and accessibility:** motion tokens with reduced-motion end states; haptics;
  48 dp targets; enforced contrast tests; 2× text layouts.

This is a mature, unusually well-engineered system.

### 4.3 Product capabilities (implemented)

**Core loop**

- One engine for everything: `activities` → `activity_items` → `answers`, with a
  sealed reveal under RLS.
- Today's three items: question, quiz and game.
- About 13 formats (`who_more`, `this_or_that`, `predict`, `red_green`,
  `what_would_you_do`, `kac_kalp`, `would_you_rather`, `guess`, `sirala`,
  `bizim_quiz`, `hizli_tur`, daily, custom).
- Predictions with verdicts; Dürt (nudge); reactions; threads on every item and memory.

**Content**

- 2,033 active questions in seven languages, with a no-repeat selector.
- The Yakınlık (intimacy) pack, opt-in by both partners.
- 24 duel topics, weekly lists, guides and 44 journeys, about 100 date ideas.

**Memories and history**

- Memories with up to 10 photos each (EXIF stripped), albums, "Geçen yıl bugün", an
  anniversary rewind.
- Important dates, a couple calendar, weekly reports, "Bu ay nasılız?".

**Platform and business**

- Android home-screen widgets (Bugün, Bu hafta biz, Anılar); the iOS widget waits for
  the paid account.
- Push through an outbox and FCM, with neutral server-rendered copy.
- Atcha+ shared by the couple; the free plan has the daily ritual and two games a day.
- First-party analytics with a closed event list and no content.

**Gaps**

- No realtime presence (Today polls every 30 s while waiting).
- No daily check-in, no screen lock, no Explore search.

---

## 5. 20-Day Real Usage Analysis

### 5.1 Timeline (Istanbul days; "rounds" = daily quiz and game rounds completed by both, by creation day)

```
day    S ans  H ans  msgs  rounds  question  sessions S/H
10-05    13     35     6     –       ✓          4/4    ← pairing day
10-06     1     11     0     –       ·          1/2
10-07     1      1     0     –       ✓          1/1
10-08    11      0     1     2       ·          3/0
10-09    62     22    13     2       ✓          7/5    ┐
10-10    42     67    29     2       ✓          6/6    │ phase 1: build + QA
10-11    30     43     5     2       ✓          8/3    │ (1.0.3 → 1.0.8 shipped)
10-12    69     65   154     2       ✓          7/5    │ ← duel + memory threads
10-13    28     21    63     2       ✓          9/4    │
10-14    33     33    54     2       ✓          9/7    │ ← 10 memories back-filled
10-15    46     46    40     2       ✓          5/5    ┘
10-16    15     15     8     2       ·          3/1    ┐
10-17    11     11    12     2       ✓          3/3    │
10-18    16     15     5     2       ·          2/2    │ phase 2: steady state
10-19    11     11     9     2       ✓          1/3    │
10-20    10     10     6     2       ·          2/1    │
10-21     0      0     0     0       ·          0/1    │ ← nobody answered
10-22    36     36    16     2       ✓          4/1    │ ← Explore burst
10-23    10     10    11     2       ·          2/2    │
10-24    11      0     0     0       ·          1/0    │ ← H absent
10-25    16     15     7     2       · (day open) 2/1   ┘
```

Messages per day, phase 2: `▂▃▁▂▂ ▄▃ ▂` (8, 12, 5, 9, 6, 0, 16, 11, 0, 7).
That is 74 in 10 days (S 38, H 36). Phase 1 had 365.

### 5.2 Observed facts

**Activity and sessions**

| Metric | Whole period | Phase 2 |
|---|---|---|
| Active days | S 20 / 21, H 19 / 21 | S 9 / 10, H 9 / 10 |
| Days on which both answered | 18 / 21 | **8 / 10** |
| Sessions (30-min gap) | S 80, H 57 | S 2.0 a day, H 1.5 a day |
| Median session length | S ≈ 5 min, H ≈ 3 min | — |
| Answers per user per day | — | S ≈ 13.6, H ≈ 12.3 (≈ 15 on days each was active) |

**Completion**

- Daily quiz and game rounds (2 a day) were completed by both on **8 / 10** days in
  phase 2.
- **The day's question was completed by both on only 3 / 10 days** in phase 2
  (13 / 21 over the whole period).

**Who goes first, and how fast the second answer comes**

| Metric | Whole period | Phase 2 |
|---|---|---|
| Who answers an item first | S 267, H 223 | **S 129, H 42 (75 % S)** |
| Gap from first to second answer, median | 64 min | 25 min |
| Second answer within 10 min | — | 13 % |
| Second answer after more than 6 h | — | 13 % |

Gaps by format (whole period):

- the light formats are fastest: `hizli_tur` and `kac_kalp` ≈ 19 min;
- the slower formats are `red_green` 246 min, `what_would_you_do` 218 min and
  `this_or_that` 143 min.

**Conversation**

| Metric | Phase 1 | Phase 2 |
|---|---|---|
| Completed items with any message | 52 / 78 | 18 / 25 (72 %) |
| Completed items where both wrote (two-sided) | 41 / 78 | **15 / 25 (60 %)** |
| Messages per thread with messages | 6.1 | **3.8** |
| Who opens the thread | S 33, H 19 | **H 12, S 6** |

Two-sided threads by item type in phase 2:

- **daily question: 3 / 3**;
- quiz: 4 / 8;
- game: 8 / 14.

Reply latency between partners (time to the other person's next message):

- whole period: median 7.6 min, p75 40 min (162 turns);
- **phase 2: median 198 min** (31 turns).

**Time of day.** In phase 2, **68 % of answers fall between 18:00 and 22:59**, and 19:00
alone holds 32 %. A smaller cluster sits at 10–13 h, and some at 01–02 h.

**Pushes**

- 639 queued in total: 420 sent, 214 `skipped_stale`, 5 with no token.
- Phase 2 volume: **S 7.3, H 8.4 pushes a day**.
- For H in phase 2, 40 of 84 were game mechanics (`game_started` 16, `game_turn` 16,
  `game_results` 8). The rest: messages 20, `gentle_reminder` 8.
- `daily_ready`: **7 in total, the last on 8 Oct**.
- Notification opens in phase 2: H ≈ 0.9 a day, S 1 in total.
- 44 % of H's sessions start at a notification open, against 15 % of S's.

**Memories**

- 18 memories, **all created by S**.
- **17 of 18 are back-filled** past events (May–Sep); 14 were created on 14–15 Oct.
- They drew **55 thread messages** (both partners) and 11 reactions.

**Reactions**

- 13 item reactions (`heart` 8, `didnt_know` 3, `me_too` 1);
- 32 emoji reactions on activities;
- 0 message reactions;
- 9 nudges, 3 prediction verdicts.

**Explore in phase 2**

- 7 `game_started` events, all by S (16, 22 and 25 Oct); H started none.
- Konuş opened ≈ 9 times; Geçmiş ≈ 5; insights last viewed on 11 Oct; the paywall
  last viewed on 13 Oct (S only).

**Features with zero rows:**

- saved items, date plans, journeys;
- weekly game (Tahmin / Açık Artırma), time capsule;
- solo games, message reactions.

**Low use, phase 1 only:**

- guides: 4 started, 2 completed (9–10 Oct);
- Ask: 2 custom questions, one each (14 Oct);
- duel: 1 match (week of 12 Oct);
- date-idea saves: 3;
- important dates: 1.

### 5.3 Interpretation [I]

1. **Steady-state Atcha is a two-minute, evening, Today-only ritual.** The quiz and
   game rounds get done because they are fast and collectively "finishable" (five
   taps). The *question*, which is open-ended, slower, last in order and asks the most
   of you, gets skipped on 7 of 10 days. **Yet it is the item that turns into
   conversation every time it is completed** (3 / 3 two-sided). The app's order puts
   its highest-value item behind its lowest-effort items.
2. **Initiation is lopsided, and the app reinforces it.**
   - S starts (75 % of first answers). H responds, mostly after a push.
   - H then opens most threads (12 / 18).
   - S replies hours later (median 198 min), probably because his own phone gets no
     remote push.
   - The relationship is balanced (messages 38 / 36); the *trigger asymmetry* is
     technical.
3. **Pushes describe mechanics, not the partner.** Three pushes per round
   ("started", "your turn", "results") cost attention and add little reason to open.
   An open rate of about 1 in 8 says they are background noise. The morning reason to
   open has silently disappeared (`daily_ready` stopped).
4. **Synchronous moments are where Atcha shines.** Phase 1's evening bursts (154
   messages on 12 Oct; replies in minutes) show the product produces rich
   conversation *when both are present*. In async mode a thread dies after about 4
   messages.
5. **Memories are conversation-dense but one-sided.** The back-filling looks like
   moving their story in from somewhere else; Paired's timeline shows the same kind of
   events [P: IMG_9208, I]. Memory threads drew 55 messages from both partners. H has
   created none, and since 15 Oct only one memory was added. Geçmiş does not grow from
   daily life.
6. **The catalogue is used by the builder, not the partner.** H never started an
   Explore round in steady state. Explore's breadth is not what keeps this couple.
7. **The competitor is in the same ten minutes.** Over the same days the couple kept a
   24-day Paired streak, completing 27 activities each [P: IMG_9210], and answered
   Paired questions on 22–24 Oct [P: IMG_9206]. Atcha competes for the same evening
   slot. **Paired asks for one thing a day and gets a conversation; Atcha asks for
   about 13 answers and gets about 4 messages.** This is a single Paired thread
   observed [P: IMG_9207], so the comparison is directional, not measured.

### 5.4 Busywork versus value

| Creates genuine couple interaction | Feels like busywork or ceremony |
|---|---|
| The day's question (3 / 3 two-sided) | Five-item game rounds that produce no thread (6 of 14 game rounds in phase 2) |
| Memory threads (55 messages) | Three mechanics pushes per round |
| Prediction results with "what we learned" (`predict` threads: 65 messages over 10 threads) | Weekly report and insights (viewed only in phase 1) |
| `what_would_you_do` and `this_or_that` threads (61 and 57 messages) | Guides (completed once, never again) |

---

## 6. Observed Atcha Core Loop

```
TRIGGER         S: habit / local reminder in the evening (~19:00). No morning signal since 8 Oct.
   ↓
OPEN            S opens Bugün (≈2 sessions/day, ~5 min)
   ↓
ACTION          S answers quiz (5) + game (5); the question often skipped
   ↓            → server: game_started + game_turn pushes to H
PARTNER         H opens from the push (44% of H's sessions), answers (median gap 25 min)
RESPONSE        → game_results push to S (lands on an Android token; on iOS there is no remote push)
   ↓
EMOTIONAL       Side-by-side results ("İkinizin cevapları yan yana"), learned items;
REWARD          H writes the first message on 2/3 of threads
   ↓
REPLY           S replies hours later (median 198 min); thread ends at ~4 messages
   ↓
RETURN TRIGGER  Tomorrow evening's habit. Nothing from the app carries the day's story forward.
```

**Where the loop leaks:**

| # | Leak | Evidence |
|---|---|---|
| L1 | The highest-value item is last and skippable | Question completed 3 / 10 days, but 3 / 3 two-sided when completed; `order` defaults to quiz → game → question [U, A] |
| L2 | No partner presence where you start | Today cards show no faces; the presence widgets are unmounted [A] |
| L3 | The trigger is asymmetric | On iOS there is no remote push (and will not be); the Android token was not refreshed since 14 Oct [U, A] |
| L4 | Mechanics pushes crowd out meaning | 40 of 84 of H's phase-2 pushes were game mechanics; ≈ 1 open a day [U] |
| L5 | Async conversation decays | Reply median 198 min; 3.8 messages a thread [U] |
| L6 | No bridge to real life | Saved 0, date plans 0. The day's discovery is not carried into the evening or the next day [U] |
| L7 | Shared history does not grow | 17 / 18 memories back-filled by one partner; 1 new memory since 15 Oct [U] |

## 7. Paired Inferred Core Loop

```
TRIGGER         Shared streak (flame 24 on Home) [P: IMG_9196, IMG_9210]; push (not visible → UNCLEAR)
   ↓
OPEN            Home → "Daily Activities" rail; one free activity [P: IMG_9196]
   ↓
ACTION          Do today's one activity (quiz/question)
   ↓
PARTNER         Partner's face gets a check on the same card [P: IMG_9196, IMG_9206]
RESPONSE
   ↓
EMOTIONAL       Chat inside the activity; unread divider, "1 new message",
REWARD          "Your turn" filter [P: IMG_9206, IMG_9207]
   ↓
RETURN TRIGGER  Streak +1; tomorrow's activity is locked until tomorrow (free limit)
                → scarcity + streak; premium for more [P: IMG_9196, IMG_9203]
```

**Why it is stickier:**

- one unit a day (low cost);
- the partner is visible as a face;
- a conversation is attached to that one unit;
- a streak that both share.

**Why it is not better than what Atcha can do:**

- most content is paywalled;
- the streak is loss-framed;
- the activities themselves are generic and truncated in lists.

**A stronger, non-manipulative v1.0.9 loop:**

```
Morning: one quiet signal ("Bugünün sorusu: …" — the question text, never an answer)
  → Today opens with both faces + Günün hâli (1 tap)
  → the next undone item is the focal card; the question is not last
  → partner answers → ONE push about the partner ("Hilal cevapladı — sıra sende")
  → result ends in a first-message prompt; if you're both here, it reveals live (Şu an buradayız)
  → "Bu akşam konuşalım" carries one discovery to the evening (at the couple's own hour)
  → Birlikte ritim shows days together, with grace, never a loss
```

The design rule: **every trigger names the partner or the shared thing, never the
app's mechanics.**

---

## 8. UI/UX Weighted Scorecard

**Weights**, sorted by strategic importance, sum to 100:

- **Relationship UX, 30.** A couples app exists to create mutual attention.
- **Product-experience UX, 22.** People must come back.
- **Interaction and HCI, 24.**
- **Visual, 18.** Kept deliberately below relationship value: a beautiful app couples
  stop opening has failed.
- **Mobile ergonomics, 6.**

| # | Criterion | W | Paired | Atcha | Δ | Winner | Evidence | Why it matters | Atcha action |
|---|---|---:|---:|---:|---:|---|---|---|---|
| 1 | Partner presence and shared state | 8 | 82 | 55 | −27 | **Paired** | Faces with checks on Home and Discuss rows [P: IMG_9196, IMG_9206]; per-partner stats [P: IMG_9210]. Atcha: status text only; `PresenceLine` unmounted [A]. | The partner must feel present where you act | Faces on every shared card and row (§17 #1, §16 #3) |
| 2 | Creating and sustaining conversation | 8 | 80 | 68 | −12 | Paired | Thread per activity, unread and your-turn filters, last-message preview [P: IMG_9206, IMG_9207]. Atcha: threads on everything, reaction prompts "İyi haberi büyüt" [A: `reacted_dark_standard.png`]; phase 2: 3.8 messages a thread, 198 min replies [U]. | Conversation *is* the relationship value | Konuş redesign; first-message prompts; live mode |
| 3 | Daily return reason and habit UX | 8 | 80 | 60 | −20 | **Paired** | Streak flame and one daily unit [P: IMG_9196]; 24-day streak [P: IMG_9210]. Atcha: three items, rhythm dots, Android widget; 8 / 10 days, question 3 / 10, no morning push [U]. | Retention is the precondition for every other value | Today rework, rhythm, push rhythm |
| 4 | Mutuality and reciprocity mechanics | 6 | 74 | 74 | 0 | Tie | Both must answer; both-face checks [P]. Atcha: sealed reveal for every format, nudge, partner columns, verdicts [A]. | Fairness between partners | Keep; add "you started N, they started N" only privately (no) → **keep as is** |
| 5 | IA and navigation clarity | 6 | 76 | 64 | −12 | Paired | Same five tabs; Paired titles every tab root. Atcha: Konuş and Geçmiş overlap (answers in both), Keşfet has no title, docs say three tabs [A]. | Users must know where things live | Four tabs: Geçmiş into Biz; a title on every tab root |
| 6 | Visual hierarchy and scannability | 6 | 74 | 68 | −6 | Paired | Bold titles, colour-coded chips [P]; but **truncated titles** [P: IMG_9200–9202, IMG_9205]. Atcha: clean type scale, one paper focal, but wine-on-wine cards and three similar-weight Today cards [A: `today_s1_neither_standard.png`]. | Fast decisions | Family tints; a focal for the *next* item |
| 7 | Emotional warmth, intimacy without cringe | 5 | 72 | 68 | −4 | Paired | Warm human illustration, but "6 Frisky Questions" with pets [P: IMG_9197]. Atcha: candle-lit and sophisticated, but abstract glass pebbles are impersonal [A: `connected_days_standard.png`, `play_tab_dark_standard.png`]. | Safety and warmth | Faces and photos carry warmth; art carries meaning |
| 8 | Feature coherence versus overload | 5 | 68 | 52 | −16 | **Paired** | Paired: many areas but one structure (area → list) [P: IMG_9198–IMG_9202]. Atcha: about 20 surfaces; zero use of 6+ in steady state [U, A]. | Coherence drives understanding | Prune and merge; hide what is empty |
| 9 | Imagery and illustration | 5 | 80 | 64 | −16 | Paired | Consistent flat human scenes plus own photos [P: IMG_9198, IMG_9208]; stock-pet inconsistency [P: IMG_9197]. Atcha: high-production glass objects, but repetitive blobs with weak semantic link to the activity [A: previews v105r/v108]. | Imagery tells you what a thing is | Semantic art per family; couple photos in hero places |
| 10 | First session and time-to-value | 5 | **INSUFFICIENT EVIDENCE** | 72 | — | — | No Paired onboarding screens. Atcha: solo couple at first launch, own answer before the partner joins, "Bağlandınız" moment [A: `connected_days_standard.png`]. | — | (left out of totals) |
| 11 | Progression and reward feedback | 4 | 72 | 68 | −4 | Paired | Rail checks, streak, completion counts [P: IMG_9196, IMG_9210]. Atcha: rail states, reveal ceremony, "üçünü de bitirdiniz", results [A]. | Closure feels good | Collapse done items with faces; kinder rhythm |
| 12 | Cognitive load, Hick, progressive disclosure | 4 | 68 | 72 | +4 | Atcha | Paired Explore: five categories plus areas plus stages plus experts [P: IMG_9198–IMG_9199]. Atcha Today: exactly three [A]. | Fewer choices, faster action | Keep Today at three or fewer; simplify Keşfet |
| 13 | Information scent and discoverability | 4 | 64 | 62 | −2 | ≈ | Paired areas are good, truncation is bad. Atcha tiles have honest subtitles; v1.0.8 surfaces buried (capsule and year in Biz) [A, U]. | Finding the right thing | Fewer, better-labelled entries |
| 14 | Brand distinctiveness | 4 | 68 | 80 | +12 | **Atcha** | Generic purple-pastel wellness look [P]. Wine, ivory paper, Fraunces numeral and glass objects are ownable [A]. | Remembered and trusted | Keep; do not drift toward pastel |
| 15 | Private, personal feel | 3 | 66 | 74 | +8 | Atcha | Paired: store, gift cards, social follow, workbook upsell [P: IMG_9204, IMG_9211, IMG_9212]. Atcha: no ads, names everywhere, nothing commercial in the flow [A]. | Intimacy needs privacy | Keep |
| 16 | Colour system, contrast, material | 3 | 76 | 62 | −14 | Paired | Pastel cards on navy give strong figure-ground and type coding [P]. Atcha: one hue; differentiation relies on material [A]. | Grouping by colour is pre-attentive | Family tints on paper (inside the palette) |
| 17 | Typography and spacing rhythm | 3 | 74 | 80 | +6 | Atcha | Heavy, uniform weights [P]. Atcha: disciplined Inter scale, 24 pt gutter, a 40 pt section rhythm [A]. | Readability | Keep |
| 18 | Polish and consistency | 3 | 77 | 75 | −2 | ≈ | Paired: banner over header [P: IMG_9197], mixed imagery. Atcha: very consistent, but dead code, doc drift, Biz empty band [A]. | Trust | Cleanup items |
| 19 | Fitts, tap targets, one-handed use | 3 | 74 | 76 | +2 | ≈ | Big cards, floating "+" [P: IMG_9208]. Atcha: 48 dp minimum, thumb-zone actions [A]. | Comfort | Keep |
| 20 | Screen economy and density | 3 | 66 | 60 | −6 | Paired | Paired Home: empty top third [P: IMG_9196]. Atcha: **Biz first screen is a tall empty band** [A: `us_rich_light_standard_tall.png`, `us_rich_dark_standard.png`]; Today gaps up to 76 pt. | Every pixel should earn its place | Merge Geçmiş into Biz; tighten Today |
| 21 | Empty, error and recovery states | 2 | **INSUFFICIENT EVIDENCE** | 80 | — | — | Only a paywall-as-empty state for Paired [P: IMG_9203]. Atcha: full set of states with goldens [A]. | — | (left out of totals) |
| 22 | Accessibility | 2 | 62 | 82 | +20 | **Atcha** | Contrast fine; dynamic type unknown [P]. Atcha: contrast tests, 2× text, reduced motion, 48 dp [A]. | Inclusion | Keep |

Row 4, mutuality: the action is to keep it as it is. A private "you started N, they
started N" count was considered and rejected.

**Weighted totals** (rows 10 and 21 left out, weights renormalised over 93):
**Paired 74 · Atcha 67.**
Including Atcha's two extra rows on its own: 67.

**Category scores (Paired / Atcha):**

| Category | Paired | Atcha |
|---|---:|---:|
| Relationship UX | 77 | 66 |
| Product-experience UX | 75 | 60 |
| Interaction and HCI | 71 | 68 |
| Visual | 75 | 72 |
| Mobile | 70 | 68 |

### 8.1 HCI principles, applied

| Principle | Paired | Atcha | Notes |
|---|---|---|---|
| Hick–Hyman | Home good (one free item); Explore heavy | Today excellent (three); Keşfet long; 13 game types | Atcha: keep Today at three, reduce Keşfet families |
| Fitts | Large cards; top-right streak and gift far from the thumb | 48 dp minimum, bottom primary actions | Both fine; Atcha's paired-avatar settings entry is top right |
| Gestalt proximity | Rail joins daily items [P: IMG_9196] | Rail too; but `TodayGap` up to 76 pt separates header from content | Tighten Today |
| Gestalt similarity | Pastel = content type | Every card is a glass/wine rectangle; similarity is *too* strong, so items do not separate | Family tints |
| Gestalt common region | Outlined cards; header bands per area | Paper versus glass regions | Good on both |
| Visual hierarchy | Strong | Strong typographically; weak on Today's focal choice | The focal must be the *next* action |
| Recognition over recall | Faces, chips, last message | Text status; type eyebrows | Faces |
| Cognitive load | Moderate | Low on Today, high across the app | Prune |
| Information scent | Areas good, truncation bad | Honest subtitles | Never truncate (keep) |
| Progressive disclosure | Locked items show but cannot open | Today shows three; Keşfet shows everything at once | Collapse Keşfet |
| Consistency | Mostly | Very high | — |
| User control | Bookmark, share | Skip question, edit and delete messages, opt-in tone | Atcha better |
| Feedback | Checks, streak | Reveal ceremony, haptics, seal | Atcha richer; Paired more *social* |
| Accessibility | Unknown dynamic type | Enforced | Atcha better |

---

## 9. Design Principles Scorecard

| Principle | Paired | Atcha | Evidence |
|---|---:|---:|---|
| Balance | 72 | 66 | Paired Home top third empty [P: IMG_9196]; Atcha Biz empty band, Today's mass sits low [A] |
| Hierarchy | 80 | 72 | Paired: bold title → chip → title; Atcha: clear type, but three equal-weight Today cards with the focal paper last |
| Proportion | 70 | 70 | Paired Check-In card oversized; Atcha balanced tiles, oversized Biz hero gap |
| Rhythm | 74 | 76 | Both regular; Atcha token-driven 40 pt sections |
| Alignment | 80 | 82 | Both on a strict left edge |
| Contrast | 82 | 64 | Pastel on navy versus wine on wine; Atcha's paper is the only strong contrast |
| Unity | 74 | 84 | Paired mixes illustration, stock and experts; Atcha one material language |
| Consistency | 76 | 80 | Atcha components everywhere; Paired varies |
| Whitespace | 70 | 66 | Both have dead zones; Atcha's is larger (Biz) |
| Emphasis | 78 | 70 | Paired: one CTA per screen; Atcha emphasises the question while ordering it last |
| Gestalt grouping | 78 | 72 | Paired's rail plus colour; Atcha's uniform glass blurs groups |
| Density | 66 | 62 | Both low; Atcha lower |
| Scannability | 62 | 70 | Paired's truncation is severe; Atcha's full titles and subtitles |
| Discoverability | 70 | 58 | Atcha's 1.0.8 features unreachable in practice (0 use); Paired's category row |
| Interaction clarity | 74 | 72 | Both clear; Atcha's "Sıra sende →" is good |
| Emotional design | 76 | 70 | Faces and photos (Paired) beat abstract glass (Atcha) for warmth |
| Brand distinctiveness | 66 | 82 | Atcha ownable |
| Accessibility | 62 | 84 | Atcha engineered |
| Responsive / mobile composition | 72 | 74 | Atcha has a tested small-phone and 2× parity |
| Perceived polish | 80 | 78 | Close |
| **Average** | **73** | **73** | **Tie: Atcha's craft is not the problem** |

---

## 10. Product Weighted Scorecard

| Dimension | W | Paired | Atcha | Evidence | Why this weight |
|---|---:|---:|---:|---|---|
| Relationship value (real closeness, conversation) | 16 | 74 | 70 | Paired: long two-sided thread [P: IMG_9207], areas such as conflict and intimacy [P: IMG_9198]. Atcha: question 3 / 3 two-sided; results as discovery; memory threads 55 messages [U, A]. | The product's reason to exist |
| Retention mechanism / daily loop | 14 | 80 | 58 | Streak 24 [P: IMG_9210]; Atcha 8 / 10 days, no morning signal, iOS push missing [U, A] | Value needs return |
| Partner interaction and presence | 12 | 78 | 62 | Faces, your-turn, previews [P: IMG_9206]; Atcha text status [A] | Two-player product |
| Content quality and depth | 12 | 80 | 70 | Paired: expert areas, packs, tips, stages [P: IMG_9198–IMG_9205] (mostly locked). Atcha: 2,033 questions in seven languages, no-repeat, but light formats dominate and the deep formats (guides, journeys) go unused [A, U]. | Fuel for the loop |
| Feature coherence | 9 | 68 | 50 | §8 #8 | Overload kills comprehension |
| Long-term usefulness (history, memory) | 9 | 66 | 72 | Paired timeline and special dates [P: IMG_9208, IMG_9210]; Atcha Geçmiş with daily summaries, albums, on-this-day, weekly report, capsule [A] | Months 3–12 |
| Emotional resonance | 8 | 74 | 68 | §8 #7 | Felt meaning |
| Personalisation and cultural fit | 7 | 60 | 80 | "For you and Hilal", life stage [P: IMG_9197, IMG_9199]; Atcha Turkish culture, seven languages, two-language couples, preferences [A] | Fit |
| Differentiation | 6 | 60 | 66 | Paired is the category default; Atcha is distinctive but has a Paired-clone IA | Why choose Atcha |
| Trust, privacy, monetisation fairness | 4 | 55 | 80 | Crowns everywhere, ₺999 upsell, trial-only feature [P: IMG_9197, IMG_9203, IMG_9204]; screen lock and crisis lines are positives [P: IMG_9211, IMG_9212]. Atcha: real free plan, no ads, no content in analytics, mutual consent [A]. | Intimate data |
| Polish and reliability | 3 | 80 | 70 | Mature app; Atcha has emulator-only performance numbers, iOS push and widget pending [A: PROGRESS] | Hygiene |

**Paired product: 72 · Atcha product: 66.**

**Overall competitive product score** (45 % UI/UX + 55 % product; product is weighted
higher because a couples app is judged by whether couples keep using it):

| | Paired | Atcha |
|---|---:|---:|
| **Overall** | **73** | **66** |

---

## 11. Paired vs Atcha Feature Matrix

Paired functionality is credited **only if visible** in the 17 screenshots.

| Category | Capability | Class | Evidence |
|---|---|---|---|
| Daily ritual | Daily item(s) with a progress rail | **BOTH** | P: IMG_9196 · A: `TodayScreen` |
| Daily ritual | Three daily items (question, quiz, game) free | **ATCHA ONLY** | A; Paired shows one free and two crowned [P: IMG_9196] |
| Daily ritual | Shared streak counter | **PAIRED ONLY** | P: IMG_9196, IMG_9210. Atcha deliberately uses "Birlikte ritim" (days connected, no loss) [A] |
| Daily ritual | Weekly check-in | **PAIRED ONLY** (premium) | P: IMG_9196. Atcha has a *monthly* "Bu ay nasılız?" [A] |
| Daily ritual | Daily mood or need check-in | **NEITHER / OPPORTUNITY** | — |
| Questions | Sealed answers revealed together | **BOTH** (Atcha for every format) | A: RLS reveal rule; P: both-check badges imply joint completion |
| Questions | Partner-written custom question | **ATCHA ONLY** (Atcha+) | A: `AskScreen` |
| Questions | Skip or swap today's question | **ATCHA ONLY** | A: `DailySkipLink` |
| Games | Quiz and game formats | **BOTH** | P: IMG_9201 ("You or me?"); A: 13 formats |
| Games | Weekly duel or weekly game | **ATCHA ONLY** | A: `DuelScreen`, `WeeklyGameScreen` |
| Games | "Couple games won" stat | **PAIRED ONLY** | P: IMG_9210 |
| Content | Packs by topic | **BOTH** | P: IMG_9197, IMG_9202 · A: Topics shelf, `ThemeScreen` |
| Content | Browse by relationship area (communication, conflict…) | **PAIRED ONLY** | P: IMG_9198, IMG_9200 |
| Content | Life-stage collections | **PAIRED ONLY** | P: IMG_9199 |
| Content | Expert profiles and tips | **PAIRED ONLY** | P: IMG_9199, IMG_9205 |
| Content | Evidence-sourced content with "why this question" | **ATCHA ONLY** | A: `content_set_evidence`, `why_this_question_opened` |
| Content | Intimacy content with mutual opt-in | **ATCHA ONLY** (consent model) | A: `tone_consents`, Yakınlık. Paired has a "Sex & Intimacy" area [P: IMG_9198]; its consent model is UNCLEAR |
| Content | Turkish cultural content, seven languages | **ATCHA ONLY** | A |
| Content | Unanswered / Answered filter | **PAIRED ONLY** | P: IMG_9200 |
| Content | Catalogue search | **PAIRED ONLY** | P: IMG_9198 (search button) |
| Conversation | Thread per activity | **BOTH** | P: IMG_9207 · A: `DiscussionScreen` |
| Conversation | Inbox with your-turn / unread filters and last-message preview | **PAIRED ONLY** (Atcha has type filters, no preview or your-turn) | P: IMG_9206 · A: `DiscussScreen` |
| Conversation | Reply, edit, delete messages | **ATCHA ONLY** (visible) | A: v107 message edit and delete |
| Conversation | Reaction prompts after reveal ("İyi haberi büyüt") | **ATCHA ONLY** | A: `reacted_dark_standard.png` |
| Conversation | General couple chat not tied to an activity | **UNCLEAR FROM EVIDENCE** (Paired "Chat" chip [P: IMG_9206]) | — |
| Conversation | Bookmark and save | **BOTH** | P: IMG_9206, IMG_9207 · A: Kaydet / Saved |
| Conversation | Live co-presence | **NEITHER / OPPORTUNITY** | — |
| Partner awareness | Partner faces with completion checks | **PAIRED ONLY** (Atcha: built, unmounted) | P: IMG_9196, IMG_9206 · A: `presence.dart` |
| Partner awareness | Nudge (Dürt) | **ATCHA ONLY** (visible) | A |
| Memories | Photo timeline | **BOTH** | P: IMG_9208 · A: `MemoriesScreen` |
| Memories | Memory prompt card ("A time you…") | **PAIRED ONLY** | P: IMG_9208 |
| Memories | Conversation and reactions on memories | **ATCHA ONLY** (visible) | A |
| Memories | Albums, "Geçen yıl bugün", anniversary rewind | **ATCHA ONLY** | A |
| Memories | Day summaries of answers inside history | **ATCHA ONLY** | A: `v105-history-day-red.png` |
| Memories | Time capsule | **ATCHA ONLY** | A |
| Identity | Couple profile, together-since, day count | **BOTH** | P: IMG_9209 · A: Biz hero |
| Identity | Special dates and anniversary countdown | **BOTH** | P: IMG_9210 · A: important dates, calendar |
| Insights | Weekly insights | **BOTH** (Paired locked) | P: IMG_9209, IMG_9210 · A: `/us/week`, weekly report |
| Insights | Per-partner activity stats | **PAIRED ONLY** | P: IMG_9210 |
| Reflection | Year-in-review | **ATCHA ONLY** | A: `YearScreen` (seasonal) |
| Surprise | Secret missions (surprises for the partner) | **PAIRED ONLY** (premium) | P: IMG_9203 |
| Shared experiences | Date ideas and date plans | **ATCHA ONLY** (visible) | A |
| Platform | Home-screen widget | **BOTH** (Atcha Android only) | P: IMG_9196, IMG_9211 · A |
| Platform | Two visual themes | **ATCHA ONLY** (visible) | A: Bordo / Güneş. Paired "Appearance and haptics" [P: IMG_9211] is UNCLEAR |
| Privacy / control | Screen lock | **PAIRED ONLY** | P: IMG_9211 |
| Privacy / control | Crisis helplines / safety | **BOTH** | P: IMG_9212 · A: `SafetyScreen` |
| Privacy / control | No ads; no content in analytics | **ATCHA ONLY** (verified in code) | A |
| Monetisation | Workbooks, gift cards | **PAIRED ONLY** | P: IMG_9204, IMG_9211 |
| Delight | Novelty stat ("heartbeats") | **PAIRED ONLY** | P: IMG_9209 |
| Recommendations | "Recommended for you two" | **PAIRED ONLY** (visible) | P: IMG_9197, IMG_9199 |
| Notifications | Push content and cadence | **UNCLEAR FROM EVIDENCE** for Paired | — |

---

## 12. Screen-by-Screen Comparison

### 12.1 Home / Bugün
[P: IMG_9196, IMG_9197] · [A: `TodayScreen`, `today_s1_neither_standard.png`, `today_menu_standard.png`]

**What Paired does better**

- Both partners' faces with checks on the card.
- One clear free unit.
- The streak is visible.
- A colour per type.

**What Atcha does better**

- Three real, free items.
- A calm greeting by name and time of day.
- A skip for the question.
- No crowns.
- Honest progress line.

**What Paired does badly**

- Two of three items locked.
- An empty top third.
- A premium banner colliding with the header.
- Stock-pet packs.

**What Atcha does badly**

- The question, the conversation engine, is the last of three.
- No faces.
- Three similar-weight cards on one hue.
- Large dead gaps (`TodayGap` up to 76 pt).
- Done items look much like undone ones.

**What Atcha should borrow**

- Faces with checks. **COPY THE PRINCIPLE.**
- Colour per family. **ADAPT THE PATTERN** within the wine palette.

**What Atcha should not borrow**

- The streak flame (loss framing). **DO NOT COPY.**
- Locked items on Home. **DO NOT COPY.**

**What Atcha can do better than both:** a Today whose focal card is always *the next
thing to do together*, with live faces (Şu an buradayız), Günün hâli in the header and
a conversation prompt as the day's closure.

### 12.2 Explore / Keşfet
[P: IMG_9198–IMG_9205] · [A: `PlayScreen`, `v105r-explore-red.png`, `play_tab_dark_standard.png`]

**What Paired does better**

- Areas mapped to real relationship needs.
- A life-stage shelf.
- A page title and search.
- Unanswered / Answered filter.

**What Atcha does better**

- Full titles and honest one-line subtitles.
- Nothing locked by default.
- A free-plan note instead of crowns.
- A weekly ritual (duel).

**What Paired does badly**

- Truncated titles ("Calm Discus…").
- Four identical "You or me?" rows.
- A crown on everything.
- An upsell modal.

**What Atcha does badly**

- No title.
- Long, flat scroll of shelves.
- "Quiz'ler" versus "Oyunlar" is a distinction users cannot predict.
- Glass tiles look alike.
- v1.0.8 features hidden and unused.

**What Atcha should borrow**

- Browse by need or area. **ADAPT**: Atcha's packs already carry topics; group them as
  "Ne konuşalım?" needs.
- Unanswered filter. **COPY THE PRINCIPLE.**

**What Atcha should not borrow**

- Experts as decoration, workbooks, trial-only features. **DO NOT COPY.**

**What Atcha can do better than both:** a short Keşfet that starts with "Size özel:
bu hafta ikinizin en çok konuştuğu konudan devam" (from their own threads), then four
needs, then everything else collapsed.

### 12.3 Discuss / Konuş
[P: IMG_9206, IMG_9207] · [A: `DiscussScreen`, `DiscussionScreen`, `v104-build20-discuss-red.png`]

**What Paired does better**

- Last-message preview.
- Faces with checks per row.
- "Your turn" and "Unread" filters.
- An unread divider in the thread.

**What Atcha does better**

- Every thread opens *with the answers side by side* (the result is the thread's
  header).
- Reply, edit and delete.
- Reaction prompts.
- Saved items.

**What Paired does badly**

- Thread view loses the answers.
- Generic thumbnails.

**What Atcha does badly**

- Rows lack preview, faces and turn state.
- Filters by *type* (Sorular / Quiz / Oyunlar) instead of by *what needs me*.

**What Atcha should borrow**

- Preview, faces and your-turn. **COPY THE PRINCIPLE.**
- Filter chips. **ADAPT:** Sıra sende · Okunmamış · Kaydedilen.

**What Atcha should not borrow:** the separate general "Chat". **DO NOT COPY.**
WhatsApp owns that; Atcha's threads are *about something*.

**What Atcha can do better than both:** a "first line" prompt drawn from the specific
difference in the result ("İkiniz farklı seçtiniz: neden?"), and live reveal when both
are present.

### 12.4 Timeline / Geçmiş
[P: IMG_9208] · [A: `MemoriesScreen`, `v105-history-day-red.png`]

**What Paired does better**

- Prompt card that solves the blank page.
- Date badges.
- A floating "+".

**What Atcha does better**

- Day summaries of answers ("6 sorudan 4'ünde aynı").
- Memory threads and reactions.
- Albums and on-this-day.

**What Paired does badly**

- Text over photos.
- No conversation on memories.

**What Atcha does badly**

- A separate tab that overlaps Konuş.
- One partner created every memory.
- The day card is a tall glass slab with mostly empty space
  [A: `v105-history-day-red.png`].

**What Atcha should borrow:** a contextual memory prompt. **ADAPT:** draw it from their
own answers ("Kadıköy'de yağmur dediniz: bir anı ekleyin?").

**What Atcha can do better than both:** history that writes itself from daily life
(Günün karesi, "Konuştuklarımız") and lives inside Biz.

### 12.5 Us / Biz
[P: IMG_9209, IMG_9210] · [A: `UsScreen`, `us_rich_dark_standard.png`, `us_rich_light_standard_tall.png`]

**What Paired does better**

- Couple photo identity.
- Per-partner activity columns.
- "Set by Hilal" attribution.
- Special dates in place.

**What Atcha does better**

- The serif day-count moment.
- The "Bu hafta biz" card with rhythm.
- A calendar.
- No locked insights.

**What Paired does badly**

- Heartbeat gimmick.
- Blurred, locked insights.
- Repeated premium CTAs.

**What Atcha does badly**

- **A tall empty wine band between the hero and the week card** on tall phones.
- Initials instead of photos by default.
- Thin content.

**What Atcha should borrow**

- Attribution ("Hilal ekledi"). **COPY.**
- Per-partner columns. **DO NOT COPY:** they invite comparison.

**What Atcha can do better than both:** Biz as "our story": hero, this week, what is
coming, then the Geçmiş gallery, in one scroll with no dead space.

### 12.6 Completion, results and reveal
[P: none visible → INSUFFICIENT EVIDENCE] · [A: `reacted_dark_standard.png`, `round_results_dark_standard.png`]

Atcha's reveal ceremony, the ivory answer cards, the "İyi haberi büyüt" reaction
prompts and the "Sen / Hilal" side-by-side results are **Atcha's strongest screens**.
The weakness is the results list: rows of chips at the same weight, and no single
highlighted difference to talk about.

### 12.7 Settings
[P: IMG_9211, IMG_9212] · [A: `settings_dark.png`]

Atcha's settings are cleaner (theme previews, consent switch, no store or social
rows). Paired has **screen lock** and an "Add widget" entry. Borrow both:

- screen lock: v1.1;
- the "Add widget" row: v1.0.9, cheap.

### 12.8 Paywall and premium

[P: IMG_9203, IMG_9204] versus `PaywallScreen`. Atcha is fairer. Do not change the
model. Paired's free model (one activity a day) shows that scarcity plus a streak
retains, but it does so through pressure.

---

## 13. What Paired Does Better

1. **Partner presence as faces** on every shared item [P: IMG_9196, IMG_9206, IMG_9210].
2. **A conversation inbox that pulls you back**: last message, unread, your turn
   [P: IMG_9206].
3. **One daily unit plus a shared streak**, an unambiguous return reason
   [P: IMG_9196, IMG_9210], with evidence it works for this couple: 24 unbroken days.
4. **Colour as information**: pastel fills code type and area, giving strong
   figure-ground [P: IMG_9196, IMG_9199].
5. **Browse by relationship need** (communication, conflict, intimacy, connection) and
   by life stage [P: IMG_9198, IMG_9199].
6. **Memory prompts** that remove the blank page [P: IMG_9208].
7. **Human imagery**: illustrated people and the couple's own photos in hero places
   [P: IMG_9198, IMG_9209].
8. **Platform completeness**: widget entry, screen lock, crisis lines [P: IMG_9211, IMG_9212].

## 14. What Atcha Does Better

1. **A sealed reveal for every format**, with relational results (agreement and
   discovery, never a score) [A].
2. **Generosity**: three free daily items, no crowns in the flow, a real free plan, no
   ads, no upsells [A].
3. **Privacy engineering**: no content in analytics, EXIF stripping, mutual-consent
   intimacy, unlink and delete flows [A].
4. **Cultural and language fit**: Turkish everyday culture, seven languages,
   two-language couples on one item [A].
5. **A design system and accessibility**: tokens, contrast tests, 2× layouts, reduced
   motion, both themes [A].
6. **An ownable identity**: wine, ivory paper, glass objects, the Fraunces day count [A].
7. **Conversation tooling**: reply, edit, delete; reaction prompts that model
   active-constructive responding [A].
8. **History that includes answers**, not only photos (day summaries, Öğrendiklerimiz) [A].
9. **Scannability**: full titles, never truncated [A versus P: IMG_9200].

## 15. What Paired Gets Wrong

Each item is backed by screenshot evidence, and each is an opening for Atcha.

1. **Truncated titles** destroy information scent across Explore lists ("Calm
   Discus…", "How do you…", "Recharge Yo…", "Jealous Part…")
   [P: IMG_9200, IMG_9201, IMG_9202, IMG_9205].
2. **Visual sameness in lists.** Four rows read "You or me?…" [P: IMG_9201]; the tips
   list repeats one headshot [P: IMG_9205].
3. **Premium pressure everywhere:**
   - a crown on nearly every card [P: IMG_9197, IMG_9200–IMG_9202, IMG_9205];
   - a sticky premium banner [P: IMG_9197];
   - a feature that is only a trial CTA [P: IMG_9203];
   - a ₺999 workbook upsell [P: IMG_9204];
   - insights blurred and locked [P: IMG_9209, IMG_9210];
   - a store and gift cards in settings [P: IMG_9211].
4. **Inconsistent imagery.** Flat illustration, stock pet photography and expert
   headshots in one app [P: IMG_9197, IMG_9205].
5. **Clickbait or infantilising pack framing.** "6 Frisky Questions" with a cat, "6
   Revealing Questions" with a pug in a blanket [P: IMG_9197].
6. **Wasted space.**
   - The Home top third is a lone widget placeholder [P: IMG_9196].
   - The Check-In card is oversized for its text.
7. **Gamified comparison.** Per-partner "Couple games won" and streak columns
   [P: IMG_9210] invite scorekeeping.
8. **Loss-framed retention.** The streak flame [P: IMG_9196] works, and it is pressure.
9. **Gimmicks.** "Still in sync after 14,700,000 heartbeats" [P: IMG_9209].
10. **Commercial noise in a private space.** Follow us on Instagram, TikTok and YouTube
    [P: IMG_9212].

## 16. What Atcha Gets Wrong

No politeness bias.

1. **The highest-value item is placed last.** `order` defaults to quiz → game →
   question; the question was completed on 3 / 10 steady-state days and is two-sided
   whenever completed [A, U].
2. **The partner is not visibly present.** Status text instead of faces. About 1.6k
   lines of presence and hero UI (`today_hero.dart`, `hero_faces.dart`,
   `presence.dart`) are dead code [A].
3. **Push noise without meaning.**
   - 7–8 pushes per user per day.
   - Game mechanics dominate, at three pushes per round.
   - About one open a day.
   - The morning signal is gone since 8 Oct.
   - iOS has no remote push [U, A].
4. **Feature sprawl.**
   - About 20 surfaces for a loop that uses three.
   - In steady state there was zero use of the weekly game, capsule, journeys, saved,
     date plans and solo.
   - Guides were used once [U, A].
   - Each 1.0.x release added surfaces rather than deepening the loop (PROGRESS).
5. **A cloned IA.** Five tabs identical to Paired's (Home / Explore / Discuss /
   Timeline / Us). Konuş and Geçmiş overlap: answers live in both. Atcha's own design
   doc says three tabs [A].
6. **Dead screen space.**
   - The Biz first screen has a tall empty band [A: `us_rich_light_standard_tall.png`];
     PROGRESS 1.0.7 (28) itself notes the gap is wide on big phones.
   - The Geçmiş day card is mostly empty glass [A: `v105-history-day-red.png`].
   - Today's gaps reach 76 pt.
7. **One hue, weak figure-ground.** Wine card on wine page; three Today cards and all
   Keşfet tiles look alike. Material variety (paper, glass) is not enough to separate
   content types at a glance [A].
8. **Abstract art with little meaning.** The glass pebbles are beautiful and
   repetitive. "Ne Kadar Benziyoruz?", "Hangimiz Daha…?", the connected moment, the
   duel and results all use near-identical gems. They do not tell you *what* the
   activity is or *who* it is about [A].
9. **The async conversation dies.** Phase 2: 3.8 messages a thread, 198-min replies;
   nothing invites a second exchange [U].
10. **One-sided shared history.** One partner created 18 of 18 memories; history is not
    fed by daily life [U].
11. **Explore has no title or search**, and its "Quiz'ler / Oyunlar" split is an
    engineering taxonomy, not a user one [A].
12. **Documentation drift and stale goldens.**
    - `design-direction.md` still describes three tabs.
    - Some goldens predate 1.0.8 or render fixture fallbacks ("Bugün için
      hazırlanamadı") as the visible state [A].
13. **Process: builder-driven scope.** Eight builds in ten days, many with new surfaces,
    while the loop's basic leaks (order, presence, push rhythm) stayed. This is a
    product-management issue, not an engineering one [A: PROGRESS, I].

---

## 17. Atcha Strategic Differentiation

What Atcha can credibly own, based on what is already real:

| Differentiator | Already real? | Perceivable? | Usage support? | Defensible? | Trivial for Paired to copy? | Lean in? |
|---|---|---|---|---|---|---|
| **1. "The app that makes you talk, not tick boxes"**: sealed reveal on everything, relational results, reaction prompts, a conversation-first loop | Partly: reveal, results and prompts exist; the loop still optimises volume | Partly: results screens yes, Today no | Yes: question 3 / 3 two-sided; `predict`, `what_would_you_do` and `this_or_that` threads are the richest | Medium: it is a product philosophy plus execution, not a feature | Features yes, the philosophy no (Paired's model monetises volume and access) | **Yes, the main thesis for v1.0.9** |
| **2. Private and generous by design**: no ads, a real free plan, no content in analytics, mutual consent for intimacy | Yes | Partly: users feel the absence of crowns; privacy is invisible unless told | Indirect (beta premium; no paywall friction observed) | High: Paired's business model depends on locking | Hard: they would have to change monetisation | **Yes**: make it visible in small honest lines, never as marketing |
| **3. Made for this culture and these languages**: Turkish everyday life, two-language couples | Yes | Yes for Turkish users | This couple chats in Turkish even inside Paired's English UI [P: IMG_9207, structural] | High for TR; medium elsewhere | No, it takes content investment | **Yes** in TR; keep the seven languages, do not expand further in v1.0.9 |
| **4. Your story grows from what you say**: answers and memories in one history, on-this-day, year page, capsule | Partly: the pieces exist and are not connected to daily life | Weakly | Mixed: memory threads are dense; history does not grow | Medium | Partly | **Yes, through v1.0.9 features** (Bu akşam konuşalım → Konuştuklarımız; Günün karesi; Küçük jest) |

**Not a differentiator:** the glass-object art and the wine palette *alone*. They are
ownable brand assets, but users choose apps for what happens between them. They must
carry meaning (families, faces) to matter.

**Atcha must not win by becoming "Paired, but burgundy."** The five-tab clone IA is
exactly that risk.

---

## 18. Five Existing Features to Improve

Ranked by expected product impact.

### 18.1 Bugün (`TodayScreen`): rebuild the daily loop around conversation

**Current state**

- Greeting.
- Progress line.
- Three railed cards in the order quiz → game → question.
- Partner state as text.
- An Explore CTA when all three are done.

**Problem**

- The highest-value item comes last.
- No faces.
- Done and undone cards weigh the same.
- Completion ends in "done" rather than in a conversation.

**Real-usage evidence [U]**

- Question completed on 3 / 10 days, rounds on 8 / 10.
- The question is two-sided 3 / 3.
- 68 % of answers fall at 18–23 h.
- S starts 75 % of items.

**UI/UX evidence [A]**

- `today_s1_neither_standard.png`: three similar cards, large gaps.
- `presence.dart` and `today_hero.dart` are unmounted.

**Paired comparison:** faces with checks plus one unit plus a rail [P: IMG_9196].

**Root cause:** the order was chosen as "least effort first" (code comment) to raise
completion counts. Volume became the implicit metric.

**Proposed v1.0.9 change**

1. **Focal = the next undone item**, a big paper card. Completed items collapse to slim
   rows with both faces and checks. Rows that are waiting show a breathing partner
   ring, reusing `Avatar(waiting:)` and `PresenceLine`.
2. **Server order → question first** (or question second after one quick item). Run it
   as an `experiment_arm` if there is ever volume; for now, just decide.
3. **Header = two faces plus Günün hâli** (new feature 1), replacing the greeting's
   empty space.
4. **Closure = conversation.** When all three are done, show the single most
   interesting *difference* of the day ("Bugün 1 konuda ayrıldınız: …") with
   "Konuşmayı aç" and "Bu akşam konuşalım" (new feature 3), instead of the Explore
   link.
5. Tighten `TodayGap` (max 76 → about 32). Use family tints on the paper (§23.6).

**What to preserve**

- Three items maximum.
- The skip.
- Calm copy.
- No streak loss.
- The waiting room before pairing.
- 2× layout parity.

**Expected impact:** question completion from 3 / 10 to at least 6 / 10 days; more
two-sided threads per day.

**Implementation cost:** M (client, plus one server order change, plus a "day's
difference" RPC built from existing outcome data).

**Success metric:** both-answered question days per 10; two-sided threads per active
day.

### 18.2 Notifications (`push-dispatch`, outbox kinds): from mechanics to meaning

**Current state**

- About 20 push kinds.
- `game_started`, `game_turn` and `game_results` fire per round.
- `gentle_reminder` replaced `daily_ready` after 8 Oct.
- iOS is local-only.

**Problem:** high volume, low meaning, no morning reason, asymmetric delivery.

**Real-usage evidence [U]**

- 7–8 pushes per user per day in phase 2.
- 40 of 84 of H's pushes were mechanics.
- About 0.9 opens a day.
- 214 `skipped_stale`.
- `daily_ready` = 7, the last on 8 Oct.
- 44 % of H's sessions were push-led, against 15 % of S's.

**UI/UX evidence:** README (iOS remote push disabled); `notification_prefs` has
`daily_hour 9`, `reminder_hour 20`.

**Paired comparison:** cadence not visible (UNCLEAR). The streak serves as the trigger.

**Root cause:** pushes were added per event type as features grew, and no per-day
budget exists.

**Proposed v1.0.9 change**

1. **Budget:** at most 4 non-message pushes per user per day. Message pushes collapse
   per thread (one per 10 min).
2. **Per-round collapse.** No `game_started`. One push when the partner finishes
   ("Hilal quiz'i bitirdi, sıra sende"). One `game_results` only if you have not
   opened the round since.
3. **A morning signal at `daily_hour`** with the *question text* (never answers),
   restoring the return reason. Suppress it if Today was opened already.
4. **An evening reminder at the couple's mode hour** (derived from their answers; 19:00
   here), not a fixed 20:00, and only if something is undone. Keep the gentle copy.
5. **iOS remote push. MUST**, external: needs the paid Apple account. Follow
   `tool/ios/enable_paid_account.md`.
6. Investigate why `daily_ready` stopped (policy change versus bug) before changing it.

**What to preserve**

- Server-rendered neutral copy.
- Never answer content.
- Grouped preferences.
- No guilt.

**Expected impact:** fewer pushes with higher open rates; symmetric triggers.

**Implementation cost:** S–M (server dispatch rules plus one RPC; iOS is an external
dependency).

**Success metric:** pushes per user per day ≤ 4 non-message; opens per sent ≥ 25 %;
the share of first answers by H rises toward 40–50 %.

### 18.3 Konuş (`DiscussScreen`, `DiscussionScreen`, `discussion_result.dart`): make the conversation the heart

**Current state**

- A list of answered items with type filters.
- A thread under each result.
- Reaction prompts on the daily question.

**Problem**

- The list shows no state (who is waiting, what is new, what was said).
- Results do not hand you a first line.
- The async thread dies.

**Real-usage evidence [U]**

- Phase 2: two-sided 15 / 25.
- 3.8 messages a thread.
- Replies take 198 min.
- H opens 12 of 18 threads.
- 0 message reactions.

**UI/UX evidence [A]:** filters by *type* (Tümü / Sorular / Quiz / Oyunlar); empty
state [A: `v104-build20-discuss-red.png`].

**Paired comparison:** previews, faces, your-turn and unread [P: IMG_9206]; a long
thread [P: IMG_9207].

**Root cause:** Konuş was designed as an archive ("everything you answered"), not as an
inbox of live conversations.

**Proposed v1.0.9 change**

1. **Rows:** a family-tinted thumbnail; the title in full; **the last message preview
   ("Hilal: …")**; time; **both faces with checks or a waiting ring**; unread count.
2. **Filters: Sıra sende · Okunmamış · Kaydedilen · Tümü.** Type filters become
   secondary or are removed.
3. **A first-line prompt on every result.** Choose the item where you differed (or the
   partner's surprising pick) and offer two tappable openers ("Neden bunu seçtin?",
   "Bunu bilmiyordum"). This reuses the reaction-prompt pattern already used on the
   daily question.
4. Live updates when both are present (new feature 2).
5. Message reactions: keep, but surface them with long-press only (current state).
   Do not promote.

**What to preserve**

- Result-as-thread-header.
- Reply, edit, delete.
- Neutral copy.
- Saved.

**Expected impact:** more two-sided threads; faster replies; Konuş becomes a reason to
open.

**Implementation cost:** M (list RPC adds last message and read state, which partly
exist in `discussion_preview` and `inbox`; client rows; prompt selection).

**Success metric:** share of completed items with a two-sided thread ≥ 70 %; median
reply < 60 min; messages per thread ≥ 5.

### 18.4 Biz + Geçmiş (`UsScreen`, `MemoriesScreen`): one place for "our story"; four tabs

**Current state:** Biz = hero, week card, calendar (an empty band on tall phones).
Geçmiş = a separate tab with the memory mosaic and day summaries.

**Problem**

- Two thin tabs.
- Overlap with Konuş.
- Dead space.
- One-sided memory creation.
- A Paired-clone IA.

**Real-usage evidence [U]**

- Geçmiş opened about 5 times in phase 2.
- 17 / 18 memories back-filled by S.
- H created 0.
- 1 new memory since 15 Oct.
- Memory threads drew 55 messages.

**UI/UX evidence [A]:** `us_rich_light_standard_tall.png`; `design-direction.md`
originally intended "Biz: our story (dates, memories gallery, insights, saved,
timeline)".

**Paired comparison:** a separate Timeline tab with a prompt card [P: IMG_9208]; Us with
special dates [P: IMG_9210].

**Root cause:** tabs were added to mirror the competitor rather than to fit Atcha's
content volume.

**Proposed v1.0.9 change**

1. **Tabs: Bugün · Konuş · Keşfet · Biz.** Conversation comes before catalogue.
2. **Biz scroll:**
   - hero (names, faces or photos, day count);
   - "Bu hafta biz";
   - what is coming (dates, capsule if any);
   - **Hikâyemiz**: the Geçmiş gallery with month dividers and day summaries,
     including "Konuştuklarımız" entries from new feature 3.
   - No dead band: the gallery fills the screen.
3. **Memory prompt card** generated from their own answers or dates ("Bir anı ekle:
   ilk buluşmanız 31 Mayıs").
4. **Attribution** ("Hilal ekledi") and a partner-addressed prompt so the *other*
   partner adds one.
5. `/timeline` redirects to `/us#story`; widget and push routes are updated.

**What to preserve**

- Day summaries.
- Albums.
- On-this-day.
- Memory threads.
- The serif day count.
- The photo pipeline.

**Expected impact:** less navigation, a fuller Biz, two-sided history.

**Implementation cost:** M (routing, shell, layout; no schema change).

**Success metric:** memories created by each partner per month; Biz scroll depth;
no tab-switch confusion reported.

### 18.5 Keşfet (`PlayScreen`) and surface pruning: depth on demand, not a feature shelf

**Current state:** weekly game or duel, Quizzes, Games, Topics, Guides and journeys,
Date ideas, Ask, the free note. No title, no search.

**Problem**

- A long uniform scroll with an engineering taxonomy.
- New surfaces unused.
- Nothing personalised.

**Real-usage evidence [U]:** phase 2 Explore starts 7 (S only, 0 by H); weekly game 0;
journeys 0; date plans 0; guides only phase 1; duel 1 match.

**UI/UX evidence [A]:** `v105r-explore-red.png` (similar glass tiles; empty art slots in
fixtures); no page title.

**Paired comparison:** areas, life stages and search [P: IMG_9198, IMG_9199]; but
truncation and locks [P: IMG_9200].

**Root cause:** each release added an entry, and none were removed or merged.

**Proposed v1.0.9 change**

1. **A title "Keşfet"** and a one-line purpose.
2. **"Sizin için"**: one card that continues the topic of their most active recent
   thread, or the pack they reacted to most.
3. **"Ne konuşalım?"**: 4–6 needs (İletişim, Gelecek, Aile, Yakınlık if opted in,
   Eğlence, Anılar) mapped to existing pack and topic tags. Each opens a mixed round.
4. **Merge** Quiz'ler and Oyunlar into "Oyunlar" (a format chip inside).
5. **Guides and journeys:** one entry. **Duel and weekly game:** one "Haftanın oyunu"
   entry (already there).
6. **Hide empty or unused entry points** behind "Tümü" (date plans, solo).
   **Do not delete** server features.
7. Unanswered filter inside packs.

**What to preserve**

- Full titles and subtitles.
- No crowns.
- The free note.
- The Ask entry.

**Expected impact:** less load; Explore becomes the "one more" after Today.

**Implementation cost:** S–M (client composition plus a "Sizin için" query).

**Success metric:** Explore rounds started by *each* partner per week; time to first
tap.

---

## 19. Five New Pareto-Efficient Features

### 19.1 Candidate scoring

**Benefit criteria** (score 0–100; weight):

- user value 12;
- relationship value 14;
- retention 12;
- differentiation 8;
- frequency 10;
- evidence strength 10;
- time-to-value 6.

**Cost criteria** (burden 0–100, counted as 100 − burden; weight):

- implementation effort 8;
- engineering risk 5;
- UX complexity 5;
- content burden 4;
- maintenance 3;
- privacy risk 3.

`Score = Σ weight × value / 100`. Costs are 28 % of the total, which strongly penalises
big builds, content factories and privacy risk.

| Candidate | UV | RV | Ret | Diff | Freq | Ev | TTV | Effort↓ | Risk↓ | UXc↓ | Content↓ | Maint↓ | Priv↓ | **Score** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---:|
| **Günün hâli** (daily one-tap check-in) | 75 | 80 | 80 | 60 | 95 | 55 | 90 | 30 | 20 | 30 | 40 | 25 | 35 | **75** |
| **Şu an buradayız** (live co-presence and reveal) | 75 | 85 | 75 | 80 | 80 | 70 | 80 | 50 | 45 | 35 | 5 | 35 | 25 | **74** |
| **Bu akşam konuşalım** (carry an answer offline) | 70 | 85 | 60 | 70 | 60 | 70 | 85 | 20 | 15 | 25 | 10 | 15 | 15 | **74** |
| *Couple streak (Paired-style)* | 60 | 35 | 80 | 10 | 95 | 75 | 90 | 15 | 10 | 15 | 5 | 10 | 5 | *70*: excluded, see below |
| **Küçük jest** (weekly act from partner's answers) | 70 | 85 | 55 | 90 | 45 | 60 | 60 | 40 | 30 | 35 | 35 | 30 | 20 | **67** |
| **Günün karesi** (sealed daily photo pair) | 75 | 70 | 75 | 45 | 85 | 45 | 75 | 55 | 45 | 40 | 25 | 45 | 60 | **64** |
| General couple chat | 55 | 55 | 60 | 15 | 70 | 40 | 80 | 35 | 30 | 30 | 0 | 40 | 30 | 59 |
| "Then versus now" re-ask after months | 65 | 75 | 35 | 85 | 20 | 40 | 30 | 35 | 25 | 30 | 10 | 20 | 15 | 58 |
| Voice-note answers | 65 | 70 | 50 | 50 | 50 | 25 | 60 | 65 | 55 | 40 | 0 | 50 | 70 | 53 |
| Expert-reviewed guided programs | 70 | 75 | 50 | 40 | 40 | 50 | 40 | 70 | 30 | 40 | 90 | 70 | 10 | 52 |
| AI weekly narrative | 60 | 55 | 45 | 55 | 15 | 30 | 40 | 60 | 65 | 30 | 20 | 60 | 85 | 45 |

The couple streak scores high on retention, but it is **excluded as a new feature**:

- it contradicts an explicit owner decision (no loss-framed streaks; PROGRESS WS4);
- it is loss-framed by nature;
- its retention role is better served by improving the existing *Birlikte ritim*
  (§23.4: visible on Today, grace days, never a loss).

### 19.2 Winner 1: Günün hâli (Today's state)

- **User problem:** Atcha knows how your partner answers hypotheticals, not how they
  are *today*. Today opens on an empty greeting.
- **Why now:**
  - Today's header space is idle.
  - Avatars and presence components exist.
  - The Android widget can show it.
  - It is the lightest meaningful daily act, and light acts are exactly what this
    couple completes daily [U: rounds 8 / 10 versus question 3 / 10].
- **Evidence:**
  - [U] Today is opened daily, and light formats are answered fastest (≈ 19 min).
  - [A] Only a *monthly* "Bu ay nasılız?" exists.
  - [P] Paired's Check-In is *weekly and premium* [P: IMG_9196].
- **How Atcha does it better:** daily, free, two taps. The partner responds with one
  tap. It is never charted as mood tracking, never scored, gone at midnight.
- **Core flow:**
  1. Today header shows both faces.
  2. Under yours: "Bugün nasılsın?", five states (glass objects).
  3. Optional need chip: Sessizlik · Sarılma · Konuşmak · Yardım · Kutlamak.
  4. The partner sees it on their Today header and gets one push (inside the budget).
  5. The partner taps a reply: Yanındayım · Akşam konuşalım · ❤.
  6. You see the reply under your state.
- **MVP scope:**
  - table `daily_states(couple_id, user_id, day, state, need, reply, updated_at)` with
    RLS for couple members only;
  - RPCs `set_daily_state` and `reply_daily_state`;
  - Today header component;
  - push kind `daily_state` (budgeted);
  - Android widget face shows the partner's state;
  - five state objects plus need chips, art in **both themes**;
  - strings in seven languages;
  - analytics `daily_state_set` and `daily_state_replied` with **no state value in
    props** (mood is sensitive, KVKK).
- **Do not build yet:**
  - history or charts;
  - free text;
  - reminders to fill it in;
  - streaks;
  - AI interpretation.
- **Expected impact:** a daily reason for *both* partners to open; partner awareness;
  conversation starters.
- **Effort:** S–M.
- **Risks:**
  - It may become an obligation, so it is optional and silent if skipped.
  - Negative states may worry the partner, so the reply options are supportive.
  - Mood is sensitive data, so it is couple-only and kept out of analytics.
- **Success metrics:**
  - both partners set a state on ≥ 5 / 7 days;
  - reply rate ≥ 60 %;
  - days where a state is followed by a thread or answer.
- **Why Pareto-efficient:** the highest frequency for the lowest content burden (five
  states and five needs) on existing UI pieces.

### 19.3 Winner 2: Şu an buradayız (live together mode)

- **User problem:** asynchronous threads die. The richest Atcha conversations happened
  when both were in the app.
- **Why now:**
  - Evening concentration: 68 % of answers at 18–23 h.
  - Today already polls.
  - `couple_pulse` exists; Supabase Realtime presence is available in the stack.
- **Evidence:**
  - [U] Replies take 7.6 min (median) when both are online versus 198 min async.
  - [U] 154 messages on one synchronous day.
  - [A] There is no realtime presence; the 30 s polling runs only while waiting.
  - [P] Paired shows no live presence (UNCLEAR).
- **How Atcha does it better:** presence only while *both* are in the foreground. No
  "last seen" is stored or shown. When both are there, everything is live.
- **Core flow:**
  1. Open Atcha while your partner is in it.
  2. Both faces glow: "İkiniz de buradasınız".
  3. The rounds' partner progress updates live, and the reveal happens the moment the
     second answer lands.
  4. "Birlikte başla" opens the same round on both phones.
  5. The thread updates instantly.
- **MVP scope:**
  - a Realtime presence channel per couple (foreground only);
  - presence state in a provider, faces lit on Today, Konuş and the thread;
  - replace polling with realtime refresh while both are present;
  - an invite to start a round together (presence-gated, no push);
  - settings switch "Buradayken göster" (default on);
  - no schema change except an optional analytics event `together_session`.
- **Do not build yet:**
  - typing indicators;
  - last-seen;
  - voice or video;
  - "watching" indicators on specific screens.
- **Expected impact:** deeper, faster conversation in the evening slot, and Atcha's
  most distinctive moment.
- **Effort:** M.
- **Risks:**
  - realtime cost and battery (foreground-only limits both);
  - the feeling of being watched (the opt-out switch handles it);
  - iOS background behaviour.
- **Success metrics:**
  - the share of rounds completed with both present;
  - messages per thread and reply latency in present versus async sessions.
- **Why Pareto-efficient:** no content, reuses the existing engine, and targets the
  observed highest-value behaviour.

### 19.4 Winner 3: Bu akşam konuşalım (bring it to tonight)

- **User problem:** results surface real differences ("Bunu bilmiyordum"), and then
  they evaporate. Saving has no purpose: saved items 0, date plans 0.
- **Why now:** Kaydet and `saved_items` exist. The couple's evening hour is known from
  their data.
- **Evidence:**
  - [U] Threads average 3.8 messages; saved 0; evening concentration.
  - [P] Paired's bookmark is passive (count 0) [P: IMG_9206].
  - [I] Couples finish conversations in person.
- **How Atcha does it better:** an *intention with a time*, not a bookmark. Done
  conversations become history ("Konuştuklarımız").
- **Core flow:**
  1. On any revealed item or result, tap "Bu akşam konuşalım".
  2. The partner sees it on Today in the evening ("Bu akşam için 1 konu"), with one
     reminder at the couple's hour.
  3. After talking, either taps "Konuştuk" plus an optional one-line note.
  4. It is archived in Biz → Hikâyemiz.
- **MVP scope:**
  - extend `saved_items` with `intent` (`save` | `tonight`), `due_day`, `done_at`,
    `note`, or a sibling table;
  - Today evening card;
  - the reminder is part of the evening push (budgeted);
  - "Konuştuklarımız" entries in the story;
  - a cap of 3 a day;
  - art in both themes for the evening card.
- **Do not build yet:**
  - calendar integration;
  - agendas;
  - AI conversation guides;
  - multi-day scheduling.
- **Expected impact:** closes the loop between the app and real life; feeds history
  with conversations, not only photos.
- **Effort:** S.
- **Risks:** could feel like homework, so it is capped, gentle and never overdue.
- **Success metrics:**
  - the share of flagged items marked "Konuştuk";
  - flags per week from *each* partner.
- **Why Pareto-efficient:** the smallest build of the five, with high relationship
  value and a fix for leaks L5–L7.

### 19.5 Winner 4: Küçük jest (a small act, from their own words)

- **User problem:** answers are insight that never turns into behaviour.
- **Why now:** about 450 joint revealed answers in three weeks [U] sit unused after the
  reveal. "Öğrendiklerimiz" exists [A].
- **Evidence:**
  - [U] Daily rounds done 8 / 10 days.
  - [A] Results already compute what was learned.
  - [P] Paired's Secret Missions is generic and trial-gated [P: IMG_9203].
- **How Atcha does it better:**
  - The suggestion comes from *your partner's own revealed answer*.
  - It is private to you; the partner sees it only if you choose to reveal it after
    doing it.
  - It is free.
- **Core flow:**
  1. Once a week, a private card appears: "Hilal yorgun akşamlar için 'uzun bir
     yürüyüş' dedi. Bu hafta bir akşam öner."
  2. Tap "Yaptım".
  3. Optional reveal: "Selman senin için bir jest yaptı".
  4. Partner reaction; the item can be thread-able.
- **MVP scope:**
  - tag about 100 eligible questions (`jest_eligible`) with **one template per
    question**; the option label is inserted, so there is no per-option writing;
  - seven languages;
  - weekly server pick from *revealed* answers only; never from the intimacy pack;
    never negative items;
  - one card on Today (weekday) or Keşfet;
  - done and reveal states;
  - art in both themes.
- **Do not build yet:**
  - AI-generated suggestions;
  - gifts or shopping;
  - scorekeeping of jests.
- **Expected impact:** turns Atcha's answer corpus into real-world care, which is
  distinctive and hard to copy without the reveal engine.
- **Effort:** M. Content burden is about 100 templates × 7 languages.
- **Risks:**
  - feeling surveilled (only revealed items; easy opt-out);
  - a template mismatch (curated set, QA in all seven languages).
- **Success metrics:** done rate; reveal rate; partner reactions and threads after a
  reveal.
- **Why Pareto-efficient:** moderate effort; the highest differentiation (90); it
  reuses content that already exists.

### 19.6 Winner 5: Günün karesi (today's frame)

The fifth and weakest winner, and **the first to cut** if v1.0.9 runs long.

- **User problem:** shared history does not grow from daily life. One partner
  back-filled 17 of 18 memories.
- **Why now:** the photo pipeline (EXIF strip, signed URLs, memory media) exists.
  Memories are Atcha's most conversation-dense object (55 messages).
- **Evidence:**
  - [U] H created 0 memories.
  - [P] Paired's Timeline is photo-first with prompt cards [P: IMG_9208].
- **How Atcha does it better:** sealed like answers. Both photos appear side by side
  only when both have posted. It files itself into Hikâyemiz. Never required, never a
  social feed.
- **Core flow:**
  1. A gentle prompt on Today ("Şu an önünde ne var?").
  2. Snap or choose a photo.
  3. It is sealed until the partner posts.
  4. Paired reveal.
  5. An auto-memory (category "moment") with its thread.
- **MVP scope:**
  - about 60 prompts in seven languages;
  - reuse memory media storage;
  - a sealed-pair reveal component (reuse `RevealPair` patterns);
  - an auto memory entry;
  - counts against the free photo limit;
  - art in both themes for the prompt card.
- **Do not build yet:**
  - filters;
  - video;
  - dual camera;
  - streaks;
  - public sharing.
- **Expected impact:** two-sided history; daily presence.
- **Effort:** M.
- **Risks:** photo privacy (couple-only, existing pipeline); storage cost; feature
  creep toward BeReal.
- **Success metrics:** days a week where both posted; memories created by each partner.
- **Why it is on the frontier:** medium effort but high frequency, and it fixes leak L7
  directly. It is the lowest-confidence evidence of the five.

---

## 20. Opportunity / Pareto Frontier

```
VALUE (user + relationship)
 high │  ★Bu akşam konuşalım        ★Şu an buradayız
      │  ★Notif rhythm  ★Today rebuild   ★Konuş upgrade
      │  ★Günün hâli          ★Küçük jest
      │  ◆Rhythm visible   ◆Biz+Geçmiş merge     ○Günün karesi
      │  ◆Family tints  ◆Keşfet prune            ○iOS push (external)
 mid  │  ◆Add-widget row  ◆Verify 1.0.8 / daily_ready
      │                                          ✕Expert programs
      │  ·Dead-code/docs cleanup                 ✕AI narrative  ✕Voice
 low  │                                          ✕General chat
      └──────────────────────────────────────────────────────────── COST
         low                                                   high
```

**Quick wins** (high value, low cost):

- Bu akşam konuşalım;
- notification rhythm (server rules);
- Günün hâli;
- rhythm made visible;
- the "Add widget" settings row;
- family tints;
- verifying the 1.0.8 install and the `daily_ready` stop.

**Core investments** (high value, medium cost):

- the Today rebuild;
- the Konuş upgrade;
- Şu an buradayız;
- Küçük jest;
- the Biz + Geçmiş merge;
- iOS push (external dependency; high value, blocked on the Apple account).

**Expensive or questionable:**

- expert-reviewed programs;
- AI narrative;
- voice answers.

**Low value:** general chat; dead-code cleanup (hygiene; do it, but it does not move
users).

**The Pareto-efficient frontier**, where no other item gives more value for less cost:

1. Bu akşam konuşalım;
2. notification rhythm;
3. Günün hâli;
4. the Today rebuild;
5. the Konuş upgrade;
6. Şu an buradayız.

**v1.0.9 is built from the frontier first.** Küçük jest, the Biz merge and Günün karesi
follow in that order.

---

## 21. Atcha v1.0.9 Design Direction

**One-line character:** *candle-lit, two faces, one thing to talk about.* Still the wine
bar, now with your partner sitting across the table.

### 21.1 Borrow from Paired

| Pattern | Class | How Atcha adapts it |
|---|---|---|
| Faces with completion checks on shared items | **COPY THE PRINCIPLE** | Atcha `Avatar` / `PairedAvatars` (you ivory, partner rose ring); a check badge after answering; a breathing dashed ring while waiting |
| Last-message preview and your-turn inbox | **COPY THE PRINCIPLE** | Konuş rows and filters (Sıra sende / Okunmamış / Kaydedilen) |
| Colour as information | **ADAPT THE PATTERN** | Use the existing `colors.family(…)` worlds as *paper tints* (ivory, blush, champagne, sage, lilac-wine) per family, inside both themes. No pastel-on-navy. |
| Daily rail with checks | **ADAPT** (already similar) | Done items collapse into slim checked rows; the focal card is the next item |
| Browse by need | **ADAPT** | "Ne konuşalım?" needs in Keşfet, mapped to existing tags |
| Memory prompt card | **ADAPT** | Prompt drawn from their own answers or dates |
| Attribution ("Set by Hilal") | **COPY** | "Hilal ekledi" on dates, memories and tonight items |
| "Add widget" settings entry | **COPY** | Settings → Görünüm |
| Big title on every tab root | **COPY THE PRINCIPLE** | `AtchaPageTitle` on Keşfet (missing today) |

### 21.2 Explicitly reject

- streak flames and loss framing;
- crowns on content;
- trial-only features;
- upsell modals;
- per-partner win counts;
- novelty stats (heartbeats);
- stock photography;
- truncated titles;
- a general chat;
- social-follow rows;
- the five-tab Paired IA.

### 21.3 What stays uniquely Atcha

- Wine world, ivory paper as the single focal material, grain and glow.
- Fraunces for the day count and moments.
- Glass-object art, given meaning: **one object family per game family and per need**,
  and objects that depict the *thing* (a cup, a road, a key) rather than generic gems.
  Per the standing rule, all new art is made with Gemini in both themes.
- The sealed reveal ceremony, relational results and reaction prompts.
- Calm, guilt-free copy.
- Two themes.

### 21.4 More minimal / warmer / more premium / more playful / less gamified

| Direction | Concretely |
|---|---|
| **More minimal** | Today: one focal plus collapsed rows; Keşfet: about half the sections; tabs 5 → 4; pushes ≈ half |
| **Warmer** | Faces and couple photos in hero positions (Biz hero, Today header, Konuş rows); partner-addressed copy ("Hilal seni bekliyor" → "Hilal cevapladı, sıra sende") |
| **More premium** | Fewer, larger paper cards with real shadows; family-tinted paper; no glass-on-glass stacking; consistent 28 pt paper radius; tighter vertical rhythm (no 76 pt holes) |
| **More playful** | Live presence glow, Küçük jest reveal, one small celebration on a live reveal (rare, short) |
| **Less gamified** | No new counters; rhythm stays "days together this week" with grace; no "won" stats; results keep "what we learned" first |

### 21.5 Partner presence and shared state

- **Faces everywhere something is shared**, in one consistent grammar:
  - left = you (ivory fill), right = partner (rose ring);
  - check badge = answered;
  - dashed breathing ring = not yet;
  - glow = here now (Şu an buradayız).
- The same grammar applies to Today rows, Konuş rows, round headers, results, tonight
  items and the widget.
- **Shared state is shown, not told.** "Hilal cevapladı" stays as text for screen
  readers; visually the face carries it.

### 21.6 Cards

- **Paper = act on this now.** Exactly one per screen: the next undone thing.
- **Collapsed rows = done or waiting**, with faces, on glass.
- **Image cards** (date ideas, topics) keep the art bleeding off the edge.
- Every card has a **family tint**, so the type is recognisable before reading.
- Titles are never truncated: wrap to 2–3 lines, as today.

### 21.7 Whitespace and hierarchy

- Keep the 24 pt gutter and the 40 pt section gap.
- **Remove dead holes:**
  - Today `TodayGap` max ≈ 32 pt;
  - Biz has no fixed-height band; the story fills the scroll.
- Hierarchy per screen: tab title (title1) → focal paper (title2 question) → collapsed
  rows (headline) → links (subhead).
- One primary action per screen (unchanged rule).

### 21.8 Navigation

- **Bugün · Konuş · Keşfet · Biz.**
- Konuş carries the unread badge (rose dot, `CountBadge`).
- Settings stay behind the paired avatars.
- `/timeline` redirects into Biz.
- Update `docs/design-direction.md` (it says three tabs) and `docs/terminology.md`
  (Geçmiş becomes a section name, "Hikâyemiz", not a tab).

---

## 22. Screen-Specific Redesign Notes

| Screen (route / class) | KEEP | REMOVE | CHANGE | BORROW FROM PAIRED | ATCHA-SPECIFIC IMPROVEMENT | PRIORITY |
|---|---|---|---|---|---|---|
| **Bugün** `/today` `TodayScreen`, `DailyRoundCard`, `DailyQuestionInvitation` | Three items max, skip, waiting room, calm copy, 2× parity | 76 pt gaps; the Explore CTA as closure | Focal = next undone item; done items collapse with faces; question not last; header = faces plus Günün hâli; closure = "the day's difference" with Konuşmayı aç / Bu akşam konuşalım | Faces with checks, rail [P: IMG_9196] | Mount `PresenceLine` / `Avatar(waiting:)`; family tints; live glow | **P0** |
| **Konuş** `/discuss` `DiscussScreen` | Result as thread header, Saved | Type-only filters as primary | Rows: tint thumbnail, full title, last message, faces, unread; filters Sıra sende / Okunmamış / Kaydedilen / Tümü | Inbox row anatomy [P: IMG_9206] | First-line prompt per result; live updates | **P0** |
| **Thread / result** `/discussion/:id` `DiscussionScreen`, `discussion_result.dart` | Side-by-side answers, reply, edit, delete, reaction prompts | — | Highlight *one* difference at the top ("Burada ayrıldınız"); tappable openers; "Bu akşam konuşalım" action | Unread divider [P: IMG_9207] | Live reveal when both present | **P0** |
| **Answer / reveal** `/answer/:id` `AnswerScreen`, `RevealCeremony` | Ceremony, paper cards, "İyi haberi büyüt" chips | — | After reveal, primary = "Konuşmayı aç" | — | "Bu akşam konuşalım" secondary | P1 |
| **Round session** `/play/session/:id` `SessionScreen`, `GameScreen` | Drafts until Gönder, progress orbit | — | Partner face in header (exists as `PartnerPresence`); live progress when present | — | "Birlikte başla" entry | P1 |
| **Keşfet** `/explore` `PlayScreen` | Full titles, subtitles, no crowns, Ask, free note | Separate Quiz'ler / Oyunlar sections; standalone guides and journeys shelves (merge) | Title; "Sizin için"; "Ne konuşalım?" needs; one "Haftanın oyunu"; rest under "Tümü" | Areas, unanswered filter [P: IMG_9198, IMG_9200] | Personal continuation from their threads | **P1** |
| **Biz** `/us` `UsScreen`, `BizHero`, `biz_sections.dart` | Serif day count, Bu hafta biz, calendar, upcoming | The empty band | Absorb the Geçmiş gallery as "Hikâyemiz"; photos in the hero if set; attribution | Special-dates attribution [P: IMG_9210] | Konuştuklarımız entries; memory prompt from answers | **P1** |
| **Geçmiş** `/timeline` `MemoriesScreen` | Mosaic, day summaries, albums, on-this-day | The tab | Becomes a section of Biz; `/timeline` redirects; the day card shrinks to content height | Prompt card [P: IMG_9208] | Prompt addressed to the partner who has added none | **P1** |
| **Week** `/us/week` | Rhythm, Öğrendiklerimiz | — | Rhythm shows grace ("6 / 7, a calm week") | — | Link to tonight items | P2 |
| **Settings** `/settings` | Theme previews, consent, language | — | Add "Ana ekrana widget ekle" row; "Buradayken göster" switch; Günün hâli notification toggle | Add widget [P: IMG_9211] | — | P2 |
| **Notifications settings** `/settings/notifications` | Grouped prefs | — | Show the evening hour learned from use (editable) | — | — | P1 |
| **Duel / weekly game** `/duel`, `/weekly` | Relational topics, art | — | Single entry "Haftanın oyunu" | — | — | P2 |
| **Capsule / year** `/capsule`, `/year` | As shipped | — | Reachable from Biz upcoming; no new entries | — | — | P3 (too early to know) |
| **Paywall** `/premium` | Fair model, plus rows, free card | — | Mention "no ads, no locked history" in one honest line | — | — | P3 |
| **Onboarding / connected** `/onboarding`, `connected_moment.dart` | Solo first answer, "Bağlandınız" | — | After connecting: invite both to set Günün hâli and enable push | — | — | P2 |
| **Inbox** `/inbox` | — | — | Check overlap with Konuş "Sıra sende"; fold into Konuş if redundant | — | — | P2 |

---

## 23. Prioritized v1.0.9 Backlog

**Formula**, on 0–100 inputs:

```
Priority = 0.25·Impact + 0.15·UserValue + 0.20·RelationshipValue + 0.10·Differentiation
         + 0.15·EvidenceConfidence + 0.10·(100 − Effort) + 0.05·(100 − Risk)
```

Effort and risk are entered as burdens (higher = worse), so the formula inverts them.
Impact and relationship value carry 45 % between them, because the product fails on
loop and relationship, not on polish.

| # | Item | Bucket | Impact | User | Rel. | Diff. | Conf. | Effort | Risk | **Priority** |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | Bugün rebuild (focal next, faces, order, closure) | C1 | 85 | 80 | 75 | 55 | 80 | 35 | 25 | **76** |
| 2 | Notification rhythm (budget, collapse, morning and evening) | C2 / A | 85 | 75 | 70 | 40 | 85 | 35 | 25 | **74** |
| 3 | Bu akşam konuşalım | D3 | 65 | 70 | 85 | 70 | 70 | 20 | 15 | **74** |
| 4 | Konuş upgrade (rows, filters, first-line prompts) | C3 | 75 | 70 | 85 | 55 | 75 | 40 | 25 | **73** |
| 5 | Şu an buradayız | D2 | 70 | 75 | 85 | 80 | 70 | 50 | 45 | **72** |
| 6 | Günün hâli | D1 | 75 | 75 | 80 | 60 | 55 | 35 | 25 | **71** |
| 7 | iOS remote push (external) | A | 80 | 70 | 70 | 10 | 75 | 30 | 20 | **68** |
| 8 | Küçük jest | D4 | 55 | 70 | 85 | 90 | 55 | 40 | 30 | **68** |
| 9 | Biz + Geçmiş merge, four tabs | C4 / B | 65 | 65 | 65 | 60 | 65 | 55 | 40 | **62** |
| 10 | Birlikte ritim visible on Today, with grace | B | 60 | 60 | 50 | 55 | 65 | 20 | 20 | **61** |
| 11 | Günün karesi | D5 | 55 | 75 | 70 | 45 | 45 | 55 | 45 | **58** |
| 12 | Keşfet prune and personalise | C5 | 55 | 60 | 45 | 40 | 70 | 40 | 30 | **56** |
| 13 | Verify 1.0.8 install and the `daily_ready` stop | A | 50 | 40 | 40 | 0 | 90 | 5 | 5 | **54** |
| 14 | Family-tinted paper and semantic art per family | B | 50 | 55 | 30 | 50 | 70 | 30 | 20 | **53** |
| 15 | "Add widget" settings row | B | 35 | 45 | 20 | 10 | 80 | 5 | 5 | **46** |
| 16 | Dead presence code: mount (via #1) or delete; doc drift fixed | A | 20 | 5 | 5 | 0 | 95 | 10 | 10 | **35** (hygiene, but MUST before release) |

**Build order** (respecting dependencies):

```
#13 → #2 → #1 (+#16, +#10, +#14 on Today) → #4 → #3 → #6 → #5 → #9 → #12 → #8 → #11
```

#7 runs in parallel whenever the Apple account exists.

---

## 24. Do Not Build in v1.0.9

- **No couple streak or loss-framed counters.** Improve *Birlikte ritim* instead.
- **No general couple chat.** Threads stay *about something*.
- **No new game formats, duel topics, weekly lists or packs.** The content volume is
  sufficient. Fix the loop first; the no-repeat engine keeps content fresh.
- **No expert marketplace, tips videos, workbooks or gift cards.**
- **No AI analysis or narrative, and no BERT.** It is shelved; it needs a separate
  consent and product decision.
- **No voice or video answers.**
- **No new seasonal surfaces.** The year page and capsule stay as shipped; judge them
  after a season.
- **No new languages.**
- **No paywall or price changes.**
- **No deletion of server features for low use.** Hide entry points instead; two users
  are not a population.
- **Not in v1.0.9:**
  - screen lock (v1.1);
  - mood history or charts (v1.1+, if ever);
  - "then versus now" re-ask (v1.1).

---

## 25. Expected Scores After v1.0.9

**Projected, not observed.** These assume every P0/P1 item ships well and the
notification fixes reach both phones, including iOS remote push.

| Score | Paired (unchanged) | Atcha today | **Atcha v1.0.9 (projected)** | Main drivers |
|---|---:|---:|---:|---|
| UI/UX | 74 | 67 | **≈ 74** | presence 55 → 75; conversation 68 → 75; habit 60 → 72; IA 64 → 72; coherence 52 → 66; density 60 → 70; colour 62 → 70 |
| Design principles | 73 | 73 | ≈ 76 | contrast, emphasis, discoverability, whitespace |
| Product | 72 | 66 | **≈ 73** | retention 58 → 70; partner interaction 62 → 74; relationship value 70 → 75; coherence 50 → 64 |
| **Overall** | **73** | **66** | **≈ 73** | Parity, not a lead |

**Where Atcha v1.0.9 would still trail Paired:**

| Gap | Why it remains |
|---|---|
| Content breadth and expert framing (Paired ≈ 80 versus Atcha ≈ 72) | Atcha will not build expert content in v1.0.9, by design |
| Strength of the retention mechanic | A no-loss rhythm is gentler than a streak. Atcha accepts some retention cost for its principles. Watch it. |
| Figure-ground contrast | A single-hue wine world limits contrast even with family tints |
| iOS platform reach | Push and widget are blocked until the Apple account exists |
| Human imagery | Glass objects will never be as immediately human as illustrated people; faces and photos must carry it |

**Where Atcha would lead:**

- privacy and fairness (+25);
- cultural fit (+20);
- accessibility (+20);
- brand distinctiveness (+12);
- conversation tooling and live presence (new);
- answers-in-history.

**Longer-term Atcha** (v1.1+), only if v1.0.9's loop metrics move:

- the paid Apple account (iOS push and widget);
- screen lock;
- "then versus now" re-asks;
- a carefully sourced need-based guided series (with real reviewers only; never invent
  one);
- per-need personalisation from thread topics.

The realistic long-term target is **≈ 78–80 overall**, with a lead built on
conversation depth and trust, not on content volume.

---

## 26. Risks / Unknowns

| Risk / unknown | Effect | Mitigation |
|---|---|---|
| N = 1 couple, one partner is the developer | Overfitting to the builder's habits | Treat the usage findings as leak-finding; re-measure after v1.0.9 with the same queries (§27); recruit 5–10 beta couples before v1.1 decisions |
| The 1.0.8 install on both phones is unverified | Weekly game, capsule and year judged "unused" unfairly | Verify the build on both devices (#13) before any pruning |
| `daily_ready` stopped: intentional or a bug? | Changing it blindly could double the reminders | Read `20261009000300_notification_policy.sql` and the dispatch logs first |
| iOS remote push is blocked externally | The loop stays asymmetric for iPhone users | Ship the server rhythm anyway; the local evening reminder at the learned hour as a stopgap |
| Moving the question earlier lowers daily completion counts | Fewer "all three done" days | Accept it: the metric is two-sided conversation, not completion |
| Realtime presence cost, battery, perceived surveillance | Users disable it or worry | Foreground-only, no last-seen, an opt-out switch |
| Günün hâli turns into emotional homework | Avoidance | Optional, no reminders, supportive replies, gone at midnight |
| The tab merge confuses existing users | Short-term friction | Redirect old routes; a one-time hint "Geçmiş artık Biz'de" |
| Asset rule: every new feature needs production art in both themes | Schedule risk | Batch Gemini art for D1–D5 early (state objects, evening card, jest card, frame prompt) |
| Paired evidence covers 17 screens only | Paired could have strengths not credited (onboarding, push, reveal) | Marked INSUFFICIENT; re-audit if more screens are captured |
| The couple keeps using Paired in parallel | Atcha may lose the evening slot regardless | Track whether Atcha's question and threads displace Paired's daily activity (ask the couple; observe the Paired streak) |

---

## 27. Definition of Done for v1.0.9

### 27.1 Release scope

**A. MUST FIX**

1. Verify the 1.0.8 install on both phones. Explain the `daily_ready` stop (#13).
2. Notification budget and per-round collapse; restore the morning signal; evening
   reminder at the learned hour (#2).
3. iOS remote push: done if the Apple account exists; otherwise documented as blocked
   with the local fallback (#7).
4. Presence code either mounted (through the Bugün rebuild) or deleted. No unreachable
   UI remains (#16).
5. `docs/design-direction.md` and `docs/terminology.md` match the four-tab IA (#16).

**B. HIGH-ROI DESIGN IMPROVEMENTS**

- Family-tinted paper and semantic art per family (#14).
- Birlikte ritim on Today with grace (#10).
- The "Add widget" row (#15).
- Four tabs (#9).

**C. FIVE EXISTING FEATURE IMPROVEMENTS**

1. Bugün rebuild.
2. Notification rhythm.
3. Konuş upgrade.
4. Biz + Geçmiş.
5. Keşfet prune.

**D. FIVE NEW FEATURES**

1. Günün hâli.
2. Şu an buradayız.
3. Bu akşam konuşalım.
4. Küçük jest.
5. Günün karesi (the first to cut).

**E. DO NOT BUILD:** §24.

### 27.2 Quality gates (each item)

- [ ] Works in **both themes** with **production art made for this feature**
      (Gemini, sources in `art_sources/`, WebP in `assets/art/`). No placeholder art.
- [ ] Strings in **all seven languages**, terminology-consistent; 2× text and
      small-phone parity tests.
- [ ] Goldens updated and inspected by eye; `flutter analyze` clean; full suite green;
      Deno and PGlite chain green for server changes.
- [ ] Migrations: PGlite, then a rolled-back production dry run, then apply (the
      existing process).
- [ ] Analytics: new events added to the closed list with **no content and no mood
      values** in props.
- [ ] Privacy: new tables under couple RLS, with security tests in `backend_test/`.
- [ ] Reduced motion: every new animation has a static end state.
- [ ] No new push kind without fitting inside the per-day budget.

### 27.3 Outcome checks

Run 14 days after both phones have v1.0.9, with the same read-only queries as §5. They
are targets for this couple, not population claims.

| Metric | Phase-2 baseline | Target |
|---|---:|---:|
| Days both answered the day's question | 3 / 10 | **≥ 6 / 10** |
| Completed items with a two-sided thread | 60 % | **≥ 70 %** |
| Messages per thread with messages | 3.8 | **≥ 5** |
| Median reply latency between partners | 198 min | **< 60 min** |
| Non-message pushes per user per day | ≈ 5 | **≤ 4** |
| Opens per push sent | ≈ 12 % | **≥ 25 %** |
| First answers by the less-initiating partner | 25 % | **≥ 40 %** |
| Days both partners active | 8 / 10 | **≥ 9 / 10** |
| Memories or story entries created by *each* partner in 14 days | S 1, H 0 | **≥ 2 each** |
| Günün hâli set by both | — | **≥ 5 / 7 days** |
| Bu akşam konuşalım items marked "Konuştuk" | — | **≥ 50 %** |

### 27.4 Done means

All A items are closed. Every B, C and D item ships, or is explicitly cut with a reason
(Günün karesi first). §27.2 passes for each, and §27.3 is scheduled.

This file is updated with the post-release measurements and the decisions they drive.
