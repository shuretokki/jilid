// > Compile-only.
// `page-numbers.edge` sets how far a number sits from its page edge.
// Footer text in the place of a bottom number goes above that number.
#import "/lib.typ": appendix, frontmatter, jilid

#let marked(n) = box(width: 12pt, height: 8pt)[
  #place(top + left, [#metadata(n) <number-top>])
  #place(bottom + left, [#metadata(n) <number-bottom>])
]

#show: jilid.with(
  paper: "a5",
  page-numbers: (
    front: bottom + center,
    appendix: top + right,
    front-numbering: marked,
    appendix-count: "front",
    edge: 2cm,
  ),
  footer: (center: [#metadata(none) <footer-text> Text]),
  outlines: (order: ()),
)

#let height-on(page, name) = (
  query(name).find(m => m.location().page() == page).location().position().y
)

#frontmatter(title: [Front])[
  #context {
    let page = here().page()
    let bottom-edge = height-on(page, <number-bottom>)
    assert(calc.abs(bottom-edge - 19cm) < 0.01pt)
    assert(height-on(page, <footer-text>) < height-on(page, <number-top>))
  }
]

#appendix(title: [Appendix])[
  #pagebreak()
  #context {
    let top-edge = height-on(here().page(), <number-top>)
    assert(calc.abs(top-edge - 2cm) < 0.01pt)
  }
]
