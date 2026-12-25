// titles in each list must start at one place.
#import "/lib.typ": *
#show: jilid.with(chapter: (page-break: false))

= Bab dengan judul yang sangat panjang sehingga baris judulnya terlipat ke baris berikutnya

#for i in range(1, 12) {
  figure(rect(width: 1cm, height: 0.5cm), caption: [Gambar ke-#i])
}

#for i in range(2, 11) [
  = Bab #i
]

#for i in range(1, 12) {
  appendix(title: [Lampiran ke-#i])[]
}
