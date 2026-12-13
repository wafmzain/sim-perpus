# 🗄️ Perancangan Basis Data (ERD & Kamus Data Final)

Dokumen ini memuat **ERD Final & Kamus Data** SIM-Perpus yang telah disinkronkan sepenuhnya dengan aturan bisnis pada [`docs/01-srs.md`](01-srs.md) dan skema DDL [`database/schema.sql`](../database/schema.sql):
* **Penambahan tabel `staff_users`:** Menampung akun Petugas & Pengelola Perpustakaan yang sebelumnya belum terdefinisi namun dirujuk sebagai Foreign Key `username_petugas`.
* **Standarisasi penamaan:** Seluruh nama tabel dan kolom menggunakan `snake_case` konsisten.
* **Perbaikan tipe data:** `tanggal_reservasi`, `batas_ambil_reservasi`, dan `waktu_kirim` menggunakan `DATETIME` (bukan `DATE`) agar mendukung batas *hold* **1 × 24 jam** dan urutan kronologis *chat*.
* **Sinkronisasi aturan bisnis:** Masa pinjam **7 hari kalender**, denda **Rp1.000/hari**, jenis koleksi `buku_fisik`, `jurnal_cetak`, `referensi_skripsi`.

---

## 1. Entity Relationship Diagram (ERD)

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

## 2. Kamus Data Final (Data Dictionary)

### 2.1 Tabel `anggota`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `nim` | `VARCHAR(15)` | PK | Nomor Induk Mahasiswa (ID Anggota & Username Login) |
| `nama_lengkap` | `VARCHAR(100)` | — | Nama lengkap mahasiswa |
| `password_hash` | `VARCHAR(255)` | — | Kata sandi terenkripsi (*bcrypt/argon2*) |
| `prodi` | `VARCHAR(50)` | — | Program studi mahasiswa |
| `no_hp` | `VARCHAR(15)` | — | Nomor HP / WhatsApp aktif |
| `status_anggota` | `ENUM('aktif','non_aktif')` | — | Status keaktifan akun |
| `created_at` | `DATETIME` | — | Waktu pendaftaran akun |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data akun |

### 2.2 Tabel `staff_users`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `username` | `VARCHAR(50)` | PK | Username login Petugas / Pengelola |
| `nama_lengkap` | `VARCHAR(100)` | — | Nama lengkap staf |
| `password_hash` | `VARCHAR(255)` | — | Kata sandi terenkripsi |
| `role` | `ENUM('petugas','pengelola')` | — | Peran RBAC staf |
| `status_aktif` | `ENUM('aktif','non_aktif')` | — | Status keaktifan akun |
| `created_at` | `DATETIME` | — | Waktu pembuatan akun |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data staf |

### 2.3 Tabel `koleksi_buku`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `id_buku` | `INT` | PK, AI | ID unik koleksi |
| `no_eksemplar` | `VARCHAR(25)` | UNIQUE | Nomor eksemplar / kode inventaris unik katalog per judul |
| `nomor_panggil` | `VARCHAR(30)` | — | Nomor panggil (*call number*) |
| `judul` | `VARCHAR(150)` | — | Judul lengkap koleksi |
| `kategori` | `VARCHAR(50)` | — | Kategori / subjek koleksi (mis. Informatika, Manajemen, dsb.) |
| `jenis_koleksi` | `ENUM('buku_fisik','jurnal_cetak','referensi_skripsi')` | — | Jenis koleksi perpustakaan |
| `penulis` | `VARCHAR(100)` | — | Nama penulis / pengarang |
| `penerbit` | `VARCHAR(100)` | — | Nama penerbit |
| `tahun_terbit` | `YEAR` | — | Tahun terbit (4 digit) |
| `lokasi_rak` | `VARCHAR(30)` | — | Kode lokasi rak fisik |
| `stok` | `INT` | — | Jumlah eksemplar tersedia (`>= 0`) |
| `created_at` | `DATETIME` | — | Waktu penambahan data koleksi |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data koleksi |

