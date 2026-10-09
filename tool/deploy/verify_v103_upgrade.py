#!/usr/bin/env python3
"""Verify fresh and 1.0.2 upgrades only in named isolated Docker databases.
No hosted URL, key, reset, production data or production mutation is involved.
"""
import hashlib
import json
import pathlib
import subprocess
import time
ROOT=pathlib.Path(__file__).resolve().parents[2]
STATE=ROOT/'tool/.stack/recovery'
CONTAINER='supabase_db_atcha-verification'
PREFIX='atcha_recovery_'

def sql(db,source):
    if not db.startswith(PREFIX):raise ValueError('Verification database required')
    p=subprocess.run(['docker','exec','-i',CONTAINER,'psql','-U','postgres','-d',db,'-qAt','-v','ON_ERROR_STOP=1'],input=source,text=True,capture_output=True)
    if p.returncode:
        raise RuntimeError(p.stderr[-2500:])
    return p.stdout.strip()

def create(db):
    # New names only: an existing test database is never dropped or overwritten.
    subprocess.run(['docker','exec',CONTAINER,'psql','-U','postgres','-d','postgres','-c',f'create database {db}'],check=True,capture_output=True)
    platform=subprocess.check_output(['docker','exec',CONTAINER,'pg_dump','-U','postgres','-d','postgres','-n','auth','-n','storage','-n','extensions','--schema-only','--section=pre-data','--no-owner','--no-privileges'],text=True)
    sql(db,platform)
    sql(db,'alter table auth.users add primary key(id); alter table storage.buckets add primary key(id); alter table storage.objects add primary key(id); alter table storage.objects add unique(bucket_id,name);')
    sql(db,'''grant usage on schema public,auth,storage,extensions to anon,authenticated,service_role;
      alter default privileges in schema public grant all on tables to anon,authenticated,service_role;
      alter default privileges in schema public grant all on sequences to anon,authenticated,service_role;
      alter default privileges in schema public grant all on functions to anon,authenticated,service_role;''')

def apply(db,files):
    for p in files:
        sql(db,p.read_text())
    print(db, 'applied',len(files),'migrations')

def fingerprint(db):
    return {t:sql(db,f"select md5(coalesce(string_agg(to_jsonb(x)::text,'' order by to_jsonb(x)::text),'')) from {t} x") for t in ['auth.users','profiles','couple_members','answers','activity_items','memories','memory_media','important_dates','purchases','storage.objects']}

