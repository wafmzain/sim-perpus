# Spesifikasi Kebutuhan Perangkat Lunak (SRS) — SIM-Perpus

**Sistem Informasi Manajemen Perpustakaan (SIM-Perpus)**  
Kelompok 4 TIF RP 25A — Universitas Teknologi Bandung (2026)

Dokumen ini merangkum seluruh kebutuhan sistem **SIM-Perpus** sebelum masuk ke tahap perancangan, pembuatan basis data, implementasi, dan pengujian. Tujuannya sederhana: supaya seluruh anggota tim punya acuan yang sama tentang fitur apa yang dibangun, siapa penggunanya, dan aturan apa yang berlaku di dalamnya.

---

## 1. Pendahuluan

### 1.1 Latar Belakang & Masalah di Lapangan

Sebelum menyusun daftar fitur, kami mengumpulkan informasi lewat wawancara, penyebaran kuesioner ke mahasiswa, dan pengamatan langsung di Perpustakaan Universitas Teknologi Bandung. Meskipun di sisi internal perpustakaan sudah memakai *Senayan Library Management System* (SLiMS), di lapangan masih ada lima kendala yang sering dialami pengguna:

1. **Stok dan letak rak tidak bisa dicek dari luar.** Mahasiswa harus datang langsung ke perpustakaan dulu hanya untuk tahu apakah buku yang dicari sedang tersedia dan ada di rak mana.
2. **Belum ada halaman pemantauan pinjaman mandiri.** Anggota kesulitan mengecek buku apa saja yang sedang dipinjam, kapan tanggal jatuh temponya, dan bagaimana riwayat peminjaman sebelumnya.
3. **Belum ada reservasi buku secara daring.** Sering kali buku yang sebenarnya tersedia malah keburu dipinjam orang lain sebelum mahasiswa sempat datang ke perpustakaan.
4. **Antrean di meja layanan saat jam sibuk.** Pendaftaran anggota baru, pengecekan status pinjaman, hingga pencatatan sirkulasi masih dilakukan langsung di tempat.
5. **Tanya jawab dan rekap laporan masih lambat.** Belum ada fitur *chat* daring antara mahasiswa dan petugas, sementara rekap laporan bulanan masih memakan waktu.

### 1.2 Tujuan Pengembangan

SIM-Perpus dirancang untuk menjawab kelima masalah di atas dengan target sebagai berikut:

- Memudahkan mahasiswa mencari koleksi (buku fisik, jurnal cetak, dan referensi skripsi) sekaligus melihat stok aktual dan lokasi raknya secara *real-time*.
- Menyediakan fitur reservasi daring dengan penahanan stok (*hold*) selama 1 × 24 jam dan Kode Reservasi Digital.
- Memberi akses mandiri bagi mahasiswa untuk memantau pinjaman aktif, jatuh tempo, riwayat peminjaman, serta bertanya ke petugas lewat fitur *chat*.
- Membantu petugas mengelola data anggota, inventaris koleksi, verifikasi reservasi, sirkulasi pinjam-kembali, dan perhitungan denda secara otomatis.
- Menyajikan rekap laporan statistik sirkulasi bulanan untuk pengelola perpustakaan.

### 1.3 Batasan Sistem & Aturan Bisnis

Agar ruang lingkup proyek tetap terarah selama satu semester, kami menetapkan batasan sistem dan aturan peminjaman berikut.

**Aturan Sirkulasi Baku**

| Aspek | Ketentuan |
| --- | --- |
| Jenis koleksi | Buku Fisik, Jurnal Cetak, dan Referensi Skripsi (memiliki *call number*, lokasi rak, dan nomor eksemplar unik) |
| Kuota peminjaman | Maksimal **3 pinjaman aktif** per anggota. Reservasi yang belum dikonfirmasi petugas tidak dihitung sebagai pinjaman aktif. |
| Lama peminjaman | **7 hari kalender** |
| Denda keterlambatan | **Rp1.000** per hari per eksemplar |
| Batas ambil reservasi | **1 × 24 jam** (batal otomatis dan stok kembali tersedia jika terlewat) |

**Batasan Ruang Lingkup**

- Aplikasi berbasis web responsif yang nyaman dibuka lewat *smartphone* maupun laptop.
- Hak akses dipisah untuk tiga peran: **Anggota (Mahasiswa)**, **Petugas Perpustakaan**, dan **Pengelola Perpustakaan**.
- Pengambilan buku hasil reservasi, pengembalian fisik, dan pembayaran denda tetap dilakukan langsung di meja layanan dengan verifikasi petugas.
- Sistem tidak mencakup pembayaran denda lewat *payment gateway* maupun layanan pengiriman buku ke alamat mahasiswa.
- Fitur pelaporan fokus pada rekap peminjaman, pengembalian, dan denda berdasarkan filter bulan dan tahun.

