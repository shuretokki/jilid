#import "/src/preset.typ": installed-version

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
