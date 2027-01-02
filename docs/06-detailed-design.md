# Desain Rinci (Detailed Design) — SIM-Perpus


**Acuan Dokumen:** [`01-srs.md`](01-srs.md), [`02-system-analysis.md`](02-system-analysis.md), [`03-database-erd.md`](03-database-erd.md), [`04-test-plan-and-report.md`](04-test-plan-and-report.md), [`05-software-architecture.md`](05-software-architecture.md)

---

## 1. Desain Arsitektur Sistem

Mengacu pada [`docs/05-software-architecture.md`](05-software-architecture.md), SIM-Perpus menerapkan **Layered Architecture (3-Tier)** dengan pola **Client-Server** dan pendekatan **Modular Monolith**. Server dibagi menjadi 7 komponen utama agar mudah dikerjakan oleh tim 5 orang dan menjaga akurasi stok *real-time*.

```mermaid
flowchart TB
    subgraph CLIENT["1. Presentation Layer (Client — Browser HP & Laptop)"]
        UI_MHS["Portal Mahasiswa\n(Katalog, Bookmark, Reservasi, Status Pinjam, Chat)"]
        UI_PTG["Panel Petugas\n(Verifikasi, Pinjam/Kembali, Denda, Master Data, Chat)"]
        UI_PGL["Dasbor Pengelola\n(Laporan Statistik Bulanan)"]
    end

    subgraph SERVER["2. Application Layer (Server — Modular Monolith)"]
        AUTH["1. Autentikasi & RBAC\n(NIM / Username & Hash Password)"]
        M_KAT["2. Katalog & Bookmark"]
        M_RES["3. Reservasi & Sirkulasi"]
        CRON["4. Auto-Expire 1×24 Jam"]
        M_RET["5. Pengembalian & Denda"]
        M_MST["6. Manajemen Anggota & Koleksi"]
        M_CHT["7. Chat Bantuan & Laporan Bulanan"]
        DAL["Data Access Layer (Kueri Aman / ORM)"]
    end

    subgraph DATA["3. Data Layer (Database Relasional)"]
        DB[("sim_perpus (MySQL / MariaDB)\n7 Tabel Utama")]
    end

    UI_MHS & UI_PTG & UI_PGL -- "HTTPS (JSON / Request-Response)" --> AUTH
    AUTH --> M_KAT & M_RES & M_RET & M_MST & M_CHT
    M_KAT & M_RES & M_RET & M_MST & M_CHT --> DAL
    CRON --> DAL
    DAL -- "Transaksi SQL" --> DB
```

**Ringkasan Aturan Bisnis Baku (Acuan SRS):**
* **Jenis Koleksi:** `buku_fisik`, `jurnal_cetak`, `referensi_skripsi` (memiliki `nomor_panggil`, `no_eksemplar` unik per entri judul, `lokasi_rak`, dan `cover_url`). Hanya `buku_fisik` yang dapat direservasi/dipinjam pulang; `jurnal_cetak` dan `referensi_skripsi` hanya baca di tempat dan berlabel **Referensi** di katalog.
* **Kuota Peminjaman:** Maksimal **3 pinjaman aktif** (`dipinjam`) per anggota; reservasi aktif tidak dihitung dan kuota dicek ulang saat konfirmasi.
* **Batas Reservasi Aktif:** Maksimal **3 reservasi aktif** per anggota dan **1 reservasi aktif per judul** per anggota.
* **Lama Peminjaman:** **7 hari kalender** sejak `tanggal_pinjam`, tanpa perpanjangan.
* **Denda Keterlambatan:** **Rp1.000** per hari per eksemplar sejak melewati jatuh tempo; estimasi berjalan tampil selama belum kembali, nilai final ditetapkan saat pengembalian, dibayar langsung ke petugas yang menandai lunas, dan denda belum lunas memblokir reservasi/peminjaman baru.
* **Batas Ambil Reservasi:** **1 × 24 jam** (otomatis `kedaluwarsa` oleh Auto-Expire dan stok `+1` jika terlewat).
* **Definisi Stok:** `stok` adalah jumlah eksemplar yang tersedia untuk direservasi/dipinjam saat ini.

---

## 2. Class Diagram

