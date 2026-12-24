#!/usr/bin/env bash
set -euo pipefail

read -r -a files <<< "$PACKAGE_FILES"
links=$(just _docs HEAD)
mapfile -t docs < <(if [ -n "$links" ]; then printf '%s\n' "$links"; fi)
mkdir -p "$1"
git archive HEAD -- "${files[@]}" "${docs[@]}" | tar -x -C "$1"
