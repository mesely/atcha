# ATCHA design direction (productization pass, 2026-10)

This replaces the monochrome direction. `docs/design-system.md` holds the
exact tokens; this file holds the intent every screen is judged against.

## The feeling

Warm, romantic, intimate, sophisticated, calm, modern, slightly playful.
It should feel like a candle-lit wine bar with good typography, not a dashboard.

It is never childish, never Valentine's-Day cliché (no hearts as wallpaper, no
pink gradients), never neon or gamer UI, never stock Material, and never a
sea of boxed rows.

Benchmarks for quality:
- **Paired:** richness, warmth, game UX.
- **ChatGPT:** typographic clarity and restraint.
- **Airbnb:** content cards and image crops.
- **Headspace:** warmth and personality.
- **Duolingo:** feedback, used sparingly.
- **Apple first-party:** spacing and motion discipline.

## Palette: wine, ivory, rose, champagne

- **Wine is the world.** Backgrounds are deep burgundy, not black. The app
  ships one identity theme in both system modes; it does not flip to white
  in light mode.
- **Layering:**
  - deep wine background;
  - slightly lighter wine surfaces;
  - translucent wine glass with blur for the navigation bar, sheets and
    sticky headers;
  - **ivory "paper" cards** for the thing you read or answer: the
    question, a memory polaroid, a reveal. Dark wine text sits on ivory.
    Paper on a wine table is the signature contrast and the focal point of
    most screens.
- **Text:**
  - primary: warm ivory;
  - secondary: ivory at reduced emphasis;
  - never pure white or grey.
- **Accents, used deliberately and at most one strong accent per view:**
  - **dusty rose** for the partner, warmth and reactions;
  - **champagne/gold** for premium and celebration;
  - muted **sage** and **terracotta** only where meaning needs them, such
    as green/red flags and agree/differ.
- **Depth:**
  - soft radial glows in the background, never flat fills;
  - a 2–4% grain texture on large wine areas;
  - real shadows on ivory paper (warm, low, soft);
  - hairline borders at low-opacity ivory on wine surfaces.
- **Don't make every card a slightly different red rectangle.** Vary the
  material: paper, glass, image or bare typography.

## Typography: Inter, ChatGPT-clear

- **Inter for everything:** UI, body, controls, tabs, settings, games and
  navigation. Use Inter Display (the optical size) for large titles.
- **Weights:** regular 400 for body, medium 500 for emphasis and labels,
  semibold 600 for titles and buttons. Bold 700 is almost never used.
- **Spacing:** body is 16/24. Tracking is slightly negative on large sizes
  and default on body. Uppercase overlines are rare, small, tracked and
  medium weight.
- **Measure:** at most about 34 em of body text per line. Wide screens get
  a centered column, never stretched text.
- **The expressive serif** (kept only if it earns its place) is limited to a
  handful of emotional hero moments:
  - the days-together number;
  - the reveal headline;
  - the onboarding hero lines;
  - a results headline.
  It is never used for buttons, lists, forms or navigation.

## Iconography: Phosphor, one family

- **Weights:** regular for UI; fill for selected/active states (selected
  tab, saved, reacted); duotone for feature tiles and empty-state badges.
- **No mixing:** no Material icons and no Lucide.
- **Meaningful actions get an icon**, but not every list row needs one.

## Imagery and illustration

- **No stock photography is available.** Image hosts are blocked by the
  network policy; see `docs/assets.md`. The user's own photos carry the
  memories surfaces.
- **Microsoft Fluent 3D emoji (MIT)** are used as *objects*, not as
  emoji-in-text:
  - a coffee cup on a date idea;
  - a flag on Red/Green;
  - a cake on a birthday;
  - a camera on the empty memories shelf.
  Treatment is consistent: the object sits on a soft glow disc or bleeds
  off a card edge, with a slight rotation and a soft shadow. Use 1–3 per
  view, never confetti-spam.
- **Google Noto animated emoji (Lottie, CC BY 4.0)** for reactions and
  celebration moments, with attribution in `docs/assets.md` and the in-app
  licenses page.
- **Original Atcha art: the two-circle motif.** The brand mark is two
  overlapping circles, the two of you. Build on it:
  - orbits and arcs for progress;
  - two circles drifting together for the reveal;
  - an overlap lens shape as a decorative device;
  - paired avatars that overlap.
  Original SVG compositions in this language go on onboarding, empty
  states, the paywall and the connect moment.

## Motion and haptics

- **Motion means a change of state:**
  - a selection snaps with a spring;
  - submitting seals the card (it folds or blurs into an envelope or lock);
  - waiting breathes softly;
  - the reveal is a ceremony: the two circles meet, then both answers
    unveil;
  - celebrations are rare and short.
- **Tools:** `flutter_animate` for entrances and staggers; implicit
  animations for state; hero transitions for memories.
- **Haptics:** selection click when choosing, light impact on submit, and a
  success pattern on the reveal.
- **Reduced motion:** respect `MediaQuery.disableAnimations`. Every
  animation has a static end state.

## Information architecture

Five tabs (1.0.9: Geçmiş stays its own tab, by decision; the three-tab text was stale):

- **Bugün:** the core loop for the two of you: the day's state (Günün hâli), the
  next thing to do together, and what happened between you.
- **Keşfet (Oyna):** optional depth: quick things, then "Birlikte vaktiniz varsa"
  (weekly game, journeys, date ideas, time capsule), saved items.
- **Konuş:** conversations about something: rows with faces, last line said,
  unread; "Sıra sende" and "Bu akşam" pinned above the history.
- **Geçmiş:** the archive (answers, rounds, memories, timeline).
- **Biz:** our story: the day count, Bu hafta biz, the calendar, important dates,
  time capsule, year.

Three layers: **core loop** (2–10 minutes, dominates Bugün), **discovery**
(Keşfet), **deep couple time** (journeys, dates, capsule, year; never forced into
Bugün, offered at the right moment).

Settings and profile open from the paired avatars. Premium is never a tab and
never interrupts a reveal.

## Composition patterns (not templates: each surface has its own personality)

- **Hero stage:** a full-bleed wine gradient with a glow, an ivory paper card
  (sometimes stacked like a deck), paired avatars and a one-line status. Used
  on Today and the game intro.
- **Image-led cards:** 3D-object art bleeding off the edge, a title, two
  metadata items and a saved state. Used for date ideas, themes and guides.
- **Split decision:** two large halves for Would You Rather and This or That.
- **Partner columns:** you on the left (filled avatar), the partner on the
  right (rose ring). This is consistent everywhere.
- **Editorial history:** big numerals, photo mosaics, month dividers and
  pull-quotes from saved answers.
- **Glass bottom sheets:** a grabber, a title and generous padding.
- **Sections:** use a typographic header and a horizontal shelf or a grid.
  Avoid stacked boxed rows.

## Responsive

Phones first: 360–430 pt wide. On web and tablets:
- reading screens center at 560–640;
- galleries and hubs grow columns;
- the navigation bar becomes a centered pill;
- nothing stretches edge to edge on desktop.

## Accessibility

- Ivory on wine keeps at least 4.5:1 for body text and 3:1 for large text and
  icons.
- Touch targets are at least 44 pt.
- Every image has a semantic label or is excluded from semantics.
- Text at 2x scale still lays out.
- Focus rings are visible on web.