Struktur kelas, atribut, dan relasi di bawah ini diturunkan langsung dari 7 tabel pada [`docs/03-database-erd.md`](03-database-erd.md) agar konsisten dengan Kamus Data dan hak akses RBAC.

```mermaid
classDiagram
    class Anggota {
        +string nim
        +string nama_lengkap
        +string password_hash
        +string prodi
        +string no_hp
        +string status_anggota
        +datetime created_at
        +datetime updated_at
        +login(nim, password) bool
        +ajukanReservasi(id_buku) TransaksiPeminjaman
        +cekStatusPinjaman() List~TransaksiPeminjaman~
        +kelolaBookmark(id_buku) void
        +kirimPesan(isi_pesan) PesanChat
    }

    class StaffUser {
        +string username
        +string nama_lengkap
        +string password_hash
        +string role
        +string status_aktif
        +datetime created_at
        +datetime updated_at
        +login(username, password) bool
        +verifikasiReservasi(kode_reservasi) TransaksiPeminjaman
        +catatPinjamLangsung(nim, no_eksemplar) TransaksiPeminjaman
        +lihatDaftarPeminjaman(keyword, status) List~TransaksiPeminjaman~
        +prosesPengembalian(keyword) Denda
        +lihatDaftarDenda(keyword, status) List~Denda~
        +tandaiDendaLunas(id_denda) Denda
        +kelolaAnggota(data) void
        +kelolaKoleksi(data) void
        +balasChat(nim, isi_pesan) PesanChat
        +generateLaporanBulanan(bulan, tahun) Report
        +kelolaAkunStaff(data) void
    }

    class KoleksiBuku {
        +int id_buku
        +string no_eksemplar
        +string nomor_panggil
        +string judul
        +string kategori
        +string jenis_koleksi
        +string penulis
        +string penerbit
        +int tahun_terbit
        +string lokasi_rak
        +int stok
        +string cover_url
        +datetime created_at
        +datetime updated_at
        +cekKetersediaan() bool
        +bolehDireservasi() bool
        +updateStok(delta) void
    }

    class TransaksiPeminjaman {
        +int id_transaksi
        +string kode_reservasi
        +string nim
        +int id_buku
        +string username_petugas
        +datetime tanggal_reservasi
        +datetime batas_ambil_reservasi
        +date tanggal_pinjam
        +date tanggal_jatuh_tempo
        +date tanggal_kembali
        +datetime tanggal_batal
        +string status_transaksi
        +datetime created_at
        +datetime updated_at
        +generateKodeReservasi() string
        +konfirmasiPinjam(username_petugas) void
        +batalkanOtomatis() void
        +selesaikanPengembalian(tanggal_kembali) void
    }

    class Denda {
        +int id_denda
        +int id_transaksi
        +int jumlah_hari_telat
        +int nominal_denda
        +string status_denda
        +date tanggal_bayar
        +datetime created_at
        +hitungDenda(tgl_jatuh_tempo, tgl_kembali) int
        +tandaiLunas(tgl_bayar) void
    }

    class Bookmark {
        +int id_bookmark
        +string nim
        +int id_buku
        +datetime tanggal_simpan
        +simpan() void
        +hapus() void
    }

    class PesanChat {
        +int id_pesan
        +string nim
        +string username_petugas
        +string pengirim
        +string isi_pesan
        +datetime waktu_kirim
        +string status_baca
        +tandaiDibaca() void
    }

    Anggota "1" --> "0..*" TransaksiPeminjaman : melakukan
    KoleksiBuku "1" --> "0..*" TransaksiPeminjaman : dipinjam_dalam
    StaffUser "0..1" --> "0..*" TransaksiPeminjaman : memverifikasi
    TransaksiPeminjaman "1" --> "0..1" Denda : menghasilkan
    Anggota "1" --> "0..*" Bookmark : menyimpan
    KoleksiBuku "1" --> "0..*" Bookmark : ditandai_pada
    Anggota "1" --> "0..*" PesanChat : mengirim_menerima
    StaffUser "0..1" --> "0..*" PesanChat : merespons
```

