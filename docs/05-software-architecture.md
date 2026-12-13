# 🏗️ Perancangan Arsitektur Perangkat Lunak — SIM-Perpus

**Target:** Pertemuan 10 — Rekayasa Perangkat Lunak (RPL)  
**Proyek:** Sistem Informasi Manajemen Perpustakaan (SIM-Perpus) — Universitas Teknologi Bandung  
**Tim:** Kelompok 4 TIF RP 25A  
**Status:** 🔄 Dalam Pengerjaan (6/7 Selesai — Menunggu ERD)

---

## ✅ Checklist Progress (Pertemuan 10)

- [x] **1. Gaya arsitektur dan alasan pemilihan**
- [x] **2. Diagram arsitektur**
- [x] **3. Komponen utama**
- [x] **4. Rancangan *deployment***
- [ ] **5. ERD atau model data yang sesuai**
- [x] **6. Tiga pertimbangan kualitas**
- [x] **7. Alasan keputusan desain**

---

## 1. Gaya Arsitektur dan Alasan Pemilihan

### Gaya Arsitektur yang Dipilih
SIM-Perpus menggunakan gaya arsitektur **3-Tier Client-Server (Layered Architecture)** dengan pendekatan **Modular Monolith**.

Secara sederhana, sistem dibagi menjadi 3 lapisan yang tugasnya terpisah jelas:
1. **Presentation Layer (Frontend / Client):** Tampilan web responsif yang dibuka lewat browser HP atau laptop oleh Mahasiswa, Petugas, dan Pengelola.
2. **Application Layer (Backend / Server):** Pusat seluruh logika bisnis, validasi aturan perpustakaan (kuota 3 buku, masa pinjam 7 hari, denda Rp1.000/hari, *hold* reservasi 1×24 jam), dan kontrol hak akses (RBAC). Di dalamnya kode tetap dibagi per modul fitur agar rapi.
3. **Data Layer (Database Relasional):** Tempat penyimpanan terpusat untuk semua data anggota, koleksi buku, reservasi, peminjaman, denda, bookmark, dan chat.

### Alasan Pemilihan
* **Stok buku harus akurat *real-time* dan anti bentrok:** Inti masalah SIM-Perpus adalah memastikan stok buku yang dilihat mahasiswa sama dengan kondisi di meja petugas. Dengan server dan database relasional terpusat, transaksi pengurangan stok saat reservasi bisa diproses secara atomik (*ACID*) sehingga tidak mungkin terjadi 2 mahasiswa mereservasi 1 buku terakhir secara bersamaan.
* **Paling pas untuk tim 5 orang dalam 1 semester:** Kalau memaksakan *Microservices*, tim justru habis waktu di konfigurasi banyak server, komunikasi antar-service, dan *debugging* jaringan. Dengan **Modular Monolith**, kode tetap terstruktur per modul (jadi 5 anggota bisa membagi fitur tanpa saling menimpa kode), tapi *build* dan *deploy*-nya cukup satu aplikasi.
* **Mudah dirawat dan diuji:** Karena UI, logika bisnis, dan akses database dipisah, kalau nanti tampilan HP diubah tidak akan merusak logika perhitungan denda, dan setiap modul mudah dites sesuai 15 skenario uji (`TC-01`–`TC-15`).
* **Selaras dengan SRS:** Sesuai Bab 2.1 SRS, SIM-Perpus memang dirancang sebagai aplikasi web *client-server* dengan basis data relasional terpusat.

---

## 2. Diagram Arsitektur

