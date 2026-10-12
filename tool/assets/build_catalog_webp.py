#!/usr/bin/env python3
"""Builds the bundled WebP copies of the catalog art from the originals.

The accepted Gemini originals stay byte-for-byte in art_sources/ (not in the
app bundle). The app ships same-size WebP copies, so every crop computed from
the original dimensions stays exactly where it was. Game, quiz and flag art
(assets/atcha/games, assets/games) is not touched: a loss there would show.

  python3 tool/assets/build_catalog_webp.py
"""

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'art_sources/atcha/catalog'
OUT = ROOT / 'assets/atcha/catalog'
QUALITY = 88


def psnr(a, b):
    diff = ImageChops.difference(a.convert('RGB'), b.convert('RGB'))
    mse = sum(v * v for v in ImageStat.Stat(diff).rms) / 3
    return 99.0 if mse == 0 else 20 * math.log10(255 / math.sqrt(mse))


def main():
    before = after = 0
    worst = 99.0
    for src in sorted(SRC.rglob('*.jpeg')):
        rel = src.relative_to(SRC).with_suffix('.webp')
        out = OUT / rel
        out.parent.mkdir(parents=True, exist_ok=True)
        img = Image.open(src).convert('RGB')
        img.save(out, 'WEBP', quality=QUALITY, method=6)
        back = Image.open(out)
        assert back.size == img.size, rel
        score = psnr(img, back)
        worst = min(worst, score)
        assert score > 36, (rel, score)
        before += src.stat().st_size
        after += out.stat().st_size
        print(f'{rel}: {src.stat().st_size / 1e6:.2f} → {out.stat().st_size / 1e6:.2f} MB, PSNR {score:.1f} dB')
    print(f'total {before / 1e6:.1f} → {after / 1e6:.1f} MB, worst PSNR {worst:.1f} dB')


if __name__ == '__main__':
    main()
