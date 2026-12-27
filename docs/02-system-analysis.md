# Pemodelan Analisis Sistem — SIM-Perpus

Dokumen ini berisi kumpulan diagram analisis sistem **SIM-Perpus** dalam format Mermaid — mulai dari *Use Case Diagram*, *Activity Diagram*, *Context Diagram*, hingga *DFD Level 0* dan *Level 1*. Seluruh diagram disusun berdasarkan spesifikasi kebutuhan pada [`docs/01-srs.md`](01-srs.md).

---

## 1. Use Case Diagram

Diagram ini memetakan siapa saja pengguna sistem dan fitur apa yang bisa mereka akses. Ada 3 aktor (**Mahasiswa**, **Petugas Perpustakaan**, dan **Pengelola Perpustakaan**) dengan 11 *use case* (`UC-01` sampai `UC-11`).

Semua fitur transaksi dan pengelolaan data (`UC-03`–`UC-11`) terhubung dengan relasi `<<include>>` ke `UC-01 (Autentikasi)` karena mewajibkan login. Khusus `UC-02 (Pencarian Katalog & Detail Buku)` dibiarkan terbuka tanpa login agar mahasiswa bisa mengecek stok dan lokasi rak secara langsung.

Catatan penyelarasan dengan SRS: dasbor tiap peran adalah halaman ringkasan dari *use case* yang sudah ada, bukan *use case* tersendiri. Menu Reservasi Saya adalah bagian dari `UC-05`, menu Daftar Peminjaman petugas adalah bagian dari `UC-07`, menu Denda petugas adalah bagian dari `UC-08`, menu Kelola Akun pengelola adalah bagian dari `UC-01`, dan Profil Saya yang hanya-lihat adalah bagian dari `UC-01`. Pendaftaran anggota mandiri dan notifikasi *push*/email berada di luar ruang lingkup; akun anggota dibuat petugas, sedangkan akun petugas/pengelola dibuat dan dinonaktifkan oleh pengelola sebagai fungsi administratif terkait `UC-01`.

```mermaid
flowchart LR
    MHS["Anggota Perpustakaan (Mahasiswa)"]
    PTG["Petugas Perpustakaan"]
    PGL["Pengelola Perpustakaan"]

    subgraph SIM["Sistem Informasi Manajemen Perpustakaan (SIM-Perpus)"]
        direction TB
        UC02(["UC-02: Pencarian Katalog & Detail Buku"])
        UC03(["UC-03: Simpan Buku (Bookmark)"])
        UC04(["UC-04: Reservasi Peminjaman Buku Daring"])
        UC05(["UC-05: Pemantauan Status & Riwayat Pinjam"])
        UC06(["UC-06: Layanan Pesan Bantuan (Chat)"])
        UC07(["UC-07: Konfirmasi Reservasi & Peminjaman"])
        UC08(["UC-08: Pengembalian Buku & Hitung Denda"])
        UC09(["UC-09: Manajemen Data Anggota"])
        UC10(["UC-10: Manajemen Data Koleksi Buku"])
        UC11(["UC-11: Pelaporan Statistik Sirkulasi Bulanan"])
        UC01(["UC-01: Autentikasi (Login)"])

        UC03 -. "<<include>>" .-> UC01
        UC04 -. "<<include>>" .-> UC01
        UC05 -. "<<include>>" .-> UC01
        UC06 -. "<<include>>" .-> UC01
        UC07 -. "<<include>>" .-> UC01
        UC08 -. "<<include>>" .-> UC01
        UC09 -. "<<include>>" .-> UC01
        UC10 -. "<<include>>" .-> UC01
        UC11 -. "<<include>>" .-> UC01
    end

    MHS --- UC02
    MHS --- UC03
    MHS --- UC04
    MHS --- UC05
    MHS --- UC06
    MHS --- UC01

    PTG --- UC06
    PTG --- UC07
    PTG --- UC08
    PTG --- UC09
    PTG --- UC10
    PTG --- UC01

    PGL --- UC11
    PGL --- UC01
```

---

## 2. Activity Diagram

