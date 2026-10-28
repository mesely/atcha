#!/usr/bin/env python3
"""Builds 120-question DUS booklets as PDFs: the original exam and two variants of it, per exam.

  pip3 install reportlab
  python3 tool/dus/make_pdfs.py --out "$HOME/Desktop/DUS PDF"            # every exam in the raw file
  python3 tool/dus/make_pdfs.py --out /tmp/x --only 2018                 # one exam (year, or "2014 ilkbahar")

For each exam (year, session) three files in their own folder:
  <label> - Orijinal.pdf      the 120 ÖSYM questions (TBT 1-40, KBT 41-120 as in the exam), the answer key, a short
                              explanation for every question
  <label> - Varyant 1.pdf     question n is a NEW similar question to the original's n whose right answer sits on
  <label> - Varyant 2.pdf     another letter (variant 1 and 2 differ from each other and from the original)

A variant question is, in this order: the one generate.py wrote (`new.jsonl`); else, if the options allow it, the
original question with its options moved so the answer lands on the target letter (the same picture for picture
questions); else the slot says no question could be made. Cancelled ÖSYM questions stay empty slots. Everything a
slot needs comes from: questions_raw.jsonl (text, key, picture crops in --figs), gen/explain.jsonl (branch, topic,
explanation), gen/new.jsonl (the new questions). Missing results never stop the build: the booklet says what is
missing and the summary counts it.
For private study; the cover says so.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
from dus_lib import options_reorderable  # noqa: E402
from generate import LETTERS, qid, targets_for  # noqa: E402
from variants import make_variants  # noqa: E402

BRANCH_TITLES = {
    "anatomi": "Anatomi", "histoloji_embriyoloji": "Histoloji ve Embriyoloji", "fizyoloji": "Fizyoloji",
    "tibbi_biyokimya": "Tıbbi Biyokimya", "tibbi_mikrobiyoloji": "Tıbbi Mikrobiyoloji", "tibbi_patoloji": "Tıbbi Patoloji",
    "tibbi_farmakoloji": "Tıbbi Farmakoloji", "tibbi_biyoloji_genetik": "Tıbbi Biyoloji ve Genetik",
    "restoratif": "Restoratif Diş Tedavisi", "protetik": "Protetik Diş Tedavisi", "agiz_cene_cerrahisi": "Ağız, Diş ve Çene Cerrahisi",
    "agiz_cene_radyolojisi": "Ağız, Diş ve Çene Radyolojisi", "periodontoloji": "Periodontoloji", "ortodonti": "Ortodonti",
    "endodonti": "Endodonti", "cocuk_dis_hekimligi": "Çocuk Diş Hekimliği",
}
SESSIONS = {"ilkbahar": "İlkbahar", "sonbahar": "Sonbahar"}
SECTION_TITLES = {"TBT": "TEMEL BİLİMLER TESTİ", "KBT": "KLİNİK BİLİMLER TESTİ"}
SECTION_SIZE = {"TBT": 40, "KBT": 80}


def flat(text: str) -> str:
    """For matching --only: 'İlkbahar' and 'ilkbahar' alike, without the word DUS."""
    return text.replace("İ", "i").replace("I", "i").casefold().replace(" dus", "").strip()


def label(year: int, session: str | None) -> str:
    return f"{year} DUS" + (f" {SESSIONS.get(session, session)}" if session else "")


def load_jsonl(path: Path) -> list[dict]:
    return [json.loads(x) for x in path.read_text(encoding="utf-8").splitlines() if x.strip()] if path.exists() else []


# ─── what goes into a slot ──────────────────────────────────────────────────

def shifted(q: dict, target: str):
    """The question's own options moved so that the right answer sits on `target` (None when they cannot move)."""
    if not options_reorderable(q["options"]):
        return None
    if q["images"] and any(len(o["text"].strip()) <= 2 for o in q["options"]):
        return None  # options that are labels of the picture ("A", "B"): the picture would no longer match
    for v in make_variants({"options": q["options"], "correct_key": q["correct_key"], "stem": q["stem"],
                            "statements": q["statements"]}, seed=0):
        if v["correct_key"] == target:
            return v["options"]
    return None


def original(row: dict, explain: dict | None) -> dict:
    e = explain or {}
    return {"section": row["section"], "number": row["number"], "stem": row["stem"], "statements": row["statements"],
            "options": row["options"], "correct_key": row["answer"], "cancelled": bool(row["cancelled"]),
            "images": [i["file"] for i in row.get("images") or []], "explanation": e.get("explanation"),
            "key_points": e.get("key_points") or [], "branch_id": e.get("branch_id"), "topic": e.get("topic"), "source": "orijinal"}


