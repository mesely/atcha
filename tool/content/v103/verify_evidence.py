"""Verify every evidence source against Crossref (title + first author + year).
Writes tool/content/v103/evidence_verified.json. A source that does not match
is reported and must not be shipped."""
import json, sys, time, urllib.parse, urllib.request, re, pathlib
HERE = pathlib.Path(__file__).parent
SRC = json.loads((HERE / 'evidence_sources.json').read_text())
def norm(s): return re.sub(r'[^a-z0-9]', '', s.lower())
out, bad = {}, []
for s in SRC['sources']:
    q = urllib.parse.quote(s['title'] + ' ' + s['authors'].split(',')[0])
    url = f"https://api.crossref.org/works?query.bibliographic={q}&rows=5&select=DOI,title,author,issued,container-title"
    req = urllib.request.Request(url, headers={'User-Agent': 'atcha-evidence-check (mailto:slmnylmz2002@gmail.com)'})
    for attempt in range(4):
        try:
            items = json.load(urllib.request.urlopen(req, timeout=30))['message']['items']; break
        except Exception:
            time.sleep(3 * (attempt + 1)); items = []
    first = norm(s['authors'].split(',')[0].split()[-1] if ' ' in s['authors'].split(',')[0] else s['authors'].split(',')[0])
    hit = None
    for it in items:
        t = norm((it.get('title') or [''])[0]); fam = norm(((it.get('author') or [{}])[0]).get('family', ''))
        yr = ((it.get('issued') or {}).get('date-parts') or [[None]])[0][0]
        a, b = norm(s['title']), t
        k = min(len(a), len(b), 40)
        # Same title (Crossref may keep the subtitle apart), same first author
        # (Crossref sometimes folds the given name in), online/print year ±1.
        if k >= 20 and a[:k] == b[:k] and fam.endswith(first) and yr and abs(yr - s['year']) <= 1:
            hit = {'doi': it['DOI'], 'venue': (it.get('container-title') or [''])[0], 'crossref_title': it['title'][0]}
            break
    if hit: out[s['id']] = hit
    else: bad.append(s['id'])
    time.sleep(0.3)
(HERE / 'evidence_verified.json').write_text(json.dumps(out, indent=1, ensure_ascii=False) + '\n')
print(f"verified {len(out)}/{len(SRC['sources'])}"); print('UNVERIFIED', bad)
