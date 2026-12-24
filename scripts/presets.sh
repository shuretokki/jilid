#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C
shopt -s nullglob

validate_name() {
  local name=$1
  if ! [[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*-[0-9]{4}$ ]]; then
    printf "error: invalid preset name '%s'. Use a name like example-ft-2025.\n" "$name" >&2
    return 1
  fi
}

generate_registry() {
  local i
  local -a names=("$@")
  printf '%s\n' "// regenerate with \`just presets\`. This recipe overwrites manual edits."
  for i in "${!names[@]}"; do
    printf '#import "%s.typ": preset as preset-%s\n' "${names[i]}" "$i"
  done
  if (( $# == 0 )); then
    printf '%s\n' '#let registry = (:)'
  else
    printf '\n#let registry = (\n'
    for i in "${!names[@]}"; do
      printf '  "%s": preset-%s,\n' "${names[i]}" "$i"
    done
    printf ')\n'
  fi
}

generate_readme() {
  if [[ $(grep -cE '^<!-- presets:(start|end) -->$' README.md) != 2 ]]; then
    echo 'error: README.md needs one presets:start and one presets:end marker' >&2
    return 1
  fi
  local table
  table=$(run_typst readme-table | sed -e 's/^"//' -e 's/"$//' -e 's/\\n/\n/g')
  sed '/^<!-- presets:start -->$/q' README.md
  printf '\n%s\n\n' "$table"
  sed -n '/^<!-- presets:end -->$/,$p' README.md
}

run_typst() {
  typst eval --root . "import \"/scripts/presets-check.typ\": $1; $1()"
}

mode=${1:-}
if [[ "$mode" == validate-name ]]; then
  validate_name "${2:-}"
  exit
fi

names=()
for src in presets/*.typ; do
  name=$(basename "$src" .typ)
  [[ "$name" == mod ]] && continue
  validate_name "$name"
  names+=("$name")
done
registry=$(generate_registry "${names[@]}" | typstyle)

if [[ "$mode" == write ]]; then
  printf '%s\n' "$registry" > presets/mod.typ
  readme=$(generate_readme)
  printf '%s\n' "$readme" > README.md
elif [[ "$mode" == check ]]; then
  if ! printf '%s\n' "$registry" | diff -u presets/mod.typ -; then
    echo 'error: run just presets to update presets/mod.typ' >&2
    exit 1
  fi
  run_typst check-metadata > /dev/null
  run_typst check-options > /dev/null
  status=0
  for name in "${names[@]}"; do
    if [[ ! -f "tests/preset-$name/test.typ" ]]; then
      echo "error: $name: missing tests/preset-$name/test.typ" >&2
      status=1
    fi
  done
  readme=$(generate_readme)
  if ! printf '%s\n' "$readme" | diff -u README.md -; then
    echo 'error: run just presets to update README.md' >&2
    status=1
  fi
  exit "$status"
else
  echo 'error: use just presets or just presets-check' >&2
  exit 1
fi
