git branch-- Migrasi sekali jalan dari skema lama ke skema web yang sedang digunakan.
-- Database baru: tidak perlu file ini; gunakan 01, 02, dan 03.
USE unicashier;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;

-- Pertahankan nama pelanggan lama sebagai nama pemesan pada riwayat transaksi.
UPDATE transaksi t
JOIN pelanggan p ON p.id_pelanggan=t.id_pelanggan
SET t.nama_pemesan=p.nama_pelanggan
WHERE t.nama_pemesan IS NULL;

ALTER TABLE transaksi
  DROP FOREIGN KEY fk_transaksi_pelanggan,
  DROP COLUMN id_pelanggan;
DROP TABLE IF EXISTS pelanggan;

-- Hapus kolom meja dari modul kafe yang belum digunakan.
ALTER TABLE transaksi
  DROP FOREIGN KEY fk_transaksi_meja,
  DROP INDEX idx_transaksi_meja,
  DROP COLUMN tipe_pesanan,
  DROP COLUMN id_meja,
  DROP COLUMN catatan_pesanan;

-- Hapus tabel pendukung yang belum dipakai; urutan mengikuti dependensi FK.
DROP TABLE IF EXISTS detail_varian_transaksi;
DROP TABLE IF EXISTS antrean_dapur;
DROP TABLE IF EXISTS koneksi_layar;
DROP TABLE IF EXISTS opsi_varian_produk;
DROP TABLE IF EXISTS grup_varian_produk;
DROP TABLE IF EXISTS meja;
DROP TABLE IF EXISTS sesi_kasir;
DROP TABLE IF EXISTS pengeluaran;
DROP TABLE IF EXISTS kategori_pengeluaran;
DROP TABLE IF EXISTS pengaturan_usaha;
DROP TABLE IF EXISTS akses_cabang;

SET FOREIGN_KEY_CHECKS=1;
