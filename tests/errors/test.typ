// > Compile-only.
#import "/lib.typ": appendices, appendix, frontmatter, jilid, signatures
#import "/src/config.typ": defaults
#import "/src/labels.typ": resolve
#import "/src/pages/cover.typ": cover-layout, fit-cover
#import "/src/pages/outlines.typ": heading-prefix
#import "/src/state.typ": sections
#import "/src/utils.typ": heading-number, plain
#import "/src/validate.typ": replaced-options

#let assert-error(run, ..parts) = {
  let msg = catch(run)
  assert(msg != none, message: "expected a jilid error")
  for s in parts.pos() {
    assert(msg.contains(s), message: "expected " + repr(s) + " in: " + msg)
  }
}

#let fails-with(..args) = {
  assert-error(() => jilid(..args.named(), []), ..args.pos())
}

#fails-with("unknown option `cover.titel-size`", cover: (titel-size: 20pt))
#fails-with("unknown option `chapter.sise`", "`size`", chapter: (sise: 14pt))
#fails-with("`chapter` expects a dictionary", chapter: auto)
#fails-with("`chapter.page-break` must be", "\"odd\"", chapter: (
  page-break: "even",
))
#fails-with("`appendix.divider-page` must be", appendix: (divider-page: "yes"))
#fails-with("`footnote.size` must be", footnote: (size: 0.8em))
#fails-with("`outlines.tables.min-items` must be", outlines: (
  tables: (min-items: 0),
))
#fails-with("unknown option `chapters`", chapters: (:))
#for group in defaults.keys() {
  let args = ((group, (sise: 12pt)),).to-dict()
  fails-with(
    "unknown option `" + group + ".sise`",
    "Valid options here",
    ..args,
  )
}
#fails-with(
  "language `de` is not built in",
  "`chapter.label`",
  "`section.label`",
  "`appendix.label`",
  "`appendix.short-label`",
  "`appendix.group-title`",
  "`code.label`",
  "`figure.label`",
  "`equation.label`",
  "`table.label`",
  "`page-numbers.label`",
  "`outlines.contents.title`",
  "`outlines.tables.title`",
  "`outlines.figures.title`",
  "`outlines.code.title`",
  "`outlines.appendices.title`",
  "`references.title`",
  "`cover.course.label`",
  lang: "de",
  title: [Titel],
  course: [Kurs],
  bibliography: bibliography("/tests/assets/refs.bib"),
)
#fails-with("`labels` was replaced", "`references.title`", labels: (
  tittle: [X],
))
#fails-with("`logo` must be content", logo: "x.png")
#fails-with("`bibliography` must be content", bibliography: "refs.bib")
#fails-with("(label, value) pair", cover-details: ([A], [B]))
#fails-with("`code.zebraw` must be", code: (zebraw: "yes"))
#fails-with("`margin` must be", margin: "wide")
#fails-with("`cover.students.columns` must be", cover: (students: (columns: 0)))
#fails-with("`footer.render` must be auto or a function", footer: (render: "x"))
#fails-with("`cover.students.id-pos` must be one of", cover: (
  students: (id-pos: "left"),
))
#fails-with("each entry of `students`", students: ("Budi",))
#fails-with("`students` must be a list", students: "Budi")
#fails-with("unknown option `footer.mode`", footer: (mode: "grid"))
#fails-with("`page-numbers.appendix-count` must be one of", page-numbers: (
  appendix-count: "Body",
))
#fails-with("`page-numbers.body` must be", page-numbers: (body: left + horizon))
#fails-with("`page-numbers.edge` must be", page-numbers: (edge: 2))
#fails-with("`references.title` must be", references: (title: 2))
#fails-with("`references.leading` must be", references: (leading: false))
#fails-with("`outlines.tables.spacing` must be", outlines: (
  tables: (spacing: none),
))
#fails-with("`figure.below` must be", figure: (below: "wide"))
#fails-with("`table.lines` must be one of", table: (lines: "vertical"))
#fails-with("`table.breakable` must be one of", table: (breakable: "yes"))
#fails-with("unknown option `table.header.fil`", "`fill`", table: (
  header: (fil: red),
))
#fails-with(
  "`outlines.contents.indent` must be \"title\", auto or a length",
  outlines: (contents: (indent: "left")),
)
#fails-with("`outlines.order` has unknown list", "Valid list names", outlines: (
  order: ("toc",),
))
#fails-with("`outlines.order` repeats list", outlines: (
  order: ("code", "code"),
))
#fails-with("unknown option `outlines.contents.titel`", "`title`", outlines: (
  contents: (titel: [X]),
))
#fails-with("`outlines.align-titles` must be one of", outlines: (
  align-titles: "page",
))
#fails-with("unknown option `cover.formal`", cover: (formal: true))
#fails-with("`cover.title` expects a dictionary", cover: (title: 20pt))
#fails-with(
  "`cover.order` has unknown block",
  "Valid block names",
  "cover-details",
  cover: (order: ("univ",)),
)
#fails-with(
  "`cover.order` repeats block",
  "Valid block names",
  "students",
  cover: (order: ("title", "title")),
)
#fails-with(
  "unknown option `cover.title.sise`",
  "Valid options here",
  "`size`",
  "`tracking`",
  cover: (title: (sise: 15pt)),
)
#fails-with(
  "unknown option `cover.logo.size`",
  "`width`",
  "`above`",
  cover: (logo: (size: 15pt)),
)
#fails-with("`cover.title.max-words`", cover: (title: (max-words: 0)))
#fails-with("`cover.title.pyramid`", cover: (title: (pyramid: 1)))
#fails-with("`cover.title.above` must be", cover: (title: (above: 50%)))
#fails-with("`cover.lecturers.id-pos` must be", cover: (
  lecturers: (id-pos: true),
))
#fails-with("`cover.render` must be auto or a function", cover: (render: [x]))
#for (path, replacement) in replaced-options {
  let keys = path.split(".")
  let old = if (
    path in ("outlines.tables", "outlines.figures", "outlines.appendices")
  ) { false }
  let val = if keys.len() == 1 { none } else {
    ((keys.last(), old),).to-dict()
  }
  let args = ((keys.first(), val),).to-dict()
  fails-with("`" + path + "` was replaced", replacement, ..args)
}
#fails-with(
  "these options were replaced:",
  "- `cover.kind-pos`: move `kind` in `cover.order`.",
  "- `typography.font-family`: use `text.font`.",
  "- `numbering.position`: use",
  cover: (kind-pos: "bottom"),
  typography: (font-family: "Times New Roman"),
  numbering: (position: "top"),
)
#let msg = catch(() => jilid(typography: (font-family: "A"), []))
#assert(msg != none and not msg.contains("- `typography`"))
#fails-with("move `kind` in `cover.order`", cover: (kind-pos: "top"))
#fails-with("use `cover.order` for all blocks", cover: (
  institution-order: ("year",),
))
#fails-with("use `cover.students.label`", labels: (students: [By]))
#fails-with("`include-cover` was replaced", "`title: []`", include-cover: true)
#let msg = catch(() => signatures(headr: [x]))
#assert(
  msg != none and msg.contains("unknown argument(s) for `signatures`: `headr`"),
)
#let msg = catch(() => frontmatter[= Kata Pengantar])
#assert(
  msg != none and msg.contains("use `title:` instead of `=` in `frontmatter`"),
)
#let msg = catch(() => appendix[= Data])
#assert(
  msg != none and msg.contains("use `title:` instead of `=` in `appendix`"),
)
#let msg = catch(() => appendix(label: "data")[])
#assert(msg != none and msg.contains("`appendix(label: ..)` must be a label"))
#let msg = catch(() => frontmatter(label: <x>)[x])
#assert(
  msg != none and msg.contains("`frontmatter(label: ..)` needs a `title`"),
)
#let msg = catch(() => frontmatter(title: [X], label: "x")[x])
#assert(
  msg != none and msg.contains("`frontmatter(label: ..)` must be a label"),
)
#let msg = catch(() => appendices[x])
#assert(
  msg != none and msg.contains("`appendices` is `appendix(title: [..])[..]`"),
)
#let msg = catch(() => frontmatter(numbering: "I", start-page: 3)[x])
#assert(
  msg != none and msg.contains("remove `numbering`, `start-page`"),
)


