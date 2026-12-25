// a page number must share a row with footer text if its place is free.
#import "/lib.typ": jilid
#show: jilid.with(
  paper: "a5",
  page-numbers: (chapter-start: bottom + right, body: bottom + center),
  footer: (left: [Teks kiri], line: true, weight: "regular"),
  outlines: (order: ()),
)

= Satu

#lorem(20)

#pagebreak()

#lorem(20)
