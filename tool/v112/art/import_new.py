#!/usr/bin/env python3
"""ATCHA 1.1, avatar art wave 2 ("v112"): key, split, finish and import new Hilo & Selo scenes.

Source images are the ChatGPT results (1254 px square, flat green) saved as <sheet>.png in RAW
(env ATCHA_V112_RAW, default: the session scratchpad). One sheet holds one or two full-body
scenes side by side with a wide green gap. The raw sheets are not in the repo (they are large);
what is in the repo is the manifest below, the log (LOG.md) and the finished WebP files.

Steps (the same order every run, so the import can be repeated):
  1. key_green.key      green -> alpha, despill            (docs/release-1.1/design-v2/tools)
  2. split_chars.split  the two scenes of a sheet (connected components), or the largest blob
  3. finish.clean       green fringe, lilac rim on light clothing, specks
  4. crop to the figure; resize: standing 640 px tall, resting <= 860 wide and <= 720 tall
  5. bake the soft contact shadow (import_pair.shadowed, same as the 1.1 set) + 18 px padding
  6. WebP quality stepped down until <= 150 KB; longest side <= 900 px
  7. also write the full-resolution cut-out (no shadow, <= 1000 px) to
     docs/release-1.1/design-v2/avatars/scene_<name>.webp, like the original set
  8. print the Dart rows for lib/design/art/love.dart

usage (from the repo root; run through tool/v111/heavy.sh, it is memory-hungry on an 8 GB Mac):
  tool/v111/heavy.sh python3 tool/v112/art/import_new.py              # every sheet whose source exists
  tool/v111/heavy.sh python3 tool/v112/art/import_new.py A_hug        # one sheet
  tool/v111/heavy.sh python3 tool/v112/art/import_new.py --key-only   # cut-outs only, for the gate
  python3 tool/v112/art/import_new.py --list                          # the manifest
Only ACCEPTED scenes (see LOG.md) are in ACCEPT; a sheet may hold one accepted and one rejected scene.
Never deletes or overwrites an existing cast file: it refuses to touch a name that is not new.
"""
import os, sys, json

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
TOOLS = os.path.join(ROOT, 'docs/release-1.1/design-v2/tools')
sys.path.insert(0, TOOLS)
sys.path.insert(0, os.path.join(ROOT, 'tool/v110/art'))
from PIL import Image
import numpy as np
from scipy import ndimage as ndi
import key_green, split_chars, finish          # noqa: E402
import import_pair                              # noqa: E402  (shadowed, constants)

RAW = os.environ.get(
    'ATCHA_V112_RAW',
    '/private/tmp/claude-501/-Users-selmanyilmaz-atcha-run/2976baa4-118a-4bc2-b01d-7e4a957b9752/scratchpad/gen',
)
KEYED = os.path.join(RAW, 'keyed')
DST = os.path.join(ROOT, 'assets/atcha/cast')
DOCS = os.path.join(ROOT, 'docs/release-1.1/design-v2/avatars')
MAX_KB = 150
MAX_SIDE = 900

# sheet -> (left scene, right scene or None). The names become assets/atcha/cast/love_<name>.webp.
SHEETS = {}
# scenes that sit or lie (they bring their own ground and stay wide): love.dart `rests: true`
RESTS = set()
# scenes accepted by the likeness gate; a scene not listed here is never written (see LOG.md)
ACCEPT = set()
GREENFIX = set()

manifest_path = os.path.join(HERE, 'manifest.json')
if os.path.exists(manifest_path):
    with open(manifest_path) as f:
        m = json.load(f)
    SHEETS = {k: tuple(v) for k, v in m['sheets'].items()}
    RESTS = set(m['rests'])
    ACCEPT = set(m['accept'])
    GREENFIX = set(m.get('greenfix', []))


def keyed_scenes(sheet):
    """Key one sheet and return its scenes as RGBA images, left to right."""
    src = os.path.join(RAW, sheet + '.png')
    if not os.path.exists(src):
        src = os.path.join(RAW, sheet + '.jpeg')
    os.makedirs(KEYED, exist_ok=True)
    outs = split_chars.split(src, os.path.join(KEYED, sheet), 0.05)
    return [Image.open(p).convert('RGBA') for p, _ in outs]


def _lab(rgb):
    """sRGB (0..255, float, ...x3) -> CIE Lab (D65)."""
    c = rgb / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], axis=-1)


