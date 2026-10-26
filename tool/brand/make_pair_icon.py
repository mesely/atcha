#!/usr/bin/env python3
"""The Atcha app icon (build 37): Hilo and Selo in the two overlapping rings of
the Atcha mark, on the deep wine canvas.

Writes, from the two portraits in art_sources/v109/cast/:
  assets/brand/app_icon_pair.png      1024 full-bleed square (iOS, legacy)
  assets/brand/app_icon_pair_fg.png   1024 transparent, the rings alone, inside
                                      the adaptive-icon safe area (Android,
                                      splash)

usage: make_pair_icon.py   then   make_icons.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'art_sources/v109/cast'
OUT = ROOT / 'assets/brand'
OUT.mkdir(parents=True, exist_ok=True)

S = 2048  # work large, ship 1024
WINE_CENTER = np.array([0x6A, 0x1F, 0x42], np.float32)
WINE_EDGE = np.array([0x2A, 0x08, 0x1B], np.float32)
IVORY = (0xFB, 0xEF, 0xE6)
D = 1160  # ring diameter
RING = 30
GAP = 34
# Centres: Hilo behind on the left, Selo in front on the right.
CY = 1024
HX, SX = 654, 1354


def backdrop():
    ys, xs = np.mgrid[0:S, 0:S].astype(np.float32)
    r = np.sqrt((xs - S / 2) ** 2 + (ys - S * 0.46) ** 2) / (S * 0.72)
    t = np.clip(r, 0, 1)[..., None] ** 1.2
    img = WINE_CENTER * (1 - t) + WINE_EDGE * t
    rng = np.random.default_rng(7)
    img += rng.normal(0, 1.6, (S, S, 1))
    return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), 'RGB')


def portrait(name, face_x):
    """A square crop of the portrait with the face at [face_x] of the circle."""
    im = Image.open(SRC / name).convert('RGB')
    w = im.width
    half = 0.40  # of the picture: the face fills the circle
    cx = 0.5 + (0.5 - face_x) * 2 * half
    cy = 0.40
    box = (round((cx - half) * w), round((cy - half) * w), round((cx + half) * w), round((cy + half) * w))
    return im.crop(box).resize((D, D), Image.LANCZOS)


def disc(img, cx, cy, ring=True):
    mask = Image.new('L', (S * 2, S * 2), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, S * 2 - 1, S * 2 - 1), fill=255)
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    inner = D - 2 * RING
    face = img.resize((inner, inner), Image.LANCZOS)
    m = Image.new('L', (inner * 4, inner * 4), 0)
    ImageDraw.Draw(m).ellipse((0, 0, inner * 4 - 1, inner * 4 - 1), fill=255)
    m = m.resize((inner, inner), Image.LANCZOS)
    layer.paste(face, (cx - inner // 2, cy - inner // 2), m)
    return layer


def ring_layer(cx, cy, color, width, radius):
    big = Image.new('RGBA', (S * 2, S * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    r = radius * 2
    d.ellipse((cx * 2 - r, cy * 2 - r, cx * 2 + r, cy * 2 + r), outline=color + (255,), width=width * 2)
    return big.resize((S, S), Image.LANCZOS)


def pair(with_backdrop):
    base = backdrop().convert('RGBA') if with_backdrop else Image.new('RGBA', (S, S), (0, 0, 0, 0))
    hilo = portrait('avatar_hilo.png', 0.38)
    selo = portrait('avatar_selo.png', 0.62)
    # Hilo, behind.
    base.alpha_composite(disc(hilo, HX, CY), (0, 0))
    base.alpha_composite(ring_layer(HX, CY, IVORY, RING, D // 2 - RING // 2))
    # A wine gap, then Selo in front.
    gap_col = (0x3A, 0x0E, 0x25)
    base.alpha_composite(ring_layer(SX, CY, gap_col, GAP, D // 2 + GAP // 2 - 2))
    base.alpha_composite(disc(selo, SX, CY), (0, 0))
    base.alpha_composite(ring_layer(SX, CY, IVORY, RING, D // 2 - RING // 2))
    return base


full = pair(True)
# A soft vignette keeps the corners deep under any mask.
full.convert('RGB').resize((1024, 1024), Image.LANCZOS).save(OUT / 'app_icon_pair.png', optimize=True)

fg = pair(False)
# The adaptive foreground: the rings only, scaled into the 66/108 safe zone.
bbox = fg.getchannel('A').getbbox()
art = fg.crop(bbox)
target = round(S * 0.60)
scale = target / max(art.size)
art = art.resize((round(art.width * scale), round(art.height * scale)), Image.LANCZOS)
canvas = Image.new('RGBA', (S, S), (0, 0, 0, 0))
canvas.alpha_composite(art, ((S - art.width) // 2, (S - art.height) // 2))
canvas.resize((1024, 1024), Image.LANCZOS).save(OUT / 'app_icon_pair_fg.png', optimize=True)
print('app_icon_pair.png, app_icon_pair_fg.png')
