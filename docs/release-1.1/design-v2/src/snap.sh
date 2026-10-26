#!/bin/bash
# usage: snap.sh key1 key2 ...   -> /tmp/dv2shots/<key>.png (390x844 @2x), then a contact sheet
cd "$(dirname "$0")/.."
for k in "$@"; do
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1.5 --window-size=390,844 --virtual-time-budget=3000 --screenshot="/tmp/dv2shots/$k.png" "http://localhost:8765/docs/release-1.1/design-v2/ATCHA_1.1_DESIGN_BOARD.html?only=$k" >/dev/null 2>&1
done
python3 - "$@" <<'PY'
import sys
from PIL import Image
ks=sys.argv[1:]
ims=[Image.open(f'/tmp/dv2shots/{k}.png').convert('RGB') for k in ks]
w,h=ims[0].size
sheet=Image.new('RGB',(w*len(ims)+10*(len(ims)-1),h),(20,6,12))
for i,im in enumerate(ims): sheet.paste(im,(i*(w+10),0))
sheet.save('/tmp/dv2shots/sheet.png')
print(sheet.size)
PY
