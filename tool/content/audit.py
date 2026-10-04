#!/usr/bin/env python3
"""Exact seed inventory and editorial change accounting; no database required."""
import sys, re, json, hashlib
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tool/screenshots'))
from gen_seed_fixtures import parse_tuple
TABLES=['game_types','content_packs','questions','guides','date_ideas']
def read(sql):
    out={t:[] for t in TABLES}
    for t in TABLES:
        for m in re.finditer(rf'insert into public\.{t} \(([^)]*)\) values\s*',sql,re.I):
            cols=[c.strip() for c in m[1].split(',')]; i=m.end()
            while True:
                while sql[i].isspace(): i+=1
                if sql[i]!='(': break
                vals,i=parse_tuple(sql,i); row=dict(zip(cols,vals))
                if t=='questions': row.setdefault('presentation','question' if row['game_type_id'] is None else None); row.setdefault('follow_up',None)
                out[t].append(row)
                while sql[i].isspace(): i+=1
                if sql[i]!=',': break
                i+=1
    for t,rows in out.items():
        assert len(rows)==len({r['id'] for r in rows}),f'duplicate IDs in {t}'
    return out
def inventory(data):
    packs={r['id']:r for r in data['content_packs']}; q=[r for r in data['questions'] if r['is_active']]; d=[r for r in q if r['game_type_id'] is None]; g=[r for r in data['guides'] if r['is_active']]; ideas=[r for r in data['date_ideas'] if r['is_active']]
    def counts(rows,key): return dict(sorted(Counter(key(r) for r in rows).items()))
    return dict(active_questions=len(q),inactive_questions=len(data['questions'])-len(q),daily=len(d),today=counts(d,lambda r:r['presentation']),packs=counts(q,lambda r:r['pack_id']),games=counts([r for r in q if r['game_type_id']],lambda r:r['game_type_id']),game_pack=counts([r for r in q if r['game_type_id']],lambda r:r['game_type_id']+' × '+r['pack_id']),tones=counts(q,lambda r:r['tone']),question_access=counts(q,lambda r:'premium' if packs[r['pack_id']]['is_premium'] else 'free'),guides=len(g),guide_categories=counts(g,lambda r:r['category']),guide_access=counts(g,lambda r:'premium' if r['is_premium'] else 'free'),date_ideas=len(ideas),date_tags=dict(sorted(Counter(tag for r in ideas for tag in r['tags']).items())),date_budget=counts(ideas,lambda r:str(r['budget'])),date_access=counts(ideas,lambda r:'premium' if r['is_premium'] else 'free'),long_distance=sum('uzak_mesafe' in r['tags'] for r in ideas),follow_ups=sum(bool(r['follow_up']) for r in q),option_questions=sum(r['options'] is not None for r in q),scale_questions=sum(r['format']=='scale' for r in q))
if __name__=='__main__':
    data=read((ROOT/'supabase/seed.sql').read_text()); print(json.dumps(inventory(data),ensure_ascii=False,indent=2))
