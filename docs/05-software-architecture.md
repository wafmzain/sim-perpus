# 🏗️ Perancangan Arsitektur Perangkat Lunak — SIM-Perpus

**Tugas Pertemuan 10 — Rekayasa Perangkat Lunak (RPL)**  
**Sistem Informasi Manajemen Perpustakaan (SIM-Perpus) — Universitas Teknologi Bandung**  
**Kelompok 4 TIF RP 25A (2026)**

Dokumen ini menjabarkan rancangan arsitektur perangkat lunak SIM-Perpus secara menyeluruh dalam 7 bagian utama, selaras dengan dokumen [SRS (`docs/01-srs.md`)](01-srs.md), [Analisis Sistem (`docs/02-system-analysis.md`)](02-system-analysis.md), dan [ERD & Kamus Data (`docs/03-database-erd.md`)](03-database-erd.md).

---

## 1. Gaya Arsitektur dan Alasan Pemilihan

### Gaya Arsitektur Terpilih
**Layered (3-Tier) Client-Server Architecture** dengan pendekatan **Modular Monolith**:
1. **Presentation Layer (Client / Frontend):** Antarmuka web responsif (*mobile* & *desktop*) yang diakses melalui peramban modern.
2. **Application / Business Logic Layer (Server / Backend):** Satu aplikasi server terpusat yang dibagi secara rapi menjadi modul-modul fungsional (Autentikasi/RBAC, Katalog, Sirkulasi & Reservasi, Denda, Chat, dan Pelaporan).
3. **Data Layer (Relational Database):** Basis data relasional terpusat (*MySQL/MariaDB* atau *PostgreSQL*) untuk seluruh data master dan transaksi.

### Alasan Pemilihan
| Kriteria | Alasan Pemilihan 3-Tier Modular Monolith |
|---|---|
| **Kesesuaian dengan SRS** | Bab 2.1 menetapkan SIM-Perpus sebagai aplikasi web *client-server* dengan basis data relasional terpusat agar perubahan stok langsung tercermin secara *real-time*. |
| **Konsistensi Transaksi (ACID)** | Proses reservasi (*hold* stok `-1`), konfirmasi pinjam, dan pengembalian (`+1`) membutuhkan transaksi atomik agar tidak terjadi *double booking* saat stok tinggal 1. |
| **Kapasitas Tim & Waktu** | Dikerjakan oleh 5 mahasiswa dalam 1 semester; jauh lebih efisien dibanding *Microservices* yang memiliki *overhead* infrastruktur, *network latency*, dan kompleksitas *deployment* tinggi. |
| **Kemudahan Pemeliharaan** | Pemisahan *layer* (UI, logika bisnis, dan akses data) memudahkan pembagian tugas tim, pengujian per modul (`TC-01`–`TC-15`), serta pengembangan lanjutan. |

---

## 2. Diagram Arsitektur

```mermaid
flowchart TB
    subgraph CLIENT["1. Presentation Layer (Client - Browser Desktop & Mobile)"]
        UI_MHS["Portal Mahasiswa\n(Katalog, Bookmark, Reservasi, Riwayat, Chat)"]
        UI_PTG["Panel Petugas\n(Verifikasi, Sirkulasi, Denda, Anggota, Koleksi, Chat)"]
        UI_PGL["Dasbor Pengelola\n(Laporan Statistik & Ekspor Bulanan)"]
    end

    subgraph SERVER["2. Application Layer (Backend Server - Modular Monolith)"]
        GW["HTTP Router & API Controller\n(REST / MVC)"]
        AUTH["Auth & RBAC Middleware\n(Session/JWT + Role Guard)"]

        subgraph MODULES["Modul Layanan Inti (Business Logic)"]
            M_KAT["Modul Katalog & Bookmark\n(FR-02, FR-03, FR-04)"]
            M_CIR["Modul Reservasi & Sirkulasi\n(FR-05, FR-06, FR-07)"]
            M_RET["Modul Pengembalian & Denda\n(FR-08)"]
            M_MST["Modul Master Anggota & Koleksi\n(FR-09, FR-10)"]
            M_RPT["Modul Pelaporan Statistik\n(FR-11)"]
            M_CHT["Modul Chat Bantuan\n(FR-12)"]
        end

        CRON["Scheduled Worker / Auto-Expire\n(Batal Otomatis Reservasi > 24 Jam)"]
        DAL["Data Access Layer (ORM / Query Builder)"]
    end

    subgraph DATA["3. Data Layer (Relational Database Server)"]
        DB[("Database sim_perpus\n(anggota, staff_users, koleksi_buku,\ntransaksi_peminjaman, bookmark,\ndenda, pesan_chat)")]
    end

    UI_MHS & UI_PTG & UI_PGL -- "HTTPS (JSON / HTML)" --> GW
    GW --> AUTH
    AUTH --> M_KAT & M_CIR & M_RET & M_MST & M_RPT & M_CHT
    M_KAT & M_CIR & M_RET & M_MST & M_RPT & M_CHT --> DAL
    CRON --> DAL
    DAL -- "SQL / ACID Transaction" --> DB
```

