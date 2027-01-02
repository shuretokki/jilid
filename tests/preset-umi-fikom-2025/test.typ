#import "/lib.typ": appendix, frontmatter, jilid
#import "/presets/umi-fikom-2025.typ": preset

#show: jilid.with(
  preset: "umi-fikom-2025",
  text: (font: "Libertinus Serif"),
  ..(
    if "text.font" in preset.locks { (override: ("text.font",)) } else { (:) }
  ),
  title: [Judul Skripsi yang Cukup Panjang untuk Mengisi Dua Baris Sampul],
  kind: [TUGAS AKHIR],
  students: (name: "Nama Mahasiswa", id: "1000000001"),
  program: "Teknik Informatika",
  year: "2025",
  logo: image("/tests/assets/logo.svg"),
  bibliography: bibliography(
    "/tests/assets/refs.bib",
    full: true,
    style: "apa",
  ),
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

#figure(
  table(
    columns: 2,
    lorem(5), lorem(5),
  ),
  caption: [Data],
)
#figure(rect(width: 4cm, height: 2cm), caption: [Diagram])

#appendix(title: [Instrumen Penelitian])[#lorem(20)]
