// guide spacing counts lines of 12 pt Times New Roman. one line is 13.8 pt.
#let preset = (
  meta: (
    name: "unsri-2013",
    status: "unofficial",
    guide-url: "https://repository.unsri.ac.id/8422/1/Pedoman%20Penulisan%20Karya%20Ilmiah%20Unsri.pdf",
    guide-year: 2013,
    contributor: "shuretokki",
    min-version: "0.3.0",
  ),
  options: (
    paper: "a4",
    margin: (left: 4cm, rest: 3cm),
    university: "Universitas Sriwijaya",
    text: (font: "Times New Roman", size: 12pt),
    paragraph: (indent: 1cm, leading: 1.06em, spacing: 1.06em),
    chapter: (
      numbering: "1",
      size: 14pt,
      upper: true,
      above: 0pt,
      below: 33pt,
      page-break: true,
    ),
    section: (numbering: "1.1.", size: 12pt, above: 33pt, below: 1.06em),
    subsection: (
      numbering: "1.1.1.",
      size: 12pt,
      above: 33pt,
      after-heading: 1.06em,
      below: 1.06em,
    ),
    subsubsection: (
      numbering: "1.1.1.1.",
      size: 12pt,
      above: 33pt,
      after-heading: 1.06em,
      below: 1.06em,
    ),
    appendix: (align: right, group-title: none),
    footer: (right: "Universitas Sriwijaya", size: 12pt, weight: "regular"),
    page-numbers: (
      front: bottom + center,
      body: top + right,
      chapter-start: bottom + center,
      front-numbering: "i",
      edge: 1.5cm,
    ),
    table: (size: 11pt, lines: "horizontal", above: 33pt, below: 33pt),
    figure: (above: 33pt, below: 33pt),
    caption: (
      size: 12pt,
      render: it => {
        set par(leading: 0.49em, hanging-indent: 1cm)
        let line = [#it.supplement #it.number. #it.body]
        if it.kind == table { block(width: 100%, align(left, line)) } else {
          line
        }
      },
    ),
    outlines: (
      contents: (leading: 1.06em, spacing: 1.06em),
      tables: (min-items: 3, leading: 1.06em, spacing: 1.06em),
      figures: (min-items: 3, leading: 1.06em, spacing: 1.06em),
      code: (min-items: 3, leading: 1.06em, spacing: 1.06em),
      appendices: (min-items: 3, leading: 1.06em, spacing: 1.06em),
    ),
    cover: (
      order: (
        "kind",
        "title",
        "subtitle",
        "logo",
        "students",
        "program",
        "department",
        "faculty",
        "university",
        "year",
      ),
      title: (size: 16pt, weight: "bold", upper: true),
      subtitle: (size: 14pt),
      logo: (width: 4cm),
      students: (label: none, id-pos: "below"),
    ),
  ),
  locks: (
    "paper": (reason: "Reports use A4 paper", page: 7),
    "margin": (
      reason: "Margins are 4 cm on the left and 3 cm elsewhere",
      page: 8,
    ),
    "text.font": (reason: "Body text uses Times New Roman", page: 7),
    "text.size": (reason: "Body text is 12 pt", page: 7),
    "paragraph.indent": (reason: "Paragraphs start 1 cm in", page: 8),
    "chapter.numbering": (
      reason: "Chapter numbers are Arabic numerals",
      page: 7,
    ),
    "chapter.size": (reason: "Chapter titles are 14 pt", page: 7),
    "chapter.upper": (reason: "Chapter titles are in capitals", page: 15),
    "chapter.page-break": (reason: "Chapters open on a new page", page: 7),
    "section.size": (reason: "Section titles are 12 pt", page: 7),
    "subsection.size": (reason: "Subsection titles are 12 pt", page: 7),
    "appendix.align": (
      reason: "Appendix titles are at the top right",
      page: 24,
    ),
    "footer.right": (
      reason: "Footers show the university name on the right",
      page: 7,
    ),
    "footer.size": (reason: "Footer text is 12 pt", page: 7),
    "page-numbers.front": (
      reason: "Front page numbers are at the bottom center",
      page: 8,
    ),
    "page-numbers.front-numbering": (
      reason: "Front page numbers are lowercase Roman numerals",
      page: 8,
    ),
    "page-numbers.body": (
      reason: "Page numbers are at the top right",
      page: 8,
    ),
    "page-numbers.chapter-start": (
      reason: "Pages that open a chapter have a number at the bottom center",
      page: 8,
    ),
    "page-numbers.edge": (
      reason: "Page numbers are 1.5 cm from the page edge",
      page: 8,
    ),
    "table.lines": (reason: "Tables have no vertical lines", page: 18),
    "outlines.tables.min-items": (
      reason: "A table list needs at least three tables",
      page: 14,
    ),
    "outlines.figures.min-items": (
      reason: "A figure list needs at least three figures",
      page: 14,
    ),
    "outlines.appendices.min-items": (
      reason: "An appendix list needs at least three appendices",
      page: 14,
    ),
    "cover.title.size": (reason: "A cover title is 16 pt", page: 7),
    "cover.logo.width": (reason: "A cover logo is 4 cm wide", page: 10),
  ),
)