---

## 3. Komponen Utama

| No | Komponen | Tanggung Jawab Utama | Keterlacakan SRS |
|---|---|---|---|
| 1 | **Web UI Responsif (*Presentation*)** | Menyajikan antarmuka adaptif (*mobile* & *desktop*) terpisah sesuai peran: Portal Mahasiswa, Panel Petugas, dan Dasbor Pengelola. | `NF-03`, `NF-05` |
| 2 | **Auth & RBAC Middleware** | Memvalidasi login (NIM/Username + *password hash*), mengelola sesi pengguna, serta memblokir akses lintas peran (`403 Forbidden`). | `FR-01`, `UC-01`, `NF-01` |
| 3 | **Modul Katalog & Bookmark** | Menangani pencarian koleksi *real-time* (akses publik), tampilan detail lokasi rak & stok, serta manajemen *bookmark* pribadi mahasiswa. | `FR-02`, `FR-03`, `FR-04` |
| 4 | **Modul Reservasi & Sirkulasi** | Memvalidasi kelayakan akun (aktif, bebas denda, kuota `< 3`), melakukan *hold* stok 1×24 jam, menerbitkan Kode Reservasi Digital, konfirmasi pinjam (jatuh tempo +7 hari), dan menampilkan riwayat. | `FR-05`, `FR-06`, `FR-07` |
| 5 | **Scheduled Worker (*Auto-Expire*)** | Mengecek transaksi berstatus `reservasi` yang melewati `batas_ambil_reservasi` (> 24 jam), mengubah status menjadi `dibatalkan`, dan mengembalikan stok (`+1`). | Batasan Masalah #4, `FR-05` |
| 6 | **Modul Pengembalian & Denda** | Mencari pinjaman aktif via NIM/eksemplar, menghitung denda keterlambatan otomatis (`hari_telat × Rp1.000`), mencatat pelunasan, dan mengembalikan stok (`+1`). | `FR-08`, `UC-08` |
| 7 | **Modul Manajemen Master Data** | Mengelola CRUD data anggota (validasi NIM unik, status aktif/nonaktif) serta CRUD koleksi buku (validasi nomor eksemplar unik, larangan hapus buku yang sedang dipinjam). | `FR-09`, `FR-10` |
| 8 | **Modul Chat Bantuan** | Menangani pengiriman, penerimaan, status baca, dan penyimpanan riwayat percakapan kronologis dua arah antara mahasiswa dan petugas. | `FR-12`, `UC-06` |
| 9 | **Modul Pelaporan Statistik** | Mengagregasi data peminjaman, pengembalian, dan total denda berdasarkan filter bulan & tahun serta menyediakan opsi cetak/unduh laporan. | `FR-11`, `UC-11` |
| 10 | **Data Access Layer & RDBMS** | Mengelola koneksi *database*, *prepared statements*, *indexing*, dan *database transaction* untuk menjaga integritas data. | `NF-01`, `NF-02` |

---

## 4. Rancangan *Deployment*

### Diagram *Deployment*

