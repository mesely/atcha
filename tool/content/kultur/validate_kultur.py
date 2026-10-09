#!/usr/bin/env python3
"""Validates the Turkish culture pack sources (tool/content/kultur/<pack>.json).

Checks every rule of BRIEF.md that a machine can check: ids, the exact
per-pack distribution, format/option shapes (the same ones the database and
tool/content/validate.py enforce), bilingual text, banned words, the "A / B?"
calque, length limits, risk/metadata vocabularies, daily items being R0/R1,
and near-duplicates against the live catalog and inside the pack.

It checks what ships: the pack sources with the editor fixes of
critic_*.json and the risk overrides applied (build_content.load_culture),
so a fix can never slip a rule. Pass --raw to check the sources alone.

Usage: python3 tool/content/kultur/validate_kultur.py [--raw] [existing_prompts.json]
Exit 1 with a list of problems; prints a summary on success.
"""
import difflib
import json
import re
import sys
import unicodedata
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
PACKS = {
    'kayin_aile': 'ka', 'sinirlar': 'sn', 'bizim_evde': 'be',
    'dugun_nisan': 'dn', 'gelenek_degerler': 'gd', 'para_hayat': 'ph',
}
DISTRIBUTION = {
    ('daily', 'text', 'question'): 6, ('daily', 'text', 'conversation'): 2,
    ('daily', 'choice', 'question'): 6, ('daily', 'scale', 'check_in'): 4,
    ('daily', 'binary', 'would_you_rather'): 2,
    'predict': 14, 'this_or_that': 14, 'who_more': 10, 'what_would_you_do': 14, 'red_green': 8,
}
TYPE_ABBR = {None: 'd', 'predict': 'pr', 'this_or_that': 'tot', 'who_more': 'who',
             'what_would_you_do': 'wwyd', 'red_green': 'rg'}
CONSTRUCTS = {'curiosity', 'self_disclosure', 'responsiveness', 'capitalization', 'appreciation',
              'self_expansion', 'empathic_accuracy', 'repair', 'shared_meaning', 'family_boundaries',
              'play', 'sexual_communication'}
BANNED = re.compile(r'(toksik|narsist|manip[uü]latif|red flag|kan[ıi]tlanm[ıi]ş|%|\bherşey\b|\bşuan\b|\bbirşey\b)', re.I)
RED_GREEN = [{'id': 'red', 'label': {'tr': 'Kırmızı bayrak', 'en': 'Red flag'}},
             {'id': 'green', 'label': {'tr': 'Yeşil bayrak', 'en': 'Green flag'}}]


def norm(s):
    s = unicodedata.normalize('NFC', s).lower()
    return re.sub(r'[^\w\s]', '', s).strip()


def bilingual(obj, where, problems):
    if not (isinstance(obj, dict) and set(obj) == {'tr', 'en'}
            and all(isinstance(obj[k], str) and obj[k].strip() for k in ('tr', 'en'))):
        problems.append(f'{where}: needs non-empty tr and en')
        return False
    for lang in ('tr', 'en'):
        foreign = sorted({ch for ch in obj[lang] if ch.isalpha() and not unicodedata.name(ch, '').startswith('LATIN')})
        if foreign:
            problems.append(f'{where}: non-Latin letters {foreign} in {lang}')
    if '̇' in obj['tr']:
        problems.append(f'{where}: dotted-i artifact')
    if BANNED.search(obj['tr']):
        problems.append(f'{where}: banned word in "{obj["tr"]}"')
    return True


