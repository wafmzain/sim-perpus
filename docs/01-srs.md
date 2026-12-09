# 📄 Software Requirements Specification (SRS) — SIM-Perpus

**Sistem Informasi Manajemen Perpustakaan (SIM-Perpus)**  
**Universitas Teknologi Bandung — Kelompok 4 TIF RP 25A (2026)**

---

## 1. Pendahuluan

### 1.1 Latar Belakang & Identifikasi Masalah
Berdasarkan hasil wawancara, kuesioner, dan observasi langsung di Perpustakaan Universitas Teknologi Bandung, terdapat lima permasalahan utama:
1. Mahasiswa tidak dapat memeriksa ketersediaan stok dan lokasi rak secara *real-time* sebelum berkunjung.
2. Anggota belum memiliki sarana mandiri untuk memantau pinjaman aktif, jatuh tempo, dan riwayat peminjaman.
3. Belum tersedia fasilitas reservasi peminjaman daring untuk mengamankan stok sementara sebelum pengambilan fisik.
4. Pendaftaran anggota baru, pengecekan status pinjaman, dan pencatatan sirkulasi di meja layanan memicu antrean pada jam sibuk.
5. Belum ada layanan *chat* bantuan daring antara anggota dan petugas, serta rekapitulasi laporan bulanan masih memakan waktu.

### 1.2 Tujuan Pengembangan
* Menyediakan pencarian katalog koleksi (buku fisik, jurnal cetak, referensi skripsi) beserta stok & lokasi rak *real-time*.
* Menyediakan reservasi peminjaman daring (*hold* 1×24 jam) dengan Kode Reservasi Digital.
* Memudahkan mahasiswa memantau pinjaman aktif, jatuh tempo, riwayat pinjaman, dan berkonsultasi via *chat*.
* Membantu petugas mengelola data anggota, inventaris koleksi, verifikasi reservasi, sirkulasi, dan perhitungan denda otomatis.
* Menyediakan laporan statistik sirkulasi bulanan bagi pengelola perpustakaan.

### 1.3 Batasan Sistem & Aturan Bisnis Baku
1. Aplikasi berbasis web responsif (*desktop* & *mobile*).
2. Tiga peran pengguna terpisah (RBAC): **Anggota (Mahasiswa)**, **Petugas Perpustakaan**, dan **Pengelola Perpustakaan**.
3. Jenis koleksi: **Buku Fisik**, **Jurnal Cetak**, dan **Referensi Skripsi** dengan *call number*, lokasi rak, dan nomor eksemplar unik.
4. Batas pengambilan reservasi daring: **1 × 24 jam** (batal otomatis & stok kembali tersedia bila melewati batas).
5. Pengambilan dan pengembalian fisik tetap dilakukan di meja layanan dengan verifikasi petugas.
6. Kuota maksimal: **3 eksemplar** per anggota; masa pinjam standar: **7 hari kalender**; denda keterlambatan: **Rp1.000 / hari / eksemplar**.
7. Tidak mencakup *payment gateway* denda maupun layanan pengiriman fisik buku.
8. Pelaporan berfokus pada rekapitulasi peminjaman, pengembalian, dan denda berdasarkan filter bulan dan tahun.

### 1.4 Model Proses Pengembangan
Pengembangan menerapkan **Model Agile + Prototype**:
* Iteratif bertahap per *sprint* untuk mempermudah pembagian kerja 5 anggota tim.
* Validasi antarmuka responsif (*smartphone* & *laptop*) sejak awal melalui purwarupa (*prototype*).

---

## 2. Stakeholder, Aktor & Hak Akses (RBAC)

| Aktor | Kredensial | Hak Akses & Wewenang |
|---|---|---|
| **Anggota Perpustakaan (Mahasiswa)** | NIM + Password | Pencarian katalog & detail buku (publik/login), kelola *bookmark*, ajukan/batalkan reservasi, pantau status & riwayat pinjam, kirim pesan *chat* bantuan. |
| **Petugas Perpustakaan** | Username + Password | Verifikasi kode reservasi, catat pinjam langsung, proses pengembalian & verifikasi denda, kelola data anggota (CRUD), kelola data koleksi & stok (CRUD), balas *chat* mahasiswa. |
| **Pengelola Perpustakaan** | Username + Password | Lihat dasbor ringkasan sirkulasi, filter laporan statistik bulanan (peminjaman, pengembalian, denda), unduh/cetak laporan. |

