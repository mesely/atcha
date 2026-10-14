#!/usr/bin/env python3
"""Play Store graphics: 512 px icon and the 1024x500 feature graphic in both
themes (BORDO and GÜNEŞ), built from the app's own art. Output:
docs/release-1.0.8/store/graphics/."""
import pathlib
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[3]
OUT = ROOT / 'docs/release-1.0.8/store/graphics'
OUT.mkdir(parents=True, exist_ok=True)
icon = Image.open(ROOT / 'tool/brand/atcha_hs_icon.jpeg').convert('RGB').resize((512, 512), Image.LANCZOS)
icon.save(OUT / 'icon-512.png')

def font(name, size):
    return ImageFont.truetype(str(ROOT / 'assets/fonts' / name), size)

THEMES = {
    'bordo': dict(top=(70, 18, 38), bottom=(120, 40, 64), ink=(255, 240, 236), soft=(240, 190, 196), art='red'),
    'gunes': dict(top=(255, 244, 232), bottom=(250, 222, 190), ink=(62, 28, 18), soft=(130, 84, 62), art='sun'),
}
LINES = ('Ayrı cevaplayın.', 'Birlikte açın.')
for name, t in THEMES.items():
    W, H = 1024, 500
    img = Image.new('RGB', (W, H))
    px = ImageDraw.Draw(img)
    for y in range(H):
        k = y / H
        px.line([(0, y), (W, y)], fill=tuple(int(t['top'][i] + (t['bottom'][i] - t['top'][i]) * k) for i in range(3)))
    # art: weekly podium, time capsule, auction (the app's own scenes)
    spots = [('games/weekly_predict', (610, 20, 340, 290)), ('us/capsule_sealed', (440, 270, 290, 200)), ('games/auction', (730, 290, 270, 190))]
    for rel, (x, y, w, h) in spots:
        a = Image.open(ROOT / f'assets/atcha/{rel}_{t["art"]}.webp').convert('RGBA')
        a.thumbnail((w, h), Image.LANCZOS)
        shadow = Image.new('RGBA', a.size, (0, 0, 0, 0))
        img.paste(a, (x + (w - a.width) // 2, y + (h - a.height) // 2), a)
    px = ImageDraw.Draw(img)
    px.text((64, 150), 'Atcha HS', font=font('Fraunces-Light.ttf', 92), fill=t['ink'])
    px.text((68, 268), LINES[0], font=font('Inter-Medium.ttf', 34), fill=t['soft'])
    px.text((68, 314), LINES[1], font=font('Inter-Medium.ttf', 34), fill=t['soft'])
    img.save(OUT / f'feature-{name}.png')
print('ok')