Catatan peran pada `StaffUser`: `lihatDaftarPeminjaman(keyword, status)` dipakai petugas untuk menu Daftar Peminjaman (`FR-07`, pencarian NIM/nama/kode eksemplar dan filter status, termasuk estimasi denda pinjaman terlambat), sedangkan `kelolaAkunStaff(data)` hanya boleh dijalankan pengelola untuk membuat/menonaktifkan akun petugas dan pengelola (menu Kelola Akun, bagian dari `FR-01`); pembatasan ini ditegakkan lewat RBAC (`NF-01`).

---

## 3. Sequence Diagram (Skenario Utama)

Mengacu pada `UC-04` (Reservasi Daring) dan `UC-05` (Cek Status & Riwayat) pada [`docs/02-system-analysis.md`](02-system-analysis.md).

### A. Skenario 1: Reservasi Peminjaman Buku Daring (`UC-04` / `FR-05`)

```mermaid
sequenceDiagram
    actor M as Mahasiswa
    participant UI as Portal Mahasiswa
    participant API as Backend API
    participant Svc as ReservasiService
    participant DB as Database (sim_perpus)

    M->>UI: Pilih buku & klik "Reservasi"
    UI->>API: POST /api/reservasi (id_buku)
    API->>Svc: buatReservasi(nim, id_buku)
    Svc->>DB: Cek status_anggota & denda belum_lunas
    DB-->>Svc: status_anggota = 'aktif', denda_aktif = 0
    Svc->>DB: Hitung pinjaman aktif ('dipinjam'; reservasi belum dikonfirmasi tidak dihitung)
    DB-->>Svc: jumlah_aktif = 1 (maks. 3)
    Svc->>DB: Hitung reservasi aktif & cek duplikat judul yang sama
    DB-->>Svc: reservasi_aktif = 1 (maks. 3), duplikat = tidak ada
    Svc->>DB: Cek jenis_koleksi & stok koleksi_buku (id_buku)
    DB-->>Svc: jenis_koleksi = 'buku_fisik', stok = 2

    alt Akun layak & buku fisik & kuota < 3 & reservasi aktif < 3 & tidak duplikat & stok > 0
        Svc->>DB: BEGIN TRANSACTION
        Svc->>DB: UPDATE koleksi_buku SET stok = stok - 1 WHERE id_buku = ?
        Svc->>DB: INSERT transaksi_peminjaman (status='reservasi', batas_ambil=+24 jam)
        Svc->>DB: COMMIT
        DB-->>Svc: kode_reservasi tersimpan
        Svc-->>API: Berhasil (kode_reservasi, batas_ambil_reservasi)
        API-->>UI: 201 Created + JSON Response
        UI-->>M: Tampilkan Kode Reservasi Digital & batas ambil 1×24 jam
    else Syarat tidak terpenuhi / stok = 0
        Svc-->>API: Gagal (pesan validasi)
        API-->>UI: 400 Bad Request + JSON Error
        UI-->>M: Tampilkan pesan penolakan
    end
```

### B. Skenario 2: Pemantauan Status & Riwayat Peminjaman (`UC-05` / `FR-06`)

```mermaid
sequenceDiagram
    actor M as Mahasiswa
    participant UI as Portal Mahasiswa
    participant API as Backend API
    participant DB as Database (sim_perpus)

    M->>UI: Buka menu "Status & Riwayat Peminjaman"
    UI->>API: GET /api/peminjaman/saya?status=all
    API->>DB: Query transaksi_peminjaman JOIN koleksi_buku LEFT JOIN denda WHERE nim = ?
    alt Data ditemukan
        DB-->>API: Daftar transaksi aktif & riwayat selesai
        API-->>UI: 200 OK + JSON daftar peminjaman
        UI-->>M: Tampilkan status, kode reservasi, jatuh tempo & estimasi denda
    else Belum ada transaksi
        DB-->>API: Array kosong []
        API-->>UI: 200 OK (data: [])
        UI-->>M: Tampilkan pesan "Belum ada riwayat peminjaman"
    end
```

---

## 4. API & Kontrak Antarmuka

Semua endpoint terlindungi wajib menyertakan header `Authorization: Bearer <token>` sesuai peran (RBAC — `NF-01`). Endpoint katalog (`GET /api/koleksi`) tetap terbuka tanpa login.

