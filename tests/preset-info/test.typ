#import "/lib.typ": preset-info
#set page(width: 16cm, height: auto, margin: 1cm)

#let local = (
  meta: (
    name: "example-2025",
    guide-url: "https://example.com/guide.pdf",
    guide-year: 2025,
    contributor: "Fixture",
    min-version: "0.2.0",
    replaced-by: "example-2026",
  ),
  options: (
    paper: "iso-b5",
    margin: (left: 4cm, rest: 3cm),
    university: "Universitas Jilid Indonesia",
    paragraph: (leading: 1.06em),
    chapter: (size: 14pt, page-break: "odd"),
    caption: (render: it => it),
    cover: (
      order: ("title", "logo", "students", strong[KOTA], "university"),
      students: (label: [Oleh:]),
    ),
  ),
  locks: (
    "paper": (reason: "Reports use B5 paper", page: 27),
    "chapter.size": (reason: "Chapter titles are 14 pt", page: 11),
  ),
)

#preset-info(local)

#pagebreak()
// a preset without locks or a guide leaves those parts out.
#preset-info((
  meta: local.meta + (guide-url: none, guide-year: none, replaced-by: none),
  options: (cover: none),
  locks: (:),
))
