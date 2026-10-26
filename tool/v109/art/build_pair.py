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
# Pastel versions of the semantic hues (AtchaHue) for the medallion backdrop.
HUE_TINT = {
    'daily': (0xF0, 0xD3, 0xDA),
    'deep': (0xDC, 0xCD, 0xF0),
    'play': (0xF7, 0xCD, 0xBC),
    'talk': (0xF5, 0xC6, 0xD6),
    'shared': (0xED, 0xD9, 0xB4),
    'journey': (0xCD, 0xE5, 0xD5),
    'memories': (0xEF, 0xE3, 0xCE),
}
# medal name -> (source, hue). Topic medals are named after the pack id; the
# hue must match _topicMedals in lib/design/art/pair.dart. The four link
# medals (kapsul, takvim, plus, bildirim) mark Biz and the notification list.
MEDALS = {
    'gunluk': ('med_gunluk.png', 'daily'),
    'derin': ('med_derin.png', 'deep'),
    'eglenceli': ('med_eglenceli2.png', 'play'),
    'flortoz': ('med_flortoz.png', 'talk'),
    'romantik': ('med_romantik.png', 'shared'),
    'iletisim': ('med_iletisim.png', 'journey'),
    'anilar': ('med_anilar.png', 'memories'),
    'birlikte_yasam': ('med_birlikte_yasam.png', 'daily'),
    'sosyal_hayat': ('med_sosyal_hayat.png', 'play'),
    'uzak_mesafe': ('med_uzak_mesafe.png', 'talk'),
    'gelecek': ('med_gelecek.png', 'journey'),
    'para': ('med_para.png', 'deep'),
    'aile': ('med_aile.png', 'shared'),
    'kariyer': ('med_kariyer.png', 'journey'),
    'evlilik': ('med_evlilik.png', 'shared'),
    'kiskanclik': ('med_kiskanclik.png', 'deep'),
    'kayin_aile': ('med_kayin_aile.png', 'daily'),
    'sinirlar': ('med_sinirlar.png', 'deep'),
    'bizim_evde': ('med_bizim_evde.png', 'daily'),
    'dugun_nisan': ('med_dugun_nisan.png', 'shared'),
    'gelenek_degerler': ('med_gelenek_degerler.png', 'memories'),
    'para_hayat': ('med_para_hayat.png', 'deep'),
    'onarim_baglanma': ('med_onarim_baglanma.png', 'journey'),
    'takdir_minnet': ('med_takdir_minnet.png', 'shared'),
    'iyi_haber': ('med_iyi_haber.png', 'play'),
    'yakinlik': ('med_yakinlik.png', 'talk'),
    'kapsul': ('med_kapsul.png', 'memories'),
    'takvim': ('med_takvim.png', 'shared'),
    'plus': ('med_plus.png', 'shared'),
    'bildirim': ('med_bildirim.png', 'talk'),
}
MEDAL = 360

for name, (file, height) in SCENES.items():
    keyed = key_cast(Image.open(SRC / file))
    s = height / keyed.height
    out = keyed.resize((round(keyed.width * s), height), Image.LANCZOS)
    out.save(OUT / f'{name}.webp', 'WEBP', quality=88, method=6)
    print(f"'{name}': ({out.width}, {out.height}),", (OUT / f'{name}.webp').stat().st_size // 1024, 'KB')

for name, (file, hue) in MEDALS.items():
    tint = HUE_TINT[hue]
    im = Image.open(SRC / file).convert('RGB')
    sq = im.crop((0, 0, im.width, im.width))
    px = np.asarray(sq).astype(np.float32)
    ref = px[:24, :24].reshape(-1, 3).mean(axis=0)
    ratio = np.array(tint, np.float32) / np.maximum(ref, 1)
    tinted = np.clip(px * ratio, 0, 255).astype(np.uint8)
    out = Image.fromarray(tinted).resize((MEDAL, MEDAL), Image.LANCZOS)
    out.save(OUT / f'medal_{name}.webp', 'WEBP', quality=86, method=6)
    print('medal', name, (OUT / f'medal_{name}.webp').stat().st_size // 1024, 'KB')
