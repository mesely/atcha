import unittest

from dus_lib import options_reorderable, slug, topic_id
from variants import make_variants


def q(key="C", texts=("a", "b", "c", "d", "e")):
    return {
        "stem": "Soru?", "statements": None, "correct_key": key, "branch_id": "anatomi",
        "question_type": "single_choice", "explanation": "Çünkü.",
        "options": [{"key": k, "text": t} for k, t in zip("ABCDE", texts)],
    }


class Variants(unittest.TestCase):
    def test_four_variants_cover_the_four_other_letters(self):
        vs = make_variants(q("C"))
        self.assertEqual([v["correct_key"] for v in vs], ["A", "B", "D", "E"])
        self.assertEqual([v["variant_no"] for v in vs], [1, 2, 3, 4])

    def test_the_right_answer_text_stays_right(self):
        for key in "ABCDE":
            src = q(key)
            right = next(o["text"] for o in src["options"] if o["key"] == key)
            for v in make_variants(src):
                got = next(o["text"] for o in v["options"] if o["key"] == v["correct_key"])
                self.assertEqual(got, right)
                self.assertEqual(sorted(o["text"] for o in v["options"]), sorted(o["text"] for o in src["options"]))
                self.assertEqual([o["key"] for o in v["options"]], list("ABCDE"))

    def test_nothing_else_changes(self):
        v = make_variants(q())[0]
        self.assertEqual((v["stem"], v["explanation"], v["branch_id"]), ("Soru?", "Çünkü.", "anatomi"))
        self.assertEqual(v["origin"], "variant")

    def test_same_input_same_output(self):
        self.assertEqual(make_variants(q()), make_variants(q()))

    def test_hashes_differ(self):
        hashes = {v["content_hash"] for v in make_variants(q())}
        self.assertEqual(len(hashes), 4)

    def test_options_that_refer_to_each_other_get_none(self):
        self.assertEqual(make_variants(q(texts=("x", "y", "A ve B", "z", "Hepsi"))), [])
        self.assertFalse(options_reorderable([{"key": "A", "text": "Yukarıdakilerin hepsi"}]))
        self.assertTrue(options_reorderable([{"key": "A", "text": "I ve II"}]))

    def test_a_four_option_question_gives_three(self):
        src = {**q("A"), "options": [{"key": k, "text": t} for k, t in zip("ABCD", "wxyz")]}
        self.assertEqual([v["correct_key"] for v in make_variants(src)], ["B", "C", "D"])


class Slugs(unittest.TestCase):
    def test_turkish_letters(self):
        self.assertEqual(slug("Çiğneme kasları ve çene eklemi"), "cigneme-kaslari-ve-cene-eklemi")
        self.assertEqual(topic_id("anatomi", "Kranial sinirler"), "anatomi.kranial-sinirler")


if __name__ == "__main__":
    unittest.main()
