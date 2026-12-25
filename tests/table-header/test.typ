// > Compile-only.
// header weight must reach a first row with and without `table.header`.
#import "/lib.typ": jilid

#let head = context assert.eq(text.weight, "bold")
#let cell = context assert.eq(text.weight, "regular")

#for fill in (none, luma(225)) {
  show: jilid.with(
    table: (header: (fill: fill, weight: "bold")),
    outlines: (order: ()),
  )
  [= Tables]
  table(
    columns: 1,
    head,
    cell,
  )
  table(
    columns: 1,
    table.header(head),
    cell,
  )
}
