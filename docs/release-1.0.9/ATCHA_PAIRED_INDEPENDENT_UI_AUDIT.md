# Atcha vs Paired: Independent Visual / UI / UX Audit

Audit only. No code, assets, data, tests, goldens or strings were changed for it, and nothing is committed.
Frozen build under review: **Atcha 1.0.9 (34)**, as installed on the user's iPhone 12.

## Executive Verdict

The user's perception is **partly right**.

- On **pure visual quality** the two products are roughly equal (Paired 73, Atcha 72; ranges overlap completely).
  Atcha is clearly ahead in typography and brand distinctiveness, and slightly ahead in art direction.
  Paired is clearly ahead in colour, spacing and rhythm, component craft, polish and human warmth.
- On **UI/UX** Paired is somewhat better (73 vs 71), mostly because of information architecture, discoverability,
  interaction clarity and consistency. Atcha wins on shared-state UX (what my partner has done, whose turn it is)
  and on emotional UX.
- On **product experience** Paired is somewhat better (76 vs 70): a far larger content library, expert authority,
  insights and statistics. Atcha has the better relational loop (reveal, "Hilal bekleniyor", side-by-side hearts)
  but less breadth.
- **Overall competitive view:** Paired 74, Atcha 71.

Why the user sees "amateur" even though some screens are better than Paired's: Atcha's best screens (Bugün, Geçmiş with
real photos, the time-capsule hero, the date-idea sheet, the Kaç Kalp result) match or beat anything in the Paired set.
But its weaker screens fall below Paired's weakest, and the *variance between screens* is large. Paired is consistently
"fine"; Atcha is sometimes excellent and sometimes plain, misaligned or inconsistent. The eye reads that variance as
an unfinished system, not as a lack of taste.

**The previous self-scores (UI/UX 78, design principles 80, artistry 87, overall 77) were too high.** The same
evaluation with phone screenshots, a stricter rubric and Paired's real strengths gives UI/UX 71, design principles 69,
art direction 74 and overall 71. The main causes: the earlier rubric was written by the implementer and measured
intentions (a single light source, a pigment system, tests) rather than the pixels on the phone; it was mostly applied
to harness renders; and it under-weighted variety, human imagery and information architecture.

## Evaluation Method

- All previous competitive scores were treated as non-binding. Scores were rebuilt from zero.
- Only what a user perceives was scored. Code quality, localisation count, RLS, test coverage and asset provenance
  were not counted.
- Four things were scored separately: visual design, interaction/UX, art direction, product experience.
- Rubrics: 12 visual dimensions, 17 art-direction dimensions, 24 design principles, 13 emotional-UX dimensions,
  11 premium-app dimensions. Dimension scores are integer judgments (0 to 100) from the screenshots; the two final
  scores use the weights from the brief, identical for both products.
- Where one product's behaviour could not be seen (motion, transitions, states), the score says so and carries a
  lower confidence.
- No score target. The delta was whatever the evidence gave.

## Evidence Inventory

### Atcha: real iPhone 12, real couple account, build 1.0.9 (34), 24 screenshots taken by the user at 02:40–02:42

| File (in `~/Downloads/`) | Screen |
|---|---|
| IMG_9215.PNG | Bugün, first viewport (greeting, mood, question card, quiz row) |
| IMG_9216.PNG | Bugün scrolled (bar title appears; quiz, game, "Birlikte ritim") |
| IMG_9217.PNG | Keşfet, first viewport ("Kısa bir şey" tiles) |
| IMG_9218.PNG | Keşfet, expanded tiles ("Daha az göster") |
| IMG_9219.PNG | Keşfet, Konular + "Birlikte vaktiniz varsa" band |
| IMG_9220.PNG | Weekly auction game screen (Layer 3 / deep) |
| IMG_9221.PNG | Keşfet, Yolculuklar + Buluşma fikirleri shelves |
| IMG_9222.PNG | Keşfet, bottom (Zaman kapsülü, Kendi sorunu sor) |
| IMG_9223.PNG | Buluşma fikirleri |
| IMG_9224.PNG | A date-idea detail sheet |
| IMG_9225.PNG | Zaman kapsülü, top |
| IMG_9226.PNG | Zaman kapsülü, form |
| IMG_9227.PNG | Kendi sorunu sor |
| IMG_9228.PNG | Konuş list |
| IMG_9229.PNG | Quiz thread "Hızlı Tur", top |
| IMG_9230.PNG | Quiz thread "Hızlı Tur", bottom |
| IMG_9231.PNG | Kaç Kalp? shared result |
| IMG_9232.PNG | Chat messages inside a thread |
| IMG_9233.PNG | **Geçmiş with real photographs** |
| IMG_9234.PNG | Yeni anı editor |
| IMG_9235.PNG | Yeni anı editor, lower |
| IMG_9236.PNG | Biz, first viewport |
| IMG_9237.PNG | Biz, lower |
| IMG_9238.PNG | Takvimimiz |

One more live capture was taken by `devicectl` at 02:41 (Keşfet scrolled), which matches IMG_9218.

### Paired: 17 screenshots, `~/Desktop/paired_ss/`

