#!/usr/bin/env python3
"""Cuts questions_raw.jsonl into batch files for the author and blind-review passes.

  python3 tool/dus/batches.py questions_raw.jsonl out_dir --year 2018 [--size 20] [--only TBT:1-10,KBT:1-10]

Writes out_dir/author_NN.json (with our key, for the explanation writer) and out_dir/blind_NN.json (no key, no
explanation: what an independent reviewer gets). Cancelled questions are left out (they have no content).
Pictures are listed by file path so a reviewer can look at them.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

FIGS = "/home/user/dus_figs"


def qid(r):
    return f"{r['year']}-{r['session'] or 'tek'}-{r['section']}-{r['number']}"


def public(r, with_key):
    d = {"id": qid(r), "section": r["section"], "stem": r["stem"], "statements": r["statements"],
         "options": r["options"]}
    if r.get("images"):
        d["images"] = [f"{FIGS}/{i['file']}" for i in r["images"]]
    if with_key:
        d["key"] = r["answer"]
    return d


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("raw")
    ap.add_argument("out")
    ap.add_argument("--year", type=int, required=True)
    ap.add_argument("--session", default=None)
    ap.add_argument("--size", type=int, default=20)
    ap.add_argument("--only", default="")
    a = ap.parse_args()
    rows = [json.loads(x) for x in Path(a.raw).read_text(encoding="utf-8").splitlines() if x.strip()]
    rows = [r for r in rows if r["year"] == a.year and (a.session is None or r["session"] == a.session) and not r["cancelled"]]
    if a.only:
        keep = set()
        for part in a.only.split(","):
            sec, rng = part.split(":")
            lo, hi = (int(x) for x in rng.split("-"))
            keep |= {(sec, n) for n in range(lo, hi + 1)}
        rows = [r for r in rows if (r["section"], r["number"]) in keep]
    rows.sort(key=lambda r: (r["section"] != "TBT", r["number"]))
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    for i in range(0, len(rows), a.size):
        chunk = rows[i:i + a.size]
        n = i // a.size + 1
        (out / f"author_{n:02d}.json").write_text(json.dumps([public(r, True) for r in chunk], ensure_ascii=False, indent=1), encoding="utf-8")
        (out / f"blind_{n:02d}.json").write_text(json.dumps([public(r, False) for r in chunk], ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(rows)} questions -> {(len(rows) + a.size - 1) // a.size} batches in {out}")


if __name__ == "__main__":
    main()
