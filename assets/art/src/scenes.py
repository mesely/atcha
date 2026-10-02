"""Writes ATCHA's original illustrations to assets/art/scenes/.

    python3 assets/art/src/scenes.py            # all scenes
    python3 assets/art/src/scenes.py mark_ivory # one scene

These compositions are original work made for ATCHA (project-owned); see
docs/assets.md. Keep them restrained: one strong accent per scene, soft
light, paper on wine.
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from motif import (  # noqa: E402
    CHAMPAGNE, INK, IVORY50, IVORY100, IVORY200, ROSE200, ROSE300, SAGE,
    TERRACOTTA, WINE500, WINE600, WINE700, WINE800, WINE950, Scene, f,
    lens_path,
)

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scenes")
SCENES = {}


def scene(name, w, h):
    def deco(fn):
        def build():
            s = Scene(name, w, h)
            fn(s)
            return s
        SCENES[name] = build
        return fn
    return deco


# ── brand mark ───────────────────────────────────────────────────────────────

def _mark(s, left, ring, lens, ring_w=5):
    r, gap = 34, 44
    cx, cy = s.w / 2, s.h / 2
    c1, c2 = (cx - gap / 2, cy), (cx + gap / 2, cy)
    s.add(f'<circle cx="{f(c1[0])}" cy="{f(cy)}" r="{f(r)}" fill="{left}"/>')
    s.add(f'<circle cx="{f(c2[0])}" cy="{f(cy)}" r="{f(r - ring_w / 2)}" '
          f'stroke="{ring}" stroke-width="{f(ring_w)}"/>')
    s.add(f'<path d="{lens_path(c1, r, c2, r)}" fill="{lens}"/>')


@scene("mark_ivory", 120, 80)
def mark_ivory(s):
    _mark(s, IVORY50, IVORY50, ROSE300)


@scene("mark_rose", 120, 80)
def mark_rose(s):
    _mark(s, ROSE300, ROSE300, IVORY50)


@scene("mark_wine", 120, 80)
def mark_wine(s):
    """For ivory paper surfaces."""
    _mark(s, "#2A0E17", "#2A0E17", WINE500)


# ── onboarding story ─────────────────────────────────────────────────────────

@scene("onboarding_daily", 360, 320)
def onboarding_daily(s):
    """1. Two of you, one question a day."""
    cx = 180
    s.glow(cx, 170, 175, ROSE300, 0.18)
    s.glow(cx, 150, 100, CHAMPAGNE, 0.10)
    # The day: a sun-path arc with one champagne moment on it.
    arc_r, acy = 138, 196
    stroke = s.linear([(0, IVORY50, 0), (0.25, IVORY50, 0.22), (0.75, IVORY50, 0.22),
                       (1, IVORY50, 0)], cx - arc_r, 0, cx + arc_r, 0)
    s.add(f'<path d="M{f(cx - arc_r)} {acy} A{arc_r} {arc_r} 0 0 1 {f(cx + arc_r)} {acy}" '
          f'stroke="{stroke}" stroke-width="1.2"/>')
    s.add(f'<path d="M{f(cx - arc_r + 22)} {acy} A{arc_r - 22} {arc_r - 22} 0 0 1 '
          f'{f(cx + arc_r - 22)} {acy}" stroke="{IVORY50}" stroke-opacity="0.07" '
          f'stroke-width="1" stroke-dasharray="1 6" stroke-linecap="round"/>')
    a = math.radians(-50)
    s.dot(cx + arc_r * math.cos(a), acy + arc_r * math.sin(a), 6, CHAMPAGNE, 1, halo=6)
    # Today's question on paper.
    s.card(cx - 78, 92, 156, 116, rot=-4, radius=16, lines=3, shadow=0.75)
    # The two of you, overlapping the card's edge like paired avatars.
    py = 214
    s.shadow(cx, py + 32, 62, 8, opacity=0.6)
    s.pair(cx, py, 30, 38)
    s.sparkle(cx - 112, 112, 5, CHAMPAGNE, 0.8)
    s.dot(cx - 128, 236, 2.2, IVORY50, 0.35)
    s.dot(cx + 136, 252, 1.6, IVORY50, 0.3)
    # Optical centring: the composition sits a little low in its frame.
    s.body = ['<g transform="translate(0 14)">'] + s.body + ["</g>"]


@scene("onboarding_sealed", 360, 320)
def onboarding_sealed(s):
    """2. Answer privately: it stays sealed."""
    cx, cy = 180, 170
    s.glow(cx, cy, 170, ROSE300, 0.14)
    s.glow(cx, cy + 20, 110, WINE500, 0.30)
    # Envelope.
    w, h = 196, 132
    x, y = cx - w / 2, cy - h / 2 + 6
    s.shadow(cx + 4, y + h + 10, w * 0.58, 14, opacity=0.7)
    body = s.radial([(0, "#FFFCF7", 1), (0.6, IVORY100, 1), (1, IVORY200, 1)],
                    x + w * 0.3, y, w * 1.1)
    s.add(f'<rect x="{f(x)}" y="{f(y)}" width="{w}" height="{h}" rx="14" fill="{body}"/>')
    # Inner fold lines (lower flaps).
    fold = s.linear([(0, IVORY200, 1), (1, "#DCC7B4", 1)], cx, y + h * 0.4, cx, y + h)
    s.add(f'<path d="M{f(x + 2)} {f(y + h - 4)} L{f(cx)} {f(y + h * 0.48)} '
          f'L{f(x + w - 2)} {f(y + h - 4)}" stroke="{fold}" stroke-width="2" '
          f'stroke-linejoin="round"/>')
    # Top flap, closed, with a soft shade under it.
    s.add(f'<path d="M{f(x + 8)} {f(y + 4)} L{f(cx)} {f(y + h * 0.58)} L{f(x + w - 8)} '
          f'{f(y + 4)}" stroke="{WINE950}" stroke-opacity="0.10" stroke-width="7" '
          f'stroke-linejoin="round"/>')
    flap = s.linear([(0, "#FFFDF9", 1), (1, IVORY100, 1)], cx, y, cx, y + h * 0.55)
    s.add(f'<path d="M{f(x + 4)} {f(y + 2)} Q{f(x)} {f(y)} {f(x + 14)} {f(y)} '
          f'L{f(x + w - 14)} {f(y)} Q{f(x + w)} {f(y)} {f(x + w - 4)} {f(y + 2)} '
          f'L{f(cx + 8)} {f(y + h * 0.53)} Q{f(cx)} {f(y + h * 0.58)} {f(cx - 8)} '
          f'{f(y + h * 0.53)} Z" fill="{flap}"/>')
    # Wax seal: the pair, pressed into wine wax.
    sy = y + h * 0.56
    s.glow(cx, sy, 46, WINE500, 0.35)
    s.shadow(cx + 1, sy + 20, 30, 6, opacity=0.5)
    wax = s.radial([(0, "#A4465F", 1), (0.6, WINE500, 1), (1, WINE600, 1)],
                   cx - 8, sy - 10, 38)
    s.add(f'<path d="M{f(cx - 27)} {f(sy - 6)} C{f(cx - 30)} {f(sy - 22)} {f(cx - 10)} '
          f'{f(sy - 30)} {f(cx + 2)} {f(sy - 27)} C{f(cx + 18)} {f(sy - 30)} {f(cx + 31)} '
          f'{f(sy - 16)} {f(cx + 28)} {f(sy - 1)} C{f(cx + 32)} {f(sy + 14)} {f(cx + 16)} '
          f'{f(sy + 29)} {f(cx)} {f(sy + 26)} C{f(cx - 16)} {f(sy + 30)} {f(cx - 31)} '
          f'{f(sy + 14)} {f(cx - 27)} {f(sy - 6)} Z" fill="{wax}"/>')
    c1, c2 = (cx - 7, sy), (cx + 7, sy)
    s.add(f'<circle cx="{f(c1[0])}" cy="{f(sy)}" r="13" stroke="{ROSE200}" '
          f'stroke-opacity="0.55" stroke-width="1.6"/>')
    s.add(f'<circle cx="{f(c2[0])}" cy="{f(sy)}" r="13" stroke="{ROSE200}" '
          f'stroke-opacity="0.55" stroke-width="1.6"/>')
    s.add(f'<path d="{lens_path(c1, 13, c2, 13)}" fill="{ROSE200}" fill-opacity="0.45"/>')
    s.add(f'<path d="M{f(cx - 18)} {f(sy - 16)} Q{f(cx - 6)} {f(sy - 24)} {f(cx + 8)} '
          f'{f(sy - 21)}" stroke="#FFFFFF" stroke-opacity="0.25" stroke-width="2" '
          f'stroke-linecap="round"/>')
    # Each of you on your own side of the orbit; the answer waits between.
    s.orbit(cx, cy + 6, 158, 116, rot=-14, opacity=0.16, fade=210)
    t = math.radians(-14)
    for deg, who in [(-58, "partner"), (148, "you")]:
        a = math.radians(deg)
        x, y = 158 * math.cos(a), 116 * math.sin(a)
        px = cx + x * math.cos(t) - y * math.sin(t)
        py = cy + 6 + x * math.sin(t) + y * math.cos(t)
        s.glow(px, py, 30, ROSE300, 0.18 if who == "partner" else 0.12)
        if who == "partner":
            s.partner(px, py, 11, width=2, fill_opacity=0.16)
        else:
            s.you(px, py, 9)
    s.sparkle(cx - 112, cy - 104, 5, IVORY50, 0.5, halo=False)
    s.dot(cx + 150, cy + 84, 2, IVORY50, 0.3)


@scene("onboarding_reveal", 360, 320)
def onboarding_reveal(s):
    """3. Reveal together."""
    cx, cy = 180, 160
    s.glow(cx, cy + 10, 175, CHAMPAGNE, 0.14)
    s.glow(cx, cy + 40, 90, CHAMPAGNE, 0.30)
    # Two answers, leaning in until they touch.
    s.card(cx - 120, cy - 82, 116, 150, rot=-10, radius=15, lines=4, avatar="you")
    s.card(cx + 4, cy - 82, 116, 150, rot=10, radius=15, lines=4, avatar="partner")
    # Where they meet: the lens, lit, rings of light easing outward.
    py = cy + 84
    s.orbit(cx, py, 74, 30, opacity=0.18, color=CHAMPAGNE, fade=180)
    s.orbit(cx, py, 108, 44, opacity=0.10, color=CHAMPAGNE, fade=0)
    s.shadow(cx, py + 34, 58, 8, opacity=0.6)
    s.glow(cx, py, 64, CHAMPAGNE, 0.50)
    c1, c2 = (cx - 15, py), (cx + 15, py)
    s.you(*c1, 28)
    s.partner(*c2, 28, width=2.6, fill_opacity=0.22)
    s.lens(c1, 28, c2, 28)
    s.sparkle(cx + 108, cy - 98, 8, CHAMPAGNE)
    s.sparkle(cx - 118, py + 18, 5, CHAMPAGNE, 0.8)
    s.sparkle(cx - 4, cy - 112, 4, IVORY50, 0.7, halo=False)


@scene("onboarding_story", 360, 320)
def onboarding_story(s):
    """4. Your story grows: rings that widen like a tree's, memories on them."""
    cx, cy = 180, 168
    tilt = -12
    s.glow(cx, cy, 175, ROSE300, 0.16)
    s.glow(cx, cy, 70, CHAMPAGNE, 0.26)
    rings = [(44, 0.26), (76, 0.2), (110, 0.15), (146, 0.1)]
    for r, op in rings:
        s.orbit(cx, cy, r * 1.12, r * 0.84, rot=tilt, opacity=op, fade=150)

    def on_ring(r, deg):
        a = math.radians(deg)
        x, y = r * 1.12 * math.cos(a), r * 0.84 * math.sin(a)
        t = math.radians(tilt)
        return (cx + x * math.cos(t) - y * math.sin(t),
                cy + x * math.sin(t) + y * math.cos(t))

    # Progress: a champagne stretch of the second ring, ending in today.
    pts = [on_ring(76, d) for d in range(150, 331, 6)]
    d = "M" + " L".join(f"{f(x)} {f(y)}" for x, y in pts)
    stroke = s.linear([(0, CHAMPAGNE, 0), (1, CHAMPAGNE, 0.9)], *pts[0], *pts[-1])
    s.add(f'<path d="{d}" stroke="{stroke}" stroke-width="2" stroke-linecap="round"/>')
    s.dot(*pts[-1], 4, CHAMPAGNE, 1, halo=4)
    for r, deg, col, rad in [(110, -40, IVORY50, 3), (110, 160, ROSE300, 3.4),
                             (146, 22, ROSE300, 2.6), (146, 214, IVORY50, 2.2),
                             (44, 70, IVORY50, 2.2)]:
        x, y = on_ring(r, deg)
        s.dot(x, y, rad, col, 0.95, halo=3.2)
    for r, deg, rot, sc in [(110, 248, -9, 1.0), (146, 118, 8, 1.15)]:
        x, y = on_ring(r, deg)
        w, h = 30 * sc, 36 * sc
        s.shadow(x + 1, y + h / 2 + 3, w * 0.6, 3.5, opacity=0.55)
        fill = s.radial([(0, "#FFFCF7", 1), (1, IVORY200, 1)], x - 6, y - 10, w * 1.2)
        photo = s.linear([(0, ROSE300, 1), (1, WINE500, 1)], x, y - h / 2, x, y + h / 4)
        pw = w - 6
        s.add(f'<g transform="rotate({rot} {f(x)} {f(y)})">'
              f'<rect x="{f(x - w / 2)}" y="{f(y - h / 2)}" width="{f(w)}" height="{f(h)}" rx="2.5" fill="{fill}"/>'
              f'<rect x="{f(x - pw / 2)}" y="{f(y - h / 2 + 3)}" width="{f(pw)}" height="{f(pw)}" rx="1.5" fill="{photo}"/>'
              f'<circle cx="{f(x + pw * 0.18)}" cy="{f(y - h / 2 + 3 + pw * 0.32)}" r="{f(pw * 0.14)}" '
              f'fill="{CHAMPAGNE}" fill-opacity="0.85"/></g>')
    s.shadow(cx, cy + 42, 50, 8, opacity=0.5)
    s.pair(cx, cy, 34, 40)
    s.sparkle(cx + 122, cy - 108, 6, CHAMPAGNE, 0.9)


