#!/usr/bin/env bash
set -euo pipefail

name=$1
tt new "$name" >/dev/null
printf '%s\n' \
  '// Say what this test covers and which options it sets.' \
  '#import "/lib.typ": *' \
  '#show: jilid' \
  '' \
  '= Satu' \
  '' \
  '#lorem(20)' > "tests/$name/test.typ"
echo "created tests/$name/test.typ"
echo "next: edit it, then run just test-update $name"
