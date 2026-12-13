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
SIM-Perpus menggunakan **Layered Architecture (3-Tier)** dengan pola komunikasi **Client-Server** dan pendekatan **Modular Monolith**.

Sistem dibagi menjadi 3 lapisan dengan tanggung jawab yang tegas:
1. **Presentation Layer (Client / Frontend):** Antarmuka web responsif yang diakses lewat browser HP atau laptop oleh Mahasiswa, Petugas, dan Pengelola.
2. **Application Layer (Server / Backend):** Pusat seluruh logika bisnis, validasi aturan perpustakaan (kuota maks. 3 buku, masa pinjam 7 hari, denda Rp1.000/hari, *hold* reservasi 1×24 jam), dan pengecekan hak akses (RBAC). Kode di dalamnya dibagi per modul fitur agar rapi.
3. **Data Layer (Database Relasional):** Penyimpanan terpusat untuk seluruh data anggota, staf, koleksi buku, transaksi, denda, bookmark, dan chat.

### Alasan Pemilihan
Pemilihan arsitektur ini didasarkan pada lima pertimbangan utama:
* **Kebutuhan fungsional:** Inti SIM-Perpus adalah stok buku yang akurat *real-time*. Dengan server dan database relasional terpusat, pengurangan stok saat reservasi diproses secara atomik (*ACID*) sehingga dua mahasiswa tidak mungkin merebut 1 buku terakhir secara bersamaan.
* **Kompleksitas aplikasi:** Aturan bisnis sirkulasi cukup ketat (termasuk pembatalan otomatis 1×24 jam), tetapi masih dalam satu domain perpustakaan. Memisahkan lapisan UI, logika bisnis, dan akses data sudah cukup tanpa kerumitan *Microservices*.
* **Kemampuan tim:** Proyek dikerjakan 5 mahasiswa dalam 1 semester. Pendekatan **Modular Monolith** membuat tim bisa membagi pekerjaan per modul tanpa repot mengurus banyak server dan komunikasi antar-service.
* **Kemudahan pengembangan:** Karena tiap lapisan terpisah, perubahan tampilan HP tidak merusak logika denda, dan setiap modul mudah diuji sesuai 15 skenario uji (`TC-01`–`TC-15`). Jika implementasi memakai framework MVC, pola MVC tetap bisa diterapkan di dalam lapisan presentasi dan aplikasi.
* **Kebutuhan kualitas sistem:** Mendukung kontrol keamanan (RBAC terpusat di server), keandalan data transaksi, dan kinerja pencarian yang cepat.

---

## 2. Diagram Arsitektur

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
1. **Mahasiswa** membuka katalog lewat browser dan memilih buku yang tersedia, lalu klik **Reservasi**.
2. **Autentikasi & RBAC** memverifikasi sesi login Mahasiswa (`NIM`). *(Pencarian katalog tetap terbuka publik tanpa login.)*
3. **Modul Reservasi & Sirkulasi** memvalidasi syarat bisnis: akun aktif, tidak punya tunggakan denda, kuota pinjam `< 3`, dan stok `> 0`.
4. **Data Access Layer** mengurangi stok (`-1`) dan menyimpan transaksi reservasi beserta Kode Reservasi Digital ke **Database** dalam satu transaksi atomik.
5. Jika buku tidak diambil dalam **1×24 jam**, komponen **Auto-Expire** otomatis mengubah status menjadi `dibatalkan` dan mengembalikan stok (`+1`).

---

## 3. Komponen Utama

Sistem dibagi menjadi **7 komponen inti** agar tanggung jawab setiap bagian jelas dan mudah dibagi ke 5 anggota tim:

