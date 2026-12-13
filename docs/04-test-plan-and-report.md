# ✅ Test Plan & Test Report — SIM-Perpus

Dokumen pengujian berbasis skenario perilaku (*Given-When-Then*) untuk seluruh kebutuhan fungsional (`FR-01`–`FR-12`) dan kebutuhan nonfungsional (`NF-01`–`NF-05`) pada [`docs/01-srs.md`](01-srs.md).

---

## 1. Pengujian Fungsional (TC-01 s/d TC-15)

> Ubah kolom **Status** menjadi `✅ PASS` atau `❌ FAIL` setelah pengujian di lingkungan lokal/staging, lalu lampirkan bukti *screenshot* di folder `docs/assets/testing/`.

| ID TC | ID US | Skenario Pengujian | Given (Kondisi Awal) | When (Tindakan) | Then (Hasil Diharapkan) | Status |
|---|---|---|---|---|---|---|
| **TC-01** | US-01 | Login Berhasil | Pengguna di halaman login dengan akun aktif terdaftar. | Input ID (NIM/Username) & password valid lalu klik Login. | Sistem memvalidasi akun & mengarahkan ke dashboard sesuai peran (RBAC). | ⏳ Pending |
| **TC-02** | US-01 | Login Gagal | Pengguna di halaman login. | Input ID atau password salah lalu klik Login. | Sistem menolak akses & menampilkan pesan kesalahan login. | ⏳ Pending |
| **TC-03** | US-02 | Melihat Detail Buku | Mahasiswa di halaman daftar koleksi buku. | Memilih dan menekan salah satu judul buku. | Tampil halaman detail: judul, penulis, penerbit, tahun, nomor panggil, lokasi rak, & stok aktual. | ⏳ Pending |
| **TC-04** | US-03 | Mencari Daftar Buku | Mahasiswa di halaman katalog pencarian. | Mengetik kata kunci judul/penulis lalu klik Cari. | Tampil daftar buku yang relevan beserta status stok *real-time*. | ⏳ Pending |
| **TC-05** | US-04 | Simpan ke Bookmark | Mahasiswa membuka halaman detail buku (sudah login). | Menekan tombol Simpan / Bookmark. | Buku masuk ke daftar bookmark pribadi mahasiswa. | ⏳ Pending |
| **TC-06** | US-05 | Reservasi Daring Berhasil | Mahasiswa login, akun aktif, bebas denda, kuota < 3, stok > 0. | Menekan tombol Reservasi pada buku pilihan. | Sistem mencatat reservasi, stok berkurang sementara (-1) selama 1×24 jam, & terbit Kode Reservasi Digital. | ⏳ Pending |
| **TC-07** | US-05 | Reservasi Ditolak (Stok Habis) | Mahasiswa login, tetapi stok buku = 0. | Mencoba menekan tombol Reservasi. | Tombol nonaktif / sistem menolak & menampilkan info stok habis. | ⏳ Pending |
| **TC-08** | US-06 | Melihat Status & Riwayat Pinjam | Mahasiswa sudah login. | Membuka menu Status & Riwayat Peminjaman. | Tampil daftar pinjaman aktif (jatuh tempo 7 hari) & arsip riwayat selesai. | ⏳ Pending |
| **TC-09** | US-07 | Konfirmasi Peminjaman | Petugas di halaman daftar pengajuan reservasi. | Memverifikasi data peminjam & klik Konfirmasi. | Status transaksi berubah menjadi `dipinjam` dengan jatuh tempo 7 hari kalender. | ⏳ Pending |
| **TC-10** | US-08 | Proses Pengembalian & Denda | Petugas di menu pengembalian & menerima buku fisik. | Input NIM/kode buku lalu klik Proses Pengembalian. | Status berubah menjadi `selesai`, denda terhitung otomatis (`hari_telat × Rp1.000`), dan stok +1. | ⏳ Pending |
| **TC-11** | US-09 | Daftar Anggota Baru Berhasil | Petugas di form tambah anggota & NIM belum terdaftar. | Isi Nama, NIM, Prodi, No. HP, Password lalu klik Simpan. | Data tersimpan dengan status `aktif` & siap dipakai login. | ⏳ Pending |
| **TC-12** | US-09 | Daftar Anggota Ditolak (NIM Duplikat) | Petugas di form tambah anggota & NIM sudah ada. | Isi form dengan NIM duplikat lalu klik Simpan. | Sistem menolak penyimpanan & menampilkan pesan NIM sudah terdaftar. | ⏳ Pending |
| **TC-13** | US-10 | Kelola Data Koleksi Buku | Petugas di halaman manajemen koleksi buku. | Tambah buku baru atau ubah detail/stok lalu klik Simpan. | Data tersimpan & langsung tercermin di katalog pencarian. | ⏳ Pending |
| **TC-14** | US-11 | Laporan Statistik Bulanan | Pengelola di halaman laporan statistik. | Pilih filter bulan & tahun lalu tampilkan laporan. | Tampil rekap jumlah peminjaman, pengembalian, & total denda pada periode tersebut + opsi cetak/unduh. | ⏳ Pending |
| **TC-15** | US-12 | Kirim & Balas Chat Bantuan | Mahasiswa dan petugas login di akun masing-masing. | Mahasiswa kirim pertanyaan & petugas membalas di menu chat. | Pesan tersimpan & tampil kronologis di kedua sisi pengguna. | ⏳ Pending |

---

## 2. Verifikasi Kebutuhan Nonfungsional (NF-01 s/d NF-05)

| ID NF | Aspek | Kriteria Lulus | Hasil Uji | Status |
|---|---|---|---|---|
| **NF-01** | Keamanan (RBAC & Hash) | Akses URL petugas/pengelola oleh mahasiswa ditolak (403); password di DB berbentuk hash. | *(Catat hasil uji)* | ⏳ Pending |
| **NF-02** | Kinerja (*Performance*) | Waktu respons pencarian katalog < 2 detik pada beban uji. | *(Catat rata-rata ms)* | ⏳ Pending |
| **NF-03** | Kebolehgunaan (*Usability*) | Perwakilan mahasiswa & petugas dapat menyelesaikan alur utama tanpa bantuan. | *(Catat feedback)* | ⏳ Pending |
| **NF-04** | Ketersediaan (*Availability*) | Aplikasi live dapat diakses stabil (target uptime >= 99,5%). | *(Catat URL & uptime)* | ⏳ Pending |
| **NF-05** | Responsivitas & Browser | Tampilan rapi di layar *mobile* & *desktop* pada Chrome, Firefox, dan Safari. | *(Catat perangkat uji)* | ⏳ Pending |
