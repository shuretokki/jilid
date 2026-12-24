#!/usr/bin/env bash
set -euo pipefail

dry=false
[ "$*" = "--dry-run" ] && dry=true
version=$(just _version)
tag="v$version"
fail() { echo "error: $*" >&2; exit 1; }

[ "$(git branch --show-current)" = main ] || fail "release from main, not $(git branch --show-current)"
[ -z "$(git status --porcelain)" ] || fail "commit or stash these first: $(git status --short | tr '\n' ' ')"
git rev-parse -q --verify "refs/tags/$tag" >/dev/null && fail "the tag $tag already exists"
[ -z "$(git ls-remote --tags origin "$tag")" ] || fail "the tag $tag already exists on origin"

notes=$(mktemp)
trap 'rm -f "$notes"' EXIT
awk -v v="$version" '
  $0 ~ "^## \\[" v "\\]" { on = 1; next }
  /^## \[/ { on = 0 }
  /^\[[^]]+\]: / { on = 0 }
  on
' CHANGELOG.md > "$notes"
grep -q '[^[:space:]]' "$notes" || fail "CHANGELOG.md has no section for $version, add \"## [$version] - $(date +%F)\""

just _validate
just full-check

echo ""
echo "release notes:"
cat "$notes"
echo ""
echo "ready: tag $tag at $(git rev-parse --short HEAD), push main and $tag, create the GitHub Release"
if [ "$dry" = true ]; then
  echo "dry run, nothing was changed"
  exit 0
fi
read -r -p "continue? [y/N] " answer
[ "$answer" = y ] || fail "stopped, nothing was changed"

git tag -a "$tag" -m "jilid $version"
git push origin main
git push origin "$tag"
gh release create "$tag" --verify-tag --title "jilid $version" --notes-file "$notes"
echo "next: just package"
