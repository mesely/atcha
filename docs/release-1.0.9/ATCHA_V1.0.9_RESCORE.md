# Atcha 1.0.9: what shipped, the rescore, and what moves to 1.1

Date: 25 Oct 2026. Branch `claude/atcha-1.0.8`, build 1.0.9 (33).
Method: the same rubric, weights and renormalisation as
`ATCHA_V1.0.9_COMPETITIVE_AUDIT.md` §8–§10. Paired is unchanged (17 screenshots,
same scores). Atcha is scored on the **implemented** app: widget renders, goldens,
tests and the production schema. It was **not** measured in the field: no device
run against the couple's data, no 14-day outcome checks (§27.3 of the audit is
still to be run). Scores are judgement, rounded, and 2–3 points is noise.

## 1. What shipped

**Core loop (Bugün).**
- One focal paper: the next undone thing, with both partners' faces and a check
  each; finished items collapse; the question is no longer last.
- Partner state is a first-class object: left face = you, right = partner,
  check = answered, dashed ring = not yet, glow = here now.
- **Günün hâli**: five one-tap states, an optional need, one-tap replies
  (Buradayım / Bu akşam / ♥). Ambient, optional, gone at midnight, no reminders.
- **Şu an buradayız**: Realtime Presence only (one channel per couple, foreground
  only, nothing stored, no last-seen). Coarse: "Hilal şu an burada", and which
  shared thing is open. A device switch ("Buradayken göster") turns it off both
  ways. **Birlikte açın**: when you are both on the same sealed item one tap
  reveals it on both phones; the broadcast carries no content.
- **Optional note on an answer** (Kaç Kalp, Quiz, O mu Bu mu, Green/Red Flag,
  every choice-based round, and the daily question). The note is a column of
  `answers`, so it stays behind the existing reveal rule: not in RLS reads, not in
  any JSON builder, not in a push body, until both have answered. After the
  reveal it sits under each person's answer and seeds the thread.
- **Bu akşam konuşalım**: on a revealed thread, one tap carries it to tonight
  (max three open; only revealed things; never carries an answer). It shows on
  Bugün and pinned in Konuş; "Konuştuk" closes it. An iOS local reminder fires at
  the couple's usual hour while one is open.

**Konuş.** Rows carry context: tinted thumbnail, full title, the last line said
("Sen: …"), both faces, an unread dot. Pins above the history: **Bu akşam** and
**Sıra sende**. Filters include Okunmamış. Threads announce presence and show
"X şu an burada".

**Keşfet.** A title and a lead line; "Kısa bir şey" first (quick quizzes and
rounds), then topics, then a band of its own, **Birlikte vaktiniz varsa** (weekly
game, journeys, date ideas, capsule, year, saved), then Ask. Layer 3 stays out of
the core loop and Bugün offers one deep entry only once the day is done: the
anniversary week → time capsule, 20 Dec–15 Jan → Bizim yılımız, a weekend or
evening → Keşfet's deep band.

**Biz.** The empty first-screen band is gone; Biz flows and shows the together
strip (faces, here-now). Geçmiş is **not** merged into Biz: it stays its own tab.

**Notifications as a scarce channel (server).**
- Quiet kinds (`game_started` and similar) are inbox-only; nothing is pushed to
  someone who is in the app right now; turns and results from one sitting are
  bundled; medium/low pushes cap at 3 a day; Günün hâli is at most one quiet push a
  day; the ritual reminder follows the hour the person actually answers.
- New skip reasons are recorded (`skipped_quiet`, `_present`, `_bundled`,
  `_budget`), so the effect is measurable.

**iOS without a paid Apple account.** Not a dependency. iOS gets: Realtime
presence, refresh-on-open, the inbox, an app-icon badge for what waits for you,
local reminders (ritual hour, tonight). Android keeps remote push.

## 2. Custom art

New for 1.0.9, generated with Gemini in the owner's browser, in both themes,
keyed and registered through the existing pipeline (`tool/v108/art/build_art.py`,
sources in `art_sources/v109/`):

| Asset | Where |
|---|---|
| `tonight` (frosted moon beside a candle) | Bugün tonight card, Konuş "Bu akşam" |
| `time_together` (frosted hourglass and an old key) | Keşfet "Birlikte vaktiniz varsa" |

