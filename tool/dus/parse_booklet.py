#!/usr/bin/env python3
"""Parses one ÖSYM DUS booklet PDF (two columns a page) into questions and its answer key.

  python3 tool/dus/parse_booklet.py booklet.pdf --year 2018 --session "" > parsed.json

Needs poppler's `pdftotext`. Output: {"questions": [...], "key": {"TBT": {1: "D", ...}, "KBT": {...}},
"problems": [...]}. A problem is anything the parser is not sure of (a missing option, a question
number out of order, a key that is not 40 + 80 long): nothing is guessed, it is listed.

Each question: section (TBT/KBT), number, stem, statements (I/II/III…), options, has_figure,
figure_hint, page. The key is joined by the caller (build_records.py).
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys

OPT = re.compile(r"(?:(?<=\s)|^)([A-E])[\)﴾﴿﴿](?:\s|$)")
ROMAN = re.compile(r"^\s*(I{1,3}|IV|V|VI{0,3})\s*[\.\)]\s+(.*)$")
QSTART = re.compile(r"^\s*(\d{1,3})\s*[\.﴾﴿﴿]\s*(.*)$")
FIGURE_WORDS = re.compile(
    r"(şekil|şekilde|resim|resimde|radyograf|panoramik|görüntü|fotoğraf|grafik|tablo|eğri|ok ile|işaretli|diyagram)",
    re.IGNORECASE,
)
INSTRUCTION = re.compile(r"^\s*\d\.\s+(Bu testte\s+\d+|Cevaplarınızı|Bu testler için)", re.IGNORECASE)
CANCELLED = re.compile(r"Bu soru iptal edilmiştir", re.IGNORECASE)
NOISE = re.compile(
    r"^\s*((\d{1,2}\s+)?Diğer sayfaya geçiniz\.?|(\d{1,2}\s+)?Klinik Bilimler Testine geçiniz\.?|"
    r"(\d{1,2}\s+)?Temel Bilimler Testine geçiniz\.?|\d{1,2}|20\d\d-DUS.*|T\.C\. Ölçme.*|"
    r"M|S|Y|SY|SYM|YM|Ö|ÖS|ÖSY|ÖSYM|ÖR|ÖRN|ÖRNE|ÖRNEK)\s*$"
)


def pdftotext(pdf: str, page: int, x: int = 0, w: int = 0, layout: bool = True) -> str:
    cmd = ["pdftotext", "-f", str(page), "-l", str(page)]
    if layout:
        cmd.append("-layout")
    if w:
        cmd += ["-x", str(x), "-y", "0", "-W", str(w), "-H", "900"]
    cmd += [pdf, "-"]
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout


def page_count(pdf: str) -> int:
    out = subprocess.run(["pdfinfo", pdf], capture_output=True, text=True, check=True).stdout
    return int(re.search(r"Pages:\s+(\d+)", out).group(1))


def page_width(pdf: str) -> float:
    out = subprocess.run(["pdfinfo", pdf], capture_output=True, text=True, check=True).stdout
    m = re.search(r"Page size:\s+([\d.]+) x", out)
    return float(m.group(1)) if m else 595.0


def _is_test_header(ln: str) -> str:
    """'KL' / 'TE' when the line is only a test's heading ('Test: KLİNİK BİLİMLER TESTİ'), else ''."""
    head = re.sub(r"\s+", " ", ln.strip().upper())
    head = re.sub(r"^TEST:\s*", "", head)
    if head == "KLİNİK BİLİMLER TESTİ":
        return "KL"
    if head == "TEMEL BİLİMLER TESTİ":
        return "TE"
    return ""


def single_column(pdf: str, page: int, width: float) -> bool:
    """True when text crosses the gutter of the page (a one-column layout like the 2017 booklet; two-column
    booklets have only the title and the odd watermark letter there)."""
    half = int(width / 2)
    band = pdftotext(pdf, page, x=half - 5, w=10)
    return sum(1 for ln in band.splitlines() if len(re.findall(r"\w", ln)) >= 2) >= 2


def column_lines(pdf: str, page: int, width: float, one_column: bool = False):
    """Lines of a page in reading order: the left column, then the right one (or the whole page if it is
    set in one column)."""
    half = int(width / 2)
    lines = []
    if one_column:
        for ln in pdftotext(pdf, page).splitlines():
            lines.append((page, ln.rstrip()))
        lines.append((page, ""))
        return lines
    for x in (0, half):
        txt = pdftotext(pdf, page, x=x, w=half + 2)
        for ln in txt.splitlines():
            lines.append((page, ln.rstrip()))
        lines.append((page, ""))
    return lines


