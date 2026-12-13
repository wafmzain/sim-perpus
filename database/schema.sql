-- ============================================================================
-- SIM-Perpus (Sistem Informasi Manajemen Perpustakaan)
-- Universitas Teknologi Bandung - Kelompok 4 TIF RP 25A (2026)
-- Target DBMS: MySQL 8.0+ / MariaDB 10.5+
-- ============================================================================

CREATE DATABASE IF NOT EXISTS sim_perpus
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sim_perpus;

-- 1. Tabel Anggota (Mahasiswa)
CREATE TABLE anggota (
    nim             VARCHAR(15)  NOT NULL,
    nama_lengkap    VARCHAR(100) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    prodi           VARCHAR(50)  NOT NULL,
    no_hp           VARCHAR(15)  NOT NULL,
    status_anggota  ENUM('aktif', 'non_aktif') NOT NULL DEFAULT 'aktif',
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (nim)
) ENGINE=InnoDB;

-- 2. Tabel Staf (Petugas & Pengelola Perpustakaan)
CREATE TABLE staff_users (
    username        VARCHAR(50)  NOT NULL,
    nama_lengkap    VARCHAR(100) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    role            ENUM('petugas', 'pengelola') NOT NULL,
    status_aktif    ENUM('aktif', 'non_aktif') NOT NULL DEFAULT 'aktif',
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (username)
) ENGINE=InnoDB;

-- 3. Tabel Koleksi Buku
CREATE TABLE koleksi_buku (
    id_buku         INT          NOT NULL AUTO_INCREMENT,
    no_eksemplar    VARCHAR(25)  NOT NULL,
    nomor_panggil   VARCHAR(30)  NOT NULL,
    judul           VARCHAR(150) NOT NULL,
    kategori        VARCHAR(50)  NOT NULL,
    jenis_koleksi   ENUM('buku_fisik', 'jurnal_cetak', 'referensi_skripsi') NOT NULL DEFAULT 'buku_fisik',
    penulis         VARCHAR(100) NOT NULL,
    penerbit        VARCHAR(100) NOT NULL,
    tahun_terbit    YEAR         NOT NULL,
    lokasi_rak      VARCHAR(30)  NOT NULL,
    stok            INT          NOT NULL DEFAULT 0 CHECK (stok >= 0),
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_buku),
    UNIQUE KEY uq_koleksi_no_eksemplar (no_eksemplar),
    INDEX idx_koleksi_judul (judul),
    INDEX idx_koleksi_penulis (penulis),
    INDEX idx_koleksi_kategori (kategori),
    INDEX idx_koleksi_jenis (jenis_koleksi)
) ENGINE=InnoDB;

-- 4. Tabel Transaksi Reservasi & Peminjaman
CREATE TABLE transaksi_peminjaman (
    id_transaksi           INT          NOT NULL AUTO_INCREMENT,
    kode_reservasi         VARCHAR(20)  NULL,
    nim                    VARCHAR(15)  NOT NULL,
    id_buku                INT          NOT NULL,
    username_petugas       VARCHAR(50)  NULL,
    tanggal_reservasi      DATETIME     NULL,
    batas_ambil_reservasi  DATETIME     NULL,
    tanggal_pinjam         DATE         NULL,
    tanggal_jatuh_tempo    DATE         NULL,
    tanggal_kembali        DATE         NULL,
    status_transaksi       ENUM('reservasi', 'dipinjam', 'selesai', 'dibatalkan') NOT NULL DEFAULT 'reservasi',
    created_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_transaksi),
    UNIQUE KEY uq_transaksi_kode_reservasi (kode_reservasi),
    INDEX idx_transaksi_nim_status (nim, status_transaksi),
    INDEX idx_transaksi_status_batas (status_transaksi, batas_ambil_reservasi),
    INDEX idx_transaksi_tanggal_pinjam (tanggal_pinjam),
    CONSTRAINT fk_transaksi_anggota
        FOREIGN KEY (nim) REFERENCES anggota(nim)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_transaksi_buku
        FOREIGN KEY (id_buku) REFERENCES koleksi_buku(id_buku)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_transaksi_petugas
        FOREIGN KEY (username_petugas) REFERENCES staff_users(username)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 5. Tabel Bookmark
CREATE TABLE bookmark (
    id_bookmark     INT         NOT NULL AUTO_INCREMENT,
    nim             VARCHAR(15) NOT NULL,
    id_buku         INT         NOT NULL,
    tanggal_simpan  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_bookmark),
    UNIQUE KEY uq_bookmark_nim_buku (nim, id_buku),
    CONSTRAINT fk_bookmark_anggota
        FOREIGN KEY (nim) REFERENCES anggota(nim)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_bookmark_buku
        FOREIGN KEY (id_buku) REFERENCES koleksi_buku(id_buku)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. Tabel Denda (Tarif Baku: Rp1.000 / hari / eksemplar)
CREATE TABLE denda (
    id_denda           INT  NOT NULL AUTO_INCREMENT,
    id_transaksi       INT  NOT NULL,
    jumlah_hari_telat  INT  NOT NULL DEFAULT 0 CHECK (jumlah_hari_telat >= 0),
    nominal_denda      INT  NOT NULL DEFAULT 0 CHECK (nominal_denda >= 0),
    status_denda       ENUM('belum_lunas', 'lunas') NOT NULL DEFAULT 'belum_lunas',
    tanggal_bayar      DATE NULL,
    created_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_denda),
    UNIQUE KEY uq_denda_transaksi (id_transaksi),
    INDEX idx_denda_status (status_denda),
    CONSTRAINT fk_denda_transaksi
        FOREIGN KEY (id_transaksi) REFERENCES transaksi_peminjaman(id_transaksi)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. Tabel Pesan Chat Bantuan
CREATE TABLE pesan_chat (
    id_pesan          INT         NOT NULL AUTO_INCREMENT,
    nim               VARCHAR(15) NOT NULL,
    username_petugas  VARCHAR(50) NULL,
    pengirim          ENUM('mahasiswa', 'petugas') NOT NULL,
    isi_pesan         TEXT        NOT NULL,
    waktu_kirim       DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_baca       ENUM('terkirim', 'dibaca') NOT NULL DEFAULT 'terkirim',
    PRIMARY KEY (id_pesan),
    INDEX idx_chat_nim_waktu (nim, waktu_kirim),
    CONSTRAINT fk_chat_anggota
        FOREIGN KEY (nim) REFERENCES anggota(nim)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_chat_petugas
        FOREIGN KEY (username_petugas) REFERENCES staff_users(username)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;
