// a bundled font replaces Times New Roman, which test machines may lack.
#import "/lib.typ": appendix, frontmatter, jilid
#show: jilid.with(
  preset: "unsri-2013",
  override: ("text.font",),
  text: (font: "Libertinus Serif"),
  title: [Judul Skripsi yang Cukup Panjang untuk Mengisi Dua Baris Sampul],
  kind: [Skripsi],
  students: (name: "Nama Mahasiswa", id: "1000000001"),
  program: "Teknologi Hasil Pertanian",
  department: "Teknologi Pertanian",
  faculty: "Pertanian",
  year: "2026",
  logo: image("/tests/assets/logo.svg"),
  bibliography: bibliography(
    "/tests/assets/refs.bib",
    full: true,
    style: "apa",
  ),
)

#frontmatter(title: [Ringkasan])[#lorem(40)]

= Pendahuluan

#lorem(30)

== Latar Belakang

#lorem(200)

=== Kenakalan Remaja

#lorem(20)

#let sample(title) = figure(
  table(
    columns: (1fr, 2fr, 2fr),
    table.header([Kolom 1], [Kolom 2], [Kolom 3]),
    lorem(2), lorem(8), lorem(6),
    lorem(3), lorem(5), lorem(9),
  ),
  caption: title,
)

// a table list needs three tables, and a long title must hang by 1 cm.
#sample[Judul Tabel yang Cukup Panjang untuk Mengisi Lebih dari Satu Baris pada Halaman Ini]
#sample[Judul Tabel Kedua]
#sample[Judul Tabel Ketiga]

#lorem(20)

#figure(rect(width: 4cm, height: 2cm), caption: [Judul Gambar])

$ E = m c^2 $

#appendix(title: [Instrumen Penelitian])[#lorem(20)]
