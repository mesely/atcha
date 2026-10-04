#!/usr/bin/env python3
"""Builds the production art from the selected candidates (deterministic).

    python3 tool/assets/build_assets.py SOURCE_DIR WORK_DIR [--only 31,32]

Reads
  tool/assets/asset_spec.json   the semantic 1–56 map (what each ID is for)
  tool/assets/selection.json    the reviewed choice per ID: source file, why,
                                rejected candidates, integration mode and
                                processing parameters
  WORK_DIR/inventory.json       from inventory.py (hashes of every candidate)

Writes
  assets/atcha/<category>/<key>_<theme>.webp   production derivatives
  tool/assets/final_asset_manifest.json        everything above + outputs
  docs/final-asset-selection.md                the human-readable record
  lib/design/art/atcha_artwork_data.g.dart     built files and pixel sizes
  screenshots/assets_review/*.png              QA sheets (gitignored)

Integration modes (see docs/asset-integration.md):
  A  transparent isolated object: background keyed out with a soft matte and
     de-spill, only where the review showed it is safe for the glass
  B  theme-blended art: the original background kept, the outer edge
     feathered to transparent so no rectangle shows on the page
  C  full-bleed scene: kept opaque, used edge to edge as hero art

Sources are only read. A chosen file whose SHA-256 differs from the
inventory aborts the build.
"""
import hashlib
import json
import os
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO = Path(__file__).resolve().parents[2]
# ATCHA_ASSETS_OUT redirects every output (for dry runs and tests).
ROOT = Path(os.environ.get('ATCHA_ASSETS_OUT', REPO))
SPEC = REPO / 'tool/assets/asset_spec.json'
SELECTION = Path(os.environ.get('ATCHA_ASSETS_SELECTION', REPO / 'tool/assets/selection.json'))
MANIFEST = ROOT / 'tool/assets/final_asset_manifest.json'
DOC = ROOT / 'docs/final-asset-selection.md'
DART_SIZES = ROOT / 'lib/design/art/atcha_artwork_data.g.dart'
REVIEW = ROOT / 'screenshots/assets_review'
FONT = REPO / 'assets/fonts/Inter-SemiBold.ttf'

# Page colors the art must sit on (the worlds' mid tones).
PAGE = {'red': (0x3F, 0x0F, 0x24), 'sun': (0xFF, 0xF0, 0xC9)}
DEFAULT_MAX_SIDE = 1440
WEBP = dict(quality=92, method=6)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def border_color(rgb: np.ndarray, band: float = 0.03) -> tuple:
    """Median color of the outer band: the art's own background."""
    h, w, _ = rgb.shape
    b = max(2, int(min(h, w) * band))
    edge = np.concatenate([
        rgb[:b].reshape(-1, 3), rgb[-b:].reshape(-1, 3),
        rgb[:, :b].reshape(-1, 3), rgb[:, -b:].reshape(-1, 3),
    ])
    return tuple(int(v) for v in np.median(edge, axis=0))


def feather_mask(w: int, h: int, feather: float, shape: str) -> Image.Image:
    """1 inside, falling smoothly to 0 at the edge over `feather` of the
    shorter side. `rect` keeps the corners soft; `ellipse` vignettes."""
    f = max(1.0, feather * min(w, h))
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    if shape == 'ellipse':
        nx = (xs - (w - 1) / 2) / (w / 2)
        ny = (ys - (h - 1) / 2) / (h / 2)
        r = np.sqrt(nx * nx + ny * ny)
        inner = 1 - 2 * f / min(w, h)
        t = np.clip((1 - r) / max(1e-6, 1 - inner), 0, 1)
    else:
        d = np.minimum.reduce([xs, ys, (w - 1) - xs, (h - 1) - ys])
        t = np.clip(d / f, 0, 1)
    t = t * t * (3 - 2 * t)  # smoothstep
    return Image.fromarray((t * 255).astype(np.uint8), 'L')


