#!/usr/bin/env python3
"""Resolves item names to Wikidata entities (CC0): labels in the seven app
languages, a short description and the number of Wikipedia editions.

usage: resolve.py names.json out.json
names.json = {"list_id": [["English search text", "description must contain"], ...]}
"""
import json, sys, time, urllib.parse, urllib.request

UA = 'AtchaHS-content/1.0.8 (https://github.com/mesely; slmnylmz2002@gmail.com)'
LANGS = ['tr', 'en', 'es', 'pt-br', 'de', 'fr', 'uk']
FETCH = LANGS + ['mul']

def get(params):
    url = 'https://www.wikidata.org/w/api.php?' + urllib.parse.urlencode({**params, 'format': 'json'})
    for i in range(3):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': UA}), timeout=40) as r:
                return json.load(r)
        except Exception as e:
            time.sleep(2)
    raise SystemExit('wikidata unreachable')

def resolve(text, must):
    res = get({'action': 'wbsearchentities', 'search': text, 'language': 'en', 'limit': 10, 'type': 'item'})['search']
    alts = [m for m in must.lower().split('|') if m]
    for r in res:
        d = (r.get('description') or '').lower()
        if not alts or any(a in d for a in alts):
            return r
    return None

names = json.load(open(sys.argv[1]))
out = {}
for lst, items in names.items():
    out[lst] = []
    for text, must in items:
        r = resolve(text, must)
        if not r:
            print('NOT FOUND', lst, text); continue
        e = get({'action': 'wbgetentities', 'ids': r['id'], 'props': 'labels|sitelinks|claims',
                 'languages': '|'.join(FETCH)})['entities'][r['id']]
        labels = {l: e['labels'][l]['value'] for l in FETCH if l in e.get('labels', {})}
        links = len([k for k in e.get('sitelinks', {}) if k.endswith('wiki') and k not in ('commonswiki', 'specieswiki', 'metawiki', 'wikidatawiki')])
        years = []
        for prop in ('P577', 'P580'):
            for c in e.get('claims', {}).get(prop, []):
                try:
                    years.append(int(c['mainsnak']['datavalue']['value']['time'][1:5]))
                except Exception:
                    pass
        out[lst].append({'qid': r['id'], 'year': min(years) if years else None, 'search': text, 'desc': r.get('description'), 'links': links, 'labels': labels})
        print(lst, r['id'], labels.get('en'), '|', (r.get('description') or '')[:50], links, 'missing:', [l for l in LANGS if l not in labels and 'mul' not in labels], flush=True)
        time.sleep(0.3)
json.dump(out, open(sys.argv[2], 'w'), ensure_ascii=False, indent=1)
