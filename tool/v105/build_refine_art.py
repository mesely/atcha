#!/usr/bin/env python3
"""Key the reviewed 1.0.5 (23) Gemini originals into runtime cutouts.

usage: build_refine_art.py <originals dir> [preview dir]

  ask_<bordo|gunes>.jpeg       one object: "Kendi sorunu sor" (two speech
                               bubbles shaping one question) →
                               assets/atcha/today/custom_question_<red|sun>.webp
  topics<1|2>_<bordo|gunes>.jpeg  five objects in a row, BORDO first and its
                               GÜNEŞ twin → one cutout each, the topic pool
                               Today's cards draw from (see TopicMood):
                               assets/atcha/today/topic_<key>_<red|sun>.webp

Same keying as build_game_art.py (flat backdrop close to the theme's tile,
quadratic border fit). Sizes are registered in atcha_artwork_data.g.dart.
"""
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tool/assets'))
from build_assets import background_model, key_out  # noqa: E402

ROWS = {
    'topics1': ['romance', 'family', 'memories', 'future', 'trust'],
    'topics2': ['home', 'fun', 'talk', 'money', 'distance'],
}
src_dir = Path(sys.argv[1])
preview = Path(sys.argv[2]) if len(sys.argv) > 2 else None
registry = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
reg = registry.read_text()


def keyed(src: Path) -> Image.Image:
    im = Image.open(src).convert('RGB')
    im = im.resize((im.width // 2, im.height // 2), Image.LANCZOS)
    rgb = np.asarray(im)
    out = key_out(rgb, background_model(rgb, 'quad'), 10, 40)
    a = np.asarray(out.getchannel('A'))
    a = np.where(a < 24, 0, a).astype(np.uint8)
    out.putalpha(Image.fromarray(a))
    return out


def alpha(img: Image.Image) -> np.ndarray:
    return np.asarray(img.getchannel('A')) > 40


def box(mask: np.ndarray, x0: int = 0, pad_frac: float = 0.06) -> tuple:
    ys, xs = np.nonzero(mask)
    pad = int(pad_frac * max(xs.max() - xs.min(), ys.max() - ys.min()))
    h, w = mask.shape
    return (x0 + max(0, xs.min() - pad), max(0, ys.min() - pad),
            x0 + min(w, xs.max() + pad), min(h, ys.max() + pad))


def cuts_for(mask: np.ndarray, n: int) -> list:
    """Columns between the row's n objects, at the n-1 widest empty gaps."""
    filled = mask.any(axis=0)
    runs, start = [], None
    for x, f in enumerate(filled):
        if not f and start is None:
            start = x
        if f and start is not None:
            runs.append((start, x))
            start = None
    first, last = np.argmax(filled), len(filled) - np.argmax(filled[::-1])
    gaps = sorted([r for r in runs if r[0] > first and r[1] < last],
                  key=lambda r: r[1] - r[0], reverse=True)[:n - 1]
    cuts = [0] + sorted((s + e) // 2 for s, e in gaps) + [mask.shape[1]]
    assert len(cuts) == n + 1, f'expected {n} objects, found {len(cuts) - 1}'
    return cuts


def save(img: Image.Image, key: str, theme: str, width: int):
    global reg
    scale = width / max(img.size)
    img = img.resize((round(img.width * scale), round(img.height * scale)), Image.LANCZOS)
    dest = ROOT / f'assets/atcha/today/{key}_{theme}.webp'
    img.save(dest, quality=90, method=6, alpha_quality=100)
    path = str(dest.relative_to(ROOT))
    w, h = img.size
    reg = re.sub(r"  '" + re.escape(path) + r"': \([^\n]+\n", '', reg)
    reg = reg.replace('\n};', f"\n  '{path}': ({w}, {h}),\n}};")
    print(path, (w, h))
    if preview:
        for name, color in [('dark', (74, 20, 40)), ('light', (250, 236, 222))]:
            bg = Image.new('RGBA', img.size, color + (255,))
            bg.alpha_composite(img)
            bg.convert('RGB').save(preview / f'{key}_{theme}_{name}.png')


# Twins come from the same layout: both themes are cut with one box (the
# union of their masks), so a theme switch never moves or rescales a thing.
for name, keys in [('ask', ['custom_question']), *ROWS.items()]:
    pair = {theme: keyed(src_dir / f'{name}_{master}.jpeg')
            for master, theme in [('bordo', 'red'), ('gunes', 'sun')]}
    mask = alpha(pair['red']) | alpha(pair['sun'])
    cuts = cuts_for(mask, len(keys))
    for i, key in enumerate(keys):
        b = box(mask[:, cuts[i]:cuts[i + 1]], cuts[i])
        for theme, img in pair.items():
            save(img.crop(b), key if name == 'ask' else f'topic_{key}', theme,
                 960 if name == 'ask' else 720)
registry.write_text(reg)
