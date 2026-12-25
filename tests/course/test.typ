// Several lecturers and students, with the kind above the title.
// The cover stays a report cover, even with the kind SKRIPSI.
// Chapters do not start on a new page.
// The program is above the university, and the faculty line is hidden.
// with `outlines.contents.indent: auto`, each chapter title follows its number.
#import "/lib.typ": *
#show: jilid.with(
  title: [Laporan Praktikum Basis Data],
  kind: [SKRIPSI],
  course: "Basis Data",
  lecturers: (
    (name: "Dosen Satu, S.Kom., M.Kom.", id: "100000000000000001"),
    (name: "Dosen Dua, S.T., M.T."),
  ),
  students: (
    (name: "Mahasiswa A", id: "1000000001"),
    (name: "Mahasiswa B", id: "1000000002"),
    (name: "Mahasiswa C"),
  ),
  cover-details: (([Kelompok], [3]), ([Kelas], [2024 A])),
  cover: (
    order: (
      "kind",
      "title",
      "subtitle",
      "cover-details",
      "logo",
      "course",
      "lecturers",
      "students",
      "program",
      "university",
      "year",
    ),
    kind: (fill: luma(90), tracking: 1pt),
    program: (upper: false),
    university: (upper: false),
  ),
  university: "Universitas Jilid Indonesia",
  faculty: "Fakultas Teknik",
  program: "Program Studi Teknik Informatika",
  year: "2026",
  chapter: (size: 14pt, above: 0pt, below: 12pt, page-break: false),
  code: (zebraw: false),
  outlines: (contents: (indent: auto)),
)

= Pertama

== Subbab Pertama

#lorem(20)

#figure(
  table(
    columns: (1fr, 2fr),
    lorem(2), lorem(8),
    lorem(3), lorem(6),
  ),
  caption: [Tabel],
)


```sql
SELECT * FROM mahasiswa;
```
= Kedua

#lorem(20)