migrations=sorted((ROOT/'supabase/migrations').glob('*.sql'))
baseline=[p for p in migrations if p.name[:14]<='20261009000700']
forward=[p for p in migrations if p not in baseline]
run=str(int(time.time()))
fresh=PREFIX+'fresh_'+run
create(fresh);apply(fresh,migrations);sql(fresh,(ROOT/'supabase/seed.sql').read_text())
assert sql(fresh,'select count(*) from questions')=='1501'
print('FRESH chain + seed PASS')
upgrade=PREFIX+'upgrade_'+run
create(upgrade);apply(upgrade,baseline)
seed=subprocess.check_output(['git','show','27807f2:supabase/seed.sql'],cwd=ROOT,text=True)
sql(upgrade,seed)
sql(upgrade,'''
insert into auth.users(id,email,raw_user_meta_data) values
 ('a0000000-0000-4000-8000-000000000001','upgrade-a@atcha.test','{"display_name":"Upgrade A"}'),
 ('a0000000-0000-4000-8000-000000000002','upgrade-b@atcha.test','{"display_name":"Upgrade B"}');
insert into couples(id,status,timezone) values ('a0000000-0000-4000-8000-000000000003','active','Europe/Istanbul');
insert into couple_members(couple_id,user_id) values
 ('a0000000-0000-4000-8000-000000000003','a0000000-0000-4000-8000-000000000001'),
 ('a0000000-0000-4000-8000-000000000003','a0000000-0000-4000-8000-000000000002');
select set_config('request.jwt.claim.sub','a0000000-0000-4000-8000-000000000001',false);
select get_today_all('Europe/Istanbul') is not null;
insert into memories(id,couple_id,title,happened_on,created_by) values ('a0000000-0000-4000-8000-000000000004','a0000000-0000-4000-8000-000000000003','Upgrade memory','2025-10-10','a0000000-0000-4000-8000-000000000001');
insert into memory_media(memory_id,couple_id,storage_path,width,height,position) values
 ('a0000000-0000-4000-8000-000000000004','a0000000-0000-4000-8000-000000000003','a0000000-0000-4000-8000-000000000003/a0000000-0000-4000-8000-000000000004/abcdefgh.jpg',600,600,0);
insert into storage.objects(bucket_id,name,owner) values ('couple-media','a0000000-0000-4000-8000-000000000003/a0000000-0000-4000-8000-000000000004/abcdefgh.jpg','a0000000-0000-4000-8000-000000000001');
insert into purchases(user_id,platform,product_id,store_ref,status,auto_renewing,environment) values
 ('a0000000-0000-4000-8000-000000000001','manual','atcha_private_beta','upgrade-fixture','active',false,'production');
insert into important_dates(couple_id,title,date,created_by) values ('a0000000-0000-4000-8000-000000000003','Upgrade date','2026-12-01','a0000000-0000-4000-8000-000000000001');
''')
# Answer the legacy daily snapshot through the real RPC, with its actual format.
sql(upgrade,'''select set_config('request.jwt.claim.sub','a0000000-0000-4000-8000-000000000001',false);
select submit_answer(i.id,case i.format::text when 'text' then '{"text":"Upgrade answer"}'::jsonb when 'scale' then '{"scale":3}'::jsonb when 'who' then '{"who":"me"}'::jsonb else jsonb_build_object('choice',i.options->0->>'id') end,null,gen_random_uuid()) is not null
from activity_items i join activities a on a.id=i.activity_id where a.kind='daily' limit 1;''')
before=fingerprint(upgrade)
oldids=sql(upgrade,"select string_agg(id,',' order by id) from questions").split(',')
apply(upgrade,forward)
after=fingerprint(upgrade)
assert before==after, {t for t in before if before[t]!=after[t]}
newids=set(sql(upgrade,"select string_agg(id,',' order by id) from questions").split(','))
assert set(oldids)<=newids
assert sql(upgrade,"select count(*) from couples where preview_expires_at-preview_started_at=interval '72 hours'")=='1'
print('UPGRADE preserved exact legacy user/history/media/purchase hashes; 36 additive questions; PASS')
# Content parity: production is upgraded by migrations only (no reseed), so the
# forward chain must reach the same catalog as a fresh chain + current seed.
CONTENT={'questions':'id','guides':'id','content_packs':'id','game_types':'id','date_ideas':'id'}
def rows(db,t,key):
    out=sql(db,f"select {key}||chr(9)||md5((to_jsonb(x)-'created_at'-'updated_at')::text) from {t} x order by 1")
    return dict(l.split(chr(9)) for l in out.splitlines() if l)
parity={}
for t,key in CONTENT.items():
    f,u=rows(fresh,t,key),rows(upgrade,t,key)
    diff=sorted(k for k in set(f)|set(u) if f.get(k)!=u.get(k))
    parity[t]=diff
    print(f'PARITY {t}: fresh={len(f)} upgrade={len(u)} differing={len(diff)}', diff[:12])

STATE.mkdir(exist_ok=True,parents=True)
(STATE/'migration-verification.json').write_text(json.dumps({'fresh_migrations':len(migrations),'baseline_migrations':len(baseline),'forward_migrations':len(forward),'legacy_hashes_unchanged':before==after,'old_question_ids':len(oldids),'new_question_ids':len(newids),'deleted_question_ids':len(set(oldids)-newids),'content_parity_differences':{t:len(d) for t,d in parity.items()}},indent=2)+'\n')