### Endpoint 1: Ajukan Reservasi Buku Daring (`FR-05`)
* **Method & URL:** `POST /api/reservasi`
* **Akses:** `anggota` (Mahasiswa)

**Request Body:**
```json
{
  "id_buku": 12
}
```

**Response Sukses (`201 Created`):**
```json
{
  "status": "success",
  "message": "Reservasi berhasil dibuat. Silakan ambil buku dalam 1x24 jam.",
  "data": {
    "id_transaksi": 104,
    "kode_reservasi": "RSV-20261221-0104",
    "nim": "240100123",
    "buku": {
      "id_buku": 12,
      "no_eksemplar": "EX-INF-0012",
      "judul": "Rekayasa Perangkat Lunak",
      "nomor_panggil": "005.1 PRE r",
      "lokasi_rak": "Rak A-2"
    },
    "tanggal_reservasi": "2026-12-21T10:15:00+07:00",
    "batas_ambil_reservasi": "2026-12-22T10:15:00+07:00",
    "status_transaksi": "reservasi"
  }
}
```

**Response Gagal (`400 Bad Request`):**
```json
{
  "status": "error",
  "message": "Reservasi ditolak: koleksi referensi hanya baca di tempat, stok habis, kuota 3 pinjaman aktif tercapai, reservasi aktif sudah 3, judul yang sama sudah direservasi, akun non-aktif, atau masih ada denda belum lunas."
}
```

### Endpoint 2: Cek Status & Riwayat Peminjaman (`FR-06`)
* **Method & URL:** `GET /api/peminjaman/{id_transaksi}`
* **Akses:** `anggota` (pemilik transaksi) / `petugas`
* **Catatan:** Transaksi diidentifikasi dengan `id_transaksi`, bukan `kode_reservasi`, karena transaksi pinjam langsung di meja layanan tidak memiliki kode reservasi (`kode_reservasi` bernilai `null`, begitu pula `tanggal_reservasi` dan `batas_ambil_reservasi`). Kode reservasi tetap dapat dipakai petugas/mahasiswa sebagai kata kunci pencarian untuk menemukan `id_transaksi` terkait.

**Response Sukses (`200 OK`):**
```json
{
  "status": "success",
  "data": {
    "id_transaksi": 104,
    "kode_reservasi": "RSV-20261221-0104",
    "nim": "240100123",
    "buku": {
      "id_buku": 12,
      "no_eksemplar": "EX-INF-0012",
      "judul": "Rekayasa Perangkat Lunak",
      "lokasi_rak": "Rak A-2"
    },
    "tanggal_reservasi": "2026-12-21T10:15:00+07:00",
    "batas_ambil_reservasi": "2026-12-22T10:15:00+07:00",
    "tanggal_pinjam": "2026-12-21",
    "tanggal_jatuh_tempo": "2026-12-28",
    "tanggal_kembali": null,
    "status_transaksi": "dipinjam",
    "denda": {
      "jumlah_hari_telat": 0,
      "nominal_denda": 0,
      "status_denda": null
    }
  }
}
```

### Endpoint 3: Daftar Peminjaman Petugas (`FR-07`)
* **Method & URL:** `GET /api/petugas/peminjaman?search={keyword}&status={status}`
* **Akses:** `petugas`
* **Parameter:** `search` opsional (NIM, nama mahasiswa, atau kode eksemplar); `status` opsional (`dipinjam` untuk pinjaman aktif, `terlambat` untuk pinjaman aktif yang melewati `tanggal_jatuh_tempo`; tanpa filter berarti seluruh pinjaman aktif termasuk yang terlambat).

**Response Sukses (`200 OK`):**
```json
{
  "status": "success",
  "data": [
    {
      "id_transaksi": 105,
      "kode_reservasi": null,
      "nim": "240100123",
      "nama_mahasiswa": "John Doe",
      "buku": {
        "id_buku": 12,
        "no_eksemplar": "EX-INF-0012",
        "judul": "Rekayasa Perangkat Lunak"
      },
      "tanggal_pinjam": "2026-12-21",
      "tanggal_jatuh_tempo": "2026-12-28",
      "status_transaksi": "dipinjam",
      "estimasi_denda": 0
    }
  ]
}
```

