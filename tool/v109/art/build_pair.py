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

# runtime name -> (source, height of the shipped cut-out)
SCENES = {
    'pair_stand': ('pair_full.png', 640),
    'pair_share': ('scene_share.png', 560),
    'pair_frame': ('scene_frame.png', 600),
    'pair_play': ('scene_play.png', 520),
}
# category -> (source, backdrop tint). Tints are pastel versions of the
# semantic hues (AtchaHue): daily, deep, play, talk, shared, journey.
MEDALS = {
    'gunluk': ('med_gunluk.png', (0xF0, 0xD3, 0xDA)),
    'derin': ('med_derin.png', (0xDC, 0xCD, 0xF0)),
    'eglenceli': ('med_eglenceli2.png', (0xF7, 0xCD, 0xBC)),
    'flortoz': ('med_flortoz.png', (0xF5, 0xC6, 0xD6)),
    'romantik': ('med_romantik.png', (0xED, 0xD9, 0xB4)),
    'iletisim': ('med_iletisim.png', (0xCD, 0xE5, 0xD5)),
}
MEDAL = 360

for name, (file, height) in SCENES.items():
    keyed = key_cast(Image.open(SRC / file))
    s = height / keyed.height
    out = keyed.resize((round(keyed.width * s), height), Image.LANCZOS)
    out.save(OUT / f'{name}.webp', 'WEBP', quality=88, method=6)
    print(f"'{name}': ({out.width}, {out.height}),", (OUT / f'{name}.webp').stat().st_size // 1024, 'KB')

for name, (file, tint) in MEDALS.items():
    im = Image.open(SRC / file).convert('RGB')
    sq = im.crop((0, 0, im.width, im.width))
    px = np.asarray(sq).astype(np.float32)
    ref = px[:24, :24].reshape(-1, 3).mean(axis=0)
    ratio = np.array(tint, np.float32) / np.maximum(ref, 1)
    tinted = np.clip(px * ratio, 0, 255).astype(np.uint8)
    out = Image.fromarray(tinted).resize((MEDAL, MEDAL), Image.LANCZOS)
    out.save(OUT / f'medal_{name}.webp', 'WEBP', quality=86, method=6)
    print('medal', name, (OUT / f'medal_{name}.webp').stat().st_size // 1024, 'KB')
