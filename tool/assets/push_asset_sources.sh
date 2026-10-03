#!/usr/bin/env bash
# Run on the machine that holds the generated Atcha art (macOS bash 3.2 is
# fine). It READS the numbered candidates from ~/Downloads (1.jpg, 1v2.png,
# 31v3.jpeg … up to 56, any of jpg/jpeg/png/webp, any case), copies them into
# a throwaway repository and pushes that as a one-commit orphan branch, so a
# cloud session can select and process them. Nothing in ~/Downloads is
# moved, renamed or modified, and the canonical branch is not touched.
#
#   bash tool/assets/push_asset_sources.sh                 # ~/Downloads
#   bash tool/assets/push_asset_sources.sh /path/to/folder # another folder
#
# The branch (default `atcha-asset-sources`) is transport only: production
# derivatives are committed to the app branch separately, and this branch
# can be deleted once the selection is done.
set -euo pipefail

src="${1:-$HOME/Downloads}"
branch="${2:-atcha-asset-sources}"
repo="$(git rev-parse --show-toplevel)"
remote_url="$(git -C "$repo" remote get-url origin)"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/sources"

n=0
for f in "$src"/*; do
  [ -f "$f" ] || continue
  name="$(basename "$f")"
  lower="$(printf '%s' "$name" | tr 'A-Z' 'a-z')"
  if [[ "$lower" =~ ^([0-9]{1,2})(v[0-9]+)?\.(jpg|jpeg|png|webp)$ ]]; then
    id=$((10#${BASH_REMATCH[1]}))
    if [ "$id" -ge 1 ] && [ "$id" -le 56 ]; then
      cp -p "$f" "$tmp/sources/$name"
      n=$((n + 1))
    fi
  fi
done

echo "Found $n candidate files (IDs 1-56) in $src"
if [ "$n" -eq 0 ]; then
  echo "Nothing to push." >&2
  exit 1
fi

(
  cd "$tmp/sources"
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -- * > SHA256SUMS
  else
    sha256sum -- * > SHA256SUMS
  fi
)

cd "$tmp"
git init -q
git symbolic-ref HEAD "refs/heads/$branch"
git add sources
git commit -q -m "Atcha art candidates, read-only copy of $n files from Downloads"
git push -f "$remote_url" "HEAD:refs/heads/$branch"
echo "Pushed $n files to '$branch'. Your originals were only read."
