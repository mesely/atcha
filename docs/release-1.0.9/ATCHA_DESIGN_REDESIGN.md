# Atcha 1.0.9 (35, 36, 37): the design-system redesign

Source of truth for the look: `docs/design/ATCHA_ART_BIBLE.md`. This file records
what changed, why, what it cost, and what is still open.

## Thesis

**Editorial intimacy.** The relationship is the protagonist; the interface
supports it. A calm wine canvas carries content directly; warm paper holds the one
thing a screen is about; glass is kept for what floats. One pair of handcrafted
characters (Hilo and Selo) is the face of the brand everywhere, in place of a
different stock object per screen.

## What changed, system first

| | Before | Now |
|---|---|---|
| Background | wine gradient, window-light panes, blurred shafts, 42 % grain | near-flat wine canvas with one soft light and a ~7 % grain (baked into one image) |
| Surfaces | glass cards, outlined cards, gilded frames, cards inside cards | four: canvas (no box), paper (flat, no border, no shadow), functional tone (no border), floating glass (nav, sheets, floating buttons only) |
| `GlassSurface` | blur + sheen + lit edge on ~45 inline surfaces | flat tonal block unless `floating: true` (3 call sites) |
| Colour | wine only | wine + seven semantic hues (`AtchaHue`: daily, play, deep, memories, journey, talk, shared), always with a word |
| Navigation | capsule in a capsule, gold edge, gilded gloss | one thin glass pill, one hairline, a short bar under the chosen tab |
| Titles | sans on three tabs, serif on Today | serif page titles on every tab; the bar title fades in only after the page title scrolls away |
| Lists | each screen placed its time differently | `InboxRow`: source left, text centre, **time at the true top right**, status below; used by Konuş and the notification list |
| Fields and chips | translucent outlined capsules | tonal blocks; an edge only while focused |

## Screens

- **Keşfet** (recomposed). A hero on warm paper (one recommendation, the pair beside it),
  three quick activities as canvas rows with hairlines (the 2x2 tile grid is gone),
  topics as six round medallions of the pair (a coffee, a candle, a die, a rose, a
  heart, two speech bubbles) each in its own hue, then the "time together" band,
  journeys (paper, sage), date ideas, links.