def background_model(rgb: np.ndarray, kind: str, band: float = 0.04) -> np.ndarray:
    """A per-pixel estimate of a graded backdrop, from the image border only
    (the subject never touches it).

    `rows`: each row's median of the left and right bands, blended across
    the width (a vertical gradient, e.g. a backdrop fading into a floor).
    `quad`: a quadratic surface in x, y fitted to the whole border band
    (a radial vignette)."""
    h, w, _ = rgb.shape
    src = rgb.astype(np.float32)
    b = max(2, int(min(h, w) * band))
    if kind == 'rows':
        left = np.median(src[:, :b], axis=1)
        right = np.median(src[:, -b:], axis=1)
        t = np.linspace(0, 1, w, dtype=np.float32)[None, :, None]
        model = left[:, None, :] * (1 - t) + right[:, None, :] * t
        return np.asarray(Image.fromarray(np.clip(model, 0, 255).astype(np.uint8))
                          .filter(ImageFilter.GaussianBlur(b)), np.float32)
    if kind == 'quad':
        ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
        xs, ys = xs / w - 0.5, ys / h - 0.5
        mask = np.zeros((h, w), bool)
        mask[:b], mask[-b:], mask[:, :b], mask[:, -b:] = True, True, True, True
        basis = np.stack([np.ones_like(xs), xs, ys, xs * xs, ys * ys, xs * ys], axis=-1)
        coef, *_ = np.linalg.lstsq(basis[mask], src[mask], rcond=None)
        return np.clip(basis @ coef, 0, 255)
    raise SystemExit(f'unknown key_model {kind}')


