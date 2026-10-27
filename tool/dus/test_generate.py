"""Offline tests of generate.py: requests, the money ceiling, the validation of what a model returns, resuming.
No network, no API key: the Anthropic client is replaced by a fake."""
import argparse
import json
import tempfile
import types
import unittest
from pathlib import Path

import generate as g


def row(n, section="TBT", stem=None, statements=None, answer="C", year=2018):
    return {"year": year, "session": None, "kind": "osym_full", "section": section, "number": n, "page": 1,
            "stem": stem or f"Soru {n}: aşağıdaki yapılardan hangisi anatomik olarak doğru bir ilişkiyi gösterir?",
            "statements": statements, "options": [{"key": k, "text": f"Seçenek {k} {n}"} for k in "ABCDE"],
            "answer": answer, "cancelled": False, "has_figure": False, "source_title": "t", "source_url": "u"}


class Fake:
    def __init__(self, answer):
        self.answer, self.reqs, self.messages = answer, [], types.SimpleNamespace(batches=self)

    def create(self, requests):
        self.reqs = requests
        return types.SimpleNamespace(id="batch_1")

    def retrieve(self, _id):
        return types.SimpleNamespace(processing_status="ended",
                                     request_counts=types.SimpleNamespace(processing=0, succeeded=len(self.reqs), errored=0))

    def results(self, _id):
        for r in self.reqs:
            msg = types.SimpleNamespace(stop_reason="end_turn", usage=types.SimpleNamespace(input_tokens=1000, output_tokens=2000),
                                        content=[types.SimpleNamespace(type="text", text=self.answer(r))])
            yield types.SimpleNamespace(custom_id=r["custom_id"], result=types.SimpleNamespace(type="succeeded", message=msg))


def good_explain(item, **over):
    o = {"id": item["id"], "branch_id": "anatomi", "topic": g.TAXONOMY["anatomi"][0], "topic_suggestion": None,
         "question_type": "single_choice", "skill": "recall", "difficulty": 2,
         "explanation": "Bu yapı ilgili yapının embriyolojik kökenini taşıdığı için doğru cevaptır; diğer yapılar farklı kökenlidir.",
         "key_points": ["Köken önemlidir"], "tags": ["anatomi"], "key_doubt": None}
    o.update(over)
    return o


def new_for(src, target, **over):
    o = {"source_id": src["id"], "target_key": target, "stem": "Tamamen farklı bir bilgiyi soran uzun bir yeni soru cümlesi nedir?",
         "statements": None, "options": [{"key": k, "text": f"Yeni seçenek {k} farklı metin {k * 3}"} for k in "ABCDE"],
         "correct_key": target, "explanation": "Doğru cevap bu bilgidir çünkü ilgili yapı bunu belirler; diğer seçenekler yanlıştır.",
         "key_points": ["Bilgi"], "tags": ["anatomi"], "difficulty": 2}
    o.update(over)
    return o


def args_for(tmp, **over):
    a = dict(raw=str(Path(tmp) / "raw.jsonl"), dir=str(Path(tmp) / "gen"), limit=None, group=10, group_new=4, per_source=2, figs=str(Path(tmp) / "figs"),
             model=g.DEFAULT_MODEL, effort=None, max_usd=20.0, poll=0, yes=True, force=False)
    a.update(over)
    return argparse.Namespace(**a)


