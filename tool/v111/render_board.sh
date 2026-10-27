#!/bin/bash
# Renders every frame of the Atölye board to /tmp/atolye_board/<key>.png (780 x 1688).
# Needs Chrome and a server rooted at the repo:  python3 -m http.server 8765 --directory .
cd "$(dirname "$0")/../.."
mkdir -p /tmp/atolye_board
for k in $(grep -o "fr('[a-z0-9-]*'" docs/release-1.1/design-v2/src/build_board.py | sed "s/fr('//; s/'//"); do
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars \
    --user-data-dir=/tmp/chrome-shot --force-device-scale-factor=2 --window-size=390,844 --virtual-time-budget=3000 \
    --screenshot="/tmp/atolye_board/$k.png" \
    "http://localhost:8765/docs/release-1.1/design-v2/ATCHA_1.1_DESIGN_BOARD.html?only=$k" >/dev/null 2>&1
done
ls /tmp/atolye_board | wc -l
