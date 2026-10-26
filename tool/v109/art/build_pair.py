#!/usr/bin/env python3
"""Builds the brand pair (Hilo and Selo, docs/design/ATCHA_ART_BIBLE.md) from the
Gemini originals in art_sources/v109/cast/:

  assets/atcha/cast/pair_<scene>.webp    transparent cut-outs, with their soft
                                         contact shadow
  assets/atcha/cast/medal_<category>.webp  square head-and-shoulders crops, the
                                         backdrop tinted with the category's hue
                                         (the app clips them to circles)

usage: build_pair.py [--only love_a,love_b]   (--only rebuilds just those love scenes: keying
  is seeded per run, so one scene's rebuild must not re-roll the others)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE))
from key_cast import key_cast  # noqa: E402

SRC = ROOT / 'art_sources/v109/cast'
OUT = ROOT / 'assets/atcha/cast'
OUT.mkdir(parents=True, exist_ok=True)

# runtime name -> (source, height of the shipped cut-out). The four 37 scenes
# (pair_stand/share/frame/play) were retired in 38: the love_* scenes replace them.
SCENES = {}
# medal name -> source. Every medallion was generated on a flat pastel
# backdrop of its section's hue (docs/design/ATCHA_ART_BIBLE.md §11.1b), so
# nothing is tinted here: the picture is shipped as it was made. The hue
# table that rings them lives in `_topicMedals` (lib/design/art/pair.dart).
MEDALS = {
    name: f'medc_{name}.png'
    for name in (
        'gunluk derin eglenceli flortoz romantik iletisim anilar '
        'birlikte_yasam sosyal_hayat uzak_mesafe gelecek para aile kariyer '
        'evlilik kiskanclik kayin_aile sinirlar bizim_evde dugun_nisan '
        'gelenek_degerler para_hayat onarim_baglanma takdir_minnet iyi_haber '
        'yakinlik arzu cesur_gece kapsul takvim plus bildirim'
    ).split()
}
MEDAL = 360

W, H = 1024, 765  # love_phones.png
PHONES_LEGS = [
    [(x / W, y / H) for x, y in poly]
    for poly in (
        [(505, 570), (560, 548), (650, 545), (735, 540), (772, 560), (768, 595),
         (738, 625), (690, 628), (640, 612), (590, 628), (545, 618), (505, 598)],
        [(510, 610), (555, 605), (570, 640), (530, 655), (505, 640)],
        [(708, 605), (745, 600), (755, 640), (720, 652), (700, 635)],
    )
]

def norm(w, h, *polys):
    return [[(x / w, y / h) for x, y in poly] for poly in polys]


# 765 x 1024 sources: Selo's white shirt and Hilo's cream dress; Selo's sweatpants.
LIFT_BODY = norm(
    765, 1024,
    [(432, 385), (500, 380), (520, 425), (516, 560), (470, 592), (440, 560)],
    [(292, 505), (450, 505), (462, 585), (305, 608)],
)
# Selo's grey socks, which match the backdrop (765 x 1024, on the rug).
BACKREST_SOCKS = norm(
    765, 1024,
    [(632, 586), (690, 576), (720, 592), (722, 632), (700, 658), (672, 690), (620, 692), (584, 672), (580, 640), (600, 612)],
)
# Selo's grey sweater, which matches the backdrop.
PINKY_SWEATER = norm(
    765, 1024,
    [(450, 352), (556, 346), (578, 420), (580, 575), (452, 582), (432, 445)],
    [(376, 502), (440, 474), (452, 522), (382, 546)],
    [(520, 430), (575, 440), (572, 560), (520, 560)],
)
THINK_LEGS = norm(
    765, 1024,
    [(410, 655), (560, 642), (650, 656), (676, 692), (672, 722), (640, 746), (560, 752), (440, 746), (392, 702)],
)

# The affectionate scenes (build 38): hugs, kisses, cuddles, lying down. Each is
# a transparent cut-out with its soft contact shadow, sized by its long side.
LOVE = {
    # name: (source, ('h' | 'w', pixels))
    'love_lying': ('love_lying.png', ('w', 860)),
    'love_spoon': ('love_spoon.png', ('w', 860)),
    'love_stars': ('love_stars.png', ('w', 860)),
    'love_blanket': ('love_blanket.png', ('w', 760)),
    'love_lap': ('love_lap.png', ('w', 820)),
    'love_album': ('love_album.png', ('w', 820)),
    'love_picnic': ('love_picnic.png', ('w', 860)),
    # Selo's pale-grey sweatpants match the backdrop: the legs are marked by hand.
    'love_phones': ('love_phones.png', ('w', 720), PHONES_LEGS),
    'love_kitchen': ('love_kitchen.png', ('h', 640)),
    'love_forehead': ('love_forehead.png', ('h', 640)),
    'love_kiss': ('love_kiss.png', ('h', 640)),
    'love_dance': ('love_dance.png', ('h', 640)),
    'love_piggy': ('love_piggy.png', ('h', 640)),
    'love_embrace': ('love_embrace.png', ('h', 640)),
    # Build 39: scenes for the games, the results, Konuş and Ayarlar.
    'love_flags': ('love_flags.png', ('h', 640)),
    'love_lipkiss': ('love_lipkiss.png', ('h', 640)),
    # Pale clothes (a white shirt, a cream dress, grey sweatpants) match the
    # backdrop: the body is marked by hand.
    'love_lift': ('love_lift.png', ('h', 640), LIFT_BODY),
    # ...and the floor patch between the two of them is cleared by colour.
    'love_think': ('love_think.png', ('w', 760), THINK_LEGS, {"clear": [((350, 330, 452, 690), 9)]}),
    'love_point': ('love_point.png', ('h', 640)),
    'love_cheers': ('love_cheers.png', ('h', 640)),
    'love_heart': ('love_heart.png', ('h', 640)),
    'love_pinky': ('love_pinky.png', ('h', 640), PINKY_SWEATER),
    'love_whisper': ('love_whisper.png', ('h', 640)),
    'love_backrest': ('love_backrest.png', ('w', 760), BACKREST_SOCKS, {'trim': True}),
    'love_carry': ('love_carry.png', ('h', 640)),
}

ONLY = set(sys.argv[sys.argv.index('--only') + 1].split(',')) if '--only' in sys.argv else None

for name, (file, height) in ({} if ONLY else SCENES).items():
    keyed = key_cast(Image.open(SRC / file))
    s = height / keyed.height
    out = keyed.resize((round(keyed.width * s), height), Image.LANCZOS)
    out.save(OUT / f'{name}.webp', 'WEBP', quality=88, method=6)
    print(f"'{name}': ({out.width}, {out.height}),", (OUT / f'{name}.webp').stat().st_size // 1024, 'KB')

# the flat backdrop, and the same grey in the shade between two figures
BACKDROPS = np.array([[217, 212, 208], [203, 198, 192], [200, 195, 190]])


def clear_backdrop(im, boxes):
    """Makes backdrop-coloured pixels inside the boxes (x0, y0, x1, y1, tolerance)
    transparent: a floor patch enclosed by the figures that the keying kept."""
    a = np.array(im)
    for (x0, y0, x1, y1), tol in boxes:
        reg = a[y0:y1, x0:x1]
        diff = np.abs(reg[..., None, :3].astype(int) - BACKDROPS).max(-1)
        near = diff.min(-1) < tol
        if tol >= 100:
            # a lit floor patch: pale and neutral (cream and grey cloth are not)
            rgb = reg[..., :3].astype(int)
            near = (rgb.min(-1) >= 196) & ((rgb[..., 0] - rgb[..., 2]) < 14)
        reg[..., 3] = np.where(near, 0, reg[..., 3])
    return Image.fromarray(a, 'RGBA')


for name, (file, (side, px), *extra) in LOVE.items():
    if ONLY and name not in ONLY:
        continue
    hints = extra[0] if extra else None
    opts = extra[1] if len(extra) > 1 else {}
    keyed = key_cast(Image.open(SRC / file), fg_polys=hints)
    s = px / (keyed.height if side == 'h' else keyed.width)
    out = keyed.resize((round(keyed.width * s), round(keyed.height * s)), Image.LANCZOS)
    if opts.get('clear'):
        out = clear_backdrop(out, opts['clear'])
    if opts.get('trim'):
        box = out.getchannel('A').point(lambda v: 255 if v > 40 else 0).getbbox()
        if box:
            m = 6
            out = out.crop((max(0, box[0] - m), max(0, box[1] - m), min(out.width, box[2] + m), min(out.height, box[3] + m)))
    out.save(OUT / f'{name}.webp', 'WEBP', quality=86, method=6)
    print(f"'{name}': ({out.width}, {out.height}),", (OUT / f'{name}.webp').stat().st_size // 1024, 'KB')

for name, file in ({} if ONLY else MEDALS).items():
    im = Image.open(SRC / file).convert('RGB')
    sq = im.crop((0, 0, im.width, im.width))
    out = sq.resize((MEDAL, MEDAL), Image.LANCZOS)
    out.save(OUT / f'medal_{name}.webp', 'WEBP', quality=88, method=6)
    print('medal', name, (OUT / f'medal_{name}.webp').stat().st_size // 1024, 'KB')

# Profile characters: Hilo and Selo as ready-made photos (the picker uploads
# them as the user's avatar). Cropped around the face for a circle.
AV = ROOT / 'assets/atcha/avatars'
AV.mkdir(parents=True, exist_ok=True)
for name, (file, cx, cy, half) in ({} if ONLY else {
    'hilo': ('avatar_hilo.png', 0.50, 0.40, 0.40),
    'selo': ('avatar_selo.png', 0.50, 0.42, 0.40),
}).items():
    im = Image.open(SRC / file).convert('RGB')
    w = im.width
    box = (round((cx - half) * w), round((cy - half) * w), round((cx + half) * w), round((cy + half) * w))
    out = im.crop(box).resize((512, 512), Image.LANCZOS)
    out.save(AV / f'{name}.jpg', 'JPEG', quality=90, optimize=True)
    print('avatar', name, (AV / f'{name}.jpg').stat().st_size // 1024, 'KB')
