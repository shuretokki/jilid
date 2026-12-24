// > Compile-only.
#import "/lib.typ": jilid
#import "/src/config.typ": defaults
#import "/src/preset.typ": installed-version, load-preset, resolve-options

#let preset-fixture = (
  meta: (
    name: "example-ft-2025",
    status: "guide-based",
    guide-url: none,
    guide-year: 2025,
    contributor: "Fixture",
    min-version: installed-version,
  ),
  options: (
    lang: "en",
    margin: "print",
    paper: "a5",
    university: [Example],
    faculty: [Engineering],
    chapter: (size: 16pt),
    footer: (size: 11pt, fill: gray),
    figure: (label: "Fig."),
    table: (label: "Tab."),
    page-numbers: (body: top + right),
    outlines: (contents: (depth: 4)),
    code: (zebraw: (lang: false)),
  ),
  locks: (:),
)
#let registry = (
  "example-ft-2025": preset-fixture,
  "example-ft-2024": preset-fixture
    + (
      meta: preset-fixture.meta + (name: "example-ft-2024", guide-year: 2024),
      options: (margin: "digital"),
    ),
  "example-ft-other-2026": preset-fixture,
)
#let locked-preset = (
  preset-fixture
    + (
      locks: (
        paper: (reason: "Use A5 paper", page: 27),
        "chapter.size": (reason: "Use 16 pt for chapter titles", page: 11),
        "footer.fill": (reason: "Use gray footer text", page: 12),
        "figure.label": (reason: "Use an abbreviated figure label", page: 13),
        "code.zebraw.lang": (reason: "Hide code language names", page: 14),
        "page-numbers.body": (
          reason: "Use a header number in chapters",
          page: 15,
        ),
        "outlines.contents.depth": (reason: "List four levels", page: 16),
      ),
    )
)
#let preset-with-group-lock = (
  preset-fixture
    + (
      locks: (
        chapter: (reason: "Use a fixed chapter title style", page: 11),
      ),
    )
)
#let cover-preset = (
  preset-fixture
    + (
      options: (cover: (title: (size: 16pt), order: ("title", "students"))),
      locks: (
        "cover.title.size": (reason: "Use 16 pt for cover titles", page: 10),
        "cover.order": (reason: "Use this cover order", page: 10),
      ),
    )
)

#let fails-with(run, ..parts) = {
  let msg = catch(run)
  assert(msg != none, message: "expected a preset error")
  assert(msg.contains("jilid: "), message: msg)
  for s in parts.pos() {
    assert(msg.contains(s), message: "expected " + repr(s) + " in: " + msg)
  }
}

