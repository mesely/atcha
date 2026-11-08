#!/usr/bin/env python3
"""Applies the second read of the kept catalogue questions (tool/v120/review/kept_*.tsv).

  apply_kept_review.py <catalog.json> [--min düşük|orta|yüksek]

A finding with a fix turns the old question's verdict into `rewrite` and appends the new wording to
tool/v120/content/<pack>.txt as `v120_rv_<old id>` (same game, pack, tone, depth and construct; replaces=<old id>).
A finding with CUT turns the verdict into `cut`. Idempotent: an id already rewritten by this script is skipped.
Run build_scalpel.py afterwards; it validates every new row and the round sizes.
"""
import csv, glob, json, re, sys
from pathlib import Path

V = Path(__file__).resolve().parent
RANK = {'yüksek': 3, 'orta': 2, 'düşük': 1}
TIER = {'flortoz': 2, 'yakinlik': 3, 'arzu': 3, 'cesur_gece': 3}

cat = json.load(open(sys.argv[1]))
byid = {q['id']: q for q in cat['questions']}
floor = RANK[sys.argv[sys.argv.index('--min') + 1]] if '--min' in sys.argv else 1

verdict_file, verdicts = {}, {}
for f in glob.glob(str(V / 'scalpel/*.tsv')):
    for r in csv.reader(open(f), delimiter='\t'):
        if r:
            verdict_file[r[0]] = f
            verdicts[r[0]] = r

findings = {}
for f in sorted(glob.glob(str(V / 'review/kept_*.tsv'))):
    for r in csv.reader(open(f), delimiter='\t'):
        if len(r) >= 5 and r[0].strip() in byid and RANK.get(r[1].strip(), 0) >= floor:
            findings[r[0].strip()] = (r[2].strip(), r[3].strip(), r[4].strip())

existing = set()
for f in glob.glob(str(V / 'content/*.txt')):
    existing |= set(re.findall(r'^# (v120_\S+)', Path(f).read_text(), re.M))

appended, cut, skipped = {}, 0, []
for qid, (code, problem, fix) in sorted(findings.items()):
    v = verdicts.get(qid)
    if not v or v[1] not in ('keep', 'retag'):
        skipped.append(f'{qid} (verdict {v[1] if v else "none"})')
        continue
    q = byid[qid]
    sets = dict(kv.split('=', 1) for kv in (v[3].split() if len(v) > 3 else []) if '=' in kv)
    code = re.sub(r'\s+', ' ', code) or 'K2'
    if fix.upper().startswith('CUT'):
        v[:] = [qid, 'cut', code, '', f'ikinci okuma: {problem}']
        cut += 1
        continue
    if not fix.startswith('tr: '):
        skipped.append(f'{qid} (malformed fix)')
        continue
    nid = 'v120_rv_' + re.sub(r'[^a-z0-9_]', '_', qid.lower())
    if nid in existing:
        continue
    game = q['gt'] or 'daily'
    pack = q['pack_id']
    tone = q['tone']
    if TIER.get(pack, 0) < 2 and tone == 'flirty':
        tone = 'light'
    if TIER.get(pack, 0) >= 2:
        tone = 'flirty'
    depth = int(sets.get('depth') or q['depth'] or 2)
    if TIER.get(pack, 0) == 3:
        depth = max(depth, 2)
    depth = min(depth, 3 if game == 'merdiven' else 4)
    construct = sets.get('construct') or q['construct']
    keys = [f'pack={pack}', f'tone={tone}', f'depth={depth}', f'construct={construct}', 'te=merak',
            f'fu={q.get("followup_type") or "curiosity"}', f'replaces={qid}']
    if q.get('risk') in ('R0', 'R1'):
        keys.append(f'risk={q["risk"] if depth < 3 else "R1"}')
    n_opts = len(fix[4:].split(' // ')) - 1
    if game == 'daily':
        keys.append(f'pres={q.get("presentation") or "question"}')
        keys.append('fmt=' + ('scale' if q['format'] == 'scale' else 'text' if n_opts == 0 else
                              'binary' if n_opts == 2 and q['format'] == 'binary' else 'choice'))
    elif game == 'predict' and n_opts == 0:
        keys.append('fmt=text')
    elif game == 'predict' and q['format'] == 'binary' and n_opts == 2:
        keys.append('fmt=binary')
    elif game == 'what_would_you_do' and q['format'] == 'binary' and n_opts == 2:
        keys.append('fmt=binary')
    v[:] = [qid, 'rewrite', (v[2] + ' ' + code).strip(), '', f'ikinci okuma: {problem}']
    appended.setdefault(pack, []).append(f'# {nid} {game} ' + ' '.join(keys) + '\n' + fix)

for f in {verdict_file[q] for q in findings if q in verdict_file}:
    rows = [verdicts[r[0]] if r and r[0] in verdicts else r for r in csv.reader(open(f), delimiter='\t')]
    csv.writer(open(f, 'w'), delimiter='\t', lineterminator='\n').writerows(rows)
for pack, items in appended.items():
    p = V / f'content/{pack}.txt'
    p.write_text(p.read_text().rstrip('\n') + '\n\n// ikinci okuma (tut kararı alan eski sorular, 2026-11-08); the @ line resets the block defaults\n@ pack=' + pack + '\n\n' + '\n\n'.join(items) + '\n')
print(f'{len(findings)} findings, {sum(len(x) for x in appended.values())} rewritten, {cut} cut, {len(skipped)} skipped')
for s in skipped:
    print('  skipped', s)
