"""Edge clean-up for keyed cut-outs: kill green fringe, small stray specks. usage: import finish; finish.clean(img)"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

def clean(im, speck_frac=0.004):
    im = im.convert('RGBA'); a = np.asarray(im).astype(np.float32)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    # edge band: opaque-ish pixels within 7px of transparency
    transparent = al < 30
    near = ndi.binary_dilation(transparent, iterations=7) & (al > 0)
    gn = g - np.maximum(r, b)
    # fringe = green-dominant pixels inside the band -> remove; milder green cast -> neutralise
    near2 = ndi.binary_dilation(transparent, iterations=16) & (al > 0)
    t = np.clip((g - 0.80 * r) / 255.0, 0, 1)          # green contamination if the true colour is orange-ish
    ring = near2 & (t > 0.05) & (b < r)
    al = np.where(ring, al * (1 - np.clip((t - 0.05) * 6.0, 0, 1)), al)
    g = np.where(ring, np.minimum(g, 0.84 * r + 6), g)
    kill = near & (gn > 14)
    al = np.where(kill, 0, al)
    cast = near & (gn > 0) & ~kill
    blue = b >= r
    target = np.where(blue, (r + b) / 2.0 + 2, np.maximum(r, b) * 0.92 + 4)
    g2 = np.where(cast, np.minimum(g, target), g)
    g2 = np.minimum(g2, np.where(near, np.where(blue, (r + b) / 2.0 + 6, np.maximum(r, b) + 4), g2))
    out = np.dstack([r, g2, b, al]).clip(0, 255).astype(np.uint8)
    res = Image.fromarray(out, 'RGBA')
    res = spill_rim(spill_rim(res, 26), 11)
    # drop tiny disconnected specks
    m = np.asarray(res.getchannel('A')) > 40
    lab, n = ndi.label(ndi.binary_dilation(m, iterations=2))
    if n > 1:
        sizes = ndi.sum(m, lab, range(1, n + 1)); keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= sizes.max() * speck_frac])
        arr = np.asarray(res).copy(); arr[..., 3] = np.where(keep, arr[..., 3], 0); res = Image.fromarray(arr, 'RGBA')
    return res


def spill_rim(im, width=26):
    """Pale clothing near a green backdrop picks up a grey-lilac rim: keep its own lightness, take hue and saturation from the nearest interior pixel."""
    a = np.asarray(im).astype(np.float32); alpha = a[..., 3]
    solid = alpha > 200
    deep = ndi.binary_erosion(solid, iterations=width)
    if deep.sum() < 500:
        return im
    mx = a[..., :3].max(axis=2); mn = a[..., :3].min(axis=2)
    sat = (mx - mn) / np.maximum(mx, 1)
    rim = (alpha > 10) & ~deep & (mx > 150) & (sat < 0.22)
    dist, idx = ndi.distance_transform_edt(~deep, return_indices=True)
    near = rim & (dist <= width + 6)
    if not near.any():
        return im
    hsv = np.asarray(Image.fromarray(a[..., :3].clip(0, 255).astype(np.uint8), 'RGB').convert('HSV')).astype(np.float32)
    iy, ix = idx[0][near], idx[1][near]
    new = hsv.copy()
    new[near, 0] = hsv[iy, ix, 0]
    new[near, 1] = np.minimum(255, hsv[iy, ix, 1] * 1.0)
    rgb = np.asarray(Image.fromarray(new.clip(0, 255).astype(np.uint8), 'HSV').convert('RGB')).astype(np.float32)
    out = a.copy(); out[near, :3] = rgb[near]
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), 'RGBA')
