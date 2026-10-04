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

## Status (MVP, 2026-10-04)

The sources are on the designer's Mac (`assets_raw/`, never committed).
The eight MVP pairs are selected (by eye, from the inventory sheets, against
the criteria in `asset_spec.json`), built and placed; the record per ID is
`docs/final-asset-selection.md`, the choices `tool/assets/selection.json`.

| pair | concept | chosen | mode | where it shows |
|---|---|---|---|---|
| 37/38 | `welcome` | 37v2 / 38 | B ellipse | welcome story page 1 |
| 43/44 | `invite` | 43v2 / 44 | B / A (`rows` backdrop model) | connect screen, onboarding invite, Biz and Play solo invites, join preview |
| 11/12 | `dailyQuestion` | 11 / 12 | B ellipse | Today, question face, before both answered (band above the paper) |
| 3/4 | `waitingSealed` | 3v2 / 4 | A / B rect | Today, your answer sealed |
| 5/6 | `reveal` | 5 / 6v4 | B ellipse | Today, both answered (ready to open); welcome story page 3 |
| 35/36 | `gamePredict` | 35v2 / 36 | A / B ellipse | Play featured game "Beni Ne Kadar Tanıyorsun?" |
| 55/56 | `premiumHero` | 55v3 / 56 | B / A (`quad` backdrop model) | paywall and Premium active hero |
| 9/10 | `memoriesEmpty` | 9 / 10v2 | B ellipse | Memories, empty |

Two GÜNEŞ sources (#44, #56) were painted on dark amber backdrops that read
as a dark block on the light page. Mode A gained an optional `key_model`
(`rows`: per-row border medians for a vertical gradient; `quad`: a quadratic
surface fitted to the border for a vignette): the key ramp and de-spill run
against that per-pixel backdrop, so glass, the light path, glow and contact
shadows survive. Uniform dark backdrops (#3 envelope, #35 game) use the
plain mode A key so no darker rectangle shows on lighter surfaces.

Where a bespoke Today image stands above the paper, the 3D object that
leaned over the paper's corner steps aside (one focal point); other daily
faces keep their object until their art (#13–#22) lands.

Post-MVP: the other 40 images (connected moment 1/2, premium support 7/8,
the other daily faces 13–22, the other game families 23–34, daily ritual
39/40, answer separately 41/42 and shared history 45/46 on welcome pages 2
and 4, dates/saved empty 47–50, memories hero 51/52, ideas hero 53/54), and
the answer screen's sealed/reveal placements of #3/#5.
