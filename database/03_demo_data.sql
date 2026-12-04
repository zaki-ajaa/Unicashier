-- UniCashier — data demo (HANYA untuk development/testing; jalankan sekali pada database baru)
-- Jalankan setelah 01_unicashier_schema.sql dan 02_modul_layar_dan_kafe.sql.
-- Akun demo bisa login (hash bcrypt): owner@unicashier.test / owner123; admin@, dina@, raka@unicashier.test / kasir123.
-- GANTI kata sandi ini sebelum dipakai di luar uji lokal.
USE unicashier;
SET NAMES utf8mb4;

INSERT INTO usaha (nama_usaha,email,telepon,alamat,mata_uang,status)
SELECT 'Ruang Usaha Demo','demo@unicashier.local','081200000000','Jl. Contoh No. 10, Indonesia','IDR','aktif'
WHERE NOT EXISTS (SELECT 1 FROM usaha WHERE id_usaha=1);

INSERT INTO cabang (id_usaha,kode_cabang,nama_cabang,alamat,status)
SELECT 1,'UTAMA','Cabang Utama','Lokasi uji coba','aktif'
WHERE NOT EXISTS (SELECT 1 FROM cabang WHERE id_cabang=1);

-- Pengguna internal (Owner + Admin/Kasir). Tidak ada akun pelanggan.
INSERT IGNORE INTO pengguna (nama_lengkap,email,kata_sandi,status) VALUES
('Owner Demo','owner@unicashier.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','aktif'),
('Admin Operasional','admin@unicashier.test','$2y$10$KsKK2qUz.2q5QulN7sciyeiL.whxuiaw7mqRiNlOU2UXuBYEP3pWK','aktif'),
('Dina Putri','dina@unicashier.test','$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq','aktif'),
('Raka Pratama','raka@unicashier.test','$2y$10$Y5iK1YvrTEPCPCBkfzTTh.et/I.UoE0gQCnCkoJy01uEivTLofoce','aktif');

INSERT IGNORE INTO anggota_usaha (id_usaha,id_pengguna,id_peran)
SELECT 1,u.id_pengguna,(SELECT id_peran FROM peran WHERE kode_peran=IF(u.email='owner@unicashier.test','OWNER','ADMIN'))
FROM pengguna u WHERE u.email IN ('owner@unicashier.test','admin@unicashier.test','dina@unicashier.test','raka@unicashier.test');

-- Kategori
INSERT IGNORE INTO kategori (id_usaha,nama_kategori,warna,status) VALUES
(1,'Minuman','#6A5ACD','aktif'),(1,'Makanan','#D9954A','aktif'),(1,'Merchandise','#2D2B55','aktif');

-- Produk (sama dengan katalog prototype). SKU unik per usaha, jadi aman bila dijalankan ulang.
INSERT IGNORE INTO produk (id_usaha,id_kategori,sku,nama_produk,harga_jual,harga_modal,pakai_stok,stok_minimum,satuan,kode_visual,status) VALUES
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Minuman'),'8991001','Kopi Susu Gula Aren',18000,7000,1,10,'gelas','KS','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Minuman'),'8991002','Americano',15000,4500,1,10,'gelas','AM','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Makanan'),'8991003','Croissant Butter',22000,11000,1,10,'pcs','CB','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Makanan'),'8991004','Roti Cokelat',12000,6000,1,10,'pcs','RC','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Merchandise'),'8991005','Tumbler UniCashier',65000,38000,1,5,'pcs','TU','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Minuman'),'8991006','Air Mineral',7000,2500,1,10,'botol','AR','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Minuman'),'8991007','Es Teh Lemon',12000,3500,1,10,'gelas','ET','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Makanan'),'8991008','Nasi Ayam Sambal',28000,14000,1,10,'porsi','NA','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Merchandise'),'8991009','Totebag Kampus',45000,24000,1,5,'pcs','TB','aktif'),
(1,(SELECT id_kategori FROM kategori WHERE id_usaha=1 AND nama_kategori='Makanan'),'8991010','Brownies Slice',16000,7000,1,10,'pcs','BS','aktif');

-- Stok awal (dicatat di riwayat_stok sebagai 'masuk'). Hanya diterapkan pada produk yang belum punya riwayat stok.
CREATE TEMPORARY TABLE seed_stok (sku VARCHAR(60) PRIMARY KEY, qty DECIMAL(15,3) NOT NULL);
INSERT INTO seed_stok VALUES ('8991001',32),('8991002',24),('8991003',12),('8991004',18),('8991005',8),
 ('8991006',50),('8991007',40),('8991008',9),('8991009',15),('8991010',20);

INSERT INTO riwayat_stok (id_cabang,id_produk,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan)
SELECT sc.id_cabang,sc.id_produk,'masuk',ss.qty,0,ss.qty,'seed','Stok awal data demo'
FROM stok_cabang sc JOIN produk p ON p.id_produk=sc.id_produk AND p.id_usaha=1
JOIN seed_stok ss ON ss.sku=p.sku
WHERE sc.id_cabang=1 AND sc.jumlah_stok=0
  AND NOT EXISTS (SELECT 1 FROM riwayat_stok rs WHERE rs.id_cabang=sc.id_cabang AND rs.id_produk=sc.id_produk);

UPDATE stok_cabang sc JOIN produk p ON p.id_produk=sc.id_produk AND p.id_usaha=1
JOIN seed_stok ss ON ss.sku=p.sku
SET sc.jumlah_stok=ss.qty
WHERE sc.id_cabang=1 AND sc.jumlah_stok=0
  AND EXISTS (SELECT 1 FROM riwayat_stok rs WHERE rs.id_cabang=sc.id_cabang AND rs.id_produk=sc.id_produk AND rs.catatan='Stok awal data demo');
DROP TEMPORARY TABLE seed_stok;
