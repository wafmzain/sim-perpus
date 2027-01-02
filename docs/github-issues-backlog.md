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
  - [ ] Profil Saya mahasiswa hanya-lihat (nama, NIM, prodi, no. HP, status akun); perubahan data melalui petugas.
  - [ ] Akun petugas dan pengelola dibuat/dinonaktifkan oleh pengelola; tidak ada registrasi mandiri.

---

## Milestone 2 — Data Master & Katalog

Fokus *sprint* kedua adalah pengelolaan data anggota dan koleksi oleh petugas, sekaligus katalog pencarian dan *bookmark* untuk mahasiswa.

### Issue #2: `[US-09] Manajemen Data Anggota (FR-09)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] Formulir tambah anggota memuat Nama, NIM, Prodi, No. HP, dan Password awal.
  - [ ] Sistem menolak pendaftaran jika NIM sudah terdaftar (`TC-12`).
  - [ ] Petugas membuat akun anggota (tanpa pendaftaran mandiri), bisa mengubah data anggota serta mengganti status `aktif` atau `non_aktif`.

### Issue #3: `[US-10] Manajemen Data Koleksi Buku (FR-10)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] CRUD lengkap koleksi buku (judul, kategori, jenis koleksi, penulis, penerbit, tahun, nomor panggil, no. eksemplar unik, lokasi rak, stok tersedia, dan unggah/ganti *cover*).
  - [ ] Sistem menolak penghapusan koleksi yang masih memiliki transaksi `reservasi` atau `dipinjam` (`TC-22`).
  - [ ] Setiap perubahan data maupun stok langsung tampil di katalog pencarian.

### Issue #4: `[US-02 & US-03] Pencarian Katalog & Detail Informasi Buku (FR-02, FR-03)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] Halaman katalog dapat dibuka secara publik tanpa login.
  - [ ] Pencarian berdasarkan kata kunci judul, penulis, atau kategori menampilkan status stok *real-time*.
  - [ ] Halaman detail menampilkan *cover*/*placeholder*, info bibliografi lengkap, jenis koleksi, nomor panggil, lokasi rak, dan jumlah stok aktual.
  - [ ] Jurnal cetak dan referensi skripsi berlabel **Referensi — baca di tempat** dengan tombol reservasi nonaktif.

### Issue #5: `[US-04] Simpan Buku / Bookmark (FR-04)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-2`
- **Acceptance Criteria:**
  - [ ] Tombol simpan (*bookmark*) tersedia di setiap buku (khusus pengguna yang sudah login).
  - [ ] Buku yang disimpan masuk ke halaman Daftar *Bookmark* pribadi (dengan *cover*/*placeholder* dan label **Referensi** bila berlaku) dan tidak duplikat.
  - [ ] Mahasiswa bisa menghapus buku dari daftar *bookmark*.

---

## Milestone 3 — Sirkulasi Inti

Fokus *sprint* ketiga adalah alur utama perpustakaan: reservasi daring, konfirmasi pinjam, pengembalian dengan denda otomatis, serta pemantauan riwayat pinjaman.

### Issue #6: `[US-05] Reservasi Peminjaman Buku Daring (FR-05)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Tombol reservasi hanya aktif untuk buku fisik dengan `stok > 0`; jurnal cetak dan referensi skripsi tidak dapat direservasi.
  - [ ] Sistem mengecek akun berstatus `aktif`, bebas denda `belum_lunas`, dan jumlah pinjaman berstatus `dipinjam` masih `< 3` eksemplar. Reservasi yang belum dikonfirmasi tidak dihitung sebagai pinjaman aktif.
  - [ ] Sistem menolak reservasi aktif ke-4 dan reservasi judul yang sama yang sudah memiliki reservasi aktif (`TC-17`, `TC-18`).
  - [ ] Sistem menahan stok (`-1`), menetapkan batas ambil **1 × 24 jam**, dan menerbitkan **Kode Reservasi Digital**.
  - [ ] Reservasi berstatus `kedaluwarsa` otomatis jika melewati batas 1 × 24 jam, `tanggal_batal` terisi, dan stok kembali tersedia (`+1`).

