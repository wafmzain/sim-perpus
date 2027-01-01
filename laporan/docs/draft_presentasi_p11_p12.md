# Draf Presentasi Gabungan RPL — Pertemuan 11 & 12 (12 Slide)
## Sistem Informasi Manajemen Perpustakaan (**SIM-Perpus**)

- **Kelompok:** Kelompok 4 — TIF RP 25A (Universitas Teknologi Bandung, 2026)
- **Target File Akhir:** `Kelompok4_SIM-Perpus_RPL_P11-P12.pptx` & `.pdf`
- **Branch Kerja:** `taufik/tugas-p11-p12` (basis commit `06d0710`)
- **Status:** Draf **Tahap 1** (versi padat **12 slide** untuk tinjauan sebelum export PPTX/PDF)

> **Catatan Repo Aktual (`c:\Study\sim-perpus`):** Progres **32%** (M1 berjalan). Folder `src/` dan `database/` masih berisi `.gitkeep`; artefak nyata tersedia di `docs/` (`01`–`06`, `github-issues-backlog.md`, `progress-log.md`), `.github/`, `.gitignore`, dan `README.md`. Path `supabase/migrations/001_init_schema.sql`, `diagrams/`, `AGENTS.md`, `.agents/rules/`, dan `app/` belum ada di working copy ini.

---

## Slide 1 — Cover

- **Judul:** Perencanaan, Konstruksi, dan Pengendalian Proyek **SIM-Perpus**
- **Subjudul:** Aplikasi Web Layanan Perpustakaan — Universitas Teknologi Bandung
- **Mata Kuliah:** Rekayasa Perangkat Lunak (RPL) — Pertemuan 11 & 12
- **Tim:** **Kelompok 4 — TIF RP 25A** (2026)
  - Muhammad Dzikri Awaludin (`25552011251`)
  - Rena Lidia (`25552011187`)
  - Salman Ananda Yustie (`25552011100`)
  - Taufik Hidayat (`25552011096` / `@taufik911`)
  - Wafi Muhammad Zain (`25552011290` / `@wafmzain`)
- **Repositori:** `github.com/wafmzain/sim-perpus` | **Tanggal Presentasi:** `[ISI MANUAL]`

---

## Slide 2 — P11: Gambaran Proyek & Project Scope

**Gambaran Proyek (`README.md`, `docs/01-srs.md`):**
- Web responsif 3 peran (**RBAC**): **Mahasiswa**, **Petugas**, **Pengelola**.
- Metode: **Prototype + Agile** | Arsitektur: **3-Tier Layered + Modular Monolith**.
- Aturan baku: maks. **3 pinjaman aktif** (reservasi belum dikonfirmasi tidak dihitung), masa pinjam **7 hari**, denda **Rp1.000/hari/eksemplar**, *hold* reservasi **1 × 24 jam**.

**In-Scope vs Out-of-Scope (`FR-01`–`FR-12`, `UC-01`–`UC-11`):**

| In-Scope (Dibangun) | Out-of-Scope (Tidak Dibangun) |
| --- | --- |
| Auth NIM/Username & RBAC (`FR-01`, `UC-01`) | SSO kampus / OAuth pihak ketiga |
| Katalog publik *real-time*, detail & lokasi rak, *bookmark* (`FR-02`–`FR-04`) | E-book reader / repositori PDF |
| Reservasi *hold* 24 jam, konfirmasi, pinjam langsung & riwayat (`FR-05`–`FR-07`) | Pengiriman buku ke alamat mahasiswa |
| Pengembalian & denda otomatis (`FR-08`, `UC-08`) | *Payment gateway* daring (bayar di meja layanan) |
| CRUD anggota & koleksi (`FR-09`–`FR-10`), laporan bulanan & *chat* (`FR-11`–`FR-12`) | Migrasi otomatis dari SLiMS, chatbot AI, app native |

---

## Slide 3 — P11: WBS / Product Backlog & Estimasi Ukuran/Usaha

**WBS per Milestone (`docs/progress-log.md`):**
```mermaid
flowchart LR
    M0["M0: Analisis & SRS\n(100% ✅)"] --> M1["M1: Desain, DB & Auth\n(60% 🔄)"]
    M1 --> M2["M2: Master & Katalog\n(0% ⏳)"]
    M2 --> M3["M3: Sirkulasi Inti\n(0% ⏳)"]
    M3 --> M4["M4: Laporan, Chat,\nUji & Hosting (0% ⏳)"]
```

**Ukuran Proyek Nyata (Inventaris `docs/`):** `12 FR` • `5 NF` • `11 UC` • `7 Tabel ERD` • `7 Modul Server` • `15 Test Case`

