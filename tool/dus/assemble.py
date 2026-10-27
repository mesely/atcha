#!/usr/bin/env python3
"""Joins the raw questions with the author pass, the explanation checks and the blind reviews into questions.jsonl
(for build_sql.py) and a report of what is ready and what is held back, and why.

  python3 tool/dus/assemble.py questions_raw.jsonl work_dir out.jsonl [--decisions decisions.json]

work_dir holds the agents' files:
  author_NN.json            the writer's classification + explanation (has the key)
  explain_<round>_NN.json   explanation checks (r1, r2, ...: the last round decides; a "fix" is applied)
  blind_<model>_NN.json     independent blind answers (>= 3 models); reviewer = ai:<model>-blind
  fresh_<model>_NN.json     extra blind passes made only for questions with a dissent; reviewer = ai:<model>-fresh

The bar for `ready` (what the database also enforces): three independent blind passes agree with the key, nobody
flagged a hard problem, the explanation passed its check, no doubt about the key is open. One dissent is
withdrawn only when two fresh passes agree with the key (the dissent is kept in the reviews as `unsure`, with its
reason). Everything else is written as a draft WITHOUT reviews and listed in the report with its reason.
`decisions.json` ({id: {"action": "accept"|"drop", "note": "..."}}) records the calls made by hand.
"""
from __future__ import annotations

import argparse
import glob
import json
import os
import re
from pathlib import Path

HARD = {"none_correct", "two_correct", "typo", "needs_figure"}
RIGHTS = "ÖSYM telifli; yalnızca sahibinin özel çalışması için. Mağaza sürümünden önce silinir (origin <> 'original')."


def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def qid(r):
    return f"{r['year']}-{r['session'] or 'tek'}-{r['section']}-{r['number']}"


def by_id(files):
    out = {}
    for f in files:
        for item in load(f):
            out[item["id"]] = item
    return out