```mermaid
flowchart TB
    subgraph CLIENT["1. Presentation Layer (Browser Desktop & Mobile)"]
        UI_MHS["Portal Mahasiswa\n(Katalog Publik, Bookmark, Reservasi,\nStatus & Riwayat, Chat Bantuan)"]
        UI_PTG["Panel Petugas\n(Verifikasi Reservasi, Pinjam/Kembali,\nDenda, Data Anggota & Buku, Chat)"]
        UI_PGL["Dasbor Pengelola\n(Laporan Statistik & Cetak Bulanan)"]
    end

    subgraph SERVER["2. Application Layer (Backend Server - Modular Monolith)"]
        ROUTER["HTTP Router & Controller\n(Penghubung Request & Response)"]
        RBAC["Auth & RBAC Middleware\n(Cek Login & Hak Akses 3 Peran)"]

        subgraph MODULES["Modul Fitur Inti"]
            M1["Modul Katalog & Bookmark\n(FR-02, FR-03, FR-04)"]
            M2["Modul Reservasi & Sirkulasi\n(FR-05, FR-06, FR-07)"]
            M3["Modul Pengembalian & Denda\n(FR-08)"]
            M4["Modul Master Anggota & Koleksi\n(FR-09, FR-10)"]
            M5["Modul Laporan Bulanan\n(FR-11)"]
            M6["Modul Chat Bantuan\n(FR-12)"]
        end

        CRON["Background Job / Auto-Expire\n(Batal Otomatis Reservasi > 24 Jam)"]
        DAL["Data Access Layer\n(ORM / Prepared Query)"]
    end

    subgraph DATA["3. Data Layer (Relational Database)"]
        DB[("Database sim_perpus\n(Data Anggota, Staf, Koleksi,\nTransaksi, Bookmark, Denda, Chat)")]
    end

    UI_MHS & UI_PTG & UI_PGL -- "HTTPS Request / Response" --> ROUTER
    ROUTER --> RBAC
    RBAC --> M1 & M2 & M3 & M4 & M5 & M6
    M1 & M2 & M3 & M4 & M5 & M6 --> DAL
    CRON --> DAL
    DAL -- "SQL Transaction" --> DB
```

### Alur Kerja Singkat
1. Pengguna mengakses SIM-Perpus lewat browser HP atau laptop melalui protokol **HTTPS**.
2. Setiap *request* masuk ke **Router**, lalu diperiksa oleh **Auth & RBAC Middleware** (kecuali pencarian katalog & detail buku yang memang dibuka untuk publik tanpa login).
3. *Request* yang lolos diteruskan ke **Modul Fitur** terkait untuk menjalankan aturan bisnis (misalnya cek bebas denda & kuota `< 3` sebelum reservasi).
4. **Data Access Layer** membaca/menulis data ke **Database Relasional** secara aman, sementara **Background Job** rutin mengecek reservasi yang melewati batas 1×24 jam agar stok otomatis kembali tersedia.

---

## 3. Komponen Utama

| No | Komponen | Tugas Utama & Detail Penting | Acuan SRS |
|---|---|---|---|
| 1 | **Web UI Responsif** | Menyediakan 3 ruang kerja terpisah (Mahasiswa, Petugas, Pengelola) yang otomatis menyesuaikan ukuran layar HP maupun laptop. | `NF-03`, `NF-05` |
| 2 | **Auth & RBAC Middleware** | Mengelola login (NIM untuk mahasiswa, Username untuk petugas/pengelola), verifikasi *password hash*, sesi aktif, dan memblokir akses halaman di luar peran pengguna. | `FR-01`, `UC-01`, `NF-01` |
| 3 | **Modul Katalog & Bookmark** | Mencari buku/jurnal/skripsi berdasarkan judul, penulis, atau kategori secara *real-time* (publik), menampilkan nomor panggil, lokasi rak, stok aktual, serta simpan/hapus *bookmark* pribadi. | `FR-02`, `FR-03`, `FR-04` |
| 4 | **Modul Reservasi & Sirkulasi** | Mengecek kelayakan mahasiswa (akun aktif, bebas denda, kuota maksimal 3 eksemplar), menahan stok (`-1`) selama 1×24 jam, membuat Kode Reservasi Digital, memproses konfirmasi pinjam/pinjam langsung (jatuh tempo +7 hari), serta menampilkan pinjaman aktif & riwayat. | `FR-05`, `FR-06`, `FR-07` |
| 5 | **Worker Auto-Expire (1×24 Jam)** | Menjalankan pengecekan berkala terhadap reservasi yang belum diambil lebih dari 24 jam, lalu otomatis mengubah statusnya menjadi `dibatalkan` dan mengembalikan stok (`+1`). | Batasan #4, `FR-05` |
| 6 | **Modul Pengembalian & Denda** | Mencari pinjaman aktif berdasarkan NIM atau nomor eksemplar, menghitung denda keterlambatan otomatis (`jumlah_hari_telat × Rp1.000`), mencatat verifikasi pembayaran di meja layanan, mengubah status jadi `selesai`, dan menambah stok (`+1`). | `FR-08`, `UC-08` |
| 7 | **Modul Master Anggota & Koleksi** | CRUD data mahasiswa dengan validasi NIM unik & status aktif/nonaktif, serta CRUD koleksi buku (nomor eksemplar unik, lokasi rak, stok) dengan aturan menolak hapus buku yang masih dipinjam. | `FR-09`, `FR-10` |
| 8 | **Modul Chat Bantuan** | Mengelola kirim/balas pesan teks dua arah antara mahasiswa dan petugas, menolak pesan kosong, dan menampilkan riwayat percakapan secara kronologis. | `FR-12`, `UC-06` |
| 9 | **Modul Laporan Statistik** | Merekap jumlah peminjaman, pengembalian, dan total denda berdasarkan filter bulan & tahun untuk Pengelola, lengkap dengan fitur cetak/unduh laporan. | `FR-11`, `UC-11` |
| 10 | **Data Access Layer (DAL)** | Menjadi satu-satunya jalur komunikasi ke database menggunakan *prepared statements*/ORM dan transaksi atomik agar data konsisten dan aman dari *SQL Injection*. | `NF-01`, `NF-02` |

