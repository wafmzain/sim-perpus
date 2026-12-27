# Perancangan Basis Data (ERD & Kamus Data) — SIM-Perpus

Dokumen ini merancang struktur basis data **SIM-Perpus** melalui *Entity Relationship Diagram* (ERD) dan Kamus Data (*Data Dictionary*). Seluruh tabel dan kolomnya disusun mengikuti aturan bisnis di [`docs/01-srs.md`](01-srs.md) agar langsung siap diterjemahkan ke skema SQL saat tahap implementasi.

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
        varchar(255) cover_url "nullable, path/URL cover"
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
        datetime tanggal_batal "nullable, untuk kedaluwarsa/dibatalkan"
        enum status_transaksi "reservasi, dipinjam, selesai, kedaluwarsa, dibatalkan"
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
| `password_hash` | `VARCHAR(255)` | — | Kata sandi dalam bentuk *hash* (mis. bcrypt) |
| `prodi` | `VARCHAR(50)` | — | Program studi mahasiswa |
| `no_hp` | `VARCHAR(15)` | — | Nomor HP / WhatsApp aktif |
| `status_anggota` | `ENUM('aktif','non_aktif')` | — | Status keaktifan akun |
| `created_at` | `DATETIME` | — | Waktu pendaftaran akun |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data akun |

### 2.2 Tabel `staff_users`

Menyimpan akun staf internal perpustakaan. Pemisahan hak akses antara **Petugas** dan **Pengelola** diatur melalui kolom `role`. Akun staf dibuat dan dinonaktifkan oleh pengelola, bukan melalui registrasi mandiri.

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

Menyimpan seluruh data katalog koleksi perpustakaan beserta lokasi rak, *cover*, dan jumlah stok yang tersedia secara *real-time*. Hanya `jenis_koleksi = 'buku_fisik'` yang dapat direservasi/dipinjam pulang; `jurnal_cetak` dan `referensi_skripsi` hanya dibaca di tempat dan diberi label **Referensi** di katalog.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_buku` | `INT` | PK, AI | ID unik koleksi |
| `no_eksemplar` | `VARCHAR(25)` | UNIQUE | Nomor eksemplar / kode inventaris unik per judul koleksi |
| `nomor_panggil` | `VARCHAR(30)` | — | Nomor panggil (*call number*) |
| `judul` | `VARCHAR(150)` | — | Judul lengkap koleksi |
| `kategori` | `VARCHAR(50)` | — | Kategori / subjek koleksi (mis. Informatika, Manajemen) |
| `jenis_koleksi` | `ENUM('buku_fisik','jurnal_cetak','referensi_skripsi')` | — | Jenis koleksi; hanya `buku_fisik` yang boleh direservasi/dipinjam pulang, dua jenis lain hanya baca di tempat (label **Referensi**) |
| `penulis` | `VARCHAR(100)` | — | Nama penulis / pengarang |
| `penerbit` | `VARCHAR(100)` | — | Nama penerbit |
| `tahun_terbit` | `YEAR` | — | Tahun terbit (4 digit) |
| `lokasi_rak` | `VARCHAR(30)` | — | Kode lokasi rak fisik |
| `stok` | `INT` | — | Jumlah eksemplar yang **tersedia** untuk direservasi/dipinjam saat ini (`>= 0`); berkurang saat reservasi/pinjam langsung dan bertambah saat pengembalian atau reservasi kedaluwarsa/dibatalkan |
| `cover_url` | `VARCHAR(255)` | — | *Path*/URL *cover* buku (*nullable*); petugas dapat mengunggah/menggantinya, dan katalog/detail/*bookmark* menampilkan *placeholder* bila kosong |
| `created_at` | `DATETIME` | — | Waktu penambahan data koleksi |
| `updated_at` | `DATETIME` | — | Waktu pembaruan terakhir data koleksi |

> **Catatan:** Pada rancangan ini, `no_eksemplar` digunakan sebagai kode inventaris unik per entri judul koleksi untuk pencarian cepat saat sirkulasi, sedangkan jumlah kopi yang tersedia dilacak lewat kolom `stok`. Jadi `stok` adalah jumlah eksemplar tersedia, bukan jumlah total kepemilikan, dan `no_eksemplar` bukan nomor per kopi fisik.

### 2.4 Tabel `transaksi_peminjaman`

Mencatat seluruh siklus peminjaman — mulai dari pengajuan reservasi daring, konfirmasi pinjam oleh petugas, sampai pengembalian selesai, kedaluwarsa otomatis setelah 1 × 24 jam, atau dibatalkan sebelum kedaluwarsa.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_transaksi` | `INT` | PK, AI | ID unik transaksi |
| `kode_reservasi` | `VARCHAR(20)` | UNIQUE | Kode reservasi digital (*nullable* jika pinjam langsung di meja layanan) |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM peminjam |
| `id_buku` | `INT` | FK → `koleksi_buku(id_buku)` | ID koleksi yang direservasi atau dipinjam |
| `username_petugas` | `VARCHAR(50)` | FK → `staff_users(username)` | Petugas yang memverifikasi (*nullable* saat status masih reservasi) |
| `tanggal_reservasi` | `DATETIME` | — | Waktu pengajuan reservasi daring (*nullable* jika pinjam langsung di meja layanan, karena tidak ada pengajuan reservasi) |
| `batas_ambil_reservasi` | `DATETIME` | — | Batas pengambilan (`tanggal_reservasi + 24 jam`); *nullable* jika pinjam langsung di meja layanan, sejalan dengan `kode_reservasi` dan `tanggal_reservasi` yang juga `null` |
| `tanggal_pinjam` | `DATE` | — | Tanggal resmi buku dikonfirmasi dan diambil |
| `tanggal_jatuh_tempo` | `DATE` | — | Batas wajib kembali (**7 hari kalender** dari `tanggal_pinjam`) |
| `tanggal_kembali` | `DATE` | — | Tanggal aktual buku dikembalikan |
| `tanggal_batal` | `DATETIME` | — | Waktu reservasi berakhir sebelum dipinjam (*nullable*); terisi untuk status `kedaluwarsa` maupun `dibatalkan`, dipakai laporan bulanan |
| `status_transaksi` | `ENUM('reservasi','dipinjam','selesai','kedaluwarsa','dibatalkan')` | — | Status siklus transaksi: `reservasi` aktif, `dipinjam`, `selesai` dikembalikan, `kedaluwarsa` melewati batas ambil 1 × 24 jam, `dibatalkan` dibatalkan sebelum kedaluwarsa |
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

