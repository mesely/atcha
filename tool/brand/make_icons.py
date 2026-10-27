#!/usr/bin/env python3
"""Hand the Atcha icon (1.1: Hilo and Selo as two silhouettes in their arch, drawn by
make_arch_icon.py) to the native pipeline. Legacy/iOS/web keep the full wine square; the
adaptive icon gets its three layers (ground, mark inside the 66 dp safe circle, and a one-colour
mark for themed icons); the notification's small icon is the same arch in white with the two
people cut out; the splash uses the mark alone.

  python3 tool/brand/make_arch_icon.py && python3 tool/brand/make_icons.py
"""
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/brand/app_icon_pair.png'
SOURCE_FG = ROOT / 'assets/brand/app_icon_pair_fg.png'
SOURCE_BG = ROOT / 'assets/brand/app_icon_pair_bg.png'
SOURCE_MONO = ROOT / 'assets/brand/app_icon_pair_mono.png'
WINE = (54, 11, 26)
ART = ImageOps.exif_transpose(Image.open(SOURCE)).convert('RGB')
FG = Image.open(SOURCE_FG).convert('RGBA')
BG = Image.open(SOURCE_BG).convert('RGB')
MONO = Image.open(SOURCE_MONO).convert('RGBA')
assert ART.width == ART.height and FG.width == FG.height == BG.width == MONO.width


def icon(size, fraction=1.0, transparent=False):
    mode = 'RGBA' if transparent else 'RGB'
    canvas = Image.new(mode, (size, size), (0, 0, 0, 0) if transparent else WINE)
    edge = round(size * fraction)
    art = ART.resize((edge, edge), Image.Resampling.LANCZOS)
    canvas.paste(art, ((size-edge)//2, (size-edge)//2))
    return canvas


def foreground(size):
    return FG.resize((size, size), Image.Resampling.LANCZOS)


def background(size):
    return BG.resize((size, size), Image.Resampling.LANCZOS)


def monochrome(size):
    return MONO.resize((size, size), Image.Resampling.LANCZOS)


def notification(px):
    """White on transparent: the arch with the two people cut out, centred in a 24 dp square with
    2 dp of air (a status-bar icon is read from its alpha alone)."""
    box = MONO.getchannel('A').getbbox()
    shape = MONO.crop(box)
    inner = round(px * 20 / 24)
    scale = min(inner / shape.width, inner / shape.height)
    shape = shape.resize((max(1, round(shape.width * scale)), max(1, round(shape.height * scale))),
                         Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (px, px), (0, 0, 0, 0))
    white = Image.new('RGBA', shape.size, (255, 255, 255, 255))
    white.putalpha(shape.getchannel('A'))
    canvas.alpha_composite(white, ((px - shape.width) // 2, (px - shape.height) // 2))
    return canvas


def save(image, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)


res = ROOT / 'android/app/src/main/res'
for density, size in {'mdpi':48,'hdpi':72,'xhdpi':96,'xxhdpi':144,'xxxhdpi':192}.items():
    save(icon(size), res / f'mipmap-{density}/ic_launcher.png')
for density, size in {'mdpi':108,'hdpi':162,'xhdpi':216,'xxhdpi':324,'xxxhdpi':432}.items():
    # 0.74: the art bleeds past the 72dp viewport (no hard photo edge under
    # any mask) while the central mark stays inside the 66dp safe circle.
    save(foreground(size), res / f'mipmap-{density}/ic_launcher_foreground.png')
    save(background(size), res / f'mipmap-{density}/ic_launcher_background.png')
    save(monochrome(size), res / f'mipmap-{density}/ic_launcher_monochrome.png')
for density, size in {'mdpi':24,'hdpi':36,'xhdpi':48,'xxhdpi':72,'xxxhdpi':96}.items():
    save(notification(size), res / f'drawable-{density}/ic_notification.png')
old_notification = res / 'drawable/ic_notification.xml'
if old_notification.exists():
    old_notification.unlink()  # the two leaning stones of the old mark
for density, scale in {'mdpi':1,'hdpi':1.5,'xhdpi':2,'xxhdpi':3,'xxxhdpi':4}.items():
    save(foreground(round(240*scale)), res / f'drawable-{density}/splash_mark.png')
(res / 'mipmap-anydpi-v26/ic_launcher.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<!-- Hilo and Selo in the arch of their place (1.1): the ground, the mark, and the mark in one colour
     for themed icons. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
''')
icons = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for entry in json.loads((icons/'Contents.json').read_text())['images']:
    px=round(float(entry['size'].split('x')[0])*int(entry['scale'][0]))
    save(icon(px), icons/entry['filename'])
for name, scale in [('LaunchImage.png',1),('LaunchImage@2x.png',2),('LaunchImage@3x.png',3)]:
    save(icon(96*scale), ROOT/'ios/Runner/Assets.xcassets/LaunchImage.imageset'/name)
save(icon(64), ROOT/'web/favicon.png')
for size in [192,512]:
    save(icon(size), ROOT/f'web/icons/Icon-{size}.png')
    save(icon(size), ROOT/f'web/icons/Icon-maskable-{size}.png')  # full bleed; the mark sits in the 80% safe zone
print('Icon SHA-256:', hashlib.sha256(SOURCE.read_bytes()).hexdigest())
print('Android, iOS, Web and splash icons generated from that artwork.')
