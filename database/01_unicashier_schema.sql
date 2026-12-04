-- UniCashier Systems - Database Final Draft
-- Target: MySQL 8.0.21+ atau MariaDB 10.4+ (XAMPP) / InnoDB / utf8mb4
-- Catatan: jalankan pada database kosong. Uji dahulu di lingkungan development.

CREATE DATABASE IF NOT EXISTS unicashier
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE unicashier;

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

DELIMITER $$

-- FUNCTION: jumlah pembayaran berhasil yang dialokasikan ke sebuah transaksi
CREATE FUNCTION fn_total_pembayaran(p_id_transaksi BIGINT UNSIGNED)
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(15,2) DEFAULT 0;
  SELECT COALESCE(SUM(jumlah_dialokasikan),0) INTO v_total
  FROM pembayaran WHERE id_transaksi=p_id_transaksi AND status='berhasil';
  RETURN v_total;
END$$

CREATE FUNCTION fn_kembalian(p_diterima DECIMAL(15,2), p_tagihan DECIMAL(15,2))
RETURNS DECIMAL(15,2)
DETERMINISTIC
NO SQL
BEGIN
  RETURN GREATEST(COALESCE(p_diterima,0)-COALESCE(p_tagihan,0),0);
END$$

CREATE FUNCTION fn_total_hpp(p_id_transaksi BIGINT UNSIGNED)
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(15,2) DEFAULT 0;
  SELECT COALESCE(SUM(jumlah*harga_modal_snapshot),0) INTO v_total
  FROM detail_transaksi WHERE id_transaksi=p_id_transaksi;
  RETURN v_total;
END$$

CREATE FUNCTION fn_laba_kotor(p_id_transaksi BIGINT UNSIGNED)
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(15,2) DEFAULT 0;
  DECLARE v_hpp DECIMAL(15,2) DEFAULT 0;
  SELECT COALESCE(total_akhir,0) INTO v_total FROM transaksi WHERE id_transaksi=p_id_transaksi;
  SET v_hpp=fn_total_hpp(p_id_transaksi);
  RETURN v_total-v_hpp;
END$$

CREATE FUNCTION fn_saldo_kas_shift(p_id_shift BIGINT UNSIGNED)
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
  DECLARE v_awal DECIMAL(15,2) DEFAULT 0;
  DECLARE v_masuk DECIMAL(15,2) DEFAULT 0;
  SELECT kas_awal INTO v_awal FROM shift_kasir WHERE id_shift=p_id_shift;
  SELECT COALESCE(SUM(p.jumlah_dialokasikan),0) INTO v_masuk
  FROM pembayaran p JOIN transaksi t ON t.id_transaksi=p.id_transaksi
  WHERE p.id_shift=p_id_shift AND p.metode='Tunai' AND p.status='berhasil' AND t.status='Selesai';
  RETURN v_awal+v_masuk;
END$$

-- TRIGGER: siapkan baris stok untuk setiap kombinasi cabang-produk baru.
CREATE TRIGGER trg_cabang_ai
AFTER INSERT ON cabang
FOR EACH ROW
BEGIN
  INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok)
  SELECT NEW.id_cabang,p.id_produk,0 FROM produk p WHERE p.id_usaha=NEW.id_usaha;
END$$

CREATE TRIGGER trg_produk_ai
AFTER INSERT ON produk
FOR EACH ROW
BEGIN
  INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok)
  SELECT c.id_cabang,NEW.id_produk,0 FROM cabang c WHERE c.id_usaha=NEW.id_usaha;
END$$

