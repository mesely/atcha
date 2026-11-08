#!/usr/bin/env python3
"""The likeness gate, as a picture: the approved references next to the candidate cut-outs.

usage: python3 tool/v112/art/gate_sheet.py out.jpg cut1.png [cut2.png ...] [--close love_embrace,love_kiss]

Top strip: Hilo and Selo's busts and 'love' faces (assets/atcha/cast) and two existing scenes as the
reference for proportions and material. Then one row per candidate: the whole figure, and its heads
(the top third) enlarged 2x. A candidate passes only if the two people are unmistakably the same two
characters (see LOG.md for the criteria). Look at the sheet; do not trust a script for this.
"""
import os, sys
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
CAST = os.path.join(ROOT, 'assets/atcha/cast')
BG = (122, 168, 122)


def fit(im, h):
    return im.resize((max(1, round(im.width * h / im.height)), h), Image.LANCZOS)


def paste(canvas, im, x, y):
    canvas.paste(im, (x, y), im)
    return x + im.width + 10


def main(argv):
    out = argv[0]
    close = ['love_embrace', 'love_kiss']
    cuts = []
    i = 1
    while i < len(argv):
        if argv[i] == '--close':
            close = argv[i + 1].split(',')
            i += 2
        else:
            cuts.append(argv[i])
            i += 1
    refs = ['bust_hilo', 'bust_selo', 'face_hilo_love', 'face_selo_love'] + close
    ref_ims = [fit(Image.open(os.path.join(CAST, r + '.webp')).convert('RGBA'), 300) for r in refs]
    rows = []
    for c in cuts:
        im = Image.open(c).convert('RGBA')
        full = fit(im, 560)
        head = im.crop((0, 0, im.width, int(im.height * 0.34)))
        head = head.resize((head.width * 2, head.height * 2), Image.LANCZOS)
        head = fit(head, 330)
        rows.append((os.path.basename(c), full, head))
    W = max(sum(r.width + 10 for r in ref_ims), max(f.width + h.width + 30 for _, f, h in rows))
    H = 320 + sum(560 + 30 for _ in rows)
    S = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(S)
    x = 6
    for r, n in zip(ref_ims, refs):
        paste(S, r, x, 6)
        d.text((x, 306), n, fill=(0, 0, 0))
        x += r.width + 10
    y = 330
    for n, full, head in rows:
        x = paste(S, full, 6, y)
        paste(S, head, x, y)
        d.text((6, y + 562), n, fill=(0, 0, 0))
        y += 590
    S.save(out, quality=88)
    print(out, S.size)


if __name__ == '__main__':
    main(sys.argv[1:])
