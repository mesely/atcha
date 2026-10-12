# Assets: sources, licenses and attribution

Every image, animation and illustration the app ships, where it came from
and under which terms. The Dart API lives in `lib/design/art/` (import
`package:atcha/design/art/art.dart`); see "Using the library" below.

Stock photography is not used: image hosts are blocked by the network policy,
and the user's own photos carry the memories surfaces. Imagery comes from three
sources:

| Source | Where | License | Count |
|---|---|---|---|
| Microsoft Fluent Emoji, 3D style | `assets/art/objects/*.png` | MIT | 99 |
| ~~Google Noto Emoji Animation (Lottie)~~ | removed in 1.0.7 (unused; reactions draw the Fluent 3D objects) | — | 0 |
| Original ATCHA illustrations (two-circle motif) | `assets/art/scenes/*.svg`, `assets/art/textures/grain.png` | Project-owned | 26 + 1 |

Both third-party licenses are registered in the app's license registry by
`registerArtLicenses()` (called from `lib/main.dart`), so they appear on the
in-app licenses page.

## Using the library

- **3D objects:** `ArtObject(AtchaObject.camera, size: 96)` draws the object
  on a soft glow disc with a slight tilt and a contact shadow. Pick objects
  through the mappings so the same thing always gets the same object:
  `AtchaObject.forArtKey(idea.art)`, `forPack(packId)`, `forGameType(id)`,
  `forDateKind(date.kind)`, `forGuideCategory(c)`, `forDailyKind(k)`,
  `forReaction(kind)`. Unknown ids fall back to a neutral object. Use one to
  three per view.
- **Animations:** `AtchaLottie(AtchaAnimation.forReaction(kind), size: 40)`.
  Under reduced motion it shows the matching 3D object instead.
- **Illustrations:** `AtchaScene(AtchaIllustration.emptyMemories, width: 240)`;
  `AtchaScene.precache(...)` loads one ahead of time.
- **Reveal motif:** `AtchaRevealMotif(progress: t)` paints the two circles
  meeting (drive `t` with an animation; show `1` under reduced motion), or
  stack the SVG layers yourself with `AtchaMotifLayers`.
- **Grain:** `Positioned.fill(child: AtchaGrain())` over a large wine area.
- Every widget is excluded from semantics unless given a `semanticLabel`.
- Colors default to `ArtPalette` (the wine palette hexes) and are plain
  parameters, so they can be rewired to the design-system tokens.

### Mappings

Ids are matched case-insensitively, ignoring `_`, `-` and spaces.

| Helper | Id → object | Fallback |
|---|---|---|
| `forArtKey` | coffee → hotBeverage, tea → teacup, breakfast → croissant, cooking → cooking, pizza → pizza, dessert → shortcake, wine → wineGlass, picnic → basket, sunset → sunrise, stars → telescope, moon → crescentMoon, beach → beachUmbrella, mountain → mountain, forest → evergreenTree, bike → bicycle, walk → hikingBoot, train → locomotive, car → automobile, map → worldMap, museum → classicalBuilding, theatre → performingArts, theater → performingArts, film → popcorn, music → headphone, dance → mirrorBall, book → openBook, letter → loveLetter, camera → camera, plant → pottedPlant, candle → candle, boardgame → gameDie, puzzle → puzzlePiece, sport → tennis, bath → bathtub, videocall → laptop, gift → wrappedGift, balloon → balloon, sparkles → sparkles, home → houseWithGarden, tent → tent, flower → tulip, palette → artistPalette, market → shoppingBags | sparkles |
| `forPack` | gunluk → sun, eglenceli → partyPopper, romantik → rose, anilar → framedPicture, derin → waterWave, iletisim → speechBalloon, birlikte_yasam → oldKey, sosyal_hayat → clinkingGlasses, uzak_mesafe → airplane, gelecek → seedling, para → coin, aile → teapot, kariyer → briefcase, evlilik → ring, kiskanclik → eyes, flortoz → kissMark | thoughtBalloon |
| `forGameType` | predict → crystalBall, who_more → peopleHugging, would_you_rather → balanceScale, this_or_that → highVoltage, what_would_you_do → compass, red_green → redFlag, guess → magnifyingGlass | gameDie |
| `forDateKind` | birthday → birthdayCake, anniversary → heartWithRibbon, first_date → heartWithArrow, moving → package, move → package, moving_day → package, custom → spiralCalendar | spiralCalendar |
| `forGuideCategory` | conversation → couchAndLamp, appreciation → bouquet, communication → speechBalloon, trust → anchor, repair → sewingNeedle, ritual → candle | speechBalloon |
| `forDailyKind` | question → thoughtBalloon, prediction → crystalBall, predict → crystalBall, would_you_rather → balanceScale, wyr → balanceScale, check_in → sunBehindCloud, memory → framedPicture, memory_prompt → framedPicture, challenge → bullseye, tiny_challenge → bullseye, conversation → couchAndLamp, conversation_prompt → couchAndLamp | thoughtBalloon |
| `forReaction` | heart → redHeart, me_too → raisingHands, didnt_know → faceWithOpenMouth, lets_talk → speechBalloon | redHeart |

