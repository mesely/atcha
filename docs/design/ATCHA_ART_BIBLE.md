# Atcha Art Bible

The source of truth for how Atcha looks, and for every image generated for it.
Read it before changing a surface, a colour, or an asset. Update it when a
decision changes. Version 1.0.9 (redesign pass).

## 1. Brand thesis: Editorial Intimacy

Atcha is a private editorial world for two people. The relationship is the
protagonist; the interface supports it and does not show itself off.

Five rules follow from that:

1. **The couple is the content.** Real photographs, their names, their days
   together, their answers. Everything else is the frame.
2. **Calm canvas, warm paper.** A deep, flat-feeling wine canvas carries
   content directly (no card). Meaningful things sit on warm paper.
3. **Type does the work.** A serif for what is felt, a sans for what is used.
4. **People before objects.** Where a human feeling is needed and a personal
   photograph would be wrong, an original handcrafted character appears.
   Sculptural objects are for symbols (a capsule, a game, a category).
5. **Restraint is the luxury.** Fewer effects, fewer borders, fewer boxes. If
   something can be space, a rule or type, it is not a card.

What the product must feel like: *a real couple's private editorial world.*
What it must never feel like: *a Flutter UI decorated with expensive-looking
assets.*

## 2. Handcrafted Intimacy: the character language

Atcha's characters feel **physically made**: woven, felted, carved, stitched,
slightly imperfect. They are adults, warm and expressive, and photographed like
stop-motion puppets in a small studio. The language is inspired by the design
grammar of tactile games (silhouette-first, material-driven, imperfect), and is
not derived from any existing character.

### 2.1 Anatomy

- **Head:** large (about 1 : 3 head to body), simplified. The face is a
  matte painted or carved surface set into the head, never skin-textured CGI.
- **Eyes:** big, dark, round or slightly oval, with one small highlight. Heavy
  hand-painted brows. Slight asymmetry (one brow higher, one eye a touch
  larger). No lashes.
- **Nose:** a small carved bump. **Mouth:** a short line or small shape; open
  only for surprise or laughter.
- **Hands and feet:** exaggerated by about 30 percent: hands are expressive
  and carry the story.
- **Body:** shaped by the personality (see the cast). A character is
  recognisable by silhouette alone, in the dark, at 48 px.
- **Joins:** where materials meet, show the join: a seam, a stitch, a thread, a
  button, a peg. Geometry follows material (yarn forms ropes and loops, felt
  forms folds, wood forms planes).

### 2.2 Materials (use at least two per character, one dominant)

Woven or knitted wool, felt, bouclé, corduroy, waxed canvas, matte clay, carved
wood, paper, thread, rope, a plain button. Everything is **matte**. Allowed
sheen: a little on buttons, glass in spectacles. Not allowed: glossy plastic,
wet skin, chrome, liquid glass.

### 2.3 Imperfection (mandatory)

Lumpy knit rows, an uneven stitch, a slightly crooked seam, fuzz at wool
edges, a small scuff on wood, a thread left hanging. Imperfection keeps the
characters from reading as sterile CGI.

### 2.4 Expression

Readable at 64 px. Few expressions, each clear: delight, calm, curiosity,
tenderness, mischief, concern. Expression lives in brows, eyelids and the
mouth; posture finishes it.

### 2.5 The brand pair: Hilo and Selo

Atcha has **one** pair of characters and uses them everywhere: **Hilo** and
**Selo**. They are the face of the brand (a couple, as the product is for
couples), not a cast of types and not a different character per screen. They
are inspired by the founders' own couple (a woman with long honey-brown curls,
sunglasses on her head and freckles; a man with short dark curls, a thread
mustache and a chin-beard) but are puppets, not portraits. The names are the
founders' pet names for them; they are never spelled out in the UI.

