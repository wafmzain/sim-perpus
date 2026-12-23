# Daftar Backlog Issues (`US-01` – `US-12`) — SIM-Perpus

Dokumen ini menjadi acuan pembuatan **Milestone (Sprint 1–4)** dan **GitHub Issues** di repositori `sim-perpus`. Setiap *issue* dilengkapi *label* peran dan daftar *acceptance criteria* agar pembagian kerja antaranggota tim jelas dan hasil tiap fitur gampang dicek.

---

## Milestone 1 — Desain, Database & Autentikasi

Fokus *sprint* pertama adalah fondasi proyek dan sistem login dengan pemisahan hak akses (RBAC).

### Issue #1: `[US-01] Autentikasi Pengguna & RBAC (FR-01)`
- **Labels:** `priority: high`, `role: all`, `sprint-1`
- **User Story:** Sebagai mahasiswa, petugas, atau pengelola, saya ingin masuk ke sistem menggunakan NIM/Username dan kata sandi agar bisa mengakses menu sesuai peran akun saya.
- **Acceptance Criteria:**
  - [ ] Login berhasil menggunakan NIM (mahasiswa) atau Username (petugas/pengelola) dengan kata sandi terenkripsi (*hash*).
  - [ ] Sistem menolak akses dan menampilkan pesan kesalahan jika kredensial salah atau akun berstatus `non_aktif`.
  - [ ] Pengguna langsung diarahkan ke dasbor sesuai perannya (RBAC).
  - [ ] *Route* terproteksi di server agar satu peran tidak bisa membuka URL milik peran lain (`NF-01`).

---

## Milestone 2 — Data Master & Katalog

Fokus *sprint* kedua adalah pengelolaan data anggota dan koleksi oleh petugas, sekaligus katalog pencarian dan *bookmark* untuk mahasiswa.

### Issue #2: `[US-09] Manajemen Data Anggota (FR-09)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] Formulir tambah anggota memuat Nama, NIM, Prodi, No. HP, dan Password awal.
  - [ ] Sistem menolak pendaftaran jika NIM sudah terdaftar (`TC-12`).
  - [ ] Petugas bisa mengubah data anggota serta mengganti status `aktif` atau `non_aktif`.

### Issue #3: `[US-10] Manajemen Data Koleksi Buku (FR-10)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] CRUD lengkap koleksi buku (judul, kategori, jenis koleksi, penulis, penerbit, tahun, nomor panggil, no. eksemplar unik, lokasi rak, stok).
  - [ ] Sistem menolak penghapusan buku yang masih berstatus `dipinjam`.
  - [ ] Setiap perubahan data maupun stok langsung tampil di katalog pencarian.

### Issue #4: `[US-02 & US-03] Pencarian Katalog & Detail Informasi Buku (FR-02, FR-03)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] Halaman katalog dapat dibuka secara publik tanpa login.
  - [ ] Pencarian berdasarkan kata kunci judul, penulis, atau kategori menampilkan status stok *real-time*.
  - [ ] Halaman detail menampilkan info bibliografi lengkap, nomor panggil, lokasi rak, dan jumlah stok aktual.

### Issue #5: `[US-04] Simpan Buku / Bookmark (FR-04)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] Tombol simpan (*bookmark*) tersedia di setiap buku (khusus pengguna yang sudah login).
  - [ ] Buku yang disimpan masuk ke halaman Daftar *Bookmark* pribadi dan tidak duplikat.
  - [ ] Mahasiswa bisa menghapus buku dari daftar *bookmark*.

---

## Milestone 3 — Sirkulasi Inti

Fokus *sprint* ketiga adalah alur utama perpustakaan: reservasi daring, konfirmasi pinjam, pengembalian dengan denda otomatis, serta pemantauan riwayat pinjaman.