def variant(base: dict, row: dict, new: dict | None, n: int) -> dict:
    """Slot n (1 or 2) of a variant booklet for the original `base`."""
    slot = {k: base[k] for k in ("section", "number", "branch_id", "topic")}
    slot.update({"cancelled": base["cancelled"], "images": [], "statements": None, "options": [], "stem": "",
                 "correct_key": None, "explanation": None, "key_points": [], "source": None})
    if base["cancelled"]:
        return slot
    target = targets_for(base["correct_key"], n)[-1]
    if new:
        slot.update({"stem": new["stem"], "statements": new.get("statements"), "options": new["options"],
                     "correct_key": new["correct_key"], "explanation": new["explanation"],
                     "key_points": new.get("key_points") or [], "source": "yeni"})
        return slot
    moved = shifted(base, target)
    if moved:
        slot.update({"stem": base["stem"], "statements": base["statements"], "options": moved, "correct_key": target,
                     "images": base["images"], "explanation": base["explanation"], "key_points": base["key_points"],
                     "source": "kaydırma"})
    return slot


def exams(raw: list[dict]) -> dict[tuple, list[dict]]:
    out: dict[tuple, list[dict]] = {}
    for r in raw:
        out.setdefault((r["year"], r["session"]), []).append(r)
    for rows in out.values():
        rows.sort(key=lambda r: (r["section"] != "TBT", r["number"]))
    return out


def slots_of(rows, explained, generated, kind: int) -> list[dict]:
    """kind 0 = the original booklet, 1/2 = variants."""
    out = []
    for r in rows:
        base = original(r, explained.get(qid(r)) if not r["cancelled"] else None)
        if kind == 0:
            out.append(base)
        else:
            t = targets_for(base["correct_key"], kind)[-1] if base["correct_key"] else None
            out.append(variant(base, r, generated.get(f"{qid(r)}#{t}") if t else None, kind))
    return out


# ─── the PDF ────────────────────────────────────────────────────────────────

