#!/bin/bash
# usage: save_latest.sh <name> [<name2> ...]
# The newest browser result (a canvas data: URL returned by the page) ->
# art_sources/v109/cast/<name>.png.
T=/Users/selmanyilmaz/.claude/projects/-Users-selmanyilmaz-atcha-run/0a9f1eb3-ce96-430a-87e0-7323485d5b88/tool-results
F=$(ls -t $T/mcp-Claude_Browser-javascript_tool-*.txt | head -1)
D="$(cd "$(dirname "$0")/../../.." && pwd)/art_sources/v109/cast"
mkdir -p "$D"
OUTS=(); for n in "$@"; do OUTS+=("$D/$n.png"); done
python3 "$(dirname "$0")/../../v108/art/save_png.py" "$F" "${OUTS[@]}"
