// page 2 must show only a centered title, without a page number.
// the first appendix must open page 3 as number 3.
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
