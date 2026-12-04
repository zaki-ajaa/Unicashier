CREATE DATABASE IF NOT EXISTS unicashier;
USE unicashier;

-- UniCashier Systems - Database Final Draft
-- Versi TiDB Cloud: tanpa function, trigger, dan view (logikanya ada di PHP).
-- Catatan: jalankan pada database kosong. Uji dahulu di lingkungan development.


SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE usaha (
  id_usaha BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_usaha VARCHAR(150) NOT NULL,
  email VARCHAR(150) NULL,
  telepon VARCHAR(30) NULL,
  alamat TEXT NULL,
  mata_uang CHAR(3) NOT NULL DEFAULT 'IDR',
  status ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diubah_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE cabang (
  id_cabang BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usaha BIGINT UNSIGNED NOT NULL,
  kode_cabang VARCHAR(30) NOT NULL,
  nama_cabang VARCHAR(120) NOT NULL,
  alamat TEXT NULL,
  telepon VARCHAR(30) NULL,
  status ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_cabang_kode (id_usaha,kode_cabang),
  CONSTRAINT fk_cabang_usaha FOREIGN KEY (id_usaha) REFERENCES usaha(id_usaha)
) ENGINE=InnoDB;

CREATE TABLE pengguna (
  id_pengguna BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_lengkap VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL,
  kata_sandi VARCHAR(255) NOT NULL COMMENT 'Simpan hash password, bukan password asli',
  telepon VARCHAR(30) NULL,
  status ENUM('aktif','nonaktif','terkunci') NOT NULL DEFAULT 'aktif',
  terakhir_login DATETIME NULL,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diubah_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_pengguna_email (email)
) ENGINE=InnoDB;

CREATE TABLE peran (
  id_peran SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  kode_peran VARCHAR(30) NOT NULL UNIQUE,
  nama_peran VARCHAR(60) NOT NULL,
  keterangan VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE anggota_usaha (
  id_anggota BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usaha BIGINT UNSIGNED NOT NULL,
  id_pengguna BIGINT UNSIGNED NOT NULL,
  id_peran SMALLINT UNSIGNED NOT NULL,
  status ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  bergabung_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_anggota_usaha (id_usaha,id_pengguna),
  CONSTRAINT fk_anggota_usaha FOREIGN KEY (id_usaha) REFERENCES usaha(id_usaha),
  CONSTRAINT fk_anggota_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna),
  CONSTRAINT fk_anggota_peran FOREIGN KEY (id_peran) REFERENCES peran(id_peran)
) ENGINE=InnoDB;


CREATE TABLE kategori (
  id_kategori BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usaha BIGINT UNSIGNED NOT NULL,
  nama_kategori VARCHAR(100) NOT NULL,
  warna VARCHAR(20) NULL,
  status ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  UNIQUE KEY uq_kategori_nama (id_usaha,nama_kategori),
  CONSTRAINT fk_kategori_usaha FOREIGN KEY (id_usaha) REFERENCES usaha(id_usaha)
) ENGINE=InnoDB;

CREATE TABLE produk (
  id_produk BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usaha BIGINT UNSIGNED NOT NULL,
  id_kategori BIGINT UNSIGNED NULL,
  sku VARCHAR(60) NULL,
  barcode VARCHAR(100) NULL,
  nama_produk VARCHAR(160) NOT NULL,
  deskripsi TEXT NULL,
  harga_jual DECIMAL(15,2) NOT NULL DEFAULT 0,
  harga_modal DECIMAL(15,2) NOT NULL DEFAULT 0,
  pakai_stok BOOLEAN NOT NULL DEFAULT TRUE,
  stok_minimum DECIMAL(15,3) NOT NULL DEFAULT 0,
  satuan VARCHAR(30) NOT NULL DEFAULT 'pcs',
  kode_visual VARCHAR(30) NULL,
  status ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diubah_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_produk_sku (id_usaha,sku),
  UNIQUE KEY uq_produk_barcode (id_usaha,barcode),
  KEY idx_produk_nama (id_usaha,nama_produk),
  CONSTRAINT fk_produk_usaha FOREIGN KEY (id_usaha) REFERENCES usaha(id_usaha),
  CONSTRAINT fk_produk_kategori FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori),
  CONSTRAINT chk_produk_harga CHECK (harga_jual >= 0 AND harga_modal >= 0 AND stok_minimum >= 0)
) ENGINE=InnoDB;


