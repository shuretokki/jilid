#!/usr/bin/env bash
set -euo pipefail

just _validate
read -r -a files <<< "$PACKAGE_FILES"
links=$(just _docs)
mapfile -t docs < <(if [ -n "$links" ]; then printf '%s\n' "$links"; fi)
if [ -n "$(git status --porcelain -- "${files[@]}" "${docs[@]}")" ]; then
  echo "note: uncommitted changes are left out, the package is built from HEAD" >&2
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
just _stage "$tmp/package"
just _try-init "$tmp/package"
