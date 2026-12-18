#!/usr/bin/env python3
"""Does the generation with the local Claude Code session (its subagents) instead of the API: no key, no extra bill,
limited only by the session's usage limits. Everything is resumable: when a limit stops the work, run it again later.

  python3 tool/dus/local.py status                  # per exam: how far explanations and new questions are
  python3 tool/dus/local.py next [--n 3]            # cut the next chunks (one exam at a time, explain first, then new)
  ... one subagent per chunk writes its *_out.json (the prompts `next` prints) ...
  python3 tool/dus/local.py accept                  # check the outputs, keep the good ones, count the rest
  python3 tool/dus/local.py pdf [--exam 2018]       # booklets into ~/Desktop/DUS PDF (what is done so far)

Results land in the same files as generate.py's (tool/dus/work/gen/explain.jsonl, new.jsonl), so make_pdfs.py reads
them unchanged. An item the writer got wrong twice is given up (the booklet then has no explanation there, or fills the
variant slot by moving the original's options). Exams go newest first; picture questions get an explanation but no new
question (their variants keep the picture).
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import generate as g  # noqa: E402
from make_pdfs import label  # noqa: E402

WORK = HERE / "work"
RAW = WORK / "questions_raw.jsonl"
FIGS = WORK / "figs"
GEN = WORK / "gen"
LOCAL = WORK / "local"
MAX_ATTEMPTS = 2
SIZE = {"explain": 50, "new": 25}


def exam_of(r: dict) -> tuple:
    return (r["year"], r["session"])


def load():
    raw = g.load_raw(RAW)
    state = g.State(GEN)
    return raw, state.results("explain"), state.results("new"), state


def attempts() -> dict:
    f = LOCAL / "attempts.json"
    return json.loads(f.read_text(encoding="utf-8")) if f.exists() else {"explain": {}, "new": {}}


def save_attempts(a: dict):
    LOCAL.mkdir(parents=True, exist_ok=True)
    (LOCAL / "attempts.json").write_text(json.dumps(a, ensure_ascii=False, indent=1), encoding="utf-8")


def exam_rows(raw, exam):
    return [r for r in raw if exam_of(r) == exam]


def pending_explain(rows, explained, att):
    return [r for r in rows if g.qid(r) not in explained and att["explain"].get(g.qid(r), 0) < MAX_ATTEMPTS]


def pending_new(rows, explained, new, att):
    """(source row, [targets still to do])"""
    out = []
    for r in rows:
        e = explained.get(g.qid(r))
        if not e or r.get("images") or e.get("key_doubt"):
            continue
        todo = [t for t in g.targets_for(r["answer"], 2)
                if f"{g.qid(r)}#{t}" not in new and att["new"].get(f"{g.qid(r)}#{t}", 0) < MAX_ATTEMPTS]
        if todo:
            out.append((r, todo))
    return out


def exams_in_order(raw):
    return sorted({exam_of(r) for r in raw}, key=lambda k: (k[0], k[1] or ""), reverse=True)


def rules(stage: str) -> Path:
    text = g.system_prompt(stage) + """