*Activity Diagram* menggambarkan urutan langkah dan percabangan keputusan antara pengguna dengan sistem pada dua alur sirkulasi paling krusial: reservasi daring (`UC-04`) dan pengembalian buku beserta denda (`UC-08`).

### 2.1 `UC-04`: Reservasi Peminjaman Buku Daring

Alur dimulai dari mahasiswa login menggunakan NIM, memilih buku di katalog, lalu menekan tombol reservasi. Tombol reservasi hanya aktif untuk buku fisik; jurnal cetak dan referensi skripsi berlabel **Referensi — baca di tempat**. Sistem akan memeriksa syarat utama — akun aktif, tidak punya tunggakan denda, kuota pinjaman aktif masih di bawah 3, reservasi aktif masih di bawah 3, dan belum ada reservasi aktif untuk judul yang sama — kemudian memastikan stok masih tersedia (`stok > 0`) sebelum menahan stok (`-1`) selama 1 × 24 jam dan menerbitkan Kode Reservasi Digital.

```mermaid
flowchart TD
    subgraph MHS["Mahasiswa"]
        S(("Mulai"))
        A1["Login ke Sistem (NIM & Password)"]
        A2["Melihat Pesan Login Gagal"]
        A3["Memilih Menu Katalog / Reservasi"]
        A4["Pilih Buku & Cek Stok Real-Time"]
        A5["Menekan Tombol Reservasi"]
        A6["Melihat Pesan Penolakan (Akun Non-Aktif / Denda / Kuota / Duplikat / Referensi)"]
        A7["Melihat Pesan Stok Habis"]
        A8["Melihat Kode Reservasi Digital (Hold 1x24 Jam)"]
        E((("Selesai")))
    end

    subgraph SYS["Sistem SIM-Perpus"]
        S1["Validasi Kredensial & Status Akun"]
        D1{"Login Valid?"}
        S2["Menampilkan Halaman Utama"]
        S3["Validasi Buku Fisik, Status Aktif, Bebas Denda, Pinjaman < 3, Reservasi Aktif < 3 & Tidak Duplikat"]
        D2{"Akun Layak Pinjam?"}
        S4["Cek Ketersediaan Stok Aktual"]
        D3{"Stok > 0?"}
        S5["Amankan Stok (Hold -1) & Simpan Reservasi"]
        S6["Terbitkan Kode Reservasi & Batas 1x24 Jam"]
    end

    S --> A1 --> S1 --> D1
    D1 -- "Tidak" --> A2 --> A1
    D1 -- "Ya" --> S2 --> A3 --> A4 --> A5 --> S3 --> D2
    D2 -- "Tidak" --> A6 --> E
    D2 -- "Ya" --> S4 --> D3
    D3 -- "Tidak" --> A7 --> A4
    D3 -- "Ya" --> S5 --> S6 --> A8 --> E
```

### 2.2 `UC-08`: Pengembalian Buku & Perhitungan Denda

Saat mahasiswa mengembalikan buku di meja layanan, petugas mencari transaksi pinjaman aktif lewat NIM atau nomor eksemplar. Sistem otomatis membandingkan tanggal kembali dengan tanggal jatuh tempo: jika terlambat, denda final dihitung otomatis (`hari_telat × Rp1.000` per eksemplar). Transaksi tetap diselesaikan dan stok dikembalikan (`+1`) walaupun denda belum dibayar; denda dibayar langsung ke petugas yang menandai statusnya lunas, dan selama belum lunas mahasiswa tidak dapat membuat reservasi atau peminjaman baru. Tidak ada perpanjangan pinjaman.

