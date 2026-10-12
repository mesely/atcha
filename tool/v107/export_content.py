#!/usr/bin/env python3
"""Exports active question content for translation (core and full tiers)."""
import json
import subprocess
import sys
from pathlib import Path

S = Path(__file__).parent
OUT = S / 'cx'
OUT.mkdir(exist_ok=True)

TR_PACKS = ('bizim_evde', 'dugun_nisan', 'gelenek_degerler')
TR_TAGS = ('bayram', 'kiz_isteme', 'memleket', 'nikah')
CORE_PACKS = {
    'predict': ['eglenceli', 'romantik', 'derin', 'iletisim'],
    'kac_kalp': ['kayin_aile', 'sinirlar', 'iletisim', 'romantik', 'derin', 'eglenceli'],
    'hizli_tur': ['eglenceli', 'romantik'],
    'who_more': ['eglenceli', 'romantik', 'iletisim'],
    'this_or_that': ['eglenceli', 'romantik', 'derin'],
    'red_green': ['iletisim', 'romantik', 'eglenceli'],
    'sirala': ['romantik', 'eglenceli', 'derin'],
    'what_would_you_do': ['sinirlar', 'iletisim', 'eglenceli'],
}

sql = """select coalesce(jsonb_agg(to_jsonb(q) order by q.game_type_id nulls first, q.daily_rank nulls last, q.pack_id, q.id), '[]')
from (select id, pack_id, game_type_id, format, daily_rank, prompt, options, scale_labels, prompt_other,
             follow_up, cultural_tags from questions where is_active) q"""
raw = subprocess.run(['supabase', 'db', 'query', '--linked', '-o', 'json', sql],
                     capture_output=True, text=True).stdout
i = raw.index('{')
obj, _ = json.JSONDecoder().raw_decode(raw[i:])
rows = list(obj['rows'][0].values())[0]
if isinstance(rows, str):
    rows = json.loads(rows)


def tr_only(q):
    return q['pack_id'] in TR_PACKS or bool(set(q['cultural_tags'] or []) & set(TR_TAGS))


def line(q):
    def both(m):
        if not m:
            return ''
        tr, en = m.get('tr', ''), m.get('en')
        return tr if not en else f'{tr} ‖ {en}'
    parts = [q['id'], q['format'], q['game_type_id'] or 'daily', 'P: ' + both(q['prompt'])]
    if q['options']:
        parts.append('O: ' + ' ¦ '.join(both(o['label']) for o in q['options']))
    if q['prompt_other']:
        parts.append('PO: ' + both(q['prompt_other']))
    if q['follow_up']:
        parts.append('FU: ' + both(q['follow_up']))
    sl = q['scale_labels']
    if sl and isinstance(sl, dict) and 'min' in sl:
        parts.append('SL: ' + both(sl['min']) + ' … ' + both(sl['max']))
    if q['cultural_tags']:
        parts.append('TAGS: ' + ','.join(q['cultural_tags']))
    return ' | '.join(parts)


glob_rows = [q for q in rows if not tr_only(q)]
daily = [q for q in glob_rows if q['game_type_id'] is None]
core_ids = {q['id'] for q in daily[:150]}
for g, packs in CORE_PACKS.items():
    core_ids |= {q['id'] for q in glob_rows if q['game_type_id'] == g and q['pack_id'] in packs}
core = [q for q in glob_rows if q['id'] in core_ids]
full = [q for q in glob_rows if q['id'] not in core_ids]
(S / 'content_rows.json').write_text(json.dumps(rows, ensure_ascii=False))


def batches(items, prefix, size):
    for k in range(0, len(items), size):
        (OUT / f'{prefix}_{k // size:02d}.txt').write_text('\n'.join(line(q) for q in items[k:k + size]))
    return (len(items) + size - 1) // size


print('rows', len(rows), 'global', len(glob_rows), 'core', len(core), 'full', len(full),
      'tr_only', len(rows) - len(glob_rows))
print('core batches', batches(core, 'core', 40), 'full batches', batches(full, 'full', 60))
