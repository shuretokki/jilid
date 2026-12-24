#!/usr/bin/env bash
set -euo pipefail

status=0
keys=$(typst eval --root . '
  import "/src/config.typ": defaults
  let paths(d, base: "") = d.pairs().map(((key, val)) => {
    let path = base + key
    (path,) + if type(val) == dictionary { paths(val, base: path + ".") } else { () }
  }).flatten()
  defaults.pairs().map(((g, d)) => paths(d).map(p => g + " " + p)).flatten().join("\n")
' | sed -e 's/^"//' -e 's/"$//' -e 's/\\n/\n/g')
groups=$(cut -d' ' -f1 <<< "$keys" | sort -u)
while IFS= read -r group; do
  section=$(awk -v h="### \`$group\`" '$0 == h { on = 1; next } /^#/ { on = 0 } on' README.md)
  if [ -z "$section" ]; then
    echo "README.md has no \"### \`$group\`\" section"
    status=1
    continue
  fi
  listed=$(awk '/^- `/ {
    line = substr($0, 3)
    while (match(line, /^`[a-z0-9.-]+`/)) {
      print substr(line, 2, RLENGTH - 2)
      line = substr(line, RLENGTH + 1)
      if (line !~ /^, /) break
      line = substr(line, 3)
    }
  }' <<< "$section" | sort -u)
  opts=$(awk -v g="$group" '$1 == g { print $2 }' <<< "$keys")
  while IFS= read -r key; do
    # one list item can cover a setting that several blocks share, such as `size`.
    grep -Fqx -e "$key" -e "${key##*.}" <<< "$listed" || { echo "README.md: \`$group.$key\` is missing"; status=1; }
  done <<< "$opts"
  while IFS= read -r key; do
    [ -n "$key" ] || continue
    awk -v g="$group" -v k="$key" '$1 == g && ($2 == k || $2 ~ ("[.]" k "$")) { found = 1 } END { exit !found }' <<< "$keys" \
      || { echo "README.md: \`$group.$key\` is not an option"; status=1; }
  done <<< "$listed"
done <<< "$groups"
[ "$status" -eq 0 ] && echo "docs list every option"
typst eval --root . 'import "/scripts/docs-check.typ"' >/dev/null || status=1
exit "$status"
