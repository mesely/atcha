# The pair lives in the margins

Design brief for build 38, written before any code. It extends
`ATCHA_ART_BIBLE.md` (who the characters are, how they are made) with *where
they appear, how they are dressed, how they move*, and replaces the app icon.

## 1. The idea

A good illustrated app is not decorated, it is inhabited. Hilo and Selo do not
stand on screens like badges; they live in the empty places: sitting on the
edge of a card, lying along a hairline between two sections, leaning on the
tab bar, curled up at the bottom of a list that has ended. They are always
touching, because touch is the product: a hug, a forehead kiss, a cuddle, an
arm round the shoulder from behind, two people asleep on one blanket. Nobody
stands still facing the camera.

## 2. Rules (what keeps it minimal)

1. **Dead space only.** A figure never sits behind text, a photo or a control.
   It takes space the layout already has or space it reserves, nothing else.
2. **One at a time.** At most one figure above the fold; a second one only
   after a full screen of scrolling. Most screens carry one.
3. **Small, cropped, quiet.** 90–180 pt tall (the Keşfet hero 200). Edges crop
   them on purpose: a couple that is cut off by a card edge reads as *behind
   it*, which is cheaper and more natural than new art.
4. **Faces never change.** Hilo and Selo are identical in every scene (Art
   Bible §2, §11.1b). **Clothes follow the concept**, and are the only thing
   that varies: pyjamas for morning and night, aprons in the kitchen, scarves
   and coats outdoors, knits at home, shirts for a date, a blanket when it is
   cold.
5. **No repetition fatigue.** Each placement owns a small pool and shows one
   scene of it per 8-hour block (`pool[(hours ~/ 8 + salt) % n]`): stable while
   you use the app, different tonight from this morning. Never random per
   build, never per frame.
6. **Contact scenes only.** The pool contains hugs, kisses, cuddles, lying
   down, leaning, carrying, slow dancing. No scene has the two of them
   standing apart and facing us.

## 3. Placements

| Surface | Placement | Pool (concept → outfits) |
|---|---|---|
| Keşfet header | **Hero card**: the pair *peeks over the top edge* of the recommendation card, upper bodies only, drawn behind the card | hug from behind (knits), forehead kiss (scarves), cheek kiss (casual) |
| Keşfet end of page | **Lounge**: lying side by side on a hairline, a map between them | lying on a blanket with a map, picnic |
| Konuş | empty: **curled on a sofa with a phone**; with rows: **lounge** at the end of the list (whispering, sharing earphones) | pyjamas, cosy knits |
| Geçmiş | the add-memory card: **sitting on the card's top edge**, legs dangling, an album between them | album on the lap, camera round the neck |
| Biz | **Profile portrait**: a big hug from behind under the day count, 190 pt; an end-of-page lounge | slow dance, hug from behind, head on shoulder |
| Bugün | end of page when it is short: **cuddling with coffee** | pyjamas, morning light |
| Game and topic pages | **top-right perch**: the pair kneeling or lying over a corner of the title card, with the game's prop (cards, die, blocks, balloons) | casual, playful colours |
| Empty states | the same pool, larger (150–190 pt) | per surface |

Everything above is transparent WebP (a soft contact shadow baked in), 50–90 KB.

## 4. Motion

One idea: **the pair settles when you get to them.** A placement listens to the
scroll position of its own list and maps where it is in the viewport to a
transform: it enters a little low (up to 36 pt), a little stretched (scaleY up
to 1.05, anchored at the feet), a little transparent, and eases to rest as it
reaches the middle of the screen. Transform and opacity only, one
`AnimatedBuilder` per figure, no controllers, no tickers, no layout work, inside
a `RepaintBoundary`. Off under reduced motion. Nothing loops.

## 5. Chrome

The surfaces stay as built in 35–37 (canvas, paper, tone, glass). One radical
simplification: **buttons lose their gradient and shadow** and become flat:
ivory on the canvas, wine on paper, a hairline for secondary. Fewer effects,
more confidence; it also paints faster.

## 6. The icon

The 37 icon (two portraits in two rings) was too much: two faces, two rings, a
gap, a gradient: five ideas where an icon holds one. The mark is the two
overlapping circles that already are the tab bar's *Biz* glyph and the
avatars' overlap: **one ivory disc, one rose disc, the lens where they meet in
deep wine**, on the wine canvas, with one soft light. No faces, no outline, no
text; it reads at 29 pt. The characters belong inside the app.

## 7. Content (Turkish only for now)

Shipped in build 38: **Arzu** (free) and **Cesur Gece** (Atcha+), 60 questions each
across eight games and the daily question, all `requires_intimate`, tone `flirty`,
locales `['tr']`; the stronger asks in Cesur Gece are `R2`, so a round carries at
most one. `ensure_daily_rounds` now picks an adult pack for the day's flirty
round whenever the couple allows it (Yakınlık, Arzu, Cesur Gece take turns), so
one of the two daily rounds is always intimate for opted-in couples; couples who
have not both said yes never see them. Checked on PGlite
(`tool/v109/verify_adult.mjs`).

One of the three daily activities is always from a flirty pack; the adult packs
(`requires_intimate`) are added to that rotation and stay behind the existing
mutual, off-by-default consent. Two new Turkish-only packs, in the existing
game formats, written as questions about wants, limits and consent (never
about other people joining, never about open relationships).

## 8. Build 39: games, results, Konuş, Ayarlar

- **Every game has its scene** (`loveForGame`): the intro page, the rounds (a 112 pt figure under the
  top bar, `RoundStage`) and the results. Kırmızı/Yeşil Bayrak is the flags, Hangimiz Daha is the
  pointing, Bu mu O mu the toast, Kaç Kalp the felt heart, Sen Olsan the whisper, Tahmin Et and Sırala
  the cards, Bizim Quiz the album.
- **Results** (`LoveBand` beside the heading of `DiscussionResult`): when you landed together, a
  celebration (lift, lip kiss, hug, pinky promise, toast); otherwise the game's own scene. Daily answers
  and the weekly and duel results carry one too. Red/Green picks are drawn as the flag art
  (`FlagPick`), not as the words.
- **Konuş**: the couple stands on the first conversation; the empty thread whispers; the end of the
  list curls up. **Ayarlar**: a band beside the title, a resting scene half way down.
- **Not ekle** is a box you type in (`NoteBox`), not a link that opens a sheet.
- **Geçmiş** keeps one + (on the memory idea, which has the pair).
- Interaction: dragging any list closes the keyboard (`KeyboardDismissOnDrag`); a double tap likes a
  message or the answers (a heart, never taken back); the reaction menu has the spicy emoji and a +
  for every emoji (a Spicy group in the picker); Sırala rows have a drag handle (and still long-press
  and arrows).

## 9. Build 40: the week, Konuş, big emoji

- **Bu hafta biz**: the Biz card puts the couple of the week beside its sentence
  (`LoveBand`, `LoveSpot.week`), and the week's page has the couple beside its title
  instead of the glass-bead band. The Biz page keeps the couple even when the week
  cannot load.
- **Konuş**: the newest conversation is a card on the left (`KonusLatest`: who spoke
  last, what it is about, the last words) and the couple stands on the list on the
  right; the list carries the rest.
- **Emoji only**: a message of one to three emoji is drawn large without a bubble
  (56, 44, 36 pt), as in a messages app (`emojiOnlyCount`).
- Bond stages and the suggestion: `docs/design/ATCHA_BOND_STAGES.md`.
