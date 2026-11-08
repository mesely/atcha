#!/usr/bin/env bash
# Profiles the real app on the iPhone: builds the showcase harness (the app against the screenshot
# world, driving itself through the tabs) in Profile mode under a second bundle id, runs it, copies the
# frame timings it wrote (Documents/perf.txt) and removes the second app. The phone's own Atcha is not
# touched.
#
#   bash tool/v112/profile.sh [out-file]       # default: /tmp/atcha_perf.txt
#   DEVICE=<udid-or-name> bash tool/v112/profile.sh
#
# The photos of the screenshot world are bundled through a temporary pubspec asset entry (restored on
# exit). One heavy command at a time (this Mac has 8 GB): everything goes through tool/v111/heavy.sh.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

DEVICE="${DEVICE:-00008101-001115563E3A001E}"   # iPhone 12
PERF_ID="app.atcha.atcha.perf"
XCCONFIG="tool/.stack/ios-usb.xcconfig"
HEAVY="tool/v111/heavy.sh"
OUT="${1:-/tmp/atcha_perf.txt}"

step() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
fail() { printf '\n\033[31mSTOP: %s\033[0m\n' "$*" >&2; exit 1; }

[[ -f "$XCCONFIG" ]] || fail "$XCCONFIG is missing (the free-account signing settings)."
xcrun devicectl device info details --device "$DEVICE" >/dev/null 2>&1 \
  || fail "the iPhone ($DEVICE) cannot be reached: unlock it, put it on this Wi-Fi or plug the cable in."

cp pubspec.yaml /tmp/pubspec.yaml.perfbak
restore() { cp /tmp/pubspec.yaml.perfbak pubspec.yaml; }
trap restore EXIT

step "1/5 Bundle the fixture photos (temporary pubspec entry)"
python3 - <<'EOF'
p = 'pubspec.yaml'
s = open(p).read()
marker = '    - assets/atcha/cast/\n'
assert marker in s
if 'screens_test/fixtures/photos/' not in s:
    s = s.replace(marker, marker + '    - screens_test/fixtures/photos/\n', 1)
open(p, 'w').write(s)
EOF

step "2/5 Build the Profile app (slow)"
"$HEAVY" flutter build ios --config-only --profile -t tool/showcase/main.dart
XB=(xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Profile
    -destination generic/platform=iOS -xcconfig "$XCCONFIG"
    PRODUCT_BUNDLE_IDENTIFIER="$PERF_ID" -allowProvisioningUpdates)
"$HEAVY" nice -n 20 "${XB[@]}" -jobs 1 build
PRODUCTS="$("${XB[@]}" -showBuildSettings 2>/dev/null | awk -F' = ' '/^ *BUILT_PRODUCTS_DIR = /{print $2; exit}')"
APP="$PRODUCTS/Runner.app"
[[ -d "$APP" ]] || APP="$(ls -dt "$HOME"/Library/Developer/Xcode/DerivedData/Runner-*/Build/Products/Profile-iphoneos/Runner.app 2>/dev/null | head -1)"
[[ -d "$APP" ]] || fail "the built Profile Runner.app was not found."

step "3/5 Install and run on the phone (keep it unlocked)"
xcrun devicectl device install app --device "$DEVICE" "$APP"
launched=0
for i in $(seq 1 30); do   # up to 5 minutes for the phone to be unlocked
  if xcrun devicectl device process launch --terminate-existing --device "$DEVICE" "$PERF_ID" >/dev/null 2>&1; then
    launched=1; break
  fi
  echo "waiting for the phone to be unlocked ($i/30)..."
  sleep 10
done
[[ $launched == 1 ]] || fail "the phone stayed locked: unlock it and run this again."

step "4/5 Wait for the autopilot (it prints PERF DONE)"
rm -f "$OUT"
for i in $(seq 1 40); do
  sleep 10
  xcrun devicectl device copy from --device "$DEVICE" --domain-type appDataContainer \
    --domain-identifier "$PERF_ID" --source Documents/perf.txt --destination "$OUT" >/dev/null 2>&1 || true
  if [[ -f "$OUT" ]] && grep -q 'PERF DONE' "$OUT"; then break; fi
done
[[ -f "$OUT" ]] || fail "no timings came back (the phone locked, or the app did not start)."

step "5/5 Remove the perf app"
xcrun devicectl device uninstall app --device "$DEVICE" "$PERF_ID" >/dev/null 2>&1 || true
echo
cat "$OUT"
