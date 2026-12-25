// tables 1 to 4 must have three lines: above and below a header, and at their end.
// table 5 must keep its own borders.
#import "/lib.typ": jilid
#show: jilid.with(
  paper: "a5",
  outlines: (order: ()),
  table: (lines: "header", header: (weight: "bold")),
)

#let rows = (lorem(3), lorem(6), lorem(4), lorem(5))
#let head = ([Kolom 1], [Kolom 2])

= Tabel

#table(
  columns: (1fr, 2fr),
  table.header(..head),
  ..rows,
)
#table(columns: (1fr, 2fr), ..head, ..rows)
#table(
  columns: (1fr, 2fr),
  table.header(table.cell(colspan: 2)[Dua Baris Judul], ..head),
  ..rows,
)
#table(
  columns: (1fr, 2fr),
  table.header(..head),
  ..rows,
  table.footer([Jumlah], [2]),
)
#table(
  columns: (1fr, 2fr),
  stroke: 0.5pt + gray,
  table.header(..head),
  ..rows,
)