// valid options that set only some keys must compile.
#assert.eq(catch(() => jilid(chapter: (size: 14pt, tracking: 0.5pt), [])), none)
#assert.eq(catch(() => jilid(outlines: (contents: (title: [ISI])), [])), none)
#assert.eq(catch(() => jilid(students: (name: [Budi *S*], id: "1"), [])), none)
#assert.eq(catch(() => jilid(lecturers: (name: "Dosen"), [])), none)
#assert.eq(
  catch(() => jilid(
    lang: "de",
    chapter: (label: "Kapitel"),
    section: (label: "Abschnitt"),
    appendix: (label: "Anhang", short-label: "A", group-title: "Anhänge"),
    code: (label: none),
    figure: (label: "Abbildung"),
    equation: (label: "Gleichung"),
    table: (label: "Tabelle"),
    page-numbers: (label: "Seite", front-numbering: n => text(str(n))),
    outlines: (order: ("contents",), contents: (title: [Inhalt])),
    bibliography: bibliography("/tests/assets/refs.bib"),
    references: (title: [Literatur]),
    title: [Titel],
    course: [Kurs],
    cover: (course: (label: [Kurs])),
    [],
  )),
  none,
)

#let cover-data = (
  title: [Title],
  kind: [Kind],
  subtitle: [],
  cover-details: (([Blank], []), ([Also blank], none)),
  logo: none,
  course: [Course],
  lecturers: ((name: "Lecturer"),),
  students: ((name: "Student", id: 1),),
  university: [],
  faculty: [],
  department: [],
  program: [],
  year: [2000],
)
#let order = ("kind", "logo", "cover-details", [Own text], "title")
#let entries = cover-layout(
  defaults.cover + (order: order),
  cover-data,
  "de",
).entries
#assert.eq(entries.map(e => e.above), (2cm, 0.6cm, 0.6cm, 0.6cm))
#assert.eq((entries.at(2).draw)(1), [Own text])
#assert.eq(
  cover-layout(
    defaults.cover + (order: ("cover-details", "logo", "title")),
    cover-data + (cover-details: (([], []), (none, none))),
    "de",
  )
    .entries
    .map(e => e.above),
  (2cm,),
)
#assert.eq(
  cover-layout(defaults.cover, cover-data, "de").missing,
  (
    "cover.course.label",
    "cover.lecturers.label",
    "cover.students.label",
  ),
)
#assert.eq(
  cover-layout(
    defaults.cover
      + (
        order: ("course", "lecturers"),
        course: defaults.cover.course + (label: none),
        lecturers: defaults.cover.lecturers + (label: [Dozent]),
      ),
    cover-data,
    "de",
  )
    .entries
    .len(),
  2,
)

