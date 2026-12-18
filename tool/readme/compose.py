#!/usr/bin/env python3
"""README media: puts the app's own renders on one quiet set of panels.

  flutter test --no-pub tool/readme/capture_test.dart   # frames → build/readme/<scene>/
  python3 tool/readme/compose.py [name…]                # → docs/media/*.webp, *.gif

One system for every picture: an 8 px grid, the app's wine and sun canvases, its two typefaces, the arch of its
scenes as the only shape, one accent at a time. Stills are the goldens the test suite compares, so the README can
only show what the app really draws. Needs Pillow and ffmpeg.
"""
import json, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'docs/media'
FRAMES = ROOT / 'build/readme'
G = ROOT / 'test/features'

WINE = ((0x5B, 0x1D, 0x3A), (0x2A, 0x09, 0x15))
SUN = ((0xFF, 0xF6, 0xE2), (0xF6, 0xD6, 0x84))
IVORY, IVORY2 = (0xFF, 0xEF, 0xE4), (0xD9, 0xB9, 0xB9)
INK, INK2 = (0x3A, 0x0F, 0x22), (0x7A, 0x55, 0x60)
SAFFRON, ROSE = (0xF4, 0xB9, 0x4B), (0xF4, 0xA3, 0xBF)


def font(name, size):
    return ImageFont.truetype(str(ROOT / f'assets/fonts/{name}.ttf'), size)


def gradient(size, tone):
    w, h = size
    strip = Image.new('RGB', (1, h))
    for y in range(h):
        t = y / max(1, h - 1)
        strip.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(*tone)))
    return strip.resize((w, h))


def mask(size, radius, ss=3):
    m = Image.new('L', (size[0] * ss, size[1] * ss))
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] * ss - 1, size[1] * ss - 1), radius * ss, fill=255)
    return m.resize(size, Image.LANCZOS)


