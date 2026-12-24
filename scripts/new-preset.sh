#!/usr/bin/env bash
set -euo pipefail

name=${1:-}
bash scripts/presets.sh validate-name "$name"
year=${name##*-}
preset="presets/$name.typ"
test_dir="tests/preset-$name"

for path in "$preset" "$test_dir"; do
  if [[ -e "$path" ]]; then
    echo "error: $path already exists" >&2
    exit 1
  fi
done

version=$(just _version)
mkdir "$test_dir"
cat > "$preset" <<EOF
#let preset = (
  meta: (
    name: "$name",
    status: "unofficial",
    guide-url: none,
    guide-year: $year,
    contributor: "",
    min-version: "$version",
  ),
  options: (
    university: "",
    paper: "a4",
    text: (font: "Times New Roman", size: 12pt),
  ),
  locks: (:),
)
EOF

typstyle > "$test_dir/test.typ" <<EOF
#import "/lib.typ": appendix, frontmatter, jilid
#import "/presets/$name.typ": preset

#show: jilid.with(
  preset: "$name",
  text: (font: "Libertinus Serif"),
  ..(if "text.font" in preset.locks { (override: ("text.font",)) } else { (:) }),
  title: [Judul Skripsi yang Cukup Panjang untuk Mengisi Dua Baris Sampul],
  kind: [Skripsi],
  students: (name: "Nama Mahasiswa", id: "1000000001"),
  program: "S1 Pendidikan Biologi",
  year: "$year",
  logo: image("/tests/assets/logo.svg"),
  bibliography: bibliography("/tests/assets/refs.bib", full: true, style: "apa"),
)

#frontmatter(title: [Abstrak])[#lorem(40)]

= Pendahuluan

#lorem(30)

== Latar Belakang

#lorem(120)

#figure(
  table(
    columns: (1fr, 2fr, 2fr),
    table.header([Kolom 1], [Kolom 2], [Kolom 3]),
    lorem(2), lorem(8), lorem(6),
    lorem(3), lorem(5), lorem(9),
  ),
  caption: [Judul Tabel],
)

#figure(rect(width: 4cm, height: 2cm), caption: [Judul Gambar])

#appendix(title: [Instrumen Penelitian])[#lorem(20)]
EOF

just presets
echo "created $preset and $test_dir/test.typ"
echo "next: fill in contributor and university, then run just presets and just test-update preset-$name"