### 1.4 Metode Pengembangan

Kami memilih gabungan **Model Agile dan Prototype** karena keduanya saling melengkapi untuk pengerjaan tim 5 orang:

- **Prototype di awal:** Karena SIM-Perpus harus nyaman dibuka lewat HP (mahasiswa) maupun laptop (petugas & pengelola), purwarupa antarmuka dibuat lebih dulu untuk mengecek alur dan tata letak sebelum mulai pengodean.
- **Agile per *sprint*:** Setelah tampilan divalidasi, implementasi dipecah ke beberapa *sprint* (`M1`–`M4`) agar 5 anggota bisa bekerja paralel, mudah menerima masukan dari hasil evaluasi berkala, dan setiap modul bisa langsung diuji.

```mermaid
flowchart LR
    subgraph PROTO["Tahap Awal — Prototype"]
        direction TB
        P1["Analisis & SRS"] --> P2["Buat Purwarupa UI\n(HP & Laptop)"]
        P2 --> P3{"Tampilan &\nAlur Cocok?"}
        P3 -- "Revisi" --> P2
    end

    subgraph AGILE["Tahap Implementasi — Agile (Per Sprint)"]
        direction TB
        A1["Sprint 1–4\n(Auth → Katalog → Sirkulasi → Laporan/Chat)"] --> A2["Pengujian Modul &\nReview Berkala"]
        A2 --> A3{"Evaluasi\nTim & Pengguna"}
        A3 -- "Perlu Revisi" --> A1
    end

    P3 -- "Disetujui" --> A1
    A3 -- "Selesai (TC-01..TC-15 PASS)" --> DONE(["Aplikasi SIM-Perpus\nSiap Digunakan"])
```

Kami tidak memilih **Waterfall** karena sifatnya kaku dan satu arah (sulit menerima perubahan di tengah pengembangan), sementara **Prototype murni** tanpa Agile kurang terstruktur untuk membagi pengerjaan *backend* dan basis data oleh 5 orang.

---

## 2. Pengguna Sistem & Hak Akses (RBAC)

SIM-Perpus membagi akses pengguna menggunakan *Role-Based Access Control* (RBAC) agar setiap peran hanya bisa membuka menu sesuai tugasnya.

| Peran | Cara Login | Hal yang Bisa Dilakukan |
| --- | --- | --- |
| **Anggota (Mahasiswa)** | NIM + Password | Mencari katalog dan melihat detail buku (bisa tanpa login), mengelola *bookmark*, mengajukan atau membatalkan reservasi, memantau pinjaman aktif dan riwayatnya, mengirim *chat* bantuan, serta membuka menu Profil Saya. |
| **Petugas Perpustakaan** | Username + Password | Memverifikasi kode reservasi, mencatat peminjaman langsung, memproses pengembalian dan denda, mengelola data anggota (CRUD), mengelola data koleksi dan stok (CRUD), serta membalas *chat* mahasiswa. |
| **Pengelola Perpustakaan** | Username + Password | Melihat dasbor ringkasan sirkulasi, menyaring laporan statistik bulanan (peminjaman, pengembalian, denda), lalu mengunduh atau mencetak laporannya. |

---

## 3. Kebutuhan Fungsional (`FR-01` – `FR-12`)

Kebutuhan fungsional menjelaskan fitur utama yang harus bisa dijalankan oleh sistem. Setiap fitur diberi kode `FR-01` sampai `FR-12` supaya mudah dilacak ke diagram analisis dan daftar pengujian.

