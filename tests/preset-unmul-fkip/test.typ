// The preset for Universitas Mulawarman, FKIP, guide year 2025.
// The bundled font replaces Times New Roman, which test machines may lack.
#import "/lib.typ": appendix, frontmatter, jilid
#show: jilid.with(
  preset: "unmul-fkip-2025",
  override: ("text.font",),
  text: (font: "Libertinus Serif"),
  title: [Judul Skripsi yang Cukup Panjang untuk Mengisi Dua Baris Sampul],
  kind: [Skripsi],
  students: (name: "Nama Mahasiswa", id: "1000000001"),
  program: "S1 Pendidikan Biologi",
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

#lorem(300)

=== Manfaat Teoretis

#lorem(20)

#figure(
  table(
    columns: (1fr, 2fr, 2fr),
    table.header([Kolom 1], [Kolom 2], [Kolom 3]),
    lorem(2), lorem(8), lorem(6),
    lorem(3), lorem(5), lorem(9),
  ),
  caption: [Judul Tabel],
)

#lorem(20)

#figure(rect(width: 4cm, height: 2cm), caption: [Judul Gambar])

#appendix(title: [Instrumen Penelitian])[#lorem(20)]
