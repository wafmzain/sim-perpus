# SIM-Perpus

**Sistem Informasi Manajemen Perpustakaan — Universitas Teknologi Bandung**

Aplikasi web responsif untuk mendigitalisasi layanan Perpustakaan Universitas Teknologi Bandung. Mahasiswa dapat mencari ketersediaan buku dan lokasi rak secara *real-time* serta melakukan reservasi daring sebelum berkunjung, sementara petugas dan pengelola dapat menangani sirkulasi, denda otomatis, dan laporan bulanan dari satu sistem terpusat.

[Fitur Utama](#fitur-utama) • [Aturan Sirkulasi](#aturan-sirkulasi) • [Arsitektur](#arsitektur) • [Dokumentasi](#dokumentasi) • [Status Pengembangan](#status-pengembangan) • [Tim Pengembang](#tim-pengembang)

> [!NOTE]
> Proyek ini dikembangkan oleh **Kelompok 4 TIF RP 25A** untuk mata kuliah **Rekayasa Perangkat Lunak (RPL) 2026**. Saat ini repositori berada pada tahap **Analisis & Perancangan (Milestone 1)** — direktori `src/` dan `database/` akan diisi pada fase implementasi berikutnya.

## Mengapa SIM-Perpus?

Berdasarkan hasil wawancara, kuesioner, dan observasi langsung di Perpustakaan Universitas Teknologi Bandung, terdapat beberapa kendala operasional yang ingin diselesaikan:

- Mahasiswa harus datang langsung ke perpustakaan hanya untuk memastikan ketersediaan buku dan lokasi raknya.
- Belum ada fitur reservasi daring untuk menahan stok sementara sebelum pengambilan fisik.
- Mahasiswa kesulitan memantau pinjaman aktif, tanggal jatuh tempo, dan riwayat peminjaman secara mandiri.
- Pendaftaran anggota, pencatatan sirkulasi, dan perhitungan denda masih manual sehingga memicu antrean di jam sibuk.
- Belum tersedia saluran konsultasi daring dengan petugas, dan rekapitulasi laporan bulanan masih memakan waktu.

## Fitur Utama

SIM-Perpus memisahkan hak akses pengguna menggunakan **Role-Based Access Control (RBAC)** ke dalam tiga peran:

### Mahasiswa (Anggota)
- **Katalog Publik & Detail Koleksi:** Mencari buku fisik, jurnal cetak, dan referensi skripsi beserta *cover*, stok *real-time*, nomor panggil, dan lokasi rak (dapat diakses tanpa login). Jurnal cetak dan referensi skripsi berlabel **Referensi — baca di tempat** dan tidak dapat direservasi/dipinjam pulang.
- **Bookmark Pribadi:** Menyimpan dan mengelola daftar koleksi pilihan.
- **Reservasi Daring:** Memesan buku fisik yang tersedia untuk mendapatkan **Kode Reservasi Digital** (*hold* stok 1 × 24 jam), maksimal 3 reservasi aktif dan 1 reservasi aktif per judul.
- **Peminjaman & Riwayat:** Memantau reservasi, pinjaman aktif, tanggal jatuh tempo, estimasi denda, dan riwayat selesai.
- **Profil Saya:** Melihat informasi akun (nama, NIM, prodi, no. HP, status) secara hanya-lihat; perubahan data melalui petugas. Akun anggota dibuat petugas, bukan pendaftaran mandiri.
- **Chat Bantuan:** Mengirim pertanyaan langsung ke petugas perpustakaan.

Navigasi mahasiswa: Dashboard, Katalog Buku, Bookmark Saya, Reservasi Saya, Peminjaman & Riwayat, Chat Bantuan, Profil Saya, dan Keluar.

### Petugas Perpustakaan
- **Konfirmasi & Sirkulasi:** Memverifikasi Kode Reservasi Digital atau mencatat peminjaman langsung di meja layanan.
- **Pengembalian & Denda Otomatis:** Memproses pengembalian berdasarkan NIM/kode buku dengan perhitungan denda otomatis dan pembaruan stok.
- **Manajemen Master Data:** Mengelola data anggota (validasi NIM unik, status aktif/nonaktif) dan data koleksi buku.
- **Layanan Bantuan:** Membalas pertanyaan mahasiswa secara kronologis.

Navigasi petugas dikelompokkan menjadi Layanan Sirkulasi (Dashboard, Reservasi Masuk, Peminjaman Langsung, Daftar Peminjaman, Pengembalian Buku, Denda), Manajemen Data (Data Anggota, Data Koleksi Buku), dan Komunikasi (Chat Mahasiswa).

### Pengelola Perpustakaan
- **Dasbor & Laporan Bulanan:** Melihat ringkasan aktivitas sirkulasi serta menyaring, mengunduh, atau mencetak laporan peminjaman, pengembalian, dan denda berdasarkan bulan dan tahun.

Navigasi pengelola: Dashboard, Laporan Statistik, Kelola Akun (akun petugas dan pengelola), dan Keluar.

## Aturan Sirkulasi

| Aturan | Ketentuan |
| --- | --- |
| Jenis koleksi | Buku Fisik dapat direservasi/dipinjam pulang; Jurnal Cetak dan Referensi Skripsi hanya baca di tempat (label **Referensi**) |
| Kuota peminjaman | Maksimal **3 pinjaman aktif** per anggota. Reservasi yang belum dikonfirmasi petugas tidak dihitung sebagai pinjaman aktif dan kuota dicek ulang saat konfirmasi. |
| Batas reservasi aktif | Maksimal **3 reservasi aktif** per anggota dan **1 reservasi aktif per judul** |
| Masa peminjaman | **7 hari kalender**, tanpa perpanjangan |
| Denda keterlambatan | **Rp1.000** / hari / eksemplar sejak melewati jatuh tempo; dibayar langsung ke petugas yang menandai lunas, dan denda belum lunas memblokir reservasi/peminjaman baru |
| Batas ambil reservasi | **1 × 24 jam** sejak reservasi dibuat |

> [!IMPORTANT]
> Jika buku yang direservasi tidak diambil dalam **1 × 24 jam**, reservasi berstatus `kedaluwarsa` secara otomatis dan stok kembali ke katalog. Pengambilan fisik, pengembalian buku, dan pelunasan denda tetap dilakukan di meja layanan (tanpa *payment gateway*, pengiriman fisik, pendaftaran anggota mandiri, maupun notifikasi *push*/email). SIM-Perpus berdiri sendiri dari SLiMS pada semester ini; data awal anggota dan koleksi dimasukkan/diimpor petugas dari data SLiMS sebelum *go-live*.

## Arsitektur

SIM-Perpus dirancang menggunakan **Layered Architecture (3-Tier)** dengan pola **Client-Server** dan pendekatan **Modular Monolith** agar pengurangan stok berjalan atomik (*ACID*) sekaligus mudah dikembangkan secara paralel oleh 5 anggota tim.

```mermaid
flowchart LR
    subgraph Client["Presentation Layer (Web Responsif)"]
        UI["Portal Mahasiswa • Panel Petugas • Dasbor Pengelola"]
    end

    subgraph Server["Application Layer (Modular Monolith)"]
        AUTH["Autentikasi & RBAC"]
        MOD["Modul Inti\n(Katalog, Reservasi, Sirkulasi,\nDenda, Master Data, Chat, Laporan)"]
        CRON["Auto-Expire\n(1×24 Jam)"]
    end

    subgraph Data["Data Layer"]
        DB[("Database Relasional\n(MySQL / MariaDB)")]
    end

    UI -- "HTTPS" --> AUTH
    AUTH --> MOD
    MOD & CRON -- "SQL Transaction (ACID)" --> DB
```

Rincian lengkap mengenai komponen, rancangan *deployment*, atribut kualitas (ISO/IEC 25010:2023), dan alasan keputusan desain tersedia di [`docs/05-software-architecture.md`](docs/05-software-architecture.md).

## Dokumentasi

Seluruh artefak analisis, perancangan, dan rencana pengujian tersimpan di folder [`docs/`](docs/):

| Dokumen | Deskripsi |
| --- | --- |
| [Spesifikasi Kebutuhan (SRS)](docs/01-srs.md) | Kebutuhan fungsional (`FR-01`–`FR-12`), nonfungsional (`NF-01`–`NF-05`), *user story*, dan RTM |
| [Analisis Sistem](docs/02-system-analysis.md) | *Use case diagram*, *activity diagram*, diagram konteks, dan DFD |
| [Perancangan Basis Data](docs/03-database-erd.md) | *Entity Relationship Diagram* (ERD) dan kamus data |
| [Rencana Pengujian](docs/04-test-plan-and-report.md) | Skenario uji fungsional (`TC-01`–`TC-26`) dan verifikasi nonfungsional |
| [Arsitektur Perangkat Lunak](docs/05-software-architecture.md) | Gaya arsitektur, 7 komponen utama, rancangan *deployment*, dan keputusan desain |
| [Desain Rinci](docs/06-detailed-design.md) | *Class diagram*, *sequence diagram*, kontrak API, desain UI, dan pseudocode proses inti |
| [Backlog Issues](docs/github-issues-backlog.md) | Rincian *user story* dan *acceptance criteria* per *sprint* (`US-01`–`US-12`) |
| [Log Progress](docs/progress-log.md) | Catatan perkembangan mingguan proyek |

## Status Pengembangan

**Progres Keseluruhan:** `███░░░░░░░` **32%** *(Milestone 1 sedang berjalan)*

| Milestone | Cakupan Utama | Progres | Status |
| --- | --- | --- | --- |
| **M0 — Analisis & SRS** | Elisitasi, SRS, Use Case, Activity, DFD, RTM | `██████████` 100% | Selesai |
| **M1 — Desain, DB & Auth** | Arsitektur, ERD, Prototype UI/UX, Setup Repo, `US-01` (Auth & RBAC) | `██████░░░░` 60% | Berjalan |
| **M2 — Master Data & Katalog** | `US-09`, `US-10`, `US-02`, `US-03`, `US-04` | `░░░░░░░░░░` 0% | Belum Dimulai |
| **M3 — Sirkulasi Inti** | `US-05`, `US-07`, `US-08`, `US-06` | `░░░░░░░░░░` 0% | Belum Dimulai |
| **M4 — Laporan, Chat, Uji & Hosting** | `US-11`, `US-12`, Pengujian `TC-01`–`TC-26`, Deploy Production | `░░░░░░░░░░` 0% | Belum Dimulai |

## Struktur Repositori

```text
sim-perpus/
├── .github/      # Template issue (bug report, user story) dan pull request
├── database/     # Skema & migrasi basis data (tahap implementasi)
├── docs/         # Dokumentasi SRS, analisis, ERD, arsitektur, dan rencana uji
├── src/          # Kode sumber aplikasi web (tahap implementasi)
└── README.md
```

## Tim Pengembang

<div align="center">

**Kelompok 4 — TIF RP 25A**  
Departemen Teknik Informatika, Universitas Teknologi Bandung

<table>
  <tr>
    <td align="center" width="220">
      <img src="docs/assets/avatars/dzikri.svg" width="88" alt="Muhammad Dzikri Awaludin" /><br />
      <b>Muhammad Dzikri Awaludin</b><br />
      <sub><code>25552011251</code></sub>
    </td>
    <td align="center" width="220">
      <img src="docs/assets/avatars/rena.svg" width="88" alt="Rena Lidia" /><br />
      <b>Rena Lidia</b><br />
      <sub><code>25552011187</code></sub>
    </td>
    <td align="center" width="220">
      <img src="docs/assets/avatars/salman.svg" width="88" alt="Salman Ananda Yustie" /><br />
      <b>Salman Ananda Yustie</b><br />
      <sub><code>25552011100</code></sub>
    </td>
  </tr>
</table>

<table>
  <tr>
    <td align="center" width="240">
      <a href="https://github.com/taufik911">
        <img src="https://github.com/taufik911.png?size=160" width="88" alt="Taufik Hidayat" /><br />
        <b>Taufik Hidayat</b><br />
      <sub><code>25552011096</code></sub>
    </td>
    <td align="center" width="240">
      <a href="https://github.com/wafmzain">
        <img src="https://github.com/wafmzain.png?size=160" width="88" alt="Wafi Muhammad Zain" /><br />
        <b>Wafi Muhammad Zain</b>
      </a><br />
      <sub><code>25552011290</code></sub>
    </td>
  </tr>
</table>

</div>

## Panduan Kolaborasi Git (Edit Bareng)

Agar pekerjaan 5 anggota tim tetap rapi dan tidak saling menimpa, ikuti alur kolaborasi Git berikut:

### 1. Clone Repositori (Wajib `git clone`, Jangan Download ZIP)

Jalankan sekali di komputer masing-masing (menggunakan **Download ZIP** akan menghilangkan riwayat Git sehingga tidak bisa `pull`/`push`):

```bash
git clone https://github.com/wafmzain/sim-perpus.git
cd sim-perpus
```

### 2. Alur Kerja Harian (Selalu di Branch Sendiri)

```bash
# 1. Pastikan mulai dari branch main terbaru
git checkout main
git pull origin main

# 2. Buat branch baru sesuai nama/tugas
git checkout -b nama/tugas

# 3. Lakukan perubahan pada file proyek, lalu simpan & kirim
git add .
git commit -m "feat: deskripsi singkat perubahan"
git push -u origin nama/tugas
```

### 3. Gabung Perubahan lewat Pull Request (PR) → Merge

1. Buka repositori **SIM-Perpus** di GitHub.
2. Klik tombol **Compare & pull request** pada branch `nama/tugas` yang baru di-push.
3. Isi deskripsi sesuai template PR (`Ringkasan Perubahan`, `Jenis Perubahan`, dan `Checklist Review`).
4. Minta anggota lain meninjau perubahan (*Code Review*).
5. Jika sudah disetujui dan tidak ada konflik, klik **Merge pull request** ke branch `main`.

### 4. Sinkronisasi Ulang Setelah PR Orang Lain Di-merge

Ambil pembaruan terbaru dari `main` agar branch lokal tetap selaras:

```bash
# Jika ingin kembali ke main lalu membuat branch tugas baru
git checkout main
git pull origin main

# Atau jika masih melanjutkan branch tugas yang sama
git checkout nama/tugas
git fetch origin
git merge origin/main
```

### 5. Aturan Aman (Termasuk Saat Memakai Agen AI / Antigravity)

> [!CAUTION]
> - **Jangan** edit, commit, atau `git push` langsung ke branch `main` — selalu gunakan branch `nama/tugas` dan Pull Request.
> - **Jangan** jalankan `git push --force` karena bisa menghapus riwayat commit anggota lain.
> - **Jangan** commit file rahasia atau kredensial seperti `.env`, `.env.local`, *API key*, maupun *password*.
> - Saat memakai agen AI / Antigravity, ingatkan agen di awal prompt nama branch aktif yang digunakan (mis. `nama/tugas`).
