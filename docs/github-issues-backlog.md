# 📋 GitHub Issues Backlog (US-01 s/d US-12)

Gunakan daftar di bawah ini untuk membuat **GitHub Milestones (Sprint 1–4)** dan **GitHub Issues** pada tab *Issues* & *Projects* repositori `sim-perpus`.

---

## Milestone 1 — Desain, Database & Autentikasi

### Issue #1: `[US-01] Autentikasi Pengguna & RBAC (FR-01)`
* **Labels:** `priority: high`, `role: all`, `sprint-1`
* **User Story:** Sebagai mahasiswa, petugas, atau pengelola, saya ingin login menggunakan NIM/Username dan kata sandi agar dapat mengakses layanan sesuai hak akses akun.
* **Acceptance Criteria:**
  - [ ] Login berhasil menggunakan NIM (mahasiswa) atau Username (petugas/pengelola) dengan kata sandi terenkripsi (*hash*).
  - [ ] Sistem menolak akses & menampilkan pesan error jika kredensial salah atau akun berstatus `non_aktif`.
  - [ ] Pengguna diarahkan otomatis ke dashboard sesuai perannya (RBAC).
  - [ ] Proteksi *route* agar peran lain tidak bisa mengakses URL di luar wewenangnya (`NF-01`).

---

## Milestone 2 — Data Master & Katalog

### Issue #2: `[US-09] Manajemen Data Anggota (FR-09)`
* **Labels:** `priority: high`, `role: petugas`, `sprint-2`
* **Acceptance Criteria:**
  - [ ] Formulir tambah anggota memuat Nama, NIM, Prodi, No. HP, dan Password awal.
  - [ ] Validasi tolak pendaftaran jika NIM sudah terdaftar (`TC-12`).
  - [ ] Petugas dapat mengubah data anggota dan mengubah status `aktif` / `non_aktif`.

### Issue #3: `[US-10] Manajemen Data Koleksi Buku (FR-10)`
* **Labels:** `priority: high`, `role: petugas`, `sprint-2`
* **Acceptance Criteria:**
  - [ ] CRUD lengkap koleksi buku (judul, kategori, jenis koleksi, penulis, penerbit, tahun, nomor panggil, no. eksemplar unik, lokasi rak, stok).
  - [ ] Sistem menolak penghapusan buku yang masih berstatus `dipinjam`.
  - [ ] Perubahan data & stok langsung tercermin di katalog pencarian.

### Issue #4: `[US-02 & US-03] Pencarian Katalog & Detail Informasi Buku (FR-02, FR-03)`
* **Labels:** `priority: high`, `role: mahasiswa`, `sprint-2`
* **Acceptance Criteria:**
  - [ ] Halaman katalog dapat diakses publik (tanpa login).
  - [ ] Pencarian berdasarkan kata kunci judul, penulis, atau kategori menampilkan status stok *real-time*.
  - [ ] Halaman detail menampilkan bibliografi lengkap, nomor panggil, lokasi rak, dan jumlah stok aktual.

### Issue #5: `[US-04] Simpan Buku / Bookmark (FR-04)`
* **Labels:** `priority: high`, `role: mahasiswa`, `sprint-2`
* **Acceptance Criteria:**
  - [ ] Tombol simpan (*bookmark*) tersedia pada setiap buku (wajib login).
  - [ ] Buku yang disimpan tampil di halaman Daftar Bookmark pribadi dan tidak duplikat.
  - [ ] Mahasiswa dapat menghapus buku dari daftar bookmark.

---

## Milestone 3 — Sirkulasi Inti

### Issue #6: `[US-05] Reservasi Peminjaman Buku Daring (FR-05)`
* **Labels:** `priority: high`, `role: mahasiswa`, `sprint-3`
* **Acceptance Criteria:**
  - [ ] Tombol reservasi hanya aktif jika `stok > 0`.
  - [ ] Validasi akun `aktif`, bebas denda `belum_lunas`, dan pinjaman/reservasi aktif `< 3` eksemplar.
  - [ ] Sistem menahan stok (-1), menetapkan batas ambil **1 × 24 jam**, dan menerbitkan **Kode Reservasi Digital**.
  - [ ] Mekanisme pembatalan otomatis jika melewati batas 1 × 24 jam dan mengembalikan stok (+1).

### Issue #7: `[US-07] Konfirmasi Reservasi & Peminjaman Langsung (FR-07)`
* **Labels:** `priority: high`, `role: petugas`, `sprint-3`
* **Acceptance Criteria:**
  - [ ] Petugas melihat daftar pengajuan reservasi masuk dan mencari berdasarkan Kode Reservasi / NIM.
  - [ ] Konfirmasi mengubah status menjadi `dipinjam`, mencatat `tanggal_pinjam`, dan menetapkan `tanggal_jatuh_tempo` (+7 hari kalender).
  - [ ] Tersedia form peminjaman langsung (tanpa reservasi daring) dengan validasi kuota & bebas denda.

### Issue #8: `[US-08] Pengembalian Buku & Perhitungan Denda Otomatis (FR-08)`
* **Labels:** `priority: high`, `role: petugas`, `sprint-3`
* **Acceptance Criteria:**
  - [ ] Petugas mencari pinjaman aktif berdasarkan NIM atau nomor eksemplar.
  - [ ] Sistem menghitung denda otomatis jika melewati jatuh tempo (`hari_telat × Rp1.000`).
  - [ ] Setelah diproses, status berubah menjadi `selesai`, catatan denda tersimpan, dan stok buku bertambah (+1).

### Issue #9: `[US-06] Pemantauan Status & Riwayat Peminjaman (FR-06)`
* **Labels:** `priority: high`, `role: mahasiswa`, `sprint-3`
* **Acceptance Criteria:**
  - [ ] Menampilkan daftar buku sedang direservasi / dipinjam aktif beserta tanggal jatuh tempo & estimasi denda.
  - [ ] Menampilkan tab/bagian arsip riwayat peminjaman yang telah selesai.

---

## Milestone 4 — Laporan, Chat, Pengujian & Hosting

### Issue #10: `[US-11] Pelaporan Statistik Sirkulasi Bulanan (FR-11)`
* **Labels:** `priority: high`, `role: pengelola`, `sprint-4`
* **Acceptance Criteria:**
  - [ ] Pengelola dapat memfilter laporan berdasarkan Bulan dan Tahun.
  - [ ] Menyajikan rekap jumlah peminjaman, pengembalian, dan total denda.
  - [ ] Menyediakan tombol Unduh / Cetak laporan.

### Issue #11: `[US-12] Layanan Pesan Bantuan / Chat (FR-12)`
* **Labels:** `priority: high`, `role: mahasiswa`, `role: petugas`, `sprint-4`
* **Acceptance Criteria:**
  - [ ] Mahasiswa dapat mengirim pesan bantuan dan melihat riwayat percakapan kronologis.
  - [ ] Petugas dapat melihat daftar pesan masuk dan membalas pesan mahasiswa.
  - [ ] Validasi menolak pengiriman pesan kosong.

### Issue #12: `[QA & Deploy] Eksekusi TC-01..TC-15 & Hosting Production`
* **Labels:** `testing`, `deployment`, `sprint-4`
* **Acceptance Criteria:**
  - [ ] Seluruh 15 skenario pada `docs/04-test-plan-and-report.md` teruji (`PASS`).
  - [ ] Aplikasi di-hosting secara publik (live URL aktif) dengan 3 akun demo.
  - [ ] `README.md` dilengkapi *screenshot* UI responsif & link Live Demo untuk portfolio.
