#!/usr/bin/env bash
set -euo pipefail

cmd=$1
shift
version=$(just _version)
tmp=$(mktemp -d)
link="$tmp/pkgs/preview/jilid/$version"

remove_preview() {
  # remove a Windows junction before deleting its parent directory.
  if [[ ${OSTYPE} == msys && -d "$link" ]]; then
    pwsh.exe -NoProfile -NonInteractive -Command "[IO.Directory]::Delete(\$env:JILID_PREVIEW_LINK)" || return
  fi
  rm -rf "$tmp"
}
trap remove_preview EXIT

mkdir -p "$tmp/pkgs/preview/jilid"
if [[ ${OSTYPE} == msys ]]; then
  JILID_PREVIEW_LINK=$(cygpath -aw "$link")
  JILID_PREVIEW_TARGET=$(cygpath -aw "$PWD")
  export JILID_PREVIEW_LINK JILID_PREVIEW_TARGET
  pwsh.exe -NoProfile -NonInteractive -Command \
    "New-Item -ItemType Junction -Path \$env:JILID_PREVIEW_LINK -Target \$env:JILID_PREVIEW_TARGET -ErrorAction Stop | Out-Null"
else
  ln -s "$PWD" "$link"
fi
typst "$cmd" --package-path "$tmp/pkgs" --root . "$@"