def build_pdf(path: Path, title: str, name: str, subtitle: str, kind: int, slots: list[dict], figs: Path, year: int):
    from reportlab.lib import colors
    from reportlab.lib.enums import TA_CENTER
    from reportlab.lib.pagesizes import A4
    from reportlab.lib.styles import ParagraphStyle
    from reportlab.lib.utils import ImageReader
    from reportlab.pdfbase import pdfmetrics
    from reportlab.pdfbase.ttfonts import TTFont
    from reportlab.platypus import (BaseDocTemplate, Flowable, Frame, Image, KeepTogether, NextPageTemplate, PageBreak,
                                    PageTemplate, Paragraph, Spacer, Table, TableStyle)

    pdfmetrics.registerFont(TTFont("DV", str(HERE / "fonts" / "DejaVuSans.ttf")))
    pdfmetrics.registerFont(TTFont("DV-B", str(HERE / "fonts" / "DejaVuSans-Bold.ttf")))
    pdfmetrics.registerFontFamily("DV", normal="DV", bold="DV-B", italic="DV", boldItalic="DV-B")

    W, H = A4
    M, GUT, TOP, BOT = 34, 18, 46, 42
    CW = (W - 2 * M - GUT) / 2
    ink, grey, line = colors.HexColor("#1b1b1b"), colors.HexColor("#6b6b6b"), colors.HexColor("#c9c9c9")
    def S(name, **kw):
        kw.setdefault("fontName", "DV")
        kw.setdefault("textColor", ink)
        return ParagraphStyle(name, **kw)
    st = {
        "stem": S("stem", fontSize=8.5, leading=11, leftIndent=15, firstLineIndent=-15, spaceBefore=8),
        "stmt": S("stmt", fontSize=8.3, leading=10.6, leftIndent=26, firstLineIndent=-11),
        "opt": S("opt", fontSize=8.3, leading=10.6, leftIndent=26, firstLineIndent=-13, spaceBefore=1.2),
        "note": S("note", fontSize=8.3, leading=10.6, leftIndent=15, textColor=grey, spaceBefore=8),
        "h1": S("h1", fontName="DV-B", fontSize=11, leading=14, spaceBefore=2, spaceAfter=6, keepWithNext=1),
        "ex_h": S("ex_h", fontName="DV-B", fontSize=8.2, leading=10.4, spaceBefore=7, keepWithNext=1),
        "ex": S("ex", fontSize=8, leading=10.3),
        "kp": S("kp", fontSize=7.4, leading=9.4, textColor=grey, leftIndent=0),
        "cover_t": S("cover_t", fontName="DV-B", fontSize=34, leading=40, alignment=TA_CENTER, spaceAfter=6),
        "cover_s": S("cover_s", fontName="DV-B", fontSize=17, leading=22, alignment=TA_CENTER, textColor=grey, spaceAfter=18),
        "cover_p": S("cover_p", fontSize=10, leading=15, alignment=TA_CENTER, spaceAfter=7),
        "cover_n": S("cover_n", fontSize=8.5, leading=12.5, alignment=TA_CENTER, textColor=grey, spaceAfter=5),
    }
    state = {"section": SECTION_TITLES["TBT"]}

    class Mark(Flowable):
        def __init__(self, section):
            super().__init__()
            self.section = section

        def wrap(self, *a):
            return 0, 0

        def draw(self):
            state["section"] = self.section

    def chrome(canvas, doc):
        canvas.saveState()
        canvas.setFont("DV", 7.5)
        canvas.setFillColor(grey)
        canvas.drawString(M, H - 30, title)
        canvas.drawRightString(W - M, H - 30, state["section"])
        canvas.setStrokeColor(line)
        canvas.line(M, H - 35, W - M, H - 35)
        canvas.line(M, 32, W - M, 32)
        canvas.drawString(M, 21, "Özel çalışma kopyası")
        canvas.drawCentredString(W / 2, 21, str(doc.page))
        canvas.restoreState()

    doc = BaseDocTemplate(str(path), pagesize=A4, title=title, author="Atcha", leftMargin=M, rightMargin=M,
                          topMargin=TOP, bottomMargin=BOT)
    cover = PageTemplate(id="cover", frames=[Frame(M + 20, 60, W - 2 * M - 40, H - 140, id="cv")])
    cols = [Frame(M, BOT, CW, H - TOP - BOT, id="c1", leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0),
            Frame(M + CW + GUT, BOT, CW, H - TOP - BOT, id="c2", leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)]
    body = PageTemplate(id="body", frames=cols, onPage=chrome)
    doc.addPageTemplates([cover, body])

    def p(text, style):
        return Paragraph(escape(text), st[style])

    def fit(file: str):
        path_ = figs / file
        if not path_.exists():
            return p(f"[görsel eksik: {file}]", "note")
        w, h = ImageReader(str(path_)).getSize()
        scale = min((CW - 18) / w, 200 / h, 1.0 if w > 300 else 1.6)
        return Image(str(path_), width=w * scale, height=h * scale, hAlign="LEFT")

    story: list = []
    # cover
    story += [Spacer(1, 110), Paragraph(escape(name), st["cover_t"]), Paragraph(escape(subtitle), st["cover_s"]),
              p("Diş Hekimliğinde Uzmanlık Eğitimi Giriş Sınavı (DUS) — Bilim Sınavı", "cover_p"),
              p("Temel Bilimler Testi 40 soru · Klinik Bilimler Testi 80 soru · Toplam 120 soru", "cover_p"),
              p("Önerilen süre: 150 dakika. Cevaplarınızı kağıda yazın, sonra cevap anahtarıyla kontrol edin.", "cover_p"),
              Spacer(1, 40)]
    if kind == 0:
        story.append(p(f"Sorular, ÖSYM'nin {year} DUS soru kitapçığındaki sorulardır; metinler kişisel çalışma için yeniden "
                       "dizilmiştir. Cevap anahtarı ve kısa açıklamalar kitapçığın sonundadır.", "cover_n"))
    else:
        story.append(p(f"Bu kitapçıktaki her soru, {year} DUS'taki aynı numaralı sorunun benzeridir ve doğru cevabı "
                       "orijinaldekinden farklı şıkta yer alır. Cevap anahtarı ve kısa açıklamalar kitapçığın sonundadır.", "cover_n"))
    story.append(p("Yalnızca özel çalışma içindir; çoğaltılamaz ve dağıtılamaz.", "cover_n"))
    story += [NextPageTemplate("body"), PageBreak()]

    missing = 0
    for sec in ("TBT", "KBT"):
        rows = [s for s in slots if s["section"] == sec]
        story.append(Paragraph(escape(f"{SECTION_TITLES[sec]} — {SECTION_SIZE[sec]} soru"), st["h1"]))
        for s in rows:
            n = s["number"]
            if s["cancelled"]:
                msg = "Bu soru ÖSYM tarafından iptal edilmiştir." if kind == 0 else "Orijinal soru iptal edildiği için bu sırada soru yoktur."
                story.append(KeepTogether([Paragraph(f"<b>{n}.</b> " + escape(msg), st["stem"])]))
                continue
            if not s["options"]:
                missing += 1
                story.append(KeepTogether([Paragraph(f"<b>{n}.</b> " + escape("Bu sıra için varyant soru üretilemedi."), st["stem"])]))
                continue
            block = [Paragraph(f"<b>{n}.</b> " + escape(s["stem"]), st["stem"])]
            for t in s["statements"] or []:
                block.append(Paragraph(f"<b>{escape(t['key'])}.</b> " + escape(t["text"]), st["stmt"]))
            for f in s["images"]:
                block += [Spacer(1, 3), fit(f), Spacer(1, 2)]
            for o in s["options"]:
                block.append(Paragraph(f"<b>{o['key']})</b>  " + escape(o["text"]), st["opt"]))
            story.append(KeepTogether(block))
        # the next page's running head is set before the break
        story += [Mark(SECTION_TITLES["KBT"] if sec == "TBT" else "CEVAP ANAHTARI"), PageBreak()]

    # answer key
    story.append(Paragraph("CEVAP ANAHTARI", st["h1"]))
    for sec in ("TBT", "KBT"):
        rows = [s for s in slots if s["section"] == sec]
        cells = []
        for s in rows:
            ans = "İptal" if s["cancelled"] else (s["correct_key"] or "–")
            cells.append(Paragraph(f"<b>{s['number']}.</b> {ans}", st["ex"]))
        per = 5
        table_rows = [cells[i:i + per] + [""] * (per - len(cells[i:i + per])) for i in range(0, len(cells), per)]
        t = Table(table_rows, colWidths=[CW / per] * per)
        t.setStyle(TableStyle([("TOPPADDING", (0, 0), (-1, -1), 1.5), ("BOTTOMPADDING", (0, 0), (-1, -1), 1.5),
                               ("LEFTPADDING", (0, 0), (-1, -1), 0)]))
        story += [Paragraph(escape(SECTION_TITLES[sec]), st["ex_h"]), t, Spacer(1, 6)]
    story += [Mark("AÇIKLAMALAR"), PageBreak(), Paragraph("AÇIKLAMALAR", st["h1"])]
    for s in slots:
        if s["cancelled"] or not s["options"]:
            continue
        where = f"{s['section']} {s['number']}"
        meta = " · ".join(x for x in (BRANCH_TITLES.get(s["branch_id"] or ""), s.get("topic")) if x)
        head = f"{where} — Doğru cevap: {s['correct_key']}" + (f"   ({meta})" if meta else "")
        body = [Paragraph(escape(head), st["ex_h"])]
        body.append(Paragraph(escape(s["explanation"] or "(Bu soru için açıklama üretilemedi.)"), st["ex"]))
        if s["key_points"]:
            body.append(Paragraph(escape("Aklında tut: " + " · ".join(s["key_points"])), st["kp"]))
        story.append(KeepTogether(body))
    doc.build(story)
    return missing


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--raw", default=str(HERE / "work" / "questions_raw.jsonl"))
    ap.add_argument("--gen", default=str(HERE / "work" / "gen"))
    ap.add_argument("--figs", default=str(HERE / "work" / "figs"))
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", default=None, help='one exam: "2018" or "2014 ilkbahar" (the year alone also matches a year with two sessions)')
    ap.add_argument("--variants", type=int, default=2, choices=[0, 1, 2, 3, 4])
    a = ap.parse_args()
    try:
        import reportlab  # noqa: F401
    except ImportError:
        sys.exit("pip3 install reportlab  (then run this again)")
    raw = load_jsonl(Path(a.raw))
    explained = {r["id"]: r for r in load_jsonl(Path(a.gen) / "explain.jsonl")}
    generated = {f"{r['source_id']}#{r['target_key']}": r for r in load_jsonl(Path(a.gen) / "new.jsonl")}
    built = 0
    for (year, session), rows in sorted(exams(raw).items(), key=lambda x: (x[0][0], x[0][1] or "")):
        name = label(year, session)
        if a.only and flat(a.only) not in flat(name):
            continue
        folder = Path(a.out) / name
        folder.mkdir(parents=True, exist_ok=True)
        valid = [r for r in rows if not r["cancelled"]]
        for kind in range(0, a.variants + 1):
            slots = slots_of(rows, explained, generated, kind)
            subtitle = "Orijinal Sorular" if kind == 0 else f"Varyant {kind}"
            file = folder / f"{name} - {'Orijinal' if kind == 0 else f'Varyant {kind}'}.pdf"
            missing = build_pdf(file, f"{name} — {subtitle}", name, subtitle, kind, slots, Path(a.figs), year)
            how = {k: sum(1 for s in slots if s["source"] == k) for k in ("orijinal", "yeni", "kaydırma")}
            expl = sum(1 for s in slots if s["explanation"])
            print(f"{file.name}: {len(slots)} yuva, {len(valid)} geçerli soru, açıklama {expl}, "
                  + (f"yeni {how['yeni']}, kaydırma {how['kaydırma']}, boş {missing}" if kind else f"orijinal {how['orijinal']}"))
            built += 1
    if not built:
        sys.exit("no exam matched")
    print(f"{built} PDF -> {a.out}")


if __name__ == "__main__":
    main()
