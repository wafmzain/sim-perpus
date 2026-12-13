# 📈 Log Pelacakan Progress — SIM-Perpus

Dokumen ini digunakan untuk melacak progress mingguan pada setiap pertemuan mata kuliah **Rekayasa Perangkat Lunak (RPL)** mulai dari tahap Analisis & SRS hingga Hosting.

---

## Ringkasan Status Fase

| Fase / Milestone | Cakupan Utama | Status | Target |
|---|---|---|---|
| **M0 — Analisis & SRS (UTS)** | Latar belakang, Elisitasi, SRS (`FR-01`–`FR-12`, `NF-01`–`NF-05`), Use Case, Activity, DFD, RTM | ✅ Selesai | UTS |
| **M1 — Desain, DB & Auth** | ERD final, `schema.sql`, Prototype UI/UX, Setup Repo, `US-01` (Auth & RBAC) | 🔄 Berjalan | Pasca-UTS |
| **M2 — Master Data & Katalog** | `US-09`, `US-10`, `US-02`, `US-03`, `US-04` | ⏳ Pending | Sprint 2 |
| **M3 — Sirkulasi Inti** | `US-05`, `US-07`, `US-08`, `US-06` | ⏳ Pending | Sprint 3 |
| **M4 — Laporan, Chat, Uji & Hosting** | `US-11`, `US-12`, Testing `TC-01`–`TC-15`, Deploy Production | ⏳ Pending | UAS |

---

## Log Progress Per Pertemuan

> **Cara update tiap minggu:** Tambahkan baris baru setiap selesai pertemuan/sprint, tautkan nomor PR/Commit sebagai bukti nyata, dan catat kendala bila ada.

| Pertemuan | Tanggal | Milestone | Target Pertemuan | Hasil / Bukti (Link Dokumen / PR) | Kendala & Tindak Lanjut | Status |
|---|---|---|---|---|---|---|
| **Pertemuan 1–7 (UTS)** | — | M0 | Penyusunan Laporan UTS (SRS & Pemodelan Analisis) | [`docs/01-srs.md`](01-srs.md), [`docs/02-system-analysis.md`](02-system-analysis.md) | Sinkronisasi aturan denda & Kamus Data diselesaikan di M1 | ✅ Done |
| **Pertemuan 8–9** | — | M1 | Setup Repo GitHub, perbaikan diagram analisis, finalisasi ERD & SQL schema | [`docs/03-database-erd.md`](03-database-erd.md), [`database/schema.sql`](../database/schema.sql) | Menentukan tech stack & pembagian modul 5 anggota | ✅ Done |
| **Pertemuan 10** | — | M1 | Perancangan Arsitektur Perangkat Lunak (7 Poin: Gaya Arsitektur, Diagram Arsitektur, Komponen Utama, Deployment, ERD, 3 Pertimbangan Kualitas, Alasan Keputusan Desain) | [`docs/05-software-architecture.md`](05-software-architecture.md) | 6/7 poin selesai; tinggal melengkapi poin 5 (ERD) | 🔄 In Progress |
| **Pertemuan 11** | — | M1–M2 | Prototype UI/UX (Figma) + Setup Boilerplate + `US-01` Login & RBAC + `US-09`/`US-10` Master Data + `US-02`/`US-03`/`US-04` Katalog & Bookmark | *(Tautkan link Figma & PR)* | — | ⏳ Todo |
| **Pertemuan 12** | — | M3 | `US-05` Reservasi Daring (Hold 24 jam) + `US-07` Konfirmasi Pinjam | *(Tautkan link PR)* | — | ⏳ Todo |
| **Pertemuan 13** | — | M3 | `US-08` Pengembalian & Denda Otomatis + `US-06` Status & Riwayat | *(Tautkan link PR)* | — | ⏳ Todo |
| **Pertemuan 14** | — | M4 | `US-11` Laporan Bulanan + `US-12` Chat Bantuan | *(Tautkan link PR)* | — | ⏳ Todo |
| **Pertemuan 15 (UAS)** | — | M4 | Pengujian `TC-01`–`TC-15` + Hosting Production + Finalisasi Portfolio | [`docs/04-test-plan-and-report.md`](04-test-plan-and-report.md) | — | ⏳ Todo |