def _rgb(lab):
    fy = (lab[..., 0] + 16) / 116
    fx = fy + lab[..., 1] / 500
    fz = fy - lab[..., 2] / 200
    f = np.stack([fx, fy, fz], axis=-1)
    xyz = np.where(f ** 3 > 0.008856, f ** 3, (f - 16 / 116) / 7.787) * np.array([0.95047, 1.0, 1.08883])
    m = np.linalg.inv(np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]]))
    c = xyz @ m.T
    c = np.where(c > 0.0031308, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - 0.055, 12.92 * c)
    return np.clip(c * 255.0, 0, 255)


def warm_rim(im, band=12, reach=40):
    """The green backdrop lights the edge of pale clothing and shoes: after keying it is a grey-lilac or
    greenish rim, darkest on the shaded side. Keep the rim's lightness (the shading), but take its colour
    (Lab a and b) from the nearest pixel deeper inside the figure whenever the rim is bluer or greener
    than that pixel. Alpha is untouched."""
    a = np.asarray(im.convert('RGBA')).astype(np.float32)
    alpha = a[..., 3]
    solid = alpha >= 230
    d_in = ndi.distance_transform_edt(solid)
    deep = d_in > band + 2
    if deep.sum() < 500:
        return im
    d_ref, idx = ndi.distance_transform_edt(~deep, return_indices=True)
    rim = (alpha > 20) & (d_in <= band) & (d_ref <= reach)
    if not rim.any():
        return im
    iy, ix = idx[0][rim], idx[1][rim]
    pix = _lab(a[rim][:, :3])
    ref = _lab(a[iy, ix][:, :3])
    da, db = ref[:, 1] - pix[:, 1], ref[:, 2] - pix[:, 2]
    w = np.clip((np.maximum(da, db) - 3.0) / 8.0, 0, 1)      # only bluer / greener than the inside
    # dark hair keyed from green turns brick-red at its tips (despill removes the green and leaves red):
    # a dark rim that is redder than the hair inside it takes the hair's colour as well
    red = np.clip((pix[:, 1] - ref[:, 1] - 5.0) / 8.0, 0, 1) * (pix[:, 0] < 50)
    w = np.maximum(w, red)
    lab = pix.copy()
    lab[:, 1] = pix[:, 1] + (ref[:, 1] - pix[:, 1]) * w
    lab[:, 2] = pix[:, 2] + (ref[:, 2] - pix[:, 2]) * w
    out = a.copy()
    out[rim, :3] = _rgb(lab)
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), 'RGBA')


def clean(im, speck_frac=0.004):
    """finish.clean with one change. Its 'ring' step (green contamination of orange hair tips) also
    fires on cream and white clothing (g is close to r there), cuts that rim's alpha by up to 20 % and
    leaves a translucent grey halo that shows on the dark theme. Here it only fires where blue is far
    below green (a hair tip mixed with green), never on pale clothing, shoes or the white of a shirt."""
    im = im.convert('RGBA')
    a = np.asarray(im).astype(np.float32)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    transparent = al < 30
    near = ndi.binary_dilation(transparent, iterations=7) & (al > 0)
    near2 = ndi.binary_dilation(transparent, iterations=16) & (al > 0)
    gn = g - np.maximum(r, b)
    t = np.clip((g - 0.80 * r) / 255.0, 0, 1)
    ring = near2 & (t > 0.05) & (b < r) & (b < 0.62 * g)
    al = np.where(ring, al * (1 - np.clip((t - 0.05) * 6.0, 0, 1)), al)
    g = np.where(ring, np.minimum(g, 0.84 * r + 6), g)
    kill = near & (gn > 14)
    al = np.where(kill, 0, al)
    cast = near & (gn > 0) & ~kill
    blue = b >= r
    target = np.where(blue, (r + b) / 2.0 + 2, np.maximum(r, b) * 0.92 + 4)
    g2 = np.where(cast, np.minimum(g, target), g)
    g2 = np.minimum(g2, np.where(near, np.where(blue, (r + b) / 2.0 + 6, np.maximum(r, b) + 4), g2))
    res = Image.fromarray(np.dstack([r, g2, b, al]).clip(0, 255).astype(np.uint8), 'RGBA')
    res = finish.spill_rim(finish.spill_rim(res, 26), 11)
    m = np.asarray(res.getchannel('A')) > 40
    lab, n = ndi.label(ndi.binary_dilation(m, iterations=2))
    if n > 1:
        sizes = ndi.sum(m, lab, range(1, n + 1))
        keep = np.isin(lab, [i + 1 for i, sz in enumerate(sizes) if sz >= sizes.max() * speck_frac])
        arr = np.asarray(res).copy()
        arr[..., 3] = np.where(keep, arr[..., 3], 0)
        res = Image.fromarray(arr, 'RGBA')
    return res


