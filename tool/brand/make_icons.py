#!/usr/bin/env python3
"""Resize the accepted Atcha HS 1.0.3 icon for the existing native pipeline.
Master remains intact. Legacy/iOS keep its full frame; adaptive/splash use
an icon-derived foreground centered within the platform's safe area.
"""
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/generated/atcha_1_0_3/icon/app_icon_bordo.png'
WINE = (54, 11, 26)
ART = ImageOps.exif_transpose(Image.open(SOURCE)).convert('RGB')
assert ART.width == ART.height, 'Review any non-square source crop explicitly'


def icon(size, fraction=1.0, transparent=False):
    mode = 'RGBA' if transparent else 'RGB'
    canvas = Image.new(mode, (size, size), (0, 0, 0, 0) if transparent else WINE)
    edge = round(size * fraction)
    art = ART.resize((edge, edge), Image.Resampling.LANCZOS)
    canvas.paste(art, ((size-edge)//2, (size-edge)//2))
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
    save(icon(size, 0.74, True), res / f'mipmap-{density}/ic_launcher_foreground.png')
    old = res / f'mipmap-{density}/ic_launcher_monochrome.png'
    if old.exists():
        old.unlink()  # The glass mark has no faithful monochrome launcher variant.
for density, scale in {'mdpi':1,'hdpi':1.5,'xhdpi':2,'xxhdpi':3,'xxxhdpi':4}.items():
    save(icon(round(240*scale), 0.56, True), res / f'drawable-{density}/splash_mark.png')
(res / 'mipmap-anydpi-v26/ic_launcher.xml').write_text('''<?xml version="1.0" encoding="utf-8"?>
<!-- Accepted Atcha HS 1.0.3 glass mark; existing adaptive icon architecture. -->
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
print('Approved icon SHA-256:', hashlib.sha256(SOURCE.read_bytes()).hexdigest())
print('Android, iOS, Web and splash icons generated from that artwork.')
