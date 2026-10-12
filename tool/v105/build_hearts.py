#!/usr/bin/env python3
"""Kaç Kalp: five hearts, one fifth to five fifths full, from ONE reviewed
Gemini heart (`heart_bordo.jpeg`: five equal glass bands, the top one empty,
the lower four filled, on a flat deep-burgundy backdrop).

usage: build_hearts.py <heart_bordo.jpeg> [preview dir]

Gemini cannot count fill levels reliably, so the levels are cut here at the
heart's own seams: every level has the exact same geometry, and level k has
exactly its bottom k bands filled. The empty look of a band comes from the
empty top band, the filled look from the filled ones. GÜNEŞ is the same
glass turned to amber (same geometry in both themes).

Writes assets/hearts/heart_<k>_<red|sun>.webp (the in-game choices)
and assets/atcha/games/kac_kalp_<red|sun>.webp (the family's hero row).
"""
import colorsys
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tool/assets'))
from build_assets import background_model, key_out  # noqa: E402

src = Path(sys.argv[1])
preview = Path(sys.argv[2]) if len(sys.argv) > 2 else None
im = np.asarray(Image.open(src).convert('RGB')).astype(np.float32)
H, W, _ = im.shape
lum = im.mean(axis=2)

# The heart's seams: bright thin rows down the middle, four of them.
mid = im[:, W * 44 // 100:W * 56 // 100].mean(axis=(1, 2))
peaks = [y for y in range(H // 5, H * 4 // 5)
         if mid[y] == mid[y - 12:y + 13].max()
         and mid[y] - mid[y - 12:y + 13].min() > 6]
seams = []
for y in peaks:
    if not seams or y - seams[-1] > H // 20:
        seams.append(y)
assert len(seams) == 4, seams
band = np.diff(seams).mean()
top, bottom = seams[0] - band, seams[-1] + band

cut = key_out(im.astype(np.uint8), background_model(im.astype(np.uint8), 'quad'), 10, 40)
alpha = np.asarray(cut.getchannel('A')).astype(np.float32)
rgb = np.asarray(cut.convert('RGB')).astype(np.float32)
inside = alpha > 200
rows = np.arange(H)[:, None].repeat(W, axis=1)
empty_px = inside & (rows > top + band * 0.25) & (rows < seams[0] - 15)
fill_px = inside & (rows > seams[0] + 15) & (rows < bottom - band * 0.3)
E, El = rgb[empty_px].mean(axis=0), lum[empty_px].mean()
F, Fl = rgb[fill_px].mean(axis=0), lum[fill_px].mean()
emptied = np.clip(E * (1 + (np.clip(lum / Fl, .2, 3)[..., None] - 1) * .7), 0, 255)
filled = np.clip(F * (1 + (np.clip(lum / El, .2, 3)[..., None] - 1) * .8), 0, 255)


# Empty glass keyed off burgundy reads grey; warm it to pale rose.
TINT, LIFT = np.array([1.0, 0.9, 0.93], np.float32), 14


def level(k: int) -> Image.Image:
    out = rgb.copy()
    if k == 5:
        sel = rows < seams[0]
        out[sel] = filled[sel]
    else:
        if k < 4:
            sel = (rows >= seams[0]) & (rows < seams[4 - k])
            out[sel] = emptied[sel]
        sel = rows < seams[4 - k]
        out[sel] = np.clip(out[sel] * TINT + LIFT, 0, 255)
    return Image.fromarray(np.dstack([out, alpha]).astype(np.uint8), 'RGBA')


def to_sun(img: Image.Image) -> Image.Image:
    """Wine glass to honey amber: rotate the hue, keep light and alpha."""
    a = np.asarray(img).astype(np.float32) / 255
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    hsv = np.vectorize(colorsys.rgb_to_hsv, otypes=[float, float, float])
    h, s, v = hsv(r, g, b)
    h = (h + 0.085) % 1.0
    v = np.clip(v * 1.06 + 0.03, 0, 1)
    back = np.vectorize(colorsys.hsv_to_rgb, otypes=[float, float, float])
    r2, g2, b2 = back(h, s * 0.9, v)
    out = np.dstack([r2, g2, b2, a[..., 3]]) * 255
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), 'RGBA')


ys, xs = np.nonzero(alpha > 40)
pad = int(0.03 * H)
box = (xs.min() - pad, ys.min() - pad, xs.max() + pad, ys.max() + pad)
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
reg = registry.read_text()
hearts_dir = ROOT / 'assets/hearts'
hearts_dir.mkdir(parents=True, exist_ok=True)
for theme in ['red', 'sun']:
    tiles = []
    for k in range(1, 6):
        h = level(k).crop(box)
        h = h.resize((512, round(h.height * 512 / h.width)), Image.LANCZOS)
        if theme == 'sun':
            h = to_sun(h)
        small = h.resize((240, round(h.height * 240 / h.width)), Image.LANCZOS)
        out = hearts_dir / f'heart_{k}_{theme}.webp'
        small.save(out, quality=92, method=6, alpha_quality=100)
        tiles.append(h)
    gap = 40
    tw = sum(t.width for t in tiles) + gap * 4 + 160
    th = max(t.height for t in tiles) + 120
    row = Image.new('RGBA', (tw, th), (0, 0, 0, 0))
    x = 80
    for t in tiles:
        row.alpha_composite(t, (x, th - 60 - t.height))
        x += t.width + gap
    row = row.resize((1440, round(th * 1440 / tw)), Image.LANCZOS)
    dest = ROOT / f'assets/atcha/games/kac_kalp_{theme}.webp'
    row.save(dest, quality=92, method=6, alpha_quality=100)
    path = str(dest.relative_to(ROOT))
    reg = re.sub(r"  '" + re.escape(path) + r"': \([^\n]+\n", '', reg)
    reg = reg.replace('\n};', f"\n  '{path}': (1440, {row.height}),\n}};")
    print(path, row.size)
    if preview:
        for name, color in [('dark', (74, 20, 40)), ('light', (250, 236, 222))]:
            bg = Image.new('RGBA', row.size, color + (255,))
            bg.alpha_composite(row)
            bg.convert('RGB').resize((720, row.height // 2)).save(preview / f'kac_kalp_{theme}_{name}.png')
registry.write_text(reg)
print('seams', seams)
