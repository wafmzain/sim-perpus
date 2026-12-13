# Perancangan Basis Data (ERD & Kamus Data) — SIM-Perpus

Dokumen ini merancang struktur basis data **SIM-Perpus** melalui *Entity Relationship Diagram* (ERD) dan Kamus Data (*Data Dictionary*). Seluruh tabel dan kolomnya disusun mengikuti aturan bisnis di [`docs/01-srs.md`](01-srs.md) agar langsung siap diterjemahkan ke skema SQL saat tahap implementasi.

### Ringkasan Perbaikan dari Kamus Data Versi UTS

Saat meninjau ulang Kamus Data di laporan UTS, kami melakukan empat penyesuaian penting:

- **Menambahkan tabel `staff_users`:** Sebelumnya kolom `username_petugas` sudah dipakai sebagai *Foreign Key*, tetapi tabel induknya belum didefinisikan. Tabel ini menampung akun Petugas dan Pengelola Perpustakaan.
- **Menyeragamkan penamaan:** Semua nama tabel dan kolom memakai `snake_case` agar konsisten di seluruh basis data.
- **Memperbaiki tipe data waktu:** Kolom `tanggal_reservasi`, `batas_ambil_reservasi`, `tanggal_simpan`, dan `waktu_kirim` memakai `DATETIME` (bukan `DATE`) agar batas *hold* **1 × 24 jam** dan urutan waktu *chat* bisa dicatat dengan akurat.
- **Menyelaraskan aturan bisnis:** Masa pinjam diseragamkan menjadi **7 hari kalender**, denda **Rp1.000/hari**, serta jenis koleksi mencakup `buku_fisik`, `jurnal_cetak`, dan `referensi_skripsi` (plus kolom `kategori` untuk pencarian).

---

## 1. Entity Relationship Diagram (ERD)

Basis data SIM-Perpus terdiri dari **7 tabel utama**. Pusatnya ada pada `transaksi_peminjaman` yang menghubungkan `anggota`, `koleksi_buku`, dan `staff_users`. Setiap transaksi peminjaman bisa menghasilkan paling banyak satu catatan pada tabel `denda` (relasi `1-to-0..1`), sementara `bookmark` dan `pesan_chat` terhubung langsung ke anggota serta koleksi atau petugas terkait.

