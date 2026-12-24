#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if ! just _render docs/example.typ "$tmp/example.pdf" 2> "$tmp/diagnostics"; then
  cat "$tmp/diagnostics" >&2
  exit 1
fi
cat "$tmp/diagnostics" >&2
if grep -q '^warning:' "$tmp/diagnostics"; then
  echo "error: docs/example.typ compiles with warnings" >&2
  exit 1
fi
