"""Tests of make_pdfs.py: what a variant slot is made of, and that the PDFs build (needs reportlab)."""
import json
import tempfile
import unittest
from pathlib import Path

import make_pdfs as m

try:
    import reportlab  # noqa: F401
    HAVE_REPORTLAB = True
except ImportError:
    HAVE_REPORTLAB = False


def row(section, n, answer="C", cancelled=False, images=None, options=None, stem=None):
    return {"year": 2018, "session": None, "kind": "osym_full", "section": section, "number": n, "page": 1,
            "stem": stem or f"{section} {n}. soru: aşağıdaki yapılardan hangisi doğrudur?", "statements": None,
            "options": options or [{"key": k, "text": f"Yapı {k} ({section}{n})"} for k in "ABCDE"],
            "answer": None if cancelled else answer, "cancelled": cancelled, "images": images or [],
            "source_title": "t", "source_url": "u"}


def expl(i):
    return {"id": i, "branch_id": "anatomi", "topic": "Kranial sinirler", "explanation": "Kısa açıklama metni burada.",
            "key_points": ["nokta"]}


def new_q(source_id, target):
    opts = [{"key": k, "text": f"Yeni {k}"} for k in "ABCDE"]
    return {"source_id": source_id, "target_key": target, "stem": "Yeni bir soru metni nedir?", "statements": None,
            "options": opts, "correct_key": target, "explanation": "Yeni açıklama.", "key_points": ["k"], "tags": ["t"], "difficulty": 2}


class Slots(unittest.TestCase):
    rows = [row("TBT", 1), row("TBT", 2, cancelled=True), row("TBT", 3, answer="A"),
            row("KBT", 1, options=[{"key": "A", "text": "A ve B"}, {"key": "B", "text": "Hepsi"}, {"key": "C", "text": "x"},
                                   {"key": "D", "text": "y"}, {"key": "E", "text": "z"}]),
            row("KBT", 2, images=[{"file": "f.png"}], options=[{"key": k, "text": k} for k in "ABCDE"])]
    explained = {"2018-tek-TBT-1": expl("2018-tek-TBT-1"), "2018-tek-TBT-3": expl("2018-tek-TBT-3")}
    generated = {"2018-tek-TBT-1#D": new_q("2018-tek-TBT-1", "D")}  # TBT 1 has key C: variant 1 goes to D, variant 2 to E

    def test_variant_sources_and_letters(self):
        v1 = {(s["section"], s["number"]): s for s in m.slots_of(self.rows, self.explained, self.generated, 1)}
        v2 = {(s["section"], s["number"]): s for s in m.slots_of(self.rows, self.explained, self.generated, 2)}
        self.assertEqual((v1[("TBT", 1)]["source"], v1[("TBT", 1)]["correct_key"]), ("yeni", "D"))
        self.assertEqual((v2[("TBT", 1)]["source"], v2[("TBT", 1)]["correct_key"]), ("kaydırma", "E"))  # no new one: moved
        self.assertTrue(v1[("TBT", 2)]["cancelled"] and not v1[("TBT", 2)]["options"])
        self.assertEqual(v1[("TBT", 3)]["correct_key"], "B")   # key A: B then C
        self.assertEqual(v2[("TBT", 3)]["correct_key"], "C")
        moved = v1[("TBT", 3)]
        original_correct = "Yapı A (TBT3)"
        self.assertEqual(next(o["text"] for o in moved["options"] if o["key"] == "B"), original_correct)
        self.assertEqual(moved["explanation"], "Kısa açıklama metni burada.")
        # options that refer to each other, or letters of a picture, cannot move: the slot stays empty
        self.assertEqual(v1[("KBT", 1)]["options"], [])
        self.assertEqual(v1[("KBT", 2)]["options"], [])

    def test_the_original_keeps_everything(self):
        o = {(s["section"], s["number"]): s for s in m.slots_of(self.rows, self.explained, self.generated, 0)}
        self.assertEqual(o[("KBT", 2)]["images"], ["f.png"])
        self.assertEqual(o[("TBT", 3)]["correct_key"], "A")
        self.assertTrue(o[("TBT", 2)]["cancelled"])

    def test_labels(self):
        self.assertEqual(m.label(2018, None), "2018 DUS")
        self.assertEqual(m.label(2014, "ilkbahar"), "2014 DUS İlkbahar")


@unittest.skipUnless(HAVE_REPORTLAB, "reportlab not installed")
class Build(unittest.TestCase):
    def test_three_pdfs_per_exam(self):
        tmp = Path(tempfile.mkdtemp())
        raw = tmp / "raw.jsonl"
        raw.write_text("".join(json.dumps(r) + "\n" for r in Slots.rows), encoding="utf-8")
        gen = tmp / "gen"
        gen.mkdir()
        (gen / "explain.jsonl").write_text("".join(json.dumps(e) + "\n" for e in Slots.explained.values()), encoding="utf-8")
        (gen / "new.jsonl").write_text(json.dumps(new_q("2018-tek-TBT-1", "D")) + "\n", encoding="utf-8")
        import sys
        argv = sys.argv
        sys.argv = ["make_pdfs", "--raw", str(raw), "--gen", str(gen), "--figs", str(tmp), "--out", str(tmp / "out")]
        try:
            m.main()
        finally:
            sys.argv = argv
        files = sorted((tmp / "out" / "2018 DUS").glob("*.pdf"))
        self.assertEqual([f.name for f in files], ["2018 DUS - Orijinal.pdf", "2018 DUS - Varyant 1.pdf", "2018 DUS - Varyant 2.pdf"])
        for f in files:
            self.assertTrue(f.read_bytes().startswith(b"%PDF") and f.stat().st_size > 4000, f.name)


if __name__ == "__main__":
    unittest.main()