```mermaid
flowchart TD
    subgraph PTG["Petugas Perpustakaan"]
        S(("Mulai"))
        P1["Buka Menu Pengembalian Buku"]
        P2["Input NIM Peminjam / Nomor Eksemplar"]
        P3["Melihat Pesan Transaksi Tidak Ditemukan"]
        P4["Verifikasi Fisik Buku; Denda (Bila Ada) Dibayar & Ditandai Lunas oleh Petugas"]
        P5["Menekan Tombol Proses Pengembalian"]
        P6["Menerima Konfirmasi Pengembalian Selesai"]
        E((("Selesai")))
    end

    subgraph SYS["Sistem SIM-Perpus"]
        S1["Cari Transaksi Berstatus Dipinjam"]
        D1{"Transaksi Ditemukan?"}
        S2["Bandingkan Tanggal Kembali vs Jatuh Tempo"]
        D2{"Terlambat?"}
        S3["Tetapkan Denda = Rp0"]
        S4["Hitung Denda Otomatis (Hari Telat x Rp1.000)"]
        D3{"Ada Denda?"}
        S5["Simpan Catatan Denda (Lunas / Belum Lunas)"]
        S6["Ubah Status Transaksi = Selesai & Stok Buku +1"]
    end

    S --> P1 --> P2 --> S1 --> D1
    D1 -- "Tidak" --> P3 --> P2
    D1 -- "Ya" --> S2 --> D2
    D2 -- "Tidak" --> S3 --> P5
    D2 -- "Ya" --> S4 --> P4 --> P5
    P5 --> D3
    D3 -- "Ya" --> S5 --> S6
    D3 -- "Tidak" --> S6
    S6 --> P6 --> E
```

---

## 3. Context Diagram (DFD Level Konteks)

*Context Diagram* menampilkan gambaran paling besar dari SIM-Perpus sebagai satu kesatuan proses (`0`), lengkap dengan data apa saja yang masuk dan keluar dari tiga entitas eksternal: **Mahasiswa**, **Petugas Perpustakaan**, dan **Pengelola Perpustakaan**.

```mermaid
flowchart LR
    MHS["MAHASISWA"]
    SYS(("0\nSistem Informasi\nManajemen Perpustakaan\n(SIM-Perpus)"))
    PTG["PETUGAS\nPERPUSTAKAAN"]
    PGL["PENGELOLA\nPERPUSTAKAAN"]

    MHS -- "Data login, Kata kunci pencarian,\nPermintaan bookmark, Permintaan reservasi,\nPermintaan status & riwayat, Pesan chat" --> SYS
    SYS -- "Hasil validasi login, Info katalog & detail,\nDaftar bookmark, Kode reservasi,\nStatus & riwayat pinjam, Balasan chat" --> MHS

    PTG -- "Data login, Data anggota, Data koleksi,\nKonfirmasi reservasi, Data peminjaman,\nPermintaan daftar peminjaman,\nData pengembalian, Balasan chat" --> SYS
    SYS -- "Hasil validasi login, Daftar reservasi,\nDaftar peminjaman aktif & terlambat,\nBukti peminjaman, Bukti pengembalian & denda,\nInfo anggota & koleksi, Pesan mahasiswa" --> PTG

    PGL -- "Data login, Filter periode (bulan & tahun),\nData akun petugas/pengelola (Kelola Akun)" --> SYS
    SYS -- "Hasil validasi login, Info akun petugas & pengelola,\nLaporan statistik sirkulasi & denda" --> PGL
```

---

## 4. Data Flow Diagram (DFD) Level 0

*DFD Level 0* memecah proses utama pada *Context Diagram* menjadi **8 proses inti** (`1.0`–`8.0`) beserta **6 *data store*** (`D1`–`D6`). Dari diagram ini terlihat jelas bagaimana setiap fitur membaca dan menulis data tanpa menambah atau menghilangkan aliran eksternal yang sudah ditetapkan di level konteks.