## 1. Microsoft Fluent Emoji (3D objects), MIT

Source: https://github.com/microsoft/fluentui-emoji (folder `assets/<Name>/3D/`). The 256 px
PNGs are the originals, losslessly recompressed (pixel-identical). Two files
are derivatives, recolored by a hue shift: `green_flag.png` (from Triangular
flag) and `check_mark.png` (from Check mark).

Attribution for every file in the table: "Fluent Emoji © Microsoft
Corporation, MIT License".

| File | Enum | Fluent name | Source URL |
|---|---|---|---|
| `hot_beverage.png` | `hotBeverage` | Hot beverage | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Hot%20beverage/3D/hot_beverage_3d.png) |
| `teacup.png` | `teacup` | Teacup without handle | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Teacup%20without%20handle/3D/teacup_without_handle_3d.png) |
| `croissant.png` | `croissant` | Croissant | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Croissant/3D/croissant_3d.png) |
| `cooking.png` | `cooking` | Cooking | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Cooking/3D/cooking_3d.png) |
| `pizza.png` | `pizza` | Pizza | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Pizza/3D/pizza_3d.png) |
| `shortcake.png` | `shortcake` | Shortcake | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Shortcake/3D/shortcake_3d.png) |
| `wine_glass.png` | `wineGlass` | Wine glass | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Wine%20glass/3D/wine_glass_3d.png) |
| `basket.png` | `basket` | Basket | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Basket/3D/basket_3d.png) |
| `sunrise.png` | `sunrise` | Sunrise | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Sunrise/3D/sunrise_3d.png) |
| `telescope.png` | `telescope` | Telescope | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Telescope/3D/telescope_3d.png) |
| `crescent_moon.png` | `crescentMoon` | Crescent moon | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Crescent%20moon/3D/crescent_moon_3d.png) |
| `beach_umbrella.png` | `beachUmbrella` | Beach with umbrella | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Beach%20with%20umbrella/3D/beach_with_umbrella_3d.png) |
| `mountain.png` | `mountain` | Snow-capped mountain | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Snow-capped%20mountain/3D/snow-capped_mountain_3d.png) |
| `evergreen_tree.png` | `evergreenTree` | Evergreen tree | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Evergreen%20tree/3D/evergreen_tree_3d.png) |
| `bicycle.png` | `bicycle` | Bicycle | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Bicycle/3D/bicycle_3d.png) |
| `hiking_boot.png` | `hikingBoot` | Hiking boot | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Hiking%20boot/3D/hiking_boot_3d.png) |
| `locomotive.png` | `locomotive` | Locomotive | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Locomotive/3D/locomotive_3d.png) |
| `automobile.png` | `automobile` | Automobile | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Automobile/3D/automobile_3d.png) |
| `world_map.png` | `worldMap` | World map | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/World%20map/3D/world_map_3d.png) |
| `classical_building.png` | `classicalBuilding` | Classical building | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Classical%20building/3D/classical_building_3d.png) |
| `performing_arts.png` | `performingArts` | Performing arts | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Performing%20arts/3D/performing_arts_3d.png) |
| `popcorn.png` | `popcorn` | Popcorn | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Popcorn/3D/popcorn_3d.png) |
| `headphone.png` | `headphone` | Headphone | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Headphone/3D/headphone_3d.png) |
| `mirror_ball.png` | `mirrorBall` | Mirror ball | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Mirror%20ball/3D/mirror_ball_3d.png) |
| `open_book.png` | `openBook` | Open book | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Open%20book/3D/open_book_3d.png) |
| `love_letter.png` | `loveLetter` | Love letter | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Love%20letter/3D/love_letter_3d.png) |
| `camera.png` | `camera` | Camera | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Camera/3D/camera_3d.png) |
| `potted_plant.png` | `pottedPlant` | Potted plant | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Potted%20plant/3D/potted_plant_3d.png) |
| `candle.png` | `candle` | Candle | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Candle/3D/candle_3d.png) |
| `game_die.png` | `gameDie` | Game die | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Game%20die/3D/game_die_3d.png) |
| `puzzle_piece.png` | `puzzlePiece` | Puzzle piece | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Puzzle%20piece/3D/puzzle_piece_3d.png) |
| `tennis.png` | `tennis` | Tennis | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Tennis/3D/tennis_3d.png) |
| `bathtub.png` | `bathtub` | Bathtub | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Bathtub/3D/bathtub_3d.png) |
| `laptop.png` | `laptop` | Laptop | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Laptop/3D/laptop_3d.png) |
| `wrapped_gift.png` | `wrappedGift` | Wrapped gift | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Wrapped%20gift/3D/wrapped_gift_3d.png) |
| `balloon.png` | `balloon` | Balloon | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Balloon/3D/balloon_3d.png) |
| `sparkles.png` | `sparkles` | Sparkles | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Sparkles/3D/sparkles_3d.png) |
| `house_with_garden.png` | `houseWithGarden` | House with garden | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/House%20with%20garden/3D/house_with_garden_3d.png) |
| `tent.png` | `tent` | Tent | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Tent/3D/tent_3d.png) |
| `tulip.png` | `tulip` | Tulip | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Tulip/3D/tulip_3d.png) |
| `artist_palette.png` | `artistPalette` | Artist palette | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Artist%20palette/3D/artist_palette_3d.png) |
| `shopping_bags.png` | `shoppingBags` | Shopping bags | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Shopping%20bags/3D/shopping_bags_3d.png) |
| `crystal_ball.png` | `crystalBall` | Crystal ball | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Crystal%20ball/3D/crystal_ball_3d.png) |
| `people_hugging.png` | `peopleHugging` | People hugging | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/People%20hugging/3D/people_hugging_3d.png) |
| `balance_scale.png` | `balanceScale` | Balance scale | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Balance%20scale/3D/balance_scale_3d.png) |
| `high_voltage.png` | `highVoltage` | High voltage | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/High%20voltage/3D/high_voltage_3d.png) |
| `compass.png` | `compass` | Compass | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Compass/3D/compass_3d.png) |
| `red_flag.png` | `redFlag` | Triangular flag | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Triangular%20flag/3D/triangular_flag_3d.png) |
| `green_flag.png` | `greenFlag` | Triangular flag (recolored: hue-shifted from red to green) | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Triangular%20flag/3D/triangular_flag_3d.png) |
| `magnifying_glass.png` | `magnifyingGlass` | Magnifying glass tilted left | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Magnifying%20glass%20tilted%20left/3D/magnifying_glass_tilted_left_3d.png) |
| `sun.png` | `sun` | Sun | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Sun/3D/sun_3d.png) |
| `party_popper.png` | `partyPopper` | Party popper | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Party%20popper/3D/party_popper_3d.png) |
| `rose.png` | `rose` | Rose | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Rose/3D/rose_3d.png) |
| `framed_picture.png` | `framedPicture` | Framed picture | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Framed%20picture/3D/framed_picture_3d.png) |
| `water_wave.png` | `waterWave` | Water wave | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Water%20wave/3D/water_wave_3d.png) |
| `speech_balloon.png` | `speechBalloon` | Speech balloon | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Speech%20balloon/3D/speech_balloon_3d.png) |
| `old_key.png` | `oldKey` | Old key | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Old%20key/3D/old_key_3d.png) |
| `clinking_glasses.png` | `clinkingGlasses` | Clinking glasses | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Clinking%20glasses/3D/clinking_glasses_3d.png) |
| `airplane.png` | `airplane` | Airplane | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Airplane/3D/airplane_3d.png) |
| `seedling.png` | `seedling` | Seedling | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Seedling/3D/seedling_3d.png) |
| `coin.png` | `coin` | Coin | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Coin/3D/coin_3d.png) |
| `teapot.png` | `teapot` | Teapot | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Teapot/3D/teapot_3d.png) |
| `briefcase.png` | `briefcase` | Briefcase | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Briefcase/3D/briefcase_3d.png) |
| `ring.png` | `ring` | Ring | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Ring/3D/ring_3d.png) |
| `eyes.png` | `eyes` | Eyes | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Eyes/3D/eyes_3d.png) |
| `kiss_mark.png` | `kissMark` | Kiss mark | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Kiss%20mark/3D/kiss_mark_3d.png) |
| `couch_and_lamp.png` | `couchAndLamp` | Couch and lamp | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Couch%20and%20lamp/3D/couch_and_lamp_3d.png) |
| `bouquet.png` | `bouquet` | Bouquet | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Bouquet/3D/bouquet_3d.png) |
| `anchor.png` | `anchor` | Anchor | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Anchor/3D/anchor_3d.png) |
| `sewing_needle.png` | `sewingNeedle` | Sewing needle | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Sewing%20needle/3D/sewing_needle_3d.png) |
| `birthday_cake.png` | `birthdayCake` | Birthday cake | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Birthday%20cake/3D/birthday_cake_3d.png) |
| `heart_with_ribbon.png` | `heartWithRibbon` | Heart with ribbon | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Heart%20with%20ribbon/3D/heart_with_ribbon_3d.png) |
| `heart_with_arrow.png` | `heartWithArrow` | Heart with arrow | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Heart%20with%20arrow/3D/heart_with_arrow_3d.png) |
| `package.png` | `package` | Package | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Package/3D/package_3d.png) |
| `spiral_calendar.png` | `spiralCalendar` | Spiral calendar | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Spiral%20calendar/3D/spiral_calendar_3d.png) |
| `red_heart.png` | `redHeart` | Red heart | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Red%20heart/3D/red_heart_3d.png) |
| `raising_hands.png` | `raisingHands` | Raising hands | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Raising%20hands/Default/3D/raising_hands_3d_default.png) |
| `face_with_open_mouth.png` | `faceWithOpenMouth` | Face with open mouth | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Face%20with%20open%20mouth/3D/face_with_open_mouth_3d.png) |
| `thought_balloon.png` | `thoughtBalloon` | Thought balloon | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Thought%20balloon/3D/thought_balloon_3d.png) |
| `sun_behind_cloud.png` | `sunBehindCloud` | Sun behind small cloud | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Sun%20behind%20small%20cloud/3D/sun_behind_small_cloud_3d.png) |
| `bullseye.png` | `bullseye` | Bullseye | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Bullseye/3D/bullseye_3d.png) |
| `crown.png` | `crown` | Crown | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Crown/3D/crown_3d.png) |
| `gem_stone.png` | `gemStone` | Gem stone | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Gem%20stone/3D/gem_stone_3d.png) |
| `envelope.png` | `envelope` | Envelope | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Envelope/3D/envelope_3d.png) |
| `bookmark.png` | `bookmark` | Bookmark | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Bookmark/3D/bookmark_3d.png) |
| `glowing_star.png` | `glowingStar` | Glowing star | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Glowing%20star/3D/glowing_star_3d.png) |
| `hourglass.png` | `hourglass` | Hourglass not done | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Hourglass%20not%20done/3D/hourglass_not_done_3d.png) |
| `locked.png` | `locked` | Locked | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Locked/3D/locked_3d.png) |
| `locked_with_key.png` | `lockedWithKey` | Locked with key | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Locked%20with%20key/3D/locked_with_key_3d.png) |
| `link.png` | `link` | Link | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Link/3D/link_3d.png) |
| `bottle_with_popping_cork.png` | `bottleWithPoppingCork` | Bottle with popping cork | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Bottle%20with%20popping%20cork/3D/bottle_with_popping_cork_3d.png) |
| `light_bulb.png` | `lightBulb` | Light bulb | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Light%20bulb/3D/light_bulb_3d.png) |
| `satellite_antenna.png` | `satelliteAntenna` | Satellite antenna | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Satellite%20antenna/3D/satellite_antenna_3d.png) |
| `check_mark.png` | `checkMark` | Check mark (recolored: hue-shifted from purple to sage) | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Check%20mark/3D/check_mark_3d.png) |
| `smiling_face_with_hearts.png` | `smilingFaceWithHearts` | Smiling face with hearts | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Smiling%20face%20with%20hearts/3D/smiling_face_with_hearts_3d.png) |
| `thinking_face.png` | `thinkingFace` | Thinking face | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Thinking%20face/3D/thinking_face_3d.png) |
| `hugging_face.png` | `huggingFace` | Hugging face | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Hugging%20face/3D/hugging_face_3d.png) |
| `clapping_hands.png` | `clappingHands` | Clapping hands | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Clapping%20hands/Default/3D/clapping_hands_3d_default.png) |
| `fire.png` | `fire` | Fire | [png](https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Fire/3D/fire_3d.png) |

