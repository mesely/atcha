#!/usr/bin/env python3
"""Turns a saved javascript_tool result (a data: URL from a canvas) into a PNG.
usage: save_png.py <result .txt> <out.png>"""
import base64, json, re, sys
raw = open(sys.argv[1]).read()
try:
    data = json.loads(raw)
    text = data[0]['text'] if isinstance(data, list) else str(data)
except Exception:
    text = raw
m = re.search(r'data:image/(?:png|jpeg|webp);base64,([A-Za-z0-9+/=]+)', text)
open(sys.argv[2], 'wb').write(base64.b64decode(m.group(1)))
print(sys.argv[2])
