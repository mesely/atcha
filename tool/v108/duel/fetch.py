#!/usr/bin/env python3
"""Fetches candidate duel options from Wikidata (CC0) with labels in the seven
app languages, ranked by number of Wikipedia sitelinks (a popularity proxy).
Writes tool/v108/duel/data/<topic>.json (candidates, hand-selected afterwards).

usage: fetch.py [topic ...]
"""
import json, sys, time, urllib.parse, urllib.request, pathlib

OUT = pathlib.Path(__file__).resolve().parent / 'data'
UA = 'AtchaHS-content/1.0.8 (https://github.com/mesely; slmnylmz2002@gmail.com)'
LANGS = ['tr', 'en', 'es', 'pt-br', 'de', 'fr', 'uk']

# topic -> (SPARQL pattern binding ?item, minimum sitelinks, extra filter)
TOPICS = {
  'film': '?item wdt:P31 wd:Q11424; wdt:P577 ?d. FILTER(YEAR(?d) >= 1975) ?item wdt:P495 ?c. VALUES ?c { wd:Q30 wd:Q145 wd:Q142 wd:Q183 wd:Q159 wd:Q38 wd:Q29 wd:Q17 wd:Q884 }',
  'dizi': '?item wdt:P31 wd:Q5398426; wdt:P580 ?d. FILTER(YEAR(?d) >= 1985)',
  'netflix_dizi': '?item wdt:P31 wd:Q5398426; wdt:P449 wd:Q907311.',
  'sehir': '?item wdt:P31 wd:Q515; wdt:P1082 ?pop. FILTER(?pop > 800000) ?item wdt:P17 ?c. FILTER(?c != wd:Q148)',
  'ulke': '?item wdt:P31 wd:Q6256. FILTER NOT EXISTS { ?item wdt:P576 ?e }',
  'yemek': '?item wdt:P31/wdt:P279* wd:Q746549.',
  'meyve': '?item wdt:P31 wd:Q3314483.',
  'grup': '?item wdt:P31 wd:Q215380; wdt:P571 ?d. FILTER(YEAR(?d) >= 1960)',
  'masa_oyunu': '?item wdt:P31/wdt:P279* wd:Q131436.',
  'spor': '?item wdt:P31 wd:Q31629.',
  'animasyon': '?item wdt:P31 wd:Q202866.',
  'video_oyunu': '?item wdt:P31 wd:Q7889; wdt:P577 ?d. FILTER(YEAR(?d) >= 1985)',
  'yemek2': '?item wdt:P31/wdt:P279* wd:Q2095.',
  'meyve2': '?item wdt:P279* wd:Q3314483.',
  'hayvan2': '?item wdt:P31 wd:Q16521; wdt:P105 wd:Q7432.',
  'hayvan': '?item wdt:P31 wd:Q55983715; wdt:P279* wd:Q729.',
}

MIN = {'animasyon': 50, 'video_oyunu': 50, 'yemek2': 60, 'meyve2': 45, 'hayvan2': 120, 'film': 70, 'dizi': 45, 'sehir': 90, 'ulke': 100, 'yemek': 60, 'meyve': 60, 'grup': 70, 'masa_oyunu': 30, 'spor': 90, 'hayvan': 90, 'netflix_dizi': 0}

def run(topic, limit=160):
    q = f"""SELECT ?item ?links {' '.join('?l_'+l.replace('-', '_') for l in LANGS)} WHERE {{
      {TOPICS[topic]}
      ?item wikibase:sitelinks ?links. FILTER(?links > {MIN.get(topic, 40)})
      {' '.join('OPTIONAL { ?item rdfs:label ?l_'+l.replace('-', '_')+' FILTER(LANG(?l_'+l.replace('-', '_')+') = "'+l+'") }' for l in LANGS)}
    }} ORDER BY DESC(?links) LIMIT {limit}"""
    url = 'https://query.wikidata.org/sparql?' + urllib.parse.urlencode({'query': q, 'format': 'json'})
    req = urllib.request.Request(url, headers={'User-Agent': UA, 'Accept': 'application/sparql-results+json'})
    with urllib.request.urlopen(req, timeout=60) as r:
        data = json.load(r)
    rows = []
    seen = set()
    for b in data['results']['bindings']:
        qid = b['item']['value'].rsplit('/', 1)[1]
        if qid in seen: continue
        seen.add(qid)
        row = {'qid': qid, 'links': int(b['links']['value'])}
        for l in LANGS:
            v = b.get('l_' + l.replace('-', '_'))
            if v: row[l] = v['value']
        rows.append(row)
    (OUT / f'{topic}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0))
    print(topic, len(rows), flush=True)

for t in (sys.argv[1:] or TOPICS):
    try:
        run(t)
    except Exception as e:
        print(t, 'FAILED', e)
    time.sleep(2)