def arch(canvas, cx, top, w, bottom, alpha, light):
    """The arch the app's scenes stand in: a half circle on a straight body."""
    ss = 2
    m = Image.new('L', (canvas.width * ss, canvas.height * ss))
    d = ImageDraw.Draw(m)
    x0, x1 = (cx - w // 2) * ss, (cx + w // 2) * ss
    d.ellipse((x0, top * ss, x1, (top + w) * ss), fill=alpha)
    d.rectangle((x0, (top + w // 2) * ss, x1, bottom * ss), fill=alpha)
    canvas.paste(Image.new('RGB', canvas.size, light), (0, 0), m.resize(canvas.size, Image.LANCZOS))


def phone(screen, width):
    """A screen in a thin dark body: no logo, no buttons, nothing to look at but the app."""
    b = max(6, round(width * 0.022))
    iw = width - 2 * b
    ih = round(iw * screen.height / screen.width)
    r = round(width * 0.135)
    body = Image.new('RGBA', (width, ih + 2 * b))
    body.paste(Image.new('RGBA', body.size, (0x16, 0x05, 0x0C, 255)), (0, 0), mask(body.size, r))
    edge = ImageChops.subtract(mask(body.size, r), _inset(body.size, r, 2))
    body.paste(Image.new('RGBA', body.size, (0x8E, 0x5A, 0x70, 255)), (0, 0), edge)
    inner = screen.convert('RGB').resize((iw, ih), Image.LANCZOS)
    body.paste(inner, (b, b), mask(inner.size, r - b))
    return body


def _inset(size, r, n):
    m = Image.new('L', size)
    m.paste(mask((size[0] - 2 * n, size[1] - 2 * n), r - n), (n, n))
    return m


def place(canvas, body, x, y, shade=110):
    pad = round(body.width * 0.2)
    a = Image.new('L', (body.width + 2 * pad, body.height + 2 * pad))
    a.paste(body.getchannel('A').point(lambda v: v * shade // 255), (pad, pad))
    a = a.filter(ImageFilter.GaussianBlur(pad * 0.36))
    canvas.paste(Image.new('RGB', a.size, (0x16, 0x03, 0x0B)), (x - pad, y - pad + round(pad * 0.4)), a)
    canvas.paste(body, (x, y), body)


def still(rel, crop=None):
    im = Image.open(G / rel).convert('RGB')
    # every phone shows the same 393×852 window, from the top
    h = round(im.width * 852 / 393)
    return im.crop((0, 0, im.width, min(im.height, h)))


def text(d, xy, s, f, fill, anchor='la', spacing=0):
    if not spacing:
        d.text(xy, s, font=f, fill=fill, anchor=anchor)
        return
    w = sum(d.textlength(c, font=f) + spacing for c in s) - spacing
    x = xy[0] - (w / 2 if anchor[0] == 'm' else 0)
    for c in s:
        d.text((x, xy[1]), c, font=f, fill=fill, anchor='l' + anchor[1])
        x += d.textlength(c, font=f) + spacing


def save(im, name):
    OUT.mkdir(parents=True, exist_ok=True)
    # full colour: a 256-colour PNG bands the canvas and turns the rose gold
    p = OUT / f'{name}.webp'
    im.save(p, quality=93, method=6)
    print(f'{p.relative_to(ROOT)}  {im.width}x{im.height}  {p.stat().st_size // 1024} KB')


# ── stills ─────────────────────────────────────────────────────────────────

def hero():
    W, H = 1920, 1080
    c = gradient((W, H), WINE)
    arch(c, 1344, 40, 1056, H, 18, IVORY)
    d = ImageDraw.Draw(c)
    # one column of type, one group of phones, the space between them does the rest
    x = 128
    text(d, (x + 4, 360), 'İKİNİZ İÇİN', font('Inter-SemiBold', 24), SAFFRON, spacing=5)
    d.text((x - 8, 376), 'Atcha', font=font('FrauncesDisplay-Light', 208), fill=IVORY)
    d.text((x + 2, 644), 'Önce kendi cevabınız,', font=font('Fraunces-Light', 48), fill=IVORY)
    d.text((x + 2, 704), 'sonra birlikte açılır.', font=font('Fraunces-LightItalic', 48), fill=IVORY)
    left = phone(still('question/goldens/reveal_ready_standard.png'), 320)
    right = phone(still('today/goldens/today_day_done_yellow_standard.png'), 320)
    mid = phone(still('today/goldens/today_day_fresh_standard.png'), 400)
    place(c, left, 912, 240)
    place(c, right, 1456, 240)
    place(c, mid, 1144, 112, 150)
    save(c, 'hero')


def trio(name, shots, tone='wine'):
    """Three steps of one story: equal phones, equal gaps, one line under each."""
    W, H, pw, gap = 1800, 1120, 400, 136
    dark = tone == 'wine'
    c = gradient((W, H), WINE if dark else SUN)
    x0 = (W - 3 * pw - 2 * gap) // 2
    bodies = [phone(still(s), pw) for s, _, _ in shots]
    d = ImageDraw.Draw(c)
    for i, (body, (_, head, line)) in enumerate(zip(bodies, shots)):
        x = x0 + i * (pw + gap)
        place(c, body, x, 72, 110 if dark else 70)
        cx = x + pw // 2
        d.text((cx, 996), head, font=font('Fraunces-Light', 38), fill=IVORY if dark else INK, anchor='mm')
        d.text((cx, 1042), line, font=font('Inter-Regular', 23), fill=IVORY2 if dark else INK2, anchor='mm')
    save(c, name)


def themes():
    """The same screen in both looks, cut down the middle: one layout, two lights."""
    W, H, pw = 1800, 1040, 424
    c = gradient((W, H), WINE)
    c.paste(gradient((W // 2, H), SUN), (W // 2, 0))
    a = phone(still('today/goldens/today_day_fresh_standard.png'), pw)
    b = phone(still('today/goldens/today_day_fresh_yellow_standard.png'), pw)
    body = a.copy()
    half = pw // 2
    body.paste(b.crop((half, 0, pw, b.height)), (half, 0))
    place(c, body, (W - pw) // 2, 56, 120)
    d = ImageDraw.Draw(c)
    for cx, head, line, i1, i2 in ((344, 'Bordo', 'the evening look', IVORY, IVORY2), (W - 344, 'Güneş', 'the daylight look', INK, INK2)):
        d.text((cx, 496), head, font=font('FrauncesDisplay-Light', 96), fill=i1, anchor='mm')
        d.text((cx, 578), line, font=font('Inter-Regular', 25), fill=i2, anchor='mm')
    save(c, 'themes')


# ── motion ─────────────────────────────────────────────────────────────────

def finger(screen, x, y, t):
    """Where the finger lands: a soft disc that arrives and leaves (t 0…1)."""
    k = screen.width / 393
    r = (26 - 6 * min(1, t * 2)) * k
    a = round(150 * (1 - max(0, t - 0.5) * 2))
    lay = Image.new('RGBA', screen.size)
    ImageDraw.Draw(lay).ellipse((x * k - r, y * k - r, x * k + r, y * k + r), fill=(*SAFFRON, a), outline=(255, 255, 255, a), width=round(1.5 * k))
    return Image.alpha_composite(screen.convert('RGBA'), lay).convert('RGB')


def reel(name, tone='wine', step=2, hold=1600, scenes=None, width=440):
    """One scene's frames in the phone, every [step]th of 25 a second; a held end, then a dissolve to the start."""
    pad = 40
    shots = []
    for scene in scenes or [name]:
        meta = json.loads((FRAMES / scene / 'taps.json').read_text())
        for n in range(0, meta['frames'], step):
            im = Image.open(FRAMES / scene / f'{n:04d}.png').convert('RGB')
            for t in meta['taps']:
                span = 1 if t.get('drag') else 11
                if t['frame'] <= n < t['frame'] + span:
                    im = finger(im, t['x'], t['y'], 0.3 if t.get('drag') else (n - t['frame']) / span)
            shots.append(im)
    first = phone(shots[0], width)
    W, H = width + 2 * pad, first.height + 2 * pad
    W, H = W + W % 2, H + H % 2
    base = gradient((W, H), WINE if tone == 'wine' else SUN)
    place(base, first, pad, pad, 110 if tone == 'wine' else 70)
    frames = []
    for s in shots:
        f = base.copy()
        b = phone(s, width)
        f.paste(b, (pad, pad), b)
        frames.append(f)
    times = [40 * step] * len(frames)
    # identical neighbours become one longer frame
    kept, ks = [frames[0]], [times[0]]
    for f, t in zip(frames[1:], times[1:]):
        if ImageChops.difference(f, kept[-1]).getbbox() is None:
            ks[-1] += t
        else:
            kept.append(f)
            ks.append(t)
    ks[-1] += hold
    end = kept[-1]
    for i in range(1, 6):
        kept.append(Image.blend(end, frames[0], i / 6))
        ks.append(60)
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        lines = []
        for i, (f, t) in enumerate(zip(kept, ks)):
            f.save(f'{tmp}/{i:04d}.png')
            lines.append(f"file '{tmp}/{i:04d}.png'\nduration {t / 1000}")
        lines.append(f"file '{tmp}/{len(kept) - 1:04d}.png'")
        Path(f'{tmp}/list.txt').write_text('\n'.join(lines))
        out = OUT / f'{name}.gif'
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', f'{tmp}/list.txt', '-fps_mode', 'vfr', '-filter_complex',
                        '[0:v]split[a][b];[a]palettegen=max_colors=224:stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle',
                        '-loop', '0', str(out)], check=True)
    print(f'{out.relative_to(ROOT)}  {W}x{H}  {len(kept)} frames  {sum(ks) / 1000:.1f} s  {out.stat().st_size // 1024} KB')


JOBS = {
    'hero': hero,
    'themes': themes,
    'day': lambda: trio('day', [
        ('today/goldens/today_day_fresh_standard.png', 'One card', 'a short warm-up, then the question'),
        ('question/goldens/compose_text_filled_standard.png', 'Your own words', 'your partner cannot see them yet'),
        ('today/goldens/today_day_done_standard.png', 'Both, side by side', 'the day closes, the talk stays open'),
    ]),
    'explore': lambda: trio('explore', [
        ('play/goldens/atolye_kesfet_top_sun_standard.png', 'Explore', 'the next topic, and why it was picked'),
        ('play/goldens/atolye_konu_sun_standard.png', 'A topic', 'how far the two of you have come'),
        ('play/goldens/warmup_ladder_result_sun_standard.png', 'A result', 'two orders, where they meet'),
    ], 'sun'),
    'keep': lambda: trio('keep', [
        ('memories/goldens/gecmis_red.png', 'Memories', 'one small thing a week'),
        ('memories/goldens/capsule_list_red.png', 'Time capsule', 'written now, opened on its day'),
        ('us/goldens/us_rich_light_standard.png', 'Us', 'days, dates and badges together'),
    ]),
    'reveal': lambda: reel('reveal', step=1, hold=2000),
    'ladder': lambda: reel('ladder'),
    'hearts': lambda: reel('hearts'),
    'journey': lambda: reel('journey'),
    'welcome': lambda: reel('welcome', tone='sun', scenes=['welcome_sun']),
}

if __name__ == '__main__':
    for job in sys.argv[1:] or JOBS:
        JOBS[job]()