-- TRIGGER: validasi dan pengurangan stok otomatis ketika detail penjualan dibuat.
-- Prosedur penjualan memanggil INSERT detail; aplikasi tidak boleh mengurangi stok lagi.
CREATE TRIGGER trg_detail_transaksi_ai
AFTER INSERT ON detail_transaksi
FOR EACH ROW
BEGIN
  DECLARE v_cabang BIGINT UNSIGNED;
  DECLARE v_pakai BOOLEAN DEFAULT TRUE;
  DECLARE v_stok DECIMAL(15,3) DEFAULT 0;
  SELECT id_cabang INTO v_cabang FROM transaksi WHERE id_transaksi=NEW.id_transaksi;
  SELECT pakai_stok INTO v_pakai FROM produk WHERE id_produk=NEW.id_produk;
  IF v_pakai=TRUE THEN
    SELECT jumlah_stok INTO v_stok FROM stok_cabang
      WHERE id_cabang=v_cabang AND id_produk=NEW.id_produk FOR UPDATE;
    IF v_stok < NEW.jumlah THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Stok tidak mencukupi pada cabang transaksi';
    END IF;
    UPDATE stok_cabang SET jumlah_stok=jumlah_stok-NEW.jumlah
      WHERE id_cabang=v_cabang AND id_produk=NEW.id_produk;
    INSERT INTO riwayat_stok(id_cabang,id_produk,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan)
    VALUES(v_cabang,NEW.id_produk,'penjualan',-NEW.jumlah,v_stok,v_stok-NEW.jumlah,'transaksi',NEW.id_transaksi,'Pengurangan stok dari penjualan');
  END IF;
END$$

-- Detail transaksi adalah snapshot historis; tidak boleh diedit setelah dibuat.
CREATE TRIGGER trg_detail_transaksi_bu
BEFORE UPDATE ON detail_transaksi
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Detail transaksi bersifat historis dan tidak dapat diubah';
END$$

CREATE TRIGGER trg_transaksi_status_au
AFTER UPDATE ON transaksi
FOR EACH ROW
BEGIN
  IF OLD.status <> NEW.status THEN
    INSERT INTO riwayat_status_transaksi(id_transaksi,status_sebelumnya,status_baru,id_pengguna,alasan)
    VALUES(NEW.id_transaksi,OLD.status,NEW.status,@uc_user_id,NEW.alasan_pembatalan);
  END IF;
END$$

CREATE TRIGGER trg_pembayaran_bi
BEFORE INSERT ON pembayaran
FOR EACH ROW
BEGIN
  DECLARE v_total DECIMAL(15,2) DEFAULT 0;
  SELECT total_akhir INTO v_total FROM transaksi WHERE id_transaksi=NEW.id_transaksi;
  IF NEW.jumlah_dialokasikan < 0 OR NEW.jumlah_diterima < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Nominal pembayaran tidak valid';
  END IF;
  IF NEW.metode <> 'Tunai' AND NEW.kembalian > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Kembalian hanya berlaku untuk pembayaran tunai';
  END IF;
END$$

-- CATATAN (ADR-010): prosedur tersimpan sp_buat_transaksi, sp_penyesuaian_stok, sp_buka_shift,
-- sp_tutup_shift dan sp_ubah_status_transaksi dihapus. Logika transaksi kini ada di layanan PHP
-- (api/lib/*.php) memakai PDO transaction + SELECT ... FOR UPDATE, agar portabel ke MariaDB bawaan XAMPP
-- (yang tidak punya JSON_TABLE) dan mudah diuji. Pengurangan stok tetap HANYA lewat trigger
-- trg_detail_transaksi_ai; pengembalian stok (batal/void/refund) dilakukan layanan PHP satu kali.

DELIMITER ;

-- View ringkas untuk laporan penjualan per cabang/hari.
CREATE OR REPLACE VIEW v_ringkasan_penjualan_harian AS
SELECT t.id_usaha,t.id_cabang,DATE(t.waktu_transaksi) AS tanggal,
       COUNT(*) AS jumlah_transaksi,SUM(t.subtotal) AS subtotal,
       SUM(t.total_diskon) AS total_diskon,SUM(t.total_akhir) AS omzet,
       SUM(fn_total_hpp(t.id_transaksi)) AS total_hpp,
       SUM(fn_laba_kotor(t.id_transaksi)) AS laba_kotor
FROM transaksi t WHERE t.status='Selesai'
GROUP BY t.id_usaha,t.id_cabang,DATE(t.waktu_transaksi);

-- Contoh format pemanggilan prosedur (jalankan setelah data usaha/cabang/pengguna/produk dibuat):
-- SET @id_transaksi = NULL;
-- CALL sp_buat_transaksi('TRX-000001',1,1,1,1,NULL,'persen',10,
--   JSON_ARRAY(JSON_OBJECT('id_produk',1,'jumlah',2)),
--   JSON_ARRAY(JSON_OBJECT('metode','Tunai','jumlah',32400,'diterima',35000)), @id_transaksi);
-- SELECT @id_transaksi;
