#!/usr/bin/env python3
"""Keys a Gemini puppet render (a subject on a flat light-grey backdrop) into
a transparent cut-out with a soft contact shadow.

  key_cast(image) -> RGBA image, cropped to the subject (+ a small margin)

1. The backdrop is fitted from the image border (a quadratic surface).
2. Floor shadow is the backdrop scaled darker (same hue): it is recognised and
   kept apart from the subject.
3. GrabCut separates the subject from the backdrop (seeded by the colour
   distance), so pale fabric next to a pale backdrop survives.
4. Edges are eroded a pixel and softened; the floor shadow becomes
   black-with-alpha (it reads on the wine canvas and on paper alike).

Needs numpy, scipy, pillow, opencv-python-headless (a dev tool, not shipped).
"""
import cv2
import numpy as np
from PIL import Image
from scipy import ndimage as ndi


def fit_bg(rgb, band=0.04, top_only=False):
    h, w, _ = rgb.shape
    b = max(2, int(min(h, w) * band))
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    xs, ys = xs / w - 0.5, ys / h - 0.5
    mask = np.zeros((h, w), bool)
    if top_only:
        # A crop that runs off the bottom: only the top corners are backdrop.
        top = int(h * 0.55)
        mask[:b], mask[:top, :b], mask[:top, -b:] = True, True, True
    else:
        mask[:b], mask[-b:], mask[:, :b], mask[:, -b:] = True, True, True, True
    basis = np.stack([np.ones_like(xs), xs, ys, xs * xs, ys * ys, xs * ys], -1)
    coef, *_ = np.linalg.lstsq(basis[mask], rgb.astype(np.float32)[mask], rcond=None)
    return np.clip(basis @ coef, 0, 255)


def key_cast(im, shadow_gain=1.8, margin=0.04, top_only=False, fg_polys=None):
    rgb = np.asarray(im.convert('RGB'))
    h, w, _ = rgb.shape
    src = rgb.astype(np.float32)
    bg = fit_bg(rgb, top_only=top_only)
    dist = np.sqrt(((src - bg) ** 2).sum(-1))
    lum, bg_lum = src.mean(-1), bg.mean(-1)
    k = lum / np.maximum(bg_lum, 1)
    resid = np.sqrt(((src - bg * k[..., None]) ** 2).sum(-1))
    shadow_like = (resid < 9) & (k > 0.5) & (k < 0.985)

    def border_connected(m):
        lab, _ = ndi.label(m)
        ids = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
        return np.isin(lab, ids[ids > 0])

    bg_strict = border_connected((dist < 9) | shadow_like)
    if top_only:
        shadow_like = np.zeros_like(shadow_like)
    gc = np.full((h, w), cv2.GC_PR_FGD, np.uint8)
    gc[(dist < 26) & ~bg_strict] = cv2.GC_PR_BGD
    gc[ndi.binary_erosion(bg_strict, iterations=2)] = cv2.GC_BGD
    gc[(dist > 55) & ~bg_strict] = cv2.GC_FGD
    # the outer 1.5 percent is background whatever it looks like
    e = max(2, int(min(h, w) * 0.015))
    if top_only:
        gc[:e] = cv2.GC_BGD
        gc[: int(h * 0.55), :e] = cv2.GC_BGD
        gc[: int(h * 0.55), -e:] = cv2.GC_BGD
    else:
        gc[:e], gc[-e:], gc[:, :e], gc[:, -e:] = (
            cv2.GC_BGD,
            cv2.GC_BGD,
            cv2.GC_BGD,
            cv2.GC_BGD,
        )
    if fg_polys:
        # Pale clothes the same grey as the backdrop (sweatpants): the figure is
        # marked by hand, as polygons in 0..1 image coordinates, and the run is seeded.
        cv2.setRNGSeed(7)
        hint = np.zeros((h, w), np.uint8)
        for poly in fg_polys:
            cv2.fillPoly(hint, [np.array([(int(x * w), int(y * h)) for x, y in poly], np.int32)], 1)
        gc[hint > 0] = cv2.GC_FGD
    bgd, fgd = np.zeros((1, 65), np.float64), np.zeros((1, 65), np.float64)
    cv2.grabCut(cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR), gc, None, bgd, fgd, 5, cv2.GC_INIT_WITH_MASK)
    fg = (gc == cv2.GC_FGD) | (gc == cv2.GC_PR_FGD)
    # keep the largest part and fill holes
    lab, n = ndi.label(fg)
    if n > 1:
        sizes = ndi.sum(fg, lab, range(1, n + 1))
        keep = [i + 1 for i, s in enumerate(sizes) if s > 0.02 * sizes.max()]
        fg = np.isin(lab, keep)
    # Fill holes in the figure, but keep a window through it (a picture
    # frame, the gap between two arms) when what shows is the backdrop.
    filled = ndi.binary_fill_holes(fg)
    holes, nh = ndi.label(filled & ~fg)
    for i in range(1, nh + 1):
        m = holes == i
        if m.sum() > 400 and dist[m].mean() < 14:
            continue
        fg = fg | m
    alpha = fg.astype(np.float32)
    alpha = ndi.uniform_filter(ndi.minimum_filter(alpha, size=3), size=3)
    alpha = np.clip((alpha - 0.15) / 0.7, 0, 1)
    # floor shadow: darker backdrop, away from the subject
    sh = np.clip((1 - k) * shadow_gain, 0, 0.38)
    near = ndi.binary_dilation(fg, iterations=2)
    sh = np.where(shadow_like & ~near, sh, 0)
    sh = ndi.gaussian_filter(sh, 3.0)
    out = np.zeros((h, w, 4), np.float32)
    out[..., :3] = src
    out[..., 3] = alpha * 255
    sm = (alpha < 0.02) & (sh > 0.01)
    out[sm, :3] = (20, 3, 10)
    out[sm, 3] = sh[sm] * 255
    res = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), 'RGBA')
    bbox = res.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox()
    if bbox:
        mx = int(res.width * margin)
        res = res.crop((max(0, bbox[0] - mx), max(0, bbox[1] - mx),
                        min(res.width, bbox[2] + mx), min(res.height, bbox[3] + mx)))
    return res