Estimasi denda pinjaman terlambat dihitung berjalan (`hari_telat × Rp1.000` per eksemplar) tanpa membuat baris `denda`; nilai finalnya ditetapkan saat pengembalian (`FR-08`).

---

## 5. Desain UI (Wireframe)

Purwarupa antarmuka SIM-Perpus dirancang sebagai web responsif untuk HP (mahasiswa) dan laptop (petugas/pengelola), mengikuti kebutuhan `FR-01`–`FR-12` pada SRS. Halaman utamanya adalah:

- **Publik:** katalog dan detail koleksi dengan *cover*/*placeholder*, stok *real-time*, lokasi rak, serta label **Referensi — baca di tempat** dan tombol reservasi nonaktif untuk jurnal cetak dan referensi skripsi.
- **Mahasiswa:** dasbor ringkasan (reservasi aktif, pinjaman aktif, jatuh tempo, estimasi denda), katalog, *bookmark*, reservasi, Status & Riwayat Peminjaman (termasuk Reservasi Saya), *chat* bantuan, dan Profil Saya yang hanya-lihat.
- **Petugas:** dasbor ringkasan (reservasi masuk, pinjaman aktif, denda belum lunas), reservasi masuk, peminjaman langsung, daftar peminjaman, pengembalian, denda, data anggota, data koleksi termasuk unggah *cover*, dan *chat* mahasiswa.
- **Pengelola:** dasbor ringkasan metrik bulan berjalan, laporan statistik bulanan, dan pengelolaan akun petugas/pengelola.

Tidak ada halaman pendaftaran anggota mandiri dan tidak ada notifikasi *push*/email, sesuai batasan ruang lingkup SRS. Status reservasi dan jatuh tempo dicek melalui dasbor serta Status & Riwayat Peminjaman.

---

## 6. Pseudocode Algoritma Proses Inti

### A. Reservasi Buku Daring & Penahanan Stok (`FR-05` / `UC-04`)
```text
FUNCTION buatReservasi(nim, id_buku):
    // 1. Cek kelayakan akun & tunggakan denda
    anggota ← cariAnggotaByNim(nim)
    IF anggota IS NULL OR anggota.status_anggota != "aktif" THEN
        RETURN ERROR "Akun anggota tidak aktif."
    END IF

    IF adaDendaBelumLunas(nim) == TRUE THEN
        RETURN ERROR "Masih terdapat denda berstatus belum_lunas."
    END IF

    // 2. Cek kuota maksimal 3 pinjaman aktif (hanya status "dipinjam";
    //    reservasi yang belum dikonfirmasi petugas tidak dihitung)
    jumlah_aktif ← countTransaksi(nim, status = "dipinjam")
    IF jumlah_aktif >= 3 THEN
        RETURN ERROR "Kuota maksimal 3 pinjaman aktif telah tercapai."
    END IF

    // 3. Cek batas reservasi aktif: maks. 3 per anggota, 1 per judul
    reservasi_aktif ← countTransaksi(nim, status = "reservasi")
    IF reservasi_aktif >= 3 THEN
        RETURN ERROR "Batas maksimal 3 reservasi aktif telah tercapai."
    END IF
    IF adaTransaksi(nim, id_buku, status = "reservasi") == TRUE THEN
        RETURN ERROR "Judul ini sudah memiliki reservasi aktif."
    END IF

    // 4. Jalankan transaksi atomik agar stok tidak minus / bentrok
    BEGIN TRANSACTION
        buku ← cariKoleksiForUpdate(id_buku)
        IF buku IS NULL OR buku.jenis_koleksi != "buku_fisik" THEN
            ROLLBACK
            RETURN ERROR "Koleksi referensi hanya dapat dibaca di tempat."
        END IF
        IF buku.stok <= 0 THEN
            ROLLBACK
            RETURN ERROR "Stok buku sedang habis."
        END IF

        UPDATE koleksi_buku SET stok = buku.stok - 1 WHERE id_buku = id_buku
        kode ← generateKodeReservasi()
        waktu_skrg ← NOW()
        batas_ambil ← waktu_skrg + 24 JAM

        transaksi ← INSERT INTO transaksi_peminjaman (
            kode_reservasi = kode,
            nim = nim,
            id_buku = id_buku,
            tanggal_reservasi = waktu_skrg,
            batas_ambil_reservasi = batas_ambil,
            status_transaksi = "reservasi"
        )
    COMMIT
    RETURN SUCCESS transaksi
END FUNCTION
```