Mood states are painted spheres (code, both themes, no asset). Everything else
reuses the existing glass-object library. Remaining generic spots (some
Material-style icons on small list rows) are standard functional icons by
design; the prominent decorative slots now use Atcha's own art.

## 3. Data

One additive migration, `20261025005700_v109_core.sql`, applied to production on
25 Oct 2026 (after PGlite, and a read-only check that every existing outbox kind,
delivery status and analytics event name fits the new constraints):
`answers.note`; `daily_moods`, `talk_topics` (couple RLS, writes only through
RPCs); `set_answer_note`, `set_daily_mood`, `reply_daily_mood`, `mark_talk_topic`,
`finish_talk_topic`, `konus_pins`; wrappers over `get_today_all`, `discussion_row`,
`discussion_history`, `claim_notifications`; push budget functions;
`notification_prefs.reminder_auto`. `submit_answer` keeps its old signature in
effect (`p_note` defaults to null), so 1.0.8 phones keep working. `push-dispatch`
was redeployed. No existing row was changed.

## 4. Rescore

### UI/UX (22 criteria, weights as in §8, rows 10 and 21 left out)

| Criterion | W | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|---:|
| Partner presence and shared state | 8 | 82 | 55 | **74** |
| Creating and sustaining conversation | 8 | 80 | 68 | **76** |
| Daily return reason and habit UX | 8 | 80 | 60 | **66** |
| Mutuality and reciprocity | 6 | 74 | 74 | **76** |
| IA and navigation clarity | 6 | 76 | 64 | **67** |
| Visual hierarchy and scannability | 6 | 74 | 68 | **76** |
| Emotional warmth | 5 | 72 | 68 | **74** |
| Feature coherence vs overload | 5 | 68 | 52 | **62** |
| Imagery and illustration | 5 | 80 | 64 | **67** |
| Progression and reward feedback | 4 | 72 | 68 | **72** |
| Cognitive load, progressive disclosure | 4 | 68 | 72 | **74** |
| Information scent | 4 | 64 | 62 | **68** |
| Brand distinctiveness | 4 | 68 | 80 | 80 |
| Private, personal feel | 3 | 66 | 74 | 74 |
| Colour system, contrast | 3 | 76 | 62 | 62 |
| Typography and rhythm | 3 | 74 | 80 | 80 |
| Polish and consistency | 3 | 77 | 75 | **76** |
| Fitts, one-handed use | 3 | 74 | 76 | 76 |
| Screen economy and density | 3 | 66 | 60 | **66** |
| Accessibility | 2 | 62 | 82 | 82 |
| **Weighted** | | **74** | **67** | **72** |

### Design principles (average of the 20 in §9)

| | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|
| Average | 73 | 73 | **75** |

Movers: hierarchy 72→78 (a real focal), balance 66→72, emphasis 70→76,
discoverability 58→66, emotional design 70→74, whitespace 66→70. Contrast barely
moved (64→66): family-tinted paper was not built.

### Product (weights as in §10)

| Dimension | W | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|---:|
| Relationship value | 16 | 74 | 70 | **76** |
| Retention / daily loop | 14 | 80 | 58 | **64** |
| Partner interaction and presence | 12 | 78 | 62 | **78** |
| Content quality and depth | 12 | 80 | 70 | 70 |
| Feature coherence | 9 | 68 | 50 | **60** |
| Long-term usefulness | 9 | 66 | 72 | 72 |
| Emotional resonance | 8 | 74 | 68 | **74** |
| Personalisation, cultural fit | 7 | 60 | 80 | 80 |
| Differentiation | 6 | 60 | 66 | **72** |
| Trust, privacy, fairness | 4 | 55 | 80 | 80 |
| Polish and reliability | 3 | 80 | 70 | 70 |
| **Weighted** | | **72** | **66** | **72** |

### Overall (45 % UI/UX + 55 % product)

| | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|
| UI/UX | 74 | 67 | **72** |
| Design principles | 73 | 73 | **75** |
| Product | 72 | 66 | **72** |
| **Overall** | **73** | **66** | **72** |