| ID | Fitur | Penjelasan Kebutuhan |
| --- | --- | --- |
| **FR-01** | Autentikasi & Akses Profil | Pengguna masuk ke sistem memakai NIM (mahasiswa) atau Username (petugas/pengelola) dengan kata sandi terenkripsi, lalu diarahkan ke halaman sesuai perannya (RBAC). Sistem menolak login dengan kredensial salah atau akun berstatus nonaktif, dan pengguna dapat keluar (logout) dari sistem. Mahasiswa juga dapat membuka informasi akunnya melalui menu Profil Saya. |
| **FR-02** | Detail Informasi Buku | Menampilkan rincian koleksi secara lengkap: judul, penulis, penerbit, tahun terbit, nomor panggil, lokasi rak, dan jumlah stok yang benar-benar tersedia. |
| **FR-03** | Pencarian Katalog Buku | Menyediakan pencarian koleksi berdasarkan kata kunci judul, penulis, atau kategori dengan status stok *real-time*. |
| **FR-04** | Simpan Buku (*Bookmark*) | Memungkinkan mahasiswa yang sudah login menyimpan buku pilihan ke daftar *bookmark* pribadi, membukanya kembali, atau menghapusnya dari daftar. Satu buku tidak dapat tersimpan ganda di daftar *bookmark* mahasiswa yang sama. |
| **FR-05** | Reservasi Peminjaman Daring | Mahasiswa bisa memesan buku secara daring jika akunnya aktif, tidak memiliki denda berstatus belum lunas, jumlah pinjaman aktifnya masih di bawah 3 eksemplar (reservasi yang belum dikonfirmasi petugas tidak dihitung sebagai pinjaman aktif), dan stok tersedia (`stok > 0`). Jika syarat tidak terpenuhi, sistem menolak pengajuan dan menampilkan alasannya. Jika berhasil, sistem menahan stok sementara selama 1 × 24 jam dan menerbitkan Kode Reservasi Digital. Reservasi yang melewati batas 1 × 24 jam dibatalkan otomatis dan stoknya kembali tersedia. |
| **FR-06** | Riwayat & Status Peminjaman | Menampilkan daftar buku yang sedang dipinjam, tanggal jatuh tempo, estimasi denda jika terlambat, serta arsip riwayat pinjaman yang sudah selesai. |
| **FR-07** | Konfirmasi Peminjaman | Petugas dapat melihat daftar pengajuan reservasi masuk dan mencari transaksi berdasarkan Kode Reservasi Digital atau NIM. Sebelum mengonfirmasi, petugas memeriksa ulang akun mahasiswa masih aktif, tidak memiliki denda belum lunas, reservasi belum kedaluwarsa, dan pinjaman aktif masih di bawah 3 eksemplar. Konfirmasi mengubah status transaksi menjadi `Dipinjam` dengan tanggal jatuh tempo 7 hari kalender. Petugas juga dapat mencatat pinjam langsung di meja layanan dengan pemeriksaan kelayakan yang sama. |
| **FR-08** | Pengembalian & Hitung Denda | Petugas memproses pengembalian lewat NIM atau kode buku. Sistem menghitung denda otomatis (`hari_telat × Rp1.000`), mengubah status menjadi `Selesai`, dan mengembalikan stok (`+1`). |
| **FR-09** | Manajemen Data Anggota | Petugas bisa menambah, mengubah, dan menonaktifkan data anggota (Nama, NIM, Prodi, No. HP, dan password awal saat penambahan) dengan pengecekan agar NIM tidak duplikat. |
| **FR-10** | Manajemen Data Koleksi | Petugas bisa menambah, mengubah info/stok, dan menghapus data buku. Penghapusan otomatis ditolak jika buku masih berstatus dipinjam. |
| **FR-11** | Pelaporan Statistik Bulanan | Menyajikan rekap jumlah peminjaman, pengembalian, dan total denda berdasarkan filter bulan dan tahun, lengkap dengan opsi unduh atau cetak. |
| **FR-12** | Layanan Pesan Bantuan (*Chat*) | Menyediakan ruang *chat* teks dua arah antara mahasiswa dan petugas yang tersimpan berurutan sesuai waktu kirim. Petugas dapat melihat daftar pesan masuk dan membalasnya, dan sistem menolak pengiriman pesan kosong. |

---

## 4. Kebutuhan Nonfungsional (`NF-01` – `NF-05`)

Selain fitur, sistem juga harus memenuhi standar kualitas tertentu agar aman, cepat, dan nyaman digunakan sehari-hari.

| ID | Aspek | Target yang Harus Dipenuhi | Cara Pengujian / Verifikasi |
| --- | --- | --- | --- |
| **NF-01** | Keamanan (*Security*) | Hak akses dibatasi di sisi server sesuai peran (RBAC), dan kata sandi wajib disimpan dalam bentuk *hash* (bukan teks biasa). | Uji akses langsung URL antarperan (harus ditolak) dan cek isi kolom kata sandi di basis data. |
| **NF-02** | Kinerja (*Performance*) | Pencarian katalog dan pemuatan halaman merespons dalam waktu **< 2 detik** hingga 100 pengguna bersamaan. | Pengujian beban (*load testing*) dan pengukuran waktu respons halaman. |
| **NF-03** | Kebolehgunaan (*Usability*) | Tampilan mudah dipahami sehingga mahasiswa dan petugas bisa menggunakannya tanpa pelatihan rumit. | Uji coba langsung (*usability testing*) ke perwakilan mahasiswa dan petugas. |
| **NF-04** | Ketersediaan (*Availability*) | Aplikasi web dapat diakses daring dengan target *uptime* minimal **99,5% per bulan**. | Pemantauan log waktu aktif server selama masa uji operasional. |
| **NF-05** | Kompatibilitas & Portabilitas | Tampilan responsif di layar HP maupun laptop, serta berjalan normal di Chrome, Firefox, dan Safari. | Uji tampilan di berbagai ukuran layar dan peramban. |