**Product Backlog & Estimasi Usaha (`docs/github-issues-backlog.md`):**

| Sprint / Milestone | Issue Backlog | Kompleksitas | Story Points | Jam Orang |
| --- | --- | --- | --- | --- |
| S1 (M1) | `#1` `US-01` Auth & RBAC + Setup DB | Sedang | `[ISI MANUAL]` | `[ISI MANUAL]` |
| S2 (M2) | `#2–#5` `US-09` Anggota, `US-10` Koleksi, `US-02/03` Katalog, `US-04` Bookmark | Rendah–Sedang | `[ISI MANUAL]` | `[ISI MANUAL]` |
| S3 (M3) | `#6–#9` `US-05` Reservasi, `US-07` Konfirmasi, `US-08` Kembali/Denda, `US-06` Riwayat | **Tinggi** | `[ISI MANUAL]` | `[ISI MANUAL]` |
| S4 (M4) | `#10–#12` `US-11` Laporan, `US-12` Chat, QA `TC-01`–`TC-15` & Deploy | Sedang | `[ISI MANUAL]` | `[ISI MANUAL]` |

---

## Slide 4 — P11: Project Scheduling & Pembagian Tim (RACI)

**Linimasa & Milestone (`docs/progress-log.md`):**

| Milestone | Pertemuan | Target Tanggal | Cakupan Utama | Status |
| --- | --- | --- | --- | --- |
| **M0** | P1–P7 (UTS) | `[ISI MANUAL]` | SRS, Use Case, Activity, DFD, RTM | Selesai |
| **M1** | P8–P11 | `[ISI MANUAL]` | ERD, Arsitektur, Detailed Design, Figma, `US-01` | Berjalan |
| **M2** | P11 | `[ISI MANUAL]` | `US-09`, `US-10`, `US-02`, `US-03`, `US-04` | Belum |
| **M3** | P12–P13 | `[ISI MANUAL]` | `US-05`, `US-07`, `US-08`, `US-06` | Belum |
| **M4** | P14–P15 (UAS) | `[ISI MANUAL]` | `US-11`, `US-12`, `TC-01`–`TC-15`, Hosting | Belum |

**Matriks RACI Kelompok 4 (Nama & NIM dari `README.md`):**

