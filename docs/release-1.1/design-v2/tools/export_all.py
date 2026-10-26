"""Key, split and export Gemini pair scenes into the design board's avatars folder (+ full-res PNGs in scratch).
usage: export_all.py            (processes every entry in SINGLES / DOUBLES whose source exists)"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from PIL import Image
import key_green, split_chars, finish

S = '/private/tmp/claude-501/-Users-selmanyilmaz-atcha-run/72f5a556-848f-4146-86c5-48d8cb5dc7ff/scratchpad/dv2/'
G, K = S + 'gen3/', S + 'keyed3/'
OUT = '/Users/selmanyilmaz/atcha-run/docs/release-1.1/design-v2/avatars/'
os.makedirs(K, exist_ok=True)
SINGLES = ['kitchen', 'pinky', 'whisper', 'point']
G4 = S + 'gen4/'
G5D = S + 'gen5/'
DOUBLES = {'hug_back': ('embrace', 'backhug'), 'd2_forehead_lip': ('forehead', 'lipkiss'), 'd3_cheek_stroke': ('kiss', 'hairstroke'), 'd4_tug_forehead': ('hairtug', 'gaze'),
           'd5_chase_tickle': ('chase', 'tickle'), 'd6_fall_lift': ('fall', 'lift'), 'd7_piggy_dance': ('piggy', 'dance'), 'd8_whisper_earbuds': ('earwhisper', 'earbuds'), 'd9_fall_umbrella': ('fall', 'umbrella'),
           'fig_apart': ('hilo_full', 'selo_full'), 'bust_b': ('hilo_bust_b', 'selo_bust_b'),
           'cheers_heart': ('cheers', 'heart'), 'flags_think': ('flags', 'think'), 'blanket_album': ('blanket', 'album'),
           'lap_phones': ('lap', 'phones'), 'picnic_stars': ('picnic', 'stars'), 'spoon_backrest': ('spoon', 'backrest'),
           'lying_walk': ('lying', 'walk'), 'busts_pair_01': ('hilo_bust', 'selo_bust')}

def save(img, name, maxh=1000):
    img = finish.clean(img)
    bb = img.getchannel('A').point(lambda v: 255 if v > 12 else 0).getbbox(); img = img.crop(bb)
    img.save(K + name + '.png')
    w, h = img.size; s = min(1.0, maxh / max(w, h))
    small = img.resize((max(1, int(w * s)), max(1, int(h * s))), Image.LANCZOS)
    small.save(OUT + 'scene_' + name + '.webp' if not name.endswith(('_bust', '_full')) else OUT + name + '_v3.webp', quality=90, method=6)
    return img.size

GRIDS = {
    'hilo_expr': (3, 2, ['laugh', 'surprise', 'wink', 'love', 'sleepy', 'think'], 'face_hilo_'),
    'selo_expr': (3, 2, ['laugh', 'surprise', 'wink', 'love', 'sleepy', 'think'], 'face_selo_'),
    'medal1': (3, 3, ['aile', 'anilar', 'arzu', 'bildirim', 'birlikte_yasam', 'bizim_evde', '_dup', 'cesur_gece', 'derin'], 'medal_'),
    'medal2': (3, 3, ['dugun_nisan', 'eglenceli', 'evlilik', 'flortoz', 'gelecek', 'gelenek_degerler', '_dup', 'gunluk', 'iletisim'], 'medal_'),
    'medal3': (3, 3, ['iyi_haber', 'kapsul', 'kariyer', 'kayin_aile', 'kiskanclik', 'onarim_baglanma', 'para', 'para_hayat', 'huzur'], 'medal_'),
    'medal4': (3, 3, ['plus', 'romantik', 'sinirlar', 'sosyal_hayat', 'takdir_minnet', 'takvim', '_dup', 'uzak_mesafe', 'yakinlik'], 'medal_'),
}

def grid_cells(path, cols, rows, names, prefix, maxh=700):
    import numpy as np
    from scipy import ndimage as ndi
    im = Image.open(path).convert('RGB'); W, H = im.size
    for k, nm in enumerate(names):
        if nm.startswith('_'): continue
        r, c = divmod(k, cols)
        box = (int(c * W / cols), int(r * H / rows), int((c + 1) * W / cols), int((r + 1) * H / rows))
        tmp = K + f'{prefix}{nm}_cell.png'; im.crop(box).save(tmp)
        key_green.key(tmp, K + f'{prefix}{nm}_raw.png', trim=False)
        k_im = Image.open(K + f'{prefix}{nm}_raw.png').convert('RGBA')
        a = np.asarray(k_im.getchannel('A')) > 40
        lab, n = ndi.label(ndi.binary_dilation(a, iterations=4))
        if n > 1:
            sizes = ndi.sum(a, lab, range(1, n + 1)); big = 1 + int(np.argmax(sizes))
            m = ndi.binary_dilation(lab == big, iterations=2)
            arr = np.asarray(k_im).copy(); arr[..., 3] = np.where(m, arr[..., 3], 0); k_im = Image.fromarray(arr, 'RGBA')
        k_im = finish.clean(k_im)
        bb = k_im.getchannel('A').point(lambda v: 255 if v > 12 else 0).getbbox(); k_im = k_im.crop(bb)
        k_im.save(K + f'{prefix}{nm}.png')
        w, h = k_im.size; sc = min(1.0, maxh / max(w, h))
        k_im.resize((max(1, int(w * sc)), max(1, int(h * sc))), Image.LANCZOS).save(OUT + f'{prefix}{nm}_v3.webp', quality=90, method=6)
        print(prefix + nm, k_im.size)

G5 = S + 'gen5/'
MEDALS = {
    'med1': ['aile', 'anilar', 'arzu', 'bildirim', 'birlikte_yasam', 'bizim_evde', 'cesur_gece', 'derin', 'dugun_nisan'],
    'med2': ['eglenceli', 'evlilik', 'flortoz', 'gelecek', 'gelenek_degerler', 'gunluk', 'iletisim', 'iyi_haber', 'kapsul'],
    'med3': ['kariyer', 'kayin_aile', 'kiskanclik', 'onarim_baglanma', 'para', 'para_hayat', 'huzur', 'plus', 'romantik'],
    'med5': ['kariyer', 'ilk_ev', 'hafta_sonu', 'evde_yemek'],
    'med4': ['sinirlar', 'sosyal_hayat', 'takdir_minnet', 'takvim', 'uzak_mesafe', 'yakinlik', 'oyun', 'tatil', 'yemek'],
}

def medal_cells(path, names, size=520):
    import numpy as np
    from scipy import ndimage as ndi
    im = Image.open(path).convert('RGB'); W, H = im.size
    a = np.asarray(im).astype(np.int32)
    bg = (a[..., 1] > 170) & (a[..., 0] < 120) & (a[..., 2] < 120) & (a[..., 1] - np.maximum(a[..., 0], a[..., 2]) > 90)
    E = 9
    er = ndi.binary_erosion(~bg, iterations=E)
    lab, n = ndi.label(er)
    areas = ndi.sum(er, lab, range(1, n + 1))
    keep = [i + 1 for i in range(n) if areas[i] > areas.max() * 0.4]
    cells = []
    for i in keep:
        cy, cx = ndi.center_of_mass(lab == i); r = (areas[i - 1] / np.pi) ** 0.5 + E
        cells.append((int(cy // (H / 3)), cx, cy, r))
    cells.sort(key=lambda t: (t[0], t[1]))
    if len(cells) != len(names):
        print('WARN', path, 'found', len(cells), 'medallions, expected', len(names))
    SS = 4
    for (row, cx, cy, r), nm in zip(cells, names):
        R = r - 3.0; half = int(R + 6)
        x0, y0 = int(round(cx)) - half, int(round(cy)) - half
        crop = im.crop((x0, y0, x0 + 2 * half, y0 + 2 * half)).convert('RGBA')
        yy, xx = np.mgrid[0:2 * half * SS, 0:2 * half * SS] / SS
        d = ((xx - (cx - x0)) ** 2 + (yy - (cy - y0)) ** 2) ** 0.5
        m = (d <= R).astype(np.float32)
        m = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize((2 * half, 2 * half), Image.LANCZOS))
        crop.putalpha(Image.fromarray(m))
        crop = crop.crop(crop.getchannel('A').point(lambda v: 255 if v > 10 else 0).getbbox())
        w, h = crop.size; sc = size / max(w, h)
        crop.resize((int(w * sc), int(h * sc)), Image.LANCZOS).save(OUT + f'medal_{nm}_v3.webp', quality=90, method=6)
        print('medal', nm, crop.size)

only = set(sys.argv[1:])
for g, names in MEDALS.items():
    p = G5 + g + '.jpeg'
    if os.path.exists(p) and (not only or g in only):
        medal_cells(p, names)
for g, (cols, rows, names, prefix) in GRIDS.items():
    p = G + g + '.jpeg'
    if os.path.exists(p) and (not only or g in only):
        grid_cells(p, cols, rows, names, prefix)
for n in SINGLES:
    p = G + n + '.jpeg'
    if os.path.exists(p) and (not only or n in only):
        key_green.key(p, K + n + '_raw.png', trim=True, pad=6)
        print(n, save(Image.open(K + n + '_raw.png'), n))
for d, (a, b) in DOUBLES.items():
    p = next((q for q in (G5D + d + '.jpeg', G4 + d + '.jpeg', G + d + '.jpeg') if os.path.exists(q)), G + d + '.jpeg')
    if os.path.exists(p) and (not only or d in only):
        outs = split_chars.split(p, K + d, 0.05)
        outs = outs[:2]
        for (path, _), nm in zip(outs, (a, b)):
            print(d, nm, save(Image.open(path), nm))
