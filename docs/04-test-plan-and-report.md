# Rencana & Laporan Pengujian (Test Plan & Report) — SIM-Perpus

Dokumen ini menjadi panduan pengujian **SIM-Perpus** sebelum masuk tahap rilis dan demo UAS. Seluruh skenario disusun dari kebutuhan fungsional (`FR-01`–`FR-12`) dan kebutuhan nonfungsional (`NF-01`–`NF-05`) pada [`docs/01-srs.md`](01-srs.md) agar setiap fitur bisa dipastikan berjalan sesuai aturan bisnis.

---

## 1. Pengujian Fungsional (`TC-01` – `TC-15`)

Pengujian fungsional memakai format perilaku ***Given-When-Then***: kondisi awal (*Given*), aksi yang dilakukan pengguna (*When*), dan hasil yang seharusnya muncul (*Then*).

> [!NOTE]
> Saat pengujian dijalankan di lingkungan lokal maupun *staging*, ubah kolom **Status** menjadi `PASS` atau `FAIL`, lalu simpan bukti *screenshot* di folder `docs/assets/testing/`.

| ID TC | ID US | Skenario Pengujian | Given (Kondisi Awal) | When (Tindakan) | Then (Hasil Diharapkan) | Status |
| --- | --- | --- | --- | --- | --- | --- |
| **TC-01** | US-01 | Login Berhasil | Pengguna berada di halaman login dengan akun aktif yang sudah terdaftar. | Memasukkan ID (NIM/Username) dan kata sandi yang benar, lalu klik **Login**. | Sistem memvalidasi akun dan mengarahkan pengguna ke dasbor sesuai perannya (RBAC). | Pending |
| **TC-02** | US-01 | Login Gagal | Pengguna berada di halaman login. | Memasukkan ID atau kata sandi yang salah, lalu klik **Login**. | Sistem menolak akses masuk dan menampilkan pesan kesalahan login. | Pending |
| **TC-03** | US-02 | Melihat Detail Buku | Mahasiswa berada di halaman katalog koleksi. | Memilih dan menekan salah satu judul buku. | Muncul halaman detail berisi judul, penulis, penerbit, tahun terbit, nomor panggil, lokasi rak, dan stok aktual. | Pending |
| **TC-04** | US-03 | Mencari Daftar Buku | Mahasiswa berada di halaman katalog pencarian. | Mengetik kata kunci judul, penulis, atau kategori, lalu klik **Cari**. | Muncul daftar buku yang relevan beserta status ketersediaan stok secara *real-time*. | Pending |
| **TC-05** | US-04 | Simpan ke *Bookmark* | Mahasiswa sudah login dan membuka halaman detail buku. | Menekan tombol **Simpan / Bookmark**. | Buku tersimpan di daftar *bookmark* pribadi mahasiswa dan tidak duplikat. | Pending |
| **TC-06** | US-05 | Reservasi Daring Berhasil | Mahasiswa sudah login, akun aktif, bebas denda, pinjaman aktif `< 3` (reservasi belum dikonfirmasi tidak dihitung), dan `stok > 0`. | Menekan tombol **Reservasi** pada buku pilihan. | Sistem mencatat reservasi, menahan stok (`-1`) selama 1 × 24 jam, dan menampilkan Kode Reservasi Digital. | Pending |
| **TC-07** | US-05 | Reservasi Ditolak (Stok Habis) | Mahasiswa sudah login, tetapi stok buku = `0`. | Mencoba menekan tombol **Reservasi**. | Tombol nonaktif atau sistem menolak pengajuan dengan pemberitahuan stok sedang habis. | Pending |
| **TC-08** | US-06 | Melihat Status & Riwayat Pinjam | Mahasiswa sudah login ke akunnya. | Membuka menu **Status & Riwayat Peminjaman**. | Muncul daftar pinjaman aktif (jatuh tempo 7 hari kalender) beserta arsip riwayat peminjaman yang sudah selesai. | Pending |
| **TC-09** | US-07 | Konfirmasi Peminjaman | Petugas membuka halaman daftar pengajuan reservasi; akun mahasiswa aktif, tidak memiliki denda tertunggak, reservasi belum kedaluwarsa, dan pinjaman aktif masih `< 3`. | Memeriksa ulang status akun, tunggakan denda, masa berlaku reservasi, dan jumlah pinjaman aktif; lalu klik **Konfirmasi**. | Status transaksi berubah menjadi `dipinjam` dengan tanggal jatuh tempo 7 hari kalender ke depan. | Pending |
| **TC-10** | US-08 | Proses Pengembalian & Denda | Petugas membuka menu pengembalian dan menerima buku fisik. | Memasukkan NIM atau kode buku, lalu klik **Proses Pengembalian**. | Status berubah menjadi `selesai`, denda terhitung otomatis (`hari_telat × Rp1.000`), dan stok buku bertambah (`+1`). | Pending |
| **TC-11** | US-09 | Daftar Anggota Baru Berhasil | Petugas membuka formulir tambah anggota dan NIM belum terdaftar. | Mengisi Nama, NIM, Prodi, No. HP, dan Password awal, lalu klik **Simpan**. | Data anggota tersimpan dengan status `aktif` dan langsung bisa dipakai login. | Pending |
| **TC-12** | US-09 | Daftar Anggota Ditolak (NIM Duplikat) | Petugas membuka formulir tambah anggota dengan NIM yang sudah ada. | Mengisi formulir memakai NIM duplikat, lalu klik **Simpan**. | Sistem menolak penyimpanan dan menampilkan peringatan bahwa NIM sudah terdaftar. | Pending |
| **TC-13** | US-10 | Kelola Data Koleksi Buku | Petugas berada di halaman manajemen koleksi buku. | Menambah buku baru atau mengubah detail/stok, lalu klik **Simpan**. | Data berhasil tersimpan dan langsung diperbarui di halaman katalog pencarian. | Pending |
| **TC-14** | US-11 | Laporan Statistik Bulanan | Pengelola membuka halaman laporan statistik. | Memilih filter bulan dan tahun, lalu menampilkan laporan. | Muncul rekap jumlah peminjaman, pengembalian, dan total denda pada periode tersebut beserta opsi unduh/cetak. | Pending |
| **TC-15** | US-12 | Kirim & Balas *Chat* Bantuan | Mahasiswa dan petugas login di akun masing-masing. | Mahasiswa mengirim pertanyaan dan petugas membalas di menu *chat*. | Pesan tersimpan dan tampil berurutan sesuai waktu kirim di kedua sisi pengguna. | Pending |

