// titles 1.1.1 and 1.1.1.1 must sit close to a title above them.
// titles 1.1.2 and 1.1.3 must keep a wide gap after text or a list.
#import "/lib.typ": appendix, jilid
#show: jilid.with(
  paper: "a5",
  outlines: (order: ()),
  subsection: (above: 40pt, after-heading: 6pt, below: 6pt),
  subsubsection: (above: 40pt, after-heading: 6pt, below: 6pt),
  section: (below: 6pt),
  appendix: (align: right, group-title: none),
)

= Judul

#lorem(8)

== Subbab
=== Langsung Setelah Judul
==== Tingkat Keempat

#lorem(12)

=== Setelah Paragraf

- #lorem(5)

=== Setelah Daftar

#lorem(12)

#appendix(title: [Judul di Kanan])[#lorem(12)]