---

## 3. Kebutuhan Fungsional (Functional Requirements)

| ID | Fitur / Fungsi | Deskripsi Kebutuhan |
|---|---|---|
| **FR-01** | Autentikasi (Login) Pengguna | Login untuk mahasiswa (NIM), petugas, dan pengelola (Username/NIP) dengan kata sandi terenkripsi dan pemisahan hak akses (RBAC). |
| **FR-02** | Detail Informasi Buku | Menampilkan informasi lengkap koleksi: judul, penulis, penerbit, tahun terbit, nomor panggil, lokasi rak, dan stok aktual. |
| **FR-03** | Pencarian Katalog Buku | Pencarian berdasarkan kata kunci (judul, penulis, kategori) dengan status ketersediaan stok *real-time*. |
| **FR-04** | Simpan Buku (*Bookmark*) | Menyimpan, melihat daftar, dan menghapus koleksi pilihan pada daftar simpanan pribadi mahasiswa. |
| **FR-05** | Reservasi Peminjaman Daring | Mengajukan reservasi saat stok tersedia (`stok > 0`), menahan stok sementara (1×24 jam), dan menerbitkan Kode Reservasi Digital. |
| **FR-06** | Riwayat & Status Peminjaman | Menampilkan daftar pinjaman aktif, tanggal jatuh tempo, estimasi denda, dan riwayat pinjaman selesai. |
| **FR-07** | Konfirmasi Peminjaman Buku | Petugas memverifikasi kode reservasi atau mencatat pinjam langsung, lalu mengubah status transaksi menjadi `Dipinjam`. |
| **FR-08** | Pengembalian & Perhitungan Denda | Petugas memproses pengembalian berdasarkan NIM/kode buku, menghitung denda otomatis (`hari_telat × Rp1.000`), mengubah status menjadi `Selesai`, dan mengembalikan stok (+1). |
| **FR-09** | Manajemen Data Anggota | Petugas mendaftarkan, mengubah, dan menonaktifkan data anggota (Nama, NIM, Prodi, No. HP) dengan validasi keunikan NIM. |
| **FR-10** | Manajemen Data Koleksi Buku | Petugas menambah, mengubah informasi/stok, dan menghapus data koleksi buku (ditolak jika sedang dipinjam). |
| **FR-11** | Pelaporan Statistik Bulanan | Rekapitulasi transaksi peminjaman, pengembalian, dan denda berdasarkan filter bulan & tahun dengan opsi unduh/cetak. |
| **FR-12** | Layanan Pesan Bantuan (*Chat*) | Pesan teks dua arah antara mahasiswa dan petugas yang tersimpan secara kronologis. |

---

## 4. Kebutuhan Nonfungsional (Nonfunctional Requirements)

| ID | Kategori | Spesifikasi Terukur | Mekanisme Verifikasi |
|---|---|---|---|
| **NF-01** | Keamanan (*Security*) | Pembatasan akses berbasis peran (RBAC) dan penyimpanan kata sandi terenkripsi (*password hashing*). | Uji akses URL langsung antarperan & inspeksi kolom *password* di DB. |
| **NF-02** | Kinerja (*Performance*) | Waktu respons pencarian katalog & muat halaman **< 2 detik** hingga 100 pengguna bersamaan. | *Load testing* & pengukuran *response time*. |
| **NF-03** | Kebolehgunaan (*Usability*) | Antarmuka intuitif dan mudah digunakan tanpa pelatihan rumit. | *Usability testing* dengan perwakilan mahasiswa & petugas. |
| **NF-04** | Ketersediaan (*Availability*) | Beroperasi daring dengan target *uptime* minimal **99,5% / bulan**. | Pemantauan *uptime* server selama uji operasional. |
| **NF-05** | Kompatibilitas & Portabilitas | Desain responsif (*mobile* & *desktop*) pada Chrome, Firefox, dan Safari. | Pengujian lintas perangkat & lintas peramban. |

---

## 5. User Story & Matriks Prioritas