```mermaid
flowchart LR
    %% Entitas Eksternal
    MHS["Mahasiswa (Anggota)"]
    PTG["Petugas Perpustakaan"]
    PGL["Pengelola Perpustakaan"]

    %% Proses Utama
    P1(("1.0\nAutentikasi\n(Login)"))
    P2(("2.0\nPencarian Katalog,\nDetail & Bookmark"))
    P3(("3.0\nReservasi &\nPeminjaman Buku"))
    P4(("4.0\nLayanan\nChat"))
    P5(("5.0\nPengembalian\nBuku & Denda"))
    P6(("6.0\nPengelolaan\nData Anggota"))
    P7(("7.0\nPengelolaan\nData Koleksi"))
    P8(("8.0\nPelaporan Sirkulasi\nBulanan"))

    %% Data Store
    D1[("D1: Data Pengguna & Anggota")]
    D2[("D2: Data Koleksi Buku")]
    D3[("D3: Data Reservasi & Peminjaman")]
    D4[("D4: Data Bookmark")]
    D5[("D5: Data Denda")]
    D6[("D6: Data Pesan Chat")]

    %% 1.0 Autentikasi
    MHS -- "NIM & password" --> P1
    PTG -- "Username & password" --> P1
    PGL -- "Username & password" --> P1
    D1 -- "Data akun & peran" --> P1
    P1 -- "Hasil login" --> MHS
    P1 -- "Hasil login" --> PTG
    P1 -- "Hasil login" --> PGL
    PGL -- "Data akun petugas/pengelola (Kelola Akun)" --> P1
    P1 -- "Simpan / ubah status akun staf" --> D1
    P1 -- "Info akun petugas & pengelola" --> PGL

    %% 2.0 Katalog & Bookmark
    MHS -- "Kata kunci, bookmark" --> P2
    D2 -- "Data buku, jenis, cover & stok" --> P2
    D4 -- "Data bookmark" --> P2
    P2 -- "Simpan / hapus bookmark" --> D4
    P2 -- "Hasil cari, detail, daftar bookmark" --> MHS

    %% 3.0 Reservasi & Peminjaman
    MHS -- "Permintaan reservasi, status & riwayat" --> P3
    PTG -- "Konfirmasi reservasi / pinjam langsung,\npermintaan daftar peminjaman" --> P3
    D1 -- "Status anggota" --> P3
    D5 -- "Status denda" --> P3
    D2 -- "Info stok buku" --> P3
    P3 -- "Update stok (hold / pinjam)" --> D2
    D3 -- "Data reservasi & pinjam" --> P3
    P3 -- "Simpan / update transaksi" --> D3
    P3 -- "Kode reservasi, status & riwayat" --> MHS
    P3 -- "Daftar reservasi, daftar peminjaman aktif & terlambat,\n& bukti pinjam" --> PTG

    %% 4.0 Chat
    MHS -- "Pesan bantuan" --> P4
    PTG -- "Balasan chat" --> P4
    D6 -- "Riwayat pesan" --> P4
    P4 -- "Simpan pesan chat" --> D6
    P4 -- "Balasan petugas" --> MHS
    P4 -- "Pesan mahasiswa" --> PTG

    %% 5.0 Pengembalian & Denda
    PTG -- "NIM / no. eksemplar pengembalian" --> P5
    D3 -- "Data pinjaman aktif" --> P5
    P5 -- "Update status selesai" --> D3
    P5 -- "Update stok (+1)" --> D2
    P5 -- "Catatan denda" --> D5
    P5 -- "Bukti kembali & nominal denda" --> PTG

    %% 6.0 Data Anggota
    PTG -- "Data anggota (CRUD)" --> P6
    D1 -- "Data anggota" --> P6
    P6 -- "Simpan / ubah data anggota" --> D1
    P6 -- "Konfirmasi & info anggota" --> PTG

    %% 7.0 Data Koleksi
    PTG -- "Data koleksi (CRUD)" --> P7
    D2 -- "Data koleksi" --> P7
    P7 -- "Simpan / ubah data koleksi" --> D2
    P7 -- "Konfirmasi & info koleksi" --> PTG

    %% 8.0 Pelaporan
    PGL -- "Filter bulan & tahun" --> P8
    D3 -- "Data transaksi sirkulasi" --> P8
    D5 -- "Data rekap denda" --> P8
    P8 -- "Laporan statistik bulanan" --> PGL
```

---

## 5. Data Flow Diagram (DFD) Level 1 — Dekomposisi Proses `3.0`

Karena proses **`3.0` (Reservasi & Peminjaman Buku)** punya alur paling kompleks, proses ini dipecah lagi menjadi **4 subproses** (`3.1`–`3.4`): validasi permintaan, pengecekan kelayakan dan penahanan stok, konfirmasi peminjaman oleh petugas (termasuk pinjam langsung), serta pemantauan status dan riwayat oleh mahasiswa.