### MIT license text (Fluent Emoji)

```
MIT License

Copyright (c) Microsoft Corporation.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE
```

## 2. Google Noto Emoji Animation (Lottie), CC BY 4.0

Source: https://googlefonts.github.io/noto-emoji-animation/, downloaded from
`https://fonts.gstatic.com/s/e/notoemoji/latest/<codepoint>/lottie.json`. The
files are used unmodified (byte-identical to the download).

Attribution (required): "Animated emoji: Noto Emoji Animation by Google,
licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)."
It is shown on the in-app licenses page and repeated here.

| File | Enum | Emoji | Codepoint | Source URL | Reduced-motion stand-in |
|---|---|---|---|---|---|
| `heart.json` | `heart` | ❤️ | `2764_fe0f` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/2764_fe0f/lottie.json) | `AtchaObject.redHeart` |
| `sparkles.json` | `sparkles` | ✨ | `2728` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/2728/lottie.json) | `AtchaObject.sparkles` |
| `party_popper.json` | `partyPopper` | 🎉 | `1f389` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f389/lottie.json) | `AtchaObject.partyPopper` |
| `smiling_hearts.json` | `smilingHearts` | 🥰 | `1f970` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f970/lottie.json) | `AtchaObject.smilingFaceWithHearts` |
| `open_mouth.json` | `openMouth` | 😮 | `1f62e` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f62e/lottie.json) | `AtchaObject.faceWithOpenMouth` |
| `thinking.json` | `thinking` | 🤔 | `1f914` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f914/lottie.json) | `AtchaObject.thinkingFace` |
| `speech_balloon.json` | `speechBalloon` | 💬 | `1f4ac` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f4ac/lottie.json) | `AtchaObject.speechBalloon` |
| `clapping.json` | `clapping` | 👏 | `1f44f` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f44f/lottie.json) | `AtchaObject.clappingHands` |
| `fire.json` | `fire` | 🔥 | `1f525` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f525/lottie.json) | `AtchaObject.fire` |
| `hugging.json` | `hugging` | 🤗 | `1f917` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f917/lottie.json) | `AtchaObject.huggingFace` |
| `hourglass.json` | `hourglass` | ⏳ | `23f3` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/23f3/lottie.json) | `AtchaObject.hourglass` |
| `raising_hands.json` | `raisingHands` | 🙌 | `1f64c` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f64c/lottie.json) | `AtchaObject.raisingHands` |
| `love_letter.json` | `loveLetter` | 💌 | `1f48c` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f48c/lottie.json) | `AtchaObject.loveLetter` |
| `glowing_star.json` | `glowingStar` | 🌟 | `1f31f` | [json](https://fonts.gstatic.com/s/e/notoemoji/latest/1f31f/lottie.json) | `AtchaObject.glowingStar` |

## 3. Original ATCHA illustrations, project-owned

Made for ATCHA in this repository; ATCHA owns them and they need no
attribution. They build on the brand mark, two overlapping circles (the two
partners): you as a filled ivory circle on the left, your partner as a dusty
rose ring on the right, and the overlap "lens" as the shape of "us". Orbits
and arcs mean progress; paper cards sit on wine with warm shadows; light is
soft radial glow, never flat fills.

The SVGs are generated by `assets/art/src/scenes.py` (helpers in
`assets/art/src/motif.py`; `assets/art/src/` is not bundled). They use only
gradients, clip paths and group opacity, the subset flutter_svg renders
faithfully (no filters, masks or patterns). Backgrounds are transparent and
drawn for the wine world.

| File | Enum | Size | What it shows |
|---|---|---|---|
| `scenes/mark_ivory.svg` | `markIvory` | 120×80 | Brand mark, ivory with a rose lens (on wine) |
| `scenes/mark_rose.svg` | `markRose` | 120×80 | Brand mark, rose with an ivory lens (on wine) |
| `scenes/mark_wine.svg` | `markWine` | 120×80 | Brand mark, dark wine (on ivory paper) |
| `scenes/onboarding_daily.svg` | `onboardingDaily` | 360×320 | Onboarding 1: two of you, one question a day |
| `scenes/onboarding_sealed.svg` | `onboardingSealed` | 360×320 | Onboarding 2: answer privately, it stays sealed |
| `scenes/onboarding_reveal.svg` | `onboardingReveal` | 360×320 | Onboarding 3: reveal together |
| `scenes/onboarding_story.svg` | `onboardingStory` | 360×320 | Onboarding 4: your story grows |
| `scenes/connect.svg` | `connect` | 360×300 | Pairing: two circles, a bridge, an invite code |
| `scenes/connected.svg` | `connected` | 360×300 | Connected celebration |
| `scenes/paywall_hero.svg` | `paywallHero` | 360×280 | Paywall hero in champagne |
| `scenes/reveal_glow.svg` | `revealGlow` | 320×200 | Reveal layer: champagne glow |
| `scenes/reveal_you.svg` | `revealYou` | 320×200 | Reveal layer: you (ivory circle, final position) |
| `scenes/reveal_partner.svg` | `revealPartner` | 320×200 | Reveal layer: partner (rose ring, final position) |
| `scenes/reveal_lens.svg` | `revealLens` | 320×200 | Reveal layer: the overlap lens |
| `scenes/empty_memories.svg` | `emptyMemories` | 240×180 | Empty: no memories yet |
| `scenes/empty_dates.svg` | `emptyDates` | 240×180 | Empty: no important dates |
| `scenes/empty_saved_ideas.svg` | `emptySavedIdeas` | 240×180 | Empty: no saved date ideas |
| `scenes/empty_saved_answers.svg` | `emptySavedAnswers` | 240×180 | Empty: no saved answers |
| `scenes/empty_history.svg` | `emptyHistory` | 240×180 | Empty: no history yet |
| `scenes/empty_games.svg` | `emptyGames` | 240×180 | Empty: no games in progress |
| `scenes/offline.svg` | `offline` | 240×180 | Offline |
| `scenes/error.svg` | `error` | 240×180 | Generic error (gentle, never alarming) |
| `scenes/no_results.svg` | `noResults` | 240×180 | Search: no results |
| `scenes/bg_orbits.svg` | `bgOrbits` | 400×400 | Background: quiet orbits behind a hero |
| `scenes/bg_lens_glow.svg` | `bgLensGlow` | 400×400 | Background: two overlapping pools of light |
| `scenes/bg_hero_glow.svg` | `bgHeroGlow` | 400×500 | Background: top-weighted warm glow for a hero stage |
| `textures/grain.png` | `AtchaGrain` | 128×128 tile | Film grain, light and dark specks (seeded noise) |

## Adding more

**A Fluent 3D object**

1. Find the folder name: Unicode CLDR names in sentence case, e.g. `Hot
   beverage`. Skin-tone emoji keep their default under `Default/3D/`.
2. Download
   `https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/<Name>/3D/<snake_name>_3d.png`
   (or `.../<Name>/Default/3D/<snake_name>_3d_default.png`); check that it
   returns 200 and look at it on wine. Avoid childish or cliché picks.
3. Save it as `assets/art/objects/<stem>.png` (snake case, no `_3d`).
   Lossless recompression (oxipng) is fine; resizing is not needed.
4. Add an `AtchaObject` value with that stem, map it in the relevant helper,
   and add a row to the table above.
5. `flutter test test/design/art` checks that the file exists, loads, and
   that no file is left without an enum value. Update the gallery golden
   with `--update-goldens` and look at it.

**A Noto animation**

1. Pick a codepoint on https://googlefonts.github.io/noto-emoji-animation/
   and download `https://fonts.gstatic.com/s/e/notoemoji/latest/<codepoint>/lottie.json`.
2. Save it unmodified as `assets/art/lottie/<stem>.json`, add an
   `AtchaAnimation` value with a 3D-object stand-in, list it in
   `notoEmojiAnimationAttribution` (`lib/design/art/art_licenses.dart`) and
   add a row above.

**An original illustration**

1. Add a function decorated with `@scene(name, w, h)` to
   `assets/art/src/scenes.py`, built from the helpers in `motif.py`.
2. Run `python3 -B assets/art/src/scenes.py <name>` and render the SVG to
   PNG to look at it (for example with `@resvg/resvg-js` from npm), then in
   Flutter through the gallery golden. Keep to gradients, clip paths and
   opacity: the asset test rejects filters and masks.
3. Add an `AtchaIllustration` value with the same size and a row above.

**Never** add stock photos, images from unlicensed sources, or files whose
license requires terms the app cannot meet (for example share-alike or
non-commercial).
