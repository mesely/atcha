#!/usr/bin/env python3
"""Finds the pictures that belong to each question of a booklet (PyMuPDF) and crops them to PNG files.

  python3 tool/dus/figures.py questions_raw.jsonl pdf_dir out_dir

For every question the images that sit in its part of the page (a question runs from its number to the next
number in the same column; pictures above the first number of a column belong to the question before it).
Adds `images` [{page, rect, file}] to the record and sets has_figure by what is really in the PDF, not by the
words of the stem. Crops are written to out_dir (outside the repository) and only used for the owner's study.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import pymupdf

NUM = re.compile(r"^(\d{1,3})[\.﴿﴾]$")


def number_marks(page, width):
    """(column, y, number) of every question label in the margin of a page."""
    half = width / 2
    marks = []
    for x0, y0, x1, y1, text, *_ in page.get_text("words"):
        m = NUM.match(text)
        if not m:
            continue
        # the label sits in the margin of its column
        if x0 < 90:
            marks.append((0, y0, int(m.group(1))))
        elif half < x0 < half + 90:
            marks.append((1, y0, int(m.group(1))))
    return marks


def build(rows_path: str, pdf_dir: str, out_dir: str) -> None:
    rows = [json.loads(line) for line in Path(rows_path).read_text(encoding="utf-8").splitlines() if line.strip()]
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    by_pdf: dict[str, list[dict]] = {}
    for r in rows:
        by_pdf.setdefault(Path(r["source_url"]).name, []).append(r)
    for name, qs in by_pdf.items():
        doc = pymupdf.open(Path(pdf_dir) / name)
        one_col = doc[qs[0]["page"] - 1].rect.width and _one_column(doc, qs)
        # per (section) question order: the label sequence tells where each question starts
        for sec in ("TBT", "KBT"):
            sq = sorted([q for q in qs if q["section"] == sec], key=lambda q: q["number"])
            pages = sorted({q["page"] for q in sq})
            # segments in reading order: (page, column) with its marks and images
            cur = None  # the question number currently open
            last_q = None
            for p in range(pages[0], pages[-1] + 1):
                page = doc[p - 1]
                width = page.rect.width
                wanted = {q["number"] for q in sq}
                marks = [m for m in number_marks(page, width) if m[2] in wanted and _on_page(sq, m[2], p)]
                cols = [0] if one_col else [0, 1]
                for col in cols:
                    col_marks = sorted([m for m in marks if (m[0] == col) or one_col], key=lambda m: m[1])
                    imgs = []
                    for img in page.get_images(full=True):
                        for rc in page.get_image_rects(img[0]):
                            if rc.width < 30 or rc.height < 30 or rc.width > width * 0.95 and rc.height > page.rect.height * 0.8:
                                continue
                            in_col = one_col or (rc.x0 < width / 2 - 5 if col == 0 else rc.x0 >= width / 2 - 5)
                            if in_col:
                                imgs.append(rc)
                    for rc in sorted(imgs, key=lambda r: r.y0):
                        owner = last_q
                        for (_, y, num) in col_marks:
                            if y <= rc.y0 + 2:
                                owner = num
                        if owner is None:
                            continue
                        q = next(x for x in sq if x["number"] == owner)
                        fname = f"{Path(name).stem}_{sec}{owner}_{len(q.setdefault('images', []))+1}.png"
                        pix = page.get_pixmap(clip=rc, dpi=200)
                        pix.save(out / fname)
                        q["images"].append({"page": p, "rect": [round(v, 1) for v in rc], "file": fname})
                    if col_marks:
                        last_q = col_marks[-1][2]
    for r in rows:
        r["has_figure"] = bool(r.get("images"))
        r["flags"] = [f for f in r["flags"] if f != "figure"] + (["figure"] if r["has_figure"] else [])
    Path(rows_path).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
    n = sum(1 for r in rows if r["has_figure"])
    print(f"{n} questions with a picture; crops in {out}")


def _on_page(sq, number, page):
    q = next((x for x in sq if x["number"] == number), None)
    return q is not None and q["page"] in (page, page - 1, page + 1) and abs(q["page"] - page) <= 0 or (q is not None and q["page"] == page)


def _one_column(doc, qs):
    p = qs[len(qs) // 2]["page"] - 1
    page = doc[p]
    half = page.rect.width / 2
    hits = [w for w in page.get_text("words") if w[0] < half - 5 < w[2] - 0 and w[2] > half + 5]
    return len(hits) >= 2


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    build(*sys.argv[1:])