#let resolved = resolve-options("example-ft", registry, (
  chapter: (below: 9pt),
  footer: (weight: "regular"),
  figure: (label: "Figure"),
  code: (zebraw: false),
))
#assert.eq(
  resolved.chapter,
  defaults.chapter + (size: 16pt, below: 9pt),
)
#assert.eq(resolved.section, defaults.section)
#assert.eq(
  resolved.footer,
  defaults.footer + (size: 11pt, weight: "regular", fill: gray),
)
#assert.eq(resolved.figure.label, "Figure")
#assert.eq(resolved.table.label, "Tab.")
#assert.eq(resolved.page-numbers.body, top + right)
#assert.eq(resolved.outlines.contents.depth, 4)
#assert.eq(resolved.code.zebraw, false)
#assert.eq(
  resolve-options(none, registry, (cover: (title: (size: 14pt)))).cover,
  defaults.cover + (title: defaults.cover.title + (size: 14pt)),
)
#assert.eq(catch(() => jilid(preset: cover-preset, [])), none)
#assert.eq(catch(() => jilid(preset: locked-preset, [])), none)
#assert.eq(resolve-options(locked-preset, registry, defaults), resolve-options(
  locked-preset,
  registry,
  (:),
))
#assert.eq(
  catch(() => jilid(preset: cover-preset, cover: (students: (columns: 2)), [])),
  none,
)
#let cover = resolve-options(cover-preset, registry, (
  cover: defaults.cover,
)).cover
#assert.eq(cover.title, defaults.cover.title + (size: 16pt))
#assert.eq(cover.order, ("title", "students"))
#let cover = resolve-options(cover-preset, registry, (
  cover: (students: (columns: 2)),
)).cover
#assert.eq(cover.title.size, 16pt)
#assert.eq(cover.students.columns, 2)
#fails-with(
  () => jilid(preset: cover-preset, cover: (title: (size: 14pt)), []),
  "locks `cover.title.size`",
  "Guide page 10",
)
#fails-with(
  () => jilid(preset: cover-preset, cover: (order: ("students",)), []),
  "locks `cover.order`",
)
#fails-with(
  () => jilid(preset: cover-preset, cover: none, []),
  "locks `cover.title.size`",
)
#assert.eq(
  resolve-options(cover-preset, registry, (cover: none), unlock: (
    "cover.title.size",
    "cover.order",
  )).cover,
  none,
)
#let hidden-cover = (
  preset-fixture
    + (
      options: (cover: none),
      locks: (cover: (reason: "Omit cover", page: 10)),
    )
)
#assert.eq(
  resolve-options(hidden-cover, registry, (cover: defaults.cover)).cover,
  none,
)
#fails-with(
  () => resolve-options(hidden-cover, registry, (cover: (title: (size: 16pt)))),
  "locks `cover`",
)
#assert.eq(
  resolve-options(
    hidden-cover,
    registry,
    (cover: (title: (size: 16pt))),
    unlock: (
      "cover",
    ),
  )
    .cover
    .title
    .size,
  16pt,
)
#assert.eq(
  resolve-options(
    cover-preset,
    registry,
    (cover: (order: ("students",))),
    unlock: (
      "cover.order",
    ),
  )
    .cover
    .order,
  ("students",),
)
#fails-with(
  () => resolve-options(
    preset-fixture + (options: (labels: (students: [By]))),
    registry,
    (:),
  ),
  "example-ft-2025",
  "`labels.students`",
  "`cover.students.label`",
)
#assert.eq(
  resolve-options(
    preset-fixture + (options: (code: (zebraw: false))),
    registry,
    (code: (zebraw: (lang: false))),
  )
    .code
    .zebraw,
  (lang: false),
)
#assert.eq(resolved.lang, "en")
#assert.eq(resolved.paper, "a5")
#assert.eq(resolved.university, [Example])
#assert.eq(resolved.faculty, [Engineering])
#assert.eq(resolved.margin, "print")
#assert.eq(resolve-options("example-ft-2024", registry, (:)).margin, "digital")
#assert.eq(
  resolve-options(preset-fixture, registry, (margin: "digital")).margin,
  "digital",
)
#assert.eq(
  resolve-options(preset-fixture, registry, (margin: auto)).margin,
  auto,
)
#assert.eq(resolve-options(none, registry, (margin: auto)).margin, auto)
#assert.eq(resolve-options(none, registry, (:)).chapter, defaults.chapter)
#assert.eq(resolve-options(none, registry, (:)).margin, "digital")
#assert.eq(catch(() => jilid([])), none)
#assert.eq(catch(() => jilid(preset: none, margin: auto, [])), none)
#assert.eq(
  resolve-options(preset-fixture, registry, (:)),
  resolve-options("example-ft-2025", registry, (:)),
)
#assert.eq(load-preset(preset-fixture, registry).meta.status, "unofficial")
#assert.eq(load-preset("example-ft-2025", registry).meta.status, "guide-based")