```mermaid
erDiagram
    ANGGOTA {
        varchar(15) nim PK
        varchar(100) nama_lengkap
        varchar(255) password_hash
        varchar(50) prodi
        varchar(15) no_hp
        enum status_anggota "aktif, non_aktif"
        datetime created_at
        datetime updated_at
    }

    STAFF_USERS {
        varchar(50) username PK
        varchar(100) nama_lengkap
        varchar(255) password_hash
        enum role "petugas, pengelola"
        enum status_aktif "aktif, non_aktif"
        datetime created_at
        datetime updated_at
    }

    KOLEKSI_BUKU {
        int id_buku PK
        varchar(25) no_eksemplar UK
        varchar(30) nomor_panggil
        varchar(150) judul
        varchar(50) kategori
        enum jenis_koleksi "buku_fisik, jurnal_cetak, referensi_skripsi"
        varchar(100) penulis
        varchar(100) penerbit
        year tahun_terbit
        varchar(30) lokasi_rak
        int stok
        datetime created_at
        datetime updated_at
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
        enum status_transaksi "reservasi, dipinjam, selesai, dibatalkan"
        datetime created_at
        datetime updated_at
    }

    BOOKMARK {
        int id_bookmark PK
        varchar(15) nim FK
        int id_buku FK
        datetime tanggal_simpan
    }

    DENDA {
        int id_denda PK
        int id_transaksi FK, UK
        int jumlah_hari_telat
        int nominal_denda
        enum status_denda "belum_lunas, lunas"
        date tanggal_bayar
        datetime created_at
    }

    PESAN_CHAT {
        int id_pesan PK
        varchar(15) nim FK
        varchar(50) username_petugas FK
        enum pengirim "mahasiswa, petugas"
        text isi_pesan
        datetime waktu_kirim
        enum status_baca "terkirim, dibaca"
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

## 2. Kamus Data (*Data Dictionary*)

Bagian ini merinci setiap kolom, tipe data, kunci (*Primary Key*, *Foreign Key*, *Unique*), dan fungsi masing-masing tabel.

### 2.1 Tabel `anggota`

Menyimpan data akun mahasiswa yang terdaftar sebagai anggota perpustakaan. `nim` dipakai langsung sebagai *Primary Key* sekaligus ID login mahasiswa.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `nim` | `VARCHAR(15)` | PK | Nomor Induk Mahasiswa (ID Anggota & Username Login) |
| `nama_lengkap` | `VARCHAR(100)` | — | Nama lengkap mahasiswa |
| `password_hash` | `VARCHAR(255)` | — | Kata sandi terenkripsi (*bcrypt* / *argon2*) |
| `prodi` | `VARCHAR(50)` | — | Program studi mahasiswa |
| `no_hp` | `VARCHAR(15)` | — | Nomor HP / WhatsApp aktif |
| `status_anggota` | `ENUM('aktif','non_aktif')` | — | Status keaktifan akun |
| `created_at` | `DATETIME` | — | Waktu pendaftaran akun |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data akun |

### 2.2 Tabel `staff_users`

Menyimpan akun staf internal perpustakaan. Pemisahan hak akses antara **Petugas** dan **Pengelola** diatur melalui kolom `role`.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `username` | `VARCHAR(50)` | PK | Username login Petugas atau Pengelola |
| `nama_lengkap` | `VARCHAR(100)` | — | Nama lengkap staf |
| `password_hash` | `VARCHAR(255)` | — | Kata sandi terenkripsi |
| `role` | `ENUM('petugas','pengelola')` | — | Peran RBAC staf |
| `status_aktif` | `ENUM('aktif','non_aktif')` | — | Status keaktifan akun |
| `created_at` | `DATETIME` | — | Waktu pembuatan akun |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data staf |

### 2.3 Tabel `koleksi_buku`

Menyimpan seluruh data katalog koleksi perpustakaan beserta lokasi rak dan jumlah stok yang tersedia secara *real-time*.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_buku` | `INT` | PK, AI | ID unik koleksi |
| `no_eksemplar` | `VARCHAR(25)` | UNIQUE | Nomor eksemplar / kode inventaris unik per judul koleksi |
| `nomor_panggil` | `VARCHAR(30)` | — | Nomor panggil (*call number*) |
| `judul` | `VARCHAR(150)` | — | Judul lengkap koleksi |
| `kategori` | `VARCHAR(50)` | — | Kategori / subjek koleksi (mis. Informatika, Manajemen) |
| `jenis_koleksi` | `ENUM('buku_fisik','jurnal_cetak','referensi_skripsi')` | — | Jenis koleksi perpustakaan |
| `penulis` | `VARCHAR(100)` | — | Nama penulis / pengarang |
| `penerbit` | `VARCHAR(100)` | — | Nama penerbit |
| `tahun_terbit` | `YEAR` | — | Tahun terbit (4 digit) |
| `lokasi_rak` | `VARCHAR(30)` | — | Kode lokasi rak fisik |
| `stok` | `INT` | — | Jumlah eksemplar tersedia (`>= 0`) |
| `created_at` | `DATETIME` | — | Waktu penambahan data koleksi |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data koleksi |

> **Catatan:** Pada rancangan ini, `no_eksemplar` digunakan sebagai kode inventaris unik per entri judul koleksi (sementara jumlah eksemplar fisiknya dilacak lewat kolom `stok`), sehingga petugas bisa memakainya untuk pencarian cepat saat sirkulasi.

### 2.4 Tabel `transaksi_peminjaman`