| Deliverable / Peran | Dzikri | Rena | Salman | Taufik | Wafi |
| --- | --- | --- | --- | --- | --- |
| **Peran Utama** | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` |
| SRS, Analisis & ERD | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` |
| UI/UX & Frontend (`src/`) | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` |
| Backend, DB & Auto-Expire | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` |
| QA (`TC-01..15`) & Deploy | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` | `[ISI MANUAL]` |

*R = Responsible, A = Accountable, C = Consulted, I = Informed.*

---

## Slide 5 — P11: Estimasi Biaya & Value Opportunity

**Estimasi Biaya Proyek (mengacu rencana deployment `docs/05-software-architecture.md`):**

| Pos Biaya | Opsi / Keterangan | Estimasi (IDR) |
| --- | --- | --- |
| Pengembangan Lokal | Laptop tim, Git/GitHub, Figma | `[ISI MANUAL]` |
| Hosting Web & DB Cloud | Vercel / Railway / Render + Supabase (*uptime* ≥ 99,5%) | `[ISI MANUAL]` |
| Domain Kustom | Opsional untuk demo UAS | `[ISI MANUAL]` |
| Operasional & Cadangan | Kuota, riset lapangan, *contingency* 10–15% | `[ISI MANUAL]` |
| **Total Estimasi** | — | **`[ISI MANUAL]`** |

**Value Opportunity (5 Masalah Lapangan UTB → Dampak Nyata):**
- **Cek stok & rak daring** → hemat waktu kunjungan mahasiswa (`FR-02`, `FR-03`).
- **Reservasi *hold* 1×24 jam** → cegah buku keburu dipinjam orang lain (`FR-05`).
- **Pantau pinjaman mandiri** → kurangi keterlambatan & tanya ulang ke petugas (`FR-06`).
- **Sirkulasi & denda otomatis** → percepat antrean & cegah salah hitung denda (`FR-07`–`FR-09`).
- **Chat 2 arah & laporan bulanan** → layanan cepat & rekap instan untuk Pengelola (`FR-11`, `FR-12`).

---

## Slide 6 — P11: Identifikasi & Mitigasi Risiko

| ID | Risiko (Berdasarkan Repo SIM-Perpus) | Dampak | Mitigasi |
| --- | --- | --- | --- |
| **R-01** | *Race condition* stok terakhir saat 2 reservasi bersamaan | Tinggi | Transaksi SQL atomik (`BEGIN...COMMIT`) + `FOR UPDATE` (`docs/06`) |
| **R-02** | Stok "nyangkut" akibat reservasi tidak diambil > 24 jam | Sedang | Komponen **Auto-Expire 1 × 24 jam** → `dibatalkan` & stok `+1` (`docs/05`) |
| **R-03** | Inkonsistensi dokumen (`docs/06` vs `docs/01-srs.md` soal kuota) | Tinggi | Wajib *impact analysis* & PR review sebelum merge |
| **R-04** | Kebocoran kredensial / bypass hak akses antarperan | Tinggi | Validasi RBAC di server, *hash* password, `.env` di `.gitignore` (`NF-01`) |
| **R-05** | Keterlambatan kode (`src/` & `database/` masih kosong di P11) | Tinggi | Fokus MVP *High Priority* (`US-01`–`US-10`); tunda *Low Priority* |
| **R-06** | Lambat saat > 100 pengguna serentak (`NF-02` < 2 detik) | Sedang | *Indexing* DB (`judul`, `penulis`, `kategori`, `nim`, `status`) + *pagination* |

---

## Slide 7 — P12: Coding Standard & Modularitas

**Coding Standard Aktual (SQL, API & Commit):**
- **SQL (`docs/03-database-erd.md`):** `snake_case`, audit `created_at`/`updated_at`, `ENUM` terkontrol (`'aktif'`, `'reservasi'`, `'dipinjam'`, `'selesai'`, `'dibatalkan'`).
- **API JSON (`docs/06-detailed-design.md`):** prefix `/api/...`, status HTTP semantik (`200`, `201`, `400`, `403`).
  ```json
  { "status": "success", "data": { "kode_reservasi": "RSV-20261221-0104", "status_transaksi": "reservasi" } }
  ```
- **Commit & Linter:** gaya `feat`/`fix`/`docs`/`refactor`; ESLint/Prettier atau PSR-12 disiapkan saat `src/` dimulai.

**Modularitas — 7 Komponen *Modular Monolith* (`docs/05-software-architecture.md`):**
```mermaid
flowchart LR
    AUTH["1. Auth & RBAC"] & KAT["2. Katalog &\nBookmark"] & RES["3. Reservasi &\nSirkulasi"] & EXP["4. Auto-Expire\n1×24 Jam"] & RET["5. Kembali\n& Denda"] & MST["6. Anggota &\nKoleksi"] & CHT["7. Chat &\nLaporan"] --> DB[("7 Tabel DB\nsim_perpus")]
```
- UI mahasiswa terpisah dari logika denda & akses database → aman dikerjakan paralel oleh 5 anggota.

---

## Slide 8 — P12: Git Workflow & Code Review

**Git Workflow Nyata di Repo (`git branch -a`):**
- Branch utama stabil: `main` (commit `06d0710`).
- Branch kerja aktif & dokumentasi: `taufik/tugas-p11-p12`, `origin/docs/figma-checklist-alignment`, `origin/docs/srs-consistency-fixes`.
- Aturan: **dilarang** commit/push langsung ke `main` dan **dilarang** `git push --force`.
```mermaid
flowchart LR
    MAIN["main"] --> BR["branch fitur/tugas"] --> PR["Pull Request\n(Closes #...)"] --> REV["Code Review"] --> MAIN