CREATE TABLE stok_cabang (
  id_stok BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_cabang BIGINT UNSIGNED NOT NULL,
  id_produk BIGINT UNSIGNED NOT NULL,
  jumlah_stok DECIMAL(15,3) NOT NULL DEFAULT 0,
  diubah_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_stok_cabang_produk (id_cabang,id_produk),
  CONSTRAINT fk_stok_cabang FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang),
  CONSTRAINT fk_stok_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  CONSTRAINT chk_jumlah_stok CHECK (jumlah_stok >= 0)
) ENGINE=InnoDB;

CREATE TABLE shift_kasir (
  id_shift BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_cabang BIGINT UNSIGNED NOT NULL,
  id_pengguna BIGINT UNSIGNED NOT NULL,
  waktu_buka DATETIME NOT NULL,
  waktu_tutup DATETIME NULL,
  kas_awal DECIMAL(15,2) NOT NULL DEFAULT 0,
  kas_diharapkan DECIMAL(15,2) NULL,
  kas_fisik DECIMAL(15,2) NULL,
  selisih_kas DECIMAL(15,2) NULL,
  total_non_tunai DECIMAL(15,2) NULL,
  catatan_buka TEXT NULL,
  catatan_tutup TEXT NULL,
  status ENUM('terbuka','ditutup') NOT NULL DEFAULT 'terbuka',
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_shift_cabang_status (id_cabang,status),
  KEY idx_shift_pengguna (id_pengguna,waktu_buka),
  CONSTRAINT fk_shift_cabang FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang),
  CONSTRAINT fk_shift_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna),
  CONSTRAINT chk_shift_kas CHECK (kas_awal >= 0)
) ENGINE=InnoDB;

CREATE TABLE transaksi (
  id_transaksi BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nomor_transaksi VARCHAR(40) NOT NULL,
  id_usaha BIGINT UNSIGNED NOT NULL,
  id_cabang BIGINT UNSIGNED NOT NULL,
  id_shift BIGINT UNSIGNED NULL,
  id_pengguna BIGINT UNSIGNED NOT NULL COMMENT 'Kasir yang membuat transaksi',
  nama_pemesan VARCHAR(60) NULL COMMENT 'Penanda pesanan yang diketik saat memesan (opsional); bukan akun',
  waktu_transaksi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  subtotal DECIMAL(15,2) NOT NULL DEFAULT 0,
  tipe_diskon ENUM('persen','nominal') NOT NULL DEFAULT 'nominal',
  nilai_diskon DECIMAL(15,2) NOT NULL DEFAULT 0 COMMENT 'Persentase 0-100 atau nominal rupiah',
  total_diskon DECIMAL(15,2) NOT NULL DEFAULT 0,
  pajak DECIMAL(15,2) NOT NULL DEFAULT 0,
  biaya_tambahan DECIMAL(15,2) NOT NULL DEFAULT 0,
  total_akhir DECIMAL(15,2) NOT NULL DEFAULT 0,
  status ENUM('Menunggu','Selesai','Refund','Dibatalkan') NOT NULL DEFAULT 'Menunggu',
  catatan TEXT NULL,
  alasan_pembatalan TEXT NULL,
  metode_rencana ENUM('Tunai','QRIS','Transfer','Kartu') NULL COMMENT 'Metode yang dipilih; pembayaran dikonfirmasi kasir secara manual di luar sistem',
  sumber ENUM('kasir','layar_pelanggan') NOT NULL DEFAULT 'kasir',
  nomor_antrean VARCHAR(20) NULL COMMENT 'Nomor pesanan singkat untuk pelanggan (mis. A001)',
  kunci_idempotensi VARCHAR(64) NULL COMMENT 'Mencegah transaksi ganda saat submit diulang',
  dikonfirmasi_pada DATETIME NULL,
  id_pengguna_konfirmasi BIGINT UNSIGNED NULL,
  dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_transaksi_nomor (id_cabang,nomor_transaksi),
  UNIQUE KEY uq_transaksi_idem (id_cabang,kunci_idempotensi),
  KEY idx_transaksi_tanggal (id_cabang,waktu_transaksi),
  KEY idx_transaksi_status (id_cabang,status),
  KEY idx_transaksi_pengguna (id_pengguna,waktu_transaksi),
  CONSTRAINT fk_transaksi_usaha FOREIGN KEY (id_usaha) REFERENCES usaha(id_usaha),
  CONSTRAINT fk_transaksi_cabang FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang),
  CONSTRAINT fk_transaksi_shift FOREIGN KEY (id_shift) REFERENCES shift_kasir(id_shift),
  CONSTRAINT fk_transaksi_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna),
  CONSTRAINT fk_transaksi_konfirmasi FOREIGN KEY (id_pengguna_konfirmasi) REFERENCES pengguna(id_pengguna),
  CONSTRAINT chk_transaksi_nominal CHECK (subtotal >= 0 AND nilai_diskon >= 0 AND total_diskon >= 0 AND total_akhir >= 0)
) ENGINE=InnoDB;