- **Biz.** A relationship profile, not a dashboard: couple name, days together, then
  one sentence about the week that is built only from real counts ("Bu hafta 5 soruyu
  birlikte cevapladınız. 3 tanesinde aynı yerdeydiniz."), with the week's rhythm;
  nothing is shown as zeros; the next dates as a short list with date plates; the
  calendar is a link row. The mood row is gone.
- **Konuş.** One short header (title, a round saved button), filters, then rows from
  the shared list grammar; only "your turn" or unread rows take a tonal ground.
- **Chat.** Two tones for two people: you = deep rose, your partner = warm paper; the
  background is the flat canvas; the quote inside a bubble is a thin rule and two lines
  (no box); every message takes emoji reactions (long press → a strip of six quick
  emoji; one, two or three reactions sit on the bubble as overlapping emoji, more
  fold into counts; tapping them reopens the strip); a thread opens at the newest
  message, or at a "Yeni mesajlar" line above what you had not read; a round button
  jumps back to the latest when you scroll up.
- **Bugün.** Günün hâli is removed from the interface (its data is kept); the strip is
  one line of text, only when your partner is here or there is a status; the day's
  closure is one tinted surface with the pair, no frame, no inner box; the other
  two entries are rows on the canvas.
- **Kaç Kalp? result.** The two answers stand side by side on the canvas (name above,
  hearts below) instead of two white pills.
- **Settings and forms.** List groups are tonal blocks; text fields and chips lose their
  outlines.
- **Empty and first-run states** use the pair: welcome, invite, connected moment,
  personalization, empty Konuş, empty Geçmiş, empty Bugün.

## Backend and data

No migration. Message reactions already existed on the server (`toggle_message_reaction`,
`message_json.reactions`, RLS for the couple); the app now uses them. Mood tables and
history are untouched.

## Art

Generated with Gemini in one conversation so the pair stays the pair; sources in
`art_sources/v109/cast/`; build by `tool/v109/art/build_pair.py` (cut-outs with a soft
contact shadow, topic medallions tinted to their hue). About 30 images were generated; 10 ship
(4 cut-outs, 6 medallions). A first cast of six unrelated characters (Ari, Noa, Teo, Lia,
Sol, Mai) was generated and dropped when the direction became "one pair, everywhere".
The prompts are in the Art Bible. The glass-object art (capsule, hearts, orbs) stays for
symbols.

## Performance (iPhone 12, profile build, scripted scroll, same method as before)

| | frames over 16.7 ms | worst raster | note |
|---|---:|---:|---|
| Bugün scroll | 3 of 398 | 18 ms | |
| Keşfet scroll | 2 of 219 | 18 ms | first opening once took 116 ms (image decode); the pair's art is now precached (not re-measured) |
| Konuş scroll | 1 of 400 | 17 ms | |
| Geçmiş scroll | 0 of 399 | 7 ms | |
| Biz scroll | 0 of 334 | 8 ms | was 9–22 slow frames |
| Tab switching | 0 of 489 | 8 ms | |

The flatter canvas and the removal of about 40 blurred surfaces did not cost speed; Biz
got faster. These are fixture data on one phone, not the real couple's data.

## Honest scores

The same rubric as `ATCHA_PAIRED_INDEPENDENT_UI_AUDIT.md` (that audit scored Atcha 72
visual / 71 UI-UX / 71 overall against Paired 73 / 73 / 74). Evidence now: rendered
screens on the harness (Keşfet, Bugün, Biz, Geçmiş, settings, empty states, both
themes), a rendered chat preview, 1,273 tests, and an iPhone 12 profile run. **Not
observed:** the real couple's data on the phone (the phone could not be driven), motion,
and Android.

| | Paired (audit) | Atcha now | confidence |
|---|---:|---:|---|
| Pure visual | 73 | **81** (77–85) | medium |
| Art direction | 71 | **83** (79–87) | medium |
| UI/UX | 73 | **78** (73–82) | low–medium |
| Artistry (coherence, authorship, restraint, warmth) | 70 | **82** | medium |
| Premium polish | 74 | **76** | medium |
| Overall | 74 | **79** | medium |
| Amateurism risk (lower is better) | 28 | **24** | |

This is a real step but **not the 88–91 target**. What still holds it back: Konuş's list and
the chat were checked in previews and tests but not seen with real data; the quiz
thread, the auction list and several forms are still plain; the old glass-object art and
the new puppet art are two styles (deliberately, but not yet blended); Geçmiş still shows
its chip row clipped; the settings screen was only flattened, not redesigned; the
medallion row cycles the same two faces; nothing was checked at 2x text on a phone.

Verdicts: **visual: Atcha somewhat better**; **UI/UX: roughly equal to somewhat better
(unproven on-device)**; **product experience: Paired somewhat better** (breadth).

## Build 36: the pair everywhere, sections with a colour, the pages behind Keşfet

- **Talk tonight ("Bu akşam konuşalım") is gone** from the interface: Bugün, the answer
  screen, Konuş (the pinned section), the push plan. Its data and server side stay, so
  nothing breaks for a build that still reads it.
- **Section headings**: `SectionHeader(hue:)` sets the title in the page-title serif with
  a short rule in the section's hue above it. Keşfet (play coral, topics rose, "Birlikte
  vaktiniz varsa" plum, journeys sage, date ideas champagne), Biz (upcoming), Geçmiş
  (resurfacing), the date-ideas and guides lists. "Birlikte vaktiniz varsa" is now a
  heading, not a boxed row with a large picture.
- **Keşfet rows** carry one short line (the kind of round and its length, for example
  "Eşleşme · 5 soru") instead of a two-line description; the two link rows below were
  shortened to one line as well.
- **26 topic medallions** (one per content pack) and **4 link medallions** (capsule,
  calendar, Atcha+, notifications), all the pair, each in its hue; see the Art Bible §2.5
  and §11.1b. Konular ("Tümü") is a grid of medallions, three across (four on a wide
  window), no counts; a locked topic wears a small lock dot on the ring (the word
  "Premium" is in its accessibility label).
- **Topic page**: the medallion, a serif title, "Bu konuyu şöyle oynayın" as canvas rows
  with hairlines (the glass gradient rows are gone), the journeys under it.
- **Game page**: the family's art, a serif title, a kind-and-length line, the three
  steps drawn flat (paper for you, rose for your partner), the topic picker as the
  same medallions (Karışık is a plain disc), one chosen with a solid ring and a check.
  The duplicate "side by side" sentence under the steps was dropped for the family that
  already says it.
- **Biz**: Geçmiş, Zaman kapsülü, Takvimimiz and Atcha+ are led by the pair's medallions
  instead of a puppet cut-out, a 3D capsule, a calendar glyph and a support object.
- **Geçmiş**: the thin-archive prompt is led by the "Anılar" medallion; a full gallery
  ends with the pair holding an empty frame, a line to start the next memory from and
  the add button.
- **Bildirimler**: a serif title with the bell-and-letter medallion on the right; the
  empty state is the pair on one blanket; each row is led by a round tint in its
  section's hue with a glyph (the glass objects are gone from this list).
- 1,272 tests pass (one timing-sensitive test, 1.0.8 year yellow, failed in two of four
  full runs under load and passes alone and with its folder; not related to this work).

### Scores after build 36 (rendered screens and tests; the phone was not driven)

| | build 35 | build 36 | confidence |
|---|---:|---:|---|
| Pure visual | 81 | **84** (80–87) | medium |
| Art direction | 83 | **87** (83–90) | medium |
| UI/UX | 78 | **80** (75–84) | low–medium |
| Overall | 79 | **82** (78–86) | medium |

Why not higher: Konuş and the chat were still not seen with the real couple's data; the quiz
thread, auction list and several forms are still plain; the round screens inside a game
keep the older look; two art families (glass objects for symbols, the pair for people and
topics) still sit side by side; the 30 medallions share one framing, so a long grid is
consistent but repetitive; a handful of the later medallions have a slightly darker Selo
(black curls) than the first ones.

## Build 37: one pair, no filter; results, Konuş and Geçmiş with faces; a new icon

- **Art pass.** All 30 medallions were regenerated on flat pastel backdrops of
  their hue; nothing is multiplied or tinted any more (the yellow cast on the
  "shared" and "memories" medallions is gone). Selo is the same man in all of them
  (dark brown knitted-yarn curls, moustache and goatee, half-lidded eyes) and
  Hilo the same woman; the variety is clothes and props. The four cut-out scenes
  were regenerated to match. All 36 pictures of this pass shipped (30 medallions, 2
  portraits, 4 scenes); the stricter prompt (identity re-stated every time, the
  clothes named) gave no rejects.
- **Hilo and Selo as profile pictures.** Ayarlar > Profil > the photo sheet has
  two round choices; tapping one uploads the bundled portrait through the normal
  avatar upload, so no backend change is needed and the partner sees it.
- **Results.** Your answer on the left, your partner's on the right, each with
  the person's face (photo, character or initial) and **the real name** instead of
  "Sen": the daily reveal, a question's result, and every row of a round's
  result. A "Sırala" result shows both orders rank by rank in two columns (an
  option keeps one colour in both lists; same place = a check) instead of one
  line of text.
- **Konuş.** Each conversation row is led by the face of whoever spoke last (your
  partner when nothing was said), on a ring in the conversation's hue, with a
  small badge for what it is about; in a thread your own face now closes your run
  on the right as your partner's opens theirs on the left.
- **Geçmiş.** Author faces on memories are larger (36/28 px) and on every tile
  size but the smallest; the "learned" box names whose answer it is with a face.
- **Icon.** See Art Bible §15.
- 1,273 tests pass; a hands-off showcase (`tool/showcase/manual.dart`) runs the
  real app against the screenshot world on a simulator.
