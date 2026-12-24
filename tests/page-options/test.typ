// > Compile-only.
#import "/lib.typ": appendix, frontmatter, jilid, set-footer-text
#import "/src/config.typ": defaults
#import "/src/pages/footer.typ": number-position
#import "/src/state.typ": section

#let positions = (front: top + left, body: bottom + right, appendix: none)
#let cfg = (page-numbers: defaults.page-numbers + positions)

#show: jilid.with(
  title: [#metadata(none) <hidden-cover>],
  cover: none,
  paper: "a5",
  page-numbers: positions + (front-numbering: n => [#n]),
  footer: (
    left: [Left #metadata(none) <footer-left>],
    center: [Center #metadata(none) <footer-center>],
    right: [Right #metadata(none) <footer-right>],
  ),
  table: (breakable: true, header: (weight: "bold", fill: luma(235))),
  outlines: (
    order: ("figures", "tables"),
    figures: (title: [#metadata(none) <empty-figure-list>]),
    tables: (title: [Tables #metadata(none) <table-list>]),
  ),
)

#frontmatter(title: [Front])[
  #context assert.eq(number-position(cfg, section.get()), top + left)
]

= Chapter

#context assert.eq(number-position(cfg, section.get()), bottom + center)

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

#figure(rect(), caption: [Unlisted], outlined: false)

#appendix(title: [Appendix])[
  #context assert.eq(number-position(cfg, section.get()), bottom + center)
  #pagebreak()
  #context assert.eq(number-position(cfg, section.get()), none)
]

#context {
  assert(locate(<first-cell>).page() < locate(<last-cell>).page())
  assert.eq(query(<hidden-cover>), ())
  assert.eq(query(<empty-figure-list>), ())
  assert.eq(query(<table-list>).len(), 1)
  let l = query(<footer-left>).first().location().position()
  let c = query(<footer-center>).first().location().position()
  let r = query(<footer-right>).first().location().position()
  assert(l.x < c.x and c.x < r.x)
  assert.eq(l.page, r.page)
  let pages = query(<footer-left>).map(m => m.location().page())
  assert(pages.last() > query(<footer-override>).first().location().page())
}