| No | Komponen / Modul | Tanggung Jawab Utama | Acuan SRS |
|---|---|---|---|
| 1 | **Autentikasi & RBAC** | Menangani login (NIM untuk mahasiswa, Username untuk petugas/pengelola), *hashing* kata sandi, sesi aktif, dan memblokir akses di luar peran. | `FR-01`, `NF-01` |
| 2 | **Katalog & Bookmark** | Menyediakan pencarian koleksi (judul, penulis, kategori) secara publik dan *real-time*, detail nomor panggil & lokasi rak, serta kelola *bookmark* pribadi. | `FR-02`, `FR-03`, `FR-04` |
| 3 | **Reservasi & Sirkulasi** | Memvalidasi kelayakan peminjam, menahan stok (`-1`) selama 1×24 jam, menerbitkan Kode Reservasi Digital, memproses konfirmasi pinjam/pinjam langsung (jatuh tempo +7 hari), serta menampilkan status & riwayat pinjaman. | `FR-05`, `FR-06`, `FR-07` |
| 4 | **Auto-Expire Reservasi** | Menjalankan pengecekan berkala terhadap reservasi yang melewati batas 1×24 jam, lalu membatalkannya secara otomatis dan mengembalikan stok (`+1`). | `FR-05` |
| 5 | **Pengembalian & Denda** | Memproses pengembalian berdasarkan NIM atau kode buku, menghitung denda otomatis (`hari_telat × Rp1.000`), mencatat pelunasan di meja layanan, mengubah status menjadi `selesai`, dan mengembalikan stok (`+1`). | `FR-08` |
| 6 | **Manajemen Anggota & Koleksi** | CRUD data mahasiswa dengan validasi NIM unik dan status aktif/nonaktif, serta CRUD koleksi buku dengan aturan menolak penghapusan buku yang sedang dipinjam. | `FR-09`, `FR-10` |
| 7 | **Chat Bantuan & Laporan Bulanan** | Mengelola percakapan teks dua arah mahasiswa–petugas secara kronologis, serta merekap statistik peminjaman, pengembalian, dan denda per bulan/tahun untuk Pengelola (bisa diunduh/dicetak). | `FR-11`, `FR-12` |

---

## 4. Rancangan *Deployment*

### Struktur *Deployment*
SIM-Perpus menggunakan struktur *deployment* 3 bagian yang sederhana: **Client (Browser) ↔ Application Server ↔ Database Server**.