### Issue #6: `[US-05] Reservasi Peminjaman Buku Daring (FR-05)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Tombol reservasi hanya aktif jika `stok > 0`.
  - [ ] Sistem mengecek akun berstatus `aktif`, bebas denda `belum_lunas`, dan jumlah pinjaman berstatus `dipinjam` masih `< 3` eksemplar. Reservasi yang belum dikonfirmasi tidak dihitung sebagai pinjaman aktif.
  - [ ] Sistem menahan stok (`-1`), menetapkan batas ambil **1 × 24 jam**, dan menerbitkan **Kode Reservasi Digital**.
  - [ ] Reservasi batal otomatis jika melewati batas 1 × 24 jam dan stok kembali tersedia (`+1`).

### Issue #7: `[US-07] Konfirmasi Reservasi & Peminjaman Langsung (FR-07)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Petugas bisa melihat daftar pengajuan reservasi masuk dan mencari berdasarkan Kode Reservasi atau NIM.
  - [ ] Sebelum konfirmasi, petugas memeriksa ulang akun masih `aktif`, tidak memiliki denda `belum_lunas`, reservasi belum kedaluwarsa, dan pinjaman aktif masih `< 3` eksemplar.
  - [ ] Konfirmasi mengubah status menjadi `dipinjam`, mencatat `tanggal_pinjam`, dan menetapkan `tanggal_jatuh_tempo` (`+7` hari kalender).
  - [ ] Tersedia formulir peminjaman langsung (tanpa reservasi daring) dengan pengecekan akun aktif, jumlah pinjaman aktif `< 3`, dan status bebas denda.

### Issue #8: `[US-08] Pengembalian Buku & Perhitungan Denda Otomatis (FR-08)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Petugas bisa mencari pinjaman aktif berdasarkan NIM atau nomor eksemplar.
  - [ ] Sistem menghitung denda otomatis jika melewati jatuh tempo (`hari_telat × Rp1.000`).
  - [ ] Setelah diproses, status berubah menjadi `selesai`, catatan denda tersimpan, dan stok buku bertambah (`+1`).

### Issue #9: `[US-06] Pemantauan Status & Riwayat Peminjaman (FR-06)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Menampilkan daftar buku yang sedang direservasi atau dipinjam aktif beserta tanggal jatuh tempo dan estimasi denda.
  - [ ] Menampilkan tab/bagian arsip riwayat peminjaman yang sudah selesai.

---

## Milestone 4 — Laporan, Chat, Pengujian & Hosting

Fokus *sprint* terakhir adalah fitur pendukung (laporan bulanan dan *chat*), pengujian menyeluruh, hingga publikasi aplikasi untuk demo UAS.

### Issue #10: `[US-11] Pelaporan Statistik Sirkulasi Bulanan (FR-11)`
- **Labels:** `priority: high`, `role: pengelola`, `sprint-4`
- **Acceptance Criteria:**
  - [ ] Pengelola dapat menyaring laporan berdasarkan Bulan dan Tahun.
  - [ ] Menyajikan rekap jumlah peminjaman, pengembalian, dan total denda.
  - [ ] Menyediakan tombol **Unduh / Cetak** laporan.

### Issue #11: `[US-12] Layanan Pesan Bantuan / Chat (FR-12)`
- **Labels:** `priority: high`, `role: mahasiswa`, `role: petugas`, `sprint-4`
- **Acceptance Criteria:**
  - [ ] Mahasiswa dapat mengirim pesan bantuan dan melihat riwayat percakapan secara kronologis.
  - [ ] Petugas dapat melihat daftar pesan masuk dan membalas pesan mahasiswa.
  - [ ] Validasi menolak pengiriman pesan kosong.

### Issue #12: `[QA & Deploy] Eksekusi TC-01..TC-15 & Hosting Production`
- **Labels:** `testing`, `deployment`, `sprint-4`
- **Acceptance Criteria:**
  - [ ] Seluruh 15 skenario pada [`docs/04-test-plan-and-report.md`](04-test-plan-and-report.md) lulus uji (`PASS`).
  - [ ] Aplikasi di-hosting secara publik (*live URL* aktif) dengan 3 akun demo.
  - [ ] `README.md` dilengkapi *screenshot* tampilan responsif dan tautan *Live Demo*.