def key_out(rgb: np.ndarray, bg, low: float, high: float) -> Image.Image:
    """Mode A: alpha from the distance to the background color, a soft
    ramp between `low` and `high`, then de-spill (remove the background
    tint from semi-transparent pixels) so no fringe of it remains. `bg` is
    one color, or a per-pixel model (`background_model`) for a graded
    backdrop."""
    src = rgb.astype(np.float32)
    bgv = np.array(bg, np.float32)
    dist = np.sqrt(((src - bgv) ** 2).sum(axis=2))
    a = np.clip((dist - low) / max(1e-6, high - low), 0, 1)
    a_img = Image.fromarray((a * 255).astype(np.uint8), 'L').filter(ImageFilter.GaussianBlur(1.2))
    a = np.asarray(a_img, np.float32) / 255
    safe = np.maximum(a, 1e-3)[..., None]
    fg = np.clip((src - (1 - a[..., None]) * bgv) / safe, 0, 255)
    out = np.dstack([fg, a * 255]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')


def process(src_path: Path, sel: dict) -> tuple:
    with Image.open(src_path) as im:
        im = im.convert('RGBA') if im.mode in ('RGBA', 'LA', 'PA') else im.convert('RGB')
    crop = sel.get('crop')
    if crop:
        l, t, r, b = crop
        im = im.crop((round(l * im.width), round(t * im.height),
                      round(r * im.width), round(b * im.height)))
    max_side = sel.get('max_side', DEFAULT_MAX_SIDE)
    scale = min(1.0, max_side / max(im.size))
    if scale < 1:
        im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    rgb = np.asarray(im.convert('RGB'))
    edge = border_color(rgb)
    mode = sel['mode']
    if mode == 'C':
        out = im.convert('RGB')
    elif mode == 'B':
        mask = feather_mask(im.width, im.height, sel.get('feather', 0.1), sel.get('feather_shape', 'rect'))
        if im.mode == 'RGBA':
            mask = Image.fromarray(np.minimum(np.asarray(mask), np.asarray(im.getchannel('A'))))
        out = im.convert('RGB').copy()
        out.putalpha(mask)
    elif mode == 'A':
        if im.mode == 'RGBA' and sel.get('keep_alpha', True):
            out = im
        else:
            model = sel.get('key_model')
            bg = background_model(rgb, model) if model else tuple(sel.get('key_color', edge))
            out = key_out(rgb, bg, sel.get('key_low', 18), sel.get('key_high', 60))
            if sel.get('feather'):
                # A last soft edge, so nothing the key left reaches the border.
                mask = feather_mask(out.width, out.height, sel['feather'], sel.get('feather_shape', 'rect'))
                alpha = np.minimum(np.asarray(mask), np.asarray(out.getchannel('A')))
                out.putalpha(Image.fromarray(alpha))
    else:
        raise SystemExit(f'unknown mode {mode}')
    return out, edge


def save(out: Image.Image, dest: Path):
    dest.parent.mkdir(parents=True, exist_ok=True)
    kw = dict(WEBP)
    if out.mode == 'RGBA':
        kw['alpha_quality'] = 100
    out.save(dest, 'WEBP', **kw)


def review_sheets(entries):
    REVIEW.mkdir(parents=True, exist_ok=True)
    font = ImageFont.truetype(str(FONT), 18)
    th = 360

    def tile(e):
        with Image.open(ROOT / e['output']) as im:
            im = im.convert('RGBA')
            im = im.resize((round(im.width * th / im.height), th), Image.LANCZOS)
        bg = Image.new('RGBA', im.size, PAGE[e['theme']] + (255,))
        bg.alpha_composite(im)
        return bg.convert('RGB')

    def grid(items, cols, name, title):
        tiles = [(f"#{e['id']} {e['key']} ({e['theme']})", tile(e)) for e in items]
        if not tiles:
            return
        tw = max(t.width for _, t in tiles)
        rows = (len(tiles) + cols - 1) // cols
        sheet = Image.new('RGB', (cols * (tw + 16) + 16, rows * (th + 40) + 60), (24, 22, 22))
        d = ImageDraw.Draw(sheet)
        d.text((16, 16), title, font=font, fill=(250, 240, 230))
        for i, (label, t) in enumerate(tiles):
            x = 16 + (i % cols) * (tw + 16)
            y = 52 + (i // cols) * (th + 40)
            d.text((x, y), label, font=font, fill=(235, 220, 210))
            sheet.paste(t, (x, y + 24))
        sheet.save(REVIEW / name)

    built = [e for e in entries if (ROOT / e['output']).exists()]
    grid([e for e in built if e['theme'] == 'red'], 4, 'all_red.png', 'All BORDO assets, on the red page')
    grid([e for e in built if e['theme'] == 'sun'], 4, 'all_sun.png', 'All GÜNEŞ assets, on the sun page')
    grid(sorted(built, key=lambda e: e['id']), 4, 'pairs.png', 'Pairs 1/2 … 55/56')


def write_doc(entries):
    lines = [
        '# Final asset selection',
        '',
        'Generated by `tool/assets/build_assets.py` from `tool/assets/asset_spec.json`',
        '(what each ID is for) and `tool/assets/selection.json` (the reviewed choice).',
        'Odd IDs are BORDO (red), even IDs are GÜNEŞ (sun); each even ID is the twin',
        'of the odd ID before it. The source masters stay outside the repository; only',
        'the production derivatives below are committed.',
        '',
        '| ID | Concept | Theme | Candidates | Chosen | Why | Rejected | Source | Output | Mode | Integration | SHA-256 (output) |',
        '|---|---|---|---|---|---|---|---|---|---|---|---|',
    ]
    for e in entries:
        s = e.get('selection') or {}
        cands = ', '.join(c['file'] for c in e.get('candidates', [])) or '—'
        rej = '; '.join(f'{k}: {v}' for k, v in (s.get('rejected') or {}).items()) or '—'
        src = e.get('source') or {}
        out = e.get('output_info') or {}
        lines.append('| {id} | {name} | {theme} | {cands} | {chosen} | {why} | {rej} | {sdim} | `{out}` {odim} | {mode} | {targets} | `{sha}` |'.format(
            id=e['id'], name=e['name'], theme='BORDO' if e['theme'] == 'red' else 'GÜNEŞ',
            cands=cands, chosen=s.get('file', '**pending**'), why=s.get('reason', '—'),
            rej=rej, sdim=f"{src.get('width', '?')}×{src.get('height', '?')}" if src else '—',
            out=e['output'], odim=f"({out.get('width')}×{out.get('height')})" if out else '',
            mode=s.get('mode', '—'), targets='; '.join(e['integration_targets']),
            sha=(out.get('sha256') or '')[:16] or '—'))
    lines += ['', 'Processing strategy per mode is described in `docs/asset-integration.md`.', '']
    DOC.write_text('\n'.join(lines))


def write_dart_sizes(entries):
    """The Dart table of built files and their pixel sizes (AtchaArtwork)."""
    rows = sorted((e['output'], e['output_info']['width'], e['output_info']['height'])
                  for e in entries if e.get('output_info'))
    lines = [
        '// GENERATED by tool/assets/build_assets.py. Do not edit by hand.',
        '//',
        '// Pixel size (width, height) of every built production file under',
        "// assets/atcha/, so layouts know each image's aspect ratio before it decodes.",
        '// A concept missing here is not built yet (AtchaArt shows its fallback).',
        '',
    ]
    if not rows:
        lines.append('const atchaArtworkSizes = <String, (int, int)>{};')
    else:
        lines.append('const atchaArtworkSizes = <String, (int, int)>{')
        lines += [f"  '{path}': ({w}, {h})," for path, w, h in rows]
        lines.append('};')
    DART_SIZES.parent.mkdir(parents=True, exist_ok=True)
    DART_SIZES.write_text('\n'.join(lines) + '\n')


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    src_dir = Path(sys.argv[1]).expanduser()
    if (src_dir / 'sources').is_dir():
        src_dir = src_dir / 'sources'
    work = Path(sys.argv[2])
    only = None
    if '--only' in sys.argv:
        only = {int(x) for x in sys.argv[sys.argv.index('--only') + 1].split(',')}
    spec = json.loads(SPEC.read_text())
    selection = json.loads(SELECTION.read_text()) if SELECTION.exists() else {}
    inventory = json.loads((work / 'inventory.json').read_text())['candidates']
    by_file = {c['file']: c for c in inventory}
    previous = {e['id']: e for e in json.loads(MANIFEST.read_text())['entries']} if MANIFEST.exists() else {}

    entries = []
    for e in spec['entries']:
        e = dict(e)
        e['candidates'] = [c for c in inventory if c['id'] == e['id']]
        sel = selection.get(str(e['id']))
        e['selection'] = sel
        if sel and (only is None or e['id'] in only):
            c = by_file.get(sel['file'])
            if c is None or c['id'] != e['id']:
                raise SystemExit(f"#{e['id']}: chosen file {sel['file']} is not a candidate for this ID")
            path = src_dir / sel['file']
            if sha256_file(path) != c['sha256']:
                raise SystemExit(f"#{e['id']}: {sel['file']} changed since the inventory")
            out, edge = process(path, sel)
            dest = ROOT / e['output']
            save(out, dest)
            with Image.open(dest) as check:
                check.load()
                w, h, mode = check.width, check.height, check.mode
            e['source'] = dict(file=c['file'], width=c['width'], height=c['height'], sha256=c['sha256'])
            e['output_info'] = dict(width=w, height=h, mode=mode, bytes=dest.stat().st_size,
                                    sha256=sha256_file(dest), edge_color='#%02X%02X%02X' % edge)
        elif e['id'] in previous and previous[e['id']].get('output_info'):
            e['source'] = previous[e['id']].get('source')
            e['output_info'] = previous[e['id']]['output_info']
        entries.append(e)

    selected = sum(1 for e in entries if e.get('selection'))
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    DOC.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST.write_text(json.dumps(dict(
        version=1, rule=spec['rule'], selected=selected, total=len(entries), entries=entries,
    ), indent=1, ensure_ascii=False) + '\n')
    write_doc(entries)
    write_dart_sizes(entries)
    review_sheets(entries)
    print(f'{selected}/56 selected; outputs: {sum(1 for e in entries if e.get("output_info"))}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
