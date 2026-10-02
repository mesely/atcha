#!/usr/bin/env python3
"""Builds the photo fixtures for the screenshot harness.

Output: screens_test/fixtures/photos/*.jpg (committed; each <= 150 KB, at
most 8 images). Sources:

* coffee.jpg, cat.jpg, stars.jpg: scikit-image sample data, bundled in the
  scikit-image wheel. `coffee` is CC0 (Rachel Michetti, courtesy of Pikolo
  Espresso Bar), `chelsea` is CC0 (Stefan van der Walt), `hubble_deep_field`
  is NASA, public domain.
* sunset_sea.jpg, mountains.jpg, city_lights.jpg, beach.jpg: generated
  here with numpy + Pillow (no third-party content).

    pip install scikit-image   # only for the three sample photos
    python3 tool/screenshots/make_photo_fixtures.py
"""

from __future__ import annotations

import io
import os
import sys
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'screens_test' / 'fixtures' / 'photos'
MAX_BYTES = 150 * 1024
RNG = np.random.default_rng(20261002)


def save(img: Image.Image, name: str) -> None:
    """JPEG at the highest quality that fits the size budget."""
    img = img.convert('RGB')
    for quality in range(88, 40, -4):
        buf = io.BytesIO()
        img.save(buf, 'JPEG', quality=quality, optimize=True, progressive=True)
        if buf.tell() <= MAX_BYTES:
            (OUT / name).write_bytes(buf.getvalue())
            print(f'{name}: {img.size[0]}x{img.size[1]}, q{quality}, '
                  f'{buf.tell() // 1024} KB')
            return
    raise SystemExit(f'{name} does not fit in {MAX_BYTES} bytes')


def lerp(a, b, t):
    return a + (b - a) * t


def gradient(h: int, w: int, stops: list[tuple[float, tuple[int, int, int]]]):
    """Vertical gradient through (position, rgb) stops."""
    ys = np.linspace(0, 1, h)[:, None]
    out = np.zeros((h, w, 3), dtype=np.float32)
    for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
        mask = (ys >= p0) & (ys <= p1)
        t = np.clip((ys - p0) / max(p1 - p0, 1e-6), 0, 1)
        for ch in range(3):
            band = lerp(c0[ch], c1[ch], t)
            out[..., ch] = np.where(mask, band, out[..., ch])
    return out


def grain(arr: np.ndarray, amount: float = 5.0) -> np.ndarray:
    noise = RNG.normal(0, amount, arr.shape[:2])[..., None]
    return arr + noise