```

**Code Review (Checklist Asli `.github/PULL_REQUEST_TEMPLATE.md`):**
- `[ ]` Kode berjalan normal di lokal tanpa error
- `[ ]` Seluruh *Acceptance Criteria* Issue terkait terpenuhi
- `[ ]` Tidak ada kredensial / file `.env` yang ikut ter-commit

**Contoh Temuan Review Nyata:**
- `docs/06-detailed-design.md` (L180, L337) masih menghitung `'reservasi'` dalam kuota 3 buku (berbeda dari `01-srs.md`).
- `docs/05-software-architecture.md` (L128) Bagian 5 ERD masih `*(Belum diisi)*` padahal `03-database-erd.md` sudah selesai.

---

## Slide 9 — P12: Configuration Management & Baseline

**Struktur Repositori Aktual (`c:\Study\sim-perpus`):**
```text
sim-perpus/
├── .github/    # ISSUE_TEMPLATE/ & PULL_REQUEST_TEMPLATE.md
├── database/   # .gitkeep (DDL SQL belum dibuat)
├── docs/       # 01-srs..06-detailed-design, backlog, progress-log, avatars/
├── src/        # .gitkeep (kode aplikasi belum dibuat)
├── .gitignore  # blokir node_modules/, .env*, dist/, build/, .next/, IDE
└── README.md
```
- **Cuplikan `.gitignore`:** `.env`, `.env.local`, `.env.*.local`, `dist/`, `build/`, `.next/`, `out/`, `*.log`.
- **Aset terversi:** `docs/assets/avatars/{dzikri,rena,salman,taufik}.svg`. *(Migrasi SQL / `supabase/migrations/` belum ada.)*

**Baseline Proyek (Versi Acuan Resmi):**

| Baseline | Cakupan | Acuan Git / File | Status |
| --- | --- | --- | --- |
| **BL-01** | SRS & Pemodelan Analisis (`FR-01`–`12`, DFD, RTM) | `docs/01-srs.md`, `02-system-analysis.md` | Terkunci (M0) |
| **BL-02** | ERD, Test Plan, Arsitektur, Detailed Design | `docs/03`–`06` @ commit `06d0710` | Perlu 1 sinkronisasi di `06` |
| **BL-03 / 04** | Migrasi SQL + `US-01` / Rilis UAS `v1.0.0` | `database/`, `src/` *(rencana)* | Menunggu S1 & S4 |

---

## Slide 10 — P12: Issue Tracking & Change Control

**Issue Tracking Nyata (`.github/ISSUE_TEMPLATE/` & `docs/github-issues-backlog.md`):**
- `user-story.md`: format `[US-XX] Nama Fitur (FR-XX)` + referensi `UC-XX`, `TC-XX` + *Acceptance Criteria*.
- `bug-report.md`: format `[BUG]` + peran aktor + langkah reproduksi + diharapkan vs aktual.
- **12 Issue Backlog** berlabel `priority: high`, `role: *`, `sprint-1..4`, `testing`, `deployment`.

**Change Control (Alur & Studi Kasus Nyata di `git log`):**
```mermaid
flowchart LR
    U["Usulan Perubahan"] --> A["Analisis Dampak\n(SRS/Desain/TC)"] --> D{"Disetujui?"} --> B["Branch & PR"] --> M["Merge & Baseline"]
```
- **Kasus nyata** — aturan *"reservasi belum dikonfirmasi tidak dihitung sebagai pinjaman aktif"*:
  - `9bb9aa3` (`README.md`) → `395cc2e` (`docs/01-srs.md`) → `2171403` (`github-issues-backlog.md`) → `06d0710` (`04-test-plan-and-report.md`).
  - *Pelajaran:* `docs/06-detailed-design.md` tertinggal → bukti perlunya **impact analysis** menyeluruh.

---

## Slide 11 — P12: Continuous Integration (CI)

**Status Aktual:** Folder `.github/workflows/` **belum ada** di repo karena `src/` & `database/` masih kosong.

**Rancangan Pipeline `.github/workflows/ci.yml` (diaktifkan saat Sprint 1 dimulai):**
```yaml
name: SIM-Perpus CI
on: [pull_request, push] # target branch: main
jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: echo "Install deps & lint src/ [SESUAI STACK FINAL]"
      - run: echo "Build & jalankan test otomatis (TC-01..TC-15)"
      - run: test ! -f .env   # cegah file rahasia ter-commit
```

**Tujuan CI:**
- Validasi otomatis setiap PR sebelum masuk ke `main` (terhubung ke *auto-deploy* di `docs/05-software-architecture.md`).
- Mencegah *error* build, regresi aturan denda/reservasi, dan kebocoran `.env`.

---

## Slide 12 — Penutup & Q&A

**Kesimpulan:**
- **P11 (Perencanaan):** Scope jelas (`FR-01`–`12`), backlog 12 issue (`M0`–`M4`), mitigasi risiko teknis & jadwal siap.
- **P12 (Konstruksi & Pengendalian):** Standar SQL/API, 7 modul *Modular Monolith*, Git workflow, template issue/PR, `.gitignore`, baseline & bukti nyata *change control* sudah berjalan.

**Data `[ISI MANUAL]` Sebelum Export PPTX/PDF:**
- Tanggal presentasi (Slide 1) & target tanggal `M0`–`M4` (Slide 4)
- *Story Points* & jam kerja per sprint (Slide 3)
- Peran & matriks RACI 5 anggota (Slide 4)
- Nominal estimasi biaya proyek (Slide 5)

**Langkah Berikutnya:** Tinjau draf → sinkronkan `docs/06-detailed-design.md` & `docs/05-software-architecture.md` → **Tahap 2:** generate `Kelompok4_SIM-Perpus_RPL_P11-P12.pptx` & `.pdf`.

**Terima Kasih — Sesi Tanya Jawab (Q&A)**
