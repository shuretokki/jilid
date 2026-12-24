#!/usr/bin/env bash
set -euo pipefail

if ! command -v tinymist >/dev/null; then
  echo 'error: install tinymist to run just typst-lint' >&2
  exit 1
fi

status=0
for f in tests/*/test.typ; do
  # only tytanic provides `catch` for compile-only tests.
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
