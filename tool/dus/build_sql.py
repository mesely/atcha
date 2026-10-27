#!/usr/bin/env python3
"""questions.jsonl -> SQL for the DUS bank (idempotent; apply with psql or `supabase db query`).

  python3 tool/dus/build_sql.py questions.jsonl > supabase/dus_content/001_<name>.sql

One JSON object per line (see README.md for the fields). Source questions come first in the
file; the four variants of each reorderable source are made here (variants.py), never by hand.
Topics are upserted from taxonomy.json. Re-running changes nothing that is already there.
"""
import json
import sys
from pathlib import Path

from dus_lib import content_hash, options_reorderable, topic_id
from variants import make_variants

HERE = Path(__file__).parent


def q(v):
    """SQL literal."""
    if v is None:
        return "null"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"


def j(v):
    return "null" if v is None else q(json.dumps(v, ensure_ascii=False)) + "::jsonb"


def arr(items):
    return "array[" + ", ".join(q(i) for i in items) + "]::text[]" if items else "'{}'::text[]"


def question_sql(r, parent_hash=None):
    h = r["content_hash"]
    src = r.get("source")
    source_id = (
        f"(select id from public.dus_sources where kind = {q(src['kind'])} and year is not distinct from {q(src.get('year'))}"
        f" and session is not distinct from {q(src.get('session'))})" if src else "null"
    )
    parent = f"(select id from public.dus_questions where content_hash = {q(parent_hash)})" if parent_hash else "null"
    topic = topic_id(r["branch_id"], r["topic"]) if r.get("topic") else None
    return (
        "insert into public.dus_questions (origin, source_id, source_number, parent_id, variant_no, branch_id, topic_id,"
        " question_type, skill, difficulty, stem, statements, options, correct_key, options_reorderable, explanation,"
        " key_points, tags, has_figure, figure_note, key_initial, key_final, cancelled, notes, status, quality_score, content_hash)\n"
        f"values ({q(r['origin'])}, {source_id}, {q(r.get('source_number'))}, {parent}, {q(r.get('variant_no'))},"
        f" {q(r['branch_id'])}, {q(topic)}, {q(r['question_type'])}, {q(r.get('skill'))}, {q(r.get('difficulty'))},"
        f" {q(r['stem'])}, {j(r.get('statements'))}, {j(r['options'])}, {q(r['correct_key'])},"
        f" {q(options_reorderable(r['options']))}, {q(r['explanation'])}, {arr(r.get('key_points'))}, {arr(r.get('tags'))},"
        f" {q(bool(r.get('has_figure')))}, {q(r.get('figure_note'))}, {q(r.get('key_initial'))}, {q(r.get('key_final'))},"
        f" {q(bool(r.get('cancelled')))}, {q(r.get('notes'))}, {q(r.get('status', 'draft'))}, {q(r.get('quality_score', 0))}, {q(h)})\n"
        "on conflict (content_hash) do nothing;"
    )


def review_sql(h, rv):
    return (
        "insert into public.dus_question_reviews (question_id, reviewer, verdict, proposed_key, score, notes)\n"
        f"select id, {q(rv['reviewer'])}, {q(rv['verdict'])}, {q(rv.get('proposed_key'))}, {q(rv.get('score'))}, {q(rv.get('notes'))}\n"
        f"from public.dus_questions where content_hash = {q(h)}\n"
        f"and not exists (select 1 from public.dus_question_reviews x join public.dus_questions d on d.id = x.question_id"
        f" where d.content_hash = {q(h)} and x.reviewer = {q(rv['reviewer'])});"
    )


def main(path):
    taxonomy = json.loads((HERE / "taxonomy.json").read_text(encoding="utf-8"))
    out = ["begin;"]
    for branch, topics in taxonomy.items():
        if branch.startswith("_"):
            continue
        for pos, title in enumerate(topics, start=1):
            out.append(
                "insert into public.dus_topics (id, branch_id, title_tr, position) values "
                f"({q(topic_id(branch, title))}, {q(branch)}, {q(title)}, {pos}) on conflict (id) do nothing;"
            )
    seen_sources = set()
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        r = json.loads(line)
        r["content_hash"] = content_hash(r["stem"], r.get("statements"), r["options"], r["correct_key"])
        src = r.get("source")
        if src and (src["kind"], src.get("year"), src.get("session")) not in seen_sources:
            seen_sources.add((src["kind"], src.get("year"), src.get("session")))
            out.append(
                "insert into public.dus_sources (kind, year, session, title, url, rights_note, questions_in_exam, questions_available)\n"
                f"values ({q(src['kind'])}, {q(src.get('year'))}, {q(src.get('session'))}, {q(src['title'])}, {q(src.get('url'))},"
                f" {q(src.get('rights_note', ''))}, {q(src.get('questions_in_exam', 120))}, {q(src.get('questions_available', 0))})\n"
                "on conflict (kind, year, session) do nothing;"
            )
        out.append(question_sql(r))
        for rv in r.get("reviews", []):
            out.append(review_sql(r["content_hash"], rv))
        if r["origin"] != "variant" and r.get("make_variants", r["origin"] == "osym"):
            for v in make_variants({**r, "topic_id": None}):
                v["topic"] = r.get("topic")
                v["source"] = None
                out.append(question_sql(v, parent_hash=r["content_hash"]))
    out.append("commit;")
    sys.stdout.write("\n".join(out) + "\n")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