Mencatat seluruh siklus peminjaman — mulai dari pengajuan reservasi daring, konfirmasi pinjam oleh petugas, sampai pengembalian selesai atau batal otomatis setelah 1 × 24 jam.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_transaksi` | `INT` | PK, AI | ID unik transaksi |
| `kode_reservasi` | `VARCHAR(20)` | UNIQUE | Kode reservasi digital (*nullable* jika pinjam langsung di meja layanan) |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM peminjam |
| `id_buku` | `INT` | FK → `koleksi_buku(id_buku)` | ID koleksi yang direservasi atau dipinjam |
| `username_petugas` | `VARCHAR(50)` | FK → `staff_users(username)` | Petugas yang memverifikasi (*nullable* saat status masih reservasi) |
| `tanggal_reservasi` | `DATETIME` | — | Waktu pengajuan reservasi daring |
| `batas_ambil_reservasi` | `DATETIME` | — | Batas pengambilan (`tanggal_reservasi + 24 jam`) |
| `tanggal_pinjam` | `DATE` | — | Tanggal resmi buku dikonfirmasi dan diambil |
| `tanggal_jatuh_tempo` | `DATE` | — | Batas wajib kembali (**7 hari kalender** dari `tanggal_pinjam`) |
| `tanggal_kembali` | `DATE` | — | Tanggal aktual buku dikembalikan |
| `status_transaksi` | `ENUM('reservasi','dipinjam','selesai','dibatalkan')` | — | Status siklus transaksi |
| `created_at` | `DATETIME` | — | Waktu pencatatan transaksi |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir status transaksi |

### 2.5 Tabel `bookmark`

Menyimpan daftar buku pilihan yang ditandai mahasiswa. Pasangan `(nim, id_buku)` dibuat unik agar satu buku tidak tersimpan ganda di daftar *bookmark* mahasiswa yang sama.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_bookmark` | `INT` | PK, AI | ID unik *bookmark* |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM pemilik *bookmark* |
| `id_buku` | `INT` | FK → `koleksi_buku(id_buku)` | ID koleksi yang disimpan *(Unique bersama `nim`)* |
| `tanggal_simpan` | `DATETIME` | — | Waktu buku ditambahkan ke *bookmark* |

### 2.6 Tabel `denda`

Mencatat denda keterlambatan pengembalian buku. Relasinya `1-to-1` terhadap `transaksi_peminjaman` sehingga satu transaksi terlambat hanya memiliki satu catatan denda.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_denda` | `INT` | PK, AI | ID unik catatan denda |
| `id_transaksi` | `INT` | FK, UNIQUE → `transaksi_peminjaman(id_transaksi)` | Relasi 1-to-1 ke transaksi terkait |
| `jumlah_hari_telat` | `INT` | — | Selisih hari melewati `tanggal_jatuh_tempo` |
| `nominal_denda` | `INT` | — | Total denda otomatis (`jumlah_hari_telat × Rp1.000`) |
| `status_denda` | `ENUM('belum_lunas','lunas')` | — | Status pelunasan denda |
| `tanggal_bayar` | `DATE` | — | Tanggal verifikasi pembayaran di meja layanan |
| `created_at` | `DATETIME` | — | Waktu pencatatan denda |

### 2.7 Tabel `pesan_chat`

Menyimpan riwayat percakapan bantuan antara mahasiswa dan petugas secara kronologis berdasarkan `waktu_kirim`.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_pesan` | `INT` | PK, AI | ID unik pesan |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM mahasiswa dalam percakapan |
| `username_petugas` | `VARCHAR(50)` | FK → `staff_users(username)` | Petugas yang merespons (*nullable* sebelum dibalas) |
| `pengirim` | `ENUM('mahasiswa','petugas')` | — | Penanda pihak pengirim pesan |
| `isi_pesan` | `TEXT` | — | Isi pesan teks |
| `waktu_kirim` | `DATETIME` | — | Tanggal dan jam pesan dikirim |
| `status_baca` | `ENUM('terkirim','dibaca')` | — | Status keterbacaan pesan |

> Skema SQL (DDL) dari rancangan ini akan disimpan di folder [`database/`](../database/) pada tahap implementasi.