| | Hilo | Selo |
|---|---|---|
| Hair | long, voluminous honey-brown and caramel yarn curls with lighter streaks | short, dense dark-brown yarn curls with a small fringe |
| Face | warm light-olive carved wood, tiny painted freckles, rosy blush, dark almond eyes, a gentle smile, a small gold hoop | warm light-olive carved wood, thin thread mustache and chin-beard, relaxed half-closed eyes, a content half-smile |
| Always | black sunglasses pushed up on her hair | none (his hands do the talking) |
| Clothes | dusty-plum knitted top, cream cardigan slipping off a shoulder, cream felt slippers | navy knitted polo with two buttons, dark jeans, brown leather shoes |
| Silhouette | tall, slender, hair as a second shape | broader shoulders, a round soft head |

**Rules for using them**

- Same faces, hair, clothes and materials in every image. A new image is
  generated in the same Gemini conversation as the reference set
  (`art_sources/v109/cast/pair_full.png`) so the pair stays the pair.
- They are always together. Alone, they are never shown (except as the real
  photographs of the real couple, in Geçmiş and on the profile).
- Their expressions follow the surface: warm and curious on Keşfet, laughing
  on play, quiet on deep topics, close on romance, bright on conversation.
- Where Atcha shows the couple's real photographs, the pair steps back: no
  puppets beside real faces.