CREATE TABLE detail_transaksi (
  id_detail BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_transaksi BIGINT UNSIGNED NOT NULL,
  id_produk BIGINT UNSIGNED NOT NULL,
  nama_produk_snapshot VARCHAR(160) NOT NULL,
  sku_snapshot VARCHAR(60) NULL,
  jumlah DECIMAL(15,3) NOT NULL,
  harga_satuan DECIMAL(15,2) NOT NULL,
  harga_modal_snapshot DECIMAL(15,2) NOT NULL DEFAULT 0,
  tipe_diskon ENUM('persen','nominal') NOT NULL DEFAULT 'nominal',
  nilai_diskon DECIMAL(15,2) NOT NULL DEFAULT 0,
  total_diskon DECIMAL(15,2) NOT NULL DEFAULT 0,
  subtotal_baris DECIMAL(15,2) NOT NULL,
  total_baris DECIMAL(15,2) NOT NULL,
  CONSTRAINT fk_detail_transaksi FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi),
  CONSTRAINT fk_detail_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  KEY idx_detail_produk (id_produk),
  CONSTRAINT chk_detail_jumlah CHECK (jumlah > 0 AND harga_satuan >= 0 AND harga_modal_snapshot >= 0)
) ENGINE=InnoDB;

CREATE TABLE pembayaran (
  id_pembayaran BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_transaksi BIGINT UNSIGNED NOT NULL,
  metode ENUM('Tunai','QRIS','Transfer','Kartu') NOT NULL,
  jumlah_dialokasikan DECIMAL(15,2) NOT NULL,
  jumlah_diterima DECIMAL(15,2) NOT NULL DEFAULT 0,
  kembalian DECIMAL(15,2) NOT NULL DEFAULT 0,
  referensi VARCHAR(120) NULL,
  status ENUM('berhasil','menunggu','gagal','dikembalikan') NOT NULL DEFAULT 'berhasil',
  dibayar_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_shift BIGINT UNSIGNED NULL COMMENT 'Shift kasir yang mengonfirmasi/menerima pembayaran',
  CONSTRAINT fk_pembayaran_transaksi FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi),
  CONSTRAINT fk_pembayaran_shift FOREIGN KEY (id_shift) REFERENCES shift_kasir(id_shift),
  KEY idx_pembayaran_metode (metode,dibayar_pada),
  CONSTRAINT chk_pembayaran CHECK (jumlah_dialokasikan >= 0 AND jumlah_diterima >= 0 AND kembalian >= 0)
) ENGINE=InnoDB;

