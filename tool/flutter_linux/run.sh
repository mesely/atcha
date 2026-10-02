#!/usr/bin/env bash
set -euo pipefail

# Match the reference golden platform without touching macOS build outputs.
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STATE="$ROOT/tool/.stack/linux_flutter"
SOURCE_SDK="${ATCHA_FLUTTER_SDK:-$(cd "$(dirname "$(command -v flutter)")/.." && pwd)}"
IMAGE="atcha-flutter-linux:verification"
PLATFORM="${ATCHA_FLUTTER_PLATFORM:-linux/amd64}"
mkdir -p "$STATE/work" "$STATE/pub-cache"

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
docker run --rm --name atcha-flutter-linux-tests --platform "$PLATFORM" \
  --env SCREENS_DEVICES --env SCREENS_TEXT_SCALE --env SCREENS_BRIGHTNESS \
  --mount "type=bind,source=$STATE/sdk,target=/flutter" \
  --mount "type=bind,source=$STATE/work,target=/work" \
  --mount "type=bind,source=$STATE/pub-cache,target=/pub-cache" \
  "$IMAGE" bash -c '
    git config --global --add safe.directory /flutter
    /flutter/bin/flutter --version
    /flutter/bin/flutter pub get
    /flutter/bin/flutter test --no-pub --concurrency 2 "$@"
  ' flutter-linux "$@"
