// titles in Daftar Gambar and Daftar Lampiran must start at one place.
#import "/lib.typ": *
#show: jilid.with(
  outlines: (
    contents: (chapter: (weight: "regular"), indent: 0cm),
    leader: none,
    align-titles: "shared",
  ),
)

= Pendahuluan

== Latar Belakang

#figure(rect(width: 3cm, height: 1cm), caption: [Gambar])

= Penutup

#appendix(title: [Dokumentasi])[]
