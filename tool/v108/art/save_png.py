#!/usr/bin/env python3
"""Turns a saved browser tool result holding one or more canvas data: URLs
into PNG files, in order of appearance.
usage: save_png.py <result .txt> <out.png> [<out2.png> ...]"""
import base64, json, re, sys
raw = open(sys.argv[1]).read()
try:
    data = json.loads(raw)
    text = '\n'.join(d.get('text', '') for d in data) if isinstance(data, list) else str(data)
except Exception:
    text = raw
urls = re.findall(r'data:image/(?:png|jpeg|webp);base64,([A-Za-z0-9+/=]+)', text)
# the same image can be echoed twice (stored and returned): keep distinct ones in order
seen, uniq = set(), []
for u in urls:
    if u[:200] + str(len(u)) not in seen:
        seen.add(u[:200] + str(len(u))); uniq.append(u)
outs = sys.argv[2:]
assert len(uniq) >= len(outs), (len(uniq), len(outs))
for u, o in zip(uniq[-len(outs):], outs):
    open(o, 'wb').write(base64.b64decode(u))
    print(o)
