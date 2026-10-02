"""Building blocks for ATCHA's original two-circle illustrations.

Every scene in assets/art/scenes/ is written by scenes.py using these
helpers. The output is plain SVG that flutter_svg renders: gradients,
clip paths and group opacity only (no filters, masks or patterns), so
glows are soft radial gradients and shadows are blurred-looking ellipses.
"""

import math

# Wine palette (docs/design-direction.md). Keep in sync with
# lib/design/art/art_palette.dart.
WINE950 = "#170609"
WINE900 = "#22090F"
WINE850 = "#2B0D15"
WINE800 = "#361220"
WINE700 = "#4A1A2B"
WINE600 = "#64253A"
WINE500 = "#84324C"
ROSE300 = "#E7A9B0"
ROSE200 = "#F2C9CB"
BLUSH100 = "#F8E3E0"
IVORY50 = "#FBF5EE"
IVORY100 = "#F4EADF"
IVORY200 = "#E9DACA"
CHAMPAGNE = "#E9C38F"
SAGE = "#9DBF9E"
TERRACOTTA = "#E08A6D"
INK = "#2A0E17"
INK2 = "#6B4A50"


def f(v):
    """Compact number formatting."""
    s = f"{v:.2f}".rstrip("0").rstrip(".")
    return "0" if s == "-0" else s


