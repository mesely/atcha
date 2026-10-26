#!/bin/bash
# usage: save_last_n.sh <name1> <name2> ...
# The N newest browser canvas results, oldest first -> art_sources/v109/cast/<name>.png
T=/Users/selmanyilmaz/.claude/projects/-Users-selmanyilmaz-atcha-run/0a9f1eb3-ce96-430a-87e0-7323485d5b88/tool-results
D="$(cd "$(dirname "$0")/../../.." && pwd)/art_sources/v109/cast"
N=$#
FILES=$(ls -t $T/mcp-Claude_Browser-javascript_tool-*.txt | head -$N | sort)
i=1
for f in $FILES; do
  name=${!i}
  python3 "$(dirname "$0")/../../v108/art/save_png.py" "$f" "$D/$name.png"
  i=$((i+1))
done
