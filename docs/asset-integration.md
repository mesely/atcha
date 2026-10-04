# Asset integration: the bespoke Atcha art

How the 56-image art library gets from the designer's source files into the
app, and how screens use it. The record of *which* file was chosen for each
ID, and why, is `docs/final-asset-selection.md` (written by the build).

## The library

56 images, 28 concepts, each drawn twice: odd IDs for **BORDO** (the red
theme), even IDs for **GÜNEŞ** (the yellow theme). Twin `n + 1` has the
same geometry as `n`, re-lit for the other world. The semantic map (what
each ID is for, where it goes, what it must not look like) is
`tool/assets/asset_spec.json`; the Flutter enum `AtchaArtwork` mirrors it
and a test holds the two together.

| IDs | concept (`AtchaArtwork`) | where |
|---|---|---|
| 1/2 | `connectedMoment` | partner connected moment |
| 3/4 | `waitingSealed` | answer locked, Today "you answered" |
| 5/6 | `reveal` | reveal ready, welcome story page 3 |
| 7/8 | `premiumSupport` | premium, secondary only |
| 9/10 | `memoriesEmpty` | memories empty |
| 11–22 | `dailyQuestion`, `prediction`, `miniQuiz`, `checkIn`, `tinyChallenge`, `conversation` | Today hero per daily face |
| 23–36 | `gameWouldYouRather` … `gamePredict` | Play: one hero per game family |
| 37/38 | `welcome` | welcome story page 1 |
| 39/40 | `dailyRitual` | daily reminder |
| 41/42 | `answerSeparately` | welcome story page 2 |
| 43/44 | `invite` | connect screen, solo invites |
| 45/46 | `sharedHistory` | welcome story page 4 |
| 47/48 | `datesEmpty` | important dates empty |
| 49/50 | `savedEmpty` | saved answers / saved ideas empty |
| 51/52 | `memoriesHero` | memories header while few, Biz teaser |
| 53/54 | `ideasHero` | date ideas header |
| 55/56 | `premiumHero` | paywall and premium active hero |

