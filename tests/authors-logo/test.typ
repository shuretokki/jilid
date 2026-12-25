// A cover with a logo and 20 students under "Disusun oleh :".
// Automatic columns and 10pt student text keep the cover on one page.
#import "/lib.typ": *
#show: jilid.with(
  title: [Sistem Informasi Manajemen Data Kegiatan Kemahasiswaan Berbasis Web],
  kind: [Laporan Akhir Proyek],
  course: "Rekayasa Perangkat Lunak",
  lecturers: (name: "Nama Dosen, S.T., M.Kom.", id: "100000000000000001"),
  students: range(1, 21).map(i => (
    name: "Nama Mahasiswa " + str(i),
    id: "10000000" + str(i),
  )),
  program: "Teknik Informatika",
  faculty: "Teknik",
  university: "Universitas Jilid Indonesia",
  year: "2026",
  logo: image("/tests/assets/logo.svg"),
  cover: (
    logo: (width: 4cm),
    students: (size: 10pt, label: [Disusun oleh : \ Kelompok 3]),
  ),
  outlines: (order: ("tables", "figures", "code", "appendices")),
)

= Satu

#lorem(20)
