#!/usr/bin/env bash
# Renders screens of the real app into screenshots/ and builds the contact
# sheets. See tool/screenshots/README.md.
#
#   tool/screenshots/run.sh                    every surface, phone devices
#   tool/screenshots/run.sh today play         some surfaces
#   SCREENS_DEVICES=full tool/screenshots/run.sh
#   tool/screenshots/run.sh rounds -- --plain-name predict
#   SCREENS_THEME=yellow tool/screenshots/run.sh today
#                                              the golden theme, into
#                                              screenshots/yellow/
#                                              extra `flutter test` args
#
# A surface's previous PNGs are removed first (renamed states don't linger)
# unless extra args filter the run. Exits with flutter test's status, after
# writing the sheets either way: a failing state still has its PNG and a
# red label on the sheet.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"
if ! command -v flutter >/dev/null 2>&1; then
  export PATH="/opt/flutter/bin:$PATH"
fi

surfaces=()
extra=()
seen_dashes=0
for arg in "$@"; do
  if [[ $seen_dashes == 1 ]]; then
    extra+=("$arg")
  elif [[ $arg == "--" ]]; then
    seen_dashes=1
  else
    surfaces+=("$arg")
  fi
done

files=()
if [[ ${#surfaces[@]} -eq 0 ]]; then
  for f in screens_test/*_screens_test.dart; do
    files+=("$f")
    name="$(basename "$f" _screens_test.dart)"
    surfaces+=("$name")
  done
else
  for s in "${surfaces[@]}"; do
    f="screens_test/${s}_screens_test.dart"
    if [[ ! -f $f ]]; then
      echo "No surface '$s' (expected $f). Surfaces:" >&2
      ls screens_test/*_screens_test.dart | xargs -n1 basename |
        sed 's/_screens_test.dart//' >&2
      exit 2
    fi
    files+=("$f")
  done
fi

# The yellow theme renders into its own tree, so both sets coexist.
if [[ ${SCREENS_THEME:-red} == yellow && -z ${SCREENS_OUT:-} ]]; then
  export SCREENS_OUT="$root/screenshots/yellow"
fi
out="${SCREENS_OUT:-$root/screenshots}"

if [[ ${#extra[@]} -eq 0 ]]; then
  for s in "${surfaces[@]}"; do
    rm -rf "${out:?}/$s"
  done
fi

concurrency=()
if [[ -n ${SCREENS_CONCURRENCY:-} ]]; then
  concurrency=(--concurrency "$SCREENS_CONCURRENCY")
fi

start=$(date +%s)
flutter test --no-pub ${concurrency[@]+"${concurrency[@]}"} "${files[@]}" ${extra[@]+"${extra[@]}"}
status=$?
echo "Rendered in $(($(date +%s) - start)) s (devices: ${SCREENS_DEVICES:-phone})."

python3 tool/screenshots/contact_sheet.py "${surfaces[@]}"
exit $status