# ── pairing, celebration, premium ───────────────────────────────────────────

@scene("connect", 360, 300)
def connect(s):
    """Pairing: two worlds, one bridge, a code on paper."""
    cy = 128
    l, r = (96, cy), (264, cy)
    s.glow(180, cy, 170, ROSE300, 0.12)
    s.glow(l[0], cy, 80, IVORY50, 0.10)
    s.glow(r[0], cy, 80, ROSE300, 0.16)
    for c in (l, r):
        s.orbit(c[0], cy, 58, 58, opacity=0.12, fade=90 if c is l else 270)
    # The bridge: a dotted arc with a moment of light crossing it.
    s.add(f'<path d="M{l[0] + 44} {cy - 22} Q180 {cy - 92} {r[0] - 44} {cy - 22}" '
          f'stroke="{IVORY50}" stroke-opacity="0.4" stroke-width="2.4" '
          f'stroke-dasharray="0.1 8" stroke-linecap="round"/>')
    s.dot(180, cy - 57, 5, CHAMPAGNE, 1, halo=6)
    s.shadow(l[0], cy + 46, 34, 6, opacity=0.5)
    s.shadow(r[0], cy + 46, 34, 6, opacity=0.5)
    s.you(*l, 36)
    s.partner(*r, 36, width=2.8, fill_opacity=0.14)
    # The invite code: six slots on a paper ticket.
    w, h = 176, 52
    x, y = 180 - w / 2, 214
    s.card(x, y, w, h, rot=0, radius=12, lines=0, shadow=0.7)
    for i in range(6):
        sx = x + 16 + i * 25.5
        filled = i < 3
        if filled:
            s.add(f'<rect x="{f(sx)}" y="{y + 14}" width="18" height="24" rx="5" '
                  f'fill="{WINE500}" fill-opacity="0.14"/>')
            s.add(f'<circle cx="{f(sx + 9)}" cy="{y + 26}" r="3.2" fill="{INK}" fill-opacity="0.7"/>')
        else:
            s.add(f'<rect x="{f(sx + 0.5)}" y="{y + 14.5}" width="17" height="23" rx="4.5" '
                  f'stroke="{INK}" stroke-opacity="0.16"/>')
    s.add(f'<rect x="{f(x + 16 + 3 * 25.5 + 8)}" y="{y + 19}" width="2" height="14" rx="1" '
          f'fill="{WINE500}"/>')
    s.sparkle(316, 48, 5, CHAMPAGNE, 0.8)
    s.dot(36, 200, 2, IVORY50, 0.3)


