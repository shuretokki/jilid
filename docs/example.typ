#import "@preview/jilid:0.3.0": (
  appendix, frontmatter, jilid, signature, signatures, zebraw,
)

#show: jilid.with(
  title: [Sistem Informasi Peminjaman Ruang Kelas Berbasis Web],
  kind: [Laporan Praktikum],
  course: "Rekayasa Perangkat Lunak",
  lecturers: (name: "Nama Dosen, S.T., M.Kom.", id: "100000000000000001"),
  students: (name: "Nama Mahasiswa", id: "1000000001"),
  program: "Teknik Informatika",
  faculty: "Teknik",
  university: "Universitas Jilid Indonesia",
  year: "2026",
  // this university and its logo are made up. use your own here.
  logo: image("logo.svg"),
  cover: (logo: (width: 4.5cm)),
  bibliography: bibliography("refs.bib", style: "ieee"),
  // section: (numbering: "A."),
  // subsection: (numbering: "1."),
  page-numbers: (
    front: bottom + right,
    body: bottom + right,
    chapter-start: bottom + right,
  ),
  footer: (
    left: [Sistem Informasi Peminjaman Ruang Kelas],
    line: true,
    weight: "regular",
    fill: luma(90),
  ),
  table: (header: (fill: luma(235), weight: "bold")),
)

#frontmatter(title: [Contoh Lembar Pengesahan])[
  #v(1cm)
  #signatures(
    header: [Kota, 1 Januari 2026 \ Mengetahui,],
    signature(
      role: [Koordinator],
      name: "Nama Koordinator",
      id: "100000000000000001",
    ),
    signature(
      role: [Mahasiswa],
      name: "Nama Mahasiswa",
      id-label: "NIM",
      id: "1000000001",
    ),
  )
  #v(1cm)
  #signatures(
    header: [Menyetujui,],
    signature(
      role: [Koordinator],
      name: "Nama Koordinator",
      id: "100000000000000003",
    ),
  )
]

#frontmatter(title: [Abstrak])[
  Sebelum aplikasi web digunakan, staf mencatat peminjaman ruang kelas di satu fakultas dengan tangan di buku catatan. Kadang-kadang dua kelompok memesan ruang yang sama pada waktu yang sama. Penelitian ini mencakup studi pustaka, wawancara dengan tiga staf, pembuatan prototipe, dan pengujian. Waktu tunggu diamati selama lima minggu sebelum dan lima minggu sesudah peluncuran. Rata-rata waktu tunggu turun dari 18,4 menjadi 3,2 menit per peminjaman, atau berkurang 82,6 persen. Sebanyak 23 dari 24 skenario uji lulus (95,8 persen). Satu skenario gagal karena pesan pengingat terlambat. Aplikasi memperpendek waktu tunggu dan menolak pemesanan pada jadwal yang sudah terisi.

  *Kata kunci:* sistem informasi, peminjaman ruang, aplikasi web.
]

#frontmatter(title: [Abstract])[
  #set text(lang: "en")
  Before the web application was introduced, staff at one faculty recorded classroom bookings by hand in a logbook. Two groups sometimes booked the same room for the same time. The study included a literature review, interviews with three staff members, prototyping, and testing. Booking wait times were observed for five weeks before and five weeks after launch. The mean wait fell from 18.4 to 3.2 minutes per booking, a reduction of 82.6 percent. Of 24 test scenarios, 23 passed (95.8 percent). One failed because a reminder arrived late. The application shortened wait times and rejects bookings for occupied slots.

  _*Keywords:*_ information system, room booking, web application.
]

#frontmatter(title: [Kata Pengantar])[
  Penulis mengucapkan terima kasih kepada dosen pembimbing atas arahan dan masukan selama penyusunan laporan ini. Penulis juga berterima kasih kepada staf fakultas yang telah meluangkan waktu untuk menjelaskan cara pencatatan peminjaman ruang kelas dalam wawancara.

  Sejak penelitian ini dimulai, keluarga selalu memberi semangat kepada penulis. Dukungan itu membantu penulis menjalani seluruh proses penelitian hingga laporan ini selesai. Untuk perhatian dan dukungan selama masa itu, penulis menyampaikan terima kasih kepada keluarga.
]

= Pendahuluan <bab-pendahuluan>

== Latar Belakang

Peminjaman ruang kelas di satu fakultas semula dicatat dengan tangan oleh staf di buku catatan. Dalam pencatatan ini, dua kelompok kadang-kadang memesan ruang yang sama untuk waktu yang sama. Staf harus segera mengatur ulang pemakaian ruang kelas ketika dua pemesanan bertabrakan. Mahasiswa dari kedua kelompok perlu membicarakan kembali dengan staf ruang mana yang bisa mereka pakai saat itu.