#jilid(
  title: [Title #metadata(none) <cover-title>],
  kind: [Kind #metadata(none) <cover-kind>],
  year: [2000 #metadata(none) <hidden-year>],
  cover: (order: ("kind", [Own text #metadata(none) <cover-own>], "title")),
  [],
)
#context {
  let kind = locate(<cover-kind>).position()
  let own = locate(<cover-own>).position()
  let title = locate(<cover-title>).position()
  assert.eq(kind.page, 1)
  assert.eq(title.page, kind.page)
  assert(kind.y < own.y and own.y < title.y)
  assert.eq(query(<hidden-year>), ())
}

#let chapter-options = (label: "BAGIAN", numbering: "1", size: 14pt)
#let heading-options = (
  chapter: defaults.chapter + chapter-options,
  section: defaults.section + (numbering: "A."),
  subsection: defaults.subsection + (numbering: "1."),
  subsubsection: defaults.subsubsection
    + (numbering: (..nums) => nums.pos().map(str).join("/")),
)
#let heading-config = resolve(defaults + heading-options + (lang: "id"))
#let default-config = resolve(defaults + (lang: "id"))
#assert.eq(
  plain([#heading-number(default-config, sections.main, (2, 1, 3, 4, 5))]),
  "2.1.3.4.5.",
)
#assert.eq(
  heading-number(heading-config + (section: (numbering: none)), sections.main, (
    2,
    1,
  )),
  none,
)

#{
  show link: it => [#metadata(plain(it.body)) <option-group-link>#it]
  show: jilid.with(
    chapter: chapter-options,
    section: (numbering: "A."),
    subsection: (numbering: "1."),
    subsubsection: heading-options.subsubsection,
    outlines: (contents: (depth: 5)),
  )

  [
    = First
    = Second <option-group-chapter>
    == Letters <option-group-section>
    === Local numbers <option-group-subsection>
    ==== Function <option-group-subsubsection>
    ===== Deeper <option-group-deep>
    @option-group-chapter @option-group-section @option-group-subsection
  ]

  context {
    for (id, want) in (
      (<option-group-chapter>, plain([BAGIAN 2])),
      (<option-group-section>, "A."),
      (<option-group-subsection>, "1."),
      (<option-group-subsubsection>, "2/1/1/1"),
      (<option-group-deep>, "2/1/1/1/1"),
    ) {
      assert.eq(plain(heading-prefix(heading-config, query(id).first())), want)
    }
    let refs = query(<option-group-link>).map(m => m.value)
    for want in (plain([BAGIAN 2]), "Bagian\u{a0}A", "Bagian\u{a0}1") {
      assert(want in refs, message: "missing reference " + repr(want))
    }
  }
}

#assert.eq(plain([Budi #[Santoso]]), "Budi Santoso")

#context {
  let entries = ((above: 2cm, draw: cols => block(height: (7 - cols) * 1cm)[]),)
  let size = (width: 10cm, height: 5cm)
  assert-error(
    () => fit-cover(entries, auto, size),
    "exceeds one page by",
    repr(1cm),
    "cover.students.columns",
  )
  let body = fit-cover(entries, auto, size + (height: 7cm))
  assert(calc.abs(measure(width: size.width, body).height - 7cm) < 0.01pt)
  let entries = (2cm, auto, 2fr).map(above => (
    above: above,
    draw: cols => block(height: 0.5cm)[],
  ))
  let body = fit-cover(entries, 1, size)
  assert(
    calc.abs(measure(width: size.width, body).height - size.height) < 0.01pt,
  )
}
