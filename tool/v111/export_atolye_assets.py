#!/usr/bin/env python3
"""Exports the Atölye board's own icon set and paper-cut objects into the app.

  assets/atcha/icons/<name>.svg      tintable (black strokes, 24 x 24); blob_<key>.svg for the tab blobs
  assets/atcha/objects/<name>_<hue>.webp   64 x 64 art at 3x with its paper shadow, transparent

The sources are docs/release-1.1/design-v2/src/{icons,objects}.py (original work, nothing from
Material, Phosphor or Fluent). Objects are rendered once by headless Chrome (their shadow is an SVG
filter Flutter cannot draw), icons stay vector so the app can colour them.

  python3 tool/v111/export_atolye_assets.py
"""
import os, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'docs/release-1.1/design-v2/src'
sys.path.insert(0, str(SRC))
import icons as I  # noqa: E402
import objects as O  # noqa: E402
from PIL import Image  # noqa: E402

ICON_DIR = ROOT / 'assets/atcha/icons'
OBJ_DIR = ROOT / 'assets/atcha/objects'
ICON_DIR.mkdir(parents=True, exist_ok=True)
OBJ_DIR.mkdir(parents=True, exist_ok=True)

# ── icons ────────────────────────────────────────────────────────────────────
for name, (body, _blob) in I.ICONS.items():
    body = body.replace('currentColor', '#000000')
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
           '<g fill="none" stroke="#000000" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">'
           f'{body}</g></svg>')
    (ICON_DIR / f'{name}.svg').write_text(svg)
for key, d in I.BLOBS.items():
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path d="{d}" fill="#000000"/></svg>'
    (ICON_DIR / f'blob_{key}.svg').write_text(svg)
print('icons', len(I.ICONS), 'blobs', len(I.BLOBS))

# ── objects: one transparent sheet, cropped ──────────────────────────────────
CELL = 96            # css px per cell; the object is 64 css px, centred
SCALE = 3            # 192 px per object
names, hues = O.NAMES, list(O.HUES)
cells = []
for r, h in enumerate(hues):
    for c, n in enumerate(names):
        body = O._o(n, h)
        cells.append(
            f'<svg style="position:absolute;left:{c*CELL+16}px;top:{r*CELL+16}px" width="64" height="64" '
            f'viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">{O.DEFS}{body}</svg>')
W, H = CELL * len(names), CELL * len(hues)
html = (f'<!doctype html><meta charset="utf-8"><body style="margin:0;background:transparent;width:{W}px;height:{H}px;'
        f'position:relative">{"".join(cells)}</body>')
tmp = Path(tempfile.mkdtemp(prefix='atcha-objects-')) / 'sheet.html'
tmp.write_text(html)
png = tmp.parent / 'sheet.png'
chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
subprocess.run([chrome, '--headless=new', '--disable-gpu', '--hide-scrollbars',
                f'--user-data-dir={tmp.parent}/profile', '--default-background-color=00000000',
                f'--force-device-scale-factor={SCALE}', f'--window-size={W},{H}',
                '--virtual-time-budget=4000', f'--screenshot={png}', f'file://{tmp}'],
               check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
sheet = Image.open(png).convert('RGBA')
assert sheet.size == (W * SCALE, H * SCALE), (sheet.size, (W * SCALE, H * SCALE))
for r, h in enumerate(hues):
    for c, n in enumerate(names):
        x, y = c * CELL * SCALE, r * CELL * SCALE
        cell = sheet.crop((x, y, x + CELL * SCALE, y + CELL * SCALE))
        # the object plus room for its shadow: 64 css px + 16 each side, trimmed to 80 x 84
        cell = cell.crop((8 * SCALE, 8 * SCALE, 88 * SCALE, 92 * SCALE))
        cell.save(OBJ_DIR / f'{n}_{h}.webp', 'WEBP', quality=92, method=6)
print('objects', len(names) * len(hues))