Mencatat denda keterlambatan pengembalian buku. Relasinya `1-to-1` terhadap `transaksi_peminjaman` sehingga satu transaksi terlambat hanya memiliki satu catatan denda. Selama buku belum kembali, estimasi denda berjalan dihitung dari `tanggal_jatuh_tempo` tanpa membuat baris `denda`; baris denda dibuat dengan nilai final saat pengembalian. Denda dibayar langsung ke petugas yang menandai `status_denda = 'lunas'`; selama `belum_lunas`, mahasiswa terkait tidak dapat membuat reservasi atau peminjaman baru.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_denda` | `INT` | PK, AI | ID unik catatan denda |
| `id_transaksi` | `INT` | FK, UNIQUE → `transaksi_peminjaman(id_transaksi)` | Relasi 1-to-1 ke transaksi terkait |
| `jumlah_hari_telat` | `INT` | — | Selisih hari melewati `tanggal_jatuh_tempo` |
| `nominal_denda` | `INT` | — | Total denda otomatis (`jumlah_hari_telat × Rp1.000`) |
| `status_denda` | `ENUM('belum_lunas','lunas')` | — | Status pelunasan denda |
| `tanggal_bayar` | `DATE` | — | Tanggal petugas memverifikasi pembayaran di meja layanan (*nullable* selama belum lunas); menjadi acuan metrik **denda lunas** laporan bulanan, sedangkan `created_at` menjadi acuan **denda terbit** |
| `created_at` | `DATETIME` | — | Waktu pencatatan denda |

### 2.7 Tabel `pesan_chat`

Menyimpan riwayat percakapan bantuan teks (tanpa lampiran) antara mahasiswa dan petugas secara kronologis berdasarkan `waktu_kirim`. Pesan kosong ditolak aplikasi; pesan di luar jam layanan perpustakaan dibalas saat layanan dibuka kembali.

| Kolom | Tipe Data | Kunci | Deskripsi |
| --- | --- | --- | --- |
| `id_pesan` | `INT` | PK, AI | ID unik pesan |
| `nim` | `VARCHAR(15)` | FK → `anggota(nim)` | NIM mahasiswa dalam percakapan |
| `username_petugas` | `VARCHAR(50)` | FK → `staff_users(username)` | Petugas yang merespons (*nullable* sebelum dibalas) |
| `pengirim` | `ENUM('mahasiswa','petugas')` | — | Penanda pihak pengirim pesan |
| `isi_pesan` | `TEXT` | — | Isi pesan teks |
| `waktu_kirim` | `DATETIME` | — | Tanggal dan jam pesan dikirim |
| `status_baca` | `ENUM('terkirim','dibaca')` | — | Status keterbacaan pesan |

---

## 3. Aturan Integritas & Definisi Data

- Basis data yang dipakai adalah **MySQL/MariaDB**.
- Satu mahasiswa maksimal memiliki **3 reservasi aktif** (`status_transaksi = 'reservasi'`) dan maksimal **1 reservasi aktif untuk `id_buku` yang sama**; karena aturan ini bergantung pada status, penegakannya dilakukan di lapisan aplikasi dalam transaksi yang sama dengan penahanan stok.
- Reservasi aktif tidak dihitung ke kuota 3 pinjaman aktif; kuota dihitung dari transaksi berstatus `dipinjam` dan dicek ulang saat konfirmasi.
- Transaksi reservasi/peminjaman hanya boleh dibuat untuk koleksi `jenis_koleksi = 'buku_fisik'`.
- Penghapusan baris `koleksi_buku` ditolak selama masih ada transaksi terkait berstatus `reservasi` atau `dipinjam`.
- Definisi metrik laporan bulanan mengikuti `FR-11` pada SRS: peminjaman menurut `tanggal_pinjam`, pengembalian menurut `tanggal_kembali`, reservasi dibuat menurut `tanggal_reservasi`, reservasi kedaluwarsa/dibatalkan menurut `tanggal_batal` dan statusnya, denda terbit menurut `denda.created_at`, serta denda lunas menurut `denda.tanggal_bayar`.
- Data awal `anggota` dan `koleksi_buku` dimasukkan/diimpor petugas dari data SLiMS sebelum *go-live*; tidak ada sinkronisasi *real-time* dengan SLiMS pada semester ini.

> Skema SQL (DDL) dari rancangan ini akan disimpan di folder [`database/`](../database/) pada tahap implementasi.
