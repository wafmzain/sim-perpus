# Perancangan Arsitektur Perangkat Lunak — SIM-Perpus

**Target:** Pertemuan 10 — Rekayasa Perangkat Lunak (RPL)

Dokumen ini menjelaskan rancangan arsitektur **SIM-Perpus** sebelum masuk ke tahap pengodean — mulai dari gaya arsitektur, alur antar-komponen, rencana *deployment*, atribut kualitas yang diprioritaskan, hingga alasan di balik keputusan desain kami.

---

## Checklist Progress (Pertemuan 10)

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

SIM-Perpus memakai **Layered Architecture (3-Tier)** dengan pola komunikasi **Client-Server** dan pendekatan **Modular Monolith**. Pembagian lapisannya dibuat tegas agar masing-masing bagian fokus pada satu tanggung jawab:

1. **Presentation Layer (Client / Frontend):** Tampilan web responsif yang dibuka lewat browser HP atau laptop oleh Mahasiswa, Petugas, dan Pengelola.
2. **Application Layer (Server / Backend):** Pusat seluruh logika bisnis, aturan perpustakaan (kuota maks. 3 buku, lama pinjam 7 hari, denda Rp1.000/hari, *hold* reservasi 1 × 24 jam), dan pengecekan hak akses (RBAC). Kode di dalamnya dipisah per modul fitur supaya tetap rapi.
3. **Data Layer (Database Relasional):** Penyimpanan terpusat untuk data anggota, staf, koleksi buku, transaksi, denda, *bookmark*, dan *chat*.

### Alasan Pemilihan

Kami memilih kombinasi arsitektur ini karena lima alasan praktis:

- **Sesuai kebutuhan stok *real-time*:** Inti SIM-Perpus adalah akurasi stok buku. Dengan server dan basis data relasional terpusat, pengurangan stok saat reservasi bisa diproses secara atomik (*ACID*), jadi dua mahasiswa tidak mungkin sama-sama berhasil memesan satu buku terakhir.
- **Pas dengan kompleksitas sistem:** Aturan sirkulasi memang ketat (termasuk batal otomatis 1 × 24 jam), tetapi semuanya masih berada dalam satu domain perpustakaan. Pemisahan tiga lapisan sudah sangat cukup tanpa perlu kerumitan *Microservices*.
- **Cocok untuk kapasitas tim 5 orang:** Dalam pengerjaan satu semester, **Modular Monolith** memudahkan kami membagi tugas per modul fitur tanpa repot mengelola banyak server atau komunikasi antar-*service*.
- **Lebih mudah dirawat dan diuji:** Karena lapisan tampilan, logika bisnis, dan akses data terpisah, ubahan di tampilan HP tidak mengganggu logika perhitungan denda. Setiap modul juga gampang diuji mengikuti 15 skenario uji (`TC-01`–`TC-15`). Kalau nanti memakai *framework* MVC, pola MVC tetap bisa jalan di dalam lapisan presentasi dan aplikasi.
- **Mendukung target kualitas:** Mempermudah penerapan keamanan (RBAC terpusat di server), keandalan data transaksi, dan pencarian katalog yang cepat.

---

## 2. Diagram Arsitektur

Diagram berikut menggambarkan hubungan antara tiga lapisan SIM-Perpus, tujuh modul inti di sisi server, serta *background job* pembatalan otomatis 1 × 24 jam.