def vignette(arr: np.ndarray, strength: float = 0.35) -> np.ndarray:
    h, w = arr.shape[:2]
    y, x = np.ogrid[:h, :w]
    d = np.sqrt(((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2)
    return arr * (1 - strength * np.clip(d - 0.35, 0, 1)[..., None])


def to_image(arr: np.ndarray) -> Image.Image:
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


def ridge(w: int, roughness: float, seed: int) -> np.ndarray:
    """A 1-D mountain ridge by midpoint displacement, values in 0..1."""
    rng = np.random.default_rng(seed)
    n = 1
    pts = np.array([rng.random(), rng.random()])
    scale = 1.0
    while n < w:
        mids = (pts[:-1] + pts[1:]) / 2 + rng.normal(0, scale, len(pts) - 1)
        merged = np.empty(len(pts) + len(mids))
        merged[0::2] = pts
        merged[1::2] = mids
        pts = merged
        n = len(pts)
        scale *= roughness
    xs = np.linspace(0, len(pts) - 1, w)
    line = np.interp(xs, np.arange(len(pts)), pts)
    kernel = np.hanning(41)
    line = np.convolve(np.pad(line, 20, mode='edge'), kernel / kernel.sum(),
                       mode='valid')
    line -= line.min()
    return line / max(line.max(), 1e-6)


def sunset_sea() -> Image.Image:
    w, h = 1200, 900
    horizon = int(h * 0.56)
    sky = gradient(h, w, [
        (0.0, (44, 34, 78)),
        (0.30, (122, 62, 98)),
        (0.48, (226, 120, 92)),
        (0.56, (250, 190, 120)),
        (1.0, (250, 190, 120)),
    ])
    y, x = np.ogrid[:h, :w]
    sx, sy = w * 0.62, horizon - 38
    d = np.sqrt((x - sx) ** 2 + (y - sy) ** 2)
    glow = np.exp(-(d / 210) ** 2)[..., None] * np.array([255, 170, 110])
    sky = sky + glow * 0.55
    sun = (d < 34)[..., None] * np.array([255, 236, 200])
    sky = np.where(d[..., None] < 34, sun, sky)
    sea = gradient(h, w, [
        (0.0, (150, 84, 96)),
        (0.56, (150, 84, 96)),
        (0.75, (70, 48, 82)),
        (1.0, (28, 22, 46)),
    ])
    arr = np.where((y < horizon)[..., None], sky, sea)
    # Sun path: short horizontal glints, denser near the sun's column.
    img = to_image(arr)
    draw = ImageDraw.Draw(img, 'RGBA')
    for _ in range(900):
        yy = RNG.uniform(horizon + 2, h)
        spread = 30 + (yy - horizon) * 0.9
        xx = RNG.normal(sx, spread * 0.45)
        length = RNG.uniform(6, 30) * (1 + (yy - horizon) / h)
        alpha = int(np.clip(220 - (yy - horizon) * 0.35, 40, 220))
        draw.line([(xx - length, yy), (xx + length, yy)],
                  fill=(255, 214, 160, alpha), width=2)
    img = img.filter(ImageFilter.GaussianBlur(0.8))
    arr = np.asarray(img, dtype=np.float32)
    return to_image(vignette(grain(arr, 4.0), 0.4))


def mountains() -> Image.Image:
    w, h = 900, 1200
    arr = gradient(h, w, [
        (0.0, (118, 136, 178)),
        (0.35, (226, 178, 184)),
        (0.55, (246, 212, 190)),
        (1.0, (246, 212, 190)),
    ])
    layers = [
        (0.50, 0.16, (176, 156, 178), 0.55),
        (0.58, 0.15, (134, 112, 146), 0.53),
        (0.67, 0.14, (96, 74, 112), 0.52),
        (0.77, 0.13, (62, 44, 74), 0.50),
        (0.88, 0.10, (34, 24, 42), 0.48),
    ]
    yy = np.arange(h)[:, None]
    for i, (base, amp, color, rough) in enumerate(layers):
        line = ridge(w, rough, seed=11 + i)
        top = (base - amp * line) * h
        mask = yy >= top[None, :]
        arr = np.where(mask[..., None], np.array(color, dtype=np.float32), arr)
        # Mist rising from the valley behind the next ridge.
        mist = np.exp(-np.clip(yy - top[None, :], 0, None) / 90.0)
        mist = (mist * mask)[..., None] * 0.18
        arr = arr * (1 - mist) + np.array([250, 226, 214]) * mist
    return to_image(vignette(grain(arr, 3.5), 0.3))


def city_lights() -> Image.Image:
    w, h = 1200, 900
    arr = gradient(h, w, [(0.0, (24, 10, 22)), (1.0, (52, 18, 34))])
    img = to_image(arr)
    layer = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    palette = [(255, 196, 120), (240, 150, 140), (255, 226, 170),
               (220, 120, 120), (255, 170, 90)]
    for _ in range(70):
        r = RNG.uniform(18, 70)
        x = RNG.uniform(-40, w + 40)
        y = RNG.normal(h * 0.55, h * 0.18)
        c = palette[RNG.integers(len(palette))]
        a = int(RNG.uniform(50, 150))
        draw.ellipse([x - r, y - r, x + r, y + r], fill=(*c, a))
    layer = layer.filter(ImageFilter.GaussianBlur(5))
    img = Image.alpha_composite(img.convert('RGBA'), layer)
    sharp = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sharp)
    for _ in range(160):
        r = RNG.uniform(1, 3)
        x, y = RNG.uniform(0, w), RNG.normal(h * 0.62, h * 0.12)
        draw.ellipse([x - r, y - r, x + r, y + r], fill=(255, 230, 190, 200))
    img = Image.alpha_composite(img, sharp.filter(ImageFilter.GaussianBlur(0.6)))
    arr = np.asarray(img.convert('RGB'), dtype=np.float32)
    return to_image(vignette(grain(arr, 5.0), 0.45))


def beach() -> Image.Image:
    """Aerial view: sand, foam line, turquoise to deep water."""
    w, h = 1200, 900
    xs = np.arange(w)
    shore = h * 0.5 + 60 * np.sin(xs / 170.0) + 25 * np.sin(xs / 53.0 + 1.3)
    shore += np.convolve(RNG.normal(0, 6, w), np.ones(25) / 25, mode='same')
    yy = np.arange(h)[:, None]
    dist = yy - shore[None, :]  # > 0: water side
    sand = gradient(h, w, [(0.0, (238, 220, 192)), (1.0, (222, 196, 160))])
    depth = np.clip(dist / (h * 0.55), 0, 1)[..., None]
    shallow = np.array([120, 210, 206], dtype=np.float32)
    deep = np.array([22, 92, 128], dtype=np.float32)
    water = shallow * (1 - depth) + deep * depth
    wet = np.clip(1 - np.abs(dist + 18) / 30, 0, 1)[..., None]
    arr = np.where(dist[..., None] > 0, water, sand * (1 - 0.25 * wet))
    foam = np.exp(-((dist - 6) / 7.0) ** 2)
    foam *= 0.6 + 0.4 * RNG.random((h, w))
    arr = arr * (1 - foam[..., None]) + 250 * foam[..., None]
    img = to_image(grain(arr, 4.0)).filter(ImageFilter.GaussianBlur(0.7))
    return img


def _sample_arrays() -> dict[str, np.ndarray] | None:
    """coffee / chelsea / hubble_deep_field from scikit-image, either
    installed or straight from a downloaded wheel (`SKIMAGE_WHEEL=<path>`,
    e.g. after `pip download scikit-image --no-deps -d /tmp/sk`)."""
    names = {
        'coffee': 'coffee.png',
        'chelsea': 'chelsea.png',
        'hubble_deep_field': 'hubble_deep_field.jpg',
    }
    try:
        from skimage import data  # type: ignore

        return {k: getattr(data, k)() for k in names}
    except ImportError:
        pass
    wheel = os.environ.get('SKIMAGE_WHEEL')
    if not wheel:
        return None
    out = {}
    with zipfile.ZipFile(wheel) as z:
        for key, file in names.items():
            with z.open(f'skimage/data/{file}') as f:
                out[key] = np.asarray(Image.open(io.BytesIO(f.read())).convert('RGB'))
    return out


def sample_photos() -> dict[str, Image.Image]:
    arrays = _sample_arrays()
    if arrays is None:
        print('scikit-image not found (install it or set SKIMAGE_WHEEL): '
              'skipping the sample photos', file=sys.stderr)
        return {}

    def crop(arr, box=None, size=None):
        img = Image.fromarray(arr)
        if box:
            img = img.crop(box)
        if size:
            img = img.resize(size, Image.LANCZOS)
        return img

    return {
        'coffee.jpg': crop(arrays['coffee'], size=(1200, 800)),
        'cat.jpg': crop(arrays['chelsea'], size=(900, 600)),
        'stars.jpg': crop(arrays['hubble_deep_field']),
    }


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    save(sunset_sea(), 'sunset_sea.jpg')
    save(mountains(), 'mountains.jpg')
    save(city_lights(), 'city_lights.jpg')
    save(beach(), 'beach.jpg')
    for name, img in sample_photos().items():
        save(img, name)
    return 0


if __name__ == '__main__':
    sys.exit(main())
