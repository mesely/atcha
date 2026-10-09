#!/usr/bin/env python3
"""Data-level invariants for the Turkish-first catalog; complementary to SQL checks."""
import json,re,unicodedata
from collections import Counter,defaultdict
from audit import ROOT,read,inventory
ART=set('coffee tea breakfast cooking pizza dessert wine picnic sunset stars moon beach mountain forest bike walk train car map museum theatre film music dance book letter camera plant candle boardgame puzzle sport bath videocall gift balloon sparkles home tent flower palette market'.split())
TAGS=set('evde disarida ucretsiz dusuk_butce orta_butce romantik eglenceli yemek kultur uzak_mesafe spontane kisa'.split())
def localized(obj,path):
 if isinstance(obj,dict):
  if 'tr' in obj or 'en' in obj:
   assert set(obj)=={'tr','en'},path
   assert all(isinstance(obj[k],str) and obj[k].strip() for k in ['tr','en']),path
   assert '\u0307' not in obj['tr'],path+' dotted-i artifact'
   assert not re.search(r'\b(herşey|şuan|birşey|hiçbirşey|napıyon|gelcem)\b',obj['tr'],re.I),path+' spelling'
  else:
   for k,v in obj.items():localized(v,path+'.'+k)
 elif isinstance(obj,list):
  for i,v in enumerate(obj):localized(v,path+f'[{i}]')
def format_ok(r,path,guide=False):
 f=r['format']; o=r.get('options');s=r.get('scale_labels')
 if f in ['choice','binary']:
  assert isinstance(o,list) and (len(o)==2 if f=='binary' else 2<=len(o)<= (6 if guide else 4)),path+' options length'
  ids=[v['id'] for v in o];assert len(ids)==len(set(ids)),path+' option IDs'
  assert len({v['label']['tr'] for v in o})==len(o),path+' duplicate option labels'
  assert s is None,path
 else:assert o is None,path+' unexpected options'
 if f=='scale':assert s and set(s)=={'min','max'},path+' scale endpoints'
 elif f not in ['choice','binary']:assert s is None,path
 assert f in ['choice','binary','text','scale','who'],path+' format'
def main():
 data=read((ROOT/'supabase/seed.sql').read_text());old=json.loads((ROOT/'tool/content/before.json').read_text());packs={r['id']:r for r in data['content_packs']};games={r['id']:r for r in data['game_types']};pairs=Counter();daily=Counter(); seen={}
 for t,rows in data.items():
  oldids={r['id'] for r in old[t]};assert oldids<={r['id'] for r in rows},t+' removed old ID'
  for r in rows:
   assert re.fullmatch('[a-z0-9_]{2,60}',r['id']),r['id']
   localized(r,t+'.'+r['id'])
   if 'art' in r:assert r['art'] in ART,r['id']+' art'
 for r in data['questions']:
  id=r['id'];assert r['pack_id'] in packs,id;assert r['tone'] in ['light','deep','flirty'],id; format_ok(r,id)
  game=r['game_type_id'];p=r['presentation']
  if game:
   assert game in games and p is None and r['daily_rank'] is None,id
   if game=='who_more':assert r['format']=='who' and r['prompt']['tr'].startswith(('Hangimiz','Bir ')),id
   if game in ['this_or_that','would_you_rather','red_green']:assert r['format']=='binary',id
   if game=='red_green':assert {o['id'] for o in r['options']}=={'red','green'},id
   elif r['format']=='binary':assert {o['id'] for o in r['options']}=={'a','b'},id
   if game=='what_would_you_do':assert r['format']=='choice' and 3<=len(r['options'])<=4 and r['prompt']['tr'].lower().endswith('ne yaparsın?'),id
   if r['is_active']:pairs[game,r['pack_id']]+=1
  else:
   assert r['daily_rank'] is not None and p in ['question','prediction','would_you_rather','check_in','tiny_challenge','memory_prompt','conversation'],id
   if p=='check_in':assert r['format']=='scale',id
   if p=='prediction':assert r['format'] in ['choice','scale','text'],id
   if p=='would_you_rather':assert r['format']=='binary' and {o['id'] for o in r['options']}=={'a','b'},id
   if p in ['memory_prompt','tiny_challenge','conversation']:assert r['format']=='text',id
   if p=='tiny_challenge':assert 'Sonra yaz:' in r['prompt']['tr'] and r['prompt']['tr'].startswith(('Bugün','Bu akşam','Bugünkü')),id
   if p=='conversation':assert r['tone']=='deep',id
   if r['is_active'] and not packs[r['pack_id']]['is_premium'] and r['tone']!='flirty':daily[p]+=1
   if r['daily_rank']<=14:assert r['is_active'] and not packs[r['pack_id']]['is_premium'] and r['tone']!='flirty' and p not in ['conversation','tiny_challenge'],id
  if packs[r['pack_id']]['tone']=='flirty':assert r['tone']=='flirty',id+' bypasses tone gate'
  if r['is_active']:
   key=json.dumps([r['prompt']['tr'],r['options'],r['scale_labels']],ensure_ascii=False,sort_keys=True)
   assert key not in seen,(id,seen.get(key),'exact duplicate complete item')
   seen[key]=id
 assert all(n>=games[g]['round_size'] for (g,p),n in pairs.items()),'partial playable pair'
 assert len(daily)==7 and min(daily.values())>=30,dict(daily)
 for r in data['guides']:
  id=r['id'];assert r['pack_id'] in packs and r['category'] in ['conversation','appreciation','communication','trust','repair','ritual'],id
  assert 5<=r['minutes']<=15 and 3<=len(r['steps'])<=7,id
  answers=0
  for s in r['steps']:
   assert s['kind'] in ['read','together','answer'],id
   if s['kind']=='answer':answers+=1;format_ok(s,id,True)
   else:assert 'body' in s,id
   if 'timer_seconds' in s:assert 10<=s['timer_seconds']<=900,id
  assert 1<=answers<=4,id
  if packs[r['pack_id']]['tone']=='flirty':assert r['tone']=='flirty',id
 for r in data['date_ideas']:
  assert set(r['tags'])<=TAGS and 0<=r['budget']<=2 and 5<=r['minutes']<=1440,r['id']
  assert ['ucretsiz','dusuk_butce','orta_butce'][r['budget']] in r['tags'],r['id']+' budget/tag mismatch'
 print('PASS: all catalog IDs, old-ID preservation, bilingual shapes, formats, nested options, rounds, Today coverage, guide steps, tone gates, art and date facets')
 print(json.dumps(inventory(data),ensure_ascii=False,indent=2))
if __name__=='__main__':main()