@scene("connected", 360, 300)
def connected(s):
    """Connected: the two circles meet; light, not confetti."""
    cx, cy = 180, 150
    s.glow(cx, cy, 175, CHAMPAGNE, 0.16)
    s.glow(cx, cy, 90, ROSE300, 0.22)
    s.orbit(cx, cy, 128, 128, opacity=0.10, fade=135)
    s.orbit(cx, cy, 100, 100, opacity=0.14, fade=315, color=CHAMPAGNE)
    # A quiet ring of motif confetti: dots, tiny lenses, sparkles.
    pieces = [
        (0, 112, "dot", CHAMPAGNE, 3.2), (32, 128, "lens", ROSE300, 7),
        (64, 104, "sparkle", CHAMPAGNE, 6), (100, 134, "dot", IVORY50, 2.2),
        (140, 110, "lens", CHAMPAGNE, 6), (176, 126, "dot", ROSE300, 3),
        (208, 104, "sparkle", IVORY50, 4.5), (244, 132, "dot", CHAMPAGNE, 2.4),
        (280, 112, "lens", ROSE300, 6), (316, 124, "sparkle", CHAMPAGNE, 5),
    ]
    for deg, dist, kind, col, size in pieces:
        a = math.radians(deg - 90)
        x, y = cx + dist * math.cos(a), cy + dist * 0.92 * math.sin(a)
        if kind == "dot":
            s.dot(x, y, size, col, 0.95, halo=3)
        elif kind == "sparkle":
            s.sparkle(x, y, size, col, 0.95, rot=deg % 45)
        else:
            c1 = (x - size * 0.45, y)
            c2 = (x + size * 0.45, y)
            d = lens_path(c1, size * 0.8, c2, size * 0.8)
            s.add(f'<path d="{d}" fill="{col}" fill-opacity="0.9" '
                  f'transform="rotate({deg} {f(x)} {f(y)})"/>')
    s.shadow(cx, cy + 66, 80, 10, opacity=0.6)
    s.glow(cx, cy, 70, CHAMPAGNE, 0.5)
    c1, c2 = (cx - 26, cy), (cx + 26, cy)
    s.you(*c1, 54)
    s.partner(*c2, 54, width=3.4, fill_opacity=0.2)
    lit = s.linear([(0, "#FBE7C6", 1), (0.55, CHAMPAGNE, 1), (1, ROSE300, 1)],
                   cx, cy - 48, cx, cy + 48)
    s.lens(c1, 54, c2, 54, fill=lit)