| ID US | ID FR | Ringkasan | High Priority (MVP / Inti) | Medium Priority | Low Priority |
|---|---|---|---|---|---|
| **US-01** | FR-01 | Autentikasi | Login NIM/Username + *hashed password* + RBAC | *Remember Me* & *show/hide password* | Log waktu login terakhir |
| **US-02** | FR-02 | Detail Buku | Info bibliografi, nomor panggil, lokasi rak, stok aktual | Abstrak / sinopsis ringkas | Ulasan / *rating* buku |
| **US-03** | FR-03 | Pencarian Katalog | Pencarian judul/penulis/kategori + stok *real-time* | Filter jenis koleksi & tahun terbit | *Autocomplete* pencarian |
| **US-04** | FR-04 | *Bookmark* | Tombol simpan & halaman daftar *bookmark* pribadi | Pengelompokan / catatan singkat | Ekspor *bookmark* ke PDF |
| **US-05** | FR-05 | Reservasi Daring | Validasi akun/denda/kuota, *hold* stok 24 jam, kode reservasi | Batal reservasi mandiri oleh mahasiswa | Notifikasi pengingat batas ambil |
| **US-06** | FR-06 | Status & Riwayat | Daftar pinjam aktif, jatuh tempo, arsip riwayat | Penanda warna mendekati jatuh tempo | Unduh bukti bebas pustaka |
| **US-07** | FR-07 | Konfirmasi Pinjam | Verifikasi kode reservasi & catat pinjam langsung | Cetak struk transaksi | *Scan barcode* KTM |
| **US-08** | FR-08 | Pengembalian & Denda | Proses kembali via NIM/kode, hitung denda otomatis, stok +1 | Rincian riwayat bayar denda | Peringatan keterlambatan di dasbor |
| **US-09** | FR-09 | Manajemen Anggota | CRUD anggota + nonaktifkan + validasi NIM unik | Cari & filter berdasarkan prodi | Reset password oleh petugas |
| **US-10** | FR-10 | Manajemen Koleksi | CRUD buku, lokasi rak, nomor eksemplar, stok | Filter berdasarkan rak/kategori | Impor massal CSV |
| **US-11** | FR-11 | Laporan Bulanan | Rekap tabel pinjam, kembali, & denda per bulan/tahun | Grafik tren + ekspor PDF/Excel | Perbandingan antarbulan/tahun |
| **US-12** | FR-12 | *Chat* Bantuan | Percakapan teks dua arah mahasiswa ↔ petugas | Indikator pesan belum dibaca (*unread*) | Template jawaban cepat petugas |

---

## 6. Requirements Traceability Matrix (RTM)

| ID FR | ID US | Nama Kebutuhan | Use Case | Model Proses & Aktivitas | Test Case |
|---|---|---|---|---|---|
| FR-01 | US-01 | Autentikasi & Manajemen Sesi | UC-01 | DFD Lv.0 (1.0); Activity UC-04 | TC-01, TC-02 |
| FR-02 | US-02 | Detail Informasi & Lokasi Rak | UC-02 | DFD Lv.0 (2.0) | TC-03 |
| FR-03 | US-03 | Pencarian Katalog & Stok Real-Time | UC-02 | DFD Lv.0 (2.0) | TC-04 |
| FR-04 | US-04 | Simpan Buku (*Bookmark*) | UC-03 | DFD Lv.0 (2.0) | TC-05 |
| FR-05 | US-05 | Reservasi Peminjaman Daring | UC-04 | DFD Lv.0 (3.0); DFD Lv.1 (3.1, 3.2); Activity UC-04 | TC-06, TC-07 |
| FR-06 | US-06 | Status & Riwayat Peminjaman | UC-05 | DFD Lv.0 (3.0); DFD Lv.1 (3.4) | TC-08 |
| FR-07 | US-07 | Konfirmasi Reservasi & Pinjam | UC-07 | DFD Lv.0 (3.0); DFD Lv.1 (3.3) | TC-09 |
| FR-08 | US-08 | Pengembalian & Hitung Denda | UC-08 | DFD Lv.0 (5.0); Activity UC-08 | TC-10 |
| FR-09 | US-09 | Manajemen Data Anggota | UC-09 | DFD Lv.0 (6.0) | TC-11, TC-12 |
| FR-10 | US-10 | Manajemen Data Koleksi Buku | UC-10 | DFD Lv.0 (7.0) | TC-13 |
| FR-11 | US-11 | Pelaporan Statistik Bulanan | UC-11 | DFD Lv.0 (8.0) | TC-14 |
| FR-12 | US-12 | Layanan Pesan Bantuan (*Chat*) | UC-06 | DFD Lv.0 (4.0) | TC-15 |
