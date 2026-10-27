#!/usr/bin/env python3
"""Builds the explanation-check input: the question (with our key), the writer's explanation and classification.

  python3 tool/dus/explain_input.py author_in.json author_out.json explain_in.json
"""
import json
import sys
from pathlib import Path

q_in = {q["id"]: q for q in json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))}
out = []
for a in json.loads(Path(sys.argv[2]).read_text(encoding="utf-8")):
    q = q_in[a["id"]]
    item = {k: q[k] for k in ("id", "section", "stem", "statements", "options", "key") if k in q}
    if q.get("images"):
        item["images"] = q["images"]
    item.update({k: a.get(k) for k in ("explanation", "key_points", "branch_id", "topic", "question_type", "figure_note")})
    out.append(item)
Path(sys.argv[3]).write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"{len(out)} questions for the explanation check")