**Honest reading.** Atcha is no longer clearly behind: product is level, design
principles lead, UI/UX trails by about two points, overall by one. The audit
projected 74 / 73 / 73. This lands slightly under because three projected
contributors were set aside by decision (Geçmiş merge, family-tinted paper,
iOS remote push) and one is unproven (the retention mechanism).

**Where Atcha wins:** privacy and fairness (+25), cultural fit and seven
languages (+20), accessibility (+20), brand (+12), sealed reveal with a sealed
note (Paired has no equivalent), context-carrying conversation (a thread knows
what each of you answered, what you noted and what you saved for tonight),
presence that is deliberately coarse and opt-out, long-term history.

**Where Paired wins:** retention strength (a streak is a stronger hook than a
no-loss rhythm, by design), content breadth and expert framing, figure-ground
colour contrast, human imagery (faces and photos carry warmth better than glass
objects), and iOS reach (remote push and widget, which Atcha will not have).

## 5. Verification

- `flutter analyze`: no issues.
- Full suite: 1,244 passed; the only failures are the two `v108_test` year-share
  cases, which **fail on the pre-1.0.9 commit too** (pre-existing, not touched).
- Intentional golden changes (design improved, representative renders inspected):
  Bugün (22), answer (15), Keşfet (8 incl. the new hourglass art), Biz (11),
  Settings (1).
- Stale assertions updated for the intentional layout: `v107_lock_test` (removed
  round card), Biz compact-phone ("Yaklaşan" may now peek), Bugün menu and parity
  tests.
- New tests: `test/features/together/together_test.dart` (state, tonight topics,
  presence stack, mood strip, note sheet, "Konuştuk").
- Server: PGlite v105/v108/v109 (note sealing in RLS and payloads, mood RLS, tonight
  only for revealed items, push budget); Deno 99.
- Not done: no device or simulator run against production, no Android/iOS
  builds or installs this round, no 14-day outcome measurement.

## 6. Deferred to 1.1

1. **Küçük jest**: a small act or thoughtful suggestion derived from the
   partner's own answers. Deferred for interpretation and personalisation
   complexity.
2. **Relationship intelligence and memory continuity**: past answer → later
   insight → relevant suggestion → action → new shared memory. Possibly the main
   long-term differentiator; needs its own consent and product decision.
3. Family-tinted paper and semantic art per game family (the contrast gap).
4. Outcome measurement: re-run the audit's read-only queries 14 days after both
   phones have 1.0.9; recruit 5–10 beta couples before any pruning.
5. "Then versus now" re-asks; screen lock.
6. Surface cross-navigation between Geçmiş, Biz and Konuş (links, not a merge).
7. Verify the 1.0.8/1.0.9 install and push-token refresh on both phones.

Not planned: Günün karesi (rejected), paid-Apple push, streaks or loss framing.

## 7. Known issues

