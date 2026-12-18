#!/usr/bin/env python3
"""Joins the raw questions with generate.py's results into one questions file per source year, then SQL.

  python3 tool/dus/finalize.py [--raw tool/dus/work/questions_raw.jsonl] [--gen tool/dus/work/gen]
                               [--sql-dir supabase/dus_content]

ÖSYM questions become `official` (the key is ÖSYM's own; the explanation is the bank's, written once, no review
pass). New questions become `generated` (accepted by the owner without a review pass, quality 60). A question the
writer doubted the key of stays a draft (listed in the report). A question the writer called image_based but that has
no picture in the PDF (its figure is described in words) is typed by rule instead. The four letter-shifted variants
are made by build_sql.py for the ÖSYM questions.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
from generate import NEGATIVE, State, load_raw, qid  # noqa: E402

RIGHTS = "ÖSYM telifli; yalnızca sahibinin özel çalışması için. Mağaza sürümünden önce silinir (origin <> 'original')."
GENERATED_SOURCE = {"kind": "original", "title": "Atcha DUS çalışma soruları (model üretimi)",
                    "rights_note": "Model tarafından yazıldı; inceleme geçişi yok (sahibi kabul etti).", "questions_in_exam": 120}


def retype(raw: dict, e: dict) -> str:
    """The writer's type, held to what the question really has (the database refuses a statement_combo without
    statements, and statements on any other type): statements decide, and a picture question without a picture
    (its figure is described in words) is typed by rule."""
    t = e["question_type"]
    if raw["statements"]:
        return "statement_combo"
    if t == "statement_combo" or (t == "image_based" and not raw.get("images")):
        return "negative_stem" if NEGATIVE.search(raw["stem"]) else "single_choice"
    return t


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--raw", default=str(HERE / "work" / "questions_raw.jsonl"))
    ap.add_argument("--gen", default=str(HERE / "work" / "gen"))
    ap.add_argument("--sql-dir", default=str(HERE.parent.parent / "supabase" / "dus_content"))
    a = ap.parse_args()
    raw = {qid(r): r for r in load_raw(Path(a.raw))}
    state = State(Path(a.gen))
    explained, generated = state.results("explain"), state.results("new")
    per_file: dict[str, list[dict]] = {}
    held, counts = [], {"official": 0, "generated": 0}
    for i, e in explained.items():
        if i not in raw:  # a picture question (kept out of the text run), or a stale result
            continue
        r = raw[i]
        qtype = retype(r, e)
        file = f"{r['year']}" + (f"_{r['session']}" if r["session"] else "")
        notes = f"ÖSYM {r['year']}{(' ' + r['session']) if r['session'] else ''} {r['section']} {r['number']}."
        status, score = "official", 100
        if e.get("key_doubt"):
            status, score = "draft", 0
            notes += " HELD (writer doubts the key): " + e["key_doubt"]
            held.append((i, e["key_doubt"]))
        rec = {
            "origin": "osym",
            "source": {"kind": r["kind"], "year": r["year"], "session": r["session"], "title": r["source_title"], "url": r["source_url"],
                       "rights_note": RIGHTS, "questions_in_exam": 120, "questions_available": 0},
            "source_number": r["number"] + (40 if r["section"] == "KBT" else 0),
            "branch_id": e["branch_id"], "topic": e.get("topic"), "question_type": qtype, "skill": e["skill"],
            "difficulty": e["difficulty"], "stem": r["stem"], "statements": r["statements"], "options": r["options"],
            "correct_key": r["answer"], "explanation": e["explanation"], "key_points": e["key_points"], "tags": e["tags"],
            "has_figure": False, "figure_note": None, "key_final": r["answer"], "cancelled": False, "notes": notes,
            "status": status, "quality_score": score, "make_variants": True,
        }
        per_file.setdefault(file, []).append(rec)
        counts["official" if status == "official" else "draft"] = counts.get("official" if status == "official" else "draft", 0) + 1
    for g in generated.values():
        sid = g["source_id"]
        if sid not in explained or sid not in raw:
            continue
        e, r = explained[sid], raw[sid]
        file = f"{r['year']}" + (f"_{r['session']}" if r["session"] else "")
        rec = {
            "origin": "original", "source": GENERATED_SOURCE, "branch_id": e["branch_id"], "topic": e.get("topic"),
            "question_type": retype(r, e), "skill": e["skill"], "difficulty": g["difficulty"], "stem": g["stem"],
            "statements": g.get("statements"), "options": g["options"], "correct_key": g["correct_key"],
            "explanation": g["explanation"], "key_points": g["key_points"], "tags": g["tags"], "has_figure": False,
            "figure_note": None, "cancelled": False, "notes": f"Benzer: {sid}; hedef harf {g['target_key']}.",
            "status": "generated", "quality_score": 60, "make_variants": False,
        }
        per_file.setdefault(file, []).append(rec)
        counts["generated"] += 1
    sql_dir = Path(a.sql_dir)
    sql_dir.mkdir(parents=True, exist_ok=True)
    out_dir = Path(a.gen) / "questions"
    out_dir.mkdir(parents=True, exist_ok=True)
    for n, (name, recs) in enumerate(sorted(per_file.items()), start=1):
        osym = sum(1 for x in recs if x["origin"] == "osym")
        for x in recs:
            if x["origin"] == "osym":
                x["source"]["questions_available"] = osym
        jl = out_dir / f"{name}.jsonl"
        jl.write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in recs), encoding="utf-8")
        sql = sql_dir / f"{100 + n:03d}_{re.sub(r'[^a-z0-9_]', '', name.lower())}.sql"
        with sql.open("w", encoding="utf-8") as f:
            subprocess.run([sys.executable, str(HERE / "build_sql.py"), str(jl)], stdout=f, check=True)
        print(f"{sql}  ({osym} ÖSYM + {len(recs) - osym} new)")
    print(counts)
    for i, why in held:
        print("held:", i, "-", why[:160])


if __name__ == "__main__":
    main()
