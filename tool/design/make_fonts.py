"""Instance static TTFs from the variable Inter (and serif candidates).

Inter[opsz,wght] -> Inter (opsz 14) 400/500/600/700, Inter Display (opsz 32)
500/600, Inter Italic (opsz 14) 400/500. Subset to Latin + Latin Extended
(Turkish needs Latin Extended-A) keeping every OpenType layout feature.

Mode `cyrillic` (1.0.7): the same instances holding Cyrillic only
(InterCyrillic*, ~27 KB each). They are the fallback families of the type
styles, so Latin text renders exactly as before and Ukrainian gets Inter
instead of the phone's font. Fraunces has no Cyrillic; Ukrainian headlines
fall back to Inter Display.
"""
import os
import sys

from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools import subset

SRC = sys.argv[1]
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)

UNICODES = (
    list(range(0x0020, 0x007F))  # Basic Latin
    + list(range(0x00A0, 0x0180))  # Latin-1 Supplement + Latin Extended-A
    + list(range(0x0180, 0x0250))  # Latin Extended-B
    + list(range(0x02B0, 0x0300))  # spacing modifiers
    + list(range(0x0300, 0x0370))  # combining marks (İ, dotted forms)
    + list(range(0x1E00, 0x1F00))  # Latin Extended Additional
    + list(range(0x2000, 0x2070))  # General Punctuation
    + list(range(0x2070, 0x20A0))  # super/subscripts
    + list(range(0x20A0, 0x20C1))  # currency (₺)
    + list(range(0x2100, 0x2150))  # letterlike
    + list(range(0x2150, 0x2190))  # number forms
    + list(range(0x2190, 0x2200))  # arrows
    + list(range(0x2200, 0x2300))  # math operators
    + [0x25CF, 0x25CB, 0x2713, 0x2715, 0xFEFF, 0xFFFD]
)


CYRILLIC = list(range(0x0400, 0x0530)) + [0x2116]  # + Cyrillic Supplement, №


def make(src, out_name, coords, family=None, unicodes=None):
    font = TTFont(os.path.join(SRC, src))
    static = instancer.instantiateVariableFont(font, coords, updateFontNames=False)
    opts = subset.Options()
    opts.layout_features = ['*']
    opts.name_IDs = ['*']
    opts.name_languages = ['*']
    opts.notdef_outline = True
    opts.glyph_names = False
    opts.hinting = True
    sub = subset.Subsetter(opts)
    sub.populate(unicodes=unicodes or UNICODES)
    sub.subset(static)
    path = os.path.join(OUT, out_name)
    static.save(path)
    print(out_name, os.path.getsize(path))


mode = sys.argv[3] if len(sys.argv) > 3 else 'inter'
if mode == 'inter':
    for w, n in [(400, 'Regular'), (500, 'Medium'), (600, 'SemiBold'), (700, 'Bold')]:
        make('Inter.ttf', f'Inter-{n}.ttf', {'opsz': 14, 'wght': w})
    for w, n in [(500, 'Medium'), (600, 'SemiBold')]:
        make('Inter.ttf', f'InterDisplay-{n}.ttf', {'opsz': 32, 'wght': w})
    for w, n in [(400, 'Italic'), (500, 'MediumItalic')]:
        make('Inter-Italic.ttf', f'Inter-{n}.ttf', {'opsz': 14, 'wght': w})
elif mode == 'cyrillic':
    for w, n in [(400, 'Regular'), (500, 'Medium'), (600, 'SemiBold'), (700, 'Bold')]:
        make('Inter.ttf', f'InterCyrillic-{n}.ttf', {'opsz': 14, 'wght': w}, unicodes=CYRILLIC)
    for w, n in [(500, 'Medium'), (600, 'SemiBold')]:
        make('Inter.ttf', f'InterCyrillicDisplay-{n}.ttf', {'opsz': 32, 'wght': w}, unicodes=CYRILLIC)
elif mode == 'moment':
    make('Fraunces.ttf', 'Fraunces-Light.ttf', {'opsz': 72, 'wght': 300, 'SOFT': 100, 'WONK': 0})
    make('Fraunces-Italic.ttf', 'Fraunces-LightItalic.ttf', {'opsz': 72, 'wght': 300, 'SOFT': 100, 'WONK': 0})
    make('Fraunces.ttf', 'FrauncesDisplay-Light.ttf', {'opsz': 144, 'wght': 300, 'SOFT': 100, 'WONK': 0})
elif mode == 'serif':
    make('Fraunces.ttf', 'Fraunces-Light-Soft.ttf', {'opsz': 144, 'wght': 300, 'SOFT': 100, 'WONK': 0})
    make('Fraunces.ttf', 'Fraunces-Regular-Soft.ttf', {'opsz': 144, 'wght': 380, 'SOFT': 50, 'WONK': 0})
    make('Fraunces-Italic.ttf', 'Fraunces-LightItalic-Soft.ttf', {'opsz': 144, 'wght': 300, 'SOFT': 100, 'WONK': 1})
    make('Newsreader.ttf', 'Newsreader-Light.ttf', {'opsz': 72, 'wght': 300})
    make('Newsreader.ttf', 'Newsreader-Regular.ttf', {'opsz': 72, 'wght': 400})
    make('Newsreader-Italic.ttf', 'Newsreader-LightItalic.ttf', {'opsz': 72, 'wght': 300})
