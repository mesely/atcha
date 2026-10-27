#!/bin/bash
# Runs ONE memory-heavy command at a time across every workstream. This Mac has 8 GB of RAM:
# several `flutter test` / `dart analyze` processes at once exhaust it and the machine restarts.
#
#   tool/v111/heavy.sh flutter test --concurrency=1 <paths>
#   tool/v111/heavy.sh dart analyze <paths>
#   tool/v111/heavy.sh flutter gen-l10n
#
# A second caller waits (polling every 3 s) until the first has finished. A lock left by a killed
# process is detected by its pid and removed.
LOCK=/tmp/atolye_heavy.lock
waited=0
while ! mkdir "$LOCK" 2>/dev/null; do
  owner=$(cat "$LOCK/pid" 2>/dev/null)
  if [ -n "$owner" ] && ! kill -0 "$owner" 2>/dev/null; then rm -rf "$LOCK"; continue; fi
  sleep 3
  waited=$((waited + 3))
  if [ $((waited % 60)) -eq 0 ]; then echo "heavy.sh: still waiting for another heavy command (${waited}s)..." >&2; fi
done
echo $$ > "$LOCK/pid"
trap 'rm -rf "$LOCK"' EXIT
trap 'exit 130' INT TERM HUP
nice -n 5 "$@"