def green_hair(im):
    """Hair strands in front of a gap in the figure pick up the backdrop: olive-yellow patches in copper
    curls (hue 40-50 degrees, g above 0.82 r, blue low). Copper and honey hair keeps g below 0.8 r, so
    such pixels get g pulled down to 0.72 r (the hair's own ratio). Only for scenes listed under
    "greenfix" in manifest.json (a scene with olive trousers or a sage top would be repainted)."""
    a = np.asarray(im.convert('RGBA')).astype(np.float32).copy()
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    sat = (mx - mn) / np.maximum(mx, 1)
    bad = (al > 0) & (g > 0.82 * r) & (b < 0.5 * g) & (sat > 0.5) & (r > g * 0.5)
    a[..., 1] = np.where(bad, np.minimum(g, 0.72 * r), g)
    return Image.fromarray(a.clip(0, 255).astype(np.uint8), 'RGBA')


def finish_crop(im, greenfix=False):
    im = warm_rim(clean(im))
    if greenfix:
        im = green_hair(im)
    bb = im.getchannel('A').point(lambda v: 255 if v > 12 else 0).getbbox()
    return im.crop(bb)


def webp_under(im, path, kb=MAX_KB):
    """Save as WebP, stepping the quality down until the file is small enough."""
    for q in (88, 84, 80, 76, 72, 68, 64, 60):
        import_pair.save_webp(im, path, q)
        if os.path.getsize(path) <= kb * 1024:
            return q
    return q


def import_scene(name, im, greenfix=False):
    dst = os.path.join(DST, f'love_{name}.webp')
    if os.path.exists(dst) and os.environ.get('ATCHA_V112_REDO') != name:
        # an existing file is only replaced when it is this wave's own file and the caller asks for it
        print(f'  keep existing {dst} (set ATCHA_V112_REDO={name} to redo your own file)')
        return None
    im = finish_crop(im, greenfix)
    # docs copy: full-resolution cut-out without the shadow (like scene_<name>.webp of the 1.1 set)
    s = min(1.0, 1000 / max(im.size))
    big = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
    os.makedirs(DOCS, exist_ok=True)
    big.save(os.path.join(DOCS, f'scene_{name}.webp'), quality=90, method=6)
    wide = name in RESTS or im.width > im.height * 1.05
    if wide:
        sc = import_pair.WIDE_W / im.width if im.width > import_pair.WIDE_W else 1.0
        if im.height * sc > 720:
            sc = 720 / im.height
    else:
        sc = import_pair.STAND_H / im.height
    out = im.resize((max(1, round(im.width * sc)), max(1, round(im.height * sc))), Image.LANCZOS)
    out = import_pair.shadowed(out)
    if max(out.size) > MAX_SIDE:
        r = MAX_SIDE / max(out.size)
        out = out.resize((round(out.width * r), round(out.height * r)), Image.LANCZOS)
    q = webp_under(out, dst)
    kb = os.path.getsize(dst) // 1024
    print(f'  love_{name}.webp {out.width}x{out.height} q{q} {kb} KB rests={wide}')
    return (name, out.width, out.height, wide)


def main(argv):
    if '--list' in argv:
        print(json.dumps({'sheets': SHEETS, 'rests': sorted(RESTS), 'accept': sorted(ACCEPT)}, indent=1))
        return
    only = {a for a in argv if not a.startswith('-')}
    key_only = '--key-only' in argv
    rows = []
    for sheet, names in SHEETS.items():
        if only and sheet not in only:
            continue
        if not any(os.path.exists(os.path.join(RAW, sheet + e)) for e in ('.png', '.jpeg', '.jpg')):
            continue
        print(sheet)
        scenes = keyed_scenes(sheet)
        if key_only:
            # for the likeness gate: the cleaned cut-outs, one PNG per scene (gate_sheet.py reads them)
            for i, im in enumerate(scenes):
                finish_crop(im).save(os.path.join(KEYED, f'{sheet}_{i + 1}_c.png'))
                print(f'  {sheet}_{i + 1}_c.png')
            continue
        for nm, im in zip(names, scenes):
            if nm is None or nm not in ACCEPT:
                print(f'  skip {nm} (not accepted)')
                continue
            row = import_scene(nm, im, nm in GREENFIX)
            if row:
                rows.append(row)
    print('// love.dart rows (name, width, height, rests)')
    for n, w, h, r in rows:
        print(f"  {n}('love_{n}', {w}, {h}{', rests: true' if r else ''}),")


if __name__ == '__main__':
    main(sys.argv[1:])
