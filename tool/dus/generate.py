#!/usr/bin/env python3
"""Writes the explanations and the new study questions of the DUS bank with the Anthropic Message Batches API.

Runs on the owner's machine with their own API key (ANTHROPIC_API_KEY); nothing here is secret and nothing is sent
anywhere else. Two stages, both in batches (half price, results within the hour):

  explain  every ÖSYM question gets its branch, topic, type, difficulty, a short explanation and key points
  new      every text-only ÖSYM question gets NEW similar questions (default two) whose right answers sit on other
           letters than the original's (own explanation each); picture questions get none (the PDF builder makes
           their variants by moving the answer to another letter, same picture)

  pip3 install anthropic
  export ANTHROPIC_API_KEY=...            # never paste it into a chat or a file in the repo
  python3 tool/dus/generate.py plan   explain --limit 10     # what it would send and cost, no API call
  python3 tool/dus/generate.py run    explain --limit 10     # smoke test (cents): submit, wait, collect
  python3 tool/dus/generate.py run    explain                # the rest
  python3 tool/dus/generate.py run    new
  python3 tool/dus/generate.py status

State lives in tool/dus/work/gen/ (state.json: batch ids and money spent; explain.jsonl / new.jsonl: accepted results;
*.failed.json: what is still missing). `run` is safe to repeat: a batch that was already submitted is waited for, not
submitted twice. A hard ceiling (--max-usd, default 20) is checked against what was spent plus the estimate of
the next submission. `retry` re-asks only what is missing, one item per request, on Claude Opus 5.5.
Input: tool/dus/work/questions_raw.jsonl (made by build_records.py; ÖSYM's copyrighted text, never committed).
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).parent
TAXONOMY = json.loads((HERE / "taxonomy.json").read_text(encoding="utf-8"))
BRANCHES = [k for k in TAXONOMY if not k.startswith("_")]
TYPES = {"single_choice", "negative_stem", "statement_combo", "case_vignette", "image_based"}
SKILLS = {"recall", "comprehension", "application", "analysis"}
LETTERS = "ABCDE"
ROMAN = ("I", "II", "III", "IV", "V", "VI")

DEFAULT_MODEL = "claude-sonnet-5-5"
RETRY_MODEL = "claude-opus-5-5"
# $ per million tokens (input, output); batch requests cost half
PRICES = {"claude-sonnet-5-5": (2.0, 10.0), "claude-opus-5-5": (4.0, 20.0)}
BATCH = 0.5
# what one item is expected to cost in output tokens (the answer plus the thinking behind it)
OUT_PER_ITEM = {"explain": 900, "new": 800}
LETTER_REF = re.compile(r"(^|[^A-Za-zÇĞİÖŞÜçğıöşü])([A-E]\)|[A-E] (şıkkı|seçeneği|şık))")
NEGATIVE = re.compile(r"(değil|yanlış|olmaz|hariç|görülmez|yoktur|bulunmaz|kullanılmaz|etkilemez|katılmaz|gerekmez|yapmaz|çıkmaz|saptanmaz)", re.I)
BANNED_OPTION = re.compile(r"(hepsi|hiçbiri|yukarıdakilerin|tümü)", re.I)


def qid(r: dict) -> str:
    return f"{r['year']}-{r['session'] or 'tek'}-{r['section']}-{r['number']}"


def est_tokens(text: str) -> int:
    return int(len(text) / 2.8) + 1


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", text.casefold()))


def jaccard(a: str, b: str) -> float:
    x, y = words(a), words(b)
    return len(x & y) / max(1, len(x | y))


def taxonomy_text() -> str:
    return "\n".join(f"- {b}: " + "; ".join(TAXONOMY[b]) for b in BRANCHES)


def system_prompt(stage: str) -> str:
    text = (HERE / "prompts" / f"generate_{stage}.md").read_text(encoding="utf-8")
    return text.rstrip() + ("\n" + taxonomy_text() + "\n" if stage == "explain" else "\n")


# ─── input ──────────────────────────────────────────────────────────────────

def load_raw(path: Path) -> list[dict]:
    rows = [json.loads(x) for x in path.read_text(encoding="utf-8").splitlines() if x.strip()]
    return [r for r in rows if r.get("answer") and not r["cancelled"]]


def spread(rows: list[dict], limit: int | None) -> list[dict]:
    """`limit` items spread over the whole list (so a smoke test touches every year and both tests)."""
    if not limit or limit >= len(rows):
        return rows
    step = len(rows) / limit
    return [rows[int(i * step)] for i in range(limit)]


def public(r: dict) -> dict:
    d = {"id": qid(r), "section": r["section"], "stem": r["stem"], "statements": r["statements"],
         "options": r["options"], "key": r["answer"]}
    if r.get("images"):
        d["attached_images"] = len(r["images"])
    return d


def targets_for(key: str, n: int) -> list[str]:
    """The letters the new questions' answers go to: the ones after the original's, round the five (so the original
    and its variants never share an answer letter, and variant 1 and 2 differ)."""
    i = LETTERS.index(key)
    return [LETTERS[(i + k) % 5] for k in range(1, min(n, 4) + 1)]


def chunks(seq: list, n: int):
    for i in range(0, len(seq), n):
        yield seq[i:i + n]


# ─── state ──────────────────────────────────────────────────────────────────

class State:
    def __init__(self, folder: Path):
        self.folder = folder
        folder.mkdir(parents=True, exist_ok=True)
        self.path = folder / "state.json"
        self.data = json.loads(self.path.read_text(encoding="utf-8")) if self.path.exists() else {"spent_usd": 0.0, "batches": []}

    def save(self):
        self.path.write_text(json.dumps(self.data, ensure_ascii=False, indent=1), encoding="utf-8")

    def open_batches(self, stage: str):
        return [b for b in self.data["batches"] if b["stage"] == stage and not b.get("collected")]

    def results(self, stage: str) -> dict[str, dict]:
        out: dict[str, dict] = {}
        f = self.folder / f"{stage}.jsonl"
        if f.exists():
            for line in f.read_text(encoding="utf-8").splitlines():
                if line.strip():
                    r = json.loads(line)
                    out[result_key(stage, r)] = r
        return out

    def append(self, stage: str, rows: list[dict]):
        with (self.folder / f"{stage}.jsonl").open("a", encoding="utf-8") as f:
            for r in rows:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")


def result_key(stage: str, r: dict) -> str:
    return r["id"] if stage == "explain" else f"{r['source_id']}#{r['target_key']}"


# ─── validation (what the model returned is code-checked, nothing is trusted) ──

def norm(text: str) -> str:
    return re.sub(r"\W+", " ", text.casefold()).strip()


def check_common(o: dict, errs: list[str]):
    ex = o.get("explanation")
    if not isinstance(ex, str) or not 40 <= len(ex.strip()) <= 700:
        errs.append("explanation length")
    elif LETTER_REF.search(ex):
        errs.append("explanation cites an option letter")
    kp = o.get("key_points")
    if not isinstance(kp, list) or len(kp) > 3 or any(not isinstance(x, str) or not x.strip() or len(x) > 160 for x in kp):
        errs.append("key_points")
    elif any(LETTER_REF.search(x) for x in kp):
        errs.append("key point cites an option letter")
    tags = o.get("tags")
    if not isinstance(tags, list) or not 1 <= len(tags) <= 6 or any(not isinstance(x, str) or not x.strip() for x in tags):
        errs.append("tags")
    d = o.get("difficulty")
    if not isinstance(d, int) or isinstance(d, bool) or not 1 <= d <= 5:
        errs.append("difficulty")


def validate_explain(o: dict, src: dict) -> list[str]:
    errs: list[str] = []
    if o.get("branch_id") not in BRANCHES:
        errs.append("branch_id")
    topic = o.get("topic")
    if topic is not None and (o.get("branch_id") not in BRANCHES or topic not in TAXONOMY[o["branch_id"]]):
        errs.append("topic not in the taxonomy")
    if o.get("question_type") not in TYPES:
        errs.append("question_type")
    if src.get("statements") and o.get("question_type") not in ("statement_combo", "image_based"):
        errs.append("question has statements but is not statement_combo")
    if o.get("skill") not in SKILLS:
        errs.append("skill")
    check_common(o, errs)
    return errs


def validate_new(o: dict, src: dict, source_type: str, source_stem: str) -> list[str]:
    errs: list[str] = []
    target = o.get("target_key")
    if o.get("correct_key") != target or target not in LETTERS:
        errs.append("correct_key is not the target letter")
    opts = o.get("options")
    if not isinstance(opts, list) or [x.get("key") if isinstance(x, dict) else None for x in opts] != list(LETTERS):
        errs.append("options must be A-E in order")
        return errs
    texts = [x.get("text") for x in opts]
    if any(not isinstance(t, str) or not t.strip() or len(t) > 320 for t in texts):
        errs.append("option text")
        return errs
    if len({norm(t) for t in texts}) != 5:
        errs.append("duplicate options")
    if any(BANNED_OPTION.search(t) for t in texts):
        errs.append("option refers to the others (hepsi/hiçbiri/...)")
    stem = o.get("stem")
    if not isinstance(stem, str) or not 15 <= len(stem.strip()) <= 1200:
        errs.append("stem")
    elif jaccard(stem, source_stem) >= 0.65:
        errs.append("stem too close to the source")
    statements = o.get("statements")
    if source_type == "statement_combo":
        keys = [s.get("key") for s in statements] if isinstance(statements, list) and all(isinstance(s, dict) for s in statements) else None
        if not keys or len(keys) < 3 or keys != list(ROMAN[:len(keys)]) or any(not isinstance(s.get("text"), str) or not s["text"].strip() for s in statements):
            errs.append("statements I, II, III...")
        else:
            for t in texts:
                toks = re.findall(r"[A-Za-zİıÇçĞğÖöŞşÜü]+", t)
                if not toks or any(x not in ("Yalnız", "ve", *ROMAN) for x in toks) or any(x in ROMAN and x not in keys for x in toks):
                    errs.append("options of a statement question must combine its statements")
                    break
    elif statements is not None:
        errs.append("only a statement question has statements")
    if source_type == "negative_stem" and isinstance(stem, str) and not NEGATIVE.search(stem):
        errs.append("a negative-stem source needs a negative stem")
    check_common(o, errs)
    return errs


# ─── requests ───────────────────────────────────────────────────────────────

def explain_items(rows: list[dict], group: int, figs: Path | None = None):
    for i, part in enumerate(chunks(rows, group), start=1):
        items = [public(r) for r in part]
        text = json.dumps(items, ensure_ascii=False)
        yield f"explain-{i:04d}", [x["id"] for x in items], with_pictures(text, part, figs), {x["id"]: r for x, r in zip(items, part)}


def with_pictures(text: str, rows: list[dict], figs: Path | None):
    """The user message: plain text, or (when a question has pictures) the pictures first, then the text."""
    pics = [(qid(r), im["file"]) for r in rows for im in r.get("images") or []]
    if not pics:
        return text
    import base64
    blocks: list[dict] = []
    for q, f in pics:
        path = (figs or Path("figs")) / f
        if not path.exists():
            sys.exit(f"missing picture {path} (put the figs folder of the input bundle at tool/dus/work/figs)")
        blocks.append({"type": "text", "text": f"Picture of question {q}:"})
        blocks.append({"type": "image", "source": {"type": "base64", "media_type": "image/png",
                                                   "data": base64.b64encode(path.read_bytes()).decode()}})
    blocks.append({"type": "text", "text": text})
    return blocks


def new_items(sources: list[dict], group: int, per_source: int):
    for i, part in enumerate(chunks(sources, group), start=1):
        items, ids = [], []
        for s in part:
            targets = targets_for(s["key"], per_source)
            items.append({**{k: s[k] for k in ("id", "stem", "statements", "options", "key", "branch_id", "topic", "question_type",
                                               "difficulty", "explanation", "key_points")}, "targets": targets})
            ids += [f"{s['id']}#{t}" for t in targets]
        yield f"new-{i:04d}", ids, json.dumps(items, ensure_ascii=False)


def build_requests(stage: str, args, state: State, only: set[str] | None = None, group: int | None = None):
    """-> list of (custom_id, expected_ids, params)"""
    raw = load_raw(Path(args.raw))
    model = args.model
    effort = args.effort or ("medium" if stage == "explain" else "low")
    system = system_prompt(stage)
    out = []
    if stage == "explain":
        rows = spread(raw, args.limit)
        have = state.results("explain")
        rows = [r for r in rows if qid(r) not in have and (only is None or qid(r) in only)]
        for cid, ids, user, _ in explain_items(rows, group or args.group, Path(args.figs)):
            out.append((cid, ids, user))
    else:
        explained = state.results("explain")
        srcs = []
        for r in spread(raw, args.limit):
            e = explained.get(qid(r))
            if not e or r.get("images") or e.get("key_doubt"):
                continue
            srcs.append({**public(r), **{k: e[k] for k in ("branch_id", "topic", "question_type", "difficulty", "explanation", "key_points")}})
        have = state.results("new")
        for cid, ids, user in new_items(srcs, group or args.group_new, args.per_source):
            ids = [x for x in ids if x not in have and (only is None or x in only)]
            if ids:
                out.append((cid, ids, user))
    reqs = []
    for cid, ids, user in out:
        params = {"model": model, "max_tokens": 32000 if stage == "new" else 24000, "system": system,
                  "messages": [{"role": "user", "content": user}], "output_config": {"effort": effort}}
        reqs.append((cid, ids, params))
    return reqs


def content_tokens(content) -> int:
    if isinstance(content, str):
        return est_tokens(content)
    return sum(1600 if b["type"] == "image" else est_tokens(b["text"]) for b in content)


def estimate(stage: str, reqs, model: str) -> tuple[int, int, float]:
    p_in, p_out = PRICES[model]
    tin = sum(est_tokens(r[2]["system"]) + content_tokens(r[2]["messages"][0]["content"]) for r in reqs)
    tout = sum(len(r[1]) * OUT_PER_ITEM[stage] for r in reqs)
    return tin, tout, (tin * p_in + tout * p_out) / 1e6 * BATCH


# ─── the API ────────────────────────────────────────────────────────────────

def make_client():
    try:
        import anthropic
    except ImportError:
        sys.exit("pip3 install anthropic  (then run this again)")
    return anthropic.Anthropic()


def cmd_plan(stage, args, state):
    reqs = build_requests(stage, args, state)
    n = sum(len(r[1]) for r in reqs)
    tin, tout, cost = estimate(stage, reqs, args.model)
    print(f"{stage}: {n} items in {len(reqs)} requests, ≈{tin:,} input + {tout:,} output tokens (estimate)")
    print(f"estimated cost ≈ ${cost:.2f} on {args.model} (batch rate); spent so far ${state.data['spent_usd']:.2f}; ceiling ${args.max_usd:.2f}")
    return reqs, cost


def cmd_submit(stage, args, state, reqs=None, cost=None, model=None):
    if reqs is None:
        reqs, cost = cmd_plan(stage, args, state)
    if not reqs:
        print("nothing to submit")
        return None
    if state.data["spent_usd"] + cost * 1.3 > args.max_usd and not args.force:
        sys.exit(f"stopped: spent ${state.data['spent_usd']:.2f} + estimate ${cost:.2f} (+30% margin) would pass the ${args.max_usd:.2f} ceiling "
                 f"(raise --max-usd or use --limit)")
    if not args.yes and input("Submit this batch? [y/N] ").strip().lower() != "y":
        sys.exit("not submitted")
    client = make_client()
    batch = client.messages.batches.create(requests=[{"custom_id": cid, "params": params} for cid, _, params in reqs])
    state.data["batches"].append({"id": batch.id, "stage": stage, "model": model or args.model, "created": time.time(),
                                  "requests": {cid: ids for cid, ids, _ in reqs}, "estimate_usd": round(cost, 2)})
    state.save()
    print(f"submitted batch {batch.id} ({sum(len(r[1]) for r in reqs)} items)")
    return batch.id


def cmd_wait(stage, args, state):
    client = make_client()
    for b in state.open_batches(stage):
        while True:
            cur = client.messages.batches.retrieve(b["id"])
            c = cur.request_counts
            print(f"{b['id']}: {cur.processing_status}  processing={c.processing} succeeded={c.succeeded} errored={c.errored}", flush=True)
            if cur.processing_status == "ended":
                break
            try:
                time.sleep(args.poll)
            except KeyboardInterrupt:
                sys.exit("stopped waiting; run the same command again to continue (nothing is lost, the batch keeps running)")


def cmd_collect(stage, args, state):
    client = make_client()
    raw = {qid(r): r for r in load_raw(Path(args.raw))}
    explained = state.results("explain")
    got_total = 0
    for b in state.open_batches(stage):
        cur = client.messages.batches.retrieve(b["id"])
        if cur.processing_status != "ended":
            print(f"{b['id']} is still {cur.processing_status}; run `wait` first")
            continue
        p_in, p_out = PRICES.get(b["model"], PRICES[DEFAULT_MODEL])
        spent, accepted, rejected = 0.0, [], {}
        have = state.results(stage)
        for res in client.messages.batches.results(b["id"]):
            expected = b["requests"].get(res.custom_id, [])
            kind = res.result.type
            if kind != "succeeded":
                for e in expected:
                    rejected[e] = kind
                continue
            msg = res.result.message
            spent += (msg.usage.input_tokens * p_in + msg.usage.output_tokens * p_out) / 1e6 * BATCH
            if msg.stop_reason in ("refusal", "max_tokens"):
                for e in expected:
                    rejected[e] = msg.stop_reason
                continue
            text = "".join(x.text for x in msg.content if x.type == "text")
            objs = extract_json(text)
            if objs is None:
                for e in expected:
                    rejected[e] = "not valid JSON"
                continue
            by_key = {}
            for o in objs:
                if isinstance(o, dict):
                    k = o.get("id") if stage == "explain" else f"{o.get('source_id')}#{o.get('target_key')}"
                    by_key[k] = o
            for e in expected:
                o = by_key.get(e)
                if o is not None and o.get("statements") == []:
                    o["statements"] = None
                if o is None:
                    rejected[e] = "missing in the answer"
                elif stage == "new" and o.get("skipped"):
                    rejected[e] = "skipped: " + str(o["skipped"])[:80]
                else:
                    if stage == "explain":
                        errs = validate_explain(o, raw[e])
                    else:
                        sid = e.split("#")[0]
                        errs = validate_new(o, raw[sid], explained[sid]["question_type"], raw[sid]["stem"])
                    if errs:
                        rejected[e] = "; ".join(errs)
                    elif e not in have:
                        accepted.append(o)
        state.append(stage, accepted)
        b["collected"] = True
        b["spent_usd"] = round(spent, 4)
        state.data["spent_usd"] = round(state.data["spent_usd"] + spent, 4)
        state.save()
        got_total += len(accepted)
        print(f"{b['id']}: accepted {len(accepted)}, rejected {len(rejected)}, cost ${spent:.2f} (total spent ${state.data['spent_usd']:.2f})")
        reasons: dict[str, int] = {}
        for r in rejected.values():
            reasons[r] = reasons.get(r, 0) + 1
        for r, n in sorted(reasons.items(), key=lambda x: -x[1])[:8]:
            print(f"   rejected {n} × {r}")
    write_pending(stage, args, state)


def extract_json(text: str):
    t = text.strip()
    t = re.sub(r"^```(?:json)?\s*|\s*```$", "", t)
    a, b = t.find("["), t.rfind("]")
    if a < 0 or b <= a:
        return None
    try:
        out = json.loads(t[a:b + 1])
    except json.JSONDecodeError:
        return None
    return out if isinstance(out, list) else None


def pending_ids(stage: str, args, state: State) -> list[str]:
    """Everything the stage should still produce (all of it, or the --limit slice)."""
    raw = load_raw(Path(args.raw))
    have = state.results(stage)
    if stage == "explain":
        return [qid(r) for r in spread(raw, args.limit) if qid(r) not in have]
    explained = state.results("explain")
    ids = []
    for r in spread(raw, args.limit):
        e = explained.get(qid(r))
        if not e or r.get("images") or e.get("key_doubt"):
            continue
        ids += [f"{qid(r)}#{t}" for t in targets_for(r["answer"], args.per_source) if f"{qid(r)}#{t}" not in have]
    return ids


def write_pending(stage, args, state):
    ids = pending_ids(stage, args, state)
    (state.folder / f"{stage}.failed.json").write_text(json.dumps(ids, indent=1), encoding="utf-8")
    print(f"{stage}: {len(ids)} still missing" + ("" if ids else " (done)"))


def cmd_retry(stage, args, state):
    ids = set(pending_ids(stage, args, state))
    if not ids:
        print("nothing missing")
        return
    args.model = RETRY_MODEL
    # one item per request, on the other model: its own custom ids
    reqs = [(f"retry-{n:04d}", i, p) for n, (_, i, p) in enumerate(build_requests(stage, args, state, only=ids, group=1), start=1)]
    tin, tout, cost = estimate(stage, reqs, RETRY_MODEL)
    print(f"retry {stage}: {len(ids)} items on {RETRY_MODEL}, estimated ≈ ${cost:.2f}")
    cmd_submit(stage, args, state, reqs, cost, model=RETRY_MODEL)


def cmd_status(args, state):
    print(f"spent ${state.data['spent_usd']:.2f} of ${args.max_usd:.2f}")
    for stage in ("explain", "new"):
        print(f"{stage}: {len(state.results(stage))} accepted, {len(state.open_batches(stage))} batch(es) open")
    for b in state.data["batches"]:
        print(f"  {b['stage']:8s} {b['id']}  {'collected' if b.get('collected') else 'open'}  est ${b.get('estimate_usd')}  spent ${b.get('spent_usd', '-')}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["plan", "submit", "wait", "collect", "run", "retry", "status"])
    ap.add_argument("stage", nargs="?", choices=["explain", "new"])
    ap.add_argument("--raw", default=str(HERE / "work" / "questions_raw.jsonl"))
    ap.add_argument("--dir", default=str(HERE / "work" / "gen"))
    ap.add_argument("--limit", type=int, default=None, help="only this many items, spread over all years (smoke test)")
    ap.add_argument("--group", type=int, default=10, help="questions per request (explain)")
    ap.add_argument("--group-new", type=int, default=4, help="source questions per request (new)")
    ap.add_argument("--per-source", type=int, default=2, help="new questions per source question (1-4)")
    ap.add_argument("--figs", default=str(HERE / "work" / "figs"), help="folder of the picture crops (from the input bundle)")
    ap.add_argument("--model", default=DEFAULT_MODEL)
    ap.add_argument("--effort", default=None, choices=["low", "medium", "high"])
    ap.add_argument("--max-usd", type=float, default=20.0)
    ap.add_argument("--poll", type=int, default=30)
    ap.add_argument("--yes", action="store_true", help="do not ask before submitting")
    ap.add_argument("--force", action="store_true", help="ignore the ceiling check (the estimate is still printed)")
    a = ap.parse_args()
    if a.command != "status" and not a.stage:
        ap.error("this command needs a stage: explain or new")
    if a.model not in PRICES:
        ap.error(f"model must be one of {sorted(PRICES)}")
    state = State(Path(a.dir))
    if a.command == "status":
        return cmd_status(a, state)
    if a.command == "plan":
        cmd_plan(a.stage, a, state)
    elif a.command == "submit":
        cmd_submit(a.stage, a, state)
    elif a.command == "wait":
        cmd_wait(a.stage, a, state)
    elif a.command == "collect":
        cmd_collect(a.stage, a, state)
    elif a.command == "retry":
        cmd_retry(a.stage, a, state)
        cmd_wait(a.stage, a, state)
        cmd_collect(a.stage, a, state)
    elif a.command == "run":
        if not state.open_batches(a.stage):
            if cmd_submit(a.stage, a, state) is None:
                return
        else:
            print("a batch for this stage is already submitted: waiting for it")
        cmd_wait(a.stage, a, state)
        cmd_collect(a.stage, a, state)


if __name__ == "__main__":
    main()
