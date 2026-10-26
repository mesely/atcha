#!/usr/bin/env python3
"""Builds the brand pair (Hilo and Selo, docs/design/ATCHA_ART_BIBLE.md) from the
Gemini originals in art_sources/v109/cast/:

  assets/atcha/cast/pair_<scene>.webp    transparent cut-outs, with their soft
                                         contact shadow
  assets/atcha/cast/medal_<category>.webp  square head-and-shoulders crops, the
                                         backdrop tinted with the category's hue
                                         (the app clips them to circles)

usage: build_pair.py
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
}

for name, (file, height) in SCENES.items():
    keyed = key_cast(Image.open(SRC / file))
    s = height / keyed.height
    out = keyed.resize((round(keyed.width * s), height), Image.LANCZOS)
    out.save(OUT / f'{name}.webp', 'WEBP', quality=88, method=6)
    print(f"'{name}': ({out.width}, {out.height}),", (OUT / f'{name}.webp').stat().st_size // 1024, 'KB')

for name, (file, (side, px), *hints) in LOVE.items():
    keyed = key_cast(Image.open(SRC / file), fg_polys=hints[0] if hints else None)
    s = px / (keyed.height if side == 'h' else keyed.width)
    out = keyed.resize((round(keyed.width * s), round(keyed.height * s)), Image.LANCZOS)
    out.save(OUT / f'{name}.webp', 'WEBP', quality=86, method=6)
    print(f"'{name}': ({out.width}, {out.height}),", (OUT / f'{name}.webp').stat().st_size // 1024, 'KB')

for name, file in MEDALS.items():
    im = Image.open(SRC / file).convert('RGB')
    sq = im.crop((0, 0, im.width, im.width))
    out = sq.resize((MEDAL, MEDAL), Image.LANCZOS)
    out.save(OUT / f'medal_{name}.webp', 'WEBP', quality=88, method=6)
    print('medal', name, (OUT / f'medal_{name}.webp').stat().st_size // 1024, 'KB')

# Profile characters: Hilo and Selo as ready-made photos (the picker uploads
# them as the user's avatar). Cropped around the face for a circle.
AV = ROOT / 'assets/atcha/avatars'
AV.mkdir(parents=True, exist_ok=True)
for name, (file, cx, cy, half) in {
    'hilo': ('avatar_hilo.png', 0.50, 0.40, 0.40),
    'selo': ('avatar_selo.png', 0.50, 0.42, 0.40),
}.items():
    im = Image.open(SRC / file).convert('RGB')
    w = im.width
    box = (round((cx - half) * w), round((cy - half) * w), round((cx + half) * w), round((cy + half) * w))
    out = im.crop(box).resize((512, 512), Image.LANCZOS)
    out.save(AV / f'{name}.jpg', 'JPEG', quality=90, optimize=True)
    print('avatar', name, (AV / f'{name}.jpg').stat().st_size // 1024, 'KB')
