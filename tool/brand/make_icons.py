#!/usr/bin/env python3
"""Resize the Atcha icon (build 37: Hilo and Selo in the two rings of the mark,
made by make_pair_icon.py) for the native pipeline. Legacy/iOS/web keep the
full wine square; the adaptive foreground and the splash use the rings alone,
already inside the safe area of their canvas.
"""
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/brand/app_icon_pair.png'
SOURCE_FG = ROOT / 'assets/brand/app_icon_pair_fg.png'
WINE = (54, 11, 26)
ART = ImageOps.exif_transpose(Image.open(SOURCE)).convert('RGB')
FG = Image.open(SOURCE_FG).convert('RGBA')
assert ART.width == ART.height and FG.width == FG.height


def icon(size, fraction=1.0, transparent=False):
    mode = 'RGBA' if transparent else 'RGB'
    canvas = Image.new(mode, (size, size), (0, 0, 0, 0) if transparent else WINE)
    edge = round(size * fraction)
    art = ART.resize((edge, edge), Image.Resampling.LANCZOS)
    canvas.paste(art, ((size-edge)//2, (size-edge)//2))
    return canvas


def foreground(size):
    return FG.resize((size, size), Image.Resampling.LANCZOS)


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
    old = res / f'mipmap-{density}/ic_launcher_monochrome.png'
    if old.exists():
        old.unlink()  # The glass mark has no faithful monochrome launcher variant.
for density, scale in {'mdpi':1,'hdpi':1.5,'xhdpi':2,'xxhdpi':3,'xxxhdpi':4}.items():
    save(foreground(round(240*scale)), res / f'drawable-{density}/splash_mark.png')
(res / 'mipmap-anydpi-v26/ic_launcher.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<!-- Hilo and Selo in the two rings of the Atcha mark (build 37). -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/atcha_world"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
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