class Generate(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        rows = [row(1), row(2), row(3, answer="A"), row(4, "KBT", answer="E")]
        Path(self.tmp, "raw.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows), encoding="utf-8")
        self.orig = g.make_client

    def tearDown(self):
        g.make_client = self.orig

    def run_stage(self, stage, answer, **over):
        a = args_for(self.tmp, **over)
        state = g.State(Path(a.dir))
        fake = Fake(answer)
        g.make_client = lambda: fake
        g.cmd_submit(stage, a, state)
        g.cmd_wait(stage, a, state)
        g.cmd_collect(stage, a, state)
        return a, g.State(Path(a.dir)), fake

    def test_explain_accepts_valid_and_rejects_invalid(self):
        def answer(req):
            items = json.loads(req["params"]["messages"][0]["content"])
            out = [good_explain(i) for i in items]
            out[1]["branch_id"] = "yok"          # invalid branch
            out[2]["explanation"] = "C şıkkı doğrudur çünkü bu yapı ilgili köken ile ilişkilidir ve bu yüzden doğru cevap budur."
            return "```json\n" + json.dumps(out) + "\n```"
        a, state, fake = self.run_stage("explain", answer)
        self.assertEqual(len(fake.reqs), 1)
        self.assertEqual(set(state.results("explain")), {"2018-tek-TBT-1", "2018-tek-KBT-4"})
        self.assertEqual(sorted(json.loads((Path(a.dir) / "explain.failed.json").read_text())), ["2018-tek-TBT-2", "2018-tek-TBT-3"])
        self.assertAlmostEqual(state.data["spent_usd"], (1000 * 2 + 2000 * 10) / 1e6 * 0.5, places=4)
        self.assertEqual(state.open_batches("explain"), [])

    def test_the_ceiling_stops_a_submission_before_any_call(self):
        a = args_for(self.tmp, max_usd=0.0001)
        g.make_client = lambda: self.fail("must not call the API")
        with self.assertRaises(SystemExit):
            g.cmd_submit("explain", a, g.State(Path(a.dir)))

    def test_an_open_batch_is_not_submitted_twice(self):
        a = args_for(self.tmp)
        state = g.State(Path(a.dir))
        fake = Fake(lambda r: "[]")
        g.make_client = lambda: fake
        g.cmd_submit("explain", a, state)
        self.assertEqual(len(state.open_batches("explain")), 1)  # main() waits for it instead of submitting again

    def test_new_questions_cover_the_other_letters_and_skips_are_missing(self):
        def explain(req):
            return json.dumps([good_explain(i) for i in json.loads(req["params"]["messages"][0]["content"])])
        self.run_stage("explain", explain)

        def new(req):
            out = []
            for src in json.loads(req["params"]["messages"][0]["content"]):
                self.assertEqual(src["targets"], g.targets_for(src["key"], 2))
                for t in src["targets"]:
                    out.append(new_for(src, t) if t != "B" else {"source_id": src["id"], "target_key": t, "skipped": "emin değilim"})
            return json.dumps(out)
        a, state, _ = self.run_stage("new", new)
        got = state.results("new")
        self.assertTrue(all(not k.endswith("#B") for k in got))
        self.assertIn("2018-tek-TBT-1#D", got)       # key C: the answers of its two new questions go to D and E
        self.assertIn("2018-tek-TBT-1#E", got)
        self.assertNotIn("2018-tek-TBT-1#A", got)
        self.assertEqual(sorted(json.loads((Path(a.dir) / "new.failed.json").read_text())), ["2018-tek-TBT-3#B", "2018-tek-KBT-4#B"][::-1] if False else sorted(["2018-tek-TBT-3#B", "2018-tek-KBT-4#B"]))


class Validation(unittest.TestCase):
    src = row(1)

    def test_new_question_checks(self):
        ok = new_for({"id": "x"}, "B")
        self.assertEqual(g.validate_new(ok, self.src, "single_choice", "Başka bir soru metni burada yazılı"), [])
        self.assertTrue(g.validate_new({**ok, "correct_key": "C"}, self.src, "single_choice", "s"))
        dup = {**ok, "options": [{"key": k, "text": "aynı"} for k in "ABCDE"]}
        self.assertIn("duplicate options", g.validate_new(dup, self.src, "single_choice", "s"))
        hepsi = {**ok, "options": ok["options"][:4] + [{"key": "E", "text": "Hepsi"}]}
        self.assertTrue(any("refers" in e for e in g.validate_new(hepsi, self.src, "single_choice", "s")))
        close = g.validate_new(ok, self.src, "single_choice", ok["stem"])
        self.assertIn("stem too close to the source", close)
        letter = {**ok, "explanation": "Doğru cevap C) seçeneğidir çünkü bu bilgi ilgili yapının temel özelliğidir ve öğrenilmelidir."}
        self.assertTrue(any("letter" in e for e in g.validate_new(letter, self.src, "single_choice", "s")))

    def test_statement_questions_need_statements_and_combining_options(self):
        stm = [{"key": "I", "text": "a b"}, {"key": "II", "text": "c d"}, {"key": "III", "text": "e f"}]
        combos = ["Yalnız I", "Yalnız III", "I ve II", "II ve III", "I, II ve III"]
        ok = new_for({"id": "x"}, "D", statements=stm, options=[{"key": k, "text": c} for k, c in zip("ABCDE", combos)])
        self.assertEqual(g.validate_new(ok, self.src, "statement_combo", "Başka"), [])
        bad = {**ok, "options": [{"key": k, "text": f"Seçenek {k}"} for k in "ABCDE"]}
        self.assertTrue(g.validate_new(bad, self.src, "statement_combo", "Başka"))
        self.assertTrue(g.validate_new({**ok, "statements": None}, self.src, "statement_combo", "Başka"))
        self.assertTrue(g.validate_new(new_for({"id": "x"}, "D", statements=stm), self.src, "single_choice", "Başka"))

    def test_negative_stems_stay_negative(self):
        o = new_for({"id": "x"}, "A")
        self.assertIn("a negative-stem source needs a negative stem", g.validate_new(o, self.src, "negative_stem", "Başka"))
        o2 = {**o, "stem": "Aşağıdakilerden hangisi bu yapının bir özelliği değildir diye sorulan yeni soru nedir?"}
        self.assertEqual(g.validate_new(o2, self.src, "negative_stem", "Başka"), [])

    def test_explain_checks(self):
        item = good_explain({"id": "i"})
        self.assertEqual(g.validate_explain(item, self.src), [])
        self.assertTrue(g.validate_explain({**item, "topic": "uydurma"}, self.src))
        self.assertTrue(g.validate_explain({**item, "difficulty": 9}, self.src))
        self.assertTrue(g.validate_explain({**item, "skill": "x"}, self.src))
        stm = {**self.src, "statements": [{"key": "I", "text": "a"}]}
        self.assertTrue(g.validate_explain(item, stm))  # statements but not statement_combo

    def test_json_extraction(self):
        self.assertEqual(g.extract_json('```json\n[{"a": 1}]\n```'), [{"a": 1}])
        self.assertEqual(g.extract_json('Tamam: [{"a": 1}] bitti'), [{"a": 1}])
        self.assertIsNone(g.extract_json("[{broken"))
        self.assertIsNone(g.extract_json("yok"))

    def test_target_letters_rotate_and_never_repeat_the_original(self):
        self.assertEqual(g.targets_for("A", 2), ["B", "C"])
        self.assertEqual(g.targets_for("E", 2), ["A", "B"])
        self.assertEqual(g.targets_for("C", 4), ["D", "E", "A", "B"])

    def test_pictures_travel_with_the_explain_request(self):
        tmp = Path(tempfile.mkdtemp())
        (tmp / "p.png").write_bytes(b"\x89PNG fake")
        r = {**row(5), "images": [{"file": "p.png"}]}
        content = g.with_pictures("[]", [r], tmp)
        self.assertEqual([b["type"] for b in content], ["text", "image", "text"])
        self.assertEqual(g.with_pictures("[]", [row(1)], tmp), "[]")
        self.assertEqual(g.content_tokens(content), g.est_tokens("Picture of question 2018-tek-TBT-5:") + 1600 + g.est_tokens("[]"))

    def test_the_estimate_matches_the_price_list(self):
        reqs = [("c", ["a", "b"], {"system": "x" * 280, "messages": [{"role": "user", "content": "y" * 280}]})]
        tin, tout, cost = g.estimate("explain", reqs, g.DEFAULT_MODEL)
        self.assertEqual(tout, 2 * g.OUT_PER_ITEM["explain"])
        self.assertAlmostEqual(cost, (tin * 2 + tout * 10) / 1e6 * 0.5, places=6)


class Finalize(unittest.TestCase):
    def test_types_follow_what_the_question_has(self):
        import finalize as f
        plain, withst = row(1), row(2, statements=[{"key": "I", "text": "a"}])
        neg = row(3, stem="Aşağıdakilerden hangisi bu yapının özelliği değildir?")
        for raw, said, want in ((plain, "statement_combo", "single_choice"), (withst, "single_choice", "statement_combo"),
                                (plain, "image_based", "single_choice"), (neg, "image_based", "negative_stem"),
                                (plain, "case_vignette", "case_vignette"), (neg, "negative_stem", "negative_stem")):
            self.assertEqual(f.retype(raw, {"question_type": said}), want, (said, want))
        self.assertEqual(f.retype({**plain, "images": ["x.png"]}, {"question_type": "image_based"}), "image_based")


if __name__ == "__main__":
    unittest.main()
