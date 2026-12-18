"""Offline tests of local.py (the no-API workflow): chunking order, what `accept` keeps, giving up, resuming."""
import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path

import local as L
from test_generate import good_explain, new_for, row


class Local(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        rows = [row(1), row(2, answer="A"), {**row(3), "images": [{"file": "p.png"}]}, row(1, "KBT", answer="E")]
        rows += [{**row(1, year=2017), "session": None}]
        (self.tmp / "questions_raw.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows), encoding="utf-8")
        (self.tmp / "figs").mkdir()
        (self.tmp / "figs" / "p.png").write_bytes(b"x")
        self.saved = (L.WORK, L.RAW, L.FIGS, L.GEN, L.LOCAL)
        L.WORK, L.RAW, L.FIGS, L.GEN, L.LOCAL = self.tmp, self.tmp / "questions_raw.jsonl", self.tmp / "figs", self.tmp / "gen", self.tmp / "local"

    def tearDown(self):
        L.WORK, L.RAW, L.FIGS, L.GEN, L.LOCAL = self.saved

    def call(self, fn, **kw):
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            fn(type("A", (), {"n": 3, "size": None, "exam": None, "stage": None, "out": str(self.tmp / "pdf"), **kw}))
        return buf.getvalue()

    def chunk(self, stage, n=1):
        return json.loads((L.LOCAL / f"{stage}_{n:03d}_in.json").read_text(encoding="utf-8"))

    def test_newest_exam_first_explain_then_new_and_pictures_get_paths(self):
        out = self.call(L.cmd_next)
        self.assertIn("2018 DUS", out)
        self.assertIn("aşama: explain", out)
        items = self.chunk("explain")
        self.assertEqual([i["id"] for i in items], ["2018-tek-TBT-1", "2018-tek-TBT-2", "2018-tek-TBT-3", "2018-tek-KBT-1"])
        pic = next(i for i in items if i["id"].endswith("TBT-3"))
        self.assertTrue(pic["images"][0].endswith("figs/p.png"))
        self.assertIn("(Write", out)

        (L.LOCAL / "explain_001_out.json").write_text(json.dumps([good_explain(i) for i in items]), encoding="utf-8")
        self.assertIn("kabul 4", self.call(L.cmd_accept))
        out = self.call(L.cmd_next)
        self.assertIn("aşama: new", out)
        src = self.chunk("new", 1)
        self.assertEqual([s["id"] for s in src], ["2018-tek-TBT-1", "2018-tek-TBT-2", "2018-tek-KBT-1"])  # no picture source
        self.assertEqual([s["targets"] for s in src], [["D", "E"], ["B", "C"], ["A", "B"]])

        gen = [new_for(s, t) for s in src for t in s["targets"]]
        (L.LOCAL / "new_001_out.json").write_text(json.dumps(gen), encoding="utf-8")
        self.assertIn("yeni soru: kabul 6", self.call(L.cmd_accept))
        out = self.call(L.cmd_next)
        self.assertIn("2017 DUS", out)  # the next exam
        self.assertIn("aşama: explain", out)

    def test_bad_items_are_retried_twice_then_given_up(self):
        self.call(L.cmd_next)
        items = self.chunk("explain")
        out = [good_explain(i) for i in items]
        out[0]["branch_id"] = "yok"
        (L.LOCAL / "explain_001_out.json").write_text(json.dumps(out), encoding="utf-8")
        self.assertIn("kabul 3, red 1", self.call(L.cmd_accept))
        self.call(L.cmd_next)  # cut again: the rejected one is pending
        again = self.chunk("explain", 2)
        self.assertEqual([i["id"] for i in again], ["2018-tek-TBT-1"])
        (L.LOCAL / "explain_002_out.json").write_text("not json at all", encoding="utf-8")
        self.call(L.cmd_accept)
        out = self.call(L.cmd_next)
        self.assertNotIn("2018-tek-TBT-1", json.dumps(self.chunk("new", 1)))  # given up: no explanation, so no new questions
        self.assertIn("(1 vazgeçildi)", self.call(L.cmd_status))

    def test_an_interrupted_chunk_is_cut_again(self):
        self.call(L.cmd_next)  # chunk 001 cut, its output never written (the limit hit)
        self.call(L.cmd_next)
        files = sorted(p.name for p in L.LOCAL.glob("explain_*_in.json"))
        self.assertEqual(len(files), 1)
        self.assertEqual(len(self.chunk("explain", int(files[0].split("_")[1]))), 4)


if __name__ == "__main__":
    unittest.main()
