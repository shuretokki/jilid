// > Compile-only.
#import "/lib.typ": appendix, frontmatter, jilid, set-footer-text, signature
#import "/src/config.typ": defaults
#import "/src/pages/footer.typ": number-position
#import "/src/state.typ": section
#import "/src/utils.typ": plain

#let positions = (front: top + left, body: bottom + right, appendix: none)
#let cfg = (
  appendix: defaults.appendix,
  page-numbers: defaults.page-numbers + positions,
)
#show table.cell: it => {
  [#metadata((name: plain(it.body), stroke: it.stroke)) <cell-stroke>]
  it
}

#show: jilid.with(
  title: [#metadata(none) <hidden-cover>],
  cover: none,
  paper: "a5",
  page-numbers: positions
    + (front-numbering: n => [#n], appendix-count: "front", edge: 2cm),
  footer: (
    left: [Left #metadata(none) <footer-left>],
    center: [Center #metadata(none) <footer-center>],
    right: [Right #metadata(none) <footer-right>],
  ),
  table: (
    breakable: true,
    header: (weight: "bold", fill: luma(235)),
    lines: "horizontal",
    above: 4pt,
    below: 6pt,
  ),
  figure: (above: 5pt, below: 7pt),
  bibliography: bibliography(
    "/tests/assets/refs.bib",
    full: true,
    style: "apa",
  ),
  references: (title: none, leading: 0.5em, spacing: 1em),
  outlines: (
    order: ("figures", "tables", "contents", "code", "appendices"),
    figures: (
      title: [#metadata(none) <empty-figure-list>],
      leading: 0.8em,
      spacing: 1em,
    ),
    tables: (
      title: [Tables #metadata(none) <table-list>],
      leading: 0.5em,
      spacing: 1em,
    ),
    contents: (leading: 0.6em, spacing: 1em),
    code: (leading: 0.6em, spacing: 1em),
    appendices: (leading: 0.6em, spacing: 1em),
  ),
)

#frontmatter(title: [Front])[
  #context assert.eq(number-position(cfg, section.get()), top + left)
]

= Chapter

#context assert.eq(number-position(cfg, section.get()), bottom + center)

== Subsection with a title long enough to use more than one line in a narrow column

#pagebreak()
#set-footer-text[Changed #metadata(none) <footer-override>]
#context assert.eq(number-position(cfg, section.get()), bottom + right)

#figure(
  table(
    columns: 2,
    table.header(table.cell(colspan: 2)[Results]),
    [First #metadata(none) <first-cell>], [Start],
    ..range(40).map(n => ([Row #n], [Value])).flatten(),
    [Last #metadata(none) <last-cell>], [End],
  ),
  caption: [Long table],
)

#pagebreak()
#set-footer-text(none)

#set table(fill: (_, y) => if calc.odd(y) { luma(245) })
#table(
  columns: 2,
  [Name], [Score],
  [Ada], [10],
)

#{
  set table(stroke: red)
  table([Set stroke])
  table(
    stroke: blue,
    [Own stroke],
  )
}

#signature(role: table([Signature table]), name: [Name])

#figure(
  image("/tests/assets/logo.svg", width: 2cm),
  caption: [Unlisted],
  outlined: false,
)
#figure(raw("x", block: true), caption: [Code])

#appendix(title: [Appendix])[
  #context assert.eq(number-position(cfg, section.get()), bottom + center)
  #pagebreak()
  #context assert.eq(number-position(cfg, section.get()), none)
]

#context {
  assert(locate(<first-cell>).page() < locate(<last-cell>).page())
  assert.eq(query(<hidden-cover>), ())
  assert(query(heading).all(h => plain(h.body) != "DAFTAR PUSTAKA"))
  assert.eq(query(<empty-figure-list>), ())
  assert(query(<table-list>).len() > 0)
  let l = query(<footer-left>).first().location().position()
  let c = query(<footer-center>).first().location().position()
  let r = query(<footer-right>).first().location().position()
  assert(l.x < c.x and c.x < r.x)
  assert.eq(l.page, r.page)
  let pages = query(<footer-left>).map(m => m.location().page())
  assert(pages.last() > query(<footer-override>).first().location().page())

  let cells = query(<cell-stroke>).map(m => m.value)
  let find(name) = cells.find(c => c.name == name).stroke
  let sides = find("Ada")
  assert.eq(sides.left, none)
  assert.eq(sides.right, none)
  assert(sides.top != none and sides.bottom != none)
  assert.eq(find("Set stroke").paint, red)
  assert.eq(find("Own stroke").paint, blue)
  assert.eq(find("Signature table"), stroke())
}