---

## 4. Rancangan *Deployment*

### Diagram *Deployment*

```mermaid
flowchart LR
    subgraph USER["Perangkat Pengguna"]
        HP["📱 Smartphone\n(Mahasiswa)"]
        PC["💻 Laptop / Desktop\n(Petugas & Pengelola)"]
    end

    subgraph CLOUD["Cloud Hosting Production (PaaS)"]
        SSL["Reverse Proxy & HTTPS\n(Enkripsi SSL/TLS)"]
        APP["Server Aplikasi SIM-Perpus\n(Web UI + Backend API + Cron 24 Jam)"]
        DB[("Managed Relational DB\n(MySQL / PostgreSQL)")]
        BACKUP[("Backup Harian Otomatis")]
    end

    subgraph REPO["Version Control"]
        GH["GitHub Repository\n(wafmzain/sim-perpus — branch main)"]
    end

    HP & PC -- "HTTPS (Port 443)" --> SSL
    SSL --> APP
    APP -- "Koneksi Database Terenkripsi" --> DB
    DB -. "Snapshot Rutin" .-> BACKUP
    GH -- "Auto-Deploy saat Merge ke main" --> APP
```

### Strategi Lingkungan (*Environment*)
| Lingkungan | Kegunaan | Setup yang Dipakai |
|---|---|---|
| **Development (Lokal)** | Ngoding fitur masing-masing anggota di branch `feat/...` tanpa mengganggu kode orang lain. | Server lokal + Database lokal + file `.env` pribadi (tidak di-push ke GitHub). |
| **Staging / Preview** | Tempat uji coba gabungan branch `dev` dan menjalankan 15 skenario uji (`TC-01`–`TC-15`) sebelum rilis. | Preview hosting otomatis + database khusus data dummy. |
| **Production (Live)** | Versi stabil dari branch `main` yang diakses saat demo kelas, UAS, dan portfolio. | Cloud PaaS (misalnya Railway / Render / Vercel + Managed DB) yang sudah mendukung HTTPS gratis, *auto-deploy* dari GitHub, dan *uptime* stabil (`NF-04` ≥ 99,5%). |

**Kenapa pakai Cloud PaaS (bukan sewa VPS kosong)?**  
Dengan Cloud PaaS, tim tidak perlu repot mengurus instalasi OS Linux, Nginx, dan sertifikat SSL manual dari nol. Cukup hubungkan ke branch `main` di GitHub, setiap kali ada fitur yang lulus review dan di-merge, aplikasi langsung ter-update otomatis sehingga progress mingguan lebih cepat dipantau.

---

## 5. ERD atau Model Data yang Sesuai

*(Belum diisi — akan dilengkapi pada tahap perancangan ERD.)*

---

## 6. Tiga Pertimbangan Kualitas

Mengacu langsung pada kebutuhan nonfungsional (Bab 2.6 SRS), tiga atribut kualitas utama yang paling menentukan keberhasilan SIM-Perpus adalah:

### 1. Keamanan (*Security* — `NF-01`)
* **Kenapa penting:** Sistem memiliki 3 peran dengan wewenang yang sangat berbeda (mahasiswa tidak boleh bisa mengubah stok buku, menghapus denda, atau membuka laporan pengelola) dan menyimpan data pribadi mahasiswa.
* **Cara penerapannya:**
  * Pengecekan hak akses (RBAC) wajib dilakukan di sisi **server (*middleware*)**, bukan cuma menyembunyikan tombol di tampilan depan.
  * Kata sandi wajib dienkripsi satu arah (*hashing* seperti `bcrypt`/`argon2`) sebelum masuk database.
  * Semua kueri memakai *prepared statement*/ORM untuk mencegah *SQL Injection*, input pesan *chat* disanitasi agar aman dari XSS, dan koneksi wajib memakai HTTPS.

