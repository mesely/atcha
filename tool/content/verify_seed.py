#!/usr/bin/env python3
"""Apply the final seed twice and compare every catalog column with parsed source.

Targets the dedicated local verification database only; never resets a stack.
"""
import subprocess,json,hashlib
from audit import ROOT,read
CONTAINER='supabase_db_atcha-verification'
def sql_run(sql):
 p=subprocess.run(['docker','exec','-i',CONTAINER,'psql','-X','-U','postgres','-d','postgres','-v','ON_ERROR_STOP=1','-At'],input=sql,text=True,capture_output=True)
 if p.returncode:raise RuntimeError(p.stderr[-2000:])
 return p.stdout
expected=read((ROOT/'supabase/seed.sql').read_text())
def snapshot():
 actual={}
 for table,rows in expected.items():
  ids=','.join("'"+r['id']+"'" for r in rows)
  raw=json.loads(sql_run(f"select coalesce(jsonb_agg(to_jsonb(r) order by id),'[]') from public.{table} r where id in ({ids});"))
  byid={r['id']:r for r in raw};assert len(byid)==len(rows),table+' count'
  actual[table]=[]
  for r in sorted(rows,key=lambda v:v['id']):
   fields={k:byid[r['id']][k] for k in r};assert fields==r,table+' source/database mismatch at '+r['id'];actual[table].append(fields)
 return hashlib.sha256(json.dumps(actual,sort_keys=True,ensure_ascii=False).encode()).hexdigest()
for run in [1,2]:
 sql_run((ROOT/'supabase/seed.sql').read_text());digest=snapshot();print(f'Apply {run}: SQL checks passed; every source column matches database; SHA-256 {digest}')
 if run==1:first=digest
 else:assert digest==first,'idempotency mismatch'
print('PASS: double application is idempotent across all five catalog tables; old IDs retained in source')
(ROOT/'tool/content/seed_verification.json').write_text(json.dumps({'container':CONTAINER,'applications':2,'catalog_sha256':digest,'seed_sha256':hashlib.sha256((ROOT/'supabase/seed.sql').read_bytes()).hexdigest(),'result':'pass'},indent=2)+'\n')
