#!/usr/bin/env python3
"""Joins the parsed booklets (parse_booklet.py output) and their answer keys into one raw question file.

  python3 tool/dus/build_records.py tool/dus/work/questions_raw.jsonl tool/dus/work/2017_*.json ...

One line per question: year, session, section, number, stem, statements, options, answer (the key's letter, or
null for a cancelled question), cancelled, has_figure, page, flags. `fixes.json` holds the few hand repairs
(layouts the parser cannot read), each with its reason. `flags` lists everything a person (or the
review passes) must look at before the question is trusted: a figure, an option left empty, a stem that ended
up inside an option, a number/letter the key does not agree with. Nothing is repaired silently.
"""
from __future__ import annotations

import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).parent
FIXES = {
    (f["year"], f["session"], f["section"], f["number"]): f
    for f in json.loads((HERE / "fixes.json").read_text(encoding="utf-8"))
}
SOURCES = {Path(s["url"]).name: s for s in json.loads((HERE / "sources.json").read_text(encoding="utf-8"))}

TAIL = re.compile(r"\s*(TEST BİTTİ\b.*|Bu testlerin her hakkı saklıdır.*|SINAVDA UYULAC.*)$", re.DOTALL)
# the first page of each test is cropped through its running head ("TEMEL BİLİMLER TESTİ"): its right half
# ends up behind the last option of the question before it
HEAD = re.compile(r"\s*MLER TESTİ(\s+n)?(\s+ayrılan kısmına işaretleyiniz\.)?")
HYPHENS = str.maketrans({"‐": "-", "‑": "-", "­": "", "−": "-"})


def clean(text: str) -> str:
    text = unicodedata.normalize("NFC", text).translate(HYPHENS)
    text = HEAD.sub("", TAIL.sub("", text))
    return re.sub(r"\s+", " ", text).strip()


def flags_for(q: dict) -> list[str]:
    flags = []
    if q["cancelled"]:
        return flags
    if not q["stem"]:
        flags.append("empty_stem")
    if len(q["options"]) != 5:
        flags.append("option_count")
    for o in q["options"]:
        if not o["text"] and not q["has_figure"]:
            flags.append("empty_option")
            break
    for o in q["options"]:
        # a question sentence inside an option: the stem leaked in from the neighbouring text block
        if re.search(r"\?\s+\S", o["text"]) or len(o["text"]) > 220:
            flags.append("stem_in_option")
            break
    if q["statements"]:
        for s in q["statements"]:
            if re.search(r"\?\s*\S", s["text"]) or len(s["text"]) > 260:
                flags.append("stem_in_statement")
                break
    if q["answer"] is None:
        flags.append("no_key")
    return flags


def main(out_path: str, parsed: list[str]) -> None:
    rows = []
    for path in parsed:
        d = json.loads(Path(path).read_text(encoding="utf-8"))
        name = Path(d["pdf"]).name
        src = SOURCES[name]
        for q in d["questions"]:
            answer = d["key"][q["section"]].get(str(q["number"])) or d["key"][q["section"]].get(q["number"])
            cancelled = bool(q.get("cancelled")) or answer == "İPTAL"
            row = {
                "year": src["year"], "session": src["session"], "kind": src["kind"], "source_title": src["title"],
                "source_url": src["url"], "section": q["section"], "number": q["number"], "page": q["page"],
                "stem": clean(q["stem"]),
                "statements": [{"key": s["key"], "text": clean(s["text"])} for s in q["statements"]] if q["statements"] else None,
                "options": [{"key": o["key"], "text": clean(o["text"])} for o in q["options"]],
                "answer": None if cancelled else answer,
                "cancelled": cancelled,
                "has_figure": False,  # set by figures.py from the pictures really in the PDF
                "mentions_figure": bool(q["has_figure"]),
            }
            fix = FIXES.get((row["year"], row["session"], row["section"], row["number"]))
            if fix:
                row["stem"] = fix.get("stem", row["stem"])
                for o in row["options"]:
                    if o["key"] in fix.get("options", {}):
                        o["text"] = fix["options"][o["key"]]
                row["fixed"] = fix["why"]
            if bool(q.get("cancelled")) != (answer == "İPTAL"):
                row["flags"] = ["cancel_mismatch"]
            else:
                row["flags"] = flags_for(row)
            if not cancelled and answer not in list("ABCDE"):
                row["flags"].append("bad_key")
            rows.append(row)
    Path(out_path).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
    flagged = [r for r in rows if r["flags"]]
    by_flag: dict[str, int] = {}
    for r in flagged:
        for f in r["flags"]:
            by_flag[f] = by_flag.get(f, 0) + 1
    print(f"{len(rows)} questions, {sum(r['cancelled'] for r in rows)} cancelled, {len(flagged)} flagged: {by_flag}")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2:])