class Scene:
    """Collects <defs> and body elements; ids are prefixed per scene so
    several SVGs can be inlined on one page without clashing."""

    def __init__(self, name, w, h):
        self.name = name
        self.w = w
        self.h = h
        self.defs = []
        self.body = []
        self._ids = set()
        self.prefix = "".join(p[0] for p in name.split("_"))[:4]

    def id(self, base):
        key = f"{self.prefix}-{base}"
        n = 2
        while key in self._ids:
            key = f"{self.prefix}-{base}{n}"
            n += 1
        self._ids.add(key)
        return key

    def add(self, el):
        self.body.append(el)

    def svg(self):
        defs = f"<defs>{''.join(self.defs)}</defs>" if self.defs else ""
        return (
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" '
            f'height="{self.h}" viewBox="0 0 {self.w} {self.h}" fill="none">'
            f"{defs}{''.join(self.body)}</svg>\n"
        )

    # ── gradients ──────────────────────────────────────────────────────────
    def radial(self, stops, cx, cy, r, fx=None, fy=None, transform=None):
        gid = self.id("rg")
        focal = ""
        if fx is not None:
            focal = f' fx="{f(fx)}" fy="{f(fy)}"'
        tr = f' gradientTransform="{transform}"' if transform else ""
        st = "".join(
            f'<stop offset="{f(o)}" stop-color="{c}" stop-opacity="{f(a)}"/>'
            for o, c, a in stops
        )
        self.defs.append(
            f'<radialGradient id="{gid}" cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}"'
            f'{focal} gradientUnits="userSpaceOnUse"{tr}>{st}</radialGradient>'
        )
        return f"url(#{gid})"

    def linear(self, stops, x1, y1, x2, y2):
        gid = self.id("lg")
        st = "".join(
            f'<stop offset="{f(o)}" stop-color="{c}" stop-opacity="{f(a)}"/>'
            for o, c, a in stops
        )
        self.defs.append(
            f'<linearGradient id="{gid}" x1="{f(x1)}" y1="{f(y1)}" x2="{f(x2)}" '
            f'y2="{f(y2)}" gradientUnits="userSpaceOnUse">{st}</linearGradient>'
        )
        return f"url(#{gid})"

    def clip(self, inner):
        cid = self.id("clip")
        self.defs.append(f'<clipPath id="{cid}">{inner}</clipPath>')
        return f"url(#{cid})"

    # ── atmosphere ─────────────────────────────────────────────────────────
    def glow(self, cx, cy, r, color, opacity, ry=None, rot=0):
        """Soft light pool: a radial gradient that fades to nothing."""
        fill = self.radial(
            [(0, color, opacity), (0.45, color, opacity * 0.45), (1, color, 0)],
            cx, cy, r,
        )
        if ry is None or ry == r:
            self.add(f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{fill}"/>')
        else:
            # Scale the gradient with the ellipse so it stays soft.
            sy = ry / r
            tr = (f"translate({f(cx)} {f(cy)}) rotate({f(rot)}) "
                  f"scale(1 {f(sy)}) translate({f(-cx)} {f(-cy)})")
            fill = self.radial(
                [(0, color, opacity), (0.45, color, opacity * 0.45), (1, color, 0)],
                cx, cy, r, transform=tr,
            )
            self.add(
                f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(r)}" ry="{f(ry)}" '
                f'transform="rotate({f(rot)} {f(cx)} {f(cy)})" fill="{fill}"/>'
            )

    def shadow(self, cx, cy, rx, ry, opacity=0.55):
        """A warm contact shadow under paper or objects."""
        sy = ry / rx
        tr = (f"translate({f(cx)} {f(cy)}) scale(1 {f(sy)}) "
              f"translate({f(-cx)} {f(-cy)})")
        fill = self.radial(
            [(0, WINE950, opacity), (0.55, WINE950, opacity * 0.4), (1, WINE950, 0)],
            cx, cy, rx, transform=tr,
        )
        self.add(
            f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" fill="{fill}"/>'
        )

    def orbit(self, cx, cy, rx, ry=None, rot=0, color=IVORY50, opacity=0.14,
              width=1, dash=None, fade=None):
        """A thin orbit ellipse. `fade` = (angle_deg) fades the stroke along a
        gradient so one side dissolves, like light catching a ring."""
        ry = rx if ry is None else ry
        stroke = color
        op = f' stroke-opacity="{f(opacity)}"'
        if fade is not None:
            a = math.radians(fade)
            x1, y1 = cx - rx * math.cos(a), cy - ry * math.sin(a)
            x2, y2 = cx + rx * math.cos(a), cy + ry * math.sin(a)
            stroke = self.linear(
                [(0, color, 0), (0.5, color, opacity), (1, color, opacity * 0.15)],
                x1, y1, x2, y2,
            )
            op = ""
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(
            f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" '
            f'transform="rotate({f(rot)} {f(cx)} {f(cy)})" stroke="{stroke}"'
            f'{op} stroke-width="{f(width)}"{d} stroke-linecap="round"/>'
        )

    def dot(self, cx, cy, r, color=IVORY50, opacity=1.0, halo=0.0):
        if halo:
            self.glow(cx, cy, r * halo, color, min(1.0, opacity * 0.55))
        self.add(
            f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{color}" '
            f'fill-opacity="{f(opacity)}"/>'
        )

    def sparkle(self, cx, cy, s, color=CHAMPAGNE, opacity=1.0, rot=0, halo=True):
        """Four-point star with softly pinched sides."""
        if halo:
            self.glow(cx, cy, s * 2.4, color, 0.28 * opacity)
        k = s * 0.16
        d = (f"M{f(cx)} {f(cy - s)} C{f(cx + k)} {f(cy - k)} {f(cx + k)} {f(cy - k)} "
             f"{f(cx + s)} {f(cy)} C{f(cx + k)} {f(cy + k)} {f(cx + k)} {f(cy + k)} "
             f"{f(cx)} {f(cy + s)} C{f(cx - k)} {f(cy + k)} {f(cx - k)} {f(cy + k)} "
             f"{f(cx - s)} {f(cy)} C{f(cx - k)} {f(cy - k)} {f(cx - k)} {f(cy - k)} "
             f"{f(cx)} {f(cy - s)}Z")
        tr = f' transform="rotate({f(rot)} {f(cx)} {f(cy)})"' if rot else ""
        self.add(f'<path d="{d}" fill="{color}" fill-opacity="{f(opacity)}"{tr}/>')

    # ── the motif ──────────────────────────────────────────────────────────
    def paper_fill(self, cx, cy, r, tint=IVORY50):
        """Ivory 'paper' sphere: highlight top-left, warm shade bottom-right."""
        return self.radial(
            [(0, "#FFFDF9", 1), (0.55, tint, 1), (1, IVORY200, 1)],
            cx - r * 0.35, cy - r * 0.4, r * 1.55,
        )

    def you(self, cx, cy, r, opacity=1.0):
        """'You': a filled ivory circle."""
        self.add(
            f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" '
            f'fill="{self.paper_fill(cx, cy, r)}" opacity="{f(opacity)}"/>'
        )

    def partner(self, cx, cy, r, width=None, opacity=1.0, fill_opacity=0.10):
        """'Partner': a dusty-rose ring with a faint rose body."""
        width = width or max(1.5, r * 0.07)
        body = self.radial(
            [(0, ROSE300, fill_opacity * 1.6), (1, ROSE300, fill_opacity * 0.4)],
            cx - r * 0.3, cy - r * 0.35, r * 1.4,
        )
        stroke = self.linear(
            [(0, ROSE200, 1), (0.6, ROSE300, 1), (1, "#C98790", 1)],
            cx - r, cy - r, cx + r, cy + r,
        )
        rr = r - width / 2
        self.add(
            f'<g opacity="{f(opacity)}"><circle cx="{f(cx)}" cy="{f(cy)}" r="{f(rr)}" fill="{body}"/>'
            f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(rr)}" stroke="{stroke}" '
            f'stroke-width="{f(width)}"/></g>'
        )

    def lens(self, c1, r1, c2, r2, fill=None, opacity=1.0, glow=0.0,
             glow_color=CHAMPAGNE):
        """The overlap of two circles: ATCHA's 'us' shape."""
        d = lens_path(c1, r1, c2, r2)
        if d is None:
            return
        (x1, y1), (x2, y2) = c1, c2
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        if glow:
            self.glow(mx, my, max(r1, r2) * 1.1, glow_color, glow)
        if fill is None:
            fill = self.linear(
                [(0, CHAMPAGNE, 1), (0.5, ROSE300, 1), (1, WINE500, 1)],
                mx, my - min(r1, r2), mx, my + min(r1, r2),
            )
        self.add(f'<path d="{d}" fill="{fill}" opacity="{f(opacity)}"/>')

    def pair(self, cx, cy, r, gap, lens_glow=0.0, lens_fill=None, ring_w=None):
        """The brand pair: you on the left, partner on the right."""
        c1, c2 = (cx - gap / 2, cy), (cx + gap / 2, cy)
        self.you(*c1, r)
        self.partner(*c2, r, width=ring_w)
        if gap < 2 * r:
            self.lens(c1, r, c2, r, fill=lens_fill, glow=lens_glow)
        return c1, c2

    # ── paper ──────────────────────────────────────────────────────────────
    def card(self, x, y, w, h, rot=0, radius=14, lines=3, accent=None,
             shadow=0.6, line_color=INK, avatar=None, tint=IVORY100):
        """An ivory paper card with abstract text lines.

        accent: None | 'you' | 'partner' draws a small avatar dot top-left.
        """
        cx, cy = x + w / 2, y + h / 2
        g = [f'<g transform="rotate({f(rot)} {f(cx)} {f(cy)})">']
        self_body = self.body
        self.body = g
        if shadow:
            self.shadow(cx + 2, y + h + 4, w * 0.56, h * 0.13, opacity=shadow)
        fill = self.radial(
            [(0, "#FFFCF7", 1), (0.6, tint, 1), (1, IVORY200, 1)],
            x + w * 0.3, y + h * 0.15, max(w, h) * 1.25,
        )
        g.append(
            f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" '
            f'rx="{f(radius)}" fill="{fill}"/>'
        )
        # Hairline highlight on the top edge sells the paper thickness.
        g.append(
            f'<rect x="{f(x + 0.5)}" y="{f(y + 0.5)}" width="{f(w - 1)}" '
            f'height="{f(h - 1)}" rx="{f(radius - 0.5)}" stroke="#FFFFFF" '
            f'stroke-opacity="0.55" stroke-width="1"/>'
        )
        pad = w * 0.13
        ty = y + pad
        if avatar:
            ar = h * 0.075
            ax, ay = x + pad + ar, y + pad + ar
            if avatar == "you":
                g.append(f'<circle cx="{f(ax)}" cy="{f(ay)}" r="{f(ar)}" fill="{WINE500}"/>')
            else:
                g.append(
                    f'<circle cx="{f(ax)}" cy="{f(ay)}" r="{f(ar - 1)}" '
                    f'stroke="{ROSE300}" stroke-width="2"/>'
                )
            ty = ay + ar + h * 0.09
        lh = max(3.0, h * 0.045)
        widths = [0.74, 0.58, 0.66, 0.42, 0.6]
        for i in range(lines):
            lw = (w - 2 * pad) * widths[i % len(widths)]
            op = 0.22 if i == 0 else 0.12
            g.append(
                f'<rect x="{f(x + pad)}" y="{f(ty)}" width="{f(lw)}" height="{f(lh)}" '
                f'rx="{f(lh / 2)}" fill="{line_color}" fill-opacity="{f(op)}"/>'
            )
            ty += lh * 2.6
        if accent:
            g.append(accent)
        g.append("</g>")
        self.body = self_body
        self.add("".join(g))


def lens_path(c1, r1, c2, r2):
    """SVG path for the intersection of two circles, or None if disjoint."""
    (x1, y1), (x2, y2) = c1, c2
    d = math.hypot(x2 - x1, y2 - y1)
    if d >= r1 + r2 or d <= abs(r1 - r2):
        return None
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(max(0.0, r1 * r1 - a * a))
    ux, uy = (x2 - x1) / d, (y2 - y1) / d
    px, py = x1 + a * ux, y1 + a * uy
    p1 = (px + h * uy, py - h * ux)
    p2 = (px - h * uy, py + h * ux)
    # Arc of circle 2 from p1 to p2 bulges toward circle 1, then back along
    # circle 1. Large-arc flags stay 0 while the overlap is under half.
    la2 = 1 if a > d else 0
    la1 = 1 if (d - a) > d else 0
    return (
        f"M{f(p1[0])} {f(p1[1])}"
        f"A{f(r2)} {f(r2)} 0 {la2} 0 {f(p2[0])} {f(p2[1])}"
        f"A{f(r1)} {f(r1)} 0 {la1} 0 {f(p1[0])} {f(p1[1])}Z"
    )
