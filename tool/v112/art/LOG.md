# Avatar art, wave 2 ("v112"): likeness-gate log

Source: ChatGPT, the conversation "Create Medallion Grid Image" (the one that holds the ten approved
reference pictures of Hilo and Selo as attachments), prompts of the form "two separate full-body scenes
side by side on flat #00FF00". Images are 1254 px squares, two scenes per image.

Gate: every candidate is viewed next to the references (contact sheet: `bust_hilo`, `bust_selo`,
`face_*_love`, and the two closest existing `love_*` scenes) and accepted only if the two people are
unmistakably the same two characters: Hilo's golden-copper wavy yarn curls, thin round gold glasses,
freckles, rosy blush, green-hazel eyes; Selo's dark chocolate yarn corkscrew curls, thick brows,
dark half-lidded eyes, wispy moustache and light stubble, no glasses; same carved-wood skin grain,
same warm soft light, flat chroma-green backdrop that keys cleanly.

Format: `sheet | scene | verdict | why`

A_hug | hugtight (tight front hug, cheek on his chest, eyes closed) | ACCEPT | Hilo: golden-copper curls, thin round gold glasses, freckles; Selo: dark yarn curls, moustache, stubble, no glasses; same wood-grain skin and soft light as bust_hilo / bust_selo. Cream polo untucked, no belt.
A_hug | hugup (he lifts her, noses almost touching) | ACCEPT | Same faces; her legs fold a little oddly behind his arm but read as a lift; clean key.
B_work | cheekwork (she kisses his cheek, he types at a desk) | ACCEPT | Same faces; plain blank laptop, no logo; mug, desk and chair are generic. Resting scene (brings its table).
B_work | sidework (side by side, her textbook, his laptop, fingertips touching) | ACCEPT | Same faces; helix and tragus studs visible in her ear, a thin silver bracelet; reddish tint on the far hair tips of Selo comes from the green spill, judged within the reference's warm-brown hair.
C_hand | handkiss (he kisses the back of her hand, she touches her chest) | ACCEPT | Same faces (his moustache is mostly behind her hand, but hair, brows, stubble and skin match); short ivory minimal dress, white canvas high-tops. Her hair was cut by the left edge of the sheet and had olive-yellow tips from the backdrop: the tips were tuned in `green_hair` (import_new.py).
C_hand | handhold (she leads him by the hand toward the viewer, laughing) | ACCEPT | Same faces; cream linen shirt untucked, grey crop top, denim shorts, blue-and-white retro trainers (three-stripe look as in the existing backhug/picnic, no wordmark).
D_kiss | softkiss (lip kiss, he on a stool, she bends over cupping his face) | REJECT | Drift: Hilo's hair came out redder, longer (to the waist) and stringy instead of the voluminous golden-copper curls with honey streaks; both faces are mostly hidden by the kiss so the likeness cannot be confirmed (Selo's moustache invisible); a very short denim mini in a bent pose is too revealing for the app. Re-roll in a sideways bench pose with shorts.
D_kiss | foreheads (cross-legged on a rug, foreheads touching, hands held) | ACCEPT | Same faces; helix and tragus studs visible; honey-streaked copper curls, Selo's moustache and stubble; thighs a little wide from the foreshortening, judged fine. Resting scene (brings its rug).
E_rest | couchsleep (asleep on a two-seat sofa, her head on his chest, knitted blanket, fallen book) | ACCEPT | Same faces (glasses a little crooked on purpose), moustache and stubble; navy tee and grey sweatpants, bare feet. Resting scene (brings its sofa).
E_rest | bedcoffee (sitting up in bed, two plain mugs, her head on his shoulder) | ACCEPT | Same faces; plain cream tees; the bed is a cut-out slab (flat bottom edge) that sits on a card edge like the other resting scenes.
F_cook | cookies (rolling dough, flour on her nose, he brings a tray of cookies in oven mitts) | ACCEPT | Same faces (his laugh shows teeth under the moustache, hers with glasses and freckles); plain aprons, plain white sneakers; a red sole stripe on the white canvas shoes, no logo or wordmark.
F_cook | cookdinner (chopping vegetables, he feeds her a tomato slice on a fork) | REJECT | Faces and clothes are right, but the kitchen island runs off the right edge of the sheet and would ship with a flat cut; re-roll with a small table that is fully inside the frame.
G_couch | coop (co-op game on an olive sofa, two plain controllers, high-five) | ACCEPT | Same faces (Selo's moustache and stubble, Hilo's glasses and freckles, honey-copper curls); controllers carry no logo; cream tee and grey sweatpants, white tee and denim shorts. The sofa's outer armrest touches the sheet edge by a few pixels (judged fine).
G_couch | filmnight (under one knitted blanket, popcorn bowl, she feeds him a piece) | ACCEPT | Same faces; sage sweatshirt, navy knit sweater untucked, socks; the right armrest is cut flat by the sheet edge and reads as the armrest's side.
H_trip | trip (map, small hard-shell suitcase, plain camera on a strap, arm in arm) | ACCEPT | Same faces; cream linen shirt untucked, denim shorts, white canvas high-tops; the camera shows no wordmark. Hair tips needed the green fix.
H_trip | twirl (he twirls her under his raised arm, wooden spoon as a microphone) | ACCEPT | Same faces; her hair is wispier from the motion but the copper and honey colours and the glasses and freckles match; blue-and-white retro trainers, navy polo untucked, loafers. Hair tips needed the green fix.
I_jobs | dentist (Hilo in a white scrub coat with loupes on her head and a dental mirror, Selo in a paper bib, plush tooth and toothbrush on a stool) | ACCEPT | Same faces (her glasses stay on, both ear studs visible, freckles; his moustache, stubble, thick brows); loupes are plain black, no brand; the plush tooth is a plain smiling felt tooth; cream knit polo untucked, beige trousers, brown sneakers.
I_jobs | codeproud (he shows abstract code on a plain silver laptop, headphones, sticky note, coffee; her chin on his shoulder, proud) | ACCEPT | Same faces (both studs visible); the screen holds only coloured bars like syntax highlighting, nothing legible, no logo on the laptop or the headphones; navy knit sweater untucked. Resting scene (brings its sofa and stool).
J_cookie | cookdinner (re-roll: chopping vegetables, he feeds her a tomato slice on a fork, small counter fully inside the frame) | ACCEPT | Same faces (both ear studs visible, freckles; his moustache, stubble); the sheet-edge cut of the first try is gone; sage crop top, grey leggings, cream linen shirt untucked.
J_cookie | cookiegift (surprise: he brings her a chocolate-chip cookie while she studies; plush tooth, textbook, highlighter) | ACCEPT | Same faces; her hand on her chest; navy knit polo untucked; the plush tooth and books are plain. Resting scene (brings its desk and chair).
K (bench soft kiss re-roll + shoulder rub after the clinic) | NOT DELIVERED | The ChatGPT request stayed at "Son bir dokunus... 99 %" for more than 15 minutes (also after reloading the conversation); nothing to judge. `softkiss` is therefore still open (see D_kiss).

## Summary

Generated: 10 ChatGPT images, 20 scenes. Accepted 18, rejected 2 (`softkiss` for drift and revealing pose; the first `cookdinner` for a table cut by the sheet edge, re-rolled and accepted). Rejection reasons in 20 judgements: hair drift (1), faces hidden so the likeness cannot be confirmed (1), too revealing (1), clipped by the sheet edge (1).
Not drift in any accepted scene: no bow tie, no glossy black hair, no speckled skin, no outlines, no brand logo (red sole stripe on white canvas high-tops and the three-stripe look of the blue-and-white trainers are the generic styling the 1.1 scenes already carry).
Tooling: `import_new.py` (+ `manifest.json`), `gate_sheet.py` (contact sheet of references and candidates). The raw ChatGPT sheets are not in the repo (about 2 MB each); to redo an import, put them as `<sheet>.png` in `ATCHA_V112_RAW`.
Known small flaws: pink tint on some light shoe soles; a few reddish edge pixels on denim and sleeve hems (despill); an olive tip or two in Hilo's hair; Selo's hair tips a touch redder than the reference in the key light.