def check_item(pack, abbr, r, problems):
    rid = r.get('id', '?')
    w = f'{pack}/{rid}'
    if not re.fullmatch(r'[a-z0-9_]{2,60}', rid):
        problems.append(f'{w}: bad id')
    game, fmt, pres = r.get('game_type_id'), r.get('format'), r.get('presentation')
    if not rid.startswith(f'k_{abbr}_{TYPE_ABBR.get(game, "?")}_'):
        problems.append(f'{w}: id prefix should be k_{abbr}_{TYPE_ABBR.get(game, "?")}_')
    if r.get('tone') not in ('light', 'deep'):
        problems.append(f'{w}: tone must be light or deep')
    if not bilingual(r.get('prompt'), w + '.prompt', problems):
        return None
    tr = r['prompt']['tr']
    if len(tr) > 140:
        problems.append(f'{w}: prompt longer than 140 ({len(tr)})')
    if re.search(r'\S\s*/\s*\S.*\?$', tr):
        problems.append(f'{w}: "A / B?" calque')
    opts, scale = r.get('options'), r.get('scale_labels')
    if fmt in ('choice', 'binary'):
        if not isinstance(opts, list):
            problems.append(f'{w}: options required')
            opts = []
        n = len(opts)
        if fmt == 'binary' and n != 2 or fmt == 'choice' and not 2 <= n <= 4:
            problems.append(f'{w}: option count {n}')
        ids = [o.get('id') for o in opts]
        if len(set(ids)) != len(ids):
            problems.append(f'{w}: duplicate option ids')
        for i, o in enumerate(opts):
            if bilingual(o.get('label'), f'{w}.options[{i}]', problems) and len(o['label']['tr']) > 48:
                problems.append(f'{w}: option {o.get("id")} longer than 48')
        if len({o['label']['tr'] for o in opts if isinstance(o.get('label'), dict)}) != n:
            problems.append(f'{w}: duplicate option labels')
        if scale is not None:
            problems.append(f'{w}: scale_labels must be null')
    else:
        if opts is not None:
            problems.append(f'{w}: options must be null for {fmt}')
        if fmt == 'scale':
            if not (isinstance(scale, dict) and set(scale) == {'min', 'max'}):
                problems.append(f'{w}: scale_labels min/max required')
            else:
                for k in ('min', 'max'):
                    bilingual(scale[k], f'{w}.scale_labels.{k}', problems)
        elif scale is not None:
            problems.append(f'{w}: scale_labels must be null')
    if fmt not in ('text', 'choice', 'binary', 'scale', 'who'):
        problems.append(f'{w}: bad format {fmt}')

    if game is None:
        key = ('daily', fmt, pres)
        if key not in DISTRIBUTION:
            problems.append(f'{w}: daily format/presentation {fmt}/{pres} not in the plan')
        if pres == 'conversation' and r.get('tone') != 'deep':
            problems.append(f'{w}: conversation must be deep')
        if pres == 'would_you_rather' and {o['id'] for o in opts or []} != {'a', 'b'}:
            problems.append(f'{w}: would_you_rather ids a/b')
        if r.get('risk') not in ('R0', 'R1'):
            problems.append(f'{w}: daily items must be R0/R1')
    else:
        key = game
        if pres is not None:
            problems.append(f'{w}: presentation must be null for games')
        if game == 'who_more' and (fmt != 'who' or not tr.startswith('Hangimiz')):
            problems.append(f'{w}: who_more is format who and starts with "Hangimiz"')
        if game == 'this_or_that':
            if fmt != 'binary' or {o['id'] for o in opts or []} != {'a', 'b'}:
                problems.append(f'{w}: this_or_that binary a/b')
            if not re.search(r'\b(mı|mi|mu|mü)\b.*\b(mı|mi|mu|mü)\?$', tr):
                problems.append(f'{w}: this_or_that should read "A mı, B mi?"')
        if game == 'red_green' and (fmt != 'binary' or opts != RED_GREEN):
            problems.append(f'{w}: red_green needs the fixed red/green options')
        if game == 'what_would_you_do':
            if fmt != 'choice' or not 3 <= len(opts or []) <= 4:
                problems.append(f'{w}: what_would_you_do choice with 3-4 options')
            if not tr.lower().endswith('ne yaparsın?'):
                problems.append(f'{w}: what_would_you_do ends with "Ne yaparsın?"')
        if game == 'predict' and fmt not in ('text', 'choice', 'scale'):
            problems.append(f'{w}: predict format text/choice/scale')
    if r.get('risk') not in ('R0', 'R1', 'R2'):
        problems.append(f'{w}: risk must be R0-R2')
    if r.get('construct') not in CONSTRUCTS:
        problems.append(f'{w}: construct {r.get("construct")}')
    if not (isinstance(r.get('depth'), int) and 1 <= r['depth'] <= 5):
        problems.append(f'{w}: depth 1-5')
    if not isinstance(r.get('cultural_tags'), list):
        problems.append(f'{w}: cultural_tags list')
    return key


def main():
    problems, summary, seen = [], {}, {}
    args = [a for a in sys.argv[1:] if a != '--raw']
    existing = [norm(p) for p in json.load(open(args[0]))] if args else []
    sources = {}
    for pack in PACKS:
        path = HERE / f'{pack}.json'
        if path.exists():
            sources[pack] = json.load(open(path))
        else:
            problems.append(f'{pack}: missing {path.name}')
    if '--raw' not in sys.argv and len(sources) == len(PACKS):
        sys.path.insert(0, str(HERE))
        from build_content import load_culture
        items, _ = load_culture()
        sources = {pack: [{k: v for k, v in r.items() if k != 'pack_id'} for r in items.values() if r['pack_id'] == pack]
                   for pack in PACKS}
    for pack, abbr in PACKS.items():
        if pack not in sources:
            continue
        rows = sources[pack]
        counts = Counter()
        for r in rows:
            key = check_item(pack, abbr, r, problems)
            if key is not None:
                counts[key] += 1
            rid = r.get('id')
            if rid in seen:
                problems.append(f'{pack}/{rid}: duplicate id (also {seen[rid]})')
            seen[rid] = pack
        for key, n in DISTRIBUTION.items():
            if counts[key] != n:
                problems.append(f'{pack}: {key} has {counts[key]}, plan {n}')
        if len(rows) != 80:
            problems.append(f'{pack}: {len(rows)} items, plan 80')
        summary[pack] = {'items': len(rows), 'risk': dict(Counter(r.get('risk') for r in rows))}
    # Near duplicates: against the live catalog and across the new packs.
    prompts = []
    for rows in sources.values():
        prompts += [(r['id'], norm(r['prompt']['tr'])) for r in rows
                    if isinstance(r.get('prompt'), dict) and r['prompt'].get('tr')]
    for i, (rid, p) in enumerate(prompts):
        for old in existing:
            if p == old or difflib.SequenceMatcher(None, p, old).ratio() > 0.9:
                problems.append(f'{rid}: near-duplicate of a live question')
                break
        for rid2, q in prompts[i + 1:]:
            if p == q or difflib.SequenceMatcher(None, p, q).ratio() > 0.9:
                problems.append(f'{rid}: near-duplicate of {rid2}')
    if problems:
        print('\n'.join(problems))
        print(f'FAIL: {len(problems)} problems')
        sys.exit(1)
    print(json.dumps({'packs': summary, 'total': sum(v['items'] for v in summary.values())}, ensure_ascii=False))
    print('PASS')


if __name__ == '__main__':
    main()
