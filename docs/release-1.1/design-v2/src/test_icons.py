import sys
sys.path.insert(0,'.')
from icons import ICONS, icon
css=open('atolye.css').read()
rows=[]
for n in ICONS:
    rows.append(f'<div style="display:flex;flex-direction:column;align-items:center;gap:8px;width:96px"><div style="display:flex;gap:10px;color:#FFEFE4">{icon(n,34)}{icon(n,34,color="#2a0915",blob=True,blob_color="#F4B94B")}</div><div style="font:500 11px Inter;color:#cdb">{n}</div></div>')
html=f'<!doctype html><meta charset=utf-8><style>{css}\nbody{{background:#3B0F24;padding:30px}}</style><body><div style="display:flex;flex-wrap:wrap;gap:22px">{"".join(rows)}</div>'
open('../test_icons.html','w').write(html)
print(len(ICONS))