---

## 5. User Story & Pembagian Prioritas (`US-01` – `US-12`)

Untuk menentukan urutan pengerjaan tiap *sprint*, setiap kebutuhan fungsional diterjemahkan menjadi *user story* dan dibagi ke dalam tiga tingkat prioritas:

- **High Priority (Inti / MVP):** Fitur wajib yang harus selesai terlebih dahulu agar alur utama perpustakaan bisa berjalan.
- **Medium Priority:** Fitur penyempurna yang meningkatkan kenyamanan operasional.
- **Low Priority:** Fitur tambahan yang dikerjakan jika waktu pengembangan masih mencukupi.

| ID US | ID FR | Ringkasan | High Priority (Inti) | Medium Priority | Low Priority |
| --- | --- | --- | --- | --- | --- |
| **US-01** | FR-01 | Autentikasi | Login NIM/Username, *hashed password*, dan RBAC | *Remember Me* & tombol lihat/sembunyikan kata sandi | Catatan waktu login terakhir |
| **US-02** | FR-02 | Detail Buku | Info bibliografi, nomor panggil, lokasi rak, dan stok aktual | Ringkasan / abstrak singkat buku | Ulasan atau *rating* buku |
| **US-03** | FR-03 | Pencarian Katalog | Pencarian judul/penulis/kategori + stok *real-time* | Filter jenis koleksi dan tahun terbit | Saran kata kunci otomatis (*autocomplete*) |
| **US-04** | FR-04 | *Bookmark* | Tombol simpan dan halaman daftar *bookmark* pribadi | Pengelompokan atau catatan singkat | Ekspor daftar *bookmark* ke PDF |
| **US-05** | FR-05 | Reservasi Daring | Cek akun aktif, bebas denda, dan jumlah pinjaman aktif (reservasi belum dihitung), *hold* stok 24 jam, kode reservasi | Pembatalan reservasi mandiri oleh mahasiswa | Pengingat batas waktu pengambilan |
| **US-06** | FR-06 | Status & Riwayat | Daftar pinjaman aktif, jatuh tempo, dan arsip riwayat | Penanda warna saat mendekati jatuh tempo | Unduh bukti bebas pustaka |
| **US-07** | FR-07 | Konfirmasi Pinjam | Verifikasi kode reservasi, cek ulang kelayakan dan kuota pinjaman aktif, lalu catat pinjam langsung | Cetak struk peminjaman | *Scan barcode* KTM |
| **US-08** | FR-08 | Pengembalian & Denda | Proses kembali via NIM/kode, hitung denda otomatis, stok `+1` | Rincian riwayat pembayaran denda | Daftar keterlambatan aktif di dasbor petugas |
| **US-09** | FR-09 | Manajemen Anggota | CRUD anggota, ubah status aktif/nonaktif, validasi NIM unik | Cari dan filter berdasarkan prodi | Reset kata sandi oleh petugas |
| **US-10** | FR-10 | Manajemen Koleksi | CRUD buku, lokasi rak, nomor eksemplar, dan stok | Filter berdasarkan rak atau kategori | Impor data buku massal via CSV |
| **US-11** | FR-11 | Laporan Bulanan | Tabel rekap pinjam, kembali, dan denda per bulan/tahun | Grafik tren + ekspor PDF/Excel | Perbandingan antarbulan atau antartahun |
| **US-12** | FR-12 | *Chat* Bantuan | Percakapan teks dua arah mahasiswa ↔ petugas | Penanda pesan belum dibaca (*unread*) | Template balasan cepat untuk petugas |

---

## 6. Requirements Traceability Matrix (RTM)

Tabel di bawah ini memetakan hubungan dari setiap kebutuhan fungsional (`FR`) ke *User Story* (`US`), *Use Case* (`UC`), diagram proses (`DFD` / `Activity Diagram`), hingga skenario pengujian (`TC`). Dengan pemetaan ini, kami bisa memastikan tidak ada fitur yang terlewat dari tahap analisis sampai pengujian.

| ID FR | ID US | Nama Kebutuhan | Use Case | Model Proses & Aktivitas | Test Case |
| --- | --- | --- | --- | --- | --- |
| FR-01 | US-01 | Autentikasi & Manajemen Sesi | UC-01 | DFD Lv.0 (1.0) | TC-01, TC-02 |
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
