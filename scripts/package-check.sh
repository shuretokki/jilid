#!/usr/bin/env bash
set -euo pipefail

if ! command -v docker >/dev/null; then
  echo 'error: install Docker and start its daemon to run just package-check' >&2
  exit 1
fi

readonly CHECKER_IMAGE=ghcr.io/typst/package-check@sha256:e5581765a8fc72565e51078f90b5031a02364eb941744d5965109db28321866f
version=$(git show HEAD:typst.toml | awk -F '"' '/^version = / { print $2 }')
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
pkg="$tmp/packages/preview/jilid/$version"
mkdir -p "$tmp/cache"
just _stage "$pkg"
typst compile --package-path "$tmp/packages" --package-cache-path "$tmp/cache" "$pkg/template/main.typ" "$tmp/template.pdf"
docker run --rm \
  --mount "type=bind,source=$tmp/packages,target=/data,readonly" \
  --mount "type=bind,source=$tmp/cache,target=/cache,readonly" \
  "$CHECKER_IMAGE" check --package-path /data --package-cache-path /cache "@preview/jilid:$version"