| File | Screen |
|---|---|
| IMG_9196.PNG | Home, top (Daily Activities, timeline of three cards) |
| IMG_9197.PNG | Home, Recommended Packs |
| IMG_9198.PNG | Explore, top (category circles, Activities by area) |
| IMG_9199.PNG | Explore, lower (For you and Hilal, Paired experts) |
| IMG_9200.PNG | Category page "Communication" |
| IMG_9201.PNG | Games list |
| IMG_9202.PNG | Packs list |
| IMG_9203.PNG | Secret Missions (locked, free-trial prompt) |
| IMG_9204.PNG | Workbooks upsell |
| IMG_9205.PNG | Tips list |
| IMG_9206.PNG | Discuss list |
| IMG_9207.PNG | Chat thread (modal) |
| IMG_9208.PNG | Timeline with photographs |
| IMG_9209.PNG | Us, top |
| IMG_9210.PNG | Us, lower (Activity, Special Dates) |
| IMG_9211.PNG | Settings |
| IMG_9212.PNG | Settings, lower |

## Evidence Limitations

- **iPhone Mirroring could not be used.** It was not set up on this Mac (it showed its welcome and pairing screen).
  Completing it means authenticating with passwords, which was not done, and a started session put the phone in
  "iPhone in use". The app was quit again. So the audit has no first-hand scrolling, tapping, transitions or
  animation, and no live session driven by the auditor.
- The Atcha evidence is 24 still screenshots of the real app on the real phone (high fidelity for visuals), taken in
  one two-minute session, in Do Not Disturb, charging. **No motion was observed.** No answer/reveal ceremony, no
  settings, no onboarding, no Atcha+ paywall and no empty or error states were in the set.
- Paired evidence is 17 stills from one session. Paired interaction behaviour (feedback, transitions, state changes)
  is **not observable**; its interaction scores are lower-confidence than its visual scores.
- Performance: Atcha was measured earlier in a profile build on the iPhone 12 (raster 2–3 ms per frame, no slow
  frames on four of five tabs, on fixture data). That is not a felt-experience observation. Paired performance is
  unknown and was assumed neutral.