@scene("paywall_hero", 360, 280)
def paywall_hero(s):
    """Premium: the pair in champagne line and light."""
    cx, cy = 180, 140
    s.glow(cx, cy, 175, CHAMPAGNE, 0.16)
    s.glow(cx, cy, 80, CHAMPAGNE, 0.22)
    for i, (rx, ry, op) in enumerate([(150, 62, 0.22), (124, 50, 0.16), (168, 96, 0.08)]):
        s.orbit(cx, cy, rx, ry, rot=-14 + i * 10, color=CHAMPAGNE, opacity=op,
                fade=200 - i * 60)
    gold = s.linear([(0, "#FBE7C6", 1), (0.5, CHAMPAGNE, 1), (1, "#B98D57", 1)],
                    cx - 70, cy - 60, cx + 40, cy + 60)
    ring = s.linear([(0, "#FBE7C6", 1), (0.6, CHAMPAGNE, 1), (1, "#A97E4B", 1)],
                    cx, cy - 56, cx + 60, cy + 56)
    c1, c2 = (cx - 22, cy), (cx + 22, cy)
    s.shadow(cx, cy + 64, 76, 9, opacity=0.65)
    s.add(f'<circle cx="{f(c1[0])}" cy="{cy}" r="52" fill="{gold}"/>')
    shine = s.radial([(0, "#FFFFFF", 0.55), (1, "#FFFFFF", 0)], c1[0] - 20, cy - 24, 34)
    s.add(f'<circle cx="{f(c1[0])}" cy="{cy}" r="52" fill="{shine}"/>')
    s.add(f'<circle cx="{f(c2[0])}" cy="{cy}" r="50.5" stroke="{ring}" stroke-width="3"/>')
    lensfill = s.linear([(0, "#FFF8EC", 1), (1, "#F3D9AE", 1)], cx, cy - 46, cx, cy + 46)
    s.add(f'<path d="{lens_path(c1, 52, c2, 52)}" fill="{lensfill}"/>')
    # Orbiting moments.
    t = math.radians(-14)
    for deg, col, r in [(-30, CHAMPAGNE, 4.5), (160, IVORY50, 3), (95, ROSE300, 3)]:
        a = math.radians(deg)
        x, y = 150 * math.cos(a), 62 * math.sin(a)
        s.dot(cx + x * math.cos(t) - y * math.sin(t), cy + x * math.sin(t) + y * math.cos(t),
              r, col, 1, halo=4)
    s.sparkle(cx + 92, cy - 82, 9, CHAMPAGNE)
    s.sparkle(cx - 116, cy - 54, 5, CHAMPAGNE, 0.8)
    s.sparkle(cx - 70, cy + 86, 4, IVORY50, 0.7, halo=False)


