#!/bin/bash
# usage: shot.sh <html-path-relative-to-design-v2> <out.png> [width] [height] [scale]
W=${3:-1500}; H=${4:-1000}; SC=${5:-1}
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=$SC --window-size=$W,$H --virtual-time-budget=4000 --screenshot="$2" "http://localhost:8765/docs/release-1.1/design-v2/$1" >/dev/null 2>&1
