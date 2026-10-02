"""Tileable film grain for large wine areas.

RGBA: white specks lighten, black specks darken, alpha carries the strength,
so the texture works with plain source-over blending at any opacity. Blurred
with wrap-around (tile 3x3, blur, crop the centre) so the edges meet.
"""
import random
import sys

from PIL import Image, ImageFilter

N = int(sys.argv[2]) if len(sys.argv) > 2 else 256
GAIN = 26.0  # alpha per standard deviation (of 255)
random.seed(20261002)

noise = Image.new('L', (N, N))
px = noise.load()
for y in range(N):
    for x in range(N):
        v = random.gauss(0, 1)
        px[x, y] = max(0, min(255, int(128 + v * 48)))

big = Image.new('L', (N * 3, N * 3))
for i in range(3):
    for j in range(3):
        big.paste(noise, (i * N, j * N))
big = big.filter(ImageFilter.GaussianBlur(0.55))
soft = big.crop((N, N, 2 * N, 2 * N))

out = Image.new('RGBA', (N, N))
sp, op = soft.load(), out.load()
for y in range(N):
    for x in range(N):
        d = (sp[x, y] - 128) / 48.0
        a = int(min(255, abs(d) * GAIN))
        c = 255 if d > 0 else 0
        op[x, y] = (c, c, c, a)
out.save(sys.argv[1], optimize=True)
print(sys.argv[1], out.size)
