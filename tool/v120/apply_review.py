#!/usr/bin/env python3
"""Applies an independent reviewer's findings (tool/v120/review/*.tsv) to the new rows of tool/v120/content/*.txt.

  apply_review.py [--min orta]      apply findings at or above a severity (yüksek > orta > düşük; default orta)
Row format: id <TAB> severity <TAB> code <TAB> problem <TAB> fix  (fix = "tr: ..." or CUT)
A fix replaces the item's `tr:` line; CUT removes the item. A removed rewrite turns its old question's verdict
into `cut` (the idea is not replaced). Run build_scalpel.py afterwards: it validates every replacement.
"""
import csv, glob, re, sys
from pathlib import Path

V = Path(__file__).resolve().parent
RANK = {'yüksek': 3, 'orta': 2, 'düşük': 1}
floor = RANK[sys.argv[sys.argv.index('--min') + 1]] if '--min' in sys.argv else 2
fixes = {}
for f in sorted(glob.glob(str(V / 'review/*.tsv'))):
    for r in csv.reader(open(f), delimiter='\t'):
        if len(r) >= 5 and r[0].startswith('v120_') and RANK.get(r[1].strip(), 0) >= floor:
            fixes[r[0].strip()] = r[4].strip()
done, cut_old = set(), []
for f in sorted(glob.glob(str(V / 'content/*.txt'))):
    lines = Path(f).read_text().split('\n')
    out, i, changed = [], 0, False
    while i < len(lines):
        l = lines[i]
        m = re.match(r'^# (v120_\S+)', l)
        if m and m.group(1) in fixes:
            qid, fix = m.group(1), fixes[m.group(1)]
            nxt = lines[i + 1] if i + 1 < len(lines) else ''
            if fix.upper().startswith('CUT'):
                rep = re.search(r'replaces=(\S+)', l)
                if rep:
                    cut_old += rep.group(1).split(',')
                i += 2
                done.add(qid)
                changed = True
                continue
            if fix.startswith('tr: ') and nxt.startswith('tr: '):
                out += [l, fix]
                i += 2
                done.add(qid)
                changed = True
                continue
        out.append(l)
        i += 1
    if changed:
        Path(f).write_text('\n'.join(out))
for old in cut_old:
    for f in glob.glob(str(V / 'scalpel/*.tsv')):
        rows = list(csv.reader(open(f), delimiter='\t'))
        hit = False
        for r in rows:
            if r and r[0] == old and r[1] == 'rewrite':
                r[1], r[4] = 'cut', (r[4] if len(r) > 4 else '') + ' (incelemede yeni hâli de çıktı)'
                hit = True
        if hit:
            csv.writer(open(f, 'w'), delimiter='\t', lineterminator='\n').writerows(rows)
print(f'{len(fixes)} findings at or above the floor, {len(done)} applied, {len(cut_old)} old rewrites now cut')
missing = sorted(set(fixes) - done)
if missing:
    print('not applied (unknown id or malformed fix):', ', '.join(missing))