```mermaid
flowchart TB
    subgraph CLIENT["1. Presentation Layer (Client — Browser HP & Laptop)"]
        UI_MHS["Portal Mahasiswa\n(Katalog, Bookmark, Reservasi,\nStatus Pinjam, Chat)"]
        UI_PTG["Panel Petugas\n(Verifikasi, Pinjam/Kembali,\nDenda, Master Data, Chat)"]
        UI_PGL["Dasbor Pengelola\n(Laporan Statistik Bulanan)"]
    end

    subgraph SERVER["2. Application Layer (Server — Modular Monolith)"]
        AUTH["Autentikasi & RBAC\n(Cek Login & Hak Akses 3 Peran)"]

        subgraph MODULES["Modul Fitur Inti"]
            M1["Katalog & Bookmark"]
            M2["Reservasi & Sirkulasi"]
            M3["Pengembalian & Denda"]
            M4["Manajemen Anggota & Koleksi"]
            M5["Chat Bantuan & Laporan"]
        end

        CRON["Auto-Expire 1×24 Jam\n(Batal Otomatis Reservasi Hangus)"]
        DAL["Data Access Layer\n(Prepared Query / ORM)"]
    end

    subgraph DATA["3. Data Layer (Database Server)"]
        DB[("Database Relasional sim_perpus")]
    end

    UI_MHS & UI_PTG & UI_PGL -- "HTTPS Request / Response" --> AUTH
    AUTH --> M1 & M2 & M3 & M4 & M5
    M1 & M2 & M3 & M4 & M5 --> DAL
    CRON --> DAL
    DAL -- "SQL Transaction (ACID)" --> DB
```

### Contoh Alur Interaksi Komponen (Alur Reservasi Buku)

1. **Mahasiswa** membuka katalog lewat browser, memilih buku yang tersedia, lalu menekan tombol **Reservasi**.
2. **Autentikasi & RBAC** mengecek sesi login Mahasiswa (`NIM`). *(Untuk sekadar mencari katalog, halaman tetap bisa diakses publik tanpa login.)*
3. **Modul Reservasi & Sirkulasi** memeriksa syarat peminjaman: akun aktif, bebas tunggakan denda, kuota pinjam `< 3`, dan `stok > 0`.
4. **Data Access Layer** mengurangi stok (`-1`) dan menyimpan data reservasi beserta Kode Reservasi Digital ke **Database** dalam satu transaksi atomik.
5. Jika buku tidak diambil dalam **1 × 24 jam**, komponen **Auto-Expire** otomatis mengubah status menjadi `dibatalkan` dan mengembalikan stok (`+1`).

---

## 3. Komponen Utama

Di sisi aplikasi, sistem dipecah menjadi **7 komponen utama** agar batas tugasnya jelas dan gampang dibagi ke 5 anggota tim:

| No | Komponen / Modul | Tanggung Jawab Utama | Acuan SRS |
| --- | --- | --- | --- |
| 1 | **Autentikasi & RBAC** | Menangani login (NIM untuk mahasiswa, Username untuk petugas/pengelola), *hashing* kata sandi, pengelolaan sesi, dan memblokir akses di luar peran. | `FR-01`, `NF-01` |
| 2 | **Katalog & Bookmark** | Menyediakan pencarian koleksi (judul, penulis, kategori) secara publik dan *real-time*, detail nomor panggil & lokasi rak, serta pengelolaan *bookmark* pribadi. | `FR-02`, `FR-03`, `FR-04` |
| 3 | **Reservasi & Sirkulasi** | Mengecek kelayakan peminjam, menahan stok (`-1`) selama 1 × 24 jam, menerbitkan Kode Reservasi Digital, memproses konfirmasi pinjam/pinjam langsung (jatuh tempo `+7` hari), dan menampilkan status serta riwayat pinjaman. | `FR-05`, `FR-06`, `FR-07` |
| 4 | **Auto-Expire Reservasi** | Mengecek secara berkala reservasi yang melewati batas 1 × 24 jam, lalu membatalkannya otomatis dan mengembalikan stok (`+1`). | `FR-05` |
| 5 | **Pengembalian & Denda** | Memproses pengembalian lewat NIM atau kode buku, menghitung denda otomatis (`hari_telat × Rp1.000`), mencatat pelunasan di meja layanan, mengubah status menjadi `selesai`, dan menambah stok (`+1`). | `FR-08` |
| 6 | **Manajemen Anggota & Koleksi** | CRUD data mahasiswa dengan validasi NIM unik dan status aktif/nonaktif, serta CRUD koleksi buku dengan aturan menolak penghapusan buku yang sedang dipinjam. | `FR-09`, `FR-10` |
| 7 | **Chat Bantuan & Laporan Bulanan** | Mengelola percakapan teks dua arah mahasiswa–petugas secara kronologis, serta menyajikan rekap statistik peminjaman, pengembalian, dan denda per bulan/tahun untuk Pengelola (bisa diunduh/dicetak). | `FR-11`, `FR-12` |

