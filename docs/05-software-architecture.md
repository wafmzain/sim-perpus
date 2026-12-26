# Perancangan Arsitektur Perangkat Lunak — SIM-Perpus

**Target:** Pertemuan 10 — Rekayasa Perangkat Lunak (RPL)

Dokumen ini menjelaskan rancangan arsitektur **SIM-Perpus** sebelum masuk ke tahap pengodean — mulai dari susunan sistem, alur kerja antar-bagian, rencana *hosting*, standar kualitas yang dijaga, sampai alasan kenapa kami memilih rancangan tersebut.

---

## Checklist Progress (Pertemuan 10)

- [x] **1. Gaya arsitektur dan alasan pemilihan**
- [x] **2. Diagram arsitektur**
- [x] **3. Komponen utama**
- [x] **4. Rancangan *deployment***
- [x] **5. ERD atau model data yang sesuai**
- [x] **6. Tiga pertimbangan kualitas**
- [x] **7. Alasan keputusan desain**

---

## 1. Gaya Arsitektur dan Alasan Pemilihan

### Gaya Arsitektur yang Dipilih

SIM-Perpus memakai **Layered Architecture (3 Lapisan / 3-Tier)** dengan pola **Client-Server** dan pendekatan **Modular Monolith**. Singkatnya, aplikasi berjalan dalam satu proyek utama (*monolith*), tetapi kodenya dibagi rapi menjadi modul per fitur dan dipisah menjadi tiga lapisan dengan tugas yang jelas:

1. **Lapisan Tampilan (*Presentation Layer* / Client):** Halaman web responsif yang dibuka lewat browser HP atau laptop oleh Mahasiswa, Petugas, dan Pengelola.
2. **Lapisan Aplikasi (*Application Layer* / Server):** Pusat seluruh aturan perpustakaan (kuota maks. 3 buku, lama pinjam 7 hari, denda Rp1.000/hari, batas ambil reservasi 1 × 24 jam) dan pengecekan hak akses (RBAC). Kode di dalamnya dipisah per modul fitur agar tidak bercampur.
3. **Lapisan Data (*Data Layer* / Database Relasional):** Tempat penyimpanan terpusat untuk semua data anggota, staf, koleksi buku, transaksi, denda, *bookmark*, dan *chat*.

### Alasan Pemilihan

Kami memilih susunan arsitektur ini karena lima alasan praktis:

- **Stok buku harus selalu akurat:** Inti SIM-Perpus adalah jumlah stok *real-time*. Dengan server dan database terpusat, proses mengurangi stok dan mencatat reservasi dijalankan dalam satu paket transaksi yang harus berhasil bersamaan atau batal bersamaan. Jadi, tidak mungkin ada dua mahasiswa yang sama-sama berhasil memesan satu buku terakhir.
- **Sesuai dengan ukuran aplikasi:** Aturan peminjaman memang cukup ketat (termasuk kedaluwarsa otomatis 1 × 24 jam), tetapi semuanya masih dalam satu layanan perpustakaan. Memisahkan tampilan, logika server, dan database sudah cukup — tidak perlu memecah aplikasi menjadi banyak server terpisah (*Microservices*).
- **Pas untuk tim 5 orang:** Pendekatan **Modular Monolith** memudahkan kami membagi pekerjaan per modul fitur di satu repositori tanpa repot mengurus banyak server.
- **Lebih mudah dirawat dan diuji:** Karena lapisan tampilan, logika, dan data dipisah, mengubah tampilan di HP tidak akan mengganggu rumus perhitungan denda. Setiap modul juga gampang dites mengikuti 25 skenario uji (`TC-01`–`TC-25`). Kalau nanti memakai *framework* MVC, pola MVC tetap bisa dipakai di dalam lapisan tampilan dan aplikasi.
- **Mendukung keamanan dan kecepatan:** Pengecekan hak akses (RBAC) terpusat di server, data transaksi terjaga, dan pencarian katalog tetap cepat.

---

## 2. Diagram Arsitektur

Diagram di bawah ini menggambarkan alur kerja dari perangkat pengguna (HP/laptop), masuk ke server aplikasi yang berisi modul-modul fitur dan pengecekan otomatis 1 × 24 jam, lalu tersambung ke database.

