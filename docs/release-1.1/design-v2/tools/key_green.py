"""Chroma-key a flat #00FF00 backdrop to a transparent PNG with despill.
usage: key_green.py in.png out.png [--trim]"""
import sys
import numpy as np
from PIL import Image, ImageFilter

def key(path, out, trim=True, pad=6):
    im = Image.open(path).convert('RGB')
    a = np.asarray(im).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # greenness: how much green exceeds the other channels
    gn = g - np.maximum(r, b)
    # background if strongly green and bright
    bg = np.clip((gn - 22.0) / 70.0, 0, 1)           # 0 = subject, 1 = background
    alpha = 1.0 - bg
    # clean tiny holes / speckle with a small median-ish blur on the alpha
    al = Image.fromarray((alpha * 255).astype(np.uint8))
    al = al.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    alpha = np.asarray(al).astype(np.float32) / 255.0
    # despill: clamp green to the max of red/blue where there is any green cast
    cap = np.maximum(r, b) + 6.0
    spill = np.clip((gn) / 60.0, 0, 1)
    g2 = np.where(gn > 0, np.minimum(g, cap + (1 - spill) * 30), g)
    # un-premultiply-ish: pull edge colour toward the subject colour
    out_rgb = np.stack([r, g2, b], axis=-1)
    rgba = np.dstack([out_rgb, alpha * 255.0]).clip(0, 255).astype(np.uint8)
    res = Image.fromarray(rgba, 'RGBA')
    if trim:
        bb = res.getchannel('A').point(lambda v: 255 if v > 12 else 0).getbbox()
        if bb:
            x0, y0, x1, y1 = bb
            res = res.crop((max(0, x0 - pad), max(0, y0 - pad), min(res.width, x1 + pad), min(res.height, y1 + pad)))
    res.save(out)
    return res.size

if __name__ == '__main__':
    print(key(sys.argv[1], sys.argv[2], '--notrim' not in sys.argv))