---
ÇALIŞMA ŞEKLİ (bu oturumda): Girdi bir JSON dosyasıdır (yolu sana verilir). Yukarıda "JSON dizisi" diye anlatılan çıktıyı
Write aracıyla sana verilen ÇIKTI dosyasına yaz (yalnızca dizi; kod çiti ve ek metin yok). Görsel yolları girdideki
`images` alanındadır: Read aracıyla aç. İşin bitince python3 -c ile çıktının geçerli JSON olduğunu ve beklenen sayıda
eleman içerdiğini doğrula. Son mesajında yalnızca "tamam: N" yaz (N = yazdığın eleman sayısı). Başka dosya okuma ya da
yazma, araştırma yapma.
"""
    LOCAL.mkdir(parents=True, exist_ok=True)
    f = LOCAL / f"{stage}_rules.md"
    f.write_text(text, encoding="utf-8")
    return f


def explain_item(r: dict) -> dict:
    d = g.public(r)
    d.pop("attached_images", None)
    if r.get("images"):
        d["images"] = [str((FIGS / i["file"]).resolve()) for i in r["images"]]
    return d


def cmd_status(args):
    raw, explained, new, _ = load()
    att = attempts()
    print(f"{'sınav':20s} {'açıklama':>14s} {'yeni soru':>16s}")
    for ex in exams_in_order(raw):
        rows = exam_rows(raw, ex)
        e = sum(1 for r in rows if g.qid(r) in explained)
        gu = sum(1 for r in rows if g.qid(r) not in explained and att["explain"].get(g.qid(r), 0) >= MAX_ATTEMPTS)
        sources = [r for r in rows if not r.get("images")]
        total_new = 2 * len(sources)
        got = sum(1 for r in sources for t in g.targets_for(r["answer"], 2) if f"{g.qid(r)}#{t}" in new)
        print(f"{label(*ex):20s} {e:>5d}/{len(rows):<4d}" + (f" ({gu} vazgeçildi)" if gu else "") + f" {got:>8d}/{total_new}")


def cmd_next(args):
    raw, explained, new, _ = load()
    att = attempts()
    LOCAL.mkdir(parents=True, exist_ok=True)
    for stale in LOCAL.glob("*_in.json"):  # an earlier run that never produced its output: cut again from what is pending
        if not stale.with_name(stale.name.replace("_in.json", "_out.json")).exists():
            stale.unlink()
    chosen = None
    for ex in ([k for k in exams_in_order(raw) if label(*k) == args.exam or str(k[0]) == args.exam] if args.exam else exams_in_order(raw)):
        rows = exam_rows(raw, ex)
        pe = pending_explain(rows, explained, att) if args.stage in (None, "explain") else []
        if pe:
            chosen = (ex, "explain", pe)
            break
        pn = pending_new(rows, explained, new, att) if args.stage in (None, "new") else []
        if pn:
            chosen = (ex, "new", pn)
            break
    if not chosen:
        print("HEPSİ TAMAM: bekleyen iş yok. `python3 tool/dus/local.py pdf` ile PDF'leri üretin.")
        return
    ex, stage, items = chosen
    rules_file = rules(stage)
    size = args.size or SIZE[stage]
    used = [int(f.name.split("_")[1]) for d in (LOCAL, LOCAL / "done") if d.exists() for f in d.glob(f"{stage}_*_in.json")]
    start = max(used, default=0) + 1
    print(f"SINAV: {label(*ex)} · aşama: {stage} · bekleyen: {len(items)} · kesilen: {min(args.n, (len(items) + size - 1) // size)} parça")
    for i, part in enumerate(g.chunks(items, size)):
        if i >= args.n:
            break
        n = start + i
        inp, out = LOCAL / f"{stage}_{n:03d}_in.json", LOCAL / f"{stage}_{n:03d}_out.json"
        if stage == "explain":
            payload = [explain_item(r) for r in part]
        else:
            payload = []
            for r, todo in part:
                e = explained[g.qid(r)]
                payload.append({**{k: v for k, v in g.public(r).items() if k != "attached_images"},
                                **{k: e[k] for k in ("branch_id", "topic", "question_type", "difficulty", "explanation", "key_points")},
                                "targets": todo})
        inp.write_text(json.dumps(payload, ensure_ascii=False, indent=1), encoding="utf-8")
        expected = len(part) if stage == "explain" else sum(len(t) for _, t in part)
        print(f"\nPARÇA {inp.name}: {len(part)} {'soru' if stage == 'explain' else 'kaynak soru'} → {expected} çıktı")
        print(f"ALT-AJAN PROMPTU (model: sonnet): Önce {rules_file} dosyasını oku ve tam olarak uygula. "
              f"GİRDİ: {inp.resolve()} — ÇIKTI (Write ile yaz): {out.resolve()}. Tüm yollar mutlaktır.")
    print("\nSonraki adım: her parça için bir alt-ajan başlat (paralel), hepsi bitince `python3 tool/dus/local.py accept`.")


def cmd_accept(args):
    raw_rows, explained, new, state = load()
    raw = {g.qid(r): r for r in raw_rows}
    att = attempts()
    done = LOCAL / "done"
    done.mkdir(parents=True, exist_ok=True)
    total = {"explain": [0, 0], "new": [0, 0]}
    reasons: dict[str, int] = {}
    for out in sorted(LOCAL.glob("*_out.json")):
        stage = out.name.split("_")[0]
        inp = out.with_name(out.name.replace("_out.json", "_in.json"))
        if not inp.exists():
            continue
        items = json.loads(inp.read_text(encoding="utf-8"))
        try:
            objs = json.loads(out.read_text(encoding="utf-8"))
            if not isinstance(objs, list):
                raise ValueError("not a list")
        except (ValueError, json.JSONDecodeError):
            objs = g.extract_json(out.read_text(encoding="utf-8"))
        accepted = []
        by_key = {}
        for o in objs or []:
            if isinstance(o, dict):
                k = o.get("id") if stage == "explain" else f"{o.get('source_id')}#{o.get('target_key')}"
                by_key[k] = o
        expected = [it["id"] for it in items] if stage == "explain" else [f"{it['id']}#{t}" for it in items for t in it["targets"]]
        have = state.results(stage)
        for e in expected:
            o = by_key.get(e)
            if o is not None and o.get("statements") == []:
                o["statements"] = None
            if o is None:
                why = "missing in the answer"
            elif stage == "new" and o.get("skipped"):
                why = "skipped"
            else:
                sid = e.split("#")[0]
                errs = g.validate_explain(o, raw[e]) if stage == "explain" else g.validate_new(o, raw[sid], explained[sid]["question_type"], raw[sid]["stem"])
                why = "; ".join(errs)
            if why:
                reasons[why] = reasons.get(why, 0) + 1
                att[stage][e] = att[stage].get(e, 0) + 1
                total[stage][1] += 1
            elif e not in have:
                accepted.append(o)
                total[stage][0] += 1
        state.append(stage, accepted)
        inp.rename(done / inp.name)
        out.rename(done / out.name)
        explained = state.results("explain")
    save_attempts(att)
    print(f"açıklama: kabul {total['explain'][0]}, red {total['explain'][1]} · yeni soru: kabul {total['new'][0]}, red {total['new'][1]}")
    for r, n in sorted(reasons.items(), key=lambda x: -x[1])[:5]:
        print(f"   red {n} × {r[:110]}")


def cmd_pdf(args):
    out = Path(args.out).expanduser()
    cmd = [sys.executable, str(HERE / "make_pdfs.py"), "--out", str(out)]
    if args.exam:
        cmd += ["--only", args.exam]
    subprocess.run(cmd, check=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("status")
    n = sub.add_parser("next")
    n.add_argument("--n", type=int, default=3, help="chunks to cut (one subagent each, in parallel)")
    n.add_argument("--size", type=int, default=None, help="items per chunk (explain 50, new 25 sources)")
    n.add_argument("--exam", default=None, help='only this exam: "2018" or "2014 DUS İlkbahar"')
    n.add_argument("--stage", default=None, choices=["explain", "new"], help="force a stage (normally explain first, then new)")
    sub.add_parser("accept")
    p = sub.add_parser("pdf")
    p.add_argument("--exam", default=None)
    p.add_argument("--out", default="~/Desktop/DUS PDF")
    a = ap.parse_args()
    {"status": cmd_status, "next": cmd_next, "accept": cmd_accept, "pdf": cmd_pdf}[a.cmd](a)


if __name__ == "__main__":
    main()