- Contrast and tap-target sizes are judged by eye from the stills, not measured.
- The Paired screenshots belong to the same couple (their photos appear in Paired's timeline and avatars). This does
  not bias the visual scoring, but Paired's Geçmiş comparison uses real photos on both sides.

## Live Atcha Device Review

What the real phone shows, screen by screen.

**Bugün (9215, 9216).** A serif greeting ("İyi geceler, Selman"), a line with the two avatars, one mood pill, and a
pale paper card carrying the day's question in serif with a 3D glass house, a dark wine "Cevapla" button and a quiet
"Bu soruyu geç" link. Below it: translucent rows for the day's quiz and game, and the "Birlikte ritim" week dots. The
paper card is the strongest single focal point in either app. The mood pill's blue orb is the only blue on the
screen and sits slightly outside the wine palette. The avatar line and the mood pill add two low-value rows before
the main card (the card starts at 39% of the screen height).

**Keşfet (9217–9222).** A serif title and lead, then a "Kısa bir şey" grid of glass tiles with 3D art; further down
topic tiles (9219, very good art), a band, the weekly auction card, pale paper journey cards (9221), rounded-square
date-idea art, and two link rows (9222). Flaws seen on the phone: within a row, tiles with different text lengths
start their title at different heights, so the titles do not align across the row (9217: "Ne Kadar Benziyoruz?" vs
"Kaç Kalp?"; 9218: "Kırmızı Bayrak / Yeşil Bayrak" vs "Sırala"); the same split-orb art is used for two different
games ("Hızlı Tur" in 9217, "Bu mu, O mu?" in 9218); the screen mixes three surface languages (glass tiles, paper
journey cards, art-only tiles).

**Konuş (9228).** Serif title, two-figure art, a "Kaydedilenler" button, chips, a "Sıra sende" section header and then
the first thread card, which starts at **45% of the screen height**. This is the same problem the user flagged on
Geçmiş, still present here. The thread rows themselves are clean, with state text ("Hilal cevapladı, sıra sende").

**Threads (9229–9232).** The quiz thread is ten text rows of "Sen / Hilal bekleniyor" with the primary action at the
very bottom; plain and heavy. The Kaç Kalp result (9231) is the most delightful shared-state screen in the set:
glass hearts for each person, side by side, with a plain-language note for the gap. The chat (9232) uses nearly
identical pale-pink bubbles for both people, so the sender is told apart only by side and a small avatar; quoted
replies and the "swipe to reply" hint are good.

**Geçmiş with real photographs (9233).** The real photographs are the best thing in the whole app. Tiles are edge to
edge with a small count badge (10, 8, 6...), a dark glass date plate and a white title over a scrim. The chips row
starts at 19% and the first photo at **28%** of the screen height: the earlier complaint is fixed. Remaining flaws: the
chips row is cut off with a hard edge before the "+" button (the third chip, "Buluşmalar", is clipped); the first
title is truncated ("Biebirmizi Doğru Kişi Olduğumu Anl..."); the tile crops are mostly good, with faces
well placed. The photos carry the screen's emotion; the interface chrome around them is quiet and correct.

**Editor (9234, 9235).** Serif "Yeni anı" title, then plain form fields and pills. Functional, privacy reassurance in
two places, and no art. Form screens look like system forms in the app's colours.

**Biz (9236–9238).** A serif couple name, avatars, a very good large "149 gündür birlikte" serif numeral, a mood
row, and a pale paper "Bu hafta biz" card with a dark art inset and three zeros (0 Ortak cevap, 0 Oyun, 0 Yolculuk),
which reads as empty. Lower (9237): date cards, three link rows, then the lower 30% of the screen is empty. The
"Geçmiş" link row uses a small stock camera icon next to 3D art on the two rows below it. While scrolling under the
bar, "Yaklaşan" and "Önemli günler" run behind the bell and settings buttons (the fade under the bar is too weak).
The calendar sub-page (9238) uses a bare chevron and a small centred bold-sans title: a third header style.

**Header styles across sub-pages.** Serif large title with glass back circle (Buluşma fikirleri, Kendi sorunu sor);
bold sans large title with glass back circle (Zaman kapsülü, Haftanın Açık Artırması); small centred sans title with a
bare chevron (Takvimimiz); a small eyebrow row with a shield icon (quiz threads). Four patterns for one job.

## Paired Screenshot Review

- Strong, simple brand: indigo ground, lavender accent, peach/salmon/pale-yellow colour blocks. Every item has a
  colour-coded illustrated card (IMG_9196: peach "Quiz", periwinkle "Check-In", lavender "Question"), a timeline
  down the left, and a tag. The state is readable at once.
- A flat illustrated-people system (diverse couples) runs through everything, with real photographs where they matter
  (expert portraits, avatars, the timeline). It is generic "Corporate Memphis" in style, but warm, human and
  entirely consistent. Some content art is poor: the Tips list repeats one photograph of one woman for every row
  (IMG_9205), packs use stock photographs of dogs and cats (IMG_9197), and list titles are truncated ("Calm Discus...",
  "You or Me?...", IMG_9200/9201).
- Explore is a well-built information architecture: a row of five category circles, then "Activities by area" list
  cards with art bleeding off the right edge, then personalised shelves, then experts (IMG_9198, 9199).
- Discuss is an efficient inbox: title, saved pill and filter chips occupy 20% of the screen, then four threads with
  thumbnail, type tag, title, last message, avatars, date and an unread dot (IMG_9206).
- The chat distinguishes the two people by colour (lavender vs salmon bubbles) with tails (IMG_9207), though it is a
  modal and the floating buttons overlap content.
- The timeline is a two-column photo grid with date plate and title (IMG_9208). Atcha's Geçmiş is clearly modelled on
  it. The "+" button floats over the photos; a prompt card sits above.
- Us is a purple colour-block header with centred avatars and names, a dark stats card, Insights, Activity and
  Special Dates cards (IMG_9209, 9210). Rich, a little busy, very legible.
- Craft slips: an empty dashed "add" tile at the top of Home (IMG_9196), text from a banner bleeding under the nav
  bar (IMG_9196, 9197), the paywall crown badge on a large share of items, and a Workbooks upsell screen
  (IMG_9204) that is plain commerce.
- Settings (IMG_9211, 9212) is a standard grouped list with line icons; competent, with no Atcha equivalent captured.

## Matched Screen Comparisons

Legend: **P** Paired, **A** Atcha. Perceived speed cannot be judged from stills, so it is "not observable" and is
excluded from each tally.

### 1. Paired Home (IMG_9196, 9197) ↔ Atcha Bugün (IMG_9215, 9216)

| Dimension | Paired | Atcha | Winner | Why |
|---|---|---|---|---|
| Composition | Stack of colour cards on a timeline; empty dashed tile wastes 15% | One dominant paper card, calm margins | A | Clear single focus vs a list with dead space |
| Hierarchy | Title, pills, then three equal cards | Greeting, mood, one hero question, then quieter rows | A | The day's one important thing is obvious |
| Spacing | Tight, even | Generous but two low-value rows before the card | Tie | Both fine in different ways |
| Typography | Heavy rounded sans | Serif greeting and question, Inter body | A | More editorial and personal |
| Color | Vivid, colour-coded by type | Wine + pale paper, no type coding | P | Paired is easier to scan |
| Imagery | Illustrated people on every card | One 3D object, real avatars | P | Warmer, more varied |
| Card/surface system | Colour-blocked cards | Two clear tiers (paper hero, glass rows) | A | Hierarchy through surface works here |
| Navigation | Accent pill, labelled | White-lamp capsule | Tie | Both clear; different tastes |
| Emotional warmth | Playful, friendly | Intimate, calm | A | Fits the category better, but less joyful |
| Clarity of what to do | Three tasks and progress visible | One main task, others below | P | Paired shows the day's whole plan |
| Originality | Common couple-app look | Distinct | A | |
| Polish | Dashed empty tile, text under nav | Clean | A | |
| Art direction | Consistent but generic | Consistent and authored | A | |
| Perceived speed | n/o | measured only | n/o | |

**Atcha clearly better visually on this screen; Paired clearer about the day's plan.**

### 2. Paired Explore (IMG_9198–9205) ↔ Atcha Keşfet (IMG_9217–9223)

| Dimension | Paired | Atcha | Winner | Why |
|---|---|---|---|---|
| Composition | Circles, list cards, portraits, shelves: varied | Grid of near-identical tiles, then shelves of different shapes | P | Rhythm is intentional in Paired |
| Hierarchy | Categories first, then browse | Eight shelves of equal weight | P | |
| Spacing | Even | Loose, tile text misaligned across rows | P | |
| Typography | Heavy sans, truncated titles | Serif title, clean Inter | A | |
| Color | Distinct colour per category | One hue family | P | Coding aids navigation |
| Imagery | Flat illustrations, stock animal photos | High-fidelity 3D objects, very consistent (9219 is the best art in either app) | A | |
| Card/surface system | One consistent list-card system | Glass tiles, paper journey cards, art-only tiles: three systems | P | |
| Navigation | Category circles and filters | None; long scroll | P | |
| Emotional warmth | Friendly | Sensual, a little cold in the grid | Tie | |
| Clarity | Labelled categories | Art-first, some tiles ambiguous (two games share one orb) | P | |
| Originality | Common | Distinct | A | |
| Polish | Truncation, repetition | Misaligned baselines | Tie | Different flaws |
| Art direction | | | A | Atcha's art is the more authored |

**Paired clearly better on structure and clarity; Atcha clearly better on object art.** Net for the screen: Paired.

### 3. Paired Discuss (IMG_9206, 9207) ↔ Atcha Konuş (IMG_9228, 9232)

| Dimension | Paired | Atcha | Winner | Why |
|---|---|---|---|---|
| Composition | List starts at 20% of screen | List starts at 45% | P | Same flaw Geçmiş had |
| Hierarchy | Unread dot, time, last line | Section headers and state text | P | Faster to scan |
| Spacing | Dense, aligned | Airy, more scrolling | P | |
| Typography | Heavy sans | Serif title, quiet sans | A | |
| Color | Unread row tinted; chat bubbles colour-coded per person | Both bubbles pale pink | P | Sender is clearer |
| Imagery | Illustrated thumbnail per thread | One art per family | P | |
| Card/surface | Divided rows | Cards | Tie | |
| Navigation | | | Tie | |
| Emotional warmth | Playful | "Hilal cevapladı, sıra sende" | A | The partner's state is more human |
| Clarity | Tags and filters | State sections | Tie | |
| Originality | Common | Distinct | A | |
| Polish | Modal overlaps | Clean, quoted replies | A | |
| Art direction | | | Tie | |

**Paired clearly better.** Atcha's gains are in typography and the partner-state wording, not in layout.

### 4. Paired Timeline (IMG_9208) ↔ Atcha Geçmiş (IMG_9233)

| Dimension | Paired | Atcha | Winner | Why |
|---|---|---|---|---|
| Composition | Title, prompt card, year, photos from 33% | Chips, year, photos from 28% | A | More photo, sooner |
| Hierarchy | Photos dominate | Photos dominate; count badge adds info | A | Slight |
| Spacing | Small gap between tiles | Equal | Tie | |
| Typography | White title in sans | White title in sans, date plate | Tie | |
| Color | Photo-driven | Photo-driven | Tie | |
| Imagery | Real photos | Real photos | Tie | Same content |
| Card/surface | Floating "+" over photos | "+" in chip row | A | Cleaner |
| Navigation | Blur capsule | Glass capsule | Tie | |
| Emotional warmth | High | High | Tie | |
| Clarity | Prompt card explains | Quiet | Tie | |
| Originality | | | Tie | Atcha copied the pattern |
| Polish | Clean | Chips clipped with hard edge; one truncated title | P | |
| Art direction | | | Tie | |

**Roughly equal.** Atcha is slightly better at first viewport, Paired slightly cleaner at the edges.

### 5. Paired Us (IMG_9209, 9210) ↔ Atcha Biz (IMG_9236–9238)

| Dimension | Paired | Atcha | Winner | Why |
|---|---|---|---|---|
| Composition | Colour-block header, stacked cards | Serif name, big numeral, paper card | A | More composed |
| Hierarchy | Names, stats, many cards | Name, numeral, one card | A | |
| Spacing | Even | Lower half empty | P | |
| Typography | Heavy sans | Serif and numeral: the best type in the set | A | |
| Color | Lavender header vs indigo | Wine with one pale card | P | |
| Imagery | Avatars, illustration | Avatars, dark art inset | Tie | |
| Card/surface | Consistent dark cards | Paper card with a dark inset inside, plus glass rows | P | Paired is more consistent |
| Navigation | | | Tie | |
| Emotional warmth | "Still in sync after 14,700,000 heartbeats" | "149 gündür birlikte" | Tie | |
| Clarity | Insights, Activity, Special Dates | A weekly card of zeros, date cards, links | P | More to see |
| Originality | | | A | |
| Polish | | Text runs under bar buttons while scrolling | P | |
| Art direction | | | A | |

**Roughly equal visually** (Atcha's first viewport is better composed; Paired has more depth and more consistency).

### 6. Game / content experience

Paired has list pages only (Games, Packs, Tips, Secret Missions locked): **NOT COMPARABLE** for actual play. At
list level, Atcha's Keşfet tiles beat Paired's thumbnail rows for beauty; Paired's rows are better for scanning.

### 7. Result / shared state

Paired has no reveal or result screen in the set: **NOT COMPARABLE.** (Atcha's Kaç Kalp result, 9231, is the best
shared-state screen seen in either product.)

### 8. Settings, paywall, editor, calendar

Paired settings (IMG_9211, 9212) and paywalls (IMG_9203, 9204): no Atcha counterpart captured: **NOT COMPARABLE.**
Atcha editor (9234/9235) and calendar (9238): no Paired counterpart: **NOT COMPARABLE.**

## First-Viewport Analysis

Measured on the stills: the vertical position at which the first piece of *relationship content* begins, as a share
of screen height.

| Tab | Paired | Atcha | Comment |
|---|---:|---:|---|
| Home / Bugün | Daily Activities header 29%, first card 34% | Mood pill 30%, question card 39%, CTA 59% | Atcha's focal is better; Paired shows the whole plan |
| Explore / Keşfet | Category circles 14–24%, first card 34% | First tile 35% | Equal depth; Paired's top is a map, Atcha's is a grid |
| Discuss / Konuş | First thread 20% | First thread **45%** | Atcha's top is too heavy: same fault Geçmiş had |
| Timeline / Geçmiş | Photos 33% | Photos **28%** | Fixed on the real phone; better than Paired |
| Us / Biz | Dark stats card 29% | Weekly card 41% | Atcha's numeral is lovely but pushes content down |

Does each screen create desire to scroll? Paired: yes on Home and Explore (colour keeps changing). Atcha: yes on
Geçmiş and Keşfet (new art every few inches), less so on Konuş and Biz.

## Visual Design Scorecard

Scores out of 100. Delta is Atcha minus Paired.

| Dimension | Paired | Atcha | Δ | Note |
|---|---:|---:|---:|---|
| Art direction | 71 | 74 | +3 | See the art-direction scorecard |
| Composition | 72 | 70 | −2 | Atcha's top screens excellent, lower ones stacked |
| Hierarchy | 76 | 72 | −4 | Paired scans faster |
| Typography | 70 | 78 | +8 | Serif and numerals are Atcha's clearest win |
| Color | 78 | 70 | −8 | Atcha is coherent but monotone; surfaces blur together |
| Imagery | 72 | 74 | +2 | Atcha's objects and photos vs Paired's people |
| Spacing / rhythm | 74 | 68 | −6 | Atcha's rhythm is uneven; some empty areas |
| Surface / component craft | 72 | 66 | −6 | Misaligned tiles, clipped chips, mixed icon styles |
| Brand distinctiveness | 70 | 78 | +8 | Atcha is unmistakable |
| Detail / polish | 74 | 66 | −8 | |

Weighted (art direction 20, composition 15, hierarchy 10, typography 10, colour 10, imagery 10, spacing 10, craft 5,
brand 5, polish 5): **Paired 72.8, Atcha 72.0.**

## Art Direction Scorecard

Stricter than before. 17 dimensions.

| Dimension | Paired | Atcha |
|---|---:|---:|
| Visual unity | 74 | 74 |
| Harmony of background and foreground | 78 | 72 |
| Material language | 70 | 82 |
| Illustration language | 70 | 78 |
| Consistent lighting | 60 | 78 |
| Consistent texture | 62 | 76 |
| Image/UI integration | 72 | 64 |
| Emotional tone | 72 | 78 |
| Visual storytelling | 72 | 62 |
| Human warmth | 78 | 60 |
| Sense of authorship | 68 | 78 |
| Uniqueness | 66 | 80 |
| Sophistication | 64 | 78 |
| Restraint | 66 | 74 |
| Maturity | 68 | 72 |
| Polish | 74 | 66 |
| "Designed product" vs "collection of components" | 76 | 64 |
| **Average** | **70** | **73** |

**Does Atcha feel like one art-directed universe?** Mostly in its materials: a wine world, glass and rose-pearl 3D
objects, one serif, a single light direction. Those are real strengths. But it falls short of "one universe" on the
last row: seen screen to screen it reads partly as *wine background + glass cards + generated 3D objects + Flutter
form controls + photographs*. The seams are the stock line icons next to the 3D art, the three surface languages on
Keşfet, the four page-header patterns, the form screens with no art, and the paper-card-with-dark-inset on Biz.

**Does Paired?** It is more integrated in *system* terms (every card is a colour block with an illustration and a tag)
but its art itself is generic, and some content art is lazy (one photo repeated for every tip, stock animals).

On the AI-art question: Atcha's generated assets look like a consistent set. They are not cheap; they have a smooth
"generated 3D render" sheen, but that is cohesive and gives the brand its look. A few concepts are illegible as
objects (the split orb, the stacked bars for Sırala), which is a communication problem rather than an AI one.

## Design Principles Scorecard

Judged on the visible result, not on intent.

| Principle | Paired | Atcha |
|---|---:|---:|
| Balance | 72 | 70 |
| Hierarchy | 76 | 72 |
| Contrast | 80 | 68 |
| Emphasis | 75 | 74 |
| Proportion | 73 | 70 |
| Rhythm | 72 | 66 |
| Pattern | 74 | 68 |
| Unity | 76 | 76 |
| Variety | 75 | 58 |
| Movement (eye flow) | 72 | 68 |
| Whitespace | 72 | 70 |
| Alignment | 74 | 66 |
| Consistency | 74 | 64 |
| Gestalt proximity | 74 | 72 |
| Gestalt similarity | 72 | 68 |
| Common region | 74 | 70 |
| Figure / ground | 78 | 68 |
| Progressive disclosure | 68 | 72 |
| Recognition over recall | 74 | 70 |
| Affordance | 74 | 68 |
| Feedback | 65 | 65 |
| Fitts's law (target size and reach) | 74 | 74 |
| Hick-Hyman (decision load) | 70 | 68 |
| Accessibility | 72 | 66 |
| **Average** | **73** | **69** |

Notes: Atcha's **variety** (58) is its lowest score: card shapes, colours and heights repeat. **Contrast** and
**figure/ground** are lower because rose-brown glass sits on a wine ground and grey-rose secondary text on it
(estimated near 4:1; not measured). **Feedback** is not observable in stills for either product. Accessibility is a
visual estimate only.

## UX / HCI Scorecard

| Dimension | Paired | Atcha |
|---|---:|---:|
| Navigation clarity | 76 | 70 |
| Information scent | 76 | 64 |
| Discoverability | 76 | 66 |
| Cognitive load | 70 | 66 |
| Decision load | 68 | 66 |
| State visibility | 72 | 72 |
| Partner-state visibility | 72 | 78 |
| Feedback | 65 | 65 |
| Predictability | 74 | 68 |
| Progressive disclosure | 68 | 72 |
| Error prevention | 66 | 70 |
| One-handed use | 74 | 74 |
| Tap targets | 74 | 74 |
| Scroll burden | 70 | 62 |
| Time to value | 70 | 74 |
| Task friction | 66 | 72 |
| Context retention | 70 | 72 |
| Conversation continuity | 72 | 70 |
| **Average** | **71** | **69** |

Atcha is better where relationship state matters (whose turn, who answered, the shared result) and where there is
no paywall friction. Paired is better at telling you where things are.

## Emotional UX Scorecard

| Dimension | Paired | Atcha |
|---|---:|---:|
| Intimacy | 66 | 78 |
| Warmth | 76 | 66 |
| Mutuality | 70 | 78 |
| Anticipation | 66 | 74 |
| Delight | 74 | 68 |
| Emotional safety | 68 | 74 |
| Authenticity | 66 | 74 |
| Partner presence | 72 | 76 |
| Shared-space feeling | 68 | 72 |
| Conversation invitation | 72 | 72 |
| Memory value | 72 | 78 |
| Avoidance of cringe | 60 | 72 |
| Avoidance of infantilisation | 66 | 74 |
| **Average** | **69** | **74** |

Atcha wins on intimacy, mutuality, safety and restraint. Paired wins on warmth and delight: cheerfulness, people,
and bright colour. Atcha has the more adult tone; Paired has the more inviting one.

## Amateurism Risk

Lower is better.

| | Score | Range |
|---|---:|---|
| Paired | **28** | 22–35 |
| Atcha | **38** | 30–46 |

Atcha's signs of amateurism, seen on the phone: card repetition; tile titles that do not align in a row (9217, 9218);
the same art on two games; stock line icons beside the 3D art; four page-header patterns; plain text-only screens
(quiz thread, auction list, editor); both chat bubbles in the same colour; a chip row cut off hard; text running under
bar buttons; lots of zeros and empty space on Biz; a "developer-organised" feeling on form screens.
What *reduces* the risk: the serif and numerals, the real-photo Geçmiş, the paper hero card, and the art itself.

Paired's: truncated titles, an empty dashed tile, one photograph repeated for each tip, stock animals, crown badges
on almost everything, and a generic illustration style. It looks like a funded product with some seams, not an
amateur one.

## Premium Consumer App Test

| Dimension | Paired | Atcha |
|---|---:|---:|
| App Store screenshot readiness | 78 | 74 |
| Perceived budget | 78 | 72 |
| Visual confidence | 76 | 72 |
| Polish | 74 | 66 |
| Consistency | 74 | 64 |
| Emotional quality | 72 | 76 |
| Image quality | 70 | 78 |
| Restraint | 66 | 74 |
| Differentiation | 62 | 80 |
| Sophistication | 66 | 76 |
| First-impression desirability | 76 | 72 |
| **Average** | **72** | **73** |

**Hypothetical judgment (not a real vote):** shown a mixed set of six random screens from each app with the logos
removed, I expect more of 20 experienced mobile designers to pick **Paired** as the professionally funded product,
because it has no weak screens and its system is visible everywhere. Shown each app's *best three* screens, I expect
the majority to pick **Atcha** as the more sophisticated and more distinctive one (Bugün, Geçmiş, the capsule, the
Kaç Kalp result). The gap between the two sets is exactly the consistency problem.

## Pure Visual Score

| | Score | Range | Confidence |
|---|---:|---|---|
| Paired | **73** | 69–77 | Medium (17 stills) |
| Atcha | **72** | 68–76 | High for stills (24 real-device screens), medium overall (no motion) |

## UI/UX Score

Weights: interaction clarity 15, IA 10, visual hierarchy 10, task flow 10, partner/shared-state UX 10, emotional UX
10, visual quality 10, discoverability 5, feedback 5, performance perception 5, accessibility 5, consistency 5.

| Component | Paired | Atcha |
|---|---:|---:|
| Interaction clarity | 75 | 67 |
| Information architecture | 77 | 65 |
| Visual hierarchy | 76 | 72 |
| Task flow / friction | 72 | 74 |
| Partner / shared-state UX | 72 | 78 |
| Emotional UX | 70 | 74 |
| Visual quality | 73 | 72 |
| Discoverability | 76 | 66 |
| Feedback / state communication | 70 | 70 |
| Performance perception | 70 (assumed) | 74 (measured only) |
| Accessibility | 72 | 66 |
| Consistency | 74 | 64 |
| **Weighted total** | **73.4** | **70.6** |

| | Score | Range | Confidence |
|---|---:|---|---|
| Paired | **73** | 68–78 | Low–medium: interaction not observable |
| Atcha | **71** | 66–75 | Medium: stills of the real app, no motion, no reveal |

## Product Experience Score

| | Score | Range | Confidence |
|---|---:|---|---|
| Paired | **76** | 70–80 | Medium |
| Atcha | **70** | 65–75 | Medium |

Paired has a very large content library, expert authority, insights, streaks, workbooks, special dates and a fully
developed free-versus-premium funnel (with its friction). Atcha has a tighter relational loop (daily question with a
sealed reveal, mood, whose-turn state, weekly "Bu hafta biz", time capsule, memories with photos, intimacy-aware
content in seven languages) but fewer features and a smaller, newer library. Atcha's loop is arguably more
emotionally coherent; Paired's product is broader and more proven.

## Overall Competitive View

Weights: pure visual 35%, UI/UX 40%, product 25%.

- Paired: 0.35 × 72.8 + 0.40 × 73.4 + 0.25 × 76 = **73.9 ≈ 74**
- Atcha: 0.35 × 72.0 + 0.40 × 70.6 + 0.25 × 70 = **70.9 ≈ 71**

The gap (3 points) is smaller than the uncertainty on either score. It is not a clear loss, but there is no basis for
claiming a win either.

## What Paired Is Clearly Better At

- Information architecture and discoverability (Explore's category map; Discuss as an efficient inbox).
- Colour as a system: every content type has its own colour, which makes scanning fast.
- Human imagery: illustrated couples and real people throughout, where Atcha has objects.
- Consistency: one card grammar, one header grammar, one icon family.
- Chat legibility: two clearly different sender colours.
- First-viewport efficiency on Konuş/Discuss (list at 20% vs 45%).
- Craft consistency across screens (fewer visible slips per screen).
- Product breadth: content, expert authority, insights.

## What Atcha Is Clearly Better At

- Typography (serif voice, the large numeral on Biz, editorial feel).
- Brand distinctiveness: it cannot be mistaken for another app.
- Material and lighting consistency of its custom art (the 3D glass set is the best art in either product).
- Partner-state UX (who answered, whose turn, side-by-side results, quoted replies).
- Emotional register: intimate, restrained, consent-aware, not cringe.
- Geçmiş: with real photos, it matches Paired, and its first photo comes earlier (28% vs 33%).
- Bugün: one strong focal, no dead space.
- Less paywall friction in the free experience.

## Where They Are Truly Equal

- Floating bottom navigation as a pattern (both a rounded capsule with a selected pill; Atcha's is more refined,
  Paired's more colourful).
- The photo timeline grid with date plate and title.
- Tap-target size and thumb reach.
- The use of real couple avatars in the header and in cards.

## Top 10 Atcha Visual Weaknesses

1. **Surface sameness.** Most content sits on the same translucent rose-brown rectangle; figure/ground separation is
   low (9217, 9218, 9228).
2. **Tile alignment.** Titles and art start at different heights across neighbours in a row (9217, 9218).
3. **Repeated art, ambiguous art.** One split orb for two games; stacked bars and orbs do not say what the game is.
4. **Stock icons beside 3D art** (Soru/Kaç Kalp/Sırala tiles in 9227; the camera icon row in 9237).
5. **Four page-header patterns** for sub-pages (serif, bold sans, small centred, eyebrow-only).
6. **Form and list screens with no art or personality** (quiz thread, auction list, editor, capsule form).
7. **Both chat bubbles are the same pale pink** (9232); the sender is not coded by colour.
8. **Colour monotony** and low-contrast secondary text (grey-rose on wine, estimated near 4:1); the blue mood orb sits
   outside the palette.
9. **Edge craft:** chip row hard-clipped (9233), bar buttons overlapping scrolling text (9237), a weak fade under the
   bar, truncated titles.
10. **Empty-feeling states on Biz** (three zeros, a bare lower half) and a paper card with a dark inset inside it:
    two surface languages in one card.

## Top 10 Atcha UX Weaknesses

1. **Konuş starts 45% down the screen.** Title, art, button, chips and a section header before the first thread.
2. **Keşfet has no map.** About eight shelves of different shapes and weights; no category entry or filter row like
   Paired's circles.
3. **The quiz thread** is ten text rows; the primary "Cevapla" is at the very bottom (9229, 9230).
4. **Two doors to Geçmiş** (the tab, and a row on Biz) and a thin lower half on Biz.
5. **Tiles do not say what the game is.** Names are clear but art and one-line copy leave the format ambiguous.
6. **Long compose screens** (capsule, editor) with many pills, and a disabled "Mühürle" button with no hint why
   (9226).
7. **Inconsistent back affordances** (glass circle, bare chevron, none).
8. **Chat:** the swipe-to-reply hint is small grey text under the messages (9232).
9. **Accessibility not demonstrably met:** secondary text contrast and small caps labels (unmeasured).
10. **Zero and empty states** ("0 Ortak cevap", "Bu gün henüz bir etkinlik yok") give no next step.

## Highest-Leverage Improvements

Recommendations only; none was implemented, and the benchmark stays frozen.

1. **Compact Konuş's top** the way Geçmiş was compacted, so the first thread starts at about 20–25%.
2. **Introduce a small colour-coding system** inside the wine world: each game family and content type gets its own
   pigment on its tile edge/art backing (the way Paired colour-codes types), so the screens stop looking identical.
3. **Give Keşfet a map:** a row of 4–5 category shortcuts at the top, fewer shelves, and a fixed text/art grid so tile
   baselines align.
4. **One sub-page header** (serif title, glass back circle, optional art) used everywhere; remove the other three.
5. **Finish the icon and art set:** replace the remaining stock icons, give each game its own art, and add art or
   at least a hero object to the text-only screens.
6. **Differentiate chat bubbles** (own = rose pearl, partner = paper) and keep the reply hint visible.
7. **Bring people back into the product:** use the couple's photographs as ambient art (empty states, the Bugün card,
   the Biz header) rather than only objects.
8. **Rework the quiz thread** into answer cards with the shared-state art used on the Kaç Kalp result.
9. **Craft pass:** fade the chip row, strengthen the fade under the top bar, prevent title truncation where space
   allows.
10. **Measure what is only estimated:** real contrast ratios, screen-reader order, and on-device felt performance
    during a scripted session on the release build.

## Final Scores and Confidence

| Category | Paired | Atcha | Delta | Confidence | Winner |
|---|---:|---:|---:|---|---|
| Pure visual quality | 73 | 72 | −1 | Medium | Roughly equal |
| Art direction | 71 | 74 | +3 | Medium | Atcha (narrow) |
| Composition | 72 | 70 | −2 | Medium | Roughly equal |
| Hierarchy | 76 | 72 | −4 | Medium | Paired |
| Typography | 70 | 78 | +8 | High | Atcha |
| Color | 78 | 70 | −8 | High | Paired |
| Imagery | 72 | 74 | +2 | Medium | Roughly equal |
| Spacing / rhythm | 74 | 68 | −6 | Medium | Paired |
| Component craft | 72 | 66 | −6 | Medium | Paired |
| Brand distinctiveness | 70 | 78 | +8 | High | Atcha |
| Premium polish | 74 | 66 | −8 | Medium | Paired |
| Human warmth | 78 | 66 | −12 | Medium | Paired |
| Interaction UX | 75 | 67 | −8 | Low | Paired |
| Navigation / IA | 77 | 65 | −12 | Medium | Paired |
| Discoverability | 76 | 66 | −10 | Medium | Paired |
| Partner-state UX | 72 | 78 | +6 | Medium | Atcha |
| Emotional UX | 69 | 74 | +5 | Medium | Atcha |
| Performance perception | 70 (assumed) | 74 | +4 | Low | Not decidable |
| Accessibility | 72 | 66 | −6 | Low | Paired (visual estimate) |
| Overall UI/UX | 73.4 | 70.6 | −2.8 | Low–medium | Paired (narrow) |
| Product experience | 76 | 70 | −6 | Medium | Paired |
| Overall competitive score | 74 | 71 | −3 | Medium | Paired (narrow) |

| | Paired | Atcha |
|---|---:|---:|
| Amateurism risk (lower is better) | 28 | 38 |

Score bands: Atcha visual 72 (68–76), UI/UX 71 (66–75), product 70 (65–75), overall 71 (67–75).
Paired visual 73 (69–77), UI/UX 73 (68–78), product 76 (70–80), overall 74 (70–78).

## Final Verdict

- **Visual:** **VISUALLY ROUGHLY EQUAL.** (Paired 73, Atcha 72. Atcha leads on type, distinctiveness and material
  consistency; Paired leads on colour, rhythm, craft and humanity.)
- **UI/UX:** **PAIRED IS SOMEWHAT BETTER.** (73 vs 71; a narrow gap, mainly from information architecture,
  discoverability and consistency, offset in part by Atcha's partner-state and emotional UX.)
- **Overall product experience:** **PAIRED IS SOMEWHAT BETTER.** (76 vs 70 on product breadth; 74 vs 71 overall.)

The user's instinct is right that Atcha is not ahead of Paired visually, and right that its weaker screens feel
unfinished. It is wrong only if it means Atcha is clearly worse: on a handful of screens it is clearly better.
The fix is consistency and structure, not a new look.