---

## 2. Verifikasi Kebutuhan Nonfungsional (`NF-01` – `NF-05`)

Selain fitur, bagian ini dipakai untuk mengecek standar kualitas sistem — mulai dari keamanan hak akses sampai kecepatan dan tampilan di berbagai perangkat.

| ID NF | Aspek | Kriteria Lulus | Hasil Uji | Status |
| --- | --- | --- | --- | --- |
| **NF-01** | Keamanan (RBAC & *Hash*) | Akses langsung ke URL petugas/pengelola oleh mahasiswa ditolak (`403`), dan kata sandi di basis data tersimpan dalam bentuk *hash*. | *(Belum diuji)* | Pending |
| **NF-02** | Kinerja (*Performance*) | Waktu respons pencarian katalog dan pemuatan halaman `< 2 detik` pada beban uji. | *(Belum diuji)* | Pending |
| **NF-03** | Kebolehgunaan (*Usability*) | Perwakilan mahasiswa dan petugas dapat menyelesaikan alur utama tanpa bantuan teknis. | *(Belum diuji)* | Pending |
| **NF-04** | Ketersediaan (*Availability*) | Aplikasi *live* dapat diakses stabil dengan target *uptime* minimal `99,5%`. | *(Belum diuji)* | Pending |
| **NF-05** | Responsivitas & Peramban | Tampilan tetap rapi di layar HP maupun laptop pada Chrome, Firefox, dan Safari. | *(Belum diuji)* | Pending |