> **Catatan Konvensi:** `no_eksemplar` pada rancangan ini dipakai sebagai kode inventaris unik per entri judul koleksi (yang stok fisiknya dilacak oleh kolom `stok`), sehingga dapat digunakan petugas sebagai kode pencarian cepat pada proses sirkulasi.

### 2.4 Tabel `transaksi_peminjaman`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `id_transaksi` | `INT` | PK, AI | ID unik transaksi |
| `kode_reservasi` | `VARCHAR(20)` | UNIQUE | Kode reservasi digital (nullable jika pinjam langsung) |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM peminjam |
| `id_buku` | `INT` | FK → `koleksi_buku(id_buku)` | ID koleksi yang dipinjam/direservasi |
| `username_petugas` | `VARCHAR(50)` | FK → `staff_users(username)` | Petugas yang memverifikasi (nullable saat masih reservasi) |
| `tanggal_reservasi` | `DATETIME` | — | Waktu pengajuan reservasi daring |
| `batas_ambil_reservasi` | `DATETIME` | — | Batas pengambilan (`tanggal_reservasi + 24 jam`) |
| `tanggal_pinjam` | `DATE` | — | Tanggal resmi buku dikonfirmasi & diambil |
| `tanggal_jatuh_tempo` | `DATE` | — | Batas wajib kembali (**7 hari kalender** dari `tanggal_pinjam`) |
| `tanggal_kembali` | `DATE` | — | Tanggal aktual buku dikembalikan |
| `status_transaksi` | `ENUM('reservasi','dipinjam','selesai','dibatalkan')` | — | Status siklus transaksi |
| `created_at` | `DATETIME` | — | Waktu pencatatan transaksi |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir status transaksi |

### 2.5 Tabel `bookmark`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `id_bookmark` | `INT` | PK, AI | ID unik bookmark |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM pemilik bookmark |
| `id_buku` | `INT` | FK → `koleksi_buku(id_buku)` | ID koleksi yang disimpan *(Unique bersama `nim`)* |
| `tanggal_simpan` | `DATETIME` | — | Waktu buku ditambahkan ke bookmark |

### 2.6 Tabel `denda`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `id_denda` | `INT` | PK, AI | ID unik catatan denda |
| `id_transaksi` | `INT` | FK, UNIQUE → `transaksi_peminjaman(id_transaksi)` | Relasi 1-to-1 ke transaksi |
| `jumlah_hari_telat` | `INT` | — | Selisih hari melewati `tanggal_jatuh_tempo` |
| `nominal_denda` | `INT` | — | Total denda (`jumlah_hari_telat × Rp1.000`) |
| `status_denda` | `ENUM('belum_lunas','lunas')` | — | Status pelunasan denda |
| `tanggal_bayar` | `DATE` | — | Tanggal verifikasi pembayaran di meja layanan |
| `created_at` | `DATETIME` | — | Waktu pencatatan denda |

### 2.7 Tabel `pesan_chat`
| Kolom | Tipe Data | Kunci | Deskripsi |
|---|---|---|---|
| `id_pesan` | `INT` | PK, AI | ID unik pesan |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM mahasiswa dalam percakapan |
| `username_petugas` | `VARCHAR(50)` | FK → `staff_users(username)` | Petugas yang merespons (nullable sebelum dibalas) |
| `pengirim` | `ENUM('mahasiswa','petugas')` | — | Penanda pengirim pesan |
| `isi_pesan` | `TEXT` | — | Konten pesan teks |
| `waktu_kirim` | `DATETIME` | — | Tanggal & jam pesan dikirim |
| `status_baca` | `ENUM('terkirim','dibaca')` | — | Status keterbacaan pesan |

> 💾 File DDL SQL siap eksekusi tersedia di [`database/schema.sql`](../database/schema.sql).