### 2. Kinerja (*Performance* — `NF-02`)
* **Kenapa penting:** Di jam sibuk kampus (misalnya menjelang UTS/UAS atau penyusunan skripsi), banyak mahasiswa mencari katalog bersamaan. SRS menargetkan respons **di bawah 2 detik** untuk hingga 100 pengguna bersamaan.
* **Cara penerapannya:**
  * Memberikan **index** pada kolom yang paling sering dicari/disaring (`judul`, `penulis`, `jenis_koleksi`, `nim`, dan `status_transaksi`).
  * Menerapkan **pagination** pada halaman katalog, daftar anggota, dan riwayat pinjaman agar server tidak mengirim ribuan baris sekaligus.
  * Menjaga *query* laporan bulanan tetap ringkas menggunakan agregasi langsung di database (`COUNT`/`SUM` dengan filter bulan & tahun).

### 3. Kebolehgunaan & Kompatibilitas (*Usability & Portability* — `NF-03`, `NF-05`)
* **Kenapa penting:** Mahasiswa mengakses katalog dan reservasi lewat HP sebelum datang ke perpustakaan, sementara petugas memproses peminjaman/pengembalian pakai laptop di meja layanan. Kalau tampilannya ribet atau berantakan di HP, pengguna akan kembali ke cara manual.
* **Cara penerapannya:**
  * Menggunakan desain **responsif (*mobile-first*)** agar nyaman dipakai di layar kecil (*smartphone*) maupun layar lebar (*desktop*).
  * Alur utama dibuat singkat dan jelas (contoh: cari buku → lihat stok & lokasi rak → klik reservasi → langsung dapat kode reservasi).
  * Diuji lintas peramban modern (**Chrome, Firefox, dan Safari**) agar tidak ada tampilan atau tombol yang error.
  * *(Pendukung — `NF-04` Availability)*: Hosting berbasis cloud dengan pemantauan *uptime* untuk menjaga target ketersediaan minimal **99,5%**.

---

## 7. Alasan Keputusan Desain

Berikut adalah 5 keputusan desain terpenting pada SIM-Perpus beserta argumen kenapa keputusan tersebut diambil dibanding alternatif lainnya:

| No | Keputusan Desain | Alternatif yang Ditolak | Argumen Kuat & Alasan Pemilihan |
|---|---|---|---|
| 1 | **Modular Monolith (3-Tier)** | *Microservices* | Fitur SIM-Perpus saling berkaitan erat (Katalog, Reservasi, Sirkulasi, Denda) dan dikerjakan 5 mahasiswa dalam 1 semester. Modular Monolith memberi keteraturan kode per modul tanpa kerumitan *deployment* dan biaya banyak server seperti *Microservices*. |
| 2 | **Database Relasional (SQL)** | Database *NoSQL* | Data perpustakaan punya relasi ketat antar-entitas dan aturan transaksi sensitif (stok tidak boleh minus, 1 transaksi maksimal punya 1 catatan denda, NIM tidak boleh duplikat). SQL mendukung transaksi **ACID** dan *Foreign Key* secara bawaan sehingga integritas data jauh lebih terjamin. |
| 3 | **Auto-Expire Reservasi 1×24 Jam (Cron Job + Cek Saat Akses)** | Pembatalan manual oleh petugas | Jika mengandalkan petugas untuk membatalkan reservasi hangus satu per satu, stok buku akan sering "nyangkut" dan merugikan mahasiswa lain. Kombinasi *scheduled job* berkala ditambah pengecekan batas waktu saat buku diakses memastikan stok selalu akurat *real-time*. |
| 4 | **Aplikasi Web Responsif** | Aplikasi Mobile Native (Android/iOS) | Pengguna terbagi dua: mahasiswa butuh akses praktis dari HP tanpa ribet instal aplikasi, sedangkan petugas & pengelola bekerja di komputer meja layanan. Satu aplikasi web responsif langsung melayani keduanya, hemat waktu pengerjaan, dan lintas perangkat (Android, iOS, Windows, macOS). |
| 5 | **Katalog Terbuka Publik, Transaksi Wajib Login** | Wajib login sejak halaman pertama | Masalah utama mahasiswa adalah ingin cepat mengecek apakah buku ada di rak sebelum ke perpustakaan. Membuka katalog secara publik menurunkan hambatan penggunaan, sementara aksi yang mengubah data (bookmark, reservasi, chat, sirkulasi) tetap dikunci oleh autentikasi (`UC-01`) demi keamanan. |