### Issue #7: `[US-07] Konfirmasi Reservasi & Peminjaman Langsung (FR-07)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Petugas bisa melihat daftar pengajuan reservasi masuk dan mencari berdasarkan Kode Reservasi atau NIM.
  - [ ] Sebelum konfirmasi, petugas memeriksa ulang akun masih `aktif`, tidak memiliki denda `belum_lunas`, reservasi belum kedaluwarsa, dan pinjaman aktif masih `< 3` eksemplar.
  - [ ] Konfirmasi mengubah status menjadi `dipinjam`, mencatat `tanggal_pinjam`, dan menetapkan `tanggal_jatuh_tempo` (`+7` hari kalender).
  - [ ] Tersedia formulir peminjaman langsung buku fisik (tanpa reservasi daring) dengan pengecekan akun aktif, jumlah pinjaman aktif `< 3`, dan status bebas denda.
  - [ ] Konfirmasi reservasi yang sudah `kedaluwarsa` ditolak (`TC-23`).
  - [ ] Formulir peminjaman langsung mengikuti alur sirkulasi meja layanan: petugas memasukkan ID anggota (NIM) lalu kode eksemplar, nama anggota dan judul koleksi tampil otomatis, lalu hasil transaksi menampilkan status `dipinjam`, jatuh tempo, dan stok berkurang.
  - [ ] Menu Daftar Peminjaman menampilkan seluruh pinjaman aktif dan yang terlambat dengan pencarian NIM/nama/kode eksemplar, filter status, dan estimasi denda (`TC-26`).

### Issue #8: `[US-08] Pengembalian Buku & Perhitungan Denda Otomatis (FR-08)`
- **Labels:** `priority: high`, `role: petugas`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Petugas bisa mencari pinjaman aktif berdasarkan NIM atau nomor eksemplar.
  - [ ] Sistem menghitung denda final otomatis jika melewati jatuh tempo (`hari_telat × Rp1.000` per eksemplar); estimasi denda berjalan tampil di status mahasiswa selama buku belum kembali.
  - [ ] Setelah diproses, status berubah menjadi `selesai`, catatan denda tersimpan, dan stok buku bertambah (`+1`), walaupun denda belum dibayar.
  - [ ] Petugas menandai denda `lunas` beserta `tanggal_bayar` setelah pembayaran langsung di meja layanan; denda `belum_lunas` memblokir reservasi dan peminjaman baru.
  - [ ] Halaman Denda petugas menampilkan daftar denda belum lunas dan yang sudah lunas dengan pencarian NIM/nama, filter status, dan aksi tandai lunas.

### Issue #9: `[US-06] Pemantauan Status & Riwayat Peminjaman (FR-06)`
- **Labels:** `priority: high`, `role: mahasiswa`, `sprint-3`
- **Acceptance Criteria:**
  - [ ] Menampilkan reservasi aktif (Kode Reservasi Digital dan batas ambil) serta pinjaman aktif beserta tanggal jatuh tempo, estimasi denda berjalan, dan denda belum lunas. Tidak ada tombol perpanjangan.
  - [ ] Menampilkan tab/bagian arsip riwayat peminjaman yang sudah selesai.

---

## Milestone 4 — Laporan, Chat, Pengujian & Hosting

Fokus *sprint* terakhir adalah fitur pendukung (laporan bulanan dan *chat*), pengujian menyeluruh, hingga publikasi aplikasi untuk demo UAS.

### Issue #10: `[US-11] Pelaporan Statistik Sirkulasi Bulanan (FR-11)`
- **Labels:** `priority: high`, `role: pengelola`, `sprint-4`
- **Acceptance Criteria:**
  - [ ] Pengelola dapat menyaring laporan berdasarkan Bulan dan Tahun.
  - [ ] Menyajikan rekap peminjaman, pengembalian, reservasi dibuat/kedaluwarsa/dibatalkan, serta denda terbit dan denda lunas terpisah, masing-masing menurut tanggal kejadian sesuai definisi `FR-11`; periode kosong menampilkan nol (`TC-24`).
  - [ ] Menyediakan tombol **Unduh / Cetak** laporan.

### Issue #11: `[US-12] Layanan Pesan Bantuan / Chat (FR-12)`
- **Labels:** `priority: high`, `role: mahasiswa`, `role: petugas`, `sprint-4`
- **Acceptance Criteria:**
  - [ ] Mahasiswa dapat mengirim pesan bantuan dan melihat riwayat percakapan secara kronologis.
  - [ ] Petugas dapat melihat daftar pesan masuk dan membalas pesan mahasiswa.
  - [ ] Halaman Chat Mahasiswa petugas menampilkan daftar percakapan masuk dan ruang balas untuk menjawab mahasiswa.
  - [ ] Validasi menolak pengiriman pesan kosong (`TC-21`); *chat* hanya teks tanpa lampiran dan dilayani mengikuti jam layanan perpustakaan.

### Issue #12: `[QA & Deploy] Eksekusi TC-01..TC-26 & Hosting Production`
- **Labels:** `testing`, `deployment`, `sprint-4`
- **Acceptance Criteria:**
  - [ ] Seluruh 26 skenario pada [`docs/04-test-plan-and-report.md`](04-test-plan-and-report.md) lulus uji (`PASS`).
  - [ ] Aplikasi di-hosting secara publik (*live URL* aktif) dengan 3 akun demo.
  - [ ] `README.md` dilengkapi *screenshot* tampilan responsif dan tautan *Live Demo*.
