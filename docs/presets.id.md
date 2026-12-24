# Tambahkan kampus Anda

Preset mengubah panduan penulisan kampus menjadi pengaturan Jilid.

Siapkan tautan publik ke panduan kampus Anda dan akun GitHub. Jangan ubah berkas di `src/`.

1. **Salin preset.** Siapkan [alat yang diperlukan](../.github/CONTRIBUTING.md#tools) terlebih dahulu. Salin `presets/unmul-fkip-2025.typ` ke `presets/<campus>-<year>.typ`. Gunakan tahun yang tertera pada panduan. Jika fakultas punya panduan sendiri, gunakan nama `<campus>-<faculty>-<year>`.
2. **Isi preset.** Ganti semua nilai di `meta`, `options`, dan `locks`. Baca panduan halaman demi halaman. Hapus opsi yang tidak disebutkan dalam panduan. Daftar lengkap opsi ada di [README](../README.md#configuration).
3. **Kunci aturan yang pasti.** Tambahkan kunci hanya jika panduan menetapkan nilai yang pasti. Tulis alasan singkat dan nomor halaman yang tercetak di panduan untuk setiap kunci.
4. **Uji preset.** Jalankan `just presets`. Salin `tests/preset-unmul-fkip/test.typ` ke `tests/preset-<name>/test.typ`, lalu pilih preset baru di berkas salinan. Jalankan `just test-update preset-<name>`. Periksa semua gambar di folder `ref`, lalu jalankan `just check`.
5. **Buka pull request.** Tambahkan satu baris ke tabel preset di [README](../README.md#bundled-presets). Sertakan tautan ke panduan. Di pull request, sebutkan nilai yang Anda pilih sendiri karena panduan tidak menetapkannya atau karena aturan dalam panduan saling bertentangan.

Jika Anda belum bisa menulis Typst, Anda bisa membuka permintaan fitur di GitHub. Sertakan tautan ke panduan kampus Anda.

Jangan sertakan logo, data mahasiswa, berkas panduan, atau teks yang disalin dari panduan.

Preset baru berstatus `unofficial`. Pengelola akan mengubah statusnya setelah pemeriksaan. Status `guide-based` berarti pengelola sudah membandingkan preset dengan panduan. Status ini tidak berarti kampus sudah menyetujui preset.

Anda tetap perlu memeriksa panduan terbaru dan bertanya kepada dosen pembimbing.

Aturan lengkap tersedia dalam bahasa Inggris di [University presets](./presets.md).
