# Tambahkan kampus Anda

Preset mengubah panduan penulisan kampus menjadi pengaturan Jilid.

Siapkan tautan publik ke panduan kampus Anda dan akun GitHub. Jangan ubah berkas di `src/`.

1. **Buat preset.** Siapkan [alat yang diperlukan](../.github/CONTRIBUTING.md#tools) terlebih dahulu. Jalankan `just new-preset <campus>-<year>`. Gunakan tahun yang tertera pada panduan. Jika fakultas punya panduan sendiri, gunakan nama `<campus>-<faculty>-<year>`. Perintah ini membuat `presets/<name>.typ` dan `tests/preset-<name>/test.typ`.
2. **Isi preset.** Isi `meta.contributor` dengan nama pengguna GitHub Anda. Isi `options.university` dengan nama universitas Anda dan `meta.guide-url` dengan tautan ke panduan. Baca panduan halaman demi halaman. Tambahkan hanya opsi yang disebutkan dalam panduan. Daftar lengkap opsi ada di [README](../README.md#configuration).
3. **Kunci aturan yang pasti.** Tambahkan kunci hanya jika panduan menetapkan nilai yang pasti. Tulis alasan singkat dan nomor halaman yang tercetak di panduan untuk setiap kunci.
4. **Uji preset.** Jalankan `just presets`. Perintah ini juga memperbarui tabel preset di README. Jalankan `just test-update preset-<name>`. Periksa semua gambar di folder `ref`, lalu jalankan `just check`.
5. **Buka pull request.** Sertakan tautan ke panduan. Di pull request, sebutkan nilai yang Anda pilih sendiri karena panduan tidak menetapkannya atau karena aturan dalam panduan saling bertentangan.

Jika Anda belum bisa menulis Typst, Anda bisa membuka [permintaan preset kampus](https://github.com/shuretokki/jilid/issues/new/choose). Sertakan tautan ke panduan kampus Anda.

Jangan sertakan logo, data mahasiswa, berkas panduan, atau teks yang disalin dari panduan.

Preset baru berstatus `unofficial`. Pengelola akan mengubah statusnya setelah pemeriksaan. Status `guide-based` berarti pengelola sudah membandingkan preset dengan panduan. Status ini tidak berarti kampus sudah menyetujui preset.

Anda tetap perlu memeriksa panduan terbaru dan bertanya kepada dosen pembimbing.

Aturan lengkap tersedia dalam bahasa Inggris di [University presets](./presets.md).