def key_flood(im, tol=4, margin=0.0):
    """Keys a portrait whose backdrop is a smooth gradient and whose subject
    runs off the bottom and the sides: the backdrop is what a flood fill from
    the top corners reaches by small steps; edges stop it."""
    rgb = np.asarray(im.convert('RGB')).copy()
    h, w, _ = rgb.shape
    bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
    bgr = cv2.GaussianBlur(bgr, (0, 0), 1.2)
    flags = 4 | (255 << 8) | cv2.FLOODFILL_MASK_ONLY
    mask = np.zeros((h + 2, w + 2), np.uint8)
    seeds = [(3, 3), (w - 4, 3), (w // 2, 3), (3, int(h * 0.3)), (w - 4, int(h * 0.3)), (3, int(h * 0.5)), (w - 4, int(h * 0.5))]
    for x, y in seeds:
        if mask[y + 1, x + 1]:
            continue
        cv2.floodFill(bgr.copy(), mask, (x, y), 0, (tol,) * 3, (tol,) * 3, flags)
    bg = mask[1:-1, 1:-1] > 0
    # (padded: closing must not pull the backdrop away from the image edge)
    padded = np.pad(bg, 4, mode='edge')
    bg = ndi.binary_closing(padded, iterations=2)[4:-4, 4:-4]
    fg = ~bg
    lab, n = ndi.label(fg)
    if n > 1:
        sizes = ndi.sum(fg, lab, range(1, n + 1))
        fg = np.isin(lab, [i + 1 for i, s_ in enumerate(sizes) if s_ > 0.02 * sizes.max()])
    fg = ndi.binary_fill_holes(np.pad(fg, 1))[1:-1, 1:-1]
    alpha = fg.astype(np.float32)
    alpha = ndi.uniform_filter(ndi.minimum_filter(alpha, size=3), size=3)
    alpha = np.clip((alpha - 0.15) / 0.7, 0, 1)
    out = np.dstack([rgb, (alpha * 255).astype(np.uint8)])
    return Image.fromarray(out, 'RGBA')


if __name__ == '__main__':
    import sys
    key_cast(Image.open(sys.argv[1])).save(sys.argv[2])
