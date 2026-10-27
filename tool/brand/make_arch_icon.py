#!/usr/bin/env python3
"""Draws the Atcha HS app icon of 1.1: Hilo and Selo as two paper silhouettes standing in the
arch of their own place (the board's stage), cream paper on the wine felt.

The silhouettes are traced from the alpha of the busts in assets/atcha/cast (bust_hilo,
bust_selo). Everything else is flat shapes with the paper-cut hard shadow of the Atölye
language. Run it, then tool/brand/make_icons.py to hand the result to iOS, Android and web.

Writes, to assets/brand/ (all 1024 x 1024):
  app_icon_pair.png      the whole icon: opaque, full bleed (the system rounds the corners)
  app_icon_pair_bg.png   the adaptive-icon background: the ground alone
  app_icon_pair_fg.png   the adaptive-icon foreground: the arch and its two people, transparent,
                         scaled to 68 % so they sit inside the 66 dp safe circle of a 108 dp canvas
  app_icon_pair_mono.png alpha only: the arch with the two people cut out (themed icons and the
                         notification's small icon)

  python3 tool/brand/make_arch_icon.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/brand'
S = 2048            # working size; the geometry below is in 1024-unit coordinates
K = S / 1024

WINE2, WINE0 = (74, 21, 48), (42, 9, 21)    # the canvas's top and bottom
CREAM = (246, 231, 218)                      # the paper
FIGURE = (66, 17, 38)                        # the ink of the two silhouettes
FG_SCALE = 0.68


def ground():
    y = np.linspace(0, 1, S)[:, None, None]
    img = np.array(WINE2, float) * (1 - y) + np.array(WINE0, float) * y
    img = np.repeat(img, S, axis=1)
    yy, xx = np.mgrid[0:S, 0:S]
    d = np.hypot(xx - 0.88 * S, yy + 0.06 * S) / (0.74 * S)
    a = np.clip(1 - d, 0, 1)[..., None] * 0.16          # the canvas's warm light, top right
    img = img * (1 - a) + np.array([255, 170, 150], float) * a
    return Image.fromarray(img.astype('uint8'), 'RGB')


def blank():
    return Image.new('RGBA', (S, S), (0, 0, 0, 0))


def mask():
    return Image.new('L', (S, S), 0)


def shift(m, dx, dy):
    return ImageChops.offset(m, int(dx * K), int(dy * K))


def put(base, m, color, alpha=1.0):
    layer = Image.new('RGBA', (S, S), tuple(color) + (0,))
    layer.putalpha(m.point(lambda v: int(v * alpha)))
    base.alpha_composite(layer)


def paper(base, m, color):
    """A sheet of paper: a soft shadow, a hard 10-unit shadow, the sheet, a light on its top edge."""
    soft = shift(m, 0, 22).filter(ImageFilter.GaussianBlur(26 * K))
    put(base, soft, (12, 2, 6), 0.38)
    put(base, shift(m, 0, 10), (20, 2, 10), 0.55)
    put(base, m, color)
    put(base, ImageChops.subtract(m, shift(m, 0, 5)), (255, 255, 255), 0.45)


def silhouette(name, width, cx, bottom_y, degrees):
    im = Image.open(ROOT / f'assets/atcha/cast/{name}.webp').convert('RGBA')
    h = int(im.size[1] * (width * K) / im.size[0])
    im = im.resize((int(width * K), h), Image.LANCZOS)
    a = im.split()[3].filter(ImageFilter.GaussianBlur(1.6 * K)).point(lambda v: 255 if v > 120 else 0)
    a = a.rotate(degrees, resample=Image.BICUBIC, expand=True)
    m = mask()
    m.paste(a, (int(cx * K - a.size[0] / 2), int(bottom_y * K - a.size[1])))
    return m


def shapes():
    x0, x1, top, bottom = 232, 792, 150, 850
    arch = mask()
    d = ImageDraw.Draw(arch)
    d.ellipse((x0 * K, top * K, x1 * K, (top + (x1 - x0)) * K), fill=255)
    d.rectangle((x0 * K, (top + (x1 - x0) / 2) * K, x1 * K, bottom * K), fill=255)
    hilo = ImageChops.multiply(silhouette('bust_hilo', 292, 412, bottom + 4, -4), arch)
    selo = ImageChops.multiply(silhouette('bust_selo', 318, 614, bottom + 4, 4), arch)
    # Selo stands in front: a clean gap of paper cuts him out of Hilo
    gap = ImageChops.multiply(selo.filter(ImageFilter.MaxFilter(1 + 2 * 14)), hilo)
    return arch, hilo, selo, gap


def centred(layer, arch):
    x0, y0, x1, y1 = arch.getbbox()
    dx, dy = int(S / 2 - (x0 + x1) / 2), int(S / 2 - (y0 + y1) / 2)
    return dx, dy


def to1024(image):
    return image.resize((1024, 1024), Image.LANCZOS)


def main():
    arch, hilo, selo, gap = shapes()
    layer = blank()
    paper(layer, arch, CREAM)
    put(layer, hilo, FIGURE)
    put(layer, gap, CREAM)
    put(layer, selo, FIGURE)

    dx, dy = centred(layer, arch)
    layer = ImageChops.offset(layer, dx, dy)

    # the whole icon
    base = ground().convert('RGBA')
    base.alpha_composite(layer)
    to1024(base.convert('RGB')).save(OUT / 'app_icon_pair.png', optimize=True)

    # the adaptive icon: the ground, and the mark on its own inside the safe circle
    to1024(ground()).save(OUT / 'app_icon_pair_bg.png', optimize=True)
    small = layer.resize((int(S * FG_SCALE),) * 2, Image.LANCZOS)
    fg = blank()
    fg.alpha_composite(small, ((S - small.size[0]) // 2, (S - small.size[1]) // 2))
    to1024(fg).save(OUT / 'app_icon_pair_fg.png', optimize=True)

    # one colour: the arch with the two people cut out
    people = ImageChops.lighter(ImageChops.subtract(hilo, gap), selo)
    mono = ImageChops.subtract(arch, people)
    mono = ImageChops.offset(mono, dx, dy)
    mono_small = mono.resize((int(S * FG_SCALE),) * 2, Image.LANCZOS)
    canvas = mask()
    canvas.paste(mono_small, ((S - mono_small.size[0]) // 2, (S - mono_small.size[1]) // 2))
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    out.putalpha(canvas)
    to1024(out).save(OUT / 'app_icon_pair_mono.png', optimize=True)
    print('wrote app_icon_pair{,_bg,_fg,_mono}.png to assets/brand')


if __name__ == '__main__':
    main()