def parse_questions(pdf: str, first_page: int, last_page: int):
    width = page_width(pdf)
    problems: list[str] = []
    stream: list[tuple[int, str]] = []
    page_section: dict[int, str | None] = {}
    current_section = None
    pages = list(range(first_page, last_page + 1))
    # the layout is the booklet's, not a page's: most pages crossing the middle means one column throughout
    one_column = sum(single_column(pdf, p, width) for p in pages) >= 0.6 * len(pages)
    for p in pages:
        full = re.sub(r"\s+", " ", pdftotext(pdf, p).upper())
        has_k = re.search(r"KLİNİK BİLİMLER TESTİ(?!NE)", full) or re.search(r"/KBT\b", full)
        has_t = re.search(r"TEMEL BİLİMLER TESTİ(?!NE)", full) or re.search(r"/TBT\b", full)
        detected = current_section
        if has_k and not has_t:
            detected = "KBT"
        elif has_t and not has_k:
            detected = "TBT"
        elif has_k and has_t:
            # both named on one page: the test that starts here is the one whose header comes first
            detected = "KBT" if full.find("KLİNİK BİLİMLER TESTİ") < full.find("TEMEL BİLİMLER TESTİ") else "TBT"
        running = re.search(r"/(TBT|KBT)\b", full)
        page_lines = column_lines(pdf, p, width, one_column)
        standalone = [i for i, (_, ln) in enumerate(page_lines) if _is_test_header(ln)]
        if running:
            current_section = running.group(1)
        elif standalone:
            pass  # the page starts in the test that was running; the header line switches it
        else:
            current_section = detected
        page_section[p] = current_section
        for page_no, ln in page_lines:
            if _is_test_header(ln):
                current_section = "KBT" if _is_test_header(ln) == "KL" else "TBT"
                stream.append((page_no, "\x00" + current_section))
                continue
            stream.append((page_no, ln))

    questions = []
    section = None
    expected = 1
    current = None

    def close():
        nonlocal current
        if current is not None:
            questions.append(current)
            current = None

    last_page = None
    for page, raw in stream:
        line = raw.strip()
        if raw.startswith("\x00"):
            close()
            section, expected = raw[1:], 1
            continue
        if page != last_page:
            last_page = page
            if page_section.get(page) != section:
                close()
                section, expected = page_section.get(page), 1
        if section is None:
            continue
        up = re.sub(r"\s+", " ", line.upper())
        if "BİLİMLER TESTİ" in up and len(up) < 70:
            continue
        if line == "":
            if current is not None and current["lines"] and current["lines"][-1] != "":
                current["lines"].append("")
            continue
        if NOISE.match(line) or re.match(r"^Bu testte \d+ soru vardır", line):
            continue
        if INSTRUCTION.match(raw):
            continue
        m = QSTART.match(raw)
        # a new question only when its number is the next one and the line is near the left margin
        if m and int(m.group(1)) == expected and (len(raw) - len(raw.lstrip())) <= 6:
            close()
            current = {"section": section, "number": expected, "page": page,
                       "lines": [" " * m.start(2) + m.group(2).strip()]}
            expected += 1
            continue
        if current is not None:
            current["lines"].append(raw.rstrip())
    close()

    out = []
    for q in questions:
        out.append(finish_question(q, problems))
    return out, problems


def _closes(ln: str, indent: int, marker_indent: int) -> bool:
    """A line under the statements that is the question's own sentence, not a statement's continuation: it
    sits left of the numerals' column (continuations hang right of it)."""
    return indent < marker_indent


def finish_question(q: dict, problems: list[str]) -> dict:
    lines = q.pop("lines")
    tag = f"{q['section']} {q['number']}"
    # cut the options off the text: first "A)" that is followed, in order, by B) C) D) E)
    text = "\n".join(lines)
    flat = re.sub(r"\s+", " ", text).strip()
    marks = [(m.start(), m.group(1)) for m in OPT.finditer(flat)]
    letters = "ABCDE"
    start = None
    for i, (pos, ch) in enumerate(marks):
        if ch != "A":
            continue
        seq, nxt = [(pos, "A")], 1
        for pos2, ch2 in marks[i + 1:]:
            if ch2 == letters[nxt]:
                seq.append((pos2, ch2))
                nxt += 1
                if nxt == 5:
                    break
        if nxt == 5:
            start, found = pos, seq
    options = []
    stem_text = flat
    if CANCELLED.search(flat) and start is None:
        q.update({"statements": None, "stem": flat, "options": [], "has_figure": False, "cancelled": True})
        return q
    if start is not None:
        stem_text = flat[:start].strip()
        for i, (pos, ch) in enumerate(found):
            end = found[i + 1][0] if i + 1 < len(found) else len(flat)
            options.append({"key": ch, "text": re.sub(r"^[A-E][\)﴾﴿﴿]\s*", "", flat[pos:end]).strip()})
    else:
        problems.append(f"{tag}: options A-E not found")
    # statements (I., II., III.) from the stem lines (keep line structure)
    pre, statements, post = [], [], []
    stem_lines = [ln for ln in re.split(r"\n", text)]
    # operate on the stem part only: rebuild from lines until the first option line
    cut = 0
    acc = ""
    for i, ln in enumerate(stem_lines):
        acc = (acc + " " + ln).strip()
        if OPT.search(" " + ln) and re.search(r"(?:^|\s)A[\)﴾﴿﴿]\s", ln):
            cut = i
            break
    else:
        cut = len(stem_lines)
    state = "pre"
    blank = False
    marker_indent = 0
    for raw_ln in stem_lines[:cut]:
        ln = raw_ln.strip()
        if ln == "":
            blank = True
            continue
        indent = len(raw_ln) - len(raw_ln.lstrip())
        rm = ROMAN.match(ln)
        if rm and state in ("pre", "stmt"):
            statements.append({"key": rm.group(1), "text": rm.group(2).strip()})
            state, blank, marker_indent = "stmt", False, indent
        elif state == "stmt" and not blank and not _closes(ln, indent, marker_indent):
            statements[-1]["text"] += " " + ln
        else:
            if state == "stmt":
                state = "post"
            (pre if state == "pre" else post).append(ln)
            blank = False
    stem = re.sub(r"\s+", " ", " ".join(pre + post)).strip() if statements else stem_text
    if statements:
        q["statements"] = [{"key": s["key"], "text": re.sub(r"\s+", " ", s["text"]).strip()} for s in statements]
    else:
        q["statements"] = None
    q["stem"] = stem
    q["options"] = options
    figure = bool(FIGURE_WORDS.search(stem_text)) or all(o["text"] in ("A", "B", "C", "D", "E", "") for o in options)
    q["has_figure"] = figure
    if figure:
        q["figure_hint"] = "the question mentions a figure/image or its options are labels on one"
    if len(options) != 5:
        problems.append(f"{tag}: {len(options)} options")
    if not stem:
        problems.append(f"{tag}: empty stem")
    return q