# ── reveal motif layers (stack in this order; same canvas) ───────────────────
# Final, met positions. Animate by translating `you` from the left and
# `partner` from the right, then fade in `lens` and `glow`.

REVEAL = dict(w=320, h=200, r=56, gap=56)


def _reveal_centres():
    cx, cy = REVEAL["w"] / 2, REVEAL["h"] / 2
    return (cx - REVEAL["gap"] / 2, cy), (cx + REVEAL["gap"] / 2, cy)


@scene("reveal_glow", 320, 200)
def reveal_glow(s):
    s.glow(160, 100, 150, CHAMPAGNE, 0.30, ry=96)
    s.glow(160, 100, 70, CHAMPAGNE, 0.40)


@scene("reveal_you", 320, 200)
def reveal_you(s):
    c1, _ = _reveal_centres()
    s.you(*c1, REVEAL["r"])


@scene("reveal_partner", 320, 200)
def reveal_partner(s):
    _, c2 = _reveal_centres()
    s.partner(*c2, REVEAL["r"], width=3.4, fill_opacity=0.18)


@scene("reveal_lens", 320, 200)
def reveal_lens(s):
    c1, c2 = _reveal_centres()
    s.lens(c1, REVEAL["r"], c2, REVEAL["r"])


# ── empty states (240 x 180) ────────────────────────────────────────────────
# One small vignette each: paper or motif, a soft rose pool, nothing loud.

def _empty_base(s, cx=120, cy=92, color=ROSE300):
    s.glow(cx, cy, 112, color, 0.14)
    s.orbit(cx, cy + 4, 104, 62, rot=-10, opacity=0.10, fade=200)


