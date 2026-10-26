#!/usr/bin/env python3
"""The Atcha app icon (build 38): the mark of the two overlapping circles.

One ivory disc, one rose disc, the lens where they meet in deep wine, on the
wine canvas with a single soft light. No faces, no outline, no text.

Writes:
  assets/brand/app_icon_pair.png      1024 full-bleed square (iOS, legacy, web)
  assets/brand/app_icon_pair_fg.png   1024 transparent, the discs alone inside
                                      the adaptive-icon safe area (Android,
                                      splash)

usage: make_pair_icon.py   then   make_icons.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/brand'
OUT.mkdir(parents=True, exist_ok=True)

S = 2048
WINE_CENTER = np.array([0x6C, 0x20, 0x44], np.float32)
WINE_EDGE = np.array([0x28, 0x07, 0x19], np.float32)
IVORY_TOP, IVORY_BOTTOM = (0xFF, 0xF6, 0xEE), (0xF1, 0xD9, 0xCE)
ROSE_TOP, ROSE_BOTTOM = (0xF4, 0x93, 0xA8), (0xD2, 0x4F, 0x76)
LENS = (0x7A, 0x1E, 0x47)
R = 430
CY = 1024
LX, RX = 784, 1264


def backdrop():
    ys, xs = np.mgrid[0:S, 0:S].astype(np.float32)
    r = np.sqrt((xs - S / 2) ** 2 + (ys - S * 0.44) ** 2) / (S * 0.74)
    t = np.clip(r, 0, 1)[..., None] ** 1.3
    img = WINE_CENTER * (1 - t) + WINE_EDGE * t
    rng = np.random.default_rng(11)
    img += rng.normal(0, 1.2, (S, S, 1))
    return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), 'RGB').convert('RGBA')


def disc_mask(cx, cy):
    big = Image.new('L', (S * 2, S * 2), 0)
    ImageDraw.Draw(big).ellipse(((cx - R) * 2, (cy - R) * 2, (cx + R) * 2, (cy + R) * 2), fill=255)
    return big.resize((S, S), Image.LANCZOS)


def gradient(top, bottom):
    ys = np.linspace(0, 1, S, dtype=np.float32)[:, None, None]
    a = np.array(top, np.float32)
    b = np.array(bottom, np.float32)
    img = np.broadcast_to(a * (1 - ys) + b * ys, (S, S, 3))
    return Image.fromarray(img.astype(np.uint8), 'RGB')


def build(with_backdrop):
    base = backdrop() if with_backdrop else Image.new('RGBA', (S, S), (0, 0, 0, 0))
    mL, mR = disc_mask(LX, CY), disc_mask(RX, CY)
    # A soft shadow under both, then the discs.
    if with_backdrop:
        sh = ImageChops.lighter(mL, mR).filter(ImageFilter.GaussianBlur(46))
        sh = sh.point(lambda v: int(v * 0.38))
        black = Image.new('RGBA', (S, S), (10, 0, 6, 255))
        base.paste(black, (0, 40), sh)
    ivory = gradient(IVORY_TOP, IVORY_BOTTOM).convert('RGBA')
    rose = gradient(ROSE_TOP, ROSE_BOTTOM).convert('RGBA')
    base.paste(ivory, (0, 0), mL)
    base.paste(rose, (0, 0), mR)
    lens = ImageChops.multiply(mL, mR)
    base.paste(Image.new('RGBA', (S, S), LENS + (255,)), (0, 0), lens)
    return base


full = build(True)
full.convert('RGB').resize((1024, 1024), Image.LANCZOS).save(OUT / 'app_icon_pair.png', optimize=True)

fg = build(False)
bbox = fg.getchannel('A').getbbox()
art = fg.crop(bbox)
target = round(S * 0.62)
scale = target / max(art.size)
art = art.resize((round(art.width * scale), round(art.height * scale)), Image.LANCZOS)
canvas = Image.new('RGBA', (S, S), (0, 0, 0, 0))
canvas.alpha_composite(art, ((S - art.width) // 2, (S - art.height) // 2))
canvas.resize((1024, 1024), Image.LANCZOS).save(OUT / 'app_icon_pair_fg.png', optimize=True)
print('app_icon_pair.png, app_icon_pair_fg.png')
