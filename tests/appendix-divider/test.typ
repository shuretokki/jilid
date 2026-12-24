// A divider page before appendices.
// Page 2 has only a centered title and no page number.
// The first appendix is on page 3 and has number 3.
#import "/lib.typ": appendix, jilid
#show: jilid.with(
  cover: none,
  paper: "a6",
  outlines: (order: ()),
  appendix: (divider-page: true, group-title: [LAMPIRAN]),
  page-numbers: (body: top + right),
)

= Satu

#lorem(20)

#appendix(title: [Kuesioner])[#lorem(20)]
#appendix(title: [Data])[#lorem(20)]