```mermaid
flowchart LR
    MHS["Mahasiswa"]
    PTG["Petugas Perpustakaan"]

    P31(("3.1\nValidasi Permintaan\nReservasi"))
    P32(("3.2\nPemeriksaan Kelayakan\n& Penahanan Stok"))
    P33(("3.3\nKonfirmasi Reservasi\n& Peminjaman"))
    P34(("3.4\nStatus & Riwayat\nPeminjaman"))

    D1[("D1: Data Pengguna & Anggota")]
    D2[("D2: Data Koleksi Buku")]
    D3[("D3: Data Reservasi & Peminjaman")]
    D5[("D5: Data Denda")]

    MHS -- "Permintaan reservasi" --> P31
    P31 -- "Data permintaan valid" --> P32

    D1 -- "Status keanggotaan" --> P32
    D5 -- "Status denda aktif" --> P32
    D2 -- "Info stok tersedia" --> P32
    D3 -- "Jumlah pinjaman aktif" --> P32

    P32 -- "Hold stok (-1)" --> D2
    P32 -- "Data reservasi & kode" --> D3
    P32 -- "Kode & status reservasi" --> MHS

    PTG -- "Konfirmasi reservasi / NIM & no. eksemplar,\npermintaan daftar peminjaman" --> P33
    D1 -- "Status keanggotaan" --> P33
    D2 -- "Info stok (pinjam langsung)" --> P33
    D5 -- "Status denda aktif" --> P33
    D3 -- "Data reservasi & pinjaman aktif" --> P33
    P33 -- "Update status Dipinjam" --> D3
    P33 -- "Update stok (jika pinjam langsung)" --> D2
    P33 -- "Daftar reservasi, daftar peminjaman aktif & terlambat,\n& bukti pinjam" --> PTG

    MHS -- "Permintaan status & riwayat" --> P34
    D3 -- "Data transaksi peminjaman" --> P34
    P34 -- "Status & riwayat pinjam" --> MHS
```

---

## 6. Evaluasi Konsistensi & Balancing Antardiagram

Untuk memastikan semua diagram tidak saling bertabrakan sebelum masuk ke tahap perancangan basis data dan koding, berikut hasil pengecekan silang terhadap [`docs/01-srs.md`](01-srs.md):

| Pemeriksaan | Status | Penjelasan Singkat |
| --- | --- | --- |
| **SRS ↔ Use Case Diagram** | Konsisten | Seluruh `FR-01`–`FR-12` terpetakan ke `UC-01`–`UC-11`. Semua *use case* wajib login (`<<include>> UC-01`) kecuali `UC-02` yang terbuka publik, dan `UC-01` berada penuh di dalam *system boundary*. |
| **Use Case ↔ Activity Diagram** | Konsisten | Alur `UC-04` (Reservasi) dan `UC-08` (Pengembalian & Denda) mengikuti aturan bisnis baku (hanya buku fisik yang dapat direservasi/dipinjam pulang, kuota 3 pinjaman aktif, maksimal 3 reservasi aktif dan 1 per judul, 7 hari, denda Rp1.000/hari, *hold* 1 × 24 jam, tanpa perpanjangan) dan semua percabangannya berakhir dengan jelas. |
| **Context Diagram ↔ DFD Level 0** | Seimbang (*Balanced*) | Ketiga entitas eksternal sama; seluruh aliran masuk/keluar (termasuk `Data login` ketiga aktor, `Data pengembalian` dan permintaan daftar peminjaman Petugas, serta data akun petugas/pengelola (Kelola Akun) Pengelola) terpetakan ke proses `1.0`–`8.0`; `D5` terhubung ke `8.0` untuk laporan denda. |
| **DFD Level 0 (`3.0`) ↔ DFD Level 1** | Seimbang (*Balanced*) | Proses `3.0` diurai menjadi `3.1`–`3.4` dengan entitas eksternal (Mahasiswa & Petugas) dan *data store* (`D1`, `D2`, `D3`, `D5`) yang tetap sama, serta panah baca/tulis yang terpisah jelas. |
