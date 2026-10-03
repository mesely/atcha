# Theme art direction: BORDO and GÜNEŞ

Atcha has two worlds. They share one structure (the same components,
layouts and art concepts) and differ in light: **BORDO** is evening, a deep
wine room lit from within; **GÜNEŞ** is daylight, warm paper and honey.
Neither is a recolor of the other: each theme's art is drawn for its own
light (odd and even IDs of the art library), and every color in code comes
from that theme's `AtchaTones` (see `docs/design-system.md`, "Themes and
tones", for the role table).

## BORDO (red, dark)

Mood: intimate, romantic, quiet confidence. Deep wine, never near-black;
whites softened into blush so nothing glares.

| reference | role in tokens |
|---|---|
| `#3A0B1E` | world (`wine900` `#360B1A`), the page |
| `#64122D` | deep fills: raised wine and toasts (`worldRaised` `#4F1329`, `wine700` `#661B37`) |
| `#941F42` | the backdrop's second light (`wine600` `#88254A`) |
| `#C83E62` | the backdrop's main light (`wine500` `#B4345A`) |
| `#E98AA1` | partner and warmth on the world (`rose300` `#F4A9BA`) |
| `#F4C7D2` | pale warm fills, the main action's lower end (`rose200` `#F9CBD5`, `#F6D2D9`) |
| `#FFF3E8` | words and paper (`ivory50` `#FFF8F2`, paper `#F8EDE3`) |
| `#E7C89B` | premium gold (`champagne` `#F0C890`) |

The shipped tones sit within a few points of every reference; BORDO was
approved as is, so they were kept rather than shifted for an invisible
difference.

- The main action is a blush-lit ivory gradient with wine words; selected
  states and your circle are blush, not white.
- Paper is warm ivory with a soft wash; ink on paper is deep wine.
- Art sits on the wine like objects in a lit room: soft glows of the
  object's own hue, shadows in deep wine (`shade`), never grey.

## GÜNEŞ (yellow, light)

Mood: sunlit, alive, open. A light world on `#F8CD5E` and its paler tints,
deep honey words, coral warmth, cream paper, amber for actions.

| reference | role in tokens |
|---|---|
| `#FFF9EE` | raised surfaces (`worldRaised` `#FFF9E8`) |
| `#FFF0CC` | the world (`#FFF0C9`) |
| `#F8CD5E` | the backdrop's main light, selected fills (`#F8CD5E`) |
| `#EBAE43` | premium gold as a fill (`champagne` `#F2B33D`) |
| `#D98B32` | the deep ramp's light end (`w500` `#DE8E22`) |
| `#F3D7A1` | pale warm fills and paper shade (`#F8EEDB`, `#FBD3B5`) |
| `#F1846B` | coral warmth (`glowSecond` / `rose300` `#F9B98A`; accent ink `#A0361F` for contrast) |
| `#704619` | deep honey (words `#3A2405`–`#76552A`; actions `#A65A14`→`#7A400B`) |

- Words are deep honey, not black; actions are amber ink with cream words.
- Coral is the partner and warmth, deepened (`#A0361F`) wherever it must
  pass contrast as text or an icon.
- The healthy side of red/green keeps a restrained sage (`sageOnWorld`
  `#4F6B2A`), never a traffic-light green.
- Art reads as daylight objects: lit from above, cast shadows in warm
  brown, no wine.

## Art across the two worlds

- **Bespoke library** (`AtchaArtwork`): one concept, two drawings. The
  twin keeps the red drawing's geometry so a theme switch changes the
  light, not the composition. Placement, size and modes:
  `docs/asset-integration.md`.
- **SVG scenes** (`AtchaScene`): drawn in red tones, re-inked at load on
  the light world (ivory → white, rose → coral, champagne → gold, wine →
  amber, shadow → warm brown).
- **3D objects** (`ArtObject`): shared files; each theme gives them its
  glow and shadow.
- **Drawn state motifs** (`AtchaStateMotif`): the two circles in the
  theme's ink, partner color and gold; on paper they switch to paper inks.

What Atcha's art never uses: hearts, rings, wedding imagery, wine glasses,
crowns, diamonds, coins, badges or glitter; literal people; charts,
staircases or productivity metaphors; text inside art. The brand device is
two forms, near or meeting, with the shared space between them lit.

## Typography and contrast

Inter throughout (`AtchaType`). Contrast is enforced per theme by
`test/design/contrast_test.dart`: body text ≥ 4.5:1, large text and icons
≥ 3:1 on the world, raised surfaces, glass, paper, actions and family
tiles. Soft does not mean low contrast: softness comes from warm hues and
gradients, not from greying the words.

## Motion

Motion marks peaks only: the reveal, a connection, a finished round, a
sent answer. Everything else settles in quietly; under reduced motion,
crossfades only (≤ 120 ms) and every motif shows its still end state.
Haptics follow the same rule (selection ticks, success at a peak).