def model_of(path, prefix):
    m = re.match(rf"{prefix}_(.+)_\d+\.json$", os.path.basename(path))
    return m.group(1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("raw")
    ap.add_argument("work")
    ap.add_argument("out")
    ap.add_argument("--decisions", default=None)
    a = ap.parse_args()
    raw = {qid(r): r for r in map(json.loads, Path(a.raw).read_text(encoding="utf-8").splitlines()) if r["answer"]}
    author = by_id(sorted(glob.glob(f"{a.work}/author_*.json")))
    rounds = sorted({re.match(r"explain_(r\d+)_", os.path.basename(f)).group(1) for f in glob.glob(f"{a.work}/explain_r*_*.json")})
    explain = {rd: by_id(sorted(glob.glob(f"{a.work}/explain_{rd}_*.json"))) for rd in rounds}
    blind, fresh = {}, {}
    for f in sorted(glob.glob(f"{a.work}/blind_*_*.json")):
        blind[model_of(f, "blind")] = by_id([f]) | blind.get(model_of(f, "blind"), {})
    for f in sorted(glob.glob(f"{a.work}/fresh_*_*.json")):
        fresh[model_of(f, "fresh")] = by_id([f]) | fresh.get(model_of(f, "fresh"), {})
    decisions = load(a.decisions) if a.decisions and Path(a.decisions).exists() else {}
    years = {}
    for r in raw.values():
        years.setdefault((r["year"], r["session"]), 0)
        years[(r["year"], r["session"])] += 1

    ready, held, lines = 0, [], []
    for i, r in raw.items():
        au = author.get(i)
        if not au:
            continue
        explanation, key_points = au["explanation"], au.get("key_points") or []
        branch, qtype = au["branch_id"], au["question_type"]
        reasons, notes_soft = [], []
        doubt = [au.get("key_doubt")] if au.get("key_doubt") else []
        # explanation checks: the last round decides; a "fix" is taken, but only an "ok" after it passes
        last_ok = None
        for rd in rounds:
            e = explain[rd].get(i)
            if not e:
                continue
            if e["verdict"] == "fix":
                explanation = e.get("explanation") or explanation
                key_points = e.get("key_points") or key_points
                branch = e.get("branch_id") or branch
                qtype = e.get("question_type") or qtype
                last_ok = False
            else:
                last_ok = True
            if e.get("key_doubt"):
                doubt.append(e["key_doubt"])
        if last_ok is None:
            reasons.append("explanation not checked yet")
        elif last_ok is False:
            reasons.append("explanation fixed but not re-checked")
        dec = decisions.get(i, {})
        if dec.get("action") == "drop":
            reasons.append("dropped by hand: " + dec.get("note", ""))
        if dec.get("explanation"):
            explanation, last_ok = dec["explanation"], True
            reasons = [x for x in reasons if not x.startswith("explanation")]
        if doubt and dec.get("action") != "accept":
            reasons.append("key doubt: " + " | ".join(doubt))
        # blind passes
        passes = {}
        for model, d in blind.items():
            if i in d:
                passes[f"ai:{model}-blind"] = d[i]
        if len(passes) < 3:
            reasons.append(f"only {len(passes)} blind passes")
        flagged = [(m, set(p.get("issues") or [])) for m, p in passes.items()]
        hard = sorted({x for _, s in flagged for x in s & HARD})
        any_issue = [m for m, s in flagged if s]
        if hard and dec.get("action") != "accept":
            reasons.append("reviewers flagged: " + ",".join(hard))
        elif len(any_issue) >= 2 and dec.get("action") != "accept":
            reasons.append("two reviewers flagged issues: " + ",".join(sorted({x for _, s in flagged for x in s})))
        dissent = [m for m, p in passes.items() if p.get("answer") != r["answer"]]
        withdrawn = []
        if dissent:
            fr = [p[i] for p in fresh.values() if i in p]
            fresh_agree = [x for x in fr if x.get("answer") == r["answer"] and not (set(x.get("issues") or []) & HARD)]
            if len(fr) >= 2 and len(fresh_agree) == len(fr) and len(fresh_agree) >= 2:
                withdrawn = dissent
            elif dec.get("action") != "accept":
                reasons.append(f"dissent from {','.join(dissent)} (answers {[passes[m].get('answer') for m in dissent]})")
        if r.get("images") and "figure" not in " ".join(reasons):
            reasons.append("picture not stored yet")
        reviews = []
        if not reasons:
            for m, p in passes.items():
                verdict = "unsure" if m in withdrawn else ("agree" if p.get("answer") == r["answer"] else "disagree")
                note = (p.get("note") or "")[:300]
                if m in withdrawn:
                    note = f"dissent withdrawn after two fresh passes agreed with the key. Was: {note}"
                reviews.append({"reviewer": m, "verdict": verdict, "proposed_key": p.get("answer"),
                                "score": 20 * int(p.get("confidence") or 3), "notes": note})
            for model, d in fresh.items():
                if i in d and withdrawn:
                    p = d[i]
                    reviews.append({"reviewer": f"ai:{model}-fresh", "verdict": "agree" if p.get("answer") == r["answer"] else "disagree",
                                    "proposed_key": p.get("answer"), "score": 20 * int(p.get("confidence") or 3),
                                    "notes": (p.get("note") or "")[:300]})
            ready += 1
        else:
            held.append({"id": i, "reasons": reasons})
        src_no = r["number"] + (40 if r["section"] == "KBT" else 0)
        title = r["source_title"]
        rec = {
            "origin": "osym",
            "source": {"kind": r["kind"], "year": r["year"], "session": r["session"], "title": title, "url": r["source_url"],
                       "rights_note": RIGHTS, "questions_in_exam": 120, "questions_available": years[(r["year"], r["session"])]},
            "source_number": src_no,
            "branch_id": branch, "topic": au.get("topic"), "question_type": qtype, "skill": au.get("skill"),
            "difficulty": au.get("difficulty"), "stem": r["stem"], "statements": r["statements"],
            "options": r["options"], "correct_key": r["answer"], "explanation": explanation,
            "key_points": key_points, "tags": au.get("tags") or [], "has_figure": bool(r.get("images")),
            "figure_note": au.get("figure_note"), "key_final": r["answer"], "cancelled": False,
            "notes": f"ÖSYM {r['year']}{(' ' + r['session']) if r['session'] else ''} {r['section']} {r['number']}."
                     + (f" HELD: {'; '.join(reasons)}" if reasons else ""),
            "reviews": reviews,
        }
        if au.get("topic_suggestion"):
            rec["topic_suggestion"] = au["topic_suggestion"]
        lines.append(json.dumps(rec, ensure_ascii=False))
    Path(a.out).write_text("\n".join(lines) + ("\n" if lines else ""), encoding="utf-8")
    Path(a.out + ".held.json").write_text(json.dumps(held, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(lines)} questions: {ready} ready (verified), {len(held)} held")
    for h in held:
        print("  held", h["id"], "-", "; ".join(h["reasons"]))


if __name__ == "__main__":
    main()
