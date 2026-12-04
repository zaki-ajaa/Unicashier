-- UniCashier — data demo (HANYA untuk development/testing; jalankan sekali pada database baru)
-- Versi TiDB: jalankan setelah 01_schema.sql.
-- Akun demo bisa login (hash bcrypt): owner@unicashier.test / owner123; admin@, dina@, raka@unicashier.test / kasir123.
-- GANTI kata sandi ini sebelum dipakai di luar uji lokal.
SET NAMES utf8mb4;
USE unicashier;

INSERT INTO usaha (id_usaha,nama_usaha,email,telepon,alamat,mata_uang,status)
SELECT 1,'Ruang Usaha Demo','demo@unicashier.local','081200000000','Jl. Contoh No. 10, Indonesia','IDR','aktif'
WHERE NOT EXISTS (SELECT 1 FROM usaha WHERE id_usaha=1);

INSERT INTO cabang (id_cabang,id_usaha,kode_cabang,nama_cabang,alamat,status)
SELECT 1,1,'UTAMA','Cabang Utama','Lokasi uji coba','aktif'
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

-- Stok awal (tanpa trigger, baris stok dibuat langsung)
INSERT IGNORE INTO stok_cabang (id_cabang,id_produk,jumlah_stok)
SELECT 1,id_produk,CASE sku WHEN '8991001' THEN 32 WHEN '8991002' THEN 24 WHEN '8991003' THEN 12 WHEN '8991004' THEN 18 WHEN '8991005' THEN 8 WHEN '8991006' THEN 50 WHEN '8991007' THEN 40 WHEN '8991008' THEN 9 WHEN '8991009' THEN 15 WHEN '8991010' THEN 20 ELSE 0 END FROM produk WHERE id_usaha=1;

INSERT INTO riwayat_stok (id_cabang,id_produk,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan)
SELECT sc.id_cabang,sc.id_produk,'masuk',sc.jumlah_stok,0,sc.jumlah_stok,'seed','Stok awal data demo'
FROM stok_cabang sc
WHERE sc.id_cabang=1 AND sc.jumlah_stok>0
  AND NOT EXISTS (SELECT 1 FROM riwayat_stok r WHERE r.id_cabang=sc.id_cabang AND r.id_produk=sc.id_produk);
