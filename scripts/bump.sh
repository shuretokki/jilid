#!/usr/bin/env bash
set -euo pipefail

new=$1
fail() { echo "error: $*" >&2; exit 1; }
[[ "$new" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "the version must look like 1.2.3, not $new"
old=$(just _version)
[ "$old" != "$new" ] || fail "typst.toml is already at $new"

re=${old//./\\.}
sed -i "s/^version = \"$re\"/version = \"$new\"/" typst.toml
mapfile -d '' -t files < <(grep -rlZE "@preview/jilid:$re|jilid/blob/v$re/" README.md template docs/*.typ)
paths=""
if ((${#files[@]})); then
  sed -i "s|@preview/jilid:$re|@preview/jilid:$new|g; s|jilid/blob/v$re/|jilid/blob/v$new/|g" "${files[@]}"
  printf -v paths '%s ' "${files[@]}"
fi
echo "$old -> $new in typst.toml $paths"
echo "next: write the CHANGELOG.md section for $new (just changelog prints a draft)"
