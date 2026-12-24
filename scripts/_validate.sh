#!/usr/bin/env bash
set -euo pipefail

MIN_THUMBNAIL_SIDE_PX=1080
version=$(just _version)
status=0
fail() { echo "error: $*" >&2; status=1; }

read -r -a files <<< "$PACKAGE_FILES"
links=$(just _docs)
mapfile -t docs < <(if [ -n "$links" ]; then printf '%s\n' "$links"; fi)
for f in "${files[@]}" "${docs[@]}"; do
  git cat-file -e "HEAD:$f" 2>/dev/null || fail "$f is not committed"
done

hits=$(awk -v want="@preview/jilid:$version" '
  {
    while (match($0, /@preview\/jilid:[0-9]+\.[0-9]+\.[0-9]+/)) {
      ref = substr($0, RSTART, RLENGTH)
      if (ref != want) print FILENAME ":" FNR ":" ref
      $0 = substr($0, RSTART + RLENGTH)
    }
  }
' docs/*.typ)
while IFS= read -r hit; do
  if [ -n "$hit" ]; then
    fail "$hit does not match version $version in typst.toml"
  fi
done <<< "$hits"

# a PNG stores its width and height as two big-endian integers after byte 16.
dims=$(od -An -tu4 --endian=big -j16 -N8 thumbnail.png)
read -r w h <<< "$dims"
if [ -z "$w" ]; then
  fail "could not read thumbnail.png dimensions"
elif [ "$(( w > h ? w : h ))" -lt "$MIN_THUMBNAIL_SIDE_PX" ]; then
  fail "thumbnail.png is ${w}x${h}, the long side needs $MIN_THUMBNAIL_SIDE_PX px or more"
fi

[ "$status" -eq 0 ] && echo "package rules ok"
exit "$status"