```mermaid
flowchart LR
    subgraph CLIENT["Client (Perangkat Pengguna)"]
        HP["📱 Browser HP\n(Mahasiswa)"]
        PC["💻 Browser Laptop\n(Petugas & Pengelola)"]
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
|---|---|---|
| **Lokal (Pengembangan Tim)** | Dijalankan di laptop masing-masing anggota: Frontend/Web, Backend API, dan Database lokal (`localhost` MySQL/MariaDB) dengan file `.env` pribadi. | Memudahkan 5 anggota mengerjakan fitur di branch masing-masing tanpa saling mengganggu dan tanpa harus langsung menyewa hosting. |
| **Cloud PaaS (Demo & Production)** | Di-deploy ke layanan Cloud PaaS (misalnya Railway / Render / Vercel + Managed DB) yang terhubung ke branch `main` di GitHub. | Mendapatkan HTTPS otomatis, *auto-deploy* setiap kali kode lulus review, dan *uptime* stabil untuk demo kelas serta UAS (`NF-04` ≥ 99,5%). |

---

## 5. ERD atau Model Data yang Sesuai

*(Belum diisi — akan dilengkapi pada tahap perancangan ERD.)*

---

## 6. Tiga Pertimbangan Kualitas

Mengacu pada standar **ISO/IEC 25010:2023** dan kebutuhan nonfungsional pada SRS, tiga atribut kualitas utama yang menjadi prioritas desain SIM-Perpus adalah:

### 1. *Security* (Keamanan — `NF-01`)
* **Alasan:** Sistem memiliki 3 peran dengan hak akses berbeda dan menyimpan data pribadi mahasiswa. Mahasiswa tidak boleh bisa mengubah stok buku, menghapus denda, atau membuka laporan pengelola.
* **Penerapan di arsitektur:**
  * Validasi hak akses (RBAC) wajib dijalankan di **server (*middleware*)**, bukan hanya menyembunyikan tombol di tampilan depan.
  * Kata sandi disimpan dalam bentuk *hash* (`bcrypt`/`argon2`), bukan teks biasa.
  * Akses database memakai *prepared statement*/ORM (cegah *SQL Injection*), input *chat* disanitasi (cegah XSS), dan komunikasi menggunakan HTTPS.

### 2. *Reliability* (Keandalan — `NF-04` & Integritas Transaksi)
* **Alasan:** Data stok dan peminjaman adalah inti sistem. Jika koneksi terputus di tengah proses atau dua mahasiswa mereservasi buku terakhir bersamaan, data tidak boleh rusak atau stok menjadi minus.
* **Penerapan di arsitektur:**
  * Operasi pengurangan/pengembalian stok dibungkus dalam **transaksi database (ACID)** agar selalu konsisten.
  * Komponen **Auto-Expire 1×24 jam** menjaga stok tidak "nyangkut" karena reservasi yang hangus.
  * Hosting berbasis cloud menjaga target ketersediaan sistem minimal **99,5% per bulan** (`NF-04`).

### 3. *Performance Efficiency* (Efisiensi Kinerja — `NF-02`)
* **Alasan:** Saat jam sibuk kampus (menjelang UTS/UAS atau penyusunan skripsi), banyak mahasiswa mencari katalog bersamaan. SRS menargetkan waktu respons **< 2 detik** hingga 100 pengguna bersamaan.
* **Penerapan di arsitektur:**
  * Penambahan **index** pada kolom yang sering dicari dan disaring (`judul`, `penulis`, `kategori`, `jenis_koleksi`, `nim`, `status_transaksi`).
  * Penerapan **pagination** pada daftar katalog, anggota, dan riwayat pinjaman agar beban data tetap ringan.
  * Perhitungan laporan bulanan dilakukan dengan agregasi langsung di database (`COUNT`/`SUM` per bulan dan tahun).

> **Catatan Kualitas Pendukung:** Selain 3 prioritas di atas, ***Maintainability*** (ISO/IEC 25010:2023) dijaga lewat pemisahan kode menjadi 7 modul agar mudah dirawat tim 5 orang, serta ***Usability & Portability*** (`NF-03`, `NF-05`) dipenuhi lewat desain web responsif yang diuji di Chrome, Firefox, dan Safari.

---

## 7. Alasan Keputusan Desain

Berikut 5 keputusan desain utama pada SIM-Perpus beserta alasan mengapa keputusan tersebut dipilih dibanding alternatifnya:

| No | Keputusan Desain | Alternatif yang Ditolak | Alasan Pemilihan |
|---|---|---|---|
| 1 | **Layered Architecture + Modular Monolith** | *Microservices* & MVC murni | *Microservices* terlalu rumit untuk 5 mahasiswa dalam 1 semester. Sementara dibanding MVC murni, *Layered Architecture* memisahkan logika bisnis dan *background job* 24 jam lebih rapi dari UI dan database (MVC tetap bisa dipakai di level kode framework). |
| 2 | **Database Relasional (SQL)** | *NoSQL* | Data perpustakaan memiliki relasi ketat (anggota, buku, transaksi, denda) dan aturan sensitif (stok `>= 0`, NIM unik). Database relasional mendukung transaksi **ACID** dan *Foreign Key* secara bawaan sehingga integritas data terjamin. |
| 3 | **Auto-Expire Reservasi 1×24 Jam** | Pembatalan manual oleh petugas | Jika mengandalkan petugas membatalkan satu per satu, stok buku rawan "nyangkut" dan merugikan mahasiswa lain. Pembatalan otomatis memastikan stok selalu akurat *real-time*. |
| 4 | **Aplikasi Web Responsif** | Aplikasi Mobile Native (Android/iOS) | Mahasiswa butuh akses cepat dari HP tanpa instal aplikasi, sedangkan petugas dan pengelola bekerja di laptop meja layanan. Satu web responsif langsung melayani keduanya dan menghemat waktu pengembangan. |
| 5 | **Katalog Publik, Transaksi Wajib Login** | Wajib login sejak halaman awal | Tujuan utama mahasiswa adalah cepat mengecek stok dan lokasi rak sebelum datang ke perpustakaan. Membuka katalog secara publik mempermudah pengguna, sementara aksi ubah data (reservasi, bookmark, chat, sirkulasi) tetap aman di balik login. |