def parse_key(pdf: str, pages: list[int]):
    """Answer key tables: entries 'n. X' in columns; numbering restarts 1.. for each section."""
    entries = []  # (column, y, number, answer)
    for p in pages:
        raw = pdftotext(pdf, p)
        for y, ln in enumerate(raw.splitlines()):
            for m in re.finditer(r"(?<!\d)(\d{1,3})\s*[\.\)]\s*([İIiı][Pp][Tt][Aa][Ll]|[Pp][Tt][Aa][Ll]|\*|[A-E])\b", ln):
                entries.append((p, m.start(), y, int(m.group(1)), "İPTAL" if m.group(2).lower().endswith("ptal") else m.group(2).upper()))
    # columns by character offset per page
    seq: list[tuple[int, str]] = []
    for p in pages:
        es = [e for e in entries if e[0] == p]
        offs = sorted({e[1] for e in es})
        cols: list[list[int]] = []
        for o in offs:
            if cols and o - cols[-1][-1] <= 8:
                cols[-1].append(o)
            else:
                cols.append([o])
        for col in cols:
            members = sorted([e for e in es if e[1] in col], key=lambda e: e[2])
            seq += [(e[3], e[4]) for e in members]
    key = {"TBT": {}, "KBT": {}}
    problems = []
    section, last = "TBT", 0
    for n, a in seq:
        if n < last and section == "TBT" and n == 1:
            section = "KBT"
        elif n < last and section == "KBT":
            problems.append(f"key: numbering dropped in KBT at {n}")
        key[section][n] = a
        last = n
    if len(key["TBT"]) != 40 or len(key["KBT"]) != 80:
        problems.append(f"key: {len(key['TBT'])} TBT and {len(key['KBT'])} KBT answers (want 40 and 80)")
    return key, problems


def find_pages(pdf: str):
    """First page with 'TEMEL BİLİMLER TESTİ' questions, and the key pages (the last ones with 'n. X' rows)."""
    n = page_count(pdf)
    key_pages = []
    for p in range(n, max(n - 4, 0), -1):
        txt = pdftotext(pdf, p)
        rows = len(re.findall(r"(?<!\d)\d{1,3}\s*[\.\)]\s*(?:[İIiı][Pp][Tt][Aa][Ll]|\*|[A-E])\b", txt))
        has_a = len(re.findall(r"(?m)^\s*A[\)﴾﴿﴿]", txt))
        if rows >= 15 and has_a < 3:
            key_pages.append(p)
        elif key_pages:
            break
    key_pages.sort()
    last_q = (key_pages[0] - 1) if key_pages else n
    return 1, last_q, key_pages


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pdf")
    ap.add_argument("--first", type=int)
    ap.add_argument("--last", type=int)
    a = ap.parse_args()
    first, last, key_pages = find_pages(a.pdf)
    first = a.first or first
    last = a.last or last
    qs, problems = parse_questions(a.pdf, first, last)
    key, kp = parse_key(a.pdf, key_pages) if key_pages else ({"TBT": {}, "KBT": {}}, ["no key pages found"])
    json.dump(
        {"pdf": a.pdf, "question_pages": [first, last], "key_pages": key_pages, "questions": qs, "key": key,
         "counts": {"TBT": sum(q["section"] == "TBT" for q in qs), "KBT": sum(q["section"] == "KBT" for q in qs)},
         "problems": problems + kp},
        sys.stdout, ensure_ascii=False, indent=1,
    )


if __name__ == "__main__":
    main()
