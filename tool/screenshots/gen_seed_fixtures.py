#!/usr/bin/env python3
"""Generates test/fakes/seed_content.dart from supabase/seed.sql.

The screenshot harness (screens_test/) and any widget test can then show the
real curated corpus instead of invented copy: the game families and packs as
`play_catalog` would list them, a selection of daily and game questions, and
every date idea.

    python3 tool/screenshots/gen_seed_fixtures.py

Re-run it after the seed changes; the output is committed.
"""

from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SEED = ROOT / 'supabase' / 'seed.sql'
OUT = ROOT / 'test' / 'fakes' / 'seed_content.dart'

# Questions copied into the Dart file (the full corpus is ~430 rows; the
# harness needs a realistic handful per surface).
QUESTION_PREFIXES = (
    [f'd_{i:03d}' for i in range(1, 31)]
    + [f'pr_romantik_{i:02d}' for i in range(1, 6)]
    + [f'pr_eglenceli_{i:02d}' for i in range(1, 6)]
    + [f'who_romantik_{i:02d}' for i in range(1, 6)]
    + [f'wyr_romantik_{i:02d}' for i in range(1, 6)]
    + [f'tot_eglenceli_{i:02d}' for i in range(1, 9)]
    + [f'wwyd_eglenceli_{i:02d}' for i in range(1, 6)]
    + [f'rg_romantik_{i:02d}' for i in range(1, 6)]
    + [f'gs_romantik_{i:02d}' for i in range(1, 6)]
)


def tokenize_values(sql: str, table: str) -> list[list[object]]:
    """Rows of every `insert into public.<table> (...) values ...;`."""
    rows: list[list[object]] = []
    pattern = re.compile(
        rf'insert into public\.{table} \([^)]*\) values\s*', re.IGNORECASE
    )
    for m in pattern.finditer(sql):
        i = m.end()
        while True:
            while sql[i].isspace():
                i += 1
            if sql[i] != '(':
                break
            row, i = parse_tuple(sql, i)
            rows.append(row)
            while sql[i].isspace():
                i += 1
            if sql[i] == ',':
                i += 1
                continue
            break
    return rows


def parse_tuple(sql: str, i: int) -> tuple[list[object], int]:
    assert sql[i] == '('
    i += 1
    values: list[object] = []
    while True:
        while sql[i].isspace():
            i += 1
        value, i = parse_value(sql, i)
        values.append(value)
        while sql[i].isspace():
            i += 1
        if sql[i] == ',':
            i += 1
            continue
        if sql[i] == ')':
            return values, i + 1
        raise ValueError(f'unexpected {sql[i:i + 40]!r}')


def parse_string(sql: str, i: int) -> tuple[str, int]:
    """A standard SQL string literal ('' is a quote) starting at sql[i]."""
    assert sql[i] == "'"
    j = i + 1
    out = []
    while True:
        if j >= len(sql):
            raise ValueError(f'unterminated string at {sql[i:i + 40]!r}')
        if sql[j] == "'":
            if sql.startswith("''", j):
                out.append("'")
                j += 2
                continue
            return ''.join(out), j + 1
        out.append(sql[j])
        j += 1


