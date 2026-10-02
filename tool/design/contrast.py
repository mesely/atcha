"""Prints the contrast table of docs/design-system.md (Markdown).

The same pairs are enforced by test/design/contrast_test.dart.
Usage: python3 tool/design/contrast.py
"""


def lum(h):
    h = h.lstrip('#')
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    f = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def over(fg, a, bg):
    fg, bg = fg.lstrip('#'), bg.lstrip('#')
    return '#' + ''.join(
        f'{round(int(fg[i:i + 2], 16) * a + int(bg[i:i + 2], 16) * (1 - a)):02X}'
        for i in (0, 2, 4))


def cr(a, b):
    la, lb = lum(a), lum(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


wine950, wine900, wine800, wine700 = '#170609', '#22090F', '#361220', '#4A1A2B'
ivory50, ivory100, ivory200 = '#FBF5EE', '#F4EADF', '#E9DACA'
rose, roseDeep, champagne, sage, terra = '#E7A9B0', '#A44A62', '#E9C38F', '#9DBF9E', '#E08A6D'
t2, t3 = '#D9C4BE', '#A88E8C'
onPaper, onPaper2, onPaper3 = '#2A0E17', '#6B4A50', '#7D5C62'
glass = over(wine950, 0.62, wine900)

rows = [
    ('text.primary (ivory50)', ivory50, 'wine900 / wine800 / wine700 / glass',
     [wine900, wine800, wine700, glass], 4.5),
    ('text.secondary', t2, 'wine900 / wine700', [wine900, wine700], 4.5),
    ('text.tertiary', t3, 'wine900 / wine800 / wine700 / glass',
     [wine900, wine800, wine700, glass], 4.5),
    ('rose (accent)', rose, 'wine900 / wine700', [wine900, wine700], 4.5),
    ('champagne', champagne, 'wine900', [wine900], 4.5),
    ('sage', sage, 'wine900', [wine900], 4.5),
    ('terracotta (error)', terra, 'wine900 / wine700', [wine900, wine700], 4.5),
    ('onPaper', onPaper, 'paper / paperShade', [ivory100, ivory200], 4.5),
    ('onPaperSecondary', onPaper2, 'paper', [ivory100], 4.5),
    ('onPaperTertiary', onPaper3, 'paper', [ivory100], 4.5),
    ('roseDeep (accent on paper)', roseDeep, 'paper', [ivory100], 4.5),
    ('primary label wine900', wine900, 'ivory50', [ivory50], 4.5),
    ('primary on paper: ivory50', ivory50, 'wine700', [wine700], 4.5),
    ('premium label wine900', wine900, 'champagne', [champagne], 4.5),
    ('reaction selected: rose', rose, 'rose 14 % on wine900', [over(rose, 0.14, wine900)], 4.5),
    ('partner ring (non-text)', rose, 'wine900', [wine900], 3),
    ('partner ring on paper (non-text)', roseDeep, 'paper', [ivory100], 3),
]
fam = [('predict', '#D9A6C6', '#43222E'), ('whoMore', '#E7A9B0', '#45232B'),
       ('wouldYouRather', '#E9C38F', '#462626'), ('thisOrThat', '#EDA383', '#462224'),
       ('whatWouldYouDo', '#C2A8D8', '#402330'), ('redGreen', '#A9C8A6', '#3D2729'),
       ('guess', '#9FC6C4', '#3B272E'), ('guides', '#E9DACA', '#462A2E')]

print('| Foreground | On | Ratio | Minimum |')
print('|---|---|---|---|')
for name, fg, on, bgs, minimum in rows:
    ratios = ' / '.join(f'{cr(fg, b):.2f}' for b in bgs)
    print(f'| {name} `{fg}` | {on} | {ratios} | {minimum}:1 |')
print()
print('| Family | Ink | Deep | Ink on wine900 | Ink on its tile | Ivory on its tile |')
print('|---|---|---|---|---|---|')
for name, ink, deep in fam:
    print(f'| {name} | `{ink}` | `{deep}` | {cr(ink, wine900):.2f} | {cr(ink, deep):.2f} | {cr(ivory50, deep):.2f} |')