Setelah aplikasi web diluncurkan, mahasiswa memilih ruang kelas dan waktu peminjaman di aplikasi. Jika ruang itu sudah dipesan pada waktu yang dipilih, aplikasi menolak pemesanan. Penelitian ini membandingkan waktu tunggu per peminjaman selama lima minggu sebelum peluncuran dan lima minggu sesudahnya. Fungsi aplikasi juga diuji untuk melihat apakah hasilnya sesuai dengan skenario yang digunakan dalam pengujian.

== Rumusan Masalah

+ Bagaimana aplikasi web menangani pemesanan ruang kelas pada jadwal yang sudah terisi?
+ Bagaimana perubahan rata-rata waktu tunggu per peminjaman setelah aplikasi diluncurkan?
+ Bagaimana hasil pengujian fungsi aplikasi peminjaman ruang kelas?

== Tujuan

+ Menjelaskan cara aplikasi web menolak pemesanan ruang kelas pada jadwal yang sudah terisi.
+ Membandingkan rata-rata waktu tunggu per peminjaman sebelum dan sesudah aplikasi diluncurkan.
+ Menilai fungsi aplikasi berdasarkan hasil pengujian dan mencatat skenario yang gagal.

= Tinjauan Pustaka <bab-tinjauan>

== Landasan Teori

Knuth membahas tata letak dan penyusunan huruf dalam The TeXbook @knuth1986-bg. Artikel yang dikutip memperlihatkan bentuk rujukan dalam contoh laporan ini @einstein1905. Dalam pembahasan peminjaman ruang kelas, ketersediaan ditentukan untuk pasangan ruang dan waktu. Ruang kelas hanya bisa dipesan jika belum ada orang lain yang memesannya pada waktu itu.

=== Aplikasi Web

Aplikasi web adalah perangkat lunak yang digunakan melalui peramban. Dalam peminjaman ruang kelas, mahasiswa dapat memilih ruang dan waktu pada aplikasi tersebut. Aplikasi web sesuai untuk tugas ini karena pilihan mahasiswa dapat langsung diperiksa berdasarkan jadwal peminjaman. Jika ruang sudah terisi pada waktu yang dipilih, aplikasi menolak pemesanan itu.

Cara menghitung rata-rata waktu tunggu per peminjaman dinyatakan dalam @persamaan-tunggu.

$ overline(t) = 1 / n sum_(i=1)^n t_i $ <persamaan-tunggu>

== Perbandingan Pendekatan

Perbandingan dalam @tabel-terdahulu mencakup pencatatan di buku, pencatatan di lembar kerja bersama, dan pemesanan melalui aplikasi. Tiap pendekatan menggunakan media pencatatan yang berbeda dan memiliki kelemahan dalam penggunaannya.

#figure(
  table(
    columns: (1fr, 1fr, 1.4fr),
    align: left,
    table.header([Pendekatan], [Media], [Kelemahan]),
    [Pencatatan dengan tangan],
    [Buku catatan],
    [Jadwal dapat bertumpang tindih],

    [Pencatatan bersama],
    [Lembar kerja bersama],
    [Benturan jadwal perlu diperiksa jika lembar kerja tidak memvalidasi isian],

    [Pemesanan melalui aplikasi],
    [Catatan pemesanan dalam aplikasi],
    [Pemesanan memerlukan akses ke aplikasi],
  ),
  caption: [Perbandingan cara pencatatan peminjaman],
) <tabel-terdahulu>

= Metode <bab-metode>

== Alur Sistem

#figure(
  {
    import "@preview/fletcher:0.5.8": diagram, edge, node, shapes
    diagram(
      node-stroke: 0.6pt,
      spacing: (2.5em, 1.6em),
      node((0, 0), [Mulai], shape: shapes.pill),
      edge("-|>"),
      node((0, 1), [Pilih ruang dan jam]),
      edge("-|>"),
      node((0, 2), [Ruang tersedia?], shape: shapes.diamond),
      edge("-|>", [Ya]),
      node((0, 3), [Pesan ruang]),
      edge("-|>"),
      node((0, 4), [Selesai], shape: shapes.pill),
      edge(
        (0, 2),
        (1, 2),
        (1, 1),
        (0, 1),
        "-|>",
        [Tidak],
        label-pos: 0.1,
        label-side: right,
      ),
    )
  },
  caption: [Alur peminjaman ruang kelas],
) <gambar-alur>

Alur peminjaman pada @gambar-alur dimulai saat mahasiswa memilih ruang kelas dan waktu peminjaman. Aplikasi kemudian memeriksa ketersediaan ruang pada waktu tersebut. Jika jadwal masih kosong, aplikasi mencatat pemesanan. Jika jadwal sudah terisi, mahasiswa kembali memilih ruang atau waktu.

== Implementasi

