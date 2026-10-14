#!/usr/bin/env python3
"""Keys the 1.0.8 Gemini originals into runtime cutouts.

usage: build_art.py [preview dir]

Originals: art_sources/v108/<source>_<bordo|gunes>.png, rendered by Gemini on
a flat backdrop close to the theme's tile. The backdrop is keyed out (quadratic
border fit, like the 1.0.5 game art), the art cropped to what remains and saved
as assets/atcha/<category>/<key>_<red|sun>.webp; sizes are registered in
lib/design/art/atcha_artwork_data.g.dart. Twins share one shape (padded to the
wider aspect, centred). Sources are kept as-is in art_sources/v108/.
"""
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tool/assets'))
from build_assets import background_model, key_out  # noqa: E402

SRC = ROOT / 'art_sources/v108'
# source stem -> (runtime key, category)
ART = {
    'capsule_sealed': ('capsule_sealed', 'us'),
    'capsule_opened': ('capsule_opened', 'us'),
    'year_in_review': ('year_in_review', 'us'),
    'weekly_predict': ('weekly_predict', 'games'),
    'auction': ('auction', 'games'),
    'pack_yakinlik': ('topic_intimacy', 'today'),
}
preview = Path(sys.argv[1]) if len(sys.argv) > 1 else None
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
reg = registry.read_text()


def cutout(src: Path) -> Image.Image:
    im = Image.open(src).convert('RGB')
    rgb = np.asarray(im)
    out = key_out(rgb, background_model(rgb, 'quad'), 10, 40)
    a = np.asarray(out.getchannel('A'))
    a = np.where(a < 24, 0, a).astype(np.uint8)
    out.putalpha(Image.fromarray(a))
    ys, xs = np.nonzero(a > 40)
    pad = int(0.05 * im.height)
    return out.crop((max(0, xs.min() - pad), max(0, ys.min() - pad),
                     min(im.width, xs.max() + pad), min(im.height, ys.max() + pad)))


for stem, (key, category) in ART.items():
    pair = {}
    for master, theme in [('bordo', 'red'), ('gunes', 'sun')]:
        f = SRC / f'{stem}_{master}.png'
        if f.exists():
            pair[theme] = cutout(f)
    if len(pair) < 2:
        print('skip (needs both themes):', stem)
        continue
    aspect = max(o.width / o.height for o in pair.values())
    for theme, out in pair.items():
        if out.width / out.height < aspect:
            w = round(out.height * aspect)
            canvas = Image.new('RGBA', (w, out.height), (0, 0, 0, 0))
            canvas.alpha_composite(out, ((w - out.width) // 2, 0))
            out = canvas
        dest_dir = ROOT / f'assets/atcha/{category}'
        dest_dir.mkdir(parents=True, exist_ok=True)
        dest = dest_dir / f'{key}_{theme}.webp'
        out.save(dest, quality=92, method=6, alpha_quality=100)
        w, h = out.size
        path = str(dest.relative_to(ROOT))
        reg = re.sub(r"  '" + re.escape(path) + r"': \([^\n]+\n", '', reg)
        reg = reg.replace('\n};', f"\n  '{path}': ({w}, {h}),\n}};")
        print(path, (w, h), dest.stat().st_size // 1024, 'KB')
        if preview:
            preview.mkdir(parents=True, exist_ok=True)
            for name, color in [('dark', (74, 20, 40)), ('light', (250, 236, 222))]:
                bg = Image.new('RGBA', out.size, color + (255,))
                bg.alpha_composite(out)
                bg.convert('RGB').save(preview / f'{key}_{theme}_{name}.png')
registry.write_text(reg)
