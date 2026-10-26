"""Build round avatar chips + the standing pair from the v3 busts/full figures."""
import os
from PIL import Image, ImageDraw
K = '/private/tmp/claude-501/-Users-selmanyilmaz-atcha-run/72f5a556-848f-4146-86c5-48d8cb5dc7ff/scratchpad/dv2/keyed3/'
OUT = '/Users/selmanyilmaz/atcha-run/docs/release-1.1/design-v2/avatars/'

def chip(img, box, bg, name, size=400):
    c = img.crop(box).resize((size, size), Image.LANCZOS)
    base = Image.new('RGBA', (size, size), bg + (255,)); base.alpha_composite(c)
    m = Image.new('L', (size * 2, size * 2), 0); ImageDraw.Draw(m).ellipse((0, 0, size * 2 - 1, size * 2 - 1), fill=255); m = m.resize((size, size), Image.LANCZOS)
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0)); out.paste(base, (0, 0), m)
    out.save(OUT + name + '.webp', quality=92, method=6)
    return out

h = Image.open(K + 'hilo_bust.png').convert('RGBA'); s = Image.open(K + 'selo_bust.png').convert('RGBA')
print(h.size, s.size)
hw, hh = h.size; sw, sh = s.size
hbox = (0, int(hh * 0.03), hw, int(hh * 0.03) + hw)
sbox = (0, int(sh * 0.0), sw, sw)
A = chip(h, hbox, (244, 214, 196), 'hilo_avatar_v3'); B = chip(s, sbox, (214, 226, 238), 'selo_avatar_v3')
chip(h, hbox, (122, 52, 82), 'hilo_avatar_v3_wine'); chip(s, sbox, (122, 52, 82), 'selo_avatar_v3_wine')
for nm in ('hilo', 'selo'):
    im = Image.open(K + f'{nm}_bust.png'); w, hgt = im.size; sc = 700 / w
    im.resize((700, int(hgt * sc)), Image.LANCZOS).save(OUT + f'{nm}_bust_v3.webp', quality=92, method=6)
# standing pair from the two full figures (kept in true relative scale, set close together)
hf = Image.open(K + 'hilo_full.png').convert('RGBA'); sf = Image.open(K + 'selo_full.png').convert('RGBA')
H = max(hf.height, sf.height)
sc_h = 0.94 * H / hf.height if False else 1.0
W = hf.width + sf.width - 90
pair = Image.new('RGBA', (W, H), (0, 0, 0, 0))
pair.alpha_composite(hf, (0, H - hf.height)); pair.alpha_composite(sf, (hf.width - 90, H - sf.height))
pair = pair.crop(pair.getchannel('A').getbbox()); sc = 1000 / max(pair.size)
pair.resize((int(pair.width * sc), int(pair.height * sc)), Image.LANCZOS).save(OUT + 'pair_standing_v3.webp', quality=90, method=6)
# contact
sheet = Image.new('RGBA', (900, 300), (58, 15, 36, 255))
sheet.alpha_composite(Image.open(OUT + 'hilo_bust_v3.webp').convert('RGBA').resize((220, 242)), (10, 20))
sheet.alpha_composite(Image.open(OUT + 'selo_bust_v3.webp').convert('RGBA').resize((200, 240)), (250, 20))
for i, z in enumerate((130, 64, 44, 30)):
    sheet.alpha_composite(A.resize((z, z)), (470 + i * 90, 20)); sheet.alpha_composite(B.resize((z, z)), (470 + i * 90, 160))
sheet.alpha_composite(Image.open(OUT + 'pair_standing_v3.webp').convert('RGBA').resize((90, 270)), (820, 15))
sheet.convert('RGB').save(K + '_avatars_v3.jpg', quality=90)
