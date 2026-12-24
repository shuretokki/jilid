#!/usr/bin/env bash
set -euo pipefail

cmd=$1
shift
version=$(just _version)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/pkgs/preview/jilid"
ln -s "$PWD" "$tmp/pkgs/preview/jilid/$version"
typst "$cmd" --package-path "$tmp/pkgs" --root . "$@"