- Shipped set (`assets/atcha/cast/`): 24 `love_*` cut-out scenes (builds 38 and 39) and
  32 round medallions `medal_*`, built by `tool/v109/art/build_pair.py`. Widgets:
  `LoveFigure` / `LoveScene` / `LoveInterlude` / `LovePerch` (lib/design/art/love.dart),
  `TopicMedal`, `LinkMedal`, `CategoryMedal`. Where each scene lives and why:
  `docs/design/ATCHA_PAIR_PLACEMENT.md`.
  - **28 topic medallions** (build 38 added `arzu` and `cesur_gece`, the Turkish
    adult packs), one per content pack, named after the pack id
    (`gunluk`, `derin`, `eglenceli`, `flortoz`, `romantik`, `iletisim`, `anilar`,
    `birlikte_yasam`, `sosyal_hayat`, `uzak_mesafe`, `gelecek`, `para`, `aile`,
    `kariyer`, `evlilik`, `kiskanclik`, `kayin_aile`, `sinirlar`, `bizim_evde`,
    `dugun_nisan`, `gelenek_degerler`, `para_hayat`, `onarim_baglanma`,
    `takdir_minnet`, `iyi_haber`, `yakinlik`). Each holds one prop that says the
    topic (a camera, a house key, shared headphones, a map, a piggy bank, a felt
    family tree, a mended heart, baklava…).
  - **No colour filter.** Build 36 tinted the backdrop by multiplying the whole
    picture, which gave skin a yellow cast. From build 37 every medallion is
    generated on a flat pastel backdrop of its section's hue (blush, lavender,
    peach, rose, champagne, sage, cream) and shipped as it was made, so the
    characters are never recoloured. Variety comes from the clothes and the prop:
    Selo wears a navy polo, a cream cable-knit, an olive or burgundy sweater, a
    charcoal cardigan, a denim shirt, a white shirt; Hilo a plum camisole under a
    cream cardigan, a mustard or blush knit, a rust turtleneck, a sage cardigan, a
    denim jacket, a white blouse. Faces, hair and build never change.
    The ring colour is the hue table in `_topicMedals`
    (`lib/design/art/pair.dart`).
  - **4 link medallions**: `kapsul` (time capsule), `takvim` (calendar, a
    stitched heart on one day, no numerals), `plus` (a felt star), `bildirim` (a
    brass bell and a sealed letter). They head the Biz link rows, the Keşfet
    capsule row and the notification screen.
  - **Two cut-out portraits** (`assets/atcha/avatars/hilo.jpg`, `selo.jpg`):
    each character alone, head and shoulders, offered as profile pictures
    (Ayarlar > Profil > "Ya da bir karakter seç"); the choice is uploaded like a
    photo, so the partner's phone shows it too.
  - **Twenty-four `love_*` cut-out scenes** (fourteen in build 38, ten in 39) replace the four 37 scenes
    (`pair_stand/share/frame/play`, retired): hug from behind, forehead kiss,
    cheek kiss, slow dance, piggyback, kitchen embrace (standing); lying, spooning
    asleep, stargazing, blanket and phone, head on a lap, an album on a lap,
    picnic, shared earphones (resting). Same faces everywhere (Selo's moustache
    and goatee, Hilo's freckles and hoop); only clothes follow the concept. Each is
    generated on a flat `#D9D4D0` backdrop, keyed with GrabCut
    (`tool/v109/art/key_cast.py`) and shipped as a small transparent WebP with its
    soft contact shadow. Build 39 added the ones with a job: `flags` (Hilo green,
    Selo red: Kırmızı/Yeşil Bayrak), `point` (Hangimiz Daha…?), `cheers` (Bu mu, O
    mu?), `think` (heads together over cards: Tahmin Et, Sırala), `heart` (Kaç
    Kalp?), `whisper` (Sen Olsan, Konuş's empty thread, passing the phone), and
    the affectionate ones: `lipkiss` (lip to lip), `lift` (a spinning hug), `pinky`
    (nose to nose, pinky promise), `backrest` (back to back on a rug, Ayarlar).
    Pale clothes that match the backdrop are keyed with hand-drawn hints
    (`fg_polys` in `tool/v109/art/key_cast.py`, polygons in `build_pair.py`);
    `build_pair.py --only love_x` rebuilds one scene without re-rolling the others.
  - A pack the server adds later takes one of the six originals by a stable hash
    of its id until it gets its own medallion.
- On Geçmiş the pair appears only **after** the last photograph (the "add a
  memory" card that closes a full gallery), never beside one.

### 2.6 What the characters must never be

Glossy generic CGI humans; Pixar or Disney imitation; chibi, anime, Bitmoji or
mascot-for-kids; corporate flat-vector people; photoreal AI influencers;
uncanny realism; anything that resembles an existing game character
(face, silhouette, clothes, hair, accessories, colour arrangement).

## 3. Objects

Sculptural objects (the 3D glass and pearl set: capsule, hearts, orbs, the
gavel) stay for **symbols**: the Time Capsule, game families, abstract
relationship ideas. They share the characters' rules where they can:

- one soft key light from the upper left, a gentle fill, a soft contact shadow;
- matte or satin finish (the existing glass family keeps its glass: it is the
  brand's second material, used only for objects, never on people);
- one object per picture, large, generous space around it;
- the same wine, rose and pale-cream palette; one accent hue per object.

## 4. Lighting and camera

- **Light:** a single soft key from the upper left, 5000 K-ish warm white,
  low-contrast fill, no coloured rim lights, no lens flare, no volumetric haze.
- **Camera:** eye-level, 50 mm equivalent, slightly shallow depth of field for
  scenes; medium shot for characters (head to knees) or full body for a cast
  sheet; slightly low angle only for a triumphant moment.
- **Background:** a flat, plain colour, close to the target surface, so the
  figure can be keyed out. No props that cast long shadows. Contact shadow is
  soft and short, or added by the app.
- **Resolution:** generate at least 1024 px on the long side; ship at the
  needed size in WebP.

## 5. Colour

### 5.1 Canvas and paper

| Role | Colour (red theme) | Use |
|---|---|---|
| Canvas | `#45102A` to `#2F0B19` (a gentle vertical tonal gradient, one soft light in the upper right) | Everything. No texture, no wallpaper, grain near-invisible (about 3 percent). |
| Editorial paper | `#F5DDE3` (blush) with a quiet highlight | Today's question, a major recommendation, a narrative. |
| Functional tone | the canvas lightened by 6 to 10 percent ink | Forms, settings, metadata, selectors. |
| Glass | wine over blur | The bottom navigation, floating controls, sheets, a live shared moment. Nothing else. |

The yellow ("sun") theme keeps the same roles in a light key.

### 5.2 Semantic hues (secondary palette)

Burgundy stays dominant. Hues tell you *where you are*, never decorate. Always
pair with a word or shape (colour is never the only signal).

| Hue | Meaning | Ink on canvas | Tint on canvas | Paper |
|---|---|---|---|---|
| daily | Today, the daily question | `#FFEFE4` | `#55303A` | `#F5DDE3` |
| play | games, quick | `#FF9C80` coral | `#5E2D2D` | `#F8DCD2` |
| deep | reflective, intimate | `#CDB4EA` plum | `#442A58` | `#E9DFF4` |
| memories | photographs, history | `#EEDFC9` cream | `#4D3B39` | `#F3EADC` |
| journey | growth, longer time | `#AFD3BD` sage | `#2F4A41` | `#DFEDE1` |
| talk | conversation | `#F4B8CB` rose | `#6A2C45` | `#F8DAE5` |
| shared | special, together | `#E4C9A9` champagne | `#55192F` | `#F2E5CE` |

Implemented in `AtchaHue` / `AtchaColors.hue(...)`. Gold stays reserved for
Atcha+.

### 5.3 Chat

Two tones for two people, both inside the palette, neither gender-coded:
**you** = a deep rose (`talk` ink on a wine fill) with ivory text; **your
partner** = warm paper (cream) with deep wine text. Both pass 4.5:1.

## 6. Surfaces (four, and only four)

1. **Canvas.** No box. Content sits on the background, separated by space and
   one-pixel rules. The default.
2. **Editorial surface.** Warm paper. For the one important thing on a screen.
3. **Functional surface.** A flat tonal block, no edge, no gradient. Forms,
   settings, metadata, selectors.
4. **Floating glass.** Navigation, floating controls, sheets, a live shared
   moment. It must feel special again.

Never: a card inside a card, a pill inside a card inside a card, a selected
capsule inside a navigation capsule, a bordered translucent rectangle as
decoration.

## 7. Typography

- **Serif (Fraunces):** greetings, the day's question, tab and page titles,
  relationship identity, memories and milestones, editorial heroes, the large
  numeral.
- **Sans (Inter):** navigation, labels, buttons, forms, games, filters,
  metadata, instructions, anything read quickly or in volume.
- The mode tells the user what kind of content it is. Do not switch by taste.
- Page titles are serif everywhere; sub-pages use the same title block.

## 8. Space

Scale: 4, 8, 12, 16, 24, 32, 40/48. Screen side margin 20 to 24. Card padding
20 to 24. Related items 12 to 16. Section gaps 32 to 40. A major editorial
break 48 or more. Make optical corrections where content demands them.

## 9. People, objects and photographs

| Use | For |
|---|---|
| **Real couple photographs** | memories, milestones, relationship profile, meaningful retrospectives |
| **The pair (Hilo and Selo)** | communication, reflection, playful prompts, Keşfet category art, empty states, selected recommendations |
| **Sculptural objects** | the Time Capsule, games, category identifiers, abstract concepts |

Around a photograph: neutral surfaces, no competing artwork. The photograph is
the hero.

## 10. Asset rules

- Every shipped asset must belong to this document. Generate broadly, curate
  hard: most candidates are rejected.
- Characters and objects are single cut-outs on transparency (WebP), one file
  for both themes unless lighting needs a variant. Scenes are cut-outs too.
- Size: a medallion 256 px, a hero 640 to 800 px wide, an empty state 480 px.
  Compress to roughly 20 to 60 KB each.
- No text, glyphs, logos or watermarks in the art. No malformed hands, faces or
  fingers. No AI artefacts at the edges.
- Functional icons (back, close, send, share, settings, search, bookmark,
  calendar) are system-style vector icons, never generated art.
- Provenance: sources live in `art_sources/`; the build is
  `tool/v109/art/` (see its README); licences in
  `lib/design/art/art_licenses.dart`.

## 11. Generation prompt system

All generation uses the shared prompt families below. Replace only the
bracketed parts. Never write an unrelated prompt for a single asset.

### 11.1 Locks (append to every prompt)

**CAMERA / LIGHTING LOCK**
> Soft key light from the upper left, warm white, low-contrast fill, no
> coloured rim light, no haze. Eye-level 50 mm camera, shallow depth of field.
> A small stop-motion puppet studio, photographed as a macro still.

**MATERIAL LOCK**
> Everything is handmade and matte: woven or knitted wool, felt, bouclé,
> corduroy, waxed canvas, matte clay, carved wood, rope, thread, a plain
> button. Visible stitches, seams, pegs, yarn rows and small honest
> imperfections (uneven stitching, fuzz, a tiny scuff). No gloss, no wet skin,
> no plastic, no chrome.

**COLOR RULES**
> Palette: deep wine, burgundy and blush, warm ivory, with exactly one accent
> hue per picture ([coral | plum | sage | rose | champagne]). Muted,
> low-saturation, warm. No neon, no rainbow.

**BACKGROUND RULE**
> A perfectly flat, plain [light warm grey `#D9D4D0`] background, nothing else:
> no floor, no horizon, no props, no text, no vignette, no hard cast shadow
> (a very soft short contact shadow only).

### 11.1b Keeping Hilo and Selo themselves (lessons from build 36)

- Generate in **one conversation** and ask for each new picture "in exactly the
  same style as the earlier portraits". Describe the anchor portrait by what is in
  it (for example "the portrait with the film camera and the instant photo");
  "the first portrait" is ambiguous in a long chat.
- Gemini drifts when each picture is built from the one before it: skin goes
  speckled, Selo's knitted brown hair turns into glossy black curls, a bow tie or
  an apron from one picture appears in the next. Re-state the identity
  every time (Selo: dark brown knitted-yarn curly crop made of visible yarn loops,
  small moustache and goatee, half-lidded relaxed eyes, navy knitted polo. Hilo:
  long curly caramel yarn hair with cream strands, freckles, a small gold hoop,
  plum camisole under a cream cardigan) and reject any picture that drifts.
- A fresh chat with only a text description gives different faces (dot eyes,
  smoother cartoon skin): never use one for the pair.
- Uploading reference files from this machine to the page was blocked, so
  consistency rests on the single long conversation. Of the 35 medallion
  pictures generated for build 36, 24 shipped (20 topics, 4 links); the rest were
  rejected for noise, drift or a wrong prop.

### 11.2 NEGATIVE PROMPT / STYLE EXCLUSIONS

> glossy 3D render, plastic, Pixar or Disney style, chibi, anime, Bitmoji,
> childish mascot, corporate flat vector people, photorealistic person,
> uncanny realism, skin pores, beauty retouching, lens flare, neon, rainbow,
> text, letters, logos, watermark, extra fingers, malformed hands, asymmetric
> eyes beyond a slight tilt, busy background, drop shadow, frame.

### 11.3 MASTER CHARACTER PROMPT

> A single handcrafted puppet character for an adult couples app:
> [Hilo | Selo, exactly as in the reference set]. Posture: [pose]. Expression:
> [expression]. Full body, centred, generous empty space around.
> [MATERIAL LOCK] [CAMERA / LIGHTING LOCK] [COLOR RULES] [BACKGROUND RULE]
> Avoid: [NEGATIVE PROMPT].

### 11.4 MASTER CHARACTER SCENE PROMPT

> The same two handcrafted puppet characters as the reference images, [A] and
> [B], [action in one sentence, e.g. sharing one blanket and looking at each
> other]. They keep exactly the same faces, hair, clothes and materials as the
> references. A tiny set: [one prop, maximum two]. Medium shot, head to knees.
> [MATERIAL LOCK] [CAMERA / LIGHTING LOCK] [COLOR RULES] [BACKGROUND RULE]
> Avoid: [NEGATIVE PROMPT].

### 11.5 MASTER OBJECT PROMPT

> One sculptural object, [object], on a flat plain background, large and
> centred. [Satin ruby-glass and pale cream material set, one accent hue]. Soft
> key light from the upper left, a soft short contact shadow. Calm,
> elegant, no text. [BACKGROUND RULE] Avoid: [NEGATIVE PROMPT].

### 11.6 MASTER CATEGORY ART PROMPT (medallions)

> A round portrait medallion crop of [character], head and shoulders, holding
> or beside [one symbolic prop for the category], on a flat [hue] ground. The
> character fills about 70 percent of the frame. [MATERIAL LOCK]
> [CAMERA / LIGHTING LOCK] [COLOR RULES with the category hue]
> Avoid: [NEGATIVE PROMPT].

### 11.7 MASTER EMPTY-STATE PROMPT

> [Character], [quiet action related to the missing content, e.g. holding an
> empty photo frame and smiling], full body, small in a generous frame, calm and
> hopeful, no sadness. [MATERIAL LOCK] [CAMERA / LIGHTING LOCK] [COLOR RULES]
> [BACKGROUND RULE] Avoid: [NEGATIVE PROMPT].

## 12. Photography rules

- Real couple photographs are shown full-bleed or in tight, even grids, with
  small corner radii (about 5 px) and a neutral (not burgundy) frame.
- Text over a photograph sits on a bottom scrim only, in white, with the date
  plate in dark glass.
- No decorative art next to a photograph. No filters on user photographs.
- Crops: faces stay in the upper two thirds; never crop through eyes.

## 13. Motion

Subtle and meaningful. A press sinks 2 to 3 percent; a selection morphs; a
reveal builds; a reaction pops once. Nothing decorative loops. Haptics only on
state changes (select, send, reveal).

## 14. What Atcha must never look like

- A glass-card catalogue where every rectangle has the same material.
- Velvet wallpaper or visible fabric texture behind text.
- A rainbow of category colours.
- AI luxury: chrome, gold leaf, light rays, sparkles.
- A dashboard of zeros.
- A gallery of unrelated generated pictures.
- A children's app, or a banking app.

## 15. The app icon (build 38)

The 37 icon (two portraits in two rings) held five ideas where an icon holds
one, and was replaced. The mark is the one that already is the tab bar's *Biz*
glyph and the avatars' overlap: **one ivory disc, one rose disc, the lens where
they meet in deep wine**, on the wine canvas with one soft light. No faces, no
outline, no text; it reads at 29 pt. Made by `tool/brand/make_pair_icon.py`,
fanned out by `tool/brand/make_icons.py` to iOS, Android (adaptive foreground =
the two discs in the safe area), the splash and the web icons. The characters
belong inside the app.

## 16. The pair in the margins (build 38)

See `docs/design/ATCHA_PAIR_PLACEMENT.md`: dead space only, one figure above the
fold, contact scenes only, one scene per 8-hour block, settle-on-scroll
(transform and opacity only, off under reduced motion), buttons flat.

## 17. 1.1: the pair after the owners (supersedes the likeness parts of §2.5 and §11.1b)

* **Who:** Hilo and Selo are drawn after the two people who own the app: Hilo has golden-copper wavy yarn hair, thin round gold glasses and freckles; Selo has dark brown curls, a wispy moustache and a light stubble, **no glasses**. Same hand-made carved-wood and wool-yarn puppet language as before; the faces never change between pictures.
* **Clothes change, faces do not.** Hilo: leggings, shorts, short skirts with bare legs, one-piece date dresses, open-back, halter and scoop-neck tops, gym sets; classic canvas high-tops, retro blue-and-white trainers, grey and brown sneakers (generic, never a visible brand). Selo: old money (white or light shirts **worn untucked**, polos, pleated trousers, blazers, loafers) and baggy basketball shorts with chunky trainers for sport. No long pink or plum skirts. No logos.
* **Poses vary on purpose** (kisses on the lips, cheek and forehead, hugs from behind, stroking and tugging hair, whispering in an ear, sharing earbuds, chasing, tickling, piggyback, dancing, sharing an umbrella, walking, looking at each other); the same pose is never reused for neighbouring placements.
* **The set (shipped):** 34 cut-out scenes (`assets/atcha/cast/love_*.webp`), 12 faces, 4 busts (two outfits), 39 round medallions that carry their own cream rim, round chips. Source and recipe: `docs/release-1.1/ATCHA_1.1_ASSET_SYSTEM.md`; import: `tool/v110/art/import_pair.py`.
* **Making more:** a **fresh chat every ~30 images** with the same 10 reference pictures (long chats make faces and eyes drift; Hilo's eyes must be open, calm and symmetric); flat `#00FF00` background; key and split with `docs/release-1.1/design-v2/tools/`.
* **Never over text.** Art and text never share pixels: `IllustratedPanel` (art / text-safe / CTA-safe regions, art yields on compact widths) is the rule for every illustrated card (`lib/design/components/illustrated_panel.dart`). Content readability beats character art.
* **Shape rule** (Keşfet): primary category = round medallion; content collection = rounded editorial rectangle (`EditorialTile`); deep experience = larger scene card on paper.
* **Motion:** characters do not bob. They enter once, settle with scroll (`LoveSettle`) and otherwise rest. See `docs/design/ATCHA_MOTION.md`.

## 18. 1.1 wave 2: more of Hilo and Selo, sweeter, with their jobs and their small culture (tool/v112/art)

The owner asked for many more scenes of **the same two characters**: hugs, kisses, bond-building; scenes for
their work (Hilo is a dentist, Selo a computer engineer); and the things they do together (film, cookies,
cooking, the couch, co-op games, coffee, small trips). Every existing file stays and stays in use; wave 2 only
adds `love_*` scenes (`assets/atcha/cast/`, the source cut-outs in `docs/release-1.1/design-v2/avatars/scene_*.webp`).

### 18.1 Identity cards (written from the pictures: `bust_*`, `face_*`, `avatar_*`, `love_*`, `medal_*`)

**Hilo (Hilal).** Long, voluminous curly-wavy wool-yarn hair, an orange-ginger copper base with honey and
light-gold streaks, softly off-centre with loose ringlets at the forehead, falling past the chest; **thin round
gold wire glasses** (large round lenses) that never come off, even asleep; large hazel-green eyes with lashes,
calm and symmetric when open; a light dusting of **freckles** over nose and cheeks, rosy blush, a small closed
gentle smile; warm light-olive carved-wood skin with a fine visible grain (never speckled, never glossy);
tall and slender. Ears are large and round and mostly under her hair; where one shows it carries two tiny
**silver studs** (helix and tragus), plus at most a thin silver bracelet or necklace: no other jewellery.

**Selo (Selman).** Short, dense **dark chocolate-brown corkscrew curls** made of visible yarn loops in a rounded
crop (a little warmth at the tips in the key light, never glossy black); thick, straight dark brows; dark brown
half-lidded, relaxed eyes; a **wispy thread moustache and a light chin stubble**; faint freckles and rosy
cheeks; the same warm olive wood skin; a round, soft face with prominent ears; **no glasses**; broader
shoulders. Clothes in wave 2 follow the owner's own style: cream or navy knit, polo or shirt **worn untucked**
(no belt), beige or brown trousers, brown sneakers; no bow tie, no jewellery.

**Both.** Hand-made carved-wood-and-yarn puppet language rendered with a soft warm key light from the upper
left; matte felt, knit and cotton clothes with visible weave; no outline; a flat chroma-green backdrop for
keying. Faces and hair never change between pictures; clothes and props do. Plain props only: a blank silver
laptop, plain mugs, controllers without marks, a cookie tray, a plush tooth, a dental mirror, a map, a camera.

### 18.2 The gate

Every candidate is viewed on a contact sheet next to the references (`tool/v112/art/gate_sheet.py`: Hilo and
Selo's busts and `face_*_love`, two close existing scenes, then the candidate whole and its heads at 2x) and is
accepted only if the two people are unmistakably the same two characters: hair colour, curl and volume,
glasses, freckles, moustache and stubble, face shape and proportions, eyes, skin grain, material, light and a
flat green backdrop that keys cleanly. Rejected for drift: stringy or redder hair, glossy skin, a new nose, a bow
tie, extra jewellery, faces hidden so that the likeness cannot be confirmed, a pose that is too revealing.
The source is the owner's ChatGPT conversation that holds the ten approved reference pictures; two scenes per
image on flat `#00FF00`. The full log (accepted and rejected, with reasons) is `tool/v112/art/LOG.md`; the
repeatable import is `tool/v112/art/import_new.py` with `manifest.json`.

### 18.3 What the import changes compared with 1.1's `import_pair.py`

* A stricter `clean`: the 1.1 `finish.clean` cut the alpha of cream and white clothing by up to 20 % at its rim
  (it read the pale fabric as green spill), which showed as a translucent grey halo on the dark theme. wave 2
  limits that step to hair tips (blue far below green).
* `warm_rim`: the green backdrop lights the edge of pale clothes and shoes; after keying that is a lilac or
  green rim. The rim keeps its own lightness but takes its colour (Lab a and b) from the nearest pixel deeper
  in the figure; dark hair tips that turned brick-red are pulled back to the hair's brown.
* Size: standing scenes 640 px tall, resting scenes at most 860 wide and 720 tall, the 18 px padding and the
  baked soft contact shadow as in 1.1; WebP quality stepped down until the file is at most 150 KB and the long side
  at most 900 px.

### 18.4 The set (what shipped)

Twenty scenes were generated (ten ChatGPT images, two scenes each); eighteen passed the gate, two were
rejected (18.5) and one of those was re-rolled and passed. All eighteen are keyed, cleaned and shipped as
transparent WebP, 289 to 733 px wide, at most 756 px tall, 51 to 108 KB each (1.5 MB in all); the full-size
cut-outs without the shadow are in `docs/release-1.1/design-v2/avatars/scene_<name>.webp`.

| Scene (`AtchaLove`) | Shows | Kind | Where it lives |
|---|---|---|---|
| `hugtight` | tight front hug, her cheek on his chest, eyes closed | standing | `dayDone`, `matched`, `capsule`, topics: onarim, romantik |
| `hugup` | he lifts her, faces close, laughing | standing | `dayDone`, `matched`, `postcard` |
| `foreheads` | cross-legged on a rug, forehead to forehead, hands held | rests | `dayDone`, `capsule` |
| `handkiss` | he kisses the back of her hand | standing | `matched`, `capsule`, romantik |
| `handhold` | she leads him by the hand toward you, laughing | standing | `dayDone`, `postcard`, tatil |
| `cheekwork` | she kisses his cheek while he types at the desk | rests | `career` |
| `sidework` | side by side, his laptop, her textbook, fingertips meet | rests | `career`, iletisim |
| `couchsleep` | asleep on the sofa under a blanket, a book fallen | rests | `capsule`, `together`, huzur |
| `bedcoffee` | morning coffee in bed, her head on his shoulder | rests | `capsule`, `postcard`, gunluk |
| `cookies` | baking, flour on her nose, he brings the tray | standing | `together`, yemek |
| `cookdinner` | chopping vegetables, he feeds her a tomato slice | standing | `together`, yemek |
| `coop` | co-op game on the sofa, two plain controllers, high-five | rests | `matched`, oyun |
| `filmnight` | film night: blanket, popcorn, she feeds him a piece | rests | `together`, `postcard`, hafta_sonu |
| `trip` | a small trip: map, suitcase, camera | standing | `postcard`, `together`, tatil |
| `twirl` | dancing in the kitchen, a wooden spoon for a microphone | standing | `matched`, `postcard`, oyun |
| `dentist` | Hilo checks his smile: white coat, loupes, mirror, plush tooth | standing | `career` |
| `codeproud` | Selo shows abstract code, her chin on his shoulder | rests | `career` |
| `cookiegift` | he brings her a cookie while she studies | rests | `career`, work-life |

Helpers (`lib/design/art/love.dart`, additive): new spots `dayDone`, `matched`, `capsule`, `postcard`, `career`
and `together`, appended after `today` so every older spot keeps its index and its scene; `loveForTopic(id, salt:)`
returns a topic's own scene (or null: the topic keeps its medallion).

### 18.5 Rejected, and why

`softkiss` (first try): Hilo's hair drifted (redder, stringy, waist-length), both faces hidden by the kiss, a micro-skirt
in a bent pose. `cookdinner` (first try): the faces were right, but the kitchen island ran off the sheet edge. The
re-roll of that one passed (`cookdinner`). `softkiss` is not shipped; it needs a re-roll in a fresh chat with the ten
reference pictures (the long chat had begun to stretch Hilo's hair). The last re-roll request (a bench kiss and a
shoulder rub) never finished: the chat stayed at "99 %". See `tool/v112/art/LOG.md` for every verdict.

