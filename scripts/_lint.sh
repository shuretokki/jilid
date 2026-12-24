#!/usr/bin/env bash
set -euo pipefail

status=0
for f in tests/*/test.typ; do
  case "$f" in tests/errors/test.typ|tests/presets/test.typ) continue ;; esac
  out=$(tinymist lint --root . "$f" 2>&1 | grep -E '^(warning|error)' -A4 || true)
  if [ -n "$out" ]; then
    echo "$f:"
    echo "$out"
    status=1
  fi
done
[ "$status" -eq 0 ] && echo "lint clean"
exit "$status"
