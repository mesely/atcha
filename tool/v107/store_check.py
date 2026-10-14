#!/usr/bin/env python3
"""Checks the 1.0.7 store metadata against the stores' limits and the
listing rules, then prints a length table.

usage: store_check.py   (reads docs/release-1.0.7/store/*.json)

Fields (Google Play / App Store):
  title 30 · subtitle 30 (App Store) · short_description 80 (Play) ·
  keywords 100 (App Store, comma-separated, no spaces after commas) ·
  promotional_text 170 (App Store) · full_description 4000 · whats_new 500
"""
import json
import re
import sys
from pathlib import Path

DIR = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / 'docs/release-1.0.7/store'
LIMITS = {'title': 30, 'subtitle': 30, 'short_description': 80, 'keywords': 100,
          'promotional_text': 170, 'full_description': 4000, 'whats_new': 500}
# Claims the listing must never make (any language): science/therapy/score/expert.
BANNED = [r'scientif', r'bilimsel', r'científic', r'wissenschaftlich', r'науков',
          r'%\s*\d|\d\s*%', r'uzman onaylı', r'expert[- ]approved',
          r'compatibility score', r'uyum skoru', r'\bAI\b', r'yapay zek', r'\bIA\b',
          r'\bKI\b', r'\bШІ\b']
# Therapy may only appear in the full description's closing disclaimer
# ("… is not therapy or counselling").
SHORT_ONLY = [r'therap', r'terapi', r'терапі', r'thérap']

problems = []
rows = []
for f in sorted(DIR.glob('*.json')):
    d = json.loads(f.read_text())
    for field, limit in LIMITS.items():
        text = d.get(field, '')
        if not text:
            problems.append(f'{f.stem}: {field} missing')
            continue
        n = len(text)
        if n > limit:
            problems.append(f'{f.stem}: {field} {n} > {limit}')
        for pat in BANNED + ([] if field == 'full_description' else SHORT_ONLY):
            if re.search(pat, text, re.IGNORECASE):
                problems.append(f'{f.stem}: {field} matches banned claim /{pat}/')
        rows.append((f.stem, field, n, limit))
    if ', ' in d.get('keywords', ''):
        problems.append(f'{f.stem}: keywords have spaces after commas')
for r in rows:
    print(f'{r[0]:6} {r[1]:18} {r[2]:5}/{r[3]}')
for p in problems:
    print('PROBLEM', p)
sys.exit(1 if problems else 0)
