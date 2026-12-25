// guide spacing counts lines of 12 pt Times New Roman. one line is 13.8 pt.
#let preset = (
  meta: (
    name: "uds-fikes-2024",
    status: "unofficial",
    guide-url: "https://fikes.uds.ac.id/wp-content/uploads/2025/03/PEDOMAN-SKRIPSI-2024-2025_TTD-1.pdf",
    guide-year: 2024,
    contributor: "shuretokki",
    min-version: "0.3.0",
  ),
  options: (
    paper: "a4",
    margin: (top: 4cm, left: 4cm, bottom: 3cm, right: 3cm),
    university: "Universitas dr. Soebandi",
    faculty: "Fakultas Ilmu Kesehatan",
    text: (font: "Times New Roman", size: 12pt),
    footnote: (size: 10pt),
    paragraph: (indent: 1.27cm, leading: 0.49em, spacing: 0.49em),
    chapter: (
      numbering: "I",
      size: 12pt,
      above: 0pt,
      below: 47pt,
      page-break: true,
    ),
    section: (numbering: "1.1", size: 12pt, above: 47pt, below: 1.64em),
    subsection: (numbering: "1.1.1", size: 12pt, above: 1.64em, below: 1.64em),
    subsubsection: (numbering: "1)", size: 12pt, above: 1.64em, below: 1.64em),
    appendix: (divider-page: true, group-title: [LAMPIRAN]),
    page-numbers: (
      front: bottom + center,
      body: top + right,
      chapter-start: bottom + center,
      front-numbering: "i",
      appendix-count: "body",
    ),
    table: (size: 10pt, lines: "header", above: 1.64em, below: 1.64em),
    figure: (above: 47pt, below: 47pt),
    caption: (
      size: 12pt,
      gap: 0.49em,
      render: it => {
        set par(leading: 0.49em)
        grid(
          columns: 2,
          column-gutter: 0.3em,
          align: left,
          [#it.supplement #it.number], it.body,
        )
      },
    ),
    references: (leading: 0.49em, spacing: 1.64em),
    outlines: (
      contents: (leading: 0.49em, spacing: 0.49em),
      tables: (leading: 0.49em, spacing: 0.49em),
      figures: (leading: 0.49em, spacing: 0.49em),
      appendices: (leading: 0.49em, spacing: 0.49em),
    ),
    cover: (
      order: (
        "title",
        "subtitle",
        "kind",
        "logo",
        "students",
        "program",
        "faculty",
        strong[UNIVERSITAS dr. SOEBANDI],
        strong[JEMBER],
        "year",
      ),
      title: (size: 14pt),
      subtitle: (size: 14pt),
      kind: (size: 14pt),
      logo: (width: 5cm),
      students: (
        size: 12pt,
        weight: "bold",
        label: strong[Oleh:],
        id-label: "NIM",
        id-pos: "below",
      ),
    ),
  ),
  locks: (
    "paper": (reason: "Reports use A4 paper", page: 41),
    "margin": (
      reason: "Margins are 4 cm at the top and left, 3 cm at the bottom and right",
      page: 42,
    ),
    "text.font": (reason: "Body text uses Times New Roman", page: 42),
    "text.size": (reason: "Body text is 12 pt", page: 42),
    "footnote.size": (reason: "Footnotes are 10 pt", page: 43),
    "chapter.numbering": (
      reason: "Chapter numbers are uppercase Roman numerals",
      page: 46,
    ),
    "chapter.size": (reason: "Chapter titles are 12 pt", page: 42),
    "chapter.page-break": (reason: "Chapters open on a new page", page: 43),
    "section.numbering": (
      reason: "Section numbers have two digits and no closing full stop",
      page: 46,
    ),
    "section.size": (reason: "Section titles are 12 pt", page: 42),
    "subsection.numbering": (
      reason: "Subsection numbers have three digits and no closing full stop",
      page: 46,
    ),
    "subsection.size": (reason: "Subsection titles are 12 pt", page: 42),
    "appendix.divider-page": (
      reason: "Appendices open with a page that shows only their title",
      page: 36,
    ),
    "page-numbers.front": (
      reason: "Front page numbers are at the bottom center",
      page: 48,
    ),
    "page-numbers.front-numbering": (
      reason: "Front page numbers are lowercase Roman numerals",
      page: 48,
    ),
    "page-numbers.body": (
      reason: "Page numbers are at the top right",
      page: 48,
    ),
    "page-numbers.chapter-start": (
      reason: "Pages that open a chapter have a number at the bottom center",
      page: 48,
    ),
    "page-numbers.appendix-count": (
      reason: "Appendix pages continue body page numbers",
      page: 48,
    ),
    "table.lines": (
      reason: "Tables have lines only around a header row and at their end",
      page: 48,
    ),
    "caption.size": (reason: "Table titles are 12 pt", page: 48),
    "cover.title.size": (reason: "A cover title is 14 pt", page: 45),
    "cover.kind.size": (reason: "A cover's document type is 14 pt", page: 45),
    "cover.logo.width": (reason: "A cover emblem is 5 cm wide", page: 45),
  ),
)