CREATE TABLE riwayat_status_transaksi (
  id_riwayat BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_transaksi BIGINT UNSIGNED NOT NULL,
  status_sebelumnya VARCHAR(20) NULL,
  status_baru VARCHAR(20) NOT NULL,
  id_pengguna BIGINT UNSIGNED NULL,
  alasan TEXT NULL,
  waktu_perubahan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_status_transaksi FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi),
  CONSTRAINT fk_status_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna),
  KEY idx_status_waktu (id_transaksi,waktu_perubahan)
) ENGINE=InnoDB;

CREATE TABLE riwayat_stok (
  id_riwayat_stok BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_cabang BIGINT UNSIGNED NOT NULL,
  id_produk BIGINT UNSIGNED NOT NULL,
  id_pengguna BIGINT UNSIGNED NULL,
  tipe ENUM('masuk','keluar','penyesuaian','penjualan','void','refund') NOT NULL,
  jumlah_perubahan DECIMAL(15,3) NOT NULL,
  stok_sebelum DECIMAL(15,3) NOT NULL,
  stok_sesudah DECIMAL(15,3) NOT NULL,
  referensi_tipe VARCHAR(30) NULL,
  referensi_id BIGINT UNSIGNED NULL,
  catatan TEXT NULL,
  dibuat_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_riwayat_stok_cabang FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang),
  CONSTRAINT fk_riwayat_stok_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  CONSTRAINT fk_riwayat_stok_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna),
  KEY idx_riwayat_stok_produk (id_cabang,id_produk,dibuat_pada)
) ENGINE=InnoDB;



CREATE TABLE detail_closing (
  id_detail_closing BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_shift BIGINT UNSIGNED NOT NULL,
  nominal_uang DECIMAL(15,2) NOT NULL,
  jumlah_lembar INT UNSIGNED NOT NULL,
  total DECIMAL(15,2) NOT NULL,
  CONSTRAINT fk_closing_shift FOREIGN KEY (id_shift) REFERENCES shift_kasir(id_shift),
  UNIQUE KEY uq_closing_nominal (id_shift,nominal_uang)
) ENGINE=InnoDB;


CREATE TABLE log_aktivitas (
  id_log BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usaha BIGINT UNSIGNED NOT NULL,
  id_cabang BIGINT UNSIGNED NULL,
  id_pengguna BIGINT UNSIGNED NULL,
  aktivitas VARCHAR(100) NOT NULL,
  entitas VARCHAR(60) NULL,
  id_entitas BIGINT UNSIGNED NULL,
  detail JSON NULL,
  alamat_ip VARCHAR(45) NULL,
  dibuat_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_log_usaha FOREIGN KEY (id_usaha) REFERENCES usaha(id_usaha),
  CONSTRAINT fk_log_cabang FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang),
  CONSTRAINT fk_log_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna),
  KEY idx_log_waktu (id_usaha,dibuat_pada)
) ENGINE=InnoDB;

-- Penomoran harian per cabang (nomor transaksi & nomor antrean). Atomik lewat INSERT ... ON DUPLICATE KEY.
CREATE TABLE penomoran (
  id_cabang BIGINT UNSIGNED NOT NULL,
  jenis VARCHAR(20) NOT NULL,
  tanggal DATE NOT NULL,
  terakhir INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id_cabang,jenis,tanggal),
  CONSTRAINT fk_penomoran_cabang FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- Peran dasar aplikasi
INSERT INTO peran (kode_peran,nama_peran,keterangan) VALUES
('OWNER','Owner','Pemilik usaha; dashboard, statistik, laporan, dan pengelolaan seluruh cabang'),
('ADMIN','Admin','Pengguna operasional yang menjalankan kasir dan mengelola transaksi sesuai hak akses');

-- Penyimpanan sesi login
CREATE TABLE app_sesi (
  id_sesi VARCHAR(128) PRIMARY KEY,
  data TEXT NOT NULL,
  diubah BIGINT NOT NULL,
  KEY idx_sesi_diubah (diubah)
);
