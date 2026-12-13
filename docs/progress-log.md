# Log Progress Proyek — SIM-Perpus

Dokumen ini mencatat perkembangan mingguan proyek **SIM-Perpus** pada mata kuliah **Rekayasa Perangkat Lunak (RPL)**, mulai dari tahap analisis kebutuhan sampai *deployment* untuk UAS.

---

## Ringkasan Status Fase

Gambaran cepat posisi pengerjaan proyek dari `M0` hingga `M4`:

| Fase / Milestone | Cakupan Utama | Status | Target |
| --- | --- | --- | --- |
| **M0 — Analisis & SRS (UTS)** | Latar belakang, elisitasi, SRS (`FR-01`–`FR-12`, `NF-01`–`NF-05`), Use Case, Activity, DFD, RTM | Selesai | UTS |
| **M1 — Desain, DB & Auth** | Perancangan arsitektur, ERD, purwarupa UI/UX, setup repositori, `US-01` (Auth & RBAC) | Berjalan | Pasca-UTS |
| **M2 — Master Data & Katalog** | `US-09`, `US-10`, `US-02`, `US-03`, `US-04` | Belum Dimulai | Sprint 2 |
| **M3 — Sirkulasi Inti** | `US-05`, `US-07`, `US-08`, `US-06` | Belum Dimulai | Sprint 3 |
| **M4 — Laporan, Chat, Uji & Hosting** | `US-11`, `US-12`, pengujian `TC-01`–`TC-15`, *deploy production* | Belum Dimulai | UAS |

---

## Log Progress Per Pertemuan

Catatan target, hasil/bukti dokumen, dan tindak lanjut pada tiap pertemuan perkuliahan:

| Pertemuan | Tanggal | Milestone | Target Pertemuan | Hasil / Bukti (Link Dokumen / PR) | Kendala & Tindak Lanjut | Status |
| --- | --- | --- | --- | --- | --- | --- |
| **Pertemuan 1–7 (UTS)** | — | M0 | Penyusunan Laporan UTS (SRS & pemodelan analisis) | [`docs/01-srs.md`](01-srs.md), [`docs/02-system-analysis.md`](02-system-analysis.md) | Sinkronisasi aturan denda & Kamus Data diselesaikan di M1 | Selesai |
| **Pertemuan 8–9** | — | M1 | Setup repositori GitHub, perbaikan diagram analisis, penyusunan ERD & Kamus Data | [`docs/03-database-erd.md`](03-database-erd.md) | Menentukan *tech stack* dan pembagian modul tim | Selesai |
| **Pertemuan 10** | — | M1 | Perancangan Arsitektur Perangkat Lunak (7 poin: gaya arsitektur, diagram, komponen utama, *deployment*, ERD, 3 pertimbangan kualitas, alasan keputusan desain) | [`docs/05-software-architecture.md`](05-software-architecture.md) | 6/7 poin selesai; tinggal melengkapi poin 5 (ERD) | Berjalan |
| **Pertemuan 11** | — | M1–M2 | Purwarupa UI/UX (Figma) + setup *boilerplate* + `US-01` Login & RBAC + `US-09`/`US-10` Master Data + `US-02`/`US-03`/`US-04` Katalog & *Bookmark* | *(Belum tersedia)* | — | Belum Dimulai |
| **Pertemuan 12** | — | M3 | `US-05` Reservasi Daring (*Hold* 24 jam) + `US-07` Konfirmasi Pinjam | *(Belum tersedia)* | — | Belum Dimulai |
| **Pertemuan 13** | — | M3 | `US-08` Pengembalian & Denda Otomatis + `US-06` Status & Riwayat | *(Belum tersedia)* | — | Belum Dimulai |
| **Pertemuan 14** | — | M4 | `US-11` Laporan Bulanan + `US-12` *Chat* Bantuan | *(Belum tersedia)* | — | Belum Dimulai |
| **Pertemuan 15 (UAS)** | — | M4 | Pengujian `TC-01`–`TC-15` + hosting *production* | [`docs/04-test-plan-and-report.md`](04-test-plan-and-report.md) | — | Belum Dimulai |
