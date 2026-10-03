#!/usr/bin/env python3
"""Contact sheets and an index for the screenshot harness.

Reads screenshots/<surface>/<state>__<device>.png (+ the .json sidecars the
harness writes) and produces:

* screenshots/_sheets/<surface>.png (and <surface>-2.png, ... when a
  surface has more than one page): the phone shots as labeled grids, four
  columns of ~360 px wide shots, at most 12 per page, so one image shows
  8-12 screens at a readable size. Full-page shots are cut at a fixed
  height (the PNG has the whole page).
* screenshots/_sheets/<surface>-web.png (+ -web-2.png, ...): the browser
  shots (SCREENS_DEVICES=full), one state per row: the 600 px window in
  one column, the 1440 px desktop in the other three.
* screenshots/index.md: every PNG with its state, device, route, note and
  any problem the harness recorded.

    python3 tool/screenshots/contact_sheet.py            # every surface
    python3 tool/screenshots/contact_sheet.py today play # some surfaces
"""

from __future__ import annotations

import json
import sys
from dataclasses import dataclass, field
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SHOTS = Path(os.environ['SCREENS_OUT']) if os.environ.get('SCREENS_OUT') else ROOT / 'screenshots'
SHEETS = SHOTS / '_sheets'

CELL_W = 360          # width of one column
GAP = 20              # space between cells
MARGIN = 28
LABEL_H = 58          # state + device + note lines above each shot
MAX_SHOT_H = 1000     # taller shots (full page) are cut here
MAX_PER_PAGE = 12
MAX_PAGE_H = 2900
COLUMNS = 4
BG = (38, 38, 40)
FG = (240, 240, 240)
MUTED = (165, 165, 170)
PROBLEM = (255, 105, 97)
DEVICE_ORDER = ['iphone15', 'pixel8', 'android_small', 'web_narrow',
                'web_desktop']


def font(size: int, bold: bool = False) -> ImageFont.ImageFont:
    candidates = [
        '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf' if bold
        else '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
        '/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf' if bold
        else '/usr/share/fonts/dejavu/DejaVuSans.ttf',
    ]
    for c in candidates:
        if Path(c).exists():
            return ImageFont.truetype(c, size)
    return ImageFont.load_default(size=size)


@dataclass
class Shot:
    path: Path
    surface: str
    state: str
    device: str
    meta: dict = field(default_factory=dict)

    @property
    def order(self) -> tuple:
        dev = (DEVICE_ORDER.index(self.device)
               if self.device in DEVICE_ORDER else 99)
        return (self.meta.get('order', 999), self.state, dev)

    @property
    def device_label(self) -> str:
        return self.meta.get('deviceLabel', self.device)


def collect(surfaces: list[str] | None) -> dict[str, list[Shot]]:
    out: dict[str, list[Shot]] = {}
    if not SHOTS.exists():
        return out
    for d in sorted(p for p in SHOTS.iterdir() if p.is_dir()):
        if d.name.startswith('_') or (surfaces and d.name not in surfaces):
            continue
        shots = []
        for png in sorted(d.glob('*.png')):
            if '__' not in png.stem:
                continue
            state, device = png.stem.rsplit('__', 1)
            meta_file = png.with_suffix('.json')
            meta = {}
            if meta_file.exists():
                try:
                    meta = json.loads(meta_file.read_text(encoding='utf-8'))
                except json.JSONDecodeError:
                    meta = {}
            shots.append(Shot(png, d.name, state, device, meta))
        if shots:
            out[d.name] = sorted(shots, key=lambda s: s.order)
    return out


def fit(text: str, f: ImageFont.ImageFont, width: int) -> str:
    if f.getlength(text) <= width:
        return text
    while text and f.getlength(text + '…') > width:
        text = text[:-1]
    return text + '…'


@dataclass(frozen=True)
class Kind:
    """A family of sheets: phones, or browsers (a 600 px window in one
    column next to the 1440 px desktop in three: one state per row)."""

    suffix: str
    columns: int
    cell_w: int
    max_shot_h: int

    def span(self, shot: Shot) -> int:
        width = (shot.meta.get('logicalSize') or [393, 852])[0]
        if self.suffix and width > 900:
            return self.columns - 1
        return 1


PHONES = Kind('', COLUMNS, CELL_W, MAX_SHOT_H)
BROWSERS = Kind('-web', COLUMNS, CELL_W, MAX_SHOT_H)


def kind_of(shot: Shot) -> Kind:
    return BROWSERS if shot.device.startswith('web') else PHONES


def render_cell(shot: Shot, kind: Kind, span: int) -> Image.Image:
    width = kind.cell_w * span + GAP * (span - 1)
    img = Image.open(shot.path).convert('RGB')
    scale = min(width / img.width, 1.0)
    w, h = round(img.width * scale), round(img.height * scale)
    if (w, h) != img.size:
        img = img.resize((w, h), Image.LANCZOS)
    cut = h > kind.max_shot_h
    if cut:
        img = img.crop((0, 0, w, kind.max_shot_h))
        h = kind.max_shot_h
    cell = Image.new('RGB', (width, LABEL_H + h), BG)
    draw = ImageDraw.Draw(cell)
    problem = shot.meta.get('problem')
    title_font = font(17, bold=True)
    small = font(13)
    title = shot.state.replace('_', ' ')
    draw.text((0, 2), fit(title, title_font, width - 4), font=title_font,
              fill=PROBLEM if problem else FG)
    detail = shot.device_label
    if shot.meta.get('fullPage'):
        detail += ' · full page' + (' (cut)' if cut else '')
    if problem:
        detail += ' · ' + problem.splitlines()[0]
    elif shot.meta.get('note'):
        detail += ' · ' + shot.meta['note']
    draw.text((0, 25), fit(detail, small, width - 4), font=small,
              fill=PROBLEM if problem else MUTED)
    cell.paste(img, (0, LABEL_H))
    if cut:
        fade = Image.new('RGB', (w, 28), BG)
        cell.paste(fade, (0, LABEL_H + h - 28))
        draw.text((8, LABEL_H + h - 22), '… continues in the PNG',
                  font=small, fill=MUTED)
    if problem:
        draw.rectangle([0, LABEL_H, w - 1, LABEL_H + h - 1],
                       outline=PROBLEM, width=4)
    return cell


