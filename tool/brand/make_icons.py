#!/usr/bin/env python3
"""Launcher icons and splash images from the Atcha mark (deterministic).

    python3 tool/brand/make_icons.py

The mark is assets/art/scenes/mark_ivory.svg redrawn exactly (viewBox
120×80): your circle filled in ivory, your partner's as a ring, the lens
where they overlap in rose. It sits on the BORDO world: a wine gradient
with the backdrop's soft light behind the mark.

Writes (overwrites) the platform files:
  android  mipmap-*/ic_launcher.png (legacy, rounded square),
           mipmap-*/ic_launcher_foreground.png + ic_launcher_monochrome.png,
           mipmap-anydpi-v26/ic_launcher.xml (adaptive), values/colors.xml
           (launcher + splash background), drawable-*/splash_mark.png
  ios      AppIcon.appiconset/* (opaque, no alpha), LaunchImage.imageset/*
  web      favicon.png, icons/Icon-{192,512}.png, Icon-maskable-{192,512}.png
"""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
IVORY = (0xFB, 0xF5, 0xEE)
ROSE = (0xE7, 0xA9, 0xB0)
WINE = (0x36, 0x0B, 0x1A)  # tokens: wine900, the world
WINE_TOP = (0x5A, 0x16, 0x31)  # backdrop top
WINE_BOTTOM = (0x2D, 0x0A, 0x17)  # backdrop bottom
GLOW = (0xB4, 0x34, 0x5A)  # backdrop main light (wine500)
SS = 4  # supersampling


def _disk(size, cx, cy, r):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).ellipse([cx - r, cy - r, cx + r, cy + r], fill=255)
    return m


def mark(width: int, ivory=IVORY, rose=ROSE, mono=None) -> Image.Image:
    """The mark, `width` px wide (height = width × 2/3), on transparency.
    `mono` draws every part in one color (the monochrome icon)."""
    s = width * SS / 120
    size = (round(120 * s), round(80 * s))
    a = _disk(size, 38 * s, 40 * s, 34 * s)
    ring = ImageChops.subtract(_disk(size, 82 * s, 40 * s, 34 * s), _disk(size, 82 * s, 40 * s, 29 * s))
    lens = ImageChops.multiply(_disk(size, 38 * s, 40 * s, 34 * s), _disk(size, 82 * s, 40 * s, 34 * s))
    out = Image.new('RGBA', size, (0, 0, 0, 0))
    for layer, color in ((a, ivory), (ring, ivory), (lens, rose)):
        c = mono or color
        out.paste(Image.new('RGBA', size, c + (255,)), (0, 0), layer)
    return out.resize((width, round(width * 2 / 3)), Image.LANCZOS)


def world(size: int, glow=True) -> Image.Image:
    """The BORDO backdrop: a vertical wine gradient, a soft light behind
    the mark."""
    g = Image.new('RGB', (1, 256))
    for y in range(256):
        t = y / 255
        g.putpixel((0, y), tuple(round(WINE_TOP[i] * (1 - t) + WINE_BOTTOM[i] * t) for i in range(3)))
    bg = g.resize((size, size), Image.BICUBIC)
    if glow:
        light = Image.new('L', (size, size), 0)
        r = size * 0.36
        ImageDraw.Draw(light).ellipse([size / 2 - r, size * 0.47 - r, size / 2 + r, size * 0.47 + r], fill=110)
        light = light.filter(ImageFilter.GaussianBlur(size * 0.16))
        bg = Image.composite(Image.new('RGB', (size, size), GLOW), bg, light)
    return bg


def icon(size: int, mark_frac=0.62, glow=True) -> Image.Image:
    """Full-bleed square icon (opaque)."""
    bg = world(size * SS // SS, glow)
    m = mark(round(size * mark_frac))
    bg = bg.convert('RGBA')
    bg.alpha_composite(m, ((size - m.width) // 2, (size - m.height) // 2))
    return bg.convert('RGB')


def rounded(img: Image.Image, radius_frac=0.22) -> Image.Image:
    size = img.width
    m = Image.new('L', (size * SS, size * SS), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size * SS - 1, size * SS - 1], radius=size * SS * radius_frac, fill=255)
    m = m.resize((size, size), Image.LANCZOS)
    out = img.convert('RGBA')
    out.putalpha(m)
    return out


def on_transparent(size: int, mark_frac: float, mono=None) -> Image.Image:
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    m = mark(round(size * mark_frac), mono=mono)
    out.alpha_composite(m, ((size - m.width) // 2, (size - m.height) // 2))
    return out


def save(img: Image.Image, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)
    print(path.relative_to(ROOT), img.size, img.mode)


def android():
    res = ROOT / 'android/app/src/main/res'
    legacy = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
    adaptive = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432}
    splash = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    for d, px in legacy.items():
        save(rounded(icon(px)), res / f'mipmap-{d}/ic_launcher.png')
    for d, px in adaptive.items():
        # The safe zone is the middle 66/108; the mark stays inside it.
        save(on_transparent(px, 0.5), res / f'mipmap-{d}/ic_launcher_foreground.png')
        save(on_transparent(px, 0.5, mono=(255, 255, 255)), res / f'mipmap-{d}/ic_launcher_monochrome.png')
    for d, k in splash.items():
        # Android 12+ splash icons sit in a 240dp circle masked to 160dp:
        # the mark fills about 60% of that.
        save(on_transparent(round(240 * k), 0.42), res / f'drawable-{d}/splash_mark.png')
    (res / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
    (res / 'mipmap-anydpi-v26/ic_launcher.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<!-- Generated by tool/brand/make_icons.py -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/atcha_world"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
''')
    (res / 'values/colors.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<!-- Generated by tool/brand/make_icons.py: the BORDO world (wine900). -->
<resources>
    <color name="atcha_world">#360B1A</color>
</resources>
''')


def ios():
    icons = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    import json
    contents = json.loads((icons / 'Contents.json').read_text())
    for entry in contents['images']:
        pt = float(entry['size'].split('x')[0])
        px = round(pt * int(entry['scale'][0]))
        save(icon(px), icons / entry['filename'])
    launch = ROOT / 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
    for name, k in (('LaunchImage.png', 1), ('LaunchImage@2x.png', 2), ('LaunchImage@3x.png', 3)):
        save(mark(96 * k), launch / name)


def web():
    w = ROOT / 'web'
    save(rounded(icon(64), 0.24), w / 'favicon.png')
    save(icon(192), w / 'icons/Icon-192.png')
    save(icon(512), w / 'icons/Icon-512.png')
    # Maskable: the mark inside the central 80% safe circle.
    save(icon(192, mark_frac=0.5), w / 'icons/Icon-maskable-192.png')
    save(icon(512, mark_frac=0.5), w / 'icons/Icon-maskable-512.png')


if __name__ == '__main__':
    android()
    ios()
    web()