#fails-with(
  () => resolve-options("example-ft-2023", registry, (:)),
  "unknown preset",
  "example-ft-2023",
  "example-ft-2024",
  "example-ft-2025",
  "example-ft-other-2026",
)
#fails-with(() => jilid(preset: "missing", []), "No presets are bundled.")
#fails-with(
  () => resolve-options(preset-fixture, registry, (:), unlock: ("paper",)),
  "no preset lock for `paper`",
)
#fails-with(
  () => jilid(preset: locked-preset, paper: "a4", []),
  "`paper`",
  "Use A5 paper",
  "Guide page 27",
  "unlock: (\"paper\",)",
)
#assert.eq(
  resolve-options(locked-preset, registry, (paper: "a4"), unlock: (
    "paper",
  )).paper,
  "a4",
)
#assert.eq(
  catch(() => jilid(
    preset: locked-preset,
    paper: "a4",
    unlock: ("paper",),
    [],
  )),
  none,
)
#assert.eq(resolve-options(locked-preset, registry, (paper: "a5")).paper, "a5")
#fails-with(
  () => resolve-options(locked-preset, registry, (:), unlock: ("margin",)),
  "no preset lock for `margin`",
)
#fails-with(
  () => resolve-options(locked-preset, registry, (
    chapter: (size: 15pt),
  )),
  "chapter.size",
  "Use 16 pt for chapter titles",
  "Guide page 11",
)
#assert.eq(
  resolve-options(locked-preset, registry, (chapter: (below: 7pt))).chapter,
  defaults.chapter + (size: 16pt, below: 7pt),
)
#assert.eq(
  resolve-options(preset-with-group-lock, registry, (
    chapter: (below: defaults.chapter.below),
  )).chapter,
  defaults.chapter + (size: 16pt),
)
#fails-with(
  () => resolve-options(preset-with-group-lock, registry, (
    chapter: (below: 7pt),
  )),
  "chapter",
  "Use a fixed chapter title style",
)
#fails-with(
  () => resolve-options(locked-preset, registry, (
    footer: (fill: blue),
  )),
  "footer.fill",
)
#fails-with(
  () => resolve-options(locked-preset, registry, (figure: (label: "Figure"))),
  "figure.label",
)
#assert.eq(
  resolve-options(locked-preset, registry, (
    figure: (label: "Fig."),
    table: (label: "Table"),
  ))
    .table
    .label,
  "Table",
)
#fails-with(
  () => resolve-options(locked-preset, registry, (
    page-numbers: (body: bottom + center),
  )),
  "page-numbers.body",
)
#fails-with(
  () => resolve-options(locked-preset, registry, (
    outlines: (contents: (depth: 3)),
  )),
  "outlines.contents.depth",
)
#fails-with(
  () => resolve-options(locked-preset, registry, (code: (zebraw: false))),
  "code.zebraw.lang",
)
#fails-with(
  () => resolve-options(
    preset-fixture
      + (
        locks: (
          "chapter.below": (
            reason: "Use a fixed space below headings",
            page: 11,
          ),
        ),
      ),
    registry,
    (:),
  ),
  "chapter.below",
  "has no value in preset options",
)
#fails-with(
  () => resolve-options(
    preset-fixture + (locks: (paper: (reason: "Use A5 paper"))),
    registry,
    (:),
  ),
  "requires a `reason` string and a `page` number",
)
#fails-with(
  () => resolve-options(preset-fixture + (option: (:)), registry, (:)),
  "example-ft-2025",
  "unknown key `option`",
)
#fails-with(
  () => resolve-options(
    preset-fixture + (options: (title: [Title])),
    registry,
    (:),
  ),
  "example-ft-2025",
  "unknown option `title`",
)
#fails-with(
  () => resolve-options(
    preset-fixture
      + (
        options: (chapter: (sise: 16pt)),
      ),
    registry,
    (:),
  ),
  "example-ft-2025",
  "unknown option `chapter.sise`",
)
#let meta-without-status = preset-fixture.meta
#let _ = meta-without-status.remove("status")
#fails-with(
  () => resolve-options(
    "example-ft-2025",
    (
      "example-ft-2025": preset-fixture + (meta: meta-without-status),
    ),
    (:),
  ),
  "example-ft-2025",
  "meta.status",
)
#fails-with(
  () => resolve-options(
    preset-fixture
      + (
        meta: preset-fixture.meta + (min-version: "1000.0.0"),
      ),
    registry,
    (:),
  ),
  "requires Jilid 1000.0.0",
  "Installed version is " + installed-version,
)

#show: jilid.with(preset: preset-fixture, margin: auto)

= Example