### B. Pengembalian Buku & Perhitungan Denda Otomatis (`FR-08` / `UC-08`)
```text
FUNCTION prosesPengembalian(id_transaksi, tanggal_kembali):
    TARIF_DENDA ← 1000 // Rp1.000 per hari per eksemplar
    BEGIN TRANSACTION
        trx ← cariTransaksiById(id_transaksi)
        IF trx IS NULL OR trx.status_transaksi != "dipinjam" THEN
            ROLLBACK
            RETURN ERROR "Transaksi peminjaman aktif tidak ditemukan."
        END IF

        hari_telat ← MAX(0, selisihHari(trx.tanggal_jatuh_tempo, tanggal_kembali))
        nominal ← hari_telat * TARIF_DENDA

        IF hari_telat > 0 THEN
            INSERT INTO denda (
                id_transaksi = trx.id_transaksi,
                jumlah_hari_telat = hari_telat,
                nominal_denda = nominal,
                status_denda = "belum_lunas"
            )
        END IF

        UPDATE transaksi_peminjaman
        SET tanggal_kembali = tanggal_kembali, status_transaksi = "selesai"
        WHERE id_transaksi = trx.id_transaksi

        UPDATE koleksi_buku SET stok = stok + 1 WHERE id_buku = trx.id_buku
    COMMIT
    RETURN SUCCESS { hari_telat: hari_telat, nominal_denda: nominal }
END FUNCTION
```

### C. Auto-Expire Reservasi 1 × 24 Jam (Komponen 4 di Arsitektur)
```text
FUNCTION jalankanAutoExpireReservasi():
    daftar_hangus ← SELECT * FROM transaksi_peminjaman
                    WHERE status_transaksi = "reservasi"
                    AND batas_ambil_reservasi < NOW()

    FOR EACH trx IN daftar_hangus:
        BEGIN TRANSACTION
            UPDATE transaksi_peminjaman
            SET status_transaksi = "kedaluwarsa",
                tanggal_batal = NOW()
            WHERE id_transaksi = trx.id_transaksi

            UPDATE koleksi_buku
            SET stok = stok + 1
            WHERE id_buku = trx.id_buku
        COMMIT
    END FOR
END FUNCTION
```

### D. Rekap Laporan Bulanan (`FR-11`)
```text
FUNCTION hitungLaporanBulanan(bulan, tahun):
    // Setiap metrik dihitung menurut tanggal kejadiannya (FR-11)
    peminjaman       ← COUNT transaksi WHERE MONTH(tanggal_pinjam) = bulan
                       AND YEAR(tanggal_pinjam) = tahun
    pengembalian     ← COUNT transaksi WHERE MONTH(tanggal_kembali) = bulan
                       AND YEAR(tanggal_kembali) = tahun
    reservasi_dibuat ← COUNT transaksi WHERE MONTH(tanggal_reservasi) = bulan
                       AND YEAR(tanggal_reservasi) = tahun
    reservasi_kedaluwarsa ← COUNT transaksi WHERE status_transaksi = "kedaluwarsa"
                       AND MONTH(tanggal_batal) = bulan AND YEAR(tanggal_batal) = tahun
    reservasi_dibatalkan  ← COUNT transaksi WHERE status_transaksi = "dibatalkan"
                       AND MONTH(tanggal_batal) = bulan AND YEAR(tanggal_batal) = tahun
    denda_terbit     ← SUM denda.nominal_denda WHERE MONTH(denda.created_at) = bulan
                       AND YEAR(denda.created_at) = tahun
    denda_lunas      ← SUM denda.nominal_denda WHERE MONTH(denda.tanggal_bayar) = bulan
                       AND YEAR(denda.tanggal_bayar) = tahun
    RETURN { peminjaman, pengembalian, reservasi_dibuat,
             reservasi_kedaluwarsa, reservasi_dibatalkan,
             denda_terbit, denda_lunas } // periode kosong menghasilkan nol
END FUNCTION
```

---
