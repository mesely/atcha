#!/usr/bin/env bash
set -euo pipefail

# Match the reference golden platform without touching macOS build outputs.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCE_SDK="${ATCHA_FLUTTER_SDK:-$(cd "$(dirname "$(command -v flutter)")/.." && pwd)}"
PLATFORM="${ATCHA_FLUTTER_PLATFORM:-linux/amd64}"
ARCH="${PLATFORM##*/}"
STATE="${ATCHA_FLUTTER_STATE:-$ROOT/tool/.stack/linux_flutter_$ARCH}"
PACKAGE_CACHE="${ATCHA_FLUTTER_PUB_CACHE:-$STATE/pub-cache}"
IMAGE="atcha-flutter-linux:$ARCH-verification"
CONCURRENCY="${ATCHA_FLUTTER_CONCURRENCY:-2}"
# A nonempty default also works with macOS Bash 3.2's nounset array handling.
OUTPUT_ARGS=(--env SCREENS_OUT=)
if [[ -n "${SCREENS_OUT:-}" ]]; then
  mkdir -p "$SCREENS_OUT"
  OUTPUT_ARGS=(--mount "type=bind,source=$(cd "$SCREENS_OUT" && pwd),target=/screenshots" --env SCREENS_OUT=/screenshots)
fi
mkdir -p "$STATE/work" "$PACKAGE_CACHE"

if [[ ! -d "$STATE/sdk/.git" ]]; then
  git clone --depth 1 --no-hardlinks "file://$SOURCE_SDK" "$STATE/sdk"
fi
if [[ "$(git -C "$STATE/sdk" rev-parse HEAD)" != "$(git -C "$SOURCE_SDK" rev-parse HEAD)" ]]; then
  echo 'Isolated Flutter revision differs from the source SDK.' >&2
  echo "Move $STATE/sdk aside before running with the new revision." >&2
  exit 1
fi

# Exclude platform-specific dependencies and build products from the copy.
rsync -a --delete \
  --exclude '.git' --exclude '.dart_tool' --exclude 'build' \
  --exclude '.pub-cache' --exclude 'node_modules' --exclude 'Pods' \
  --exclude 'tool/.stack' --exclude 'screenshots' --exclude 'failures' \
  "$ROOT/" "$STATE/work/"

docker build --platform "$PLATFORM" -t "$IMAGE" "$ROOT/tool/flutter_linux"
docker run --rm --name "atcha-flutter-linux-$ARCH-tests" --platform "$PLATFORM" \
  --env SCREENS_DEVICES --env SCREENS_TEXT_SCALE --env SCREENS_BRIGHTNESS \
  --env "ATCHA_FLUTTER_CONCURRENCY=$CONCURRENCY" \
  "${OUTPUT_ARGS[@]}" \
  --mount "type=bind,source=$STATE/sdk,target=/flutter" \
  --mount "type=bind,source=$STATE/work,target=/work" \
  --mount "type=bind,source=$PACKAGE_CACHE,target=/pub-cache" \
  "$IMAGE" bash -c '
    git config --global --add safe.directory /flutter
    /flutter/bin/flutter --version
    /flutter/bin/flutter pub get
    /flutter/bin/flutter test --no-pub --concurrency "$ATCHA_FLUTTER_CONCURRENCY" "$@"
  ' flutter-linux "$@"
