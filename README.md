# SIM-Perpus — Sistem Informasi Manajemen Perpustakaan

Aplikasi web responsif berbasis *client-server* untuk pengelolaan layanan Perpustakaan Universitas Teknologi Bandung. Sistem ini mencakup pencarian katalog *real-time*, reservasi peminjaman daring (*hold* 1×24 jam), pencatatan sirkulasi dan denda otomatis, layanan *chat* bantuan, serta pelaporan statistik bulanan.

Disusun sebagai proyek mata kuliah **Rekayasa Perangkat Lunak (RPL)** — Departemen Teknik Informatika, Universitas Teknologi Bandung (2026).

---

## Latar Belakang

Berdasarkan hasil wawancara, kuesioner, dan observasi di Perpustakaan Universitas Teknologi Bandung, terdapat beberapa kendala operasional yang ingin diselesaikan melalui sistem ini:

1. Mahasiswa belum dapat memeriksa ketersediaan stok dan lokasi rak buku secara *real-time* sebelum datang ke perpustakaan.
2. Belum tersedia fasilitas reservasi daring untuk mengamankan stok buku sebelum pengambilan fisik di meja layanan.
3. Mahasiswa kesulitan memantau pinjaman aktif, tanggal jatuh tempo, dan riwayat peminjaman secara mandiri.
4. Pendaftaran anggota, pencatatan sirkulasi, dan perhitungan denda manual memicu antrean pada jam sibuk.
5. Belum ada kanal *chat* bantuan daring dan penyusunan rekapitulasi laporan bulanan masih memakan waktu.

---

## Fitur Utama & Hak Akses (RBAC)

| Peran | Cakupan Fitur |
|---|---|
| **Anggota (Mahasiswa)** | Pencarian katalog dan cek stok *real-time* (publik), detail koleksi beserta *call number* & lokasi rak, *bookmark* buku, reservasi daring (*hold* 1×24 jam + Kode Reservasi Digital), pemantauan status & riwayat pinjaman, serta *chat* bantuan. |
| **Petugas Perpustakaan** | Verifikasi kode reservasi dan konfirmasi peminjaman, pencatatan pinjam langsung, proses pengembalian dengan perhitungan denda otomatis, manajemen data anggota (CRUD + validasi NIM unik), manajemen koleksi buku, serta membalas *chat* bantuan. |
| **Pengelola Perpustakaan** | Dasbor ringkasan sirkulasi, filter laporan statistik peminjaman, pengembalian, dan denda berdasarkan bulan dan tahun, serta ekspor/cetak laporan. |

### Aturan Bisnis Inti
- **Kuota pinjaman:** Maksimal 3 eksemplar per anggota.
- **Masa pinjam standar:** 7 hari kalender.
- **Denda keterlambatan:** Rp1.000 / hari / eksemplar.
- **Batas pengambilan reservasi:** 1 × 24 jam (batal otomatis dan stok kembali tersedia jika melewati batas).

---

## Dokumentasi Proyek

Seluruh artefak analisis, perancangan, dan pengujian tersimpan di direktori `docs/`:

| Dokumen | Keterangan |
|---|---|
| [`docs/01-srs.md`](docs/01-srs.md) | Software Requirements Specification (`FR-01`–`FR-12`, `NF-01`–`NF-05`, User Story, dan RTM) |
| [`docs/02-system-analysis.md`](docs/02-system-analysis.md) | Use Case, Activity Diagram, Context Diagram, serta DFD Level 0 & Level 1 |
| [`docs/03-database-erd.md`](docs/03-database-erd.md) | Entity Relationship Diagram (ERD) dan Kamus Data |
| [`docs/04-test-plan-and-report.md`](docs/04-test-plan-and-report.md) | Rencana dan laporan pengujian fungsional (`TC-01`–`TC-15`) & nonfungsional |
| [`docs/05-software-architecture.md`](docs/05-software-architecture.md) | Perancangan arsitektur perangkat lunak, *deployment*, dan keputusan desain |
| [`docs/github-issues-backlog.md`](docs/github-issues-backlog.md) | Daftar backlog 12 User Story (`US-01`–`US-12`) |
| [`docs/progress-log.md`](docs/progress-log.md) | Log perkembangan proyek per pertemuan |

---

## Struktur Repositori

```text
sim-perpus/
├── .github/
│   ├── ISSUE_TEMPLATE/          # Template Issue (User Story & Bug Report)
│   └── PULL_REQUEST_TEMPLATE.md # Template Pull Request
├── database/                    # Skema & migrasi basis data (tahap implementasi)
├── docs/                        # Dokumentasi analisis, desain, dan pengujian RPL
├── src/                         # Kode sumber aplikasi (tahap implementasi)
└── README.md
```

---

## Tim Pengembang

**Kelompok 4 — TIF RP 25A**  
Departemen Teknik Informatika, Universitas Teknologi Bandung (2026)

| Nama | NIM |
|---|---|
| Muhammad Dzikri Awaludin | 25552011251 |
| Rena Lidia | 25552011187 |
| Salman Ananda Yustie | 25552011100 |
| Taufik Hidayat | 25552011096 |
| Wafi Muhammad Zain | 25552011290 |
