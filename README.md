# 📚 SIM-Perpus — Sistem Informasi Manajemen Perpustakaan

> **Proyek Rekayasa Perangkat Lunak (RPL) — Universitas Teknologi Bandung (2026)**  
> Aplikasi web responsif berbasis *client-server* untuk pencarian katalog *real-time*, reservasi peminjaman buku daring (*hold* 1×24 jam), pengelolaan sirkulasi & denda otomatis, layanan chat bantuan, serta pelaporan statistik bulanan.

[![Status](https://img.shields.io/badge/Phase-Post--UTS%20(Design%20%26%20Dev)-blue)](#roadmap--sprint-milestones)
[![Methodology](https://img.shields.io/badge/Methodology-Agile%20%2B%20Prototype-brightgreen)](docs/01-srs.md#14-model-proses-pengembangan)
[![Requirements](https://img.shields.io/badge/Requirements-12%20FR%20%7C%205%20NFR-orange)](docs/01-srs.md)
[![Test Cases](https://img.shields.io/badge/Test%20Cases-15%20Scenarios-purple)](docs/04-test-plan-and-report.md)

---

## 🎯 Latar Belakang & Masalah yang Diselesaikan

Berdasarkan hasil **wawancara, kuesioner, dan observasi langsung** di Perpustakaan Universitas Teknologi Bandung, ditemukan beberapa kendala utama:
1. Mahasiswa tidak bisa mengecek ketersediaan stok dan lokasi rak buku secara *real-time* sebelum datang ke perpustakaan.
2. Belum ada fasilitas **reservasi daring** untuk mengamankan stok buku sebelum pengambilan fisik.
3. Mahasiswa kesulitan memantau pinjaman aktif, tanggal jatuh tempo, dan riwayat peminjaman secara mandiri.
4. Proses pendaftaran anggota, pencatatan sirkulasi, dan perhitungan denda di meja layanan menimbulkan antrean.
5. Belum ada kanal **chat bantuan** daring dan rekapitulasi **laporan bulanan** masih memakan waktu.

**SIM-Perpus** hadir sebagai solusi terpusat yang menghubungkan **Mahasiswa**, **Petugas Perpustakaan**, dan **Pengelola Perpustakaan** dalam satu aplikasi web responsif (desktop & *mobile*).

---

## ✨ Fitur Utama (Role-Based Access Control)

| Peran | Fitur Utama |
|---|---|
| **Anggota (Mahasiswa)** | Pencarian katalog & cek stok *real-time* (publik), detail lokasi rak & *call number*, simpan buku (*bookmark*), reservasi daring (*hold* 1×24 jam + Kode Reservasi Digital), pantau pinjaman aktif & jatuh tempo, chat bantuan. |
| **Petugas Perpustakaan** | Verifikasi kode reservasi & konfirmasi peminjaman, pencatatan pinjam langsung, proses pengembalian & hitung denda otomatis (**Rp1.000/hari**), manajemen data anggota (CRUD + validasi NIM unik), manajemen koleksi buku, balas chat bantuan. |
| **Pengelola Perpustakaan** | Dasbor ringkasan sirkulasi, filter laporan statistik peminjaman/pengembalian/denda per bulan & tahun, serta unduh/cetak laporan. |

### Aturan Bisnis Inti
* **Kuota pinjaman:** Maksimal **3 eksemplar** per anggota.
* **Masa pinjam standar:** **7 hari kalender**.
* **Tarif denda keterlambatan:** **Rp1.000 / hari / eksemplar**.
* **Batas pengambilan reservasi:** **1 × 24 jam** (batal otomatis & stok kembali tersedia jika melewati batas).

---

## 📂 Struktur Repositori & Dokumentasi RPL

Seluruh artefak rekayasa perangkat lunak dari fase analisis hingga pengujian terdokumentasi rapi di dalam repositori ini:

```text
sim-perpus/
├── .github/
│   ├── ISSUE_TEMPLATE/          # Template Issue (User Story & Bug Report)
│   └── PULL_REQUEST_TEMPLATE.md # Standar PR & bukti screenshot
├── database/
│   └── schema.sql               # Skema basis data relasional (MySQL/MariaDB)
├── docs/
│   ├── 01-srs.md                # Software Requirements Specification (FR, NFR, US, RTM)
│   ├── 02-system-analysis.md    # Use Case, Activity, Context, DFD Level 0 & 1 (Mermaid)
│   ├── 03-database-erd.md       # ERD final & Kamus Data bersih
│   ├── 04-test-plan-and-report.md # Rencana & hasil uji TC-01 s/d TC-15 + NFR
│   ├── 05-software-architecture.md # Arsitektur perangkat lunak, deployment & ADR (Pertemuan 10)
│   ├── github-issues-backlog.md # Daftar 12 User Story siap input ke GitHub Issues
│   └── progress-log.md          # Log pelacakan progress tiap pertemuan
├── src/                         # Kode sumber aplikasi
└── README.md
```

---

## 🗺️ Roadmap & Sprint Milestones

Pengembangan menggunakan **Model Agile + Prototype** yang dibagi ke dalam 4 Sprint:

- [x] **Fase UTS — Analisis & SRS:** Elisitasi, SRS (`FR-01`–`FR-12`, `NF-01`–`NF-05`), Use Case, Activity, DFD Level 0 & 1, Kamus Data, dan RTM.
- [ ] **Sprint 1 — Desain Arsitektur, Database & Auth:** [Arsitektur Perangkat Lunak](docs/05-software-architecture.md) (⏳ Pertemuan 10), ERD & `schema.sql` (✅), Prototype Figma, Setup Proyek, & `US-01` (Login + RBAC).
- [ ] **Sprint 2 — Data Master & Katalog:** `US-09` (Anggota), `US-10` (Koleksi Buku), `US-02` & `US-03` (Katalog & Detail), `US-04` (Bookmark).
- [ ] **Sprint 3 — Sirkulasi Inti:** `US-05` (Reservasi *hold* 24 jam), `US-07` (Konfirmasi Pinjam), `US-08` (Pengembalian & Denda), `US-06` (Status & Riwayat).
- [ ] **Sprint 4 — Laporan, Chat, Testing & Hosting:** `US-11` (Laporan Bulanan), `US-12` (Chat Bantuan), Uji `TC-01`–`TC-15`, & Deployment Live.

> 📌 Lihat pelacakan progress mingguan lengkap di [`docs/progress-log.md`](docs/progress-log.md).

---

## 🚀 Live Demo & Instalasi *(Akan Diperbarui Saat Deployment)*

* **Live URL:** *(TBA — Sprint 4)*
* **Tech Stack:** *(TBA — akan diisi setelah finalisasi stack)*

### Akun Demo *(Untuk Evaluasi & Portfolio)*
| Peran | ID / Username | Password |
|---|---|---|
| Mahasiswa | *(TBA)* | *(TBA)* |
| Petugas | *(TBA)* | *(TBA)* |
| Pengelola | *(TBA)* | *(TBA)* |

---

## 🤝 Alur Kerja Git Tim (GitHub Flow)

1. **`main`**: Satu-satunya branch utama yang selalu stabil / siap rilis (*production*).
2. **`feat/<id-us>-<nama-fitur>`** atau **`docs/<topik>`**: Branch kerja tiap anggota yang dibuat dari `main` (contoh: `feat/us-05-reservasi-daring`).
3. Gunakan **Conventional Commits**: `docs:`, `feat:`, `fix:`, `refactor:`, `test:`, `chore:`.
4. Setiap Pull Request ke `main` wajib menautkan Issue terkait (`Closes #...`) dan melampirkan *screenshot* hasil fitur.

---

## 👥 Tim Pengembang — Kelompok 4 TIF RP 25A

**Departemen Teknik Informatika — Universitas Teknologi Bandung (2026)**

| Nama | NIM | Peran / Fokus Modul |
|---|---|---|
| Muhammad Dzikri Awaludin | 25552011251 | *(Isi peran spesifik)* |
| Rena Lidia | 25552011187 | *(Isi peran spesifik)* |
| Salman Ananda Yustie | 25552011100 | *(Isi peran spesifik)* |
| Taufik Hidayat | 25552011096 | *(Isi peran spesifik)* |
| Wafi Muhammad Zain | 25552011290 | *(Isi peran spesifik)* |