---

## 4. Rancangan *Deployment*

### Struktur *Deployment*

SIM-Perpus memakai susunan *deployment* tiga bagian yang sederhana: **Client (Browser) ↔ Application Server ↔ Database Server**, terhubung ke GitHub untuk *auto-deploy* dari branch `main`.

```mermaid
flowchart LR
    subgraph CLIENT["Client (Perangkat Pengguna)"]
        HP["Browser HP\n(Mahasiswa)"]
        PC["Browser Laptop\n(Petugas & Pengelola)"]
    end

    subgraph SERVER["Application Server"]
        APP["Aplikasi SIM-Perpus\n(Web UI + Backend API +\nAuto-Expire 1×24 Jam)"]
    end

    subgraph DBNODE["Database Server"]
        DB[("Database Relasional\n(MySQL / MariaDB)")]
    end

    subgraph GIT["Version Control"]
        GH["GitHub (branch main)"]
    end

    HP & PC -- "HTTPS" --> APP
    APP -- "Koneksi SQL" --> DB
    GH -. "Auto-Deploy" .-> APP
```

### Lingkungan Eksekusi (*Environment*)

| Lingkungan | Cara Menjalankan | Tujuan |
| --- | --- | --- |
| **Lokal (Pengembangan Tim)** | Dijalankan di laptop masing-masing anggota: Web UI, Backend API, dan Database lokal (`localhost` MySQL/MariaDB) memakai file `.env` pribadi. | Memudahkan 5 anggota mengerjakan fitur di branch masing-masing tanpa saling mengganggu dan tanpa harus langsung menyewa hosting. |
| **Cloud PaaS (Demo & Production)** | Di-deploy ke layanan Cloud PaaS (misalnya Railway / Render / Vercel + Managed DB) yang tersambung ke branch `main` di GitHub. | Mendapatkan HTTPS otomatis, *auto-deploy* setiap kode lulus review, serta *uptime* stabil untuk demo kelas dan UAS (`NF-04` ≥ 99,5%). |

---

## 5. ERD atau Model Data yang Sesuai

*(Belum diisi — akan dilengkapi pada tahap perancangan ERD.)*

---

## 6. Tiga Pertimbangan Kualitas

Mengacu pada standar **ISO/IEC 25010:2023** dan kebutuhan nonfungsional di SRS, ada tiga atribut kualitas utama yang kami prioritaskan:

### 1. *Security* (Keamanan — `NF-01`)
- **Kenapa penting:** Sistem punya tiga peran dengan hak akses berbeda dan menyimpan data pribadi mahasiswa. Mahasiswa tentu tidak boleh bisa mengubah stok buku, menghapus denda, atau membuka laporan pengelola.
- **Penerapan di arsitektur:**
  - Pengecekan hak akses (RBAC) wajib dijalankan di **server (*middleware*)**, bukan sekadar menyembunyikan tombol di tampilan depan.
  - Kata sandi disimpan dalam bentuk *hash* (`bcrypt`/`argon2`), bukan teks biasa.
  - Kueri basis data memakai *prepared statement*/ORM (mencegah *SQL Injection*), input *chat* disanitasi (mencegah XSS), dan komunikasi berjalan di atas HTTPS.

