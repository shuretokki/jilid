// > Compile-only.
#import "/lib.typ": appendix, frontmatter, jilid
#import "/src/config.typ": defaults
#import "/src/pages/footer.typ": number-position
#import "/src/state.typ": section
#import "/src/utils.typ": prefixed

#let br = linebreak()
#assert.eq(prefixed("PRODI", "Fisika", sep: br), [PRODI#br#"Fisika"])
#assert.eq(
  prefixed("PROGRAM STUDI", [Program Studi Ilmu Fisika], sep: br),
  [#"Program Studi"#br#"Ilmu Fisika"],
)
#assert.eq(prefixed("PRODI", "Prodi Fisika"), "Prodi Fisika")
#assert.eq(prefixed(rect(), circle(), sep: br), [#rect()#br#circle()])

#let numbers = (body: bottom + right, appendix-count: "front")
#let cfg = (
  appendix: defaults.appendix,
  page-numbers: defaults.page-numbers + numbers,
)

#let tbl(name) = figure(table([#name]), caption: [#name])

#show: jilid.with(
  title: [Judul],
  paper: "a5",
  chapter: (page-break: "odd"),
  footnote: (size: 7pt),
  footer: (right: [#metadata(none)<footer-mark>Kaki]),
  outlines: (
    tables: (title: [#metadata(none)<table-list>Tables], min-items: 3),
    figures: (title: [#metadata(none)<figure-list>Figures], min-items: 2),
  ),
  page-numbers: numbers,
  references: (title: none),
  bibliography: {
    context [#metadata(number-position(cfg, section.get()))<references-number>]
    bibliography("/tests/assets/refs.bib", full: true)
  },
)

#frontmatter(title: [Prakata])[#metadata(none)<preface>]

= Satu <one>
#metadata(none)<one-text>
Isi.#footnote[#metadata(none)<note>#context [#metadata(text.size)<note-size>]Catatan.]
#tbl[A] #tbl[B]
#figure(rect(), caption: [C]) #figure(rect(), caption: [D])

= Dua <two>
#metadata(none)<two-text>
#pagebreak()
#metadata(none)<two-end>Akhir.

= Tiga <three>
#metadata(none)<three-text>

#appendix(title: [Data])[#metadata(none)<first-appendix>]
#appendix(title: [Foto])[
  #metadata(none)<second-appendix>
  #context [#metadata(number-position(cfg, section.get()))<appendix-number>]
  #let own = cfg + (page-numbers: cfg.page-numbers + (appendix: none))
  #context [#metadata(number-position(own, section.get()))<own-number>]
]

#context {
  let page(label) = locate(label).page()
  let count(label) = counter(std.page).at(label).first()
  let one = page(<one-text>)

  assert.eq(page(<preface>), 2)
  assert(calc.odd(one))
  assert.eq(count(<one-text>), 1)
  assert.eq(page(<one>), one)
  assert.eq((page(<two-text>), count(<two-text>)), (one + 2, 3))
  assert.eq(page(<two-end>), one + 3)
  assert.eq((page(<three-text>), count(<three-text>)), (one + 4, 5))
  assert(calc.odd(page(<first-appendix>)))
  assert.eq(page(<second-appendix>), page(<first-appendix>) + 1)
  assert.eq(count(<first-appendix>), one - 1)
  assert.eq(query(<appendix-number>).first().value, bottom + center)
  assert.eq(query(<own-number>).first().value, none)
  assert.eq(query(<references-number>).first().value, bottom + center)

  let footers = query(<footer-mark>).map(m => m.location().page())
  assert(one in footers and one + 3 in footers)
  assert(one + 1 not in footers and one + 5 not in footers)

  assert.eq(query(<note-size>).first().value, 7pt)
  assert.eq(query(<table-list>).len(), 0)
  assert(query(<figure-list>).len() > 0)
}
