"""Key a flat green image and split it into its separate characters (connected components).
usage: split_chars.py in.jpeg outprefix [min_frac]   -> outprefix_1.png (left) ... ; prints bbox sizes"""
import sys, os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
sys.path.insert(0, os.path.dirname(__file__))
from key_green import key

def split(path, prefix, min_frac=0.05, pad=8):
    tmp = prefix + '_keyed.png'
    key(path, tmp, trim=False)
    im = Image.open(tmp).convert('RGBA')
    a = np.asarray(im.getchannel('A'))
    mask = a > 40
    lab, n = ndi.label(ndi.binary_dilation(mask, iterations=2))
    areas = ndi.sum(mask, lab, range(1, n + 1))
    order = sorted(range(n), key=lambda i: -areas[i])
    big = [i + 1 for i in order if areas[i] >= areas.max() * min_frac][:2]
    objs = ndi.find_objects(lab)
    groups = {}
    for b in big:
        sl = objs[b - 1]; y0, y1, x0, x1 = sl[0].start - 50, sl[0].stop + 50, sl[1].start - 50, sl[1].stop + 50
        keep = {b}
        for j in range(1, n + 1):
            if j in big or j in keep: continue
            sj = objs[j - 1]; cy = (sj[0].start + sj[0].stop) / 2; cx = (sj[1].start + sj[1].stop) / 2
            if y0 <= cy <= y1 and x0 <= cx <= x1: keep.add(j)
        groups[b] = keep
    comps = sorted(big, key=lambda b: objs[b - 1][1].start)
    outs = []
    for k, b in enumerate(comps, 1):
        m = np.isin(lab, list(groups[b])); m = ndi.binary_dilation(m, iterations=3)
        arr = np.asarray(im).copy(); arr[..., 3] = np.where(m, arr[..., 3], 0)
        r = Image.fromarray(arr, 'RGBA')
        x0, y0, x1, y1 = r.getchannel('A').point(lambda v: 255 if v > 12 else 0).getbbox()
        r = r.crop((max(0, x0 - pad), max(0, y0 - pad), min(r.width, x1 + pad), min(r.height, y1 + pad)))
        p = f'{prefix}_{k}.png'; r.save(p); outs.append((p, r.size))
    return outs

if __name__ == '__main__':
    print(split(sys.argv[1], sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 0.05))