### 2. *Reliability* (Keandalan — `NF-04` & Integritas Transaksi)
- **Kenapa penting:** Data stok dan sirkulasi adalah inti layanan. Jika koneksi putus di tengah transaksi atau dua mahasiswa memesan buku terakhir di waktu bersamaan, data tidak boleh rusak atau membuat stok menjadi minus.
- **Penerapan di arsitektur:**
  - Perubahan stok dibungkus dalam **transaksi basis data (ACID)** agar selalu konsisten.
  - Komponen **Auto-Expire 1 × 24 jam** mencegah stok "nyangkut" karena reservasi yang tidak diambil.
  - Hosting di *cloud* membantu menjaga target ketersediaan minimal **99,5% per bulan** (`NF-04`).

### 3. *Performance Efficiency* (Efisiensi Kinerja — `NF-02`)
- **Kenapa penting:** Menjelang UTS/UAS atau penyusunan skripsi, banyak mahasiswa mencari katalog secara bersamaan. SRS menargetkan waktu respons **< 2 detik** hingga 100 pengguna serentak.
- **Penerapan di arsitektur:**
  - Menambahkan **index** pada kolom yang sering dicari dan disaring (`judul`, `penulis`, `kategori`, `jenis_koleksi`, `nim`, `status_transaksi`).
  - Memakai **pagination** pada daftar katalog, anggota, dan riwayat pinjaman agar data yang dimuat tetap ringan.
  - Rekap laporan bulanan dihitung langsung lewat agregasi SQL (`COUNT`/`SUM` per bulan dan tahun).

> **Catatan Kualitas Pendukung:** Di luar tiga prioritas di atas, ***Maintainability*** (ISO/IEC 25010:2023) dijaga lewat pemisahan 7 modul agar mudah dirawat tim 5 orang, sedangkan ***Usability & Portability*** (`NF-03`, `NF-05`) dipenuhi lewat desain web responsif yang diuji di Chrome, Firefox, dan Safari.

---

## 7. Alasan Keputusan Desain

Tabel ini merangkum 5 keputusan desain utama SIM-Perpus beserta pertimbangan mengapa kami memilihnya dibanding alternatif lain:

| No | Keputusan Desain | Alternatif yang Ditolak | Alasan Pemilihan |
| --- | --- | --- | --- |
| 1 | **Layered Architecture + Modular Monolith** | *Microservices* & MVC murni | *Microservices* terlalu rumit untuk tim 5 mahasiswa dalam 1 semester. Dibanding MVC murni, *Layered Architecture* memisahkan logika bisnis dan *background job* 24 jam lebih rapi dari UI dan database (MVC tetap bisa dipakai di level kode framework). |
| 2 | **Database Relasional (SQL)** | *NoSQL* | Data perpustakaan punya relasi ketat (anggota, buku, transaksi, denda) dan aturan sensitif (stok `>= 0`, NIM unik). Basis data relasional mendukung transaksi **ACID** dan *Foreign Key* secara bawaan. |
| 3 | **Auto-Expire Reservasi 1 × 24 Jam** | Pembatalan manual oleh petugas | Kalau petugas harus mengecek dan membatalkan satu per satu, stok buku rawan "nyangkut" dan merugikan mahasiswa lain. Pembatalan otomatis menjaga stok selalu akurat. |
| 4 | **Aplikasi Web Responsif** | Aplikasi Mobile Native (Android/iOS) | Mahasiswa butuh akses cepat dari HP tanpa repot instal aplikasi, sedangkan petugas dan pengelola bekerja di laptop meja layanan. Satu web responsif langsung melayani keduanya dan menghemat waktu pengerjaan. |
| 5 | **Katalog Publik, Transaksi Wajib Login** | Wajib login sejak halaman awal | Tujuan utama mahasiswa adalah cepat mengecek stok dan letak rak sebelum datang ke kampus. Membuka katalog secara publik mempermudah pengguna, sementara aksi ubah data (reservasi, *bookmark*, *chat*, sirkulasi) tetap aman di balik login. |