Daily faces map to Today art in `DailyFace`: question → `dailyQuestion`,
prediction → `prediction`, the daily would-you-rather pick → `miniQuiz`,
check-in → `checkIn`, tiny challenge → `tinyChallenge`, conversation and
memory prompt → `conversation`. Game catalog keys map in
`AtchaArtwork.forGameType` (`predict` "Beni Ne Kadar Tanıyorsun?" →
`gamePredict` #35/36, `guess` "Tahmin Et" → `gameGuess` #27/28, …).

## Pipeline

Every step is a script; nothing is edited by hand.

1. **Transport** (the designer's Mac): `bash tool/assets/push_asset_sources.sh
   [dir]` copies every `^<1–56>(v<k>)?.(jpg|jpeg|png|webp)$` file from
   `~/Downloads` (or `dir`) with its SHA-256 into the orphan branch
   `atcha-asset-sources`. It only reads the source folder; it never moves,
   renames or overwrites a master.
2. **Inventory**: `python3 tool/assets/inventory.py SOURCE WORK` records
   every candidate (ID, file, variant, format, size, bytes, SHA-256, alpha)
   in `WORK/inventory.json` and draws `WORK/sheets/pair_NN_MM.png`: every
   candidate of a twin pair side by side on a checkerboard.
3. **Selection** (a person looks): `tool/assets/selection.json` names, per
   ID, the chosen file, why, each rejected candidate with the reason, the
   integration mode and its parameters. The highest `vN`, a format or a
   timestamp is never taken as "final" on its own; the sheets are.
4. **Build**: `python3 tool/assets/build_assets.py SOURCE WORK [--only
   31,32]` checks each chosen file's SHA-256 against the inventory,
   crops, resizes (Lanczos, never upscaled, longest side ≤ 1440 px) and
   writes:
   - `assets/atcha/<category>/<key>_<red|sun>.webp` (quality 92, alpha 100)
   - `tool/assets/final_asset_manifest.json` (spec + source + output facts)
   - `docs/final-asset-selection.md` (the human record)
   - `lib/design/art/atcha_artwork_data.g.dart` (each built file's pixel
     size, so layouts know the aspect ratio before decode)
   - `screenshots/assets_review/` QA sheets on both page colors.
5. **Tests** (`test/design/art/artwork_registry_test.dart`): every ID mapped
   once; names semantic (no `vN`, no source names); twins built together
   with the same shape (aspect within 3%); no duplicate outputs or sources;
   the size table equals the manifest and the files; every file bundled
   (pubspec) and decodes at its recorded size; no local paths anywhere.

## Integration modes

| mode | what the build does | use for |
|---|---|---|
| **A** isolated | background keyed out with a soft distance ramp, blurred matte and de-spill (no fringe of the old background) | objects whose edges are clean against a flat backdrop. Glass and translucent edges only where the review sheet shows the matte keeps them |
| **B** theme-blended | original background kept; the outer edge feathered to transparent (rect or ellipse, smoothstep) | art painted on a backdrop close to its theme's page color: it melts into the page with no rectangle |
| **C** full-bleed | kept opaque | scenes used edge to edge (a hero band) |

Background removal is never run blindly: mode A is a per-image decision
from the sheets, with its own key color and thresholds in `selection.json`.

## Using art in a screen

```dart
AtchaArt(AtchaArtwork.datesEmpty, width: 240, fallback: oldScene)
AtchaHeroArt(AtchaArtwork.ideasHero)            // a screen's dominant art
AtchaEmptyStateArt(AtchaArtwork.savedEmpty)     // quiet, under the words
```

- **Theme**: the widget reads `context.colors.variant` and picks the twin.
  On a theme switch it cross-fades (120 ms crossfade under reduced
  motion), and once shown it pre-decodes the other twin, so a switch never
  flashes empty.
- **Size**: it keeps the art's aspect ratio from the generated size table
  (no layout jump on decode); `maxHeight` caps it on short screens; heroes
  take at most 36% of the viewport, empty-state art at most 26%.
- **Decode**: `ResizeImage` at the drawn width × device pixel ratio,
  rounded up to a shared bucket (240 … 1440 px), never above the file.
  Nearby sizes share one decoded image.
- **Precache**: `precacheAtchaArtwork(context, [...], logicalWidth:)` for
  the next likely state (the welcome story does it for its four pages);
  never the whole library.
- **Semantics**: decorative (excluded) unless `semanticLabel` is given.
- **Fallback**: until a concept's files are built, `fallback` renders
  instead, exactly as before. Screens were wired this way so the art can
  land without touching layout code.

One focal point per screen: a hero and a 3D object never compete; where a
bespoke hero lands, the object it replaces goes.

## Drawn state motifs (`AtchaStateMotif`)

Utility states that have no bespoke image use painted motifs from the same
two circles: loading (the pair loader in every busy button), error,
missing (not found), completion (all caught up), no insights, saved, and
offline, success, no partner, milestone and countdown in the library.

Scale rule, learned in review: they read at state scale (≈ 40 px tall and
up). Below that two thin circles turn into rings, spectacles or an
infinity sign, so small functional slots (the offline strip, the
milestone pill, toasts) keep their Phosphor icon. The loader is the one
small motif; it reads because it moves.

## Status (complete, 2026-10-04)

All 56 images are selected (by eye, from the inventory sheets, against the
criteria in `asset_spec.json`; never the highest version by default),
built, and placed. Per-ID reasons and rejections:
`docs/final-asset-selection.md`; the choices: `tool/assets/selection.json`.

| pair | concept | BORDO file | GÜNEŞ file | modes | where it shows |
|---|---|---|---|---|---|
| 1/2 | `connected_moment` | 1v3.jpeg | 2.jpeg | A / B | connected moment (onboarding joiner, `/connected` for both): the forms scale in where the circles met; initials stay under them |
| 3/4 | `waiting_sealed` | 3v2.jpeg | 4.jpeg | A / B | Today, your answer sealed |
| 5/6 | `reveal` | 5.jpeg | 6v4.jpeg | B / B | Today, ready to open; welcome story page 3 |
| 7/8 | `premium_support` | 7v4.jpeg | 8.jpeg | A / B | Premium active: the membership card (secondary to #55) |
| 9/10 | `memories_empty` | 9.jpeg | 10v2.jpeg | B / B | Memories gallery, empty |
| 11/12 | `daily_question` | 11.jpeg | 12.jpeg | B / B | Today hero, classic question face (and every face whose own art is missing) |
| 13/14 | `prediction` | 13.jpeg | 14.jpeg | A / B | Today hero, prediction face |
| 15/16 | `mini_quiz` | 15.jpeg | 16.jpeg | A / B | Today hero, daily would-you-rather (quick pick) face |
| 17/18 | `check_in` | 17v2.jpeg | 18.jpeg | A / B | Today hero, check-in face |
| 19/20 | `tiny_challenge` | 19v3.jpeg | 20.jpeg | A / B | Today hero, tiny challenge face |
| 21/22 | `conversation` | 21v2.jpeg | 22.jpeg | A / B | Today hero, conversation face |
| 23/24 | `would_you_rather` | 23.jpeg | 24.jpeg | A / A | Play: family tile, featured card when featured, game page (Hangisini Seçerdin?) |
| 25/26 | `this_or_that` | 25.jpeg | 26.jpeg | A / A | Play: family tile, game page (Bu mu, O mu?) |
| 27/28 | `guess` | 27v3.jpeg | 28.jpeg | A / B | Play: family tile, game page (Tahmin Et) |
| 29/30 | `who_more` | 29v2.jpeg | 30.jpeg | A / A | Play: family tile, game page (Hangimiz Daha...?) |
| 31/32 | `red_green` | 31v2.jpeg | 32.jpeg | A / A | Play: family tile, game page (Kırmızı Bayrak / Yeşil Bayrak) |
| 33/34 | `what_would_you_do` | 33.jpeg | 34.jpeg | A / A | Play: family tile, game page (Sen Olsan Ne Yapardın?) |
| 35/36 | `predict` | 35v2.jpeg | 36.jpeg | A / A | Play: featured card, family tile, game page (Beni Ne Kadar Tanıyorsun?) |
| 37/38 | `welcome` | 37v2.jpeg | 38.jpeg | B / B | welcome story page 1 |
| 39/40 | `daily_ritual` | 39v2.jpeg | 40.jpeg | A / B | notification settings: the daily ritual leads the page |
| 41/42 | `answer_separately` | 41.jpeg | 42.jpeg | A / B | welcome story page 2 |
| 43/44 | `invite` | 43v2.jpeg | 44.jpeg | B / A | connect screen, onboarding invite, join preview; Play and Biz solo invites (in a window on paper cards) |
| 45/46 | `shared_history` | 45.jpeg | 46.jpeg | A / B | welcome story page 4 |
| 47/48 | `dates_empty` | 47v2.jpeg | 48.jpeg | A / B | important dates empty; Biz "Yaklaşan" when there are no dates |
| 49/50 | `saved_empty` | 49v2.jpeg | 50.jpeg | A / B | saved answers empty; date ideas saved empty |
| 51/52 | `memories_hero` | 51.jpeg | 52.png | A / A | Memories header while there are 1–3 memories; Biz memories invitation when empty |
| 53/54 | `ideas_hero` | 53v2.jpeg | 54.png | A / A | date ideas header |
| 55/56 | `premium_hero` | 55v3.png | 56.png | B / A | paywall and Premium active hero |

Processing notes:

- Mode B (feathered, theme-blended) where the art sits on its own page
  colour. Mode A keys the backdrop out wherever the art sits on other
  surfaces: plainly for the uniform dark BORDO backdrops (most BORDO
  images: game tiles, cards and lighter gradients showed them as dark ovals),
  and against a border-fitted backdrop model for GÜNEŞ images on dark amber
  (#44 `rows`, #52/#54/#56 `quad`) or on cream that must sit on coloured
  game tiles (#24–#36 `quad`). Glass, light paths, glow and contact shadows
  survive (soft ramp + de-spill). Kept as B where keying failed: #43 (a wide
  glow), #28 (a floor band and motion ghosts).
- Twins share framing; where the two sources differ in aspect (#52, #54) the
  crop is adjusted so the built pair stays within 3% (registry test).
- On light paper cards the art sits in `AtchaArtWindow`, a rounded window
  backed by its own painted backdrop, never as a dark blob on cream.
- One focal point: where bespoke art leads a surface, the 3D object it
  replaces steps aside (Today's corner object, notification settings,
  family tiles, the game page).

Deliberately not placed (the concept is live elsewhere; these were optional
targets in the spec):

- #13 on the answer screen's guess step, #3/#5 on the answer screen's
  sealed/reveal states: the answer screen is the writing surface and stays
  text-first; the Today card already carries these moments.
- #21 in guides: guides use their own per-guide objects.
- #21 for the memory-prompt face: that face keeps its polaroid, which is
  its own picture.
- Small functional slots (timeline rows, "Sıra sende" rows, theme game
  lists, together modules) keep their small 3D objects: bespoke scenes do
  not read at 30–48 px.

Every concept is accounted for; none is unmappable or redundant.
