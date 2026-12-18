"""Four variants of a question: the same question with the right answer on another letter.

A source question with five options A-E has its right answer on one letter; the other four
letters give four variants. Each variant is the source's own options in a new order (nothing
in the wording changes), so a variant adds no new medical claim: it is right exactly when
its source is. A question whose options refer to each other ("A ve B", "hepsi") gets none.
"""
from __future__ import annotations

import random

from dus_lib import LETTERS, content_hash, options_reorderable


def make_variants(question: dict, seed: int = 0) -> list[dict]:
    """`question`: {stem, statements, options:[{key,text}], correct_key, ...}. Returns variants."""
    options = question["options"]
    if not options_reorderable(options) or len(options) < 3:
        return []
    keys = [o["key"] for o in options]
    correct_text = next(o["text"] for o in options if o["key"] == question["correct_key"])
    others = [o["text"] for o in options if o["key"] != question["correct_key"]]
    rng = random.Random(f"{question.get('content_hash', question['stem'])}:{seed}")
    variants = []
    targets = [k for k in keys if k != question["correct_key"]]
    for n, target in enumerate(targets[:4], start=1):
        rest = others[:]
        rng.shuffle(rest)
        # the order must also differ from the source's, whatever the target letter
        texts = []
        it = iter(rest)
        for k in keys:
            texts.append(correct_text if k == target else next(it))
        new_options = [{"key": k, "text": t} for k, t in zip(keys, texts)]
        variants.append({
            **{k: v for k, v in question.items() if k in ("branch_id", "topic_id", "question_type", "skill", "difficulty",
                                                          "stem", "statements", "explanation", "key_points", "tags",
                                                          "has_figure", "figure_note", "language")},
            "origin": "variant",
            "variant_no": n,
            "options": new_options,
            "correct_key": target,
            "content_hash": content_hash(question["stem"], question.get("statements"), new_options, target),
        })
    return variants
