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
import os
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tool/assets'))
from build_assets import background_model, key_out  # noqa: E402

SRC = ROOT / 'art_sources/v108'
SRC_V109 = ROOT / 'art_sources/v109'
# source stem -> (runtime key, category)
ART = {
    'capsule_sealed': ('capsule_sealed', 'us'),
    'capsule_opened': ('capsule_opened', 'us'),
    'year_in_review': ('year_in_review', 'us'),
    'weekly_predict': ('weekly_predict', 'games'),
    'auction': ('auction', 'games'),
    'pack_yakinlik': ('topic_intimacy', 'today'),
    'duel_film_gecesi': ('duel_film_gecesi', 'games'),
    'duel_dizi_maratonu': ('duel_dizi_maratonu', 'games'),
    'duel_netflix_gecesi': ('duel_netflix_gecesi', 'games'),
    'duel_cizgi_film': ('duel_cizgi_film', 'games'),
    'duel_konser': ('duel_konser', 'games'),
    'duel_hafta_sonu_sehri': ('duel_hafta_sonu_sehri', 'games'),
    'duel_hayal_tatil': ('duel_hayal_tatil', 'games'),
    'duel_birlikte_etkinlik': ('duel_birlikte_etkinlik', 'games'),
    'duel_dunya_yemegi': ('duel_dunya_yemegi', 'games'),
    'tonight': ('tonight', 'today'),
    'time_together': ('time_together', 'games'),
    'figures': ('together_figures', 'today'),
}
# 1.0.9: stems whose long contact shadow would pull the art off-centre.
# Source crop box (x0, y0, x1, y1) and the width over which the left edge
# dissolves into the backdrop, so the shadow ends softly instead of in a line.
TRIM = {'tonight': ((380, 150, 960, 640), 100),
        'time_together': ((400, 130, 930, 640), 120),
        'figures': ((380, 170, 1010, 640), 110)}


def trim(stem: str, im: Image.Image) -> Image.Image:
    if stem not in TRIM:
        return im
    box, fade = TRIM[stem]
    bg = np.asarray(im.crop((0, 0, 40, 40))).reshape(-1, 3).mean(axis=0)
    im = im.crop(box)
    px = np.asarray(im).astype(np.float32)
    ramp = np.clip(np.arange(im.width) / fade, 0, 1)[None, :, None]
    return Image.fromarray((px * ramp + bg * (1 - ramp)).astype(np.uint8))


def src_dir(stem):
    return SRC_V109 if (SRC_V109 / f'{stem}_bordo.png').exists() else SRC


preview = Path(sys.argv[1]) if len(sys.argv) > 1 else None
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
reg = registry.read_text()


def cutout(im: Image.Image) -> Image.Image:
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
    if os.environ.get('ONLY') and stem not in os.environ['ONLY'].split(','):
        continue
    pair = {}
    for master, theme in [('bordo', 'red'), ('gunes', 'sun')]:
        f = src_dir(stem) / f'{stem}_{master}.png'
        if f.exists():
            pair[theme] = cutout(trim(stem, Image.open(f).convert('RGB')))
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

# Spec/manifest: one library. Entries for these ids are rewritten from the outputs.
import hashlib, json
IDS = {'capsule_sealed': 133, 'capsule_opened': 135, 'year_in_review': 131, 'weekly_predict': 127, 'auction': 129, 'topic_intimacy': 137, 'duel_film_gecesi': 139, 'duel_dizi_maratonu': 141, 'duel_netflix_gecesi': 143, 'duel_cizgi_film': 145, 'duel_konser': 147, 'duel_hafta_sonu_sehri': 149, 'duel_hayal_tatil': 151, 'duel_birlikte_etkinlik': 153, 'duel_dunya_yemegi': 155, 'tonight': 157, 'time_together': 159, 'together_figures': 161}
SRCKEY = {k: stem for stem, (k, _) in ART.items()}
spec = json.loads((ROOT / 'tool/assets/asset_spec.json').read_text())
manifest_path = ROOT / 'tool/assets/final_asset_manifest.json'
manifest = json.loads(manifest_path.read_text())
manifest['entries'] = [e for e in manifest['entries'] if e['id'] < 127]
by_id = {e['id']: e for e in spec['entries']}
for key, red_id in sorted(IDS.items(), key=lambda kv: kv[1]):
    for theme, idx, master in [('red', red_id, 'bordo'), ('sun', red_id + 1, 'gunes')]:
        entry = by_id[idx]
        out = ROOT / entry['output']
        if not out.exists():
            continue
        src = src_dir(SRCKEY[key]) / f'{SRCKEY[key]}_{master}.png'
        with Image.open(out) as im:
            w, h = im.size
        manifest['entries'].append({
            **entry,
            'source': {'file': src.name, 'sha256': hashlib.sha256(src.read_bytes()).hexdigest()},
            'selection': {'reason': 'Reviewed Gemini original (1.0.8)', 'mode': 'A'},
            'output_info': {'width': w, 'height': h, 'bytes': out.stat().st_size,
                            'sha256': hashlib.sha256(out.read_bytes()).hexdigest()}})
manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=1))