def parse_array_literal(text: str) -> list[str | None]:
    """A one-dimensional PostgreSQL array literal such as '{a,"b, c",NULL}'.

    Follows the array input rules: elements are separated by commas,
    double quotes protect commas, braces and spaces, a backslash escapes the
    next character inside or outside quotes, an unquoted NULL is a null and
    whitespace around unquoted elements is dropped. Nested arrays and
    anything malformed raise ValueError.
    """
    s = text.strip()
    if len(s) < 2 or s[0] != '{' or s[-1] != '}':
        raise ValueError(f'not an array literal: {text!r}')
    body = s[1:-1]
    if not body.strip():
        return []
    items: list[str | None] = []
    i, n = 0, len(body)
    while True:
        while i < n and body[i].isspace():
            i += 1
        out: list[str] = []
        quoted = False
        if i < n and body[i] == '"':
            quoted = True
            i += 1
            while True:
                if i >= n:
                    raise ValueError(f'unterminated quote in {text!r}')
                c = body[i]
                if c == '\\':
                    if i + 1 >= n:
                        raise ValueError(f'dangling backslash in {text!r}')
                    out.append(body[i + 1])
                    i += 2
                elif c == '"':
                    i += 1
                    break
                else:
                    out.append(c)
                    i += 1
            while i < n and body[i].isspace():
                i += 1
        else:
            while i < n and body[i] != ',':
                c = body[i]
                if c in '{}"':
                    raise ValueError(f'unexpected {c!r} in {text!r}')
                if c == '\\':
                    if i + 1 >= n:
                        raise ValueError(f'dangling backslash in {text!r}')
                    out.append(body[i + 1])
                    i += 2
                    continue
                out.append(c)
                i += 1
        element = ''.join(out)
        if not quoted:
            element = element.strip()
            if not element:
                raise ValueError(f'empty element in {text!r}')
        items.append(None if not quoted and element.upper() == 'NULL' else element)
        if i >= n:
            return items
        if body[i] != ',':
            raise ValueError(f'expected , in {text!r} at {body[i:i + 20]!r}')
        i += 1


def parse_value(sql: str, i: int) -> tuple[object, int]:
    if sql[i] == "'":
        text, j = parse_string(sql, i)
        if sql.startswith('::jsonb', j):
            return json.loads(text), j + len('::jsonb')
        if sql.startswith('::text[]', j):
            return parse_array_literal(text), j + len('::text[]')
        return text, j
    if sql.startswith('array[', i):
        # array['a', 'b']::text[]: SQL literals (or null) separated by commas.
        j = i + len('array[')
        items: list[object] = []
        while True:
            while sql[j].isspace():
                j += 1
            if sql[j] == ']' and not items:
                j += 1
                break
            if sql[j] == "'":
                item, j = parse_string(sql, j)
            elif sql.startswith('null', j):
                item, j = None, j + len('null')
            else:
                raise ValueError(f'unsupported array element {sql[j:j + 40]!r}')
            items.append(item)
            while sql[j].isspace():
                j += 1
            if sql[j] == ',':
                j += 1
                continue
            if sql[j] == ']':
                j += 1
                break
            raise ValueError(f'unexpected {sql[j:j + 40]!r} in array')
        if sql.startswith('::text[]', j):
            j += len('::text[]')
        return items, j
    m = re.match(r'(null|true|false|-?\d+(?:\.\d+)?)', sql[i:])
    if not m:
        raise ValueError(f'cannot parse {sql[i:i + 40]!r}')
    tok = m.group(1)
    value: object
    if tok == 'null':
        value = None
    elif tok == 'true':
        value = True
    elif tok == 'false':
        value = False
    elif '.' in tok:
        value = float(tok)
    else:
        value = int(tok)
    return value, i + len(tok)


def dart(value: object, indent: int = 0) -> str:
    """A Dart const literal for a JSON-like value."""
    pad = '  ' * indent
    if value is None:
        return 'null'
    if value is True:
        return 'true'
    if value is False:
        return 'false'
    if isinstance(value, (int, float)):
        return repr(value)
    if isinstance(value, str):
        escaped = (
            value.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$')
        )
        return f"'{escaped}'"
    if isinstance(value, list):
        if not value:
            return '[]'
        inner = ',\n'.join(f'{pad}  {dart(v, indent + 1)}' for v in value)
        return f'[\n{inner},\n{pad}]'
    if isinstance(value, dict):
        if not value:
            return '{}'
        inner = ',\n'.join(
            f'{pad}  {dart(k)}: {dart(v, indent + 1)}' for k, v in value.items()
        )
        return f'{{\n{inner},\n{pad}}}'
    raise TypeError(type(value))


