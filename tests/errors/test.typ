// > Compile-only.
// A bad option stops with a `jilid:` message that names the problem.
// Valid options that set only some keys compile.
#import "/lib.typ": appendices, appendix, frontmatter, jilid, signatures
#import "/src/config.typ": defaults
#import "/src/labels.typ": strings
#import "/src/pages/cover.typ": cover-entries, fit-cover
#import "/src/validate.typ": replaced-cover-options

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
#fails-with("unknown option `headings.h1.sise`", headings: (h1: (sise: 14pt)))
#fails-with("`headings.h1` expects a dictionary", headings: (h1: auto))
#fails-with("language `de` is not built in", lang: "de")
#fails-with(
  "cover labels for language",
  "`cover.course.label`",
  lang: "de",
  title: [Titel],
  course: [Kurs],
)
#fails-with("unknown `labels` key `tittle`", labels: (tittle: [X]))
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
#fails-with("`numbering.back` must be one of", numbering: (back: "Body"))
#fails-with(
  "`outlines.toc-indent` must be \"title\", auto or a length",
  outlines: (
    toc-indent: "left",
  ),
)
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
#fails-with("`cover.title.above` must be", cover: (title: (above: 50%)))
#fails-with("`cover.lecturers.id-pos` must be", cover: (
  lecturers: (id-pos: true),
))
#fails-with("`cover.render` must be auto or a function", cover: (render: [x]))
#for (path, replacement) in replaced-cover-options {
  let (group, key) = path.split(".")
  let args = ((group, ((key, none),).to-dict()),).to-dict()
  fails-with("`" + path + "` was replaced", replacement, ..args)
}
#fails-with("move `kind` in `cover.order`", cover: (kind-pos: "top"))
#fails-with("use `cover.order` for all blocks", cover: (
  institution-order: ("year",),
))
#fails-with("use `cover.students.label`", labels: (students: [By]))
#let msg = catch(() => signatures(headr: [x]))
#assert(
  msg != none and msg.contains("unknown argument(s) for `signatures`: `headr`"),
)
#fails-with("`labels.toc` takes the text itself", labels: (toc: (id: [ISI])))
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


// Valid options that set only some keys must not stop with an error.
#assert.eq(catch(() => jilid(headings: (h1: (size: 14pt)), [])), none)
#assert.eq(catch(() => jilid(labels: (toc: [ISI]), [])), none)
#assert.eq(catch(() => jilid(students: (name: [Budi *S*], id: "1"), [])), none)
#assert.eq(catch(() => jilid(lecturers: (name: "Dosen"), [])), none)
#assert.eq(
  catch(() => jilid(
    lang: "de",
    labels: strings.pairs().map(((key, entry)) => (key, entry.en)).to-dict(),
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
#let entries = cover-entries(defaults.cover + (order: order), cover-data, "de")
#assert.eq(entries.map(e => e.above), (2cm, 0.5cm, 0.5cm, 0.1cm))
#assert.eq((entries.at(2).draw)(1), [Own text])
#assert.eq(
  cover-entries(
    defaults.cover + (order: ("cover-details", "logo", "title")),
    cover-data + (cover-details: (([], []), (none, none))),
    "de",
  ).map(e => e.above),
  (2cm,),
)
#assert-error(
  () => cover-entries(defaults.cover, cover-data, "de"),
  "cover labels for language",
  "`cover.course.label`",
  "`cover.lecturers.label`",
  "`cover.students.label`",
  "`cover.students.id-label`",
)
#assert.eq(
  cover-entries(
    defaults.cover
      + (
        order: ("course", "lecturers"),
        course: defaults.cover.course + (label: none),
        lecturers: defaults.cover.lecturers + (label: [Dozent]),
      ),
    cover-data,
    "de",
  ).len(),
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
