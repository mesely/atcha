#!/usr/bin/env bash
# The full sweep, batched so it finishes: every surface on all five devices,
# in one or both themes. One `flutter test` process per surface (a single
# process for everything grew until it stalled), each under a timeout; a
# surface that times out is retried one device at a time. Every batch's
# outcome lands in <out>/_sweep.md, so a hang or a failure is never a silent
# gap in the sheets.
#
#   tool/screenshots/sweep.sh                  both themes, every surface
#   tool/screenshots/sweep.sh today play       some surfaces
#   SWEEP_THEMES=red tool/screenshots/sweep.sh one theme
#   SWEEP_DEVICES=iphone15,web_desktop …       other devices (default: all five)
#   SWEEP_TIMEOUT=900 …                        seconds per batch (default 900)
#   SWEEP_OUT=screenshots/text2 SCREENS_TEXT_SCALE=2 …  a 2x text pass, kept
#                                              apart from the 1x renders
#
# Output: screenshots/ (red) and screenshots/yellow/ (GÜNEŞ), as run.sh, or
# the same two under SWEEP_OUT.
# Exits non-zero if any batch failed or timed out, after writing every
# summary and contact sheet.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"
if ! command -v flutter >/dev/null 2>&1; then
  export PATH="/opt/flutter/bin:$PATH"
fi

read -r -a themes <<<"${SWEEP_THEMES:-red yellow}"
timeout_s="${SWEEP_TIMEOUT:-900}"
devices="${SWEEP_DEVICES:-iphone15,android_small,pixel8,web_narrow,web_desktop}"
IFS=',' read -r -a device_list <<<"$devices"

surfaces=("$@")
if [[ ${#surfaces[@]} -eq 0 ]]; then
  for f in screens_test/*_screens_test.dart; do
    surfaces+=("$(basename "$f" _screens_test.dart)")
  done
fi
for s in "${surfaces[@]}"; do
  if [[ ! -f screens_test/${s}_screens_test.dart ]]; then
    echo "No surface '$s'." >&2
    exit 2
  fi
done

overall=0

# run_batch THEME OUT SURFACE DEVICES -> appends one summary row; returns
# flutter test's exit status (124 on timeout).
run_batch() {
  local theme=$1 out=$2 s=$3 devs=$4
  local log="$out/_sweep_logs/${s}__${devs//,/+}.log"
  local start rc secs result passed failed pngs
  mkdir -p "$out/_sweep_logs"
  start=$(date +%s)
  SCREENS_THEME=$theme SCREENS_OUT=$out SCREENS_DEVICES=$devs \
    timeout --kill-after=30 "$timeout_s" \
    flutter test --no-pub "screens_test/${s}_screens_test.dart" >"$log" 2>&1
  rc=$?
  secs=$(($(date +%s) - start))
  # The last progress line carries the totals: "mm:ss +P -F: …".
  result=$(grep -Eo '\+[0-9]+( ~[0-9]+)?( -[0-9]+)?:' "$log" | tail -1)
  passed=$(sed -E 's/^\+([0-9]+).*/\1/' <<<"${result:-+0:}")
  failed=$(grep -Eo -- '-[0-9]+' <<<"$result" | tr -d '-' || true)
  pngs=0
  for d in ${devs//,/ }; do
    pngs=$((pngs + $(find "$out/$s" -name "*__${d}.png" 2>/dev/null | wc -l)))
  done
  local verdict=ok
  if [[ $rc == 124 || $rc == 137 ]]; then
    verdict="TIMEOUT after ${timeout_s}s"
  elif [[ $rc != 0 ]]; then
    verdict="FAILED (exit $rc)"
  fi
  printf '| %s | %s | %s | %s | %s | %s | %s s |\n' \
    "$s" "$devs" "$verdict" "${passed:-0}" "${failed:-0}" "$pngs" "$secs" \
    >>"$out/_sweep.md"
  echo "[$theme] $s ($devs): $verdict, ${passed:-0} passed, ${failed:-0} failed, $pngs PNGs, ${secs}s"
  return "$rc"
}

base="${SWEEP_OUT:-$root/screenshots}"
for theme in "${themes[@]}"; do
  if [[ $theme == yellow ]]; then
    out="$base/yellow"
  else
    out="$base"
  fi
  mkdir -p "$out"
  rm -rf "$out/_sweep_logs"
  {
    echo "# Sweep: theme $theme, devices $devices"
    echo
    echo "Started $(date -u +%Y-%m-%dT%H:%M:%SZ), timeout ${timeout_s}s per batch."
    echo
    echo '| surface | devices | result | passed | failed | PNGs | time |'
    echo '|---|---|---|---|---|---|---|'
  } >"$out/_sweep.md"

  for s in "${surfaces[@]}"; do
    rm -rf "${out:?}/$s"
    run_batch "$theme" "$out" "$s" "$devices"
    rc=$?
    if [[ $rc == 124 || $rc == 137 ]] && [[ ${#device_list[@]} -gt 1 ]]; then
      # Too slow as one batch: one device at a time.
      rm -rf "${out:?}/$s"
      for d in "${device_list[@]}"; do
        run_batch "$theme" "$out" "$s" "$d" || overall=1
      done
    elif [[ $rc != 0 ]]; then
      overall=1
    fi
  done

  echo >>"$out/_sweep.md"
  echo "Finished $(date -u +%Y-%m-%dT%H:%M:%SZ)." >>"$out/_sweep.md"
  SCREENS_OUT=$out python3 tool/screenshots/contact_sheet.py "${surfaces[@]}" ||
    overall=1
done

exit $overall
