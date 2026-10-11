"""Validate accepted originals, seed coverage and regenerate exact dimensions."""
import hashlib,json,sys
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tool/content'))
from audit import read
p=ROOT/'tool/assets/unique_primary_v19.json';data=json.loads(p.read_text())
accepted=data['accepted'];missing=[f'{i:02}_{t}' for i in range(1,11) for t in ('red','sun') if f'{i:02}_{t}' not in accepted]
assert not missing,f'Missing accepted originals: {missing}'
assert len({c['key'] for c in data['concepts']})==60
seed=read((ROOT/'supabase/seed.sql').read_text())
assert {c['key'][6:] for c in data['concepts'] if c['key'].startswith('guide:')}=={g['id'] for g in seed['guides']}
assert {c['key'][6:] for c in data['concepts'] if c['key'].startswith('topic:')}<={p['id'] for p in seed['content_packs']}
hashes=set();sizes={}
rejected={r['source_name'] for r in data.get('rejected',[])}
for key,a in accepted.items():
 assert a['source_name'] not in rejected
 f=ROOT/a['file'];digest=hashlib.sha256(f.read_bytes()).hexdigest();assert digest==a['sha256'];assert digest not in hashes;hashes.add(digest)
 size=Image.open(f).size;assert list(size)==a['size'] and a['inspected'];sizes[f'{int(key[:2])}_{key[3:]}']=size
for i in range(1,11):assert sizes[f'{i}_red']==sizes[f'{i}_sun'],f'Theme frame mismatch: {i}'
out="// Generated from visually accepted Gemini originals.\nconst uniquePrimaryCells = <String, (int, int)>{\n"
for i,c in enumerate(data['concepts']):out+=f"  '{c['key']}': ({i//6+1}, {i%6}),\n"
out+='};\n\nconst uniquePrimarySizes = <String, (double, double)>{\n'
for key,(w,h) in sorted(sizes.items(),key=lambda e:(int(e[0].split('_')[0]),e[0])):out+=f"  '{key}': ({w}.0, {h}.0),\n"
out+='};\n'
target=ROOT/'lib/design/art/unique_primary_data.g.dart'
if '--generate' in sys.argv:target.write_text(out)
else:assert target.read_text()==out,'Regenerate primary dimensions'
print('Verified: 20 originals, 60 distinct semantic cells, 44/44 journeys covered; all SHA and source dimensions match.')