def main() -> int:
    sql = SEED.read_text(encoding='utf-8')

    game_types = [
        dict(
            id=r[0], title=r[1], subtitle=r[2], mode=r[3], round_size=r[4],
            sort_order=r[5], category=r[7] if len(r)>7 else 'game',
        )
        for r in tokenize_values(sql, 'game_types')
        if r[6]
    ]
    packs = {
        r[0]: dict(
            id=r[0], title=r[1], description=r[2], tone=r[3],
            is_premium=r[4], sort_order=r[5],
        )
        for r in tokenize_values(sql, 'content_packs')
        if r[6]
    }
    questions = [
        dict(
            id=r[0], pack_id=r[1], game_type_id=r[2], format=r[3],
            prompt=r[4], options=r[5], scale_labels=r[6], tone=r[7],
        )
        for r in tokenize_values(sql, 'questions')
        if r[9]
    ]
    ideas = [
        dict(
            id=r[0], title=r[1], body=r[2], tags=r[3], budget=r[4],
            is_premium=r[5],
        )
        for r in tokenize_values(sql, 'date_ideas')
        if r[7]
    ]

    # Pack question counts per game family, as play_catalog computes them.
    counts: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
    for q in questions:
        if q['game_type_id']:
            counts[q['game_type_id']][q['pack_id']] += 1
    catalog_games = []
    for g in sorted(game_types, key=lambda g: g['sort_order']):
        game_packs = [
            {
                'id': p['id'],
                'title': p['title'],
                'description': p['description'],
                'tone': p['tone'],
                'is_premium': p['is_premium'],
                'question_count': counts[g['id']][p['id']],
            }
            for p in sorted(packs.values(), key=lambda p: p['sort_order'])
            if counts[g['id']].get(p['id'])
        ]
        catalog_games.append(
            {
                'id': g['id'],
                'title': g['title'],
                'subtitle': g['subtitle'],
                'mode': g['mode'],
                'round_size': g['round_size'],
                'category': g['category'],
                'packs': game_packs,
            }
        )

    by_id = {q['id']: q for q in questions}
    missing = [i for i in QUESTION_PREFIXES if i not in by_id]
    if missing:
        print(f'missing questions: {missing}', file=sys.stderr)
        return 1
    selected = {i: by_id[i] for i in QUESTION_PREFIXES}

    pack_titles = {p['id']: p['title'] for p in packs.values()}
    game_titles = {g['id']: g['title'] for g in game_types}

    body = f"""// GENERATED by tool/screenshots/gen_seed_fixtures.py from
// supabase/seed.sql. Do not edit by hand; re-run the script instead.

/// The curated Turkish corpus, as raw JSON rows shaped like the RPCs return
/// them, for screen renders and widget tests.
abstract final class SeedContent {{
  /// Every active game family with its packs and per-family question
  /// counts (`play_catalog` without `locked`, which depends on premium).
  /// Flirty packs are included; callers drop them unless both opted in.
  static const List<Map<String, Object?>> catalogGames = {dart(catalog_games, 1)};

  /// Pack titles by id (`content_packs.title`).
  static const Map<String, Map<String, Object?>> packTitles = {dart(pack_titles, 1)};

  /// Game family titles by id (`game_types.title`).
  static const Map<String, Map<String, Object?>> gameTitles = {dart(game_titles, 1)};

  /// A selection of questions by id: the first 30 of the daily pool and
  /// five (this_or_that: eight) per game family.
  static const Map<String, Map<String, Object?>> questions = {dart(selected, 1)};

  /// Every active date idea, in catalog order; `is_premium` marks the ones
  /// only premium couples can read.
  static const List<Map<String, Object?>> dateIdeas = {dart(ideas, 1)};
}}
"""
    OUT.write_text(body, encoding='utf-8')
    dart_bin = shutil.which('dart') or '/opt/flutter/bin/dart'
    if Path(dart_bin).exists():
        subprocess.run([dart_bin, 'format', str(OUT)], check=False,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print(
        f'wrote {OUT.relative_to(ROOT)}: {len(catalog_games)} games, '
        f'{len(selected)} questions, {len(ideas)} date ideas'
    )
    return 0


if __name__ == '__main__':
    sys.exit(main())
