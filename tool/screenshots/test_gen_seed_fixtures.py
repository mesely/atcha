#!/usr/bin/env python3
"""Regression tests for the seed.sql value parser (text[] in particular).

    python3 -m unittest tool/screenshots/test_gen_seed_fixtures.py
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gen_seed_fixtures import (  # noqa: E402
    SEED,
    parse_array_literal,
    parse_tuple,
    parse_value,
    tokenize_values,
)


def value(sql):
    parsed, end = parse_value(sql, 0)
    assert end == len(sql), f'stopped at {end} of {len(sql)}: {sql!r}'
    return parsed


class ScalarValues(unittest.TestCase):
    def test_plain_text(self):
        self.assertEqual(value("'kayin_aile'"), 'kayin_aile')

    def test_doubled_quote_is_an_apostrophe(self):
        self.assertEqual(value("'Atcha''nın sorusu'"), "Atcha'nın sorusu")

    def test_turkish_letters(self):
        self.assertEqual(value("'Çiğdem şöyle: İyi ğün'"), 'Çiğdem şöyle: İyi ğün')

    def test_null_bool_numbers(self):
        self.assertIsNone(value('null'))
        self.assertIs(value('true'), True)
        self.assertIs(value('false'), False)
        self.assertEqual(value('-12'), -12)
        self.assertEqual(value('1.5'), 1.5)

    def test_jsonb(self):
        self.assertEqual(
            value("'{\"tr\": \"Kız''ın\", \"en\": \"x\"}'::jsonb"),
            {'tr': "Kız'ın", 'en': 'x'},
        )

    def test_unterminated_string_is_rejected(self):
        with self.assertRaises(ValueError):
            parse_value("'açık kaldı", 0)


class BraceArrays(unittest.TestCase):
    def test_empty(self):
        self.assertEqual(value("'{}'::text[]"), [])
        self.assertEqual(value("'{ }'::text[]"), [])

    def test_several_entries(self):
        self.assertEqual(value("'{R2,aile,kayin}'::text[]"), ['R2', 'aile', 'kayin'])

    def test_spaces_around_unquoted_entries_are_dropped(self):
        self.assertEqual(value("'{ a , b }'::text[]"), ['a', 'b'])

    def test_quoted_entries_keep_commas_braces_and_spaces(self):
        self.assertEqual(
            value('\'{"bir, iki","{süslü}"," boşluk "}\'::text[]'),
            ['bir, iki', '{süslü}', ' boşluk '],
        )

    def test_punctuation_and_turkish(self):
        self.assertEqual(
            value('\'{"Ne yaparsın?","Evet!",düğün_nişan}\'::text[]'),
            ['Ne yaparsın?', 'Evet!', 'düğün_nişan'],
        )

    def test_backslash_escapes_and_sql_apostrophe(self):
        self.assertEqual(
            value(r"""'{"a\"b","c\\d",Ali''nin}'::text[]"""),
            ['a"b', 'c\\d', "Ali'nin"],
        )

    def test_null_entries(self):
        self.assertEqual(value('\'{a,NULL,null,"NULL"}\'::text[]'), ['a', None, None, 'NULL'])

    def test_malformed_literals_are_rejected(self):
        for bad in ['a,b', '{a,b', 'a,b}', '{a,,b}', '{a,}', '{,a}',
                    '{"a}', '{"a"b}', '{{a},{b}}', '{a"b}', '{a\\}']:
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                parse_array_literal(bad)


class ArrayConstructors(unittest.TestCase):
    def test_entries(self):
        self.assertEqual(
            value("array['evde', 'dusuk_butce', 'yemek']::text[]"),
            ['evde', 'dusuk_butce', 'yemek'],
        )

    def test_entries_with_commas_brackets_apostrophes(self):
        self.assertEqual(
            value("array['bir, iki', 'köşeli ]', 'Ayşe''nin', null]::text[]"),
            ['bir, iki', 'köşeli ]', "Ayşe'nin", None],
        )

    def test_empty_and_uncast(self):
        self.assertEqual(value('array[]::text[]'), [])
        self.assertEqual(value("array['a']"), ['a'])

    def test_malformed_constructors_are_rejected(self):
        for bad in ["array['a',]", "array['a' 'b']", 'array[a]', "array['a'"]:
            with self.subTest(bad=bad), self.assertRaises((ValueError, IndexError)):
                parse_value(bad + '   ', 0)


class Tuples(unittest.TestCase):
    def test_row_with_every_kind_of_value(self):
        sql = ("('kd_01', 'kayin_aile', null, "
               "'{\"tr\": \"Kayınvalide''n\", \"en\": \"x\"}'::jsonb, "
               "'{aile,\"sınır, saygı\"}'::text[], array['R1']::text[], 3, true)")
        row, end = parse_tuple(sql, 0)
        self.assertEqual(end, len(sql))
        self.assertEqual(row, [
            'kd_01', 'kayin_aile', None, {'tr': "Kayınvalide'n", 'en': 'x'},
            ['aile', 'sınır, saygı'], ['R1'], 3, True,
        ])

    def test_missing_separator_is_rejected(self):
        with self.assertRaises(ValueError):
            parse_tuple("('a' 'b')", 0)


class TheSeed(unittest.TestCase):
    """Every text[] in the shipped seed parses to a list of strings."""

    def test_seed_arrays(self):
        sql = SEED.read_text(encoding='utf-8')
        rows = tokenize_values(sql, 'questions')
        self.assertGreater(len(rows), 1000)
        arrays = [v for r in rows for v in r if isinstance(v, list)
                  and all(isinstance(x, str) for x in v)]
        self.assertTrue(arrays)
        ideas = tokenize_values(sql, 'date_ideas')
        for row in ideas:
            self.assertIsInstance(row[3], list, row[0])
            self.assertTrue(all(isinstance(t, str) and t for t in row[3]), row[0])


if __name__ == '__main__':
    unittest.main()
