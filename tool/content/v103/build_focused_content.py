"""Rebuild candidate content from reviewed bilingual JSON; no network or deployment."""
import json
import re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
SOURCE=Path(__file__).with_name('focused_packs.json')
PATCHES={'wyr_flortoz_01':'Buluştuğumuzda hangisi daha çekici gelir?', 'wyr_flortoz_02':'Bir buluşmada niyetini nasıl belli etmek daha doğal gelir?', 'wyr_flortoz_05':'Yakınlaşmak için ilk adımı kim atsın istersin?'}
def literal(v):
    if v is None:return 'null'
    if isinstance(v,bool):return 'true' if v else 'false'
    if isinstance(v,(int,float)):return str(v)
    if isinstance(v,(dict,list)):return "'"+json.dumps(v,ensure_ascii=False).replace("'","''")+"'::jsonb"
    return "'"+v.replace("'","''")+"'"
rows=json.loads(SOURCE.read_text())
lines=['-- Candidate: 3 small packs (12 items each) and 4 short evidence-grounded guides.', '-- Stable IDs; existing activities keep their snapshots. No flirty expansion.']
for table,values in rows.items():
    cols=list(values[0])
    lines.append('insert into public.'+table+' ('+', '.join(cols)+') values\n'+',\n'.join('  ('+', '.join(literal(r[k]) for k in cols)+')' for r in values)+'\non conflict (id) do nothing;')
for qid,tr in PATCHES.items():
    lines.append(f"update public.questions set prompt=jsonb_set(prompt,'{{tr}}',{literal(json.dumps(tr,ensure_ascii=False))}::jsonb) where id='{qid}';")
sql='\n\n'.join(lines)+'\n'
(ROOT/'supabase/migrations/20261010001100_focused_content.sql').write_text(sql)
p=ROOT/'supabase/seed.sql'; marker='-- Atcha HS 1.0.3 focused packs and guides'; seed=p.read_text().split(marker)[0]
for qid,tr in PATCHES.items():
    pat=r"(\('"+qid+r"',.*?'\{\"tr\": \")([^\"]*)"
    seed,n=re.subn(pat,lambda m:m[1]+tr,seed,flags=re.S,count=1)
    assert n==1,qid
p.write_text(seed.rstrip()+'\n\n'+marker+'\n'+sql)
print('Built 36 questions, 4 guides and 3 stable-ID Turkish edits.')
