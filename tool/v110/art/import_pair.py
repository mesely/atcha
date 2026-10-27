#!/usr/bin/env python3
"""Import the 1.1 pair art (docs/release-1.1/design-v2/avatars) into the app.

Writes assets/atcha/cast/{love_*,medal_*,face_*,bust_*}.webp and the two profile
pictures assets/atcha/avatars/{hilo,selo}.jpg, and prints the Dart enum rows for
lib/design/art/love.dart. Scenes are transparent cut-outs: this adds a soft
contact shadow under the feet (like the 1.0.9 set had) and normalises size.

usage: python3 tool/v110/art/import_pair.py            (from the repo root)
"""
import os, sys, glob
from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
SRC = os.path.join(ROOT, 'docs/release-1.1/design-v2/avatars')
DST = os.path.join(ROOT, 'assets/atcha/cast')
AVA = os.path.join(ROOT, 'assets/atcha/avatars')

# Scenes that sit or lie: they bring their own ground (wide compositions).
RESTS = {'lying', 'spoon', 'stars', 'blanket', 'lap', 'album', 'picnic', 'phones', 'think', 'backrest', 'tickle', 'umbrella_no'}
STAND_H = 640
WIDE_W = 860
PAD = 18


def shadowed(im):
    """Add a soft contact shadow under the figure and padding around it."""
    w, h = im.size
    canvas = Image.new('RGBA', (w + 2 * PAD, h + 2 * PAD), (0, 0, 0, 0))
    # ellipse shadow under the lowest opaque rows
    a = im.getchannel('A')
    bb = a.getbbox()
    sh = Image.new('L', canvas.size, 0)
    from PIL import ImageDraw
    d = ImageDraw.Draw(sh)
    cx = PAD + (bb[0] + bb[2]) // 2
    sw = int((bb[2] - bb[0]) * 0.62)
    base = PAD + bb[3] - 4
    d.ellipse((cx - sw // 2, base - 7, cx + sw // 2, base + 9), fill=95)
    sh = sh.filter(ImageFilter.GaussianBlur(6))
    black = Image.new('RGBA', canvas.size, (20, 4, 10, 255))
    black.putalpha(sh)
    canvas.alpha_composite(black)
    canvas.alpha_composite(im, (PAD, PAD))
    return canvas


def save_webp(im, path, q=88):
    im.save(path, 'WEBP', quality=q, method=6)


def main():
    for old in glob.glob(os.path.join(DST, '*.webp')):
        os.remove(old)
    os.makedirs(DST, exist_ok=True)
    rows = []
    for f in sorted(glob.glob(os.path.join(SRC, 'scene_*.webp'))):
        n = os.path.basename(f)[6:-5]
        if n.endswith('_b'):
            continue
        im = Image.open(f).convert('RGBA')
        a = im.getchannel('A').getbbox()
        im = im.crop(a)
        wide = n in RESTS or im.width > im.height * 1.05
        if wide:
            s = WIDE_W / im.width if im.width > WIDE_W else 1.0
            s = min(s, 720 / im.height) if im.height * s > 720 else s
        else:
            s = STAND_H / im.height
        im = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
        im = shadowed(im)
        save_webp(im, os.path.join(DST, f'love_{n}.webp'))
        rows.append((n, im.width, im.height, n in RESTS or wide))
    for f in sorted(glob.glob(os.path.join(SRC, 'medal_*_v3.webp'))):
        n = os.path.basename(f)[6:-8]
        im = Image.open(f).convert('RGBA').resize((360, 360), Image.LANCZOS)
        save_webp(im, os.path.join(DST, f'medal_{n}.webp'), 90)
    for f in sorted(glob.glob(os.path.join(SRC, 'face_*_v3.webp'))):
        n = os.path.basename(f)[5:-8]
        im = Image.open(f).convert('RGBA')
        s = 360 / im.height
        save_webp(im.resize((round(im.width * s), 360), Image.LANCZOS), os.path.join(DST, f'face_{n}.webp'), 88)
    for who in ('hilo', 'selo'):
        for suffix, out in (('', f'bust_{who}'), ('_b', f'bust_{who}_b')):
            f = os.path.join(SRC, f'{who}_bust{suffix}_v3.webp')
            if os.path.exists(f):
                im = Image.open(f).convert('RGBA')
                s = 520 / im.height
                save_webp(im.resize((round(im.width * s), 520), Image.LANCZOS), os.path.join(DST, out + '.webp'), 90)
        # the round chip, kept as a transparent webp for in-app faces
        f = os.path.join(SRC, f'{who}_avatar_v3.webp')
        im = Image.open(f).convert('RGBA').resize((256, 256), Image.LANCZOS)
        save_webp(im, os.path.join(DST, f'avatar_{who}.webp'), 90)
        # the profile picture (a square JPEG: the chip over its own backdrop)
        bg = (244, 214, 196) if who == 'hilo' else (214, 226, 238)
        sq = Image.new('RGB', (512, 512), bg)
        big = Image.open(f).convert('RGBA').resize((512, 512), Image.LANCZOS)
        sq.paste(big, (0, 0), big)
        os.makedirs(AVA, exist_ok=True)
        sq.save(os.path.join(AVA, f'{who}.jpg'), quality=90)
    print('// love.dart rows (name, width, height, rests)')
    for n, w, h, r in rows:
        print(f"  {n}('love_{n}', {w}, {h}{', rests: true' if r else ''}),")


if __name__ == '__main__':
    main()