```mermaid
flowchart TB
    subgraph CLIENT["1. Lapisan Tampilan (Client — Browser HP & Laptop)"]
        UI_MHS["Portal Mahasiswa\n(Katalog, Bookmark, Reservasi,\nStatus Pinjam, Chat)"]
        UI_PTG["Panel Petugas\n(Verifikasi, Pinjam/Kembali,\nDenda, Master Data, Chat)"]
        UI_PGL["Dasbor Pengelola\n(Laporan Statistik Bulanan)"]
    end

    subgraph SERVER["2. Lapisan Aplikasi (Server — Modular Monolith)"]
        AUTH["Autentikasi & RBAC\n(Cek Login & Hak Akses 3 Peran)"]

        subgraph MODULES["Modul Fitur Inti"]
            M1["Katalog & Bookmark"]
            M2["Reservasi & Sirkulasi"]
            M3["Pengembalian & Denda"]
            M4["Manajemen Anggota & Koleksi"]
            M5["Chat Bantuan & Laporan"]
        end

        CRON["Auto-Expire 1×24 Jam\n(Reservasi Kedaluwarsa Otomatis)"]
        DAL["Akses Database\n(Kueri Aman / ORM)"]
    end

    subgraph DATA["3. Lapisan Data (Database Server)"]
        DB[("Database Relasional sim_perpus")]
    end

    UI_MHS & UI_PTG & UI_PGL -- "HTTPS (Request / Response)" --> AUTH
    AUTH --> M1 & M2 & M3 & M4 & M5
    M1 & M2 & M3 & M4 & M5 --> DAL
    CRON --> DAL
    DAL -- "Transaksi SQL" --> DB
```

### Contoh Alur Kerja (Proses Reservasi Buku)

1. **Mahasiswa** membuka katalog lewat browser, memilih buku yang tersedia, lalu menekan tombol **Reservasi**.
2. **Autentikasi & RBAC** mengecek apakah mahasiswa sudah login dengan `NIM`. *(Untuk sekadar mencari buku di katalog, halaman tetap terbuka tanpa login.)*
3. **Modul Reservasi & Sirkulasi** mengecek syarat peminjaman: koleksi berjenis buku fisik (jurnal cetak dan referensi skripsi hanya baca di tempat), akun aktif, tidak punya tunggakan denda, pinjaman aktif masih `< 3`, reservasi aktif masih `< 3`, belum ada reservasi aktif untuk judul yang sama, dan `stok > 0`.
4. **Akses Database** mengurangi stok (`-1`) sekaligus menyimpan data reservasi dan Kode Reservasi Digital ke **Database** dalam satu langkah yang tuntas bersamaan.
5. Jika buku tidak diambil dalam **1 × 24 jam**, komponen **Auto-Expire** otomatis mengubah status menjadi `kedaluwarsa`, mencatat `tanggal_batal`, dan mengembalikan stok (`+1`).

---

## 3. Komponen Utama

Di sisi server, fitur sistem dibagi menjadi **7 komponen utama** agar tugas tiap bagian jelas dan mudah dibagi ke 5 anggota tim:

| No | Komponen / Modul | Tanggung Jawab Utama | Acuan SRS |
| --- | --- | --- | --- |
| 1 | **Autentikasi & RBAC** | Menangani login (NIM untuk mahasiswa, Username untuk petugas/pengelola), mengacak (*hash*) kata sandi, menjaga sesi login, dan memblokir akses di luar peran. | `FR-01`, `NF-01` |
| 2 | **Katalog & Bookmark** | Menyediakan pencarian koleksi (judul, penulis, kategori) secara publik dan *real-time*, *cover*/*placeholder*, label **Referensi** untuk jurnal cetak dan referensi skripsi, detail nomor panggil & lokasi rak, serta pengelolaan *bookmark* pribadi. | `FR-02`, `FR-03`, `FR-04` |
| 3 | **Reservasi & Sirkulasi** | Mengecek syarat peminjam (termasuk hanya buku fisik, maksimal 3 reservasi aktif, dan 1 reservasi aktif per judul), menahan stok (`-1`) selama 1 × 24 jam, menerbitkan Kode Reservasi Digital, memproses konfirmasi pinjam atau pinjam langsung (jatuh tempo `+7` hari, tanpa perpanjangan), dan menampilkan status serta riwayat pinjaman. | `FR-05`, `FR-06`, `FR-07` |
| 4 | **Auto-Expire Reservasi** | Mengecek secara berkala reservasi yang melewati batas 1 × 24 jam, lalu mengubahnya menjadi `kedaluwarsa` dan mengembalikan stok (`+1`). | `FR-05` |
| 5 | **Pengembalian & Denda** | Memproses pengembalian lewat NIM atau kode buku, menghitung denda final otomatis (`hari_telat × Rp1.000` per eksemplar), mengubah status menjadi `selesai`, menambah stok (`+1`), dan mencatat pelunasan denda yang dibayar langsung ke petugas. | `FR-08` |
| 6 | **Manajemen Anggota & Koleksi** | Petugas membuat, mengubah, dan menonaktifkan data mahasiswa dengan cek NIM unik (tanpa pendaftaran mandiri), pengelola membuat/menonaktifkan akun staf, serta kelola data koleksi termasuk jenis koleksi dan *cover* dengan aturan menolak hapus jika koleksi masih direservasi/dipinjam. | `FR-01`, `FR-09`, `FR-10` |
| 7 | **Chat Bantuan & Laporan Bulanan** | Mengelola percakapan teks dua arah mahasiswa–petugas secara berurutan (tanpa lampiran, mengikuti jam layanan), serta menyajikan rekap peminjaman, pengembalian, reservasi, denda terbit, dan denda lunas per bulan/tahun sesuai definisi `FR-11` untuk Pengelola (bisa diunduh atau dicetak). | `FR-11`, `FR-12` |

---

## 4. Rancangan *Deployment*

### Struktur *Deployment*

Susunan *hosting* SIM-Perpus terdiri dari tiga bagian utama: **Perangkat Pengguna (Browser) ↔ Server Aplikasi ↔ Server Database**. Repositori GitHub terhubung ke server aplikasi sehingga setiap pembaruan di branch `main` bisa langsung terpasang otomatis (*auto-deploy*).

```mermaid
flowchart LR
    subgraph CLIENT["Client (Perangkat Pengguna)"]
        HP["Browser HP\n(Mahasiswa)"]
        PC["Browser Laptop\n(Petugas & Pengelola)"]
    end

    subgraph SERVER["Server Aplikasi"]
        APP["Aplikasi SIM-Perpus\n(Web UI + Backend API +\nAuto-Expire 1×24 Jam)"]
    end

    subgraph DBNODE["Server Database"]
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
| **Lokal (Laptop Tim)** | Dijalankan di laptop masing-masing anggota (`localhost`) dengan konfigurasi file `.env` pribadi. | Memudahkan 5 anggota mengerjakan fitur di branch masing-masing tanpa saling mengganggu dan tanpa biaya *hosting* selama pengembangan. |
| **Cloud / Hosting Online** | Di-deploy ke layanan *cloud* (misalnya Railway / Render) dengan database **MySQL/MariaDB** yang terhubung ke branch `main` GitHub. | Mendapatkan koneksi HTTPS otomatis, pembaruan otomatis setelah kode dicek tim, dan aplikasi tetap stabil saat diakses bersama (`NF-04` ≥ 99,5%). |

SIM-Perpus berdiri sendiri dan tidak terintegrasi secara *real-time* dengan SLiMS pada semester ini. Sebelum *go-live*, petugas memasukkan atau mengimpor data awal anggota dan koleksi dari data SLiMS yang tersedia. Basis data dicadangkan setiap hari dengan retensi minimal 7 hari (`NF-04`).

---

## 5. ERD atau Model Data yang Sesuai

Model data SIM-Perpus dirancang pada [`docs/03-database-erd.md`](03-database-erd.md) dengan basis data **MySQL/MariaDB**, terdiri dari 7 tabel utama: `anggota`, `staff_users`, `koleksi_buku` (termasuk `jenis_koleksi` dan `cover_url`), `transaksi_peminjaman` (termasuk status `kedaluwarsa`/`dibatalkan` dan `tanggal_batal`), `bookmark`, `denda`, dan `pesan_chat`. Tabel `transaksi_peminjaman` menjadi pusat relasi antara anggota, koleksi, dan petugas yang memverifikasi, sedangkan setiap transaksi dapat menghasilkan paling banyak satu catatan `denda`.

---

## 6. Tiga Pertimbangan Kualitas

Mengacu pada standar kualitas perangkat lunak **ISO/IEC 25010:2023** dan kebutuhan nonfungsional di SRS, ada tiga hal utama yang kami jaga dalam rancangan ini:

### 1. Keamanan (*Security* — `NF-01`)
- **Kenapa penting:** Sistem punya tiga peran berbeda dan menyimpan data pribadi mahasiswa. Mahasiswa tidak boleh bisa mengubah stok buku, menghapus denda, atau membuka laporan pengelola.
- **Cara menerapkannya:**
  - Pengecekan hak akses (RBAC) wajib dilakukan di **server**, bukan hanya menyembunyikan tombol di tampilan depan (jadi tetap ditolak meskipun pengguna mengetik URL secara langsung).
  - Kata sandi di-*hash* dengan algoritma *password hashing* (mis. bcrypt) sebelum disimpan ke database, dan sesi berakhir otomatis setelah 30 menit tidak aktif (`NF-01`).
  - Input pengguna dipisahkan dari perintah database agar tidak bisa disisipi kode berbahaya, teks *chat* dibersihkan sebelum ditampilkan, dan koneksi memakai HTTPS.

### 2. Keandalan (*Reliability* — `NF-04` & Keutuhan Data)
- **Kenapa penting:** Data stok dan peminjaman adalah inti sistem. Jika koneksi tiba-tiba putus di tengah proses atau dua mahasiswa memesan buku terakhir di waktu bersamaan, data tidak boleh rusak atau membuat stok jadi minus.
- **Cara menerapkannya:**
  - Pengurangan/pengembalian stok dan pencatatan transaksi dijalankan sebagai satu paket transaksi database (berhasil keduanya atau batal keduanya, jadi stok tidak pernah selisih).
  - Fitur **Auto-Expire 1 × 24 jam** menjaga agar stok tidak "nyangkut" karena reservasi yang tidak diambil, dan *backup* basis data harian dengan retensi minimal 7 hari menjaga data dapat dipulihkan (`NF-04`).
  - *Hosting* di layanan *cloud* membantu menjaga sistem tetap aktif minimal **99,5% per bulan** (`NF-04`).

### 3. Kecepatan & Efisiensi (*Performance Efficiency* — `NF-02`)
- **Kenapa penting:** Saat periode sibuk kampus, banyak mahasiswa bisa membuka katalog bersamaan. SRS menargetkan pencarian katalog dan muat halaman tetap **di bawah 2 detik untuk minimal 95% permintaan** pada data hingga 1.000 koleksi dan 50 pengguna bersamaan.
- **Cara menerapkannya:**
  - Menambahkan **index** di database pada kolom yang sering dicari dan disaring (`judul`, `penulis`, `kategori`, `jenis_koleksi`, `nim`, `status_transaksi`) supaya pencarian tidak perlu membaca seluruh tabel satu per satu.
  - Menampilkan daftar buku, anggota, dan riwayat **per halaman** (*pagination*) agar halaman tetap ringan.
  - Rekap laporan bulanan dihitung langsung di database (`COUNT`/`SUM`) sehingga server tidak perlu menarik semua baris transaksi dulu.

> **Catatan Kualitas Tambahan:** Selain tiga prioritas di atas, kemudahan perawatan (*Maintainability*) dijaga lewat pemisahan 7 modul agar rapi dikerjakan tim 5 orang, sementara kenyamanan tampilan (*Usability & Portability* — `NF-03`, `NF-05`) dipenuhi lewat desain web responsif di Chrome, Firefox, dan Safari.

---

## 7. Alasan Keputusan Desain

Tabel ini merangkum 6 keputusan desain utama di SIM-Perpus beserta alasan pemilihannya:

| No | Keputusan Desain | Alasan Pemilihan |
| --- | --- | --- |
| 1 | **Layered Architecture + Modular Monolith** | Cukup satu proyek utama yang dibagi rapi ke 3 lapisan (tampilan, logika server, database) dan beberapa modul fitur, sehingga pas dikerjakan tim 5 orang tanpa repot mengurus banyak server. |
| 2 | **Database Relasional (SQL)** | Data perpustakaan saling terhubung erat (anggota, buku, transaksi, denda) dan punya aturan ketat seperti NIM unik dan stok tidak boleh minus. Database relasional sudah mendukung relasi antartabel dan transaksi yang aman secara bawaan. |
| 3 | **Auto-Expire Reservasi 1 × 24 Jam** | Membatalkan reservasi yang hangus secara otomatis agar stok tidak "nyangkut" dan petugas tidak perlu mengecek satu per satu secara manual. |
| 4 | **Aplikasi Web Responsif** | Mahasiswa bisa langsung mengakses katalog dari HP tanpa instal aplikasi, sementara petugas dan pengelola bekerja di laptop meja layanan — satu aplikasi langsung melayani keduanya. |
| 5 | **Katalog Publik, Transaksi Wajib Login** | Mahasiswa bisa cepat mengecek stok dan letak rak sebelum datang ke perpustakaan, sementara aksi yang mengubah data (reservasi, *bookmark*, *chat*, sirkulasi) tetap aman di balik login. |
| 6 | **Berdiri Sendiri dari SLiMS + MySQL/MariaDB** | Semester ini SIM-Perpus tidak terintegrasi *real-time* dengan SLiMS; data awal anggota dan koleksi dimasukkan/diimpor petugas dari data SLiMS sebelum *go-live*. Basis data dipilih satu, yaitu MySQL/MariaDB, agar skema dan *deployment* tidak bercabang. |