def _polaroid(s, x, y, w, rot, empty=True):
    h = w * 1.18
    cx, cy = x + w / 2, y + h / 2
    g = [f'<g transform="rotate({rot} {f(cx)} {f(cy)})">']
    fill = s.radial([(0, "#FFFCF7", 1), (0.7, IVORY100, 1), (1, IVORY200, 1)],
                    x + w * 0.3, y, w * 1.3)
    g.append(f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" rx="4" fill="{fill}"/>')
    pw = w - 12
    photo = s.linear([(0, WINE700, 1), (1, WINE800, 1)], cx, y + 6, cx, y + 6 + pw)
    g.append(f'<rect x="{f(x + 6)}" y="{f(y + 6)}" width="{f(pw)}" height="{f(pw)}" rx="2" fill="{photo}"/>')
    if empty:
        pc = (cx, y + 6 + pw / 2)
        rr = pw * 0.2
        a, b = (pc[0] - rr * 0.55, pc[1]), (pc[0] + rr * 0.55, pc[1])
        g.append(f'<circle cx="{f(a[0])}" cy="{f(a[1])}" r="{f(rr)}" stroke="{IVORY50}" '
                 f'stroke-opacity="0.32" stroke-width="1.4" stroke-dasharray="3 3"/>')
        g.append(f'<circle cx="{f(b[0])}" cy="{f(b[1])}" r="{f(rr)}" stroke="{ROSE300}" '
                 f'stroke-opacity="0.5" stroke-width="1.4" stroke-dasharray="3 3"/>')
    g.append("</g>")
    s.add("".join(g))


@scene("empty_memories", 240, 180)
def empty_memories(s):
    _empty_base(s)
    s.shadow(120, 152, 70, 9, opacity=0.6)
    _polaroid(s, 62, 40, 72, -10, empty=False)
    _polaroid(s, 108, 34, 76, 7)
    s.sparkle(196, 34, 5, CHAMPAGNE, 0.85)


@scene("empty_dates", 240, 180)
def empty_dates(s):
    _empty_base(s)
    x, y, w, h = 68, 34, 104, 112
    s.shadow(120, y + h + 6, 62, 8, opacity=0.6)
    fill = s.radial([(0, "#FFFCF7", 1), (0.7, IVORY100, 1), (1, IVORY200, 1)],
                    x + 30, y, 150)
    s.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{fill}"/>')
    band = s.linear([(0, "#9A3E5A", 1), (1, WINE500, 1)], x, y, x, y + 26)
    s.add(f'<path d="M{x} {y + 12} A12 12 0 0 1 {x + 12} {y} L{x + w - 12} {y} '
          f'A12 12 0 0 1 {x + w} {y + 12} L{x + w} {y + 24} L{x} {y + 24} Z" fill="{band}"/>')
    for rx in (x + 26, x + w - 26):
        s.add(f'<rect x="{rx - 3}" y="{y - 7}" width="6" height="16" rx="3" fill="{IVORY200}"/>')
        s.add(f'<rect x="{rx - 3}" y="{y - 7}" width="6" height="8" rx="3" fill="#FFFFFF" '
              f'fill-opacity="0.6"/>')
    for row in range(4):
        for col in range(5):
            dx, dy = x + 18 + col * 17, y + 40 + row * 18
            if (row, col) == (2, 3):
                continue
            s.add(f'<circle cx="{dx}" cy="{dy}" r="2.2" fill="{INK}" fill-opacity="0.16"/>')
    # One day for the two of you.
    dx, dy = x + 18 + 3 * 17, y + 40 + 2 * 18
    s.add(f'<circle cx="{dx - 5}" cy="{dy}" r="10" fill="{WINE500}" fill-opacity="0.9"/>')
    s.add(f'<circle cx="{dx + 5}" cy="{dy}" r="9.2" stroke="{ROSE300}" stroke-width="1.8"/>')
    s.sparkle(184, 40, 5, CHAMPAGNE, 0.85)


@scene("empty_saved_ideas", 240, 180)
def empty_saved_ideas(s):
    _empty_base(s)
    x, y, w, h = 70, 30, 100, 122
    s.card(x, y, w, h, rot=-5, radius=14, lines=3, shadow=0.65)
    # An outlined (unsaved) bookmark hanging from the top edge.
    bx, by = 140, 30
    s.add(f'<g transform="rotate(-5 120 91)"><path d="M{bx} {by} L{bx + 18} {by} '
          f'L{bx + 18} {by + 32} L{bx + 9} {by + 25} L{bx} {by + 32} Z" '
          f'fill="{ROSE300}" fill-opacity="0.18" stroke="{ROSE300}" stroke-width="1.8" '
          f'stroke-linejoin="round"/></g>')
    # The idea itself: a small lens glowing on the paper.
    c1, c2 = (110, 118), (126, 118)
    s.add(f'<g transform="rotate(-5 120 91)"><circle cx="{c1[0]}" cy="{c1[1]}" r="13" '
          f'stroke="{INK}" stroke-opacity="0.18" stroke-width="1.4"/>'
          f'<circle cx="{c2[0]}" cy="{c2[1]}" r="13" stroke="{ROSE300}" stroke-width="1.6"/>'
          f'<path d="{lens_path(c1, 13, c2, 13)}" fill="{ROSE300}" fill-opacity="0.55"/></g>')
    s.sparkle(48, 46, 4, CHAMPAGNE, 0.7)


@scene("empty_saved_answers", 240, 180)
def empty_saved_answers(s):
    _empty_base(s)
    x, y, w, h = 56, 40, 128, 100
    accent = []
    # Quote marks drawn as the motif: a filled you-dot and a rose partner-dot,
    # each with a tail.
    for qx, col in [(x + 24, WINE500), (x + 44, ROSE300)]:
        qy = y + 28
        accent.append(f'<circle cx="{qx}" cy="{qy}" r="7" fill="{col}"/>')
        accent.append(f'<path d="M{qx - 6.5} {qy + 2} Q{qx - 6} {qy + 14} {qx + 4} {qy + 18}" '
                      f'stroke="{col}" stroke-width="3.2" stroke-linecap="round"/>')
    for i, wf in enumerate([0.62, 0.44]):
        op = 0.16 if i == 0 else 0.1
        accent.append(f'<rect x="{x + 22}" y="{y + 60 + i * 12}" width="{f(w * wf)}" '
                      f'height="5" rx="2.5" fill="{INK}" fill-opacity="{op}"/>')
    s.card(x, y, w, h, rot=4, radius=14, lines=0, shadow=0.65, accent="".join(accent))
    s.sparkle(196, 46, 5, CHAMPAGNE, 0.85)


@scene("empty_history", 240, 180)
def empty_history(s):
    _empty_base(s)
    # A path that has only just begun.
    d = "M62 120 C96 120 100 76 132 76 S174 100 198 60"
    s.add(f'<path d="{d}" stroke="{IVORY50}" stroke-opacity="0.26" stroke-width="1.8" '
          f'stroke-dasharray="0.1 7" stroke-linecap="round"/>')
    start = s.linear([(0, ROSE300, 0.95), (1, ROSE300, 0)], 62, 120, 104, 98)
    s.add(f'<path d="M62 120 C82 120 92 108 102 92" stroke="{start}" stroke-width="2.2" '
          f'stroke-linecap="round"/>')
    for (x, y), op in [((132, 76), 0.34), ((166, 90), 0.24)]:
        s.add(f'<circle cx="{x}" cy="{y}" r="8" stroke="{IVORY50}" stroke-opacity="{op}" '
              f'stroke-width="1.4" stroke-dasharray="2 3"/>')
    s.sparkle(198, 60, 6, CHAMPAGNE, 0.55)
    s.shadow(62, 144, 32, 6, opacity=0.55)
    c1, c2 = (53, 120), (71, 120)
    s.you(*c1, 19)
    s.partner(*c2, 19, width=2, fill_opacity=0.2)
    s.lens(c1, 19, c2, 19)


@scene("empty_games", 240, 180)
def empty_games(s):
    _empty_base(s)
    s.shadow(120, 154, 72, 9, opacity=0.6)
    for rot, dx in [(-14, -24), (0, 0), (14, 24)]:
        x, y, w, h = 120 + dx - 36, 36, 72, 104
        cx, cy = x + w / 2, y + h / 2
        back = s.linear([(0, "#7A2D46", 1), (1, WINE600, 1)], x, y, x + w, y + h)
        c1, c2 = (cx - 8, cy), (cx + 8, cy)
        s.add(f'<g transform="rotate({rot} {cx} {cy + 70})">'
              f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="{IVORY100}"/>'
              f'<rect x="{x + 5}" y="{y + 5}" width="{w - 10}" height="{h - 10}" rx="6" fill="{back}"/>'
              f'<circle cx="{c1[0]}" cy="{cy}" r="14" stroke="{IVORY50}" stroke-opacity="0.5" '
              f'stroke-width="1.4"/>'
              f'<circle cx="{c2[0]}" cy="{cy}" r="14" stroke="{ROSE300}" stroke-opacity="0.8" '
              f'stroke-width="1.4"/>'
              f'<path d="{lens_path(c1, 14, c2, 14)}" fill="{ROSE300}" fill-opacity="0.35"/></g>')
    s.sparkle(194, 40, 5, CHAMPAGNE, 0.85)


@scene("offline", 240, 180)
def offline(s):
    s.glow(120, 92, 110, IVORY50, 0.07)
    l, r = (64, 100), (176, 100)
    # The bridge, interrupted.
    s.add(f'<path d="M86 88 Q100 60 112 58" stroke="{IVORY50}" stroke-opacity="0.35" '
          f'stroke-width="1.8" stroke-linecap="round"/>')
    s.add(f'<path d="M128 58 Q140 60 154 88" stroke="{ROSE300}" stroke-opacity="0.45" '
          f'stroke-width="1.8" stroke-linecap="round"/>')
    for x, y in [(117, 50), (122, 62), (120, 44)]:
        s.dot(x, y, 1.4, IVORY50, 0.35)
    s.shadow(l[0], 128, 24, 5, opacity=0.5)
    s.shadow(r[0], 128, 24, 5, opacity=0.5)
    s.you(*l, 24)
    s.partner(*r, 24, width=2.2, opacity=0.85)


@scene("error", 240, 180)
def error(s):
    s.glow(120, 92, 110, TERRACOTTA, 0.08)
    l, r = (52, 108), (188, 108)
    # A thread between you that got a little tangled.
    d = ("M74 108 C96 108 100 84 118 80 C136 76 146 94 132 104 "
         "C118 114 104 96 116 86 C128 76 142 98 166 108")
    stroke = s.linear([(0, IVORY50, 0.45), (0.5, TERRACOTTA, 0.7), (1, ROSE300, 0.6)],
                      74, 0, 166, 0)
    s.add(f'<path d="{d}" stroke="{stroke}" stroke-width="1.8" stroke-linecap="round" '
          f'stroke-linejoin="round"/>')
    s.shadow(l[0], 132, 22, 5, opacity=0.5)
    s.shadow(r[0], 132, 22, 5, opacity=0.5)
    s.you(*l, 21)
    s.partner(*r, 21, width=2, fill_opacity=0.14)


@scene("no_results", 240, 180)
def no_results(s):
    _empty_base(s)
    cx, cy, rr = 108, 82, 40
    for x, y, op in [(52, 60, 0.25), (178, 50, 0.2), (190, 128, 0.18), (60, 138, 0.15)]:
        s.dot(x, y, 2, IVORY50, op)
    # Handle: a paper stem.
    s.shadow(150, 150, 30, 5, opacity=0.5)
    handle = s.linear([(0, IVORY50, 1), (1, IVORY200, 1)], 136, 112, 160, 140)
    s.add(f'<path d="M{cx + 28} {cy + 28} L{cx + 54} {cy + 54}" stroke="{handle}" '
          f'stroke-width="11" stroke-linecap="round"/>')
    glass = s.radial([(0, ROSE300, 0.20), (1, ROSE300, 0.05)], cx - 12, cy - 14, rr * 1.3)
    s.add(f'<circle cx="{cx}" cy="{cy}" r="{rr}" fill="{glass}"/>')
    s.partner(cx, cy, rr, width=4, fill_opacity=0.0)
    s.add(f'<path d="M{cx - 24} {cy - 14} A28 28 0 0 1 {cx - 8} {cy - 26}" stroke="#FFFFFF" '
          f'stroke-opacity="0.5" stroke-width="2.4" stroke-linecap="round"/>')
    for x, y in [(cx - 12, cy + 6), (cx + 2, cy + 6), (cx + 16, cy + 6)]:
        s.dot(x, y, 2.4, IVORY50, 0.4)


# ── decorative backgrounds ───────────────────────────────────────────────────

@scene("bg_orbits", 400, 400)
def bg_orbits(s):
    """Very quiet orbits for behind a hero. Use at full opacity on wine."""
    cx, cy = 200, 200
    # Every ring fits inside the canvas, so the art can be placed anywhere.
    for i, (rx, ry, op) in enumerate([(62, 50, 0.10), (104, 84, 0.08), (148, 120, 0.065),
                                      (194, 158, 0.05)]):
        s.orbit(cx, cy, rx, ry, rot=-16, opacity=op, fade=140 + i * 25)
    t = math.radians(-16)
    for rx, ry, deg, col, r in [(104, 84, -40, CHAMPAGNE, 2.4), (148, 120, 150, ROSE300, 2.2),
                                (194, 158, 40, IVORY50, 1.6), (194, 158, 230, IVORY50, 1.4)]:
        a = math.radians(deg)
        x, y = rx * math.cos(a), ry * math.sin(a)
        s.dot(cx + x * math.cos(t) - y * math.sin(t), cy + x * math.sin(t) + y * math.cos(t),
              r, col, 0.55, halo=4)


@scene("bg_lens_glow", 400, 400)
def bg_lens_glow(s):
    """Two pools of light overlapping: rose (you) and champagne (partner)."""
    s.glow(150, 200, 148, ROSE300, 0.22)
    s.glow(250, 200, 148, CHAMPAGNE, 0.16)
    c1, c2 = (150, 200), (250, 200)
    # The circles themselves only as hairlines; the lens holds the light.
    s.orbit(*c1, 140, opacity=0.07, fade=200)
    s.orbit(*c2, 140, opacity=0.07, color=ROSE300, fade=-20)
    lens = s.radial([(0, CHAMPAGNE, 0.13), (0.6, ROSE300, 0.05), (1, ROSE300, 0)],
                    200, 200, 130)
    s.add(f'<path d="{lens_path(c1, 140, c2, 140)}" fill="{lens}"/>')
    edge = s.linear([(0, CHAMPAGNE, 0), (0.5, CHAMPAGNE, 0.18), (1, CHAMPAGNE, 0)],
                    200, 70, 200, 330)
    s.add(f'<path d="{lens_path(c1, 140, c2, 140)}" stroke="{edge}" stroke-width="1"/>')


@scene("bg_hero_glow", 400, 500)
def bg_hero_glow(s):
    """Top-weighted warm glow for a hero stage (Today, game intro)."""
    # Fades out fully inside the canvas: no visible edge at any crop.
    s.glow(200, 200, 198, WINE500, 0.6, ry=196)
    s.glow(170, 160, 150, ROSE300, 0.14)
    s.glow(250, 210, 136, CHAMPAGNE, 0.08)


def main(names):
    os.makedirs(OUT, exist_ok=True)
    for name in names or SCENES:
        s = SCENES[name]()
        with open(os.path.join(OUT, f"{name}.svg"), "w") as fh:
            fh.write(s.svg())
        print("wrote", name)


if __name__ == "__main__":
    main(sys.argv[1:])
