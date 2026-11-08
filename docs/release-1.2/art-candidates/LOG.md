# 1.2 art candidates — Hilo & Selo scenes for the new families and Yanımda

**Not integrated.** The owner's rule: a new scene ships only after the owner confirms it matches the existing
characters. Until then the app uses existing accepted scenes (`lib/design/art/love.dart`: Bize Göre →
`handhold`, Fark Ettim → `handkiss`, Merdiven → `foreheads`, Yanımda → `hugtight` / `couchsleep` / `foreheads`).

Source: Gemini, the existing chat "Wood and Yarn Puppet Scenes" (which holds the reference pictures), 8 Nov 2026,
2048 px squares on flat green (raw files kept outside the repo, like the 1.1 sheets). Keyed with the 1.1 pipeline (`tool/v112/art/import_new.py`: `key_green`, `clean`,
`finish_crop`, WebP ≤ 150 KB, ≤ 900 px). `contact_sheet_wine.jpg` shows all four on the app's wine background.

| file | for | scene | likeness | notes |
|---|---|---|---|---|
| `yanimda_blanket.webp` | Yanımda topic stage | on a sofa after a tiring day, he wraps a knitted blanket round her shoulders, her head on his shoulder, eyes closed | same faces: copper curls, thin round gold glasses, freckles; dark yarn curls, moustache, stubble, no glasses | **check:** whether his light-blue shirt reads as tucked (owner rule: never tucked). Resting scene (brings its sofa). |
| `bizegore_pinky.webp` | Bize Göre | standing side by side reading one handwritten card he holds, she points at it, little fingers hooked | same faces | **check:** his cream polo hem sits at the waistband. Card carries scribbles, no legible words. Standing scene. |
| `farkettim_cake.webp` | Fark Ettim | he slices a cake he baked at a small wooden counter, she hugs him from behind, cheek on his shoulder, admiring | same faces; silver hoop | shirt untucked ✔. Resting scene (brings its counter). |
| `merdiven_steps.webp` | Merdiven | sitting together on the third of five wooden steps, knees touching, she holds a mug, a paper lantern on the top step | same faces | Resting scene (brings its stairs). |

To integrate once accepted: copy as `assets/atcha/cast/love_<name>.webp` with the soft contact shadow
(`import_new.py` steps 5–6), add the enum rows to `lib/design/art/love.dart` (width/height from the file,
`rests: true` for the sofa, counter and stairs scenes), then point `loveForGame` (`bize_gore`, `fark_ettim`,
`merdiven`) and `_topicLooks['yanimda']` / `loveForTopic('yanimda')` at them, and refresh the goldens.
