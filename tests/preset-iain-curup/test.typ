// The preset for IAIN Curup, guide year 2023.
// The bundled font replaces Times New Roman, which test machines may lack.
#import "/lib.typ": appendix, frontmatter, jilid
#show: jilid.with(
  preset: "iain-curup-2023",
  override: ("text.font",),
  text: (font: "Libertinus Serif"),
  title: [Judul Skripsi yang Cukup Panjang untuk Mengisi Dua Baris Sampul],
  subtitle: [(Studi Kasus di Nama Tempat)],
  kind: [Skripsi],
  cover-details: (([], [Keterangan Tujuan Penyusunan]),),
  students: (name: "Nama Mahasiswa", id: "1000000001"),
  program: "Komunikasi dan Penyiaran Islam",
  faculty: "Ushuluddin Adab dan Dakwah",
  year: "2023",
  logo: image("/tests/assets/logo.svg"),
  bibliography: bibliography(
    "/tests/assets/refs.bib",
    full: true,
    style: "chicago-notes",
  ),
)

#frontmatter(title: [Kata Pengantar])[#lorem(40)]

= Pendahuluan

#lorem(30)#footnote[#lorem(12)]

== Latar Belakang

#lorem(200)

=== Manfaat Teoretis

#lorem(20)

#for n in range(6) {
  figure(
    table(
      columns: (1fr, 2fr, 2fr),
      table.header([Kolom 1], [Kolom 2], [Kolom 3]),
      lorem(2), lorem(8), lorem(6),
      lorem(3), lorem(5), lorem(9),
    ),
    caption: [Judul Tabel],
  )
}
#figure(rect(width: 4cm, height: 2cm), caption: [Judul Gambar])

= Tinjauan Pustaka

#lorem(20)

#appendix(title: [Instrumen Penelitian])[#lorem(20)]
