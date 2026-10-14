#!/bin/bash
# usage: save_latest.sh <name> [<name2> ...]  — newest browser result -> art_sources/v108/<name>.png (in order)
T=/Users/selmanyilmaz/.claude/projects/-Users-selmanyilmaz-atcha-run/434a5914-5bfc-42f9-a32c-8e1b4318b6e4/tool-results
F=$(ls -t $T/mcp-Claude_Browser-*.txt | head -1)
D="$(cd "$(dirname "$0")/../../.." && pwd)/art_sources/v108"
OUTS=(); for n in "$@"; do OUTS+=("$D/$n.png"); done
python3 "$(dirname "$0")/save_png.py" "$F" "${OUTS[@]}"
