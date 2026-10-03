#!/usr/bin/env python3
"""Inventory of the Atcha art candidates (read-only).

    python3 tool/assets/inventory.py SOURCE_DIR WORK_DIR

Scans SOURCE_DIR (non-recursive, or SOURCE_DIR/sources when it exists) for
`<n>.<ext>` and `<n>v<k>.<ext>` (n = 1..56, ext = jpg/jpeg/png/webp, any
case), groups them by ID and writes, under WORK_DIR:

* inventory.json   every candidate: id, file, variant, format, width,
                   height, bytes, sha256, mode (RGB/RGBA/…), has_alpha
* sheets/id_NN.png one labelled sheet per ID (all candidates side by side,
                   with the twin's candidates on a second row)
* sheets/missing.txt IDs with no candidate

Source files are opened read-only and never written, moved or renamed.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

PATTERN = re.compile(r'^(\d{1,2})(?:v(\d+))?\.(jpg|jpeg|png|webp)$', re.I)
ROOT = Path(__file__).resolve().parents[2]
FONT = ROOT / 'assets/fonts/Inter-SemiBold.ttf'


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def scan(src: Path):
    if (src / 'sources').is_dir():
        src = src / 'sources'
    rows = []
    for p in sorted(src.iterdir()):
        if not p.is_file():
            continue
        m = PATTERN.match(p.name)
        if not m:
            continue
        n = int(m.group(1))
        if not 1 <= n <= 56:
            continue
        with Image.open(p) as im:
            w, h = im.size
            mode = im.mode
            fmt = im.format
            alpha = mode in ('RGBA', 'LA', 'PA') or 'transparency' in im.info
        rows.append(dict(
            id=n,
            file=p.name,
            variant=int(m.group(2) or 1),
            ext=m.group(3).lower(),
            format=fmt,
            width=w,
            height=h,
            bytes=p.stat().st_size,
            sha256=sha256(p),
            mode=mode,
            has_alpha=alpha,
        ))
    return src, rows


def sheet(src: Path, rows, out: Path, title: str):
    tile_h = 520
    font = ImageFont.truetype(str(FONT), 20)
    small = ImageFont.truetype(str(FONT), 15)
    groups = {}
    for r in rows:
        groups.setdefault(r['id'], []).append(r)
    lines = []
    for n in sorted(groups):
        tiles = []
        for r in sorted(groups[n], key=lambda r: (r['variant'], r['file'])):
            with Image.open(src / r['file']) as im:
                im = im.convert('RGBA')
                scale = tile_h / im.height
                im = im.resize((max(1, int(im.width * scale)), tile_h))
            # Checkerboard behind, so alpha is visible.
            bg = Image.new('RGBA', im.size, (120, 120, 120, 255))
            d = ImageDraw.Draw(bg)
            for y in range(0, im.height, 16):
                for x in range(0, im.width, 16):
                    if (x // 16 + y // 16) % 2:
                        d.rectangle([x, y, x + 15, y + 15], fill=(160, 160, 160, 255))
            bg.alpha_composite(im)
            label = (f"#{r['id']} {r['file']}  {r['width']}x{r['height']}  "
                     f"{r['bytes'] // 1024} KB{'  alpha' if r['has_alpha'] else ''}")
            tiles.append((label, bg.convert('RGB')))
        lines.append(tiles)
    width = max(sum(t.width + 16 for _, t in line) for line in lines) + 16
    height = sum(tile_h + 44 for _ in lines) + 56
    out_im = Image.new('RGB', (width, height), (30, 26, 26))
    d = ImageDraw.Draw(out_im)
    d.text((16, 14), title, font=font, fill=(250, 240, 230))
    y = 52
    for line in lines:
        x = 16
        for label, t in line:
            d.text((x, y), label, font=small, fill=(235, 220, 210))
            out_im.paste(t, (x, y + 22))
            x += t.width + 16
        y += tile_h + 44
    out_im.save(out)


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    src, work = Path(sys.argv[1]).expanduser(), Path(sys.argv[2])
    src, rows = scan(src)
    work.mkdir(parents=True, exist_ok=True)
    (work / 'sheets').mkdir(exist_ok=True)
    json.dump(dict(source=str(src), candidates=rows), (work / 'inventory.json').open('w'), indent=1)
    found = {r['id'] for r in rows}
    missing = [n for n in range(1, 57) if n not in found]
    (work / 'sheets' / 'missing.txt').write_text(' '.join(map(str, missing)) + '\n')
    for odd in range(1, 57, 2):
        pair = [r for r in rows if r['id'] in (odd, odd + 1)]
        if pair:
            sheet(src, pair, work / 'sheets' / f'pair_{odd:02d}_{odd + 1:02d}.png',
                  f'IDs {odd} (BORDO) / {odd + 1} (GÜNEŞ): every candidate')
    multi = sorted({n for n in found if sum(1 for r in rows if r['id'] == n) > 1})
    print(f'{len(rows)} candidates for {len(found)} IDs; missing: {missing or "none"}')
    print(f'IDs with several candidates: {multi}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
