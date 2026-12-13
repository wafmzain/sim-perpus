# SIM-Perpus

**Sistem Informasi Manajemen Perpustakaan — Universitas Teknologi Bandung**

SIM-Perpus adalah aplikasi web yang kami rancang untuk membantu layanan Perpustakaan Universitas Teknologi Bandung. Lewat aplikasi ini, mahasiswa bisa mengecek ketersediaan buku dan memesannya secara daring, sementara petugas dan pengelola bisa mengurus sirkulasi, denda, dan laporan dari satu tempat.

Proyek ini dikerjakan oleh Kelompok 4 TIF RP 25A sebagai tugas mata kuliah Rekayasa Perangkat Lunak tahun 2026. Saat ini proyek masih berada di tahap analisis dan perancangan, jadi isi repositori sebagian besar berupa dokumentasi.

---

## Daftar Isi

- [Latar Belakang](#latar-belakang)
- [Pengguna dan Fitur](#pengguna-dan-fitur)
- [Aturan Peminjaman](#aturan-peminjaman)
- [Dokumentasi](#dokumentasi)
- [Struktur Repositori](#struktur-repositori)
- [Tim Pengembang](#tim-pengembang)

---

## Latar Belakang

Sebelum menyusun kebutuhan sistem, kami melakukan wawancara, menyebarkan kuesioner, dan mengamati langsung kegiatan di perpustakaan. Dari situ kami menemukan beberapa masalah yang cukup sering dialami:

- Mahasiswa harus datang ke perpustakaan dulu untuk tahu apakah buku yang dicari tersedia dan ada di rak mana.
- Belum ada cara untuk memesan buku sebelum datang, sehingga buku bisa saja sudah dipinjam orang lain.
- Mahasiswa sulit memantau buku yang sedang dipinjam, tanggal jatuh tempo, dan riwayat peminjamannya sendiri.
- Pendaftaran anggota, pencatatan peminjaman, dan perhitungan denda masih manual, sehingga sering terjadi antrean di jam sibuk.
- Belum ada saluran tanya jawab daring dengan petugas, dan rekap laporan bulanan masih memakan waktu.

SIM-Perpus kami rancang untuk menjawab masalah-masalah tersebut.

---

## Pengguna dan Fitur

Sistem ini punya tiga jenis pengguna dengan hak akses yang berbeda.

**Mahasiswa (Anggota)**
- Mencari buku dan melihat stok serta lokasi raknya. Fitur ini bisa diakses tanpa login.
- Menyimpan buku ke daftar *bookmark*.
- Memesan buku secara daring dan mendapat kode reservasi.
- Melihat pinjaman aktif, tanggal jatuh tempo, dan riwayat peminjaman.
- Mengirim pertanyaan ke petugas lewat fitur *chat*.

**Petugas Perpustakaan**
- Memverifikasi kode reservasi dan mencatat peminjaman, termasuk peminjaman langsung di meja layanan.
- Memproses pengembalian buku dengan perhitungan denda otomatis.
- Mengelola data anggota dan data koleksi buku.
- Membalas pertanyaan mahasiswa.

**Pengelola Perpustakaan**
- Melihat ringkasan kegiatan sirkulasi.
- Menampilkan laporan peminjaman, pengembalian, dan denda per bulan, lalu mengunduh atau mencetaknya.

---

## Aturan Peminjaman

| Aturan | Ketentuan |
|---|---|
| Batas peminjaman | 3 buku per anggota |
| Lama peminjaman | 7 hari kalender |
| Denda keterlambatan | Rp1.000 per hari untuk setiap buku |
| Batas pengambilan reservasi | 1 × 24 jam sejak dipesan |

Jika buku yang sudah dipesan tidak diambil dalam 24 jam, reservasi akan dibatalkan secara otomatis dan stok buku kembali tersedia.

---

## Dokumentasi

Seluruh dokumen proyek disimpan di folder [`docs/`](docs/).

| Dokumen | Isi |
|---|---|
| [Spesifikasi Kebutuhan (SRS)](docs/01-srs.md) | Kebutuhan fungsional dan nonfungsional, *user story*, serta matriks keterlacakan |
| [Analisis Sistem](docs/02-system-analysis.md) | *Use case*, *activity diagram*, diagram konteks, dan DFD |
| [Perancangan Basis Data](docs/03-database-erd.md) | ERD dan kamus data |
| [Rencana Pengujian](docs/04-test-plan-and-report.md) | Skenario uji fungsional dan nonfungsional |
| [Arsitektur Perangkat Lunak](docs/05-software-architecture.md) | Gaya arsitektur, komponen, rancangan *deployment*, dan alasan keputusan desain |
| [Backlog](docs/github-issues-backlog.md) | Daftar *user story* yang akan dikerjakan |
| [Log Progress](docs/progress-log.md) | Catatan perkembangan proyek setiap pertemuan |

---

## Struktur Repositori

```text
sim-perpus/
├── .github/      Template issue dan pull request
├── database/     Skema basis data (akan diisi saat implementasi)
├── docs/         Dokumen analisis, perancangan, dan pengujian
├── src/          Kode sumber aplikasi (akan diisi saat implementasi)
└── README.md
```

---

## Tim Pengembang

Kelompok 4 — TIF RP 25A  
Departemen Teknik Informatika, Universitas Teknologi Bandung

| Nama | NIM |
|---|---|
| Muhammad Dzikri Awaludin | 25552011251 |
| Rena Lidia | 25552011187 |
| Salman Ananda Yustie | 25552011100 |
| Taufik Hidayat | 25552011096 |
| Wafi Muhammad Zain | 25552011290 |