```mermaid
flowchart LR
    subgraph USERS["Perangkat Pengguna"]
        MOB["📱 Smartphone\n(Chrome / Safari)"]
        LAP["💻 Laptop / PC\n(Chrome / Firefox)"]
    end

    subgraph CLOUD["Lingkungan Cloud Production (HTTPS / TLS 1.3)"]
        PROXY["Reverse Proxy / SSL\n(HTTPS Termination & Static Assets)"]
        APP["Application Server Container\n(SIM-Perpus Web & API + Cron Auto-Expire)"]
        RDBMS[("Managed Relational DB\n(MySQL / PostgreSQL)")]
        BKP[("Automated Daily Backup\n(Cloud Storage)")]
    end

    subgraph DEVOPS["Alur CI/CD & Repositori"]
        GH["GitHub Repository\n(branch main)"]
    end

    MOB & LAP -- "HTTPS :443" --> PROXY
    PROXY -- "Internal HTTP" --> APP
    APP -- "Encrypted TCP (SQL)" --> RDBMS
    RDBMS -. "Snapshot Harian" .-> BKP
    GH -- "Auto Deploy saat Merge ke main" --> APP
```

### Pembagian Lingkungan (*Environment*)
| Lingkungan | Tujuan | Infrastruktur |
|---|---|---|
| **Development (Lokal)** | Pengembangan fitur & pengujian unit di laptop masing-masing anggota tim. | Localhost App Server + Local MySQL/PostgreSQL + `.env.local` |
| **Staging / Preview** | Uji integrasi branch `dev` dan eksekusi skenario `TC-01`–`TC-15` sebelum rilis. | Preview Deploy (PaaS) + Database Staging (data dummy) |
| **Production (Live)** | Akses publik untuk demo UAS, evaluasi dosen, dan portfolio. | Cloud PaaS (mis. Railway / Render / Vercel + Managed DB) dengan HTTPS aktif & *uptime monitoring* (`NF-04` ≥ 99,5%) |

---

## 5. ERD / Model Data yang Sesuai

Model data relasional SIM-Perpus terdiri dari **7 tabel ternormalisasi** yang saling terhubung dengan *Foreign Key* dan *constraint* integritas (detail kamus data & DDL lengkap tersedia di [`docs/03-database-erd.md`](03-database-erd.md) dan [`database/schema.sql`](../database/schema.sql)):

```mermaid
erDiagram
    ANGGOTA {
        varchar(15) nim PK
        varchar(100) nama_lengkap
        varchar(255) password_hash
        varchar(50) prodi
        varchar(15) no_hp
        enum status_anggota
    }

    STAFF_USERS {
        varchar(50) username PK
        varchar(100) nama_lengkap
        varchar(255) password_hash
        enum role
        enum status_aktif
    }

    KOLEKSI_BUKU {
        int id_buku PK
        varchar(25) no_eksemplar UK
        varchar(30) nomor_panggil
        varchar(150) judul
        enum jenis_koleksi
        varchar(100) penulis
        varchar(100) penerbit
        year tahun_terbit
        varchar(30) lokasi_rak
        int stok
    }

    TRANSAKSI_PEMINJAMAN {
        int id_transaksi PK
        varchar(20) kode_reservasi UK
        varchar(15) nim FK
        int id_buku FK
        varchar(50) username_petugas FK
        datetime tanggal_reservasi
        datetime batas_ambil_reservasi
        date tanggal_pinjam
        date tanggal_jatuh_tempo
        date tanggal_kembali
        enum status_transaksi
    }

    BOOKMARK {
        int id_bookmark PK
        varchar(15) nim FK
        int id_buku FK
        datetime tanggal_simpan
    }

    DENDA {
        int id_denda PK
        int id_transaksi FK
        int jumlah_hari_telat
        int nominal_denda
        enum status_denda
        date tanggal_bayar
    }

    PESAN_CHAT {
        int id_pesan PK
        varchar(15) nim FK
        varchar(50) username_petugas FK
        enum pengirim
        text isi_pesan
        datetime waktu_kirim
        enum status_baca
    }

    ANGGOTA ||--o{ TRANSAKSI_PEMINJAMAN : "melakukan"
    KOLEKSI_BUKU ||--o{ TRANSAKSI_PEMINJAMAN : "dipinjam_dalam"
    STAFF_USERS ||--o{ TRANSAKSI_PEMINJAMAN : "memverifikasi"
    TRANSAKSI_PEMINJAMAN ||--o| DENDA : "menghasilkan"
    ANGGOTA ||--o{ BOOKMARK : "menyimpan"
    KOLEKSI_BUKU ||--o{ BOOKMARK : "ditandai_pada"
    ANGGOTA ||--o{ PESAN_CHAT : "mengirim_menerima"
    STAFF_USERS ||--o{ PESAN_CHAT : "merespons"
```

---

