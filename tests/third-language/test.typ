// > Compile-only.
#import "/lib.typ": frontmatter, jilid
#import "/src/utils.typ": plain

#show link: it => [#metadata(plain(it.body)) <translated-reference>#it]
#show table.cell: it => {
  [#metadata((name: plain(it.body), stroke: it.stroke)) <cell-stroke>]
  it
}
#show: jilid.with(
  lang: "de",
  title: [Bericht],
  course: [Informatik],
  cover: (
    order: ("title", "course", table([Deckblatt])),
    course: (label: [Kurs]),
  ),
  chapter: (label: "Kapitel"),
  section: (label: "Abschnitt"),
  appendix: (label: "Anhang", short-label: "A", group-title: [Anhänge]),
  figure: (label: "Abbildung"),
  table: (label: "Tabelle", lines: "none"),
  equation: (label: "Gleichung"),
  code: (label: none),
  page-numbers: (label: "Seite", front-numbering: n => [S#n]),
  outlines: (order: ("contents",), contents: (title: [Inhalt])),
  bibliography: bibliography("/tests/assets/refs.bib", full: true),
  references: (title: [Literatur], leading: 0.5em, spacing: 1em),
)

#frontmatter(title: [Zusammenfassung], label: <summary>)[Kurzer Bericht.]

= Einleitung

Siehe @summary.

#figure(rect(width: 2cm, height: 1cm), caption: [Skizze]) <sketch>
#figure(
  table(
    columns: 2,
    [Name], [Wert],
    [A], [1],
  ),
  caption: [Messung],
) <measurement>
$ x = 1 $ <equation>

Siehe @sketch, @measurement und @equation.

#context {
  let refs = query(<translated-reference>).map(m => m.value)
  assert("Zusammenfassung (Seite S1)" in refs)
  let names = query(heading).map(h => plain(h.body))
  assert("Inhalt" in names and "Literatur" in names)
  let cells = query(<cell-stroke>).map(m => m.value)
  assert.eq(cells.find(c => c.name == "Deckblatt").stroke, stroke())
  assert.eq(cells.find(c => c.name == "Wert").stroke, none)
}
