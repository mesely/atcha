#!/usr/bin/env python3
"""Facts for the Tahmin lists from Wikidata (CC0) and Netflix's open Top 10
data, written to tool/v108/weekly/data/*.json.   usage: fetch_lists.py"""
import csv, io, json, pathlib, sys, time, urllib.parse, urllib.request

OUT = pathlib.Path(__file__).resolve().parent / 'data'
OUT.mkdir(exist_ok=True)
UA = 'AtchaHS-content/1.0.8 (https://github.com/mesely; slmnylmz2002@gmail.com)'
LANGS = ['tr', 'en', 'es', 'pt-br', 'de', 'fr', 'uk']

def sparql(q):
    url = 'https://query.wikidata.org/sparql?' + urllib.parse.urlencode({'query': q, 'format': 'json'})
    req = urllib.request.Request(url, headers={'User-Agent': UA, 'Accept': 'application/sparql-results+json'})
    with urllib.request.urlopen(req, timeout=90) as r:
        return json.load(r)['results']['bindings']

def ranked(name, cls, prop, extra='', limit=40, desc=True):
    labels = ' '.join('OPTIONAL { ?item rdfs:label ?l_%s FILTER(LANG(?l_%s) = "%s") }' % (l.replace('-', '_'), l.replace('-', '_'), l) for l in LANGS)
    q = f"""SELECT ?item ?v {' '.join('?l_'+l.replace('-', '_') for l in LANGS)} WHERE {{
      ?item wdt:P31 {cls}; wdt:{prop} ?v. {extra} {labels} }} ORDER BY {'DESC' if desc else 'ASC'}(?v) LIMIT {limit}"""
    rows, seen = [], set()
    for b in sparql(q):
        qid = b['item']['value'].rsplit('/', 1)[1]
        if qid in seen: continue
        seen.add(qid)
        row = {'qid': qid, 'value': float(b['v']['value'])}
        for l in LANGS:
            v = b.get('l_' + l.replace('-', '_'))
            if v: row[l] = v['value']
        rows.append(row)
    (OUT / f'{name}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0))
    print(name, len(rows), flush=True)
    time.sleep(2)

ranked('peaks', 'wd:Q8502', 'P2044', 'FILTER(?v > 8000)')
ranked('countries_area', 'wd:Q3624078', 'P2046', 'FILTER NOT EXISTS { ?item wdt:P576 ?e }')
ranked('rivers', 'wd:Q4022', 'P2043')
ranked('islands', 'wd:Q23442', 'P2046')
ranked('buildings', 'wd:Q11303', 'P2048', 'FILTER NOT EXISTS { ?item wdt:P576 ?e } ?item wdt:P571 ?inc. FILTER(YEAR(?inc) <= 2025)')

# Netflix Tudum open data: most-popular.tsv (accessed for this release).
req = urllib.request.Request('https://www.netflix.com/tudum/top10/data/most-popular.tsv', headers={'User-Agent': UA})
text = urllib.request.urlopen(req, timeout=60).read().decode('utf-8')
(OUT / 'netflix_most_popular.tsv').write_text(text)
print('netflix', len(text.splitlines()))