#figure(
  zebraw(
    highlight-lines: (2,),
    ```python
    def pinjam(ruang, jam):
        if ruang.tersedia(jam):
            return ruang.pesan(jam)
        return None
    ```,
  ),
  kind: raw,
  caption: [Fungsi pemesanan ruang kelas],
) <kode-pinjam>

Fungsi pada @kode-pinjam memeriksa ruang dan waktu yang dipilih sebelum mencatat pemesanan. Fungsi hanya mencatat pemesanan jika jadwal ruang itu masih kosong. Jika jadwal sudah terisi, fungsi menolak pemesanan.

= Hasil dan Pembahasan

== Waktu Tunggu

Pada minggu pertama hingga kelima, rata-rata waktu tunggu sebelum peluncuran berturut-turut adalah 19, 18, 20, 17, dan 18 menit. Sesudah peluncuran, angkanya 4, 3, 3, 3, dan 3 menit. Data pada @tabel-waktu dan @gambar-grafik menunjukkan penurunan rata-rata dari 18,4 menjadi 3,2 menit per peminjaman, atau 82,6 persen.

#figure(
  table(
    columns: 3,
    align: center,
    inset: (x: 1em, y: 0.5em),
    table.header([Minggu], [Sebelum (menit)], [Sesudah (menit)]),
    [1], [19], [4],
    [2], [18], [3],
    [3], [20], [3],
    [4], [17], [3],
    [5], [18], [3],
    [*Rata-rata*], [*18,4*], [*3,2*],
  ),
  caption: [Rata-rata waktu tunggu per minggu],
) <tabel-waktu>

#figure(
  {
    let before = (19, 18, 20, 17, 18)
    let after = (4, 3, 3, 3, 3)
    let bar(n, paint) = stack(
      spacing: 0.3em,
      text(size: 8pt)[#n],
      rect(width: 0.7cm, height: n * 0.2cm, fill: paint),
    )
    let key(paint, body) = [#box(rect(
        width: 0.7em,
        height: 0.7em,
        fill: paint,
      )) #body]
    let (blue, teal) = (rgb("#1e3a8a"), rgb("#5eaaa8"))
    set text(size: 9pt)
    grid(
      columns: 5,
      column-gutter: 0.7cm,
      row-gutter: 0.5em,
      align: center + bottom,
      ..before
        .zip(after)
        .map(((a, b)) => stack(dir: ltr, spacing: 2pt, bar(a, blue), bar(
          b,
          teal,
        ))),
      ..range(1, 6).map(n => [Minggu #n]),
    )
    v(0.3em)
    [#key(blue)[Sebelum peluncuran] #h(1em) #key(teal)[Sesudah peluncuran]]
  },
  caption: [Perbandingan waktu tunggu peminjaman],
) <gambar-grafik>

== Pengujian

Pengujian fungsi mencakup 24 skenario. Dari jumlah itu, 23 skenario lulus, atau 95,8 persen. Satu skenario gagal karena pesan pengingat tiba terlambat. Contoh hasil pengujian tercantum dalam @lampiran-uji, termasuk pemesanan ruang yang tersedia, penolakan pemesanan pada jadwal yang sudah terisi, dan pembatalan pemesanan.

= Penutup

== Kesimpulan

Masalah pemesanan pada jadwal yang sama, yang dijelaskan di @bab-pendahuluan, ditangani dengan pemeriksaan ketersediaan sebelum pemesanan dicatat. Setelah aplikasi diluncurkan, rata-rata waktu tunggu turun dari 18,4 menjadi 3,2 menit per peminjaman. Sebanyak 23 dari 24 skenario uji lulus. Ketepatan waktu pengiriman pesan pengingat masih perlu diperbaiki.

== Saran

Perbaikan aplikasi dapat dipusatkan pada pengiriman pesan pengingat. Setelah perbaikan, pengujian ulang dapat memeriksa apakah pesan tiba pada waktu yang dijadwalkan. Skenario pemesanan, penolakan jadwal yang sudah terisi, dan pembatalan juga dapat diuji kembali.

#appendix(title: [Hasil Pengujian], label: <lampiran-uji>)[
  #figure(
    table(
      columns: (auto, 1fr, auto),
      align: (center, left, center),
      table.header([No], [Skenario], [Hasil]),
      [1], [Ruang yang tersedia berhasil dipesan], [Lulus],
      [2], [Pemesanan ruang pada jadwal yang sudah terisi ditolak], [Lulus],
      [3], [Pemesanan berhasil dibatalkan], [Lulus],
      [4], [Pesan pengingat tiba tepat waktu], [Gagal],
    ),
    caption: [Contoh hasil pengujian fungsi],
  )
]

#appendix(title: [Dokumentasi])[
  #figure(image("classroom.svg", width: 9cm), caption: [Ilustrasi ruang kelas])
]
