#!/usr/bin/env python3
"""Derive final report and exhaustive review ledger from frozen before + final seed."""
import json,hashlib
from collections import Counter
from audit import ROOT,read,inventory
before=json.loads((ROOT/'tool/content/before.json').read_text());after=read((ROOT/'supabase/seed.sql').read_text()); prior=json.loads((ROOT/'tool/content/editorial_decisions.json').read_text());decisions={(r['table'],r['id']):r for r in prior};ledger=[]
for t,rows in before.items():
 now={r['id']:r for r in after[t]}
 for old in rows:
  new=now[old['id']];d=decisions[t,old['id']].copy()
  changed=[k for k in old if old[k]!=new[k]]
  if not new['is_active']:d['classification']='D'
  elif not changed:d['classification']='A'
  elif d['classification']=='A':d['classification']='C';d['reason']='Independent critic or final format review: '+', '.join(changed)+'.'
  d['changed_fields']=changed;ledger.append(d)
(ROOT/'tool/content/editorial_decisions_final.json').write_text(json.dumps(ledger,ensure_ascii=False,indent=2)+'\n')
cls={(r['table'],r['id']):r['classification'] for r in ledger}
final=inventory(after);(ROOT/'tool/content/content_audit_after.json').write_text(json.dumps(final,ensure_ascii=False,indent=2)+'\n')
# Categories overlap. Cohort columns use BEFORE membership; final uses current membership.
def category(label,t,pred=lambda r:True,component=None):
 old=[r for r in before[t] if r['is_active'] and pred(r)];new=[r for r in after[t] if r['is_active'] and pred(r)]; allnow={r['id']:r for r in after[t]};oldids={r['id'] for r in before[t]};c=Counter()
 for r in old:
  z=allnow[r['id']]
  if not z['is_active']:c['D']+=1
  elif component:
   if r[component]==z[component]:c['A']+=1
   else:c['C']+=1
  else:c[cls[t,r['id']]]+=1
 added=sum(r['id'] not in oldids for r in new)
 if component:added+=sum(r['id'] in oldids and not next(v for v in before[t] if v['id']==r['id'])[component] for r in new)
 return dict(category=label,before=len(old),rewritten=c['C'],light_edits=c['B'],left_unchanged=c['A'],retired=c['D'],newly_added=added,final_active_total=len(new))
report=[category('Questions total','questions'),category('Daily total','questions',lambda r:r['game_type_id'] is None)]
for p in ['question','prediction','would_you_rather','check_in','tiny_challenge','memory_prompt','conversation']:report.append(category('Today '+p.replace('_',' '),'questions',lambda r,p=p:r['game_type_id'] is None and r['presentation']==p))
names={'predict':'Predict / Beni Ne Kadar Tanıyorsun','who_more':'Hangimiz Daha','would_you_rather':'Hangisini Seçerdin','this_or_that':'Bu mu O mu','what_would_you_do':'Sen Olsan Ne Yapardın','red_green':'Red Flag / Green Flag','guess':'Tahmin Et'}
for g,name in names.items():report.append(category(name,'questions',lambda r,g=g:r['game_type_id']==g))
for p in before['content_packs']:report.append(category('Pack: '+p['title']['tr'],'questions',lambda r,id=p['id']:r['pack_id']==id))
for tone in ['light','deep','flirty']:report.append(category(tone+' tone','questions',lambda r,t=tone:r['tone']==t))
packpremium={r['id']:r['is_premium'] for r in before['content_packs']}
for premium in [False,True]:report.append(category(('Premium' if premium else 'Free')+' questions','questions',lambda r,p=premium:packpremium[r['pack_id']]==p))
report.append(category('Guides total','guides'))
for cat in sorted({r['category'] for r in before['guides']}):report.append(category('Guides: '+cat,'guides',lambda r,c=cat:r['category']==c))
for premium in [False,True]:report.append(category(('Premium' if premium else 'Free')+' guides','guides',lambda r,p=premium:r['is_premium']==p))
report.append(category('Date Ideas total','date_ideas'))
for b,name in [(0,'Free date ideas (budget 0)'),(1,'Low-budget date ideas'),(2,'Mid-budget date ideas')]:report.append(category(name,'date_ideas',lambda r,b=b:r['budget']==b))
report.append(category('Long-distance date ideas','date_ideas',lambda r:'uzak_mesafe' in r['tags']))
for premium in [False,True]:report.append(category(('Premium' if premium else 'Free-access')+' date ideas','date_ideas',lambda r,p=premium:r['is_premium']==p))
report.append(category('Follow-ups','questions',lambda r:bool(r['follow_up']),component='follow_up'))
report.append(category('Option-based questions','questions',lambda r:r['options'] is not None))
report.append(category('Scale questions','questions',lambda r:r['format']=='scale'))
total={k:sum(category('',t)[k] for t in ['questions','guides','date_ideas']) for k in ['before','rewritten','light_edits','left_unchanged','retired','newly_added','final_active_total']}
total['edited']=total['rewritten']+total['light_edits'];total['net_growth']=total['final_active_total']-total['before'];total['net_growth_percent']=round(100*total['net_growth']/total['before'],2)
assert total['before']==total['rewritten']+total['light_edits']+total['left_unchanged']+total['retired']
assert total['final_active_total']==total['before']-total['retired']+total['newly_added']
out={'seed_sha256':hashlib.sha256((ROOT/'supabase/seed.sql').read_bytes()).hexdigest(),'overall':total,'categories':report}
(ROOT/'tool/content/content_refresh_report.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n')
md=['# Exact before/after content counts — 4 October 2026','','Generated by `python3 tool/content/report.py`; source rows and classifications are checked by ID, never estimated.','','Overall includes questions + guides + date ideas. Follow-ups, guide steps and catalog metadata are not added again. Category rows overlap. Pack and tone rows count questions. “Free date ideas” means budget 0, while “Free-access” describes the paywall. Before-cohort editing columns use the item’s original category; final totals use current categories. One existing question (d_130) moved from light to deep to match the conversation contract.','','| Category | Before | Rewritten | Light edits | Left unchanged | Retired | Newly added | Final active total |','|---|---:|---:|---:|---:|---:|---:|---:|']
for r in report:md.append('| '+' | '.join(str(v) for v in r.values())+' |')
md+=['','## Overall','',f"OLD ACTIVE CONTENT: **{total['before']}**",f"UNCHANGED: **{total['left_unchanged']}**",f"EDITED: **{total['edited']}** ({total['rewritten']} rewrites, {total['light_edits']} light edits)",f"RETIRED: **{total['retired']}**",f"NEW CONTENT ADDED: **{total['newly_added']}**",f"FINAL ACTIVE CONTENT: **{total['final_active_total']}**",f"NET GROWTH: **+{total['net_growth']} (+{total['net_growth_percent']}%)**",'',f"Final catalog: {final['active_questions']} active questions / {final['inactive_questions']} retired questions, {final['guides']} guides, {final['date_ideas']} date ideas, {final['follow_ups']} follow-ups.",'','The companion JSON inventories every game × pack and date tag. Final review ledger also includes all 16 pack descriptions and seven game labels; those do not inflate the primary-content total.']
(ROOT/'docs/content-refresh-2026-counts.md').write_text('\n'.join(md)+'\n');print(json.dumps(total,ensure_ascii=False,indent=2))
