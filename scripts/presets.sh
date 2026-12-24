#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C
shopt -s nullglob
generate_registry() {
  local src name i=0
  local -a names=()
  printf '%s\n' "// regenerate with \`just presets\`. This recipe overwrites manual edits."
  for src in presets/*.typ; do
    name=${src#presets/}
    name=${name%.typ}
    [[ "$name" == mod ]] && continue
    if ! [[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*-[0-9]{4}$ ]]; then
      echo "error: invalid preset filename $src" >&2
      return 1
    fi
    printf '#import "%s.typ": preset as preset-%s\n' "$name" "$i"
    names+=("$name")
    i=$((i + 1))
  done
  if (( i == 0 )); then
    printf '%s\n' '#let registry = (:)'
  else
    printf '\n#let registry = (\n'
    for i in "${!names[@]}"; do
      printf '  "%s": preset-%s,\n' "${names[i]}" "$i"
    done
    printf ')\n'
  fi
}
registry=$(generate_registry | typstyle)
if [[ "$1" == check ]]; then
  if ! printf '%s\n' "$registry" | diff -u presets/mod.typ -; then
    echo 'error: run just presets to update presets/mod.typ' >&2
    exit 1
  fi
elif [[ "$1" == write ]]; then
  printf '%s\n' "$registry" > presets/mod.typ
else
  echo 'error: use just presets or just presets-check' >&2
  exit 1
fi