def paginate(shots: list[Shot], kind: Kind):
    """Pages of rows of (shot, cell image)."""
    rows: list[list[tuple[Shot, Image.Image]]] = []
    row: list[tuple[Shot, Image.Image]] = []
    used = 0
    for shot in shots:
        span = kind.span(shot)
        if used + span > kind.columns:
            rows.append(row)
            row, used = [], 0
        row.append((shot, render_cell(shot, kind, span)))
        used += span
    if row:
        rows.append(row)

    # Then the rows into pages of at most MAX_PER_PAGE shots / MAX_PAGE_H.
    pages: list[list[list[tuple[Shot, Image.Image]]]] = []
    page: list[list[tuple[Shot, Image.Image]]] = []
    count = 0
    height = MARGIN
    for r in rows:
        h = max(c.height for _, c in r) + GAP
        if page and (count + len(r) > MAX_PER_PAGE or height + h > MAX_PAGE_H):
            pages.append(page)
            page, count, height = [], 0, MARGIN
        page.append(r)
        count += len(r)
        height += h
    if page:
        pages.append(page)
    return pages


def draw_page(title: str, kind: Kind, page_no: int, pages: int,
              rows) -> Image.Image:
    width = MARGIN * 2 + kind.cell_w * kind.columns + GAP * (kind.columns - 1)
    header = 46
    height = MARGIN + header + sum(
        max(c.height for _, c in r) + GAP for r in rows) + MARGIN - GAP
    sheet = Image.new('RGB', (width, height), BG)
    draw = ImageDraw.Draw(sheet)
    heading = title + (f'  ·  {page_no}/{pages}' if pages > 1 else '')
    draw.text((MARGIN, MARGIN - 6), heading, font=font(26, bold=True), fill=FG)
    y = MARGIN + header
    for r in rows:
        x = MARGIN
        for _, cell in r:
            sheet.paste(cell, (x, y))
            x += cell.width + GAP
        y += max(c.height for _, c in r) + GAP
    return sheet


def sheet_names(surface: str) -> list[str]:
    """Existing sheets of [surface], phones first, in page order."""
    out = []
    for kind in (PHONES, BROWSERS):
        base = surface + kind.suffix
        page = 1
        while True:
            name = f'{base}.png' if page == 1 else f'{base}-{page}.png'
            if not (SHEETS / name).exists():
                break
            out.append(name)
            page += 1
    return out


def write_sheets(collected: dict[str, list[Shot]]) -> list[Path]:
    SHEETS.mkdir(parents=True, exist_ok=True)
    written = []
    for surface, shots in collected.items():
        for name in sheet_names(surface):
            (SHEETS / name).unlink()
        for kind in (PHONES, BROWSERS):
            mine = [s for s in shots if kind_of(s) is kind]
            if not mine:
                continue
            pages = paginate(mine, kind)
            base = surface + kind.suffix
            title = surface + (' · web' if kind.suffix else '')
            for i, rows in enumerate(pages, start=1):
                name = f'{base}.png' if i == 1 else f'{base}-{i}.png'
                out = SHEETS / name
                draw_page(title, kind, i, len(pages), rows).save(
                    out, optimize=True)
                written.append(out)
    return written


def write_index() -> Path:
    everything = collect(None)
    lines = [
        '# Screenshots',
        '',
        'Generated by `tool/screenshots/run.sh` (renders) and',
        '`tool/screenshots/contact_sheet.py` (sheets and this index).',
        'Contact sheets: `_sheets/<surface>.png`.',
        '',
    ]
    total = sum(len(v) for v in everything.values())
    problems = [s for v in everything.values() for s in v
                if s.meta.get('problem')]
    lines.append(f'{total} shots in {len(everything)} surfaces; '
                 f'{len(problems)} with problems.')
    lines.append('')
    for surface, shots in everything.items():
        sheets = sheet_names(surface)
        lines.append(f'## {surface}')
        lines.append('')
        if sheets:
            lines.append('Sheets: ' + ', '.join(f'`_sheets/{s}`' for s in sheets))
            lines.append('')
        lines.append('| state | device | file | route | note |')
        lines.append('|---|---|---|---|---|')
        for s in shots:
            note = s.meta.get('note', '')
            if s.meta.get('problem'):
                note = '**PROBLEM:** ' + s.meta['problem'].splitlines()[0] + \
                    (' · ' + note if note else '')
            note = note.replace('|', '\\|')
            lines.append(
                f'| {s.state} | {s.device_label} | '
                f'`{s.path.relative_to(SHOTS)}` | '
                f'`{s.meta.get("route", "")}` | {note} |'
            )
        lines.append('')
    out = SHOTS / 'index.md'
    out.write_text('\n'.join(lines), encoding='utf-8')
    return out


def main(argv: list[str]) -> int:
    surfaces = argv or None
    collected = collect(surfaces)
    if not collected:
        print('No screenshots found. Run tool/screenshots/run.sh first.',
              file=sys.stderr)
        return 1
    written = write_sheets(collected)
    index = write_index()
    for p in written:
        print(p.relative_to(ROOT))
    print(index.relative_to(ROOT))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
