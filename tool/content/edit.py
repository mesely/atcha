"""Seed tuple edits preserve section/upsert logic and all existing identifiers."""
import json,re,sys
from pathlib import Path
from audit import ROOT,read
SEED=ROOT/'supabase/seed.sql'
def bi(tr,en): return {'tr':tr,'en':en}
def opts(pairs,ids=None): return [{'id':i,'label':bi(*p)} for i,p in zip(ids or 'abcd',pairs)]
def literal(v):
 if v is None:return 'null'
 if isinstance(v,bool):return str(v).lower()
 if isinstance(v,int):return str(v)
 if isinstance(v,dict) or (isinstance(v,list) and (not v or isinstance(v[0],dict))): return "'"+json.dumps(v,ensure_ascii=False).replace("'","''")+"'::jsonb"
 if isinstance(v,list):return 'array['+', '.join(literal(x) for x in v)+']::text[]'
 return "'"+v.replace("'","''")+"'"
def save_changes(changes):
 sql=SEED.read_text(); replacements=[]
 from gen_seed_fixtures import parse_tuple
 for t,mapping in changes.items():
  for m in re.finditer(rf'insert into public\.{t} \(([^)]*)\) values\s*',sql,re.I):
   cols=[c.strip() for c in m[1].split(',')]; i=m.end()
   while True:
    while sql[i].isspace():i+=1
    if sql[i]!='(':break
    start=i; vals,i=parse_tuple(sql,i)
    if vals[0] in mapping:
     row=dict(zip(cols,vals)); row.update(mapping[vals[0]])
     assert set(mapping[vals[0]])<=set(cols),f'column missing {vals[0]}'
     replacements.append((start,i,'('+', '.join(literal(row[c]) for c in cols)+')'))
    while sql[i].isspace():i+=1
    if sql[i]!=',':break
    i+=1
 for a,b,s in sorted(replacements,reverse=True): sql=sql[:a]+s+sql[b:]
 SEED.write_text(sql)
def append_rows(table,rows):
 if not rows:return
 sql=SEED.read_text(); cols=list(rows[0]); assert all(set(r)==set(cols) for r in rows)
 block='\n-- 2026 Turkish editorial expansion.\ninsert into public.'+table+' ('+', '.join(cols)+') values\n  '+',\n  '.join('('+', '.join(literal(r[c]) for c in cols)+')' for r in rows)+'\non conflict (id) do update set\n  '+', '.join(c+' = excluded.'+c for c in cols if c!='id')+';\n\n'
 pos=sql.index('-- Content integrity checks')
 SEED.write_text(sql[:pos]+block+sql[pos:])
def question(id,pack,game,tr,en,options=None,tone='light',presentation=None,scale=None,follow=None):
 return dict(id=id,pack_id=pack,game_type_id=game,format='scale' if scale else 'binary' if game in ['would_you_rather','this_or_that','red_green'] or presentation=='would_you_rather' else 'who' if game=='who_more' else 'choice' if options else 'text',prompt=bi(tr,en),options=options,scale_labels=scale,tone=tone,daily_rank=int(id[2:]) if game is None else None,is_active=True,presentation=presentation,follow_up=bi(*follow) if follow else None)
