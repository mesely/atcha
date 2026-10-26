"""Shared components for the Atcha 1.1 "Atölye" concept board (HTML strings)."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from icons import icon
from objects import obj, DEFS

AV = 'avatars/'
CAST = '../../../assets/atcha/cast/'   # old clay scenes, referenced only where marked "eski poz"

HUE = {
    'saffron': ('var(--saffron)', 'var(--saffron-p)', 'var(--saffron-f)'),
    'coral': ('var(--coral)', 'var(--coral-p)', 'var(--coral-f)'),
    'lav': ('var(--lav)', 'var(--lav-p)', 'var(--lav-f)'),
    'kraft': ('var(--kraft)', 'var(--kraft-p)', 'var(--kraft-f)'),
    'sage': ('var(--sage)', 'var(--sage-p)', 'var(--sage-f)'),
    'rose': ('var(--rose)', 'var(--rose-p)', 'var(--rose-f)'),
    'cini': ('var(--cini)', 'var(--cini-p)', 'var(--cini-f)'),
    'nar': ('var(--nar)', 'var(--nar-p)', 'var(--nar-f)'),
}


def hv(h, i=0):
    return HUE[h][i]


def ic(name, size=24, color='currentColor', **kw):
    return icon(name, size, color, **kw)


def av(who='hilo', size=30, cls='', wine=False):
    f = f'{who}_avatar_v3{"_wine" if wine else ""}.webp'
    return f'<img class="av {cls}" src="{AV}{f}" style="width:{size}px;height:{size}px" alt="">'


def avpair(size=30, cls=''):
    return f'<span class="av-pair {cls}">{av("hilo", size)}{av("selo", size)}</span>'


def status(time='20:41', dark=True):
    return (f'<div class="status"><span>{time}</span><div class="island"></div>'
            f'<div class="sig"><i></i><i></i><b></b></div></div>')


TABS = [('today', 'Bugün', 'saffron'), ('explore', 'Keşfet', 'cini'), ('talk', 'Konuş', 'rose'),
        ('history', 'Geçmiş', 'kraft'), ('us', 'Biz', 'nar')]


def tabbar(active='today'):
    out = ['<div class="tabbar"><div class="strip">']
    for key, label, hue in TABS:
        on = key == active
        if on:
            i = icon(key, 26, 'var(--ink)', blob=True, blob_color=hv(hue), blob_opacity=1)
        else:
            i = icon(key, 26, 'currentColor')
        out.append(f'<div class="tab{" on" if on else ""}">{i}<span>{label}</span></div>')
    out.append('</div></div>')
    return ''.join(out)


def topbar(left='bell', dot=False, right='avpair'):
    l = f'<div class="iconbtn">{ic(left, 22, "var(--ivory)")}{"<i class=dot></i>" if dot else ""}</div>'
    if right == 'avpair':
        r = f'<div class="av-pair">{av("hilo", 40)}{av("selo", 40)}</div>'
    elif right == 'settings':
        r = f'<div class="iconbtn">{ic("settings", 22, "var(--ivory)")}</div>'
    elif right == 'search':
        r = f'<div class="iconbtn">{ic("search", 22, "var(--ivory)")}</div>'
    else:
        r = right
    return f'<div class="topbar">{l}{r}</div>'


def phone(inner, tab=None, sun=False, label=None, scroll_pad=None):
    cls = 'phone sun' if sun else 'phone'
    body = f'<div class="scroll"{f" style=padding-bottom:{scroll_pad}px" if scroll_pad else ""}>{inner}</div>'
    return f'<div class="{cls}">{status()}{body}{tabbar(tab) if tab else ""}<div class="home-ind"></div></div>'


def frame(title, notes, inner_phone):
    return f'<div class="fr">{inner_phone}<div class="cap-t">{title}</div><div class="cap-n">{notes}</div></div>'


def tile(name, hue, size=44, obj_name=None, ico=True, rad=15):
    ink, pap, felt = HUE[hue]
    inner = icon(name, int(size * .55), ink) if ico else obj(obj_name, hue, int(size * .78))
    return f'<div class="tile" style="width:{size}px;height:{size}px;--hue:{ink};--hue-f:{felt};border-radius:{rad}px">{inner}</div>'


def row(title, meta, hue, ic_name=None, obj_name=None, trail='chev_r', done=False, sub=None):
    ink, pap, felt = HUE[hue]
    left = tile(ic_name, hue, 46) if ic_name else tile(None, hue, 46, obj_name=obj_name, ico=False)
    tr = icon('check', 22, ink) if done else icon(trail, 20, 'var(--ivory-3)')
    s = f'<div class="small muted" style="margin-top:2px">{sub}</div>' if sub else ''
    return (f'<div class="row" style="padding:12px 0;border-bottom:1.6px dashed rgba(255,239,228,.12)">{left}'
            f'<div style="flex:1;min-width:0"><div style="font:600 15px/20px var(--font-sans)">{title}</div>'
            f'<div class="cap" style="color:var(--ivory-3);margin-top:2px">{meta}</div>{s}</div>{tr}</div>')


def peek(side='both', size=98, tilt=5, top=-62, left=40, alt=False):
    """Hilo and Selo's heads over the top edge of a paper (they are looking at it)."""
    sh = 'filter:drop-shadow(0 4px 3px rgba(10,0,5,.35))'
    hb, sb = ('hilo_bust_b_v3.webp', 'selo_bust_b_v3.webp') if alt else ('hilo_bust_v3.webp', 'selo_bust_v3.webp')
    h = (f'<img src="{AV}{hb}" style="position:absolute;left:{left}px;top:{top}px;width:{size}px;'
         f'transform:rotate(-{tilt}deg);transform-origin:50% 100%;{sh}" alt="">')
    s = (f'<img src="{AV}{sb}" style="position:absolute;left:{left + size - 20}px;top:{top - 8}px;width:{int(size * 1.1)}px;'
         f'transform:rotate({tilt}deg);transform-origin:50% 100%;{sh}" alt="">')
    if side == 'hilo':
        return h
    if side == 'selo':
        return s.replace(f'left:{left + size - 20}px', f'left:{left}px')
    return h + s


def scene(name, h=150, cls='', style=''):
    """A keyed pair scene (transparent cut-out). Falls back to the standing pair until the scene is generated."""
    f = f'scene_{name}.webp'
    ok = os.path.exists(os.path.join(os.path.dirname(__file__), '..', 'avatars', f))
    src = AV + (f if ok else 'scene_pinky.webp')
    return f'<img class="scene {cls}" src="{src}" style="height:{h}px;{style}" alt="">'


def medal(key, size=84, fallback=None, hue='saffron'):
    """Round pair medallion for a topic; falls back to a paper-cut object until the sheet is generated."""
    f = f'medal_{key}_v3.webp'
    if os.path.exists(os.path.join(os.path.dirname(__file__), '..', 'avatars', f)):
        return f'<img class="medal" src="{AV}{f}" style="width:{size}px;height:{size}px" alt="">'
    return obj(fallback, hue, int(size * .8)) if fallback else ''


def hue_rule(h):
    return f'<span class="rule-hue" style="--hue:{hv(h)}"></span>'


SVGDEFS = (f'<svg width="0" height="0" style="position:absolute"><defs><filter id="wobble" x="-5%" y="-5%" width="110%" height="110%">'
           f'<feTurbulence type="fractalNoise" baseFrequency="0.07" numOctaves="2" seed="7" result="n"/>'
           f'<feDisplacementMap in="SourceGraphic" in2="n" scale="0.9"/></filter></defs></svg>')
