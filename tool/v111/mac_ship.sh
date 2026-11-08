#!/usr/bin/env bash
# The Mac half of a release: analyze, build the iPhone app, install it over the
# phone's own copy (wirelessly if the phone is paired over the network), open it,
# then run the whole test suite and regenerate the goldens (they are rendered on
# this Mac; the cloud session cannot compare them).
#
#   bash tool/v111/mac_ship.sh                 # everything
#   SKIP_TESTS=1 bash tool/v111/mac_ship.sh    # only analyze, build, install, open
#   DEVICE=<udid-or-name> bash tool/v111/mac_ship.sh
#
# It needs, on this Mac (both are gitignored): tool/.stack/ios-client-defines.json and
# tool/.stack/ios-usb.xcconfig (the free-account signing settings). The iPhone must
# be paired for "Connect via network" (Xcode > Window > Devices and Simulators, tick
# it once, with the phone on the same Wi-Fi) and unlocked while the app is opened.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

DEVICE="${DEVICE:-00008101-001115563E3A001E}"   # iPhone 12
BUNDLE_ID="app.atcha.atcha"
DEFINES="tool/.stack/ios-client-defines.json"
XCCONFIG="tool/.stack/ios-usb.xcconfig"
HEAVY="tool/v111/heavy.sh"   # one heavy command at a time: this Mac has 8 GB

step() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
fail() { printf '\n\033[31mSTOP: %s\033[0m\n' "$*" >&2; exit 1; }

step "0/6 Where we are"
echo "branch: $(git branch --show-current)   commit: $(git rev-parse --short HEAD)"
grep -m1 '^version:' pubspec.yaml
[[ -f "$DEFINES" ]] || fail "$DEFINES is missing (the client defines of the earlier iPhone builds)."
[[ -f "$XCCONFIG" ]] || fail "$XCCONFIG is missing (the free-account signing settings of the earlier builds)."
command -v flutter >/dev/null || fail "flutter is not on the PATH."
unset ATCHA_GOLDENS   # goldens are compared (and regenerated) here, never skipped

step "1/6 Packages and analysis"
flutter pub get
"$HEAVY" dart analyze

step "2/6 Is the phone reachable?"
xcrun devicectl list devices || true
if ! xcrun devicectl device info details --device "$DEVICE" >/dev/null 2>&1; then
  fail "the iPhone ($DEVICE) cannot be reached. Unlock it, put it on this Wi-Fi, and in Xcode (Window > Devices and Simulators) tick 'Connect via network' once; or plug the cable in and run this again."
fi
echo "ok: the phone answers"

step "3/6 Build the release app (slow, one job at a time)"
"$HEAVY" flutter build ios --config-only --release --dart-define-from-file="$DEFINES"
# -allowProvisioningUpdates renews the free account's profile (it lasts 7 days) when it has expired.
XB=(xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release
    -destination generic/platform=iOS -xcconfig "$XCCONFIG" -allowProvisioningUpdates)
"$HEAVY" nice -n 20 "${XB[@]}" -jobs 1 build
PRODUCTS="$("${XB[@]}" -showBuildSettings 2>/dev/null | awk -F' = ' '/^ *BUILT_PRODUCTS_DIR = /{print $2; exit}')"
APP="$PRODUCTS/Runner.app"
[[ -d "$APP" ]] || APP="$(ls -dt "$HOME"/Library/Developer/Xcode/DerivedData/Runner-*/Build/Products/Release-iphoneos/Runner.app 2>/dev/null | head -1)"
[[ -d "$APP" ]] || fail "the built Runner.app was not found."
echo "app: $APP"
/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' -c 'Print :CFBundleVersion' "$APP/Info.plist" | paste -sd' ' -

step "4/6 Install over the app on the phone (nothing is deleted)"
if ! xcrun devicectl device install app --device "$DEVICE" "$APP"; then
  fail "the install was refused. If it says the profile or certificate expired (the free account signs for 7 days), open ios/Runner.xcworkspace in Xcode, pick the iPhone, press Run once, then run this again."
fi

step "5/6 Open it"
xcrun devicectl device process launch --terminate-existing --device "$DEVICE" "$BUNDLE_ID" \
  || echo "note: the phone is locked or asks something; unlock it and open Atcha HS by hand."
xcrun devicectl device info apps --device "$DEVICE" 2>/dev/null | grep -i "$BUNDLE_ID" || true

if [[ "${SKIP_TESTS:-0}" == 1 ]]; then
  step "6/6 Tests skipped (SKIP_TESTS=1)"
  echo "The app on the phone is build $(grep -m1 '^version:' pubspec.yaml | sed 's/.*+//')."
  exit 0
fi

step "6/6 Whole test suite, goldens regenerated for this Mac (slow)"
"$HEAVY" flutter test --concurrency=1 --update-goldens
echo
echo "Tests passed. The golden images in test/**/goldens now match this Mac."
echo "Changed goldens: $(git status --short test | wc -l | tr -d ' ') files (look with: git status --short test | head)."
echo "To keep them in the branch:  git add -A test && git commit -m 'test: goldens rendered on the Mac' && git push"
