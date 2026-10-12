#!/usr/bin/env python3
"""Key the reviewed 1.0.5 Gemini game originals into runtime cutouts.

usage: build_game_art.py <originals dir> [preview dir]

Each original is `<key>_<bordo|gunes>.jpeg` on a flat backdrop close to
its theme's tile (deep burgundy / warm cream), so what the key leaves of
the shadow and glass edges already matches the tile it lands on.
The backdrop is keyed out (a quadratic fit of the border, so the soft floor
shading goes too), the art is cropped to what remains with a margin and
saved as assets/atcha/games/<key>_<red|sun>.webp, 1440 wide, like the
existing game heroes. Sizes are registered in atcha_artwork_data.g.dart.
"""
import hashlib
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tool/assets'))
from build_assets import background_model, key_out  # noqa: E402

KEYS = ['duel', 'bizim_quiz', 'sirala']
src_dir = Path(sys.argv[1])
preview = Path(sys.argv[2]) if len(sys.argv) > 2 else None
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
reg = registry.read_text()
SOURCES = {}


def cutout(src: Path) -> Image.Image:
    im = Image.open(src).convert('RGB')
    im = im.resize((im.width // 2, im.height // 2), Image.LANCZOS)
    rgb = np.asarray(im)
    out = key_out(rgb, background_model(rgb, 'quad'), 10, 40)
    a = np.asarray(out.getchannel('A'))
    # Drop the faint backdrop haze before measuring the art's box.
    a = np.where(a < 24, 0, a).astype(np.uint8)
    out.putalpha(Image.fromarray(a))
    ys, xs = np.nonzero(a > 40)
    pad = int(0.06 * im.height)
    return out.crop((max(0, xs.min() - pad), max(0, ys.min() - pad),
                     min(im.width, xs.max() + pad), min(im.height, ys.max() + pad)))


for key in KEYS:
    pair = {}
    for master, theme in [('bordo', 'red'), ('gunes', 'sun')]:
        src = src_dir / f'{key}_{master}.jpeg'
        if not src.exists():
            print('missing', src)
            continue
        pair[theme] = cutout(src)
        SOURCES[(key, theme)] = (src.name, hashlib.sha256(src.read_bytes()).hexdigest())
    # Twins share one shape: pad each to the wider aspect, centred.
    aspect = max(o.width / o.height for o in pair.values())
    for theme, out in pair.items():
        if out.width / out.height < aspect:
            w = round(out.height * aspect)
            canvas = Image.new('RGBA', (w, out.height), (0, 0, 0, 0))
            canvas.alpha_composite(out, ((w - out.width) // 2, 0))
            out = canvas
        scale = 1440 / max(out.size)
        out = out.resize((round(out.width * scale), round(out.height * scale)), Image.LANCZOS)
        w, h = out.size
        dest = ROOT / f'assets/atcha/games/{key}_{theme}.webp'
        out.save(dest, quality=92, method=6, alpha_quality=100)
        path = str(dest.relative_to(ROOT))
        reg = re.sub(r"  '" + re.escape(path) + r"': \([^\n]+\n", '', reg)
        reg = reg.replace('\n};', f"\n  '{path}': ({w}, {h}),\n}};")
        print(path, (w, h))
        if preview:
            for name, color in [('dark', (74, 20, 40)), ('light', (250, 236, 222))]:
                bg = Image.new('RGBA', out.size, color + (255,))
                bg.alpha_composite(out)
                bg.convert('RGB').resize((720, round(720 * h / w))).save(preview / f'{key}_{theme}_{name}.png')
registry.write_text(reg)

# The art library's spec and manifest (ids 97–104), like 1.0.4's 81–96.
import json  # noqa: E402

heart = src_dir / 'heart_bordo.jpeg'
KAC_KALP_SOURCE = hashlib.sha256(heart.read_bytes()).hexdigest()
IDS = {'bizim_quiz': 97, 'kac_kalp': 99, 'sirala': 101, 'duel': 103}
spec_path = ROOT / 'tool/assets/asset_spec.json'
manifest_path = ROOT / 'tool/assets/final_asset_manifest.json'
spec = json.loads(spec_path.read_text())
manifest = json.loads(manifest_path.read_text())
spec['entries'] = [e for e in spec['entries'] if e['id'] < 97]
manifest['entries'] = [e for e in manifest['entries'] if e['id'] < 97]
for key, red_id in IDS.items():
    for theme, idx in [('red', red_id), ('sun', red_id + 1)]:
        out = ROOT / f'assets/atcha/games/{key}_{theme}.webp'
        if not out.exists():
            continue
        entry = dict(id=idx, twin=red_id + 1 if theme == 'red' else red_id,
            key=key, theme=theme, category='games', name=key,
            purpose='Atcha HS 1.0.5 game family hero generated through Gemini web.',
            integration_targets=['Play'],
            requirements='Transparent cutout, frosted glass, no words or emoji.',
            output=str(out.relative_to(ROOT)))
        spec['entries'].append(entry)
        with Image.open(out) as im:
            w, h = im.size
        if key == 'kac_kalp':
            # Both themes come from the one reviewed heart (build_hearts.py);
            # GÜNEŞ is its amber turn, recorded as its own derivation.
            name = 'heart_bordo.jpeg'
            digest = KAC_KALP_SOURCE + ('' if theme == 'red' else ':amber')
            source = {'file': name, 'sha256': hashlib.sha256(digest.encode()).hexdigest()
                      if theme == 'sun' else KAC_KALP_SOURCE}
        else:
            name, digest = SOURCES[(key, theme)]
            source = {'file': name, 'sha256': digest}
        manifest['entries'].append({**entry, 'source': source,
            'selection': {'reason': 'Reviewed Gemini original', 'mode': 'A'},
            'output_info': {'width': w, 'height': h, 'bytes': out.stat().st_size,
                'sha256': hashlib.sha256(out.read_bytes()).hexdigest()}})
manifest['total'] = manifest['selected'] = len(manifest['entries'])
spec_path.write_text(json.dumps(spec, ensure_ascii=False, indent=1) + '\n')
manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + '\n')