## 6. Tiga Pertimbangan Kualitas (*Quality Attributes*)

Mengacu pada **Kebutuhan Nonfungsional (Bab 2.6 SRS)**, tiga atribut kualitas utama yang menjadi prioritas desain arsitektur SIM-Perpus adalah:

### 1. Keamanan (*Security* — `NF-01`)
* **RBAC di sisi server:** Setiap *endpoint* dilindungi *middleware* pemeriksaan peran (`mahasiswa`, `petugas`, `pengelola`), bukan sekadar menyembunyikan tombol di UI.
* **Perlindungan kredensial:** Kata sandi wajib di-*hash* (*bcrypt/argon2*), tidak pernah disimpan sebagai teks polos.
* **Integritas input & komunikasi:** Penggunaan *prepared statements*/ORM untuk mencegah SQL Injection, sanitasi pesan *chat* terhadap XSS, serta transmisi terenkripsi via HTTPS.

### 2. Kinerja (*Performance* — `NF-02`)
* **Target terukur:** Waktu respons pencarian katalog dan pemuatan halaman **< 2 detik** hingga 100 pengguna bersamaan.
* **Strategi arsitektur:** Penerapan *database indexing* pada kolom pencarian utama (`judul`, `penulis`, `jenis_koleksi`, `(nim, status_transaksi)`), *pagination* pada daftar katalog/riwayat, serta pemisahan *query* agregasi laporan bulanan agar tidak membebani transaksi sirkulasi harian.

### 3. Kebolehgunaan & Kompatibilitas (*Usability & Portability* — `NF-03`, `NF-05`)
* **Desain *mobile-first* responsif:** Memastikan mahasiswa dapat mengecek stok dan melakukan reservasi dengan nyaman lewat *smartphone*, sementara petugas dan pengelola bekerja efisien di layar *desktop*.
* **Kompatibilitas lintas peramban:** Menggunakan standar HTML5/CSS3 modern agar tampilan konsisten di Google Chrome, Mozilla Firefox, dan Safari tanpa instalasi tambahan.
* *(Pendukung — Ketersediaan `NF-04`):* *Deployment* berbasis *cloud PaaS* dengan *health check* untuk menjaga target *uptime* minimal **99,5%**.

---

## 7. Alasan Keputusan Desain (*Architecture Decision Records / ADR*)

| ID | Keputusan Desain | Alternatif yang Dipertimbangkan | Alasan & *Trade-off* Keputusan |
|---|---|---|---|
| **ADR-01** | **Modular Monolith (3-Tier)** | Microservices | Tim berjumlah 5 orang dengan waktu 1 semester. Modular Monolith menjaga kode tetap terstruktur per modul tanpa beban konfigurasi *service mesh*, *message broker*, dan *distributed transaction*. |
| **ADR-02** | **Basis Data Relasional (RDBMS) dengan ACID Transaction** | NoSQL (MongoDB / Firestore) | Data SIM-Perpus sangat relasional (Anggota–Buku–Transaksi–Denda) dan membutuhkan *row-level locking* / transaksi atomik agar stok buku tidak minus saat 2 mahasiswa mereservasi buku terakhir secara bersamaan. |
| **ADR-03** | **Pemisahan Tabel `anggota` dan `staff_users`** | Satu tabel `users` tunggal dengan banyak kolom nullable | Atribut mahasiswa (`nim`, `prodi`, `no_hp`) berbeda dengan staf (`username`, `role`). Pemisahan ini menjaga skema tetap bersih, mengurangi kolom `NULL`, dan memperjelas relasi verifikasi transaksi. |
| **ADR-04** | **Kombinasi *Cron Job* + Validasi *On-Read* untuk *Auto-Expire* 1×24 Jam** | Hanya mengandalkan pembatalan manual petugas | Jika hanya manual, stok tertahan lama. Dengan *scheduled job* berkala + pengecekan `batas_ambil_reservasi` saat buku diakses, stok selalu akurat secara *real-time* meskipun *worker* sedang jeda. |
| **ADR-05** | **Aplikasi Web Responsif (PWA-ready)** | Aplikasi Mobile Native (Android/iOS) | Satu basis kode langsung melayani *smartphone* mahasiswa dan *desktop* meja layanan petugas tanpa proses distribusi ke Play Store/App Store, menekan biaya dan waktu pengerjaan. |