- Pre-existing: `v108_test` "year: cards, a share that carries only figures".
- The Gemini share dialog was opened by mistake during asset download; no link
  was kept or sent, and the dialog was closed (an unused link may exist in the
  owner's Gemini account; it can be deleted under Shared links).

---

# Polish pass (25 Oct 2026, after e864cb5)

One goal: close the UI/UX gap to Paired (74 vs 72). Same rubric and weights as
above; Paired unchanged. Evidence is widget renders and goldens (no simulator
or device was available in this session: no booted iOS device, no local
backend), so the screens judged are the rendered ones, not a phone in hand.

## Why Paired still felt more finished (concrete causes, and what was done)

| Cause (Paired [P: IMG]) | Atcha before | Done |
|---|---|---|
| Tab titles are big and heavy (≈30 pt bold) [9196, 9198, 9206] | 22 pt semibold, the eye had no first landing point | New `pageTitle` style (30/36 w700) on Bugün, Keşfet, Konuş, Geçmiş, Biz and page titles |
| Cards have figure-ground (pastel on navy) [9196] | glass fill 3–6 % of ink on wine: cards and chips nearly merge with the ground | Card fill ≈ +50 %, chip fill +60 %, Bugün rows tinted with a stronger edge, Keşfet deep band lifted |
| One clear focal item per screen | Bugün's top third was four thin lines (date, greeting, faces, mood) | Big greeting; the mood row became one glass pill with larger orbs and a pop on choose; focal paper unchanged |
| Faces on every row + a strong unread state [9206] | Konuş rows differed only by a 1 px edge | Unread / "your turn" rows are rose-lit, with a heavier title |
| Human imagery [9196, 9206] | abstract glass pebbles only | New Gemini art: two frosted-glass figures sitting close with a candle (Bugün's closure, Konuş header and empty state); both themes |
| A reason to return (streak) [9196, 9210] | Birlikte ritim only on Biz | Rhythm shows on Bugün (a quiet footer once the day is under way; inside the closure card when it is done) with a "tomorrow" line. No streak, nothing lost, never counts misses |
| Reveal is just a content swap | Both answers appeared at once in 220 ms | A 1 s staged reveal: you, then your partner a beat later, then notes and reactions; two haptics; reduced motion jumps to the end state |
| Notes sit apart from the answer | Both notes under both cards | Each note sits under the voice it belongs to |

Not copied on purpose: streak flames and loss framing, crowns, stock-style
illustration, truncated titles, pastel-on-navy.

## Before / after on comparable screens

| Screen | Paired still does better | Atcha now does better | Gap real? |
|---|---|---|---|
| Home / Bugün [9196] | Colour-coded cards read pre-attentively; a real streak | Focal paper, both faces with checks, optional mood, sealed-answer anticipation, a closure with a conversation and a gentle week | Colour: real. Retention hook: real by design |
| Discuss / Konuş [9206, 9207] | Photos in the row avatars and chat bubbles in two strong colours | Each row carries what started it, the last line said, both states and tonight's pin; context is the point | Partly subjective; bubbles not changed |
| Explore / Keşfet [9198] | Area art is human and instantly legible | Full titles, quick vs deep split, curated bands, no crowns, no truncation | Imagery gap is real |
| Us / Biz [9210] | Per-partner stat columns | Day count in a serif, week card, calendar, no commercial rows | Subjective |
| Reveal (not in Paired's 17 screens) | n/a | Staged, sealed notes, "same / different" read | n/a |

## Rescore

UI/UX rows that moved: presence 74→76, conversation 76→78, habit 66→72,
mutuality 76→77, IA 67→68, hierarchy 76→80, warmth 74→79, coherence 62→64,
imagery 67→72, progression 72→76, cognitive load 74, info scent 68→69, colour
62→68, typography 80→82, polish 76→79, density 66→67.

| | Paired | Atcha 1.0.8 | Atcha 1.0.9 | **Atcha after polish** |
|---|---:|---:|---:|---:|
| UI/UX | 74 | 67 | 72 | **75** (74.5) |
| Design principles | 73 | 73 | 75 | **76** |
| Product | 72 | 66 | 72 | **73** |
| **Overall** | **73** | 66 | 72 | **74** |

**The 76 target was not reached: UI/UX is 74.5, written as 75.** The product now
leads Paired narrowly overall and in principles; on UI/UX it is level to
ahead by under a point, which is inside judgement noise. What stops it:

1. Colour and contrast (68 vs 76): still one wine hue; family-tinted paper is
   not built. Pastel-on-navy figure-ground will not be copied.
2. Imagery (72 vs 80): three new glass-art pieces helped (warmth, closure), but the
   game and topic art is still glass objects, and real human imagery can only come from
   the couple's own photos (the faces show them; renders here use initials).
3. Habit (72 vs 80): a gentle rhythm is a weaker hook than a streak, by choice.
4. Feature coherence and IA (64 / 68): Geçmiş stays separate by decision.

Where Atcha wins: privacy and fairness, accessibility, brand, cultural fit,
sealed reveal and notes, context-carrying conversations. Where Paired wins:
retention strength, figure-ground colour, human imagery, content breadth, iOS
push.

## Verification

`flutter analyze` clean; full suite 1,256 passed (including the two `v108`
year-share cases, which passed this time: they were failing before 1.0.9 and are
likely date-dependent, not fixed by this work). Goldens updated deliberately for
the type scale, surface and chip contrast, the closure card and the reveal.
New tests: closure card (rhythm, tomorrow line), the rhythm footer's timing
(after first paint, never at start), mood, notes, tonight, presence.

## Left for 1.1 (from this pass)

- Family-tinted paper (the contrast gap) and semantic art per game family.
- Chat bubbles in two strong colours and an "Okunmamış" divider in the thread.
- A real device pass (both phones) and the 14-day outcome checks.

---

# Art pass (25 Oct 2026): "Vermeer light"

Requested directly: the five mood pearls looked too simple, the bottom bar was
plain next to Paired's, and the glass should follow the theme's tone, with
art-historical colour and a painter's treatment of light, free hand.

## The direction, in four rules

1. **One light source.** A window at the upper left, everywhere: a soft slanted
   shaft in the background; every card, the capsule and the frames carry an edge
   that is bright where the window light reaches it and dull where it does not
   (`LitEdgePainter`); the far lower corner leans cool (ultramarine), not grey.
2. **Pigments, not hues** (`AtchaPigments`): lead-tin yellow, madder, vermilion,
   verdigris, natural ultramarine, raw umber, lead white, ivory black, gold leaf.
   Highlights lean warm, shadows lean cool.
3. **Gilded frames only where something is ceremonial:** the nav capsule, the
   closure card of the day, a chosen mood.
4. **Fraunces (serif) for words that are meant to be felt** (a state's name, the
   day's closure, the deep-time band); Inter for everything that is read.

## What changed

- **Günün hâli is one pearl on a wire** (was five coloured spheres). It rests
  unpainted in the middle; slide it and it takes each state's pigment, let go and
  that is your day; or touch the wire. It is painted Vermeer's way: the window
  reflected in it (four panes and mullions, two when small), a warm bounce from the
  table, a cool turning edge, a cast shadow, and a ring of gold leaf once chosen.
  The names are in serif. Screen readers get five plain buttons.
- **The navigation bar is a floating glass capsule:** blurred glass in the theme's
  own tone, a window sheen across the top, a hairline of gold leaf, and a small
  lamp behind the chosen tab (warm pearl of light, gold edge) that glides between
  tabs; the news dot is gold.
- **Surfaces:** cards and glass carry the lit edge; the background gets the
  window's shaft and cool shadow; the day's closure sits in a gilded frame.
- Tests: pearl drag, nav primitives, plus study sheets for the pearls and the
  nav in both worlds.

## A new criterion: Artistry (reported separately, on purpose)

The original rubric has no place for "is this made like a work of art", which
is what this pass is about. It is added here as a sixth category and reported
**next to**, not folded into, the original scores, because it was added at the
owner's request and favours Atcha's strategy by construction. Same scale (0–100),
weights set before scoring.

| Sub-criterion | W | Paired | Atcha | Evidence |
|---|---:|---:|---:|---|
| Light: one source, warm lights, cool shadows | 20 | 62 | 90 | Paired is flat pastel with no light model [P: 9196, 9198]; Atcha has the window shaft, lit edges, pearls |
| Material: glass, pearl, paper, gold rendered | 20 | 60 | 88 | Paired flat vector (and stock photos [P: 9197]); Atcha glass, pearl and gilt, drawn and generated |
| Palette and pigment harmony | 15 | 72 | 86 | Paired's purple-peach is coherent; Atcha's is art-historical, but still one wine world |
| Composition: focal point, rhythm | 15 | 74 | 82 | Both strong; Atcha has one paper focal per screen |
| Craft and finish: edges, texture, consistency | 15 | 76 | 86 | Grain, lit edges, frames, motion states |
| Human figuration and narrative | 15 | 82 | 70 | Paired's illustrated people beat two faceless glass figures and abstract objects |
| **Artistry** | | **70** | **84** | |

Atcha is nowhere near 100 on it: the honest ceiling right now is figuration
(no painted people, no real paintings) and a single hue world.

## Rescore after the art pass

UI/UX rows moved: warmth 79→80, imagery 72→75, colour and contrast 68→70,
typography 82→83, polish 79→82; the rest unchanged.

| | Paired | Atcha before art | **Atcha after art** |
|---|---:|---:|---:|
| UI/UX | 74 | 74.5 | **75** |
| Design principles | 73 | 76 | **77** |
| Product | 72 | 73 | 73 |
| **Overall (original method)** | **73** | 74 | **74** |
| Artistry (new, separate) | 70 | n/a | **84** |
| Overall with Artistry at 10 % (40 / 50 / 10) | 72.8 | n/a | **75.0** |

The 76 UI/UX target still stands unmet; this pass moved it by half a point. The
"with Artistry" line is shown for transparency only and is not the headline.

---

# Art pass 2 (25 Oct 2026): motion, serif, mother-of-pearl

**Reading done first.** Two sources could be read this session (web search and
fetch were unavailable, so the pages were read in the in-app browser): Apple's
Materials guidance and Flutter's fragment-shader documentation. What was taken
from them: glass belongs to the functional layer (navigation, controls), not to
content, and an interactive control may take a glass look while it is being
touched; custom fragment shaders work with `Paint.shader` on both engines, but
shader `ImageFilter`s only on Impeller, so none was used (older Android would
throw). Everything below is plain painting and animation.

## What changed

- **The mood pearl is smaller** (36 pt on a 54 pt strip, was 54 on a 84 pt
  strip) and has mother-of-pearl: a thin film that shifts rose, gold, sea green
  and lilac across it, strongest while it is still unpainted.
- **Light on the wall:** the background now throws the four panes of the
  window, with the mullion shadows between them, slanted across the upper left;
  the same window the pearls reflect.
- **The nav lamp moves like a drop of liquid glass:** the leading edge races
  ahead, the trailing edge follows, it stretches in flight and settles; and you
  can slide a finger along the bar, the lamp follows (it lifts a little, ticks at
  each tab) and the tab under it is chosen on release. Reduced motion just moves.
- **The reveal opens with a bloom of candle light** behind the two circles.
- **Serif where words are meant to be felt:** the greeting, and the day's
  question (on the focus card and on the answer page).
- **A second line of gold** inside the day's focus card, like a bookplate.
- **Speed:** the blur under the bar is cheaper (σ 20, was 26); the lamp repaints
  inside its own boundary; the pearl repaints alone; open conversations and Today
  no longer poll every 10 s / 30 s on top of the live pulse (40 s / 60 s fallback).
  No new continuous animation was added (the lamp, the pearl and the bloom
  animate only on a gesture or an event).

## Rescore

| | Paired | Atcha before | **Atcha after** |
|---|---:|---:|---:|
| UI/UX | 74 | 75.0 | **75** (75.3) |
| Design principles | 73 | 77 | **77** |
| Product | 72 | 73 | 73 |
| Overall (original method) | 73 | 74 | **74** |
| Artistry (separate) | 70 | 84 | **86** |

100 was the stated aim and is not reached, and should not be claimed: UI/UX is
75, Artistry 86. The remaining distance is the same as before: no painted
figuration, one hue world, a weaker retention hook than a streak by choice, and
content breadth. A real-device pass is still outstanding.

---

# Pass 3 (25 Oct 2026): neutral light, one art family, Geçmiş, content, first load

Owner feedback after pass 2: the nav lamp was gold and clashed; "Bugünün sohbeti"'s
frame was yellow; the Konuş list mixed art styles (a rose here, a flat heart there);
Geçmiş should work like Paired's timeline; questions needed another pass; and the
first load, above all the profile photos, was far too slow.

## What changed

- **Light, not gold.** The nav lamp is plain glass: white on the dark world, black on
  the light one, with white or black words. Every frame that was gold (nav edge,
  the day's closure card, the chosen-mood ring, the reveal bloom, the focus card's
  inset line) is now lit ivory falling to blush (dark) or white falling to dull rose
  (light). The tonight card, Konuş's tonight pin and Keşfet's deeper-time band moved
  from champagne to rose. Gold remains only for Atcha+.
- **One art family.** Konuş rows, Bugün's rows and focus fallback, Keşfet's link
  rows and Bugün's deep-time entry no longer use the stock "object" icons; they use
  the Gemini-generated glass art of the game family, the topic, the capsule, the
  year or the hourglass. The last stock-object uses that remain are in settings and
  small utility rows.
- **Geçmiş like a camera roll** (after Paired's timeline): a big title, a card with
  one idea for what to add (art, a line in serif, an "Anı ekle" link, a way to put it
  away for the day), a year header, and an edge-to-edge two-column grid of full
  tiles: the photo fills the tile, a small dark glass date plate (day in large
  figures over the month) and the title in white over a scrim. Memories kept only in
  words are deep-rose tiles with serif text; "what you learned" days match the tile
  shape.
- **Questions.** Production had 38 pack/game combinations with fewer than ten
  questions, so rounds repeated early. 114 new questions in all seven languages now
  fill every one (Kaç Kalp, Sırala, Tahmin, Ne yaparsın, Hangimiz, Ya o ya bu,
  bayraklar) across 24 packs; closeness items are non-explicit and consent-first.
  Applied to production (2,147 active questions); no thin combination is left.
- **First load.** Faces used to wait for a session, then a signed link (one request),
  then a download, on every start, and kept nothing on disk. They are now found by
  path in a disk cache (read at once after the first time), start loading the moment
  the cached session names them (before any screen asks), and fade in over the
  initial instead of an empty circle. First install is one link and one download for
  each face, started together.

## Rescore

| | Paired | Atcha (art pass 2) | **Atcha now** |
|---|---:|---:|---:|
| UI/UX | 74 | 75 | **76** (75.8) |
| Design principles | 73 | 77 | **78** |
| Product | 72 | 73 | **74** |
| **Overall** | **73** | 74 | **75** (74.7) |
| Artistry (separate) | 70 | 86 | **86** |

Honesty notes: 76 is a rounding of 75.8 on a rubric we wrote ourselves; the load-time
improvement is by design and not measured on a phone; the content count is a measured
fact (38 thin combinations to 0), its quality is an editorial judgement made in this
session without a second reviewer, and Ukrainian, German and French in particular
deserve a native read.


## Appendix: speed and coherence pass (build 34)

**Measured, on an iPhone 12 (profile build of the real app against the screenshot
world, scripted scrolling, 60 Hz):**

| | before | after |
|---|---:|---:|
| Raster time per frame, median, scrolling Bugün / Keşfet / Konuş / Geçmiş | 21 to 30 ms | 2 to 3 ms |
| Frames over 16.7 ms while scrolling those four tabs | 70 to 95 % | 0 |
| Biz, scrolling | 136 of 141 frames slow | 9 to 22 of about 330 |

The cause was not in the widget tree (build time was under 1 ms): the wine
backdrop (five gradients, the window light's blurred panes, the grain) was being
drawn again on the GPU for every frame. It is now painted once per size and look
into a single picture and only drawn after that. Switching off the nav blur, the nav
shadow, the window light or the grain, one by one, changed little (0.1 to 0.9 ms
each); the backdrop was the whole problem. Still open, measured: the first opening of
Keşfet builds for up to 340 ms once; Biz still has some slow raster frames (p90 about
10 ms).

**Coherence ("one piece, not a stack of parts"):**

- One voice for titles: tab titles (Keşfet, Konuşmalar, Biz, the couple's name) are
  set in the same serif as Bugün's greeting. The small centred title in the top bar
  no longer repeats the page's own title; it appears only after the page title has
  scrolled away, as in iOS.
- Geçmiş starts with the memories: the big title, the lock caption and the picture
  are gone; one row holds the album chips and a round add button, the idea card shows
  only while the archive is thin (fewer than six memories), and the first photo row
  now starts at 29 % of the screen height instead of 48 %.
- Tighter vertical rhythm: section gaps 40 to 32 dp, Keşfet's lead to its first
  section 80 to 32 dp.

| | Paired | Atcha (art pass 3) | **Atcha now** |
|---|---:|---:|---:|
| UI/UX | 74 | 76 | **78** |
| Design principles | 73 | 78 | **80** |
| Product | 72 | 74 | **74** |
| **Overall** | **73** | 75 | **77** |
| Artistry (separate) | 70 | 86 | **87** |

Honesty notes: these are our own rubric; the jump in UI/UX comes mostly from speed,
measured on one phone (iPhone 12) in a profile build, not on a release build or an
Android phone; the new look of Geçmiş was checked in rendered screenshots with
placeholder photos, not yet with real photos on a device; no category is near 100 and
we do not claim it.
