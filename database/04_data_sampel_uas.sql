-- =====================================================================
-- UniCashier — DATA SAMPEL UAS (Sistem Basis Data)
-- Jalankan SETELAH 01_unicashier_schema.sql (database: unicashier).
-- PERINGATAN: skrip ini MENGOSONGKAN SEMUA TABEL lalu mengisi ulang data sampel.
--             Jangan dijalankan pada database yang berisi data yang ingin dipertahankan.
-- Isi: 15 usaha, 17 cabang, 22 pengguna, 15 peran, 22 keanggotaan, 15 kategori,
--      22 produk, stok 3 cabang, 20 shift, 30 transaksi + detail + pembayaran,
--      riwayat stok/status, detail closing, log aktivitas, dan penomoran.
-- Akun login: owner@unicashier.test / owner123 (Owner); dina@, raka@, admin@, fajar@,
--             salsabila@, bima@unicashier.test / kasir123 (Admin/Kasir).
--             Pemilik usaha lain (nama.belakang@contoh.test) memakai owner123.
-- Data bersifat fiktif. Stok dan riwayat dibuat lewat trigger asli (trg_detail_transaksi_ai,
-- trg_transaksi_status_au) agar konsisten dengan aturan basis data.
-- =====================================================================
USE unicashier;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE log_aktivitas; TRUNCATE TABLE detail_closing; TRUNCATE TABLE riwayat_status_transaksi;
TRUNCATE TABLE pembayaran; TRUNCATE TABLE detail_transaksi; TRUNCATE TABLE transaksi; TRUNCATE TABLE riwayat_stok;
TRUNCATE TABLE stok_cabang; TRUNCATE TABLE shift_kasir; TRUNCATE TABLE penomoran; TRUNCATE TABLE produk; TRUNCATE TABLE kategori;
TRUNCATE TABLE anggota_usaha; TRUNCATE TABLE pengguna; TRUNCATE TABLE peran; TRUNCATE TABLE cabang; TRUNCATE TABLE usaha;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. USAHA
INSERT INTO usaha (id_usaha,nama_usaha,email,telepon,alamat,mata_uang,status) VALUES
(1,'Ruang Usaha Demo','demo@unicashier.local','081200000000','Jl. Contoh No. 10, Bandar Lampung','IDR','aktif'),
(2,'Warung Makan Bu Tini','warungmakanbutini@contoh.test','081203000000','Jl. Teuku Umar No. 5, Rajabasa, Bandar Lampung','IDR','aktif'),
(3,'Toko Sembako Berkah Jaya','tokosembakoberkahj@contoh.test','081203000137','Jl. Zainal Abidin Pagar Alam No. 8, Kedaton, Bandar Lampung','IDR','aktif'),
(4,'Apotek Sehat Sentosa','apoteksehatsentosa@contoh.test','081203000274','Jl. Ratu Dibalau No. 11, Teluk Betung, Bandar Lampung','IDR','aktif'),
(5,'Bengkel Motor Jaya Abadi','bengkelmotorjayaab@contoh.test','081203000411','Jl. Pramuka No. 14, Tanjung Karang, Bandar Lampung','IDR','aktif'),
(6,'Laundry Bersih Kilat','laundrybersihkilat@contoh.test','081203000548','Jl. Imam Bonjol No. 17, Way Halim, Bandar Lampung','IDR','aktif'),
(7,'Toko Bangunan Sumber Makmur','tokobangunansumber@contoh.test','081203000685','Jl. Antasari No. 20, Sukarame, Bandar Lampung','IDR','aktif'),
(8,'Salon Cantik Anggun','saloncantikanggun@contoh.test','081203000822','Jl. Kartini No. 23, Tanjung Senang, Bandar Lampung','IDR','aktif'),
(9,'Kedai Pempek Wong Kito','kedaipempekwongkit@contoh.test','081203000959','Jl. Teuku Umar No. 26, Panjang, Bandar Lampung','IDR','aktif'),
(10,'Toko Buku Cendekia','tokobukucendekia@contoh.test','081203001096','Jl. Zainal Abidin Pagar Alam No. 29, Labuhan Ratu, Bandar Lampung','IDR','aktif'),
(11,'Minimarket Kedaton Mart','minimarketkedatonm@contoh.test','081203001233','Jl. Ratu Dibalau No. 32, Kemiling, Bandar Lampung','IDR','aktif'),
(12,'Toko Kue Manis Legit','tokokuemanislegit@contoh.test','081203001370','Jl. Pramuka No. 35, Enggal, Bandar Lampung','IDR','aktif'),
(13,'Percetakan Rajabasa Digital','percetakanrajabasa@contoh.test','081203001507','Jl. Imam Bonjol No. 38, Sukabumi, Bandar Lampung','IDR','aktif'),
(14,'Warung Seblak Mang Ujang','warungseblakmanguj@contoh.test','081203001644','Jl. Antasari No. 41, Way Kandis, Bandar Lampung','IDR','nonaktif'),
(15,'Toko Pakaian Lampung Fashion','tokopakaianlampung@contoh.test','081203001781','Jl. Kartini No. 44, Langkapura, Bandar Lampung','IDR','aktif');
-- 2. CABANG (trigger trg_cabang_ai menyiapkan baris stok otomatis)
INSERT INTO cabang (id_cabang,id_usaha,kode_cabang,nama_cabang,alamat,telepon,status) VALUES
(1,1,'UTAMA','Cabang Utama','Jl. Contoh No. 10, Rajabasa','081200000001','aktif'),
(2,1,'KDT','Cabang Kedaton','Jl. Teuku Umar No. 45, Kedaton','081200000002','aktif'),
(3,1,'WHL','Cabang Way Halim','Jl. Sultan Agung No. 18, Way Halim','081200000003','aktif'),
(4,2,'PST','Cabang Pusat','Jl. Teuku Umar No. 5, Rajabasa, Bandar Lampung','081203000000','aktif'),
(5,3,'PST','Cabang Pusat','Jl. Zainal Abidin Pagar Alam No. 8, Kedaton, Bandar Lampung','081203000137','aktif'),
(6,4,'PST','Cabang Pusat','Jl. Ratu Dibalau No. 11, Teluk Betung, Bandar Lampung','081203000274','aktif'),
(7,5,'PST','Cabang Pusat','Jl. Pramuka No. 14, Tanjung Karang, Bandar Lampung','081203000411','aktif'),
(8,6,'PST','Cabang Pusat','Jl. Imam Bonjol No. 17, Way Halim, Bandar Lampung','081203000548','aktif'),
(9,7,'PST','Cabang Pusat','Jl. Antasari No. 20, Sukarame, Bandar Lampung','081203000685','aktif'),
(10,8,'PST','Cabang Pusat','Jl. Kartini No. 23, Tanjung Senang, Bandar Lampung','081203000822','aktif'),
(11,9,'PST','Cabang Pusat','Jl. Teuku Umar No. 26, Panjang, Bandar Lampung','081203000959','aktif'),
(12,10,'PST','Cabang Pusat','Jl. Zainal Abidin Pagar Alam No. 29, Labuhan Ratu, Bandar Lampung','081203001096','aktif'),
(13,11,'PST','Cabang Pusat','Jl. Ratu Dibalau No. 32, Kemiling, Bandar Lampung','081203001233','aktif'),
(14,12,'PST','Cabang Pusat','Jl. Pramuka No. 35, Enggal, Bandar Lampung','081203001370','aktif'),
(15,13,'PST','Cabang Pusat','Jl. Imam Bonjol No. 38, Sukabumi, Bandar Lampung','081203001507','aktif'),
(16,14,'PST','Cabang Pusat','Jl. Antasari No. 41, Way Kandis, Bandar Lampung','081203001644','nonaktif'),
(17,15,'PST','Cabang Pusat','Jl. Kartini No. 44, Langkapura, Bandar Lampung','081203001781','aktif');
-- 3. PERAN
INSERT INTO peran (id_peran,kode_peran,nama_peran,keterangan) VALUES
(1,'OWNER','Owner','Pemilik usaha; dashboard, statistik, laporan, dan pengelolaan seluruh cabang'),
(2,'ADMIN','Admin','Pengguna operasional yang menjalankan kasir dan mengelola transaksi sesuai hak akses'),
(3,'KASIR_SENIOR','Kasir Senior','Disiapkan untuk pengembangan: kasir dengan hak void terbatas'),
(4,'SUPERVISOR','Supervisor','Disiapkan untuk pengembangan: pengawas shift'),
(5,'MANAJER','Manajer Cabang','Disiapkan untuk pengembangan: mengelola satu cabang'),
(6,'GUDANG','Staf Gudang','Disiapkan untuk pengembangan: mengelola stok'),
(7,'AKUNTAN','Akuntan','Disiapkan untuk pengembangan: akses laporan keuangan'),
(8,'PEMBELI','Staf Pembelian','Disiapkan untuk pengembangan: pengadaan barang'),
(9,'AUDITOR','Auditor','Disiapkan untuk pengembangan: hanya melihat log dan laporan'),
(10,'MARKETING','Staf Pemasaran','Disiapkan untuk pengembangan: promosi dan diskon'),
(11,'BARISTA','Barista','Disiapkan untuk pengembangan: melihat antrean pesanan'),
(12,'PRAMUSAJI','Pramusaji','Disiapkan untuk pengembangan: mengantar pesanan'),
(13,'TRAINER','Pelatih Staf','Disiapkan untuk pengembangan: akun pelatihan'),
(14,'TAMU','Tamu Demo','Disiapkan untuk pengembangan: akun demonstrasi hanya-baca'),
(15,'ANALIS','Analis Data','Disiapkan untuk pengembangan: akses laporan agregasi');
-- 4. PENGGUNA (kata sandi = hash bcrypt)
INSERT INTO pengguna (id_pengguna,nama_lengkap,email,kata_sandi,telepon,status,terakhir_login) VALUES
(1,'Owner Demo','owner@unicashier.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','081301000211','aktif','2026-11-29 03:50:00'),
(2,'Admin Operasional','admin@unicashier.test','$2y$10$KsKK2qUz.2q5QulN7sciyeiL.whxuiaw7mqRiNlOU2UXuBYEP3pWK','081301000422','aktif','2026-11-29 00:50:00'),
(3,'Dina Putri','dina@unicashier.test','$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq','081301000633','aktif','2026-11-28 21:50:00'),
(4,'Raka Pratama','raka@unicashier.test','$2y$10$Y5iK1YvrTEPCPCBkfzTTh.et/I.UoE0gQCnCkoJy01uEivTLofoce','081301000844','aktif','2026-11-28 18:50:00'),
(5,'Fajar Nugroho','fajar@unicashier.test','$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq','081301001055','aktif','2026-11-28 15:50:00'),
(6,'Salsabila Putri','salsabila@unicashier.test','$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq','081301001266','aktif','2026-11-28 12:50:00'),
(7,'Bima Aditya','bima@unicashier.test','$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq','081301001477','aktif','2026-11-28 09:50:00'),
(8,'Citra Lestari','citra@unicashier.test','$2y$10$Ig5T6t6G9N1dk1kxEF3VaO9ggoKXx.z6nZcjaI/tM.Fc4hKR4cEiq','081301001688','nonaktif','2026-11-23 21:05:00'),
(9,'Siti Rahayu','siti.rahayu@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702000000','aktif','2026-11-28 03:50:00'),
(10,'Budi Santoso','budi.santoso@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702000313','aktif','2026-11-28 00:50:00'),
(11,'Agus Wijaya','agus.wijaya@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702000626','aktif','2026-11-27 21:50:00'),
(12,'Hendra Kusuma','hendra.kusuma@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702000939','aktif','2026-11-27 18:50:00'),
(13,'Maya Anggraini','maya.anggraini@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702001252','aktif','2026-11-27 15:50:00'),
(14,'Rizky Maulana','rizky.maulana@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702001565','aktif','2026-11-27 12:50:00'),
(15,'Dewi Lestari','dewi.lestari@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702001878','aktif','2026-11-27 09:50:00'),
(16,'Andi Prasetyo','andi.prasetyo@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702002191','aktif','2026-11-27 06:50:00'),
(17,'Lina Marlina','lina.marlina@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702002504','aktif','2026-11-27 03:50:00'),
(18,'Yusuf Hidayat','yusuf.hidayat@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702002817','aktif','2026-11-27 00:50:00'),
(19,'Nur Aisyah','nur.aisyah@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702003130','aktif','2026-11-26 21:50:00'),
(20,'Dedi Kurniawan','dedi.kurniawan@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702003443','terkunci','2026-11-26 18:50:00'),
(21,'Rina Susanti','rina.susanti@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702003756','aktif','2026-11-26 15:50:00'),
(22,'Joko Purnomo','joko.purnomo@contoh.test','$2y$10$d8VN2Uy3mN9SGW1LURcnO.WB0g8xgkDftuDQcHVvMU1XLwN/Aoo.C','085702004069','aktif','2026-11-26 12:50:00');
-- 5. ANGGOTA USAHA
INSERT INTO anggota_usaha (id_anggota,id_usaha,id_pengguna,id_peran,status,bergabung_pada) VALUES
(1,1,1,1,'aktif','2026-11-15 09:00:00'),
(2,1,2,2,'aktif','2026-11-15 09:00:00'),
(3,1,3,2,'aktif','2026-11-15 09:00:00'),
(4,1,4,2,'aktif','2026-11-15 09:00:00'),
(5,1,5,2,'aktif','2026-11-15 09:00:00'),
(6,1,6,2,'aktif','2026-11-15 09:00:00'),
(7,1,7,2,'aktif','2026-11-15 09:00:00'),
(8,1,8,2,'nonaktif','2026-11-15 09:00:00'),
(9,2,9,1,'aktif','2026-11-15 09:00:00'),
(10,3,10,1,'aktif','2026-11-15 09:00:00'),
(11,4,11,1,'aktif','2026-11-15 09:00:00'),
(12,5,12,1,'aktif','2026-11-15 09:00:00'),
(13,6,13,1,'aktif','2026-11-15 09:00:00'),
(14,7,14,1,'aktif','2026-11-15 09:00:00'),
(15,8,15,1,'aktif','2026-11-15 09:00:00'),
(16,9,16,1,'aktif','2026-11-15 09:00:00'),
(17,10,17,1,'aktif','2026-11-15 09:00:00'),
(18,11,18,1,'aktif','2026-11-15 09:00:00'),
(19,12,19,1,'aktif','2026-11-15 09:00:00'),
(20,13,20,1,'aktif','2026-11-15 09:00:00'),
(21,14,21,1,'aktif','2026-11-15 09:00:00'),
(22,15,22,1,'aktif','2026-11-15 09:00:00');
-- 6. KATEGORI
INSERT INTO kategori (id_kategori,id_usaha,nama_kategori,warna,status) VALUES
(1,1,'Minuman','#6A5ACD','aktif'),
(2,1,'Makanan','#D9954A','aktif'),
(3,1,'Merchandise','#2D2B55','aktif'),
(4,1,'Kopi','#8B5E3C','aktif'),
(5,1,'Non-Kopi','#4F9D69','aktif'),
(6,1,'Teh','#C2703D','aktif'),
(7,1,'Jus Buah','#E85D75','aktif'),
(8,1,'Makanan Berat','#B5473A','aktif'),
(9,1,'Camilan','#F4A62A','aktif'),
(10,1,'Roti dan Kue','#A678B9','aktif'),
(11,1,'Dessert','#D96AA7','aktif'),
(12,1,'Paket Hemat','#3B8EA5','aktif'),
(13,1,'Sarapan','#7A9E3E','aktif'),
(14,1,'Biji Kopi','#5C4033','aktif'),
(15,1,'Perlengkapan','#6B7280','nonaktif');
-- 7. PRODUK (trigger trg_produk_ai membuat baris stok_cabang untuk tiap cabang)
INSERT INTO produk (id_produk,id_usaha,id_kategori,sku,nama_produk,harga_jual,harga_modal,pakai_stok,stok_minimum,satuan,kode_visual,status) VALUES
(1,1,1,'8991001','Kopi Susu Gula Aren',18000,7000,1,10,'gelas','KS','aktif'),
(2,1,1,'8991002','Americano',15000,4500,1,10,'gelas','AM','aktif'),
(3,1,2,'8991003','Croissant Butter',22000,11000,1,10,'pcs','CB','aktif'),
(4,1,2,'8991004','Roti Cokelat',12000,6000,1,10,'pcs','RC','aktif'),
(5,1,3,'8991005','Tumbler UniCashier',65000,38000,1,5,'pcs','TU','aktif'),
(6,1,1,'8991006','Air Mineral',7000,2500,1,10,'botol','AR','aktif'),
(7,1,1,'8991007','Es Teh Lemon',12000,3500,1,10,'gelas','ET','aktif'),
(8,1,2,'8991008','Nasi Ayam Sambal',28000,14000,1,10,'porsi','NA','aktif'),
(9,1,3,'8991009','Totebag Kampus',45000,24000,1,5,'pcs','TB','aktif'),
(10,1,2,'8991010','Brownies Slice',16000,7000,1,10,'pcs','BS','aktif'),
(11,1,4,'8991011','Latte Panas',20000,6500,1,10,'gelas','LP','aktif'),
(12,1,4,'8991012','Cappuccino',20000,6000,1,10,'gelas','CP','aktif'),
(13,1,5,'8991013','Cokelat Dingin',19000,7500,1,10,'gelas','CD','aktif'),
(14,1,5,'8991014','Matcha Latte',22000,9000,1,10,'gelas','ML','aktif'),
(15,1,6,'8991015','Teh Tarik',14000,4000,1,10,'gelas','TT','aktif'),
(16,1,7,'8991016','Jus Alpukat',20000,9500,1,10,'gelas','JA','aktif'),
(17,1,9,'8991017','Kentang Goreng',18000,7000,1,10,'porsi','KG','aktif'),
(18,1,9,'8991018','Pisang Goreng Keju',15000,6000,1,10,'porsi','PG','aktif'),
(19,1,8,'8991019','Mie Goreng Spesial',25000,12000,1,10,'porsi','MG','aktif'),
(20,1,11,'8991020','Cheesecake Slice',26000,12500,1,15,'pcs','CS','aktif'),
(21,1,13,'8991021','Paket Sarapan Roti Telur',24000,11000,1,10,'paket','PS','aktif'),
(22,1,14,'8991022','Biji Kopi Robusta Lampung 250g',55000,32000,1,15,'bag','BK','aktif');
-- 8. SHIFT KASIR (nilai closing dihitung dari pembayaran tunai pada shift tersebut)
INSERT INTO shift_kasir (id_shift,id_cabang,id_pengguna,waktu_buka,waktu_tutup,kas_awal,kas_diharapkan,kas_fisik,selisih_kas,total_non_tunai,catatan_buka,catatan_tutup,status) VALUES
(1,1,3,'2026-11-23 07:00:00','2026-11-23 14:00:00',200000,200000,200000,0,78000,'Buka shift','Closing normal','ditutup'),
(2,1,8,'2026-11-23 14:00:00','2026-11-23 21:00:00',250000,342000,342000,0,102000,'Buka shift','Closing normal','ditutup'),
(3,1,4,'2026-11-24 07:00:00','2026-11-24 14:00:00',200000,200000,200000,0,0,'Buka shift','Closing normal','ditutup'),
(4,3,7,'2026-11-24 09:00:00','2026-11-24 17:00:00',150000,150000,152000,2000,145000,'Buka shift','Selisih kas +2000, sudah dihitung ulang','ditutup'),
(5,1,5,'2026-11-24 14:00:00','2026-11-24 21:00:00',250000,269000,267000,-2000,19000,'Buka shift','Selisih kas -2000, sudah dihitung ulang','ditutup'),
(6,1,3,'2026-11-25 07:00:00','2026-11-25 14:00:00',200000,200000,199000,-1000,215000,'Buka shift','Selisih kas -1000, sudah dihitung ulang','ditutup'),
(7,2,6,'2026-11-25 09:00:00','2026-11-25 17:00:00',150000,233000,233000,0,0,'Buka shift','Closing normal','ditutup'),
(8,1,4,'2026-11-25 14:00:00','2026-11-25 21:00:00',250000,250000,250000,0,96000,'Buka shift','Closing normal','ditutup'),
(9,1,5,'2026-11-26 07:00:00','2026-11-26 14:00:00',200000,334000,334000,0,0,'Buka shift','Closing normal','ditutup'),
(10,3,7,'2026-11-26 09:00:00','2026-11-26 17:00:00',150000,150000,150000,0,36000,'Buka shift','Closing normal','ditutup'),
(11,1,3,'2026-11-26 14:00:00','2026-11-26 21:00:00',250000,250000,250000,0,55000,'Buka shift','Closing normal','ditutup'),
(12,1,2,'2026-11-27 07:00:00','2026-11-27 14:00:00',200000,200000,200000,0,0,'Buka shift','Closing normal','ditutup'),
(13,2,6,'2026-11-27 09:00:00','2026-11-27 17:00:00',150000,171000,166000,-5000,21000,'Buka shift','Selisih kas -5000, sudah dihitung ulang','ditutup'),
(14,1,5,'2026-11-27 14:00:00','2026-11-27 21:00:00',250000,408000,408000,0,0,'Buka shift','Closing normal','ditutup'),
(15,1,4,'2026-11-28 07:00:00','2026-11-28 14:00:00',200000,244000,244000,0,65000,'Buka shift','Closing normal','ditutup'),
(16,3,7,'2026-11-28 09:00:00','2026-11-28 17:00:00',150000,150000,150000,0,26000,'Buka shift','Closing normal','ditutup'),
(17,1,3,'2026-11-28 14:00:00','2026-11-28 21:00:00',250000,301000,301000,0,0,'Buka shift','Closing normal','ditutup'),
(18,1,3,'2026-11-29 07:00:00','2026-11-29 14:00:00',200000,200000,200000,0,16000,'Buka shift','Closing normal','ditutup'),
(19,2,6,'2026-11-29 09:00:00','2026-11-29 17:00:00',150000,245000,245000,0,0,'Buka shift','Closing normal','ditutup'),
(20,1,3,'2026-11-29 14:00:00',NULL,250000,NULL,NULL,NULL,NULL,'Shift pagi/sore dibuka',NULL,'terbuka');
-- 9. DETAIL CLOSING (hitung fisik per pecahan uang)
INSERT INTO detail_closing (id_shift,nominal_uang,jumlah_lembar,total) VALUES
(1,100000,2,200000),
(2,100000,3,300000),
(2,20000,2,40000),
(2,2000,1,2000),
(3,100000,2,200000),
(4,100000,1,100000),
(4,50000,1,50000),
(4,2000,1,2000),
(5,100000,2,200000),
(5,50000,1,50000),
(5,10000,1,10000),
(5,5000,1,5000),
(5,2000,1,2000),
(6,100000,1,100000),
(6,50000,1,50000),
(6,20000,2,40000),
(6,5000,1,5000),
(6,2000,2,4000),
(7,100000,2,200000),
(7,20000,1,20000),
(7,10000,1,10000),
(7,2000,1,2000),
(7,1000,1,1000),
(8,100000,2,200000),
(8,50000,1,50000),
(9,100000,3,300000),
(9,20000,1,20000),
(9,10000,1,10000),
(9,2000,2,4000),
(10,100000,1,100000),
(10,50000,1,50000),
(11,100000,2,200000),
(11,50000,1,50000),
(12,100000,2,200000),
(13,100000,1,100000),
(13,50000,1,50000),
(13,10000,1,10000),
(13,5000,1,5000),
(13,1000,1,1000),
(14,100000,4,400000);
INSERT INTO detail_closing (id_shift,nominal_uang,jumlah_lembar,total) VALUES
(14,5000,1,5000),
(14,2000,1,2000),
(14,1000,1,1000),
(15,100000,2,200000),
(15,20000,2,40000),
(15,2000,2,4000),
(16,100000,1,100000),
(16,50000,1,50000),
(17,100000,3,300000),
(17,1000,1,1000),
(18,100000,2,200000),
(19,100000,2,200000),
(19,20000,2,40000),
(19,5000,1,5000);
-- 10. STOK AWAL (riwayat_stok tipe masuk + stok_cabang)
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan,dibuat_pada) VALUES
(1,1,1,'masuk',60,0,60,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,2,1,'masuk',50,0,50,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,3,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,4,1,'masuk',35,0,35,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,5,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,6,1,'masuk',80,0,80,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,7,1,'masuk',60,0,60,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,8,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,9,1,'masuk',20,0,20,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,10,1,'masuk',35,0,35,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,11,1,'masuk',45,0,45,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,12,1,'masuk',45,0,45,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,13,1,'masuk',40,0,40,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,14,1,'masuk',35,0,35,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,15,1,'masuk',40,0,40,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,16,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,17,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,18,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,19,1,'masuk',25,0,25,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,20,1,'masuk',20,0,20,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,21,1,'masuk',25,0,25,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(1,22,1,'masuk',20,0,20,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,1,1,'masuk',36,0,36,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,2,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,3,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,4,1,'masuk',21,0,21,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,5,1,'masuk',9,0,9,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,6,1,'masuk',48,0,48,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,7,1,'masuk',36,0,36,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,8,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,9,1,'masuk',12,0,12,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,10,1,'masuk',21,0,21,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,11,1,'masuk',27,0,27,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,12,1,'masuk',27,0,27,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,13,1,'masuk',24,0,24,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,14,1,'masuk',21,0,21,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,15,1,'masuk',24,0,24,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,16,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,17,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,18,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00');
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan,dibuat_pada) VALUES
(2,19,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,20,1,'masuk',12,0,12,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,21,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(2,22,1,'masuk',12,0,12,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,1,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,2,1,'masuk',25,0,25,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,3,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,4,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,5,1,'masuk',8,0,8,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,6,1,'masuk',40,0,40,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,7,1,'masuk',30,0,30,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,8,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,9,1,'masuk',10,0,10,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,10,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,11,1,'masuk',22,0,22,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,12,1,'masuk',22,0,22,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,13,1,'masuk',20,0,20,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,14,1,'masuk',18,0,18,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,15,1,'masuk',20,0,20,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,16,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,17,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,18,1,'masuk',15,0,15,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,19,1,'masuk',12,0,12,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,20,1,'masuk',10,0,10,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,21,1,'masuk',12,0,12,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00'),
(3,22,1,'masuk',10,0,10,'seed',NULL,'Stok awal data sampel','2026-11-22 07:30:00');
INSERT INTO stok_cabang (id_cabang,id_produk,jumlah_stok) VALUES
(1,1,60),
(1,2,50),
(1,3,30),
(1,4,35),
(1,5,15),
(1,6,80),
(1,7,60),
(1,8,30),
(1,9,20),
(1,10,35),
(1,11,45),
(1,12,45),
(1,13,40),
(1,14,35),
(1,15,40),
(1,16,30),
(1,17,30),
(1,18,30),
(1,19,25),
(1,20,20),
(1,21,25),
(1,22,20),
(2,1,36),
(2,2,30),
(2,3,18),
(2,4,21),
(2,5,9),
(2,6,48),
(2,7,36),
(2,8,18),
(2,9,12),
(2,10,21),
(2,11,27),
(2,12,27),
(2,13,24),
(2,14,21),
(2,15,24),
(2,16,18),
(2,17,18),
(2,18,18),
(2,19,15),
(2,20,12),
(2,21,15),
(2,22,12),
(3,1,30),
(3,2,25),
(3,3,15),
(3,4,18),
(3,5,8),
(3,6,40),
(3,7,30),
(3,8,15),
(3,9,10),
(3,10,18),
(3,11,22),
(3,12,22),
(3,13,20),
(3,14,18),
(3,15,20),
(3,16,15),
(3,17,15),
(3,18,15),
(3,19,12),
(3,20,10),
(3,21,12),
(3,22,10)
ON DUPLICATE KEY UPDATE jumlah_stok=VALUES(jumlah_stok);
-- 11. EVENT KRONOLOGIS: transaksi (stok berkurang lewat trigger), restock, opname, refund, pembatalan
-- TRX-261123-0001 | 23 Nov 2026 08:00 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (1,'TRX-261123-0001',1,1,1,3,'Yoga','2026-11-23 08:00:00',50000,'nominal',0,0,50000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0001','2026-11-23 08:00:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(1,6,'Air Mineral','8991006',2,7000,2500,0,0,14000,14000),
(1,7,'Es Teh Lemon','8991007',3,12000,3500,0,0,36000,36000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-23 08:00:00' WHERE referensi_tipe='transaksi' AND referensi_id=1;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (1,'QRIS',50000,50000,0,'QRIS-20261123-001','berhasil','2026-11-23 08:05:00',1);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-23 08:05:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=1;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-23 08:05:00' WHERE id_transaksi=1 AND status_baru='Selesai';
-- TRX-261123-0002 | 23 Nov 2026 09:55 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (2,'TRX-261123-0002',1,1,1,3,'Sari','2026-11-23 09:55:00',28000,'nominal',0,0,28000,'Menunggu',NULL,'Kartu','kasir',NULL,'seed-0002','2026-11-23 09:55:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(2,4,'Roti Cokelat','8991004',1,12000,6000,0,0,12000,12000),
(2,10,'Brownies Slice','8991010',1,16000,7000,0,0,16000,16000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-23 09:55:00' WHERE referensi_tipe='transaksi' AND referensi_id=2;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (2,'Kartu',28000,28000,0,'EDC-20261123-002','berhasil','2026-11-23 10:00:00',1);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-23 10:00:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=2;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-23 10:00:00' WHERE id_transaksi=2 AND status_baru='Selesai';
-- TRX-261123-0003 | 23 Nov 2026 17:38 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (3,'TRX-261123-0003',1,1,2,8,'Rina','2026-11-23 17:38:00',92000,'nominal',0,0,92000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0003','2026-11-23 17:38:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(3,8,'Nasi Ayam Sambal','8991008',2,28000,14000,0,0,56000,56000),
(3,17,'Kentang Goreng','8991017',2,18000,7000,0,0,36000,36000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-23 17:38:00' WHERE referensi_tipe='transaksi' AND referensi_id=3;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (3,'Tunai',92000,95000,3000,NULL,'berhasil','2026-11-23 17:43:00',2);
SET @uc_user_id := 8;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-23 17:43:00', id_pengguna_konfirmasi=8 WHERE id_transaksi=3;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-23 17:43:00' WHERE id_transaksi=3 AND status_baru='Selesai';
-- TRX-261123-0004 | 23 Nov 2026 18:11 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (4,'TRX-261123-0004',1,1,2,8,NULL,'2026-11-23 18:11:00',102000,'nominal',0,0,102000,'Menunggu',NULL,'Transfer','layar_pelanggan','A001','seed-0004','2026-11-23 18:11:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(4,2,'Americano','8991002',2,15000,4500,0,0,30000,30000),
(4,8,'Nasi Ayam Sambal','8991008',1,28000,14000,0,0,28000,28000),
(4,14,'Matcha Latte','8991014',2,22000,9000,0,0,44000,44000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-23 18:11:00' WHERE referensi_tipe='transaksi' AND referensi_id=4;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (4,'Transfer',102000,102000,0,'TRF-20261123-004','berhasil','2026-11-23 18:18:00',2);
SET @uc_user_id := 8;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-23 18:18:00', id_pengguna_konfirmasi=8 WHERE id_transaksi=4;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-23 18:18:00' WHERE id_transaksi=4 AND status_baru='Selesai';
-- TRX-261124-0001 | 24 Nov 2026 10:17 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (5,'TRX-261124-0001',1,3,4,7,'Mega','2026-11-24 10:17:00',145000,'nominal',0,0,145000,'Menunggu',NULL,'Kartu','kasir',NULL,'seed-0005','2026-11-24 10:17:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(5,5,'Tumbler UniCashier','8991005',1,65000,38000,0,0,65000,65000),
(5,15,'Teh Tarik','8991015',2,14000,4000,0,0,28000,28000),
(5,20,'Cheesecake Slice','8991020',2,26000,12500,0,0,52000,52000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-24 10:17:00' WHERE referensi_tipe='transaksi' AND referensi_id=5;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (5,'Kartu',145000,145000,0,'EDC-20261124-005','berhasil','2026-11-24 10:20:00',4);
SET @uc_user_id := 7;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-24 10:20:00', id_pengguna_konfirmasi=7 WHERE id_transaksi=5;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-24 10:20:00' WHERE id_transaksi=5 AND status_baru='Selesai';
-- TRX-261124-0001 | 24 Nov 2026 13:15 | Refund
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (6,'TRX-261124-0001',1,1,3,4,NULL,'2026-11-24 13:15:00',65000,'nominal',0,0,65000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0006','2026-11-24 13:15:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(6,5,'Tumbler UniCashier','8991005',1,65000,38000,0,0,65000,65000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-24 13:15:00' WHERE referensi_tipe='transaksi' AND referensi_id=6;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (6,'Tunai',65000,70000,5000,NULL,'berhasil','2026-11-24 13:17:00',3);
SET @uc_user_id := 4;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-24 13:17:00', id_pengguna_konfirmasi=4 WHERE id_transaksi=6;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-24 13:17:00' WHERE id_transaksi=6 AND status_baru='Selesai';
SET @uc_user_id := 1;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan,dibuat_pada) VALUES (1,5,1,'refund',1,14,15,'transaksi',6,'Minuman tumpah saat disajikan, pelanggan meminta pengembalian dana','2026-11-24 13:53:00');
UPDATE stok_cabang SET jumlah_stok=15 WHERE id_cabang=1 AND id_produk=5;
UPDATE pembayaran SET status='dikembalikan' WHERE id_transaksi=6 AND status='berhasil';
UPDATE transaksi SET status='Refund', alasan_pembatalan='Minuman tumpah saat disajikan, pelanggan meminta pengembalian dana' WHERE id_transaksi=6;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-24 13:53:00' WHERE id_transaksi=6 AND status_baru='Refund';
-- TRX-261124-0002 | 24 Nov 2026 18:20 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (7,'TRX-261124-0002',1,1,5,5,NULL,'2026-11-24 18:20:00',43000,'nominal',5000,5000,38000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0007','2026-11-24 18:20:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(7,1,'Kopi Susu Gula Aren','8991001',1,18000,7000,0,0,18000,18000),
(7,6,'Air Mineral','8991006',1,7000,2500,0,0,7000,7000),
(7,17,'Kentang Goreng','8991017',1,18000,7000,0,0,18000,18000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-24 18:20:00' WHERE referensi_tipe='transaksi' AND referensi_id=7;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (7,'Tunai',19000,20000,1000,NULL,'berhasil','2026-11-24 18:27:00',5);
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (7,'QRIS',19000,19000,0,'QRIS-20261124-007','berhasil','2026-11-24 18:27:00',5);
SET @uc_user_id := 5;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-24 18:27:00', id_pengguna_konfirmasi=5 WHERE id_transaksi=7;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-24 18:27:00' WHERE id_transaksi=7 AND status_baru='Selesai';
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,1,2,'masuk',30,59,89,'manual','Pembelian dari pemasok (faktur PB-2511-014)','2026-11-25 06:40:00');
UPDATE stok_cabang SET jumlah_stok=89 WHERE id_cabang=1 AND id_produk=1;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,6,2,'masuk',48,77,125,'manual','Pembelian dari pemasok (faktur PB-2511-014)','2026-11-25 06:41:00');
UPDATE stok_cabang SET jumlah_stok=125 WHERE id_cabang=1 AND id_produk=6;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,7,2,'masuk',24,57,81,'manual','Pembelian dari pemasok (faktur PB-2511-014)','2026-11-25 06:42:00');
UPDATE stok_cabang SET jumlah_stok=81 WHERE id_cabang=1 AND id_produk=7;
-- TRX-261125-0001 | 25 Nov 2026 08:57 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (8,'TRX-261125-0001',1,1,6,3,'Mega','2026-11-25 08:57:00',115000,'nominal',0,0,115000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0008','2026-11-25 08:57:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(8,5,'Tumbler UniCashier','8991005',1,65000,38000,0,0,65000,65000),
(8,19,'Mie Goreng Spesial','8991019',2,25000,12000,0,0,50000,50000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-25 08:57:00' WHERE referensi_tipe='transaksi' AND referensi_id=8;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (8,'QRIS',115000,115000,0,'QRIS-20261125-008','berhasil','2026-11-25 09:03:00',6);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-25 09:03:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=8;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-25 09:03:00' WHERE id_transaksi=8 AND status_baru='Selesai';
-- TRX-261125-0002 | 25 Nov 2026 09:43 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (9,'TRX-261125-0002',1,1,6,3,'Rina','2026-11-25 09:43:00',100000,'nominal',0,0,100000,'Menunggu',NULL,'Kartu','kasir',NULL,'seed-0009','2026-11-25 09:43:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(9,19,'Mie Goreng Spesial','8991019',4,25000,12000,0,0,100000,100000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-25 09:43:00' WHERE referensi_tipe='transaksi' AND referensi_id=9;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (9,'Kartu',100000,100000,0,'EDC-20261125-009','berhasil','2026-11-25 09:50:00',6);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-25 09:50:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=9;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-25 09:50:00' WHERE id_transaksi=9 AND status_baru='Selesai';
-- TRX-261125-0001 | 25 Nov 2026 16:26 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (10,'TRX-261125-0001',1,2,7,6,'Budi','2026-11-25 16:26:00',85000,'nominal',2000,2000,83000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0010','2026-11-25 16:26:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(10,2,'Americano','8991002',3,15000,4500,0,0,45000,45000),
(10,4,'Roti Cokelat','8991004',1,12000,6000,0,0,12000,12000),
(10,15,'Teh Tarik','8991015',2,14000,4000,0,0,28000,28000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-25 16:26:00' WHERE referensi_tipe='transaksi' AND referensi_id=10;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (10,'Tunai',83000,100000,17000,NULL,'berhasil','2026-11-25 16:28:00',7);
SET @uc_user_id := 6;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-25 16:28:00', id_pengguna_konfirmasi=6 WHERE id_transaksi=10;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-25 16:28:00' WHERE id_transaksi=10 AND status_baru='Selesai';
-- TRX-261125-0003 | 25 Nov 2026 18:54 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (11,'TRX-261125-0003',1,1,8,4,NULL,'2026-11-25 18:54:00',20000,'nominal',2000,2000,18000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0011','2026-11-25 18:54:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(11,16,'Jus Alpukat','8991016',1,20000,9500,0,0,20000,20000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-25 18:54:00' WHERE referensi_tipe='transaksi' AND referensi_id=11;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (11,'QRIS',18000,18000,0,'QRIS-20261125-011','berhasil','2026-11-25 18:58:00',8);
SET @uc_user_id := 4;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-25 18:58:00', id_pengguna_konfirmasi=4 WHERE id_transaksi=11;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-25 18:58:00' WHERE id_transaksi=11 AND status_baru='Selesai';
-- TRX-261125-0004 | 25 Nov 2026 19:40 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (12,'TRX-261125-0004',1,1,8,4,NULL,'2026-11-25 19:40:00',78000,'nominal',0,0,78000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0012','2026-11-25 19:40:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(12,3,'Croissant Butter','8991003',3,22000,11000,0,0,66000,66000),
(12,7,'Es Teh Lemon','8991007',1,12000,3500,0,0,12000,12000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-25 19:40:00' WHERE referensi_tipe='transaksi' AND referensi_id=12;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (12,'QRIS',78000,78000,0,'QRIS-20261125-012','berhasil','2026-11-25 19:46:00',8);
SET @uc_user_id := 4;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-25 19:46:00', id_pengguna_konfirmasi=4 WHERE id_transaksi=12;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-25 19:46:00' WHERE id_transaksi=12 AND status_baru='Selesai';
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (2,11,6,'masuk',20,27,47,'manual','Pengiriman dari gudang pusat','2026-11-26 06:45:00');
UPDATE stok_cabang SET jumlah_stok=47 WHERE id_cabang=2 AND id_produk=11;
-- TRX-261126-0001 | 26 Nov 2026 09:52 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (13,'TRX-261126-0001',1,3,10,7,'Ayu','2026-11-26 09:52:00',36000,'nominal',0,0,36000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0013','2026-11-26 09:52:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(13,4,'Roti Cokelat','8991004',3,12000,6000,0,0,36000,36000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-26 09:52:00' WHERE referensi_tipe='transaksi' AND referensi_id=13;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (13,'QRIS',36000,36000,0,'QRIS-20261126-013','berhasil','2026-11-26 09:57:00',10);
SET @uc_user_id := 7;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-26 09:57:00', id_pengguna_konfirmasi=7 WHERE id_transaksi=13;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-26 09:57:00' WHERE id_transaksi=13 AND status_baru='Selesai';
-- TRX-261126-0001 | 26 Nov 2026 12:15 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (14,'TRX-261126-0001',1,1,9,5,'Sari','2026-11-26 12:15:00',64000,'nominal',0,0,64000,'Menunggu',NULL,'Tunai','layar_pelanggan','A001','seed-0014','2026-11-26 12:15:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(14,10,'Brownies Slice','8991010',1,16000,7000,0,0,16000,16000),
(14,21,'Paket Sarapan Roti Telur','8991021',2,24000,11000,0,0,48000,48000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-26 12:15:00' WHERE referensi_tipe='transaksi' AND referensi_id=14;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (14,'Tunai',64000,65000,1000,NULL,'berhasil','2026-11-26 12:19:00',9);
SET @uc_user_id := 5;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-26 12:19:00', id_pengguna_konfirmasi=5 WHERE id_transaksi=14;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-26 12:19:00' WHERE id_transaksi=14 AND status_baru='Selesai';
-- TRX-261126-0002 | 26 Nov 2026 13:23 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (15,'TRX-261126-0002',1,1,9,5,NULL,'2026-11-26 13:23:00',75000,'nominal',5000,5000,70000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0015','2026-11-26 13:23:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(15,8,'Nasi Ayam Sambal','8991008',2,28000,14000,0,0,56000,56000),
(15,13,'Cokelat Dingin','8991013',1,19000,7500,0,0,19000,19000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-26 13:23:00' WHERE referensi_tipe='transaksi' AND referensi_id=15;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (15,'Tunai',70000,70000,0,NULL,'berhasil','2026-11-26 13:30:00',9);
SET @uc_user_id := 5;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-26 13:30:00', id_pengguna_konfirmasi=5 WHERE id_transaksi=15;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-26 13:30:00' WHERE id_transaksi=15 AND status_baru='Selesai';
-- TRX-261126-0003 | 26 Nov 2026 18:41 | Refund
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (16,'TRX-261126-0003',1,1,11,3,'Nia','2026-11-26 18:41:00',80000,'nominal',0,0,80000,'Menunggu','Dibungkus','QRIS','kasir',NULL,'seed-0016','2026-11-26 18:41:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(16,3,'Croissant Butter','8991003',2,22000,11000,0,0,44000,44000),
(16,17,'Kentang Goreng','8991017',2,18000,7000,0,0,36000,36000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-26 18:41:00' WHERE referensi_tipe='transaksi' AND referensi_id=16;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (16,'QRIS',80000,80000,0,'QRIS-20261126-016','berhasil','2026-11-26 18:47:00',11);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-26 18:47:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=16;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-26 18:47:00' WHERE id_transaksi=16 AND status_baru='Selesai';
SET @uc_user_id := 1;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan,dibuat_pada) VALUES (1,3,1,'refund',2,25,27,'transaksi',16,'Produk tidak sesuai pesanan','2026-11-26 19:04:00');
UPDATE stok_cabang SET jumlah_stok=27 WHERE id_cabang=1 AND id_produk=3;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan,dibuat_pada) VALUES (1,17,1,'refund',2,25,27,'transaksi',16,'Produk tidak sesuai pesanan','2026-11-26 19:04:00');
UPDATE stok_cabang SET jumlah_stok=27 WHERE id_cabang=1 AND id_produk=17;
UPDATE pembayaran SET status='dikembalikan' WHERE id_transaksi=16 AND status='berhasil';
UPDATE transaksi SET status='Refund', alasan_pembatalan='Produk tidak sesuai pesanan' WHERE id_transaksi=16;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-26 19:04:00' WHERE id_transaksi=16 AND status_baru='Refund';
-- TRX-261126-0004 | 26 Nov 2026 20:04 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (17,'TRX-261126-0004',1,1,11,3,NULL,'2026-11-26 20:04:00',55000,'nominal',0,0,55000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0017','2026-11-26 20:04:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(17,2,'Americano','8991002',2,15000,4500,0,0,30000,30000),
(17,19,'Mie Goreng Spesial','8991019',1,25000,12000,0,0,25000,25000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-26 20:04:00' WHERE referensi_tipe='transaksi' AND referensi_id=17;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (17,'QRIS',55000,55000,0,'QRIS-20261126-017','berhasil','2026-11-26 20:12:00',11);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-26 20:12:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=17;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-26 20:12:00' WHERE id_transaksi=17 AND status_baru='Selesai';
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,22,2,'masuk',10,20,30,'manual','Pembelian biji kopi dari petani Lampung Barat','2026-11-27 06:50:00');
UPDATE stok_cabang SET jumlah_stok=30 WHERE id_cabang=1 AND id_produk=22;
-- TRX-261127-0001 | 27 Nov 2026 07:38 | Dibatalkan
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (18,'TRX-261127-0001',1,1,12,2,'Ayu','2026-11-27 07:38:00',75000,'nominal',2000,2000,73000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0018','2026-11-27 07:38:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(18,19,'Mie Goreng Spesial','8991019',3,25000,12000,0,0,75000,75000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-27 07:38:00' WHERE referensi_tipe='transaksi' AND referensi_id=18;
SET @uc_user_id := 2;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan,dibuat_pada) VALUES (1,19,2,'void',3,15,18,'transaksi',18,'Pelanggan membatalkan pesanan sebelum membayar','2026-11-27 07:45:00');
UPDATE stok_cabang SET jumlah_stok=18 WHERE id_cabang=1 AND id_produk=19;
UPDATE transaksi SET status='Dibatalkan', alasan_pembatalan='Pelanggan membatalkan pesanan sebelum membayar' WHERE id_transaksi=18;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-27 07:45:00' WHERE id_transaksi=18 AND status_baru='Dibatalkan';
-- TRX-261127-0001 | 27 Nov 2026 10:25 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (19,'TRX-261127-0001',1,2,13,6,'Dewi','2026-11-27 10:25:00',42000,'nominal',0,0,42000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0019','2026-11-27 10:25:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(19,10,'Brownies Slice','8991010',1,16000,7000,0,0,16000,16000),
(19,20,'Cheesecake Slice','8991020',1,26000,12500,0,0,26000,26000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-27 10:25:00' WHERE referensi_tipe='transaksi' AND referensi_id=19;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (19,'Tunai',21000,25000,4000,NULL,'berhasil','2026-11-27 10:27:00',13);
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (19,'QRIS',21000,21000,0,'QRIS-20261127-019','berhasil','2026-11-27 10:27:00',13);
SET @uc_user_id := 6;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-27 10:27:00', id_pengguna_konfirmasi=6 WHERE id_transaksi=19;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-27 10:27:00' WHERE id_transaksi=19 AND status_baru='Selesai';
-- TRX-261127-0002 | 27 Nov 2026 15:44 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (20,'TRX-261127-0002',1,1,14,5,'Sari','2026-11-27 15:44:00',160000,'nominal',2000,2000,158000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0020','2026-11-27 15:44:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(20,19,'Mie Goreng Spesial','8991019',2,25000,12000,0,0,50000,50000),
(20,22,'Biji Kopi Robusta Lampung 250g','8991022',2,55000,32000,0,0,110000,110000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-27 15:44:00' WHERE referensi_tipe='transaksi' AND referensi_id=20;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (20,'Tunai',158000,200000,42000,NULL,'berhasil','2026-11-27 15:51:00',14);
SET @uc_user_id := 5;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-27 15:51:00', id_pengguna_konfirmasi=5 WHERE id_transaksi=20;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-27 15:51:00' WHERE id_transaksi=20 AND status_baru='Selesai';
-- TRX-261128-0001 | 28 Nov 2026 09:38 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (21,'TRX-261128-0001',1,1,15,4,NULL,'2026-11-28 09:38:00',44000,'nominal',0,0,44000,'Menunggu','Kurang manis','Tunai','kasir',NULL,'seed-0021','2026-11-28 09:38:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(21,14,'Matcha Latte','8991014',2,22000,9000,0,0,44000,44000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-28 09:38:00' WHERE referensi_tipe='transaksi' AND referensi_id=21;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (21,'Tunai',44000,60000,16000,NULL,'berhasil','2026-11-28 09:46:00',15);
SET @uc_user_id := 4;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-28 09:46:00', id_pengguna_konfirmasi=4 WHERE id_transaksi=21;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-28 09:46:00' WHERE id_transaksi=21 AND status_baru='Selesai';
-- TRX-261128-0001 | 28 Nov 2026 10:42 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (22,'TRX-261128-0001',1,3,16,7,'Mega','2026-11-28 10:42:00',26000,'nominal',0,0,26000,'Menunggu','Es dipisah','QRIS','kasir',NULL,'seed-0022','2026-11-28 10:42:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(22,20,'Cheesecake Slice','8991020',1,26000,12500,0,0,26000,26000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-28 10:42:00' WHERE referensi_tipe='transaksi' AND referensi_id=22;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (22,'QRIS',26000,26000,0,'QRIS-20261128-022','berhasil','2026-11-28 10:44:00',16);
SET @uc_user_id := 7;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-28 10:44:00', id_pengguna_konfirmasi=7 WHERE id_transaksi=22;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-28 10:44:00' WHERE id_transaksi=22 AND status_baru='Selesai';
-- TRX-261128-0002 | 28 Nov 2026 11:43 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (23,'TRX-261128-0002',1,1,15,4,NULL,'2026-11-28 11:43:00',35000,'nominal',0,0,35000,'Menunggu',NULL,'Transfer','layar_pelanggan','A001','seed-0023','2026-11-28 11:43:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(23,2,'Americano','8991002',1,15000,4500,0,0,15000,15000),
(23,12,'Cappuccino','8991012',1,20000,6000,0,0,20000,20000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-28 11:43:00' WHERE referensi_tipe='transaksi' AND referensi_id=23;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (23,'Transfer',35000,35000,0,'TRF-20261128-023','berhasil','2026-11-28 11:50:00',15);
SET @uc_user_id := 4;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-28 11:50:00', id_pengguna_konfirmasi=4 WHERE id_transaksi=23;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-28 11:50:00' WHERE id_transaksi=23 AND status_baru='Selesai';
-- TRX-261128-0003 | 28 Nov 2026 12:58 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (24,'TRX-261128-0003',1,1,15,4,'Sari','2026-11-28 12:58:00',30000,'nominal',0,0,30000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0024','2026-11-28 12:58:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(24,1,'Kopi Susu Gula Aren','8991001',1,18000,7000,0,0,18000,18000),
(24,7,'Es Teh Lemon','8991007',1,12000,3500,0,0,12000,12000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-28 12:58:00' WHERE referensi_tipe='transaksi' AND referensi_id=24;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (24,'QRIS',30000,30000,0,'QRIS-20261128-024','berhasil','2026-11-28 13:01:00',15);
SET @uc_user_id := 4;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-28 13:01:00', id_pengguna_konfirmasi=4 WHERE id_transaksi=24;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-28 13:01:00' WHERE id_transaksi=24 AND status_baru='Selesai';
-- TRX-261128-0004 | 28 Nov 2026 16:26 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (25,'TRX-261128-0004',1,1,17,3,'Mega','2026-11-28 16:26:00',51000,'nominal',5000,5000,46000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0025','2026-11-28 16:26:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(25,1,'Kopi Susu Gula Aren','8991001',2,18000,7000,0,0,36000,36000),
(25,2,'Americano','8991002',1,15000,4500,0,0,15000,15000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-28 16:26:00' WHERE referensi_tipe='transaksi' AND referensi_id=25;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (25,'Tunai',46000,50000,4000,NULL,'berhasil','2026-11-28 16:29:00',17);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-28 16:29:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=25;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-28 16:29:00' WHERE id_transaksi=25 AND status_baru='Selesai';
-- TRX-261128-0005 | 28 Nov 2026 16:36 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (26,'TRX-261128-0005',1,1,17,3,NULL,'2026-11-28 16:36:00',7000,'nominal',2000,2000,5000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0026','2026-11-28 16:36:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(26,6,'Air Mineral','8991006',1,7000,2500,0,0,7000,7000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-28 16:36:00' WHERE referensi_tipe='transaksi' AND referensi_id=26;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (26,'Tunai',5000,100000,95000,NULL,'berhasil','2026-11-28 16:40:00',17);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-28 16:40:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=26;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-28 16:40:00' WHERE id_transaksi=26 AND status_baru='Selesai';
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,3,2,'penyesuaian',-2,27,25,'manual','Stock opname: kemasan rusak','2026-11-28 21:30:00');
UPDATE stok_cabang SET jumlah_stok=25 WHERE id_cabang=1 AND id_produk=3;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,4,2,'penyesuaian',-1,34,33,'manual','Stock opname: kedaluwarsa','2026-11-28 21:32:00');
UPDATE stok_cabang SET jumlah_stok=33 WHERE id_cabang=1 AND id_produk=4;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (1,6,2,'keluar',-3,124,121,'manual','Konsumsi internal karyawan','2026-11-28 21:35:00');
UPDATE stok_cabang SET jumlah_stok=121 WHERE id_cabang=1 AND id_produk=6;
INSERT INTO riwayat_stok (id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan,dibuat_pada) VALUES (3,20,7,'penyesuaian',-1,7,6,'manual','Stock opname: selisih hitung fisik','2026-11-28 21:40:00');
UPDATE stok_cabang SET jumlah_stok=6 WHERE id_cabang=3 AND id_produk=20;
-- TRX-261129-0001 | 29 Nov 2026 12:29 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (27,'TRX-261129-0001',1,1,18,3,'Mega','2026-11-29 12:29:00',16000,'nominal',0,0,16000,'Menunggu',NULL,'QRIS','kasir',NULL,'seed-0027','2026-11-29 12:29:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(27,10,'Brownies Slice','8991010',1,16000,7000,0,0,16000,16000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-29 12:29:00' WHERE referensi_tipe='transaksi' AND referensi_id=27;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (27,'QRIS',16000,16000,0,'QRIS-20261129-027','berhasil','2026-11-29 12:37:00',18);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-29 12:37:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=27;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-29 12:37:00' WHERE id_transaksi=27 AND status_baru='Selesai';
-- TRX-261129-0002 | 29 Nov 2026 14:50 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (28,'TRX-261129-0002',1,1,20,3,'Fajar','2026-11-29 14:50:00',59000,'nominal',0,0,59000,'Menunggu',NULL,'Kartu','kasir',NULL,'seed-0028','2026-11-29 14:50:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(28,6,'Air Mineral','8991006',2,7000,2500,0,0,14000,14000),
(28,9,'Totebag Kampus','8991009',1,45000,24000,0,0,45000,45000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-29 14:50:00' WHERE referensi_tipe='transaksi' AND referensi_id=28;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (28,'Kartu',59000,59000,0,'EDC-20261129-028','berhasil','2026-11-29 14:53:00',20);
SET @uc_user_id := 3;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-29 14:53:00', id_pengguna_konfirmasi=3 WHERE id_transaksi=28;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-29 14:53:00' WHERE id_transaksi=28 AND status_baru='Selesai';
-- TRX-261129-0001 | 29 Nov 2026 15:06 | Selesai
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (29,'TRX-261129-0001',1,2,19,6,NULL,'2026-11-29 15:06:00',100000,'nominal',5000,5000,95000,'Menunggu',NULL,'Tunai','kasir',NULL,'seed-0029','2026-11-29 15:06:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(29,15,'Teh Tarik','8991015',2,14000,4000,0,0,28000,28000),
(29,21,'Paket Sarapan Roti Telur','8991021',3,24000,11000,0,0,72000,72000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-29 15:06:00' WHERE referensi_tipe='transaksi' AND referensi_id=29;
INSERT INTO pembayaran (id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift) VALUES (29,'Tunai',95000,100000,5000,NULL,'berhasil','2026-11-29 15:14:00',19);
SET @uc_user_id := 6;
UPDATE transaksi SET status='Selesai', dikonfirmasi_pada='2026-11-29 15:14:00', id_pengguna_konfirmasi=6 WHERE id_transaksi=29;
UPDATE riwayat_status_transaksi SET waktu_perubahan='2026-11-29 15:14:00' WHERE id_transaksi=29 AND status_baru='Selesai';
-- TRX-261129-0003 | 29 Nov 2026 15:38 | Menunggu
INSERT INTO transaksi (id_transaksi,nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi,dibuat_pada) VALUES (30,'TRX-261129-0003',1,1,20,3,'Nadia','2026-11-29 15:38:00',35000,'nominal',5000,5000,30000,'Menunggu',NULL,'Tunai','layar_pelanggan','A001','seed-0030','2026-11-29 15:38:00');
INSERT INTO detail_transaksi (id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,nilai_diskon,total_diskon,subtotal_baris,total_baris) VALUES
(30,2,'Americano','8991002',1,15000,4500,0,0,15000,15000),
(30,16,'Jus Alpukat','8991016',1,20000,9500,0,0,20000,20000);
UPDATE riwayat_stok SET dibuat_pada='2026-11-29 15:38:00' WHERE referensi_tipe='transaksi' AND referensi_id=30;
-- 12. PENOMORAN HARIAN PER CABANG (transaksi dan antrean)
INSERT INTO penomoran (id_cabang,jenis,tanggal,terakhir) VALUES
(1,'transaksi','2026-11-23',4),
(1,'transaksi','2026-11-24',2),
(1,'transaksi','2026-11-25',4),
(1,'transaksi','2026-11-26',4),
(1,'transaksi','2026-11-27',2),
(1,'transaksi','2026-11-28',5),
(1,'transaksi','2026-11-29',3),
(2,'transaksi','2026-11-25',1),
(2,'transaksi','2026-11-27',1),
(2,'transaksi','2026-11-29',1),
(3,'transaksi','2026-11-24',1),
(3,'transaksi','2026-11-26',1),
(3,'transaksi','2026-11-28',1),
(1,'antrean','2026-11-23',1),
(1,'antrean','2026-11-26',1),
(1,'antrean','2026-11-28',1),
(1,'antrean','2026-11-29',1);
-- 13. LOG AKTIVITAS
INSERT INTO log_aktivitas (id_usaha,id_cabang,id_pengguna,aktivitas,entitas,id_entitas,detail,alamat_ip,dibuat_pada) VALUES
(1,1,1,'produk.buat','produk',1,'{"sku": "8991001", "nama": "Kopi Susu Gula Aren", "harga_jual": 18000}','127.0.0.1','2026-11-21 10:00:01'),
(1,1,1,'produk.buat','produk',2,'{"sku": "8991002", "nama": "Americano", "harga_jual": 15000}','127.0.0.1','2026-11-21 10:00:02'),
(1,1,1,'produk.buat','produk',3,'{"sku": "8991003", "nama": "Croissant Butter", "harga_jual": 22000}','127.0.0.1','2026-11-21 10:00:03'),
(1,1,1,'produk.buat','produk',4,'{"sku": "8991004", "nama": "Roti Cokelat", "harga_jual": 12000}','127.0.0.1','2026-11-21 10:00:04'),
(1,1,1,'produk.buat','produk',5,'{"sku": "8991005", "nama": "Tumbler UniCashier", "harga_jual": 65000}','127.0.0.1','2026-11-21 10:00:05'),
(1,1,1,'produk.buat','produk',6,'{"sku": "8991006", "nama": "Air Mineral", "harga_jual": 7000}','127.0.0.1','2026-11-21 10:00:06'),
(1,1,1,'produk.buat','produk',7,'{"sku": "8991007", "nama": "Es Teh Lemon", "harga_jual": 12000}','127.0.0.1','2026-11-21 10:00:07'),
(1,1,1,'produk.buat','produk',8,'{"sku": "8991008", "nama": "Nasi Ayam Sambal", "harga_jual": 28000}','127.0.0.1','2026-11-21 10:00:08'),
(1,1,1,'produk.buat','produk',9,'{"sku": "8991009", "nama": "Totebag Kampus", "harga_jual": 45000}','127.0.0.1','2026-11-21 10:00:09'),
(1,1,1,'produk.buat','produk',10,'{"sku": "8991010", "nama": "Brownies Slice", "harga_jual": 16000}','127.0.0.1','2026-11-21 10:00:10'),
(1,1,1,'produk.buat','produk',11,'{"sku": "8991011", "nama": "Latte Panas", "harga_jual": 20000}','127.0.0.1','2026-11-21 10:00:11'),
(1,1,1,'produk.buat','produk',12,'{"sku": "8991012", "nama": "Cappuccino", "harga_jual": 20000}','127.0.0.1','2026-11-21 10:00:12'),
(1,1,1,'produk.buat','produk',13,'{"sku": "8991013", "nama": "Cokelat Dingin", "harga_jual": 19000}','127.0.0.1','2026-11-21 10:00:13'),
(1,1,1,'produk.buat','produk',14,'{"sku": "8991014", "nama": "Matcha Latte", "harga_jual": 22000}','127.0.0.1','2026-11-21 10:00:14'),
(1,1,1,'produk.buat','produk',15,'{"sku": "8991015", "nama": "Teh Tarik", "harga_jual": 14000}','127.0.0.1','2026-11-21 10:00:15'),
(1,1,1,'produk.buat','produk',16,'{"sku": "8991016", "nama": "Jus Alpukat", "harga_jual": 20000}','127.0.0.1','2026-11-21 10:00:16'),
(1,1,1,'produk.buat','produk',17,'{"sku": "8991017", "nama": "Kentang Goreng", "harga_jual": 18000}','127.0.0.1','2026-11-21 10:00:17'),
(1,1,1,'produk.buat','produk',18,'{"sku": "8991018", "nama": "Pisang Goreng Keju", "harga_jual": 15000}','127.0.0.1','2026-11-21 10:00:18'),
(1,1,1,'produk.buat','produk',19,'{"sku": "8991019", "nama": "Mie Goreng Spesial", "harga_jual": 25000}','127.0.0.1','2026-11-21 10:00:19'),
(1,1,1,'produk.buat','produk',20,'{"sku": "8991020", "nama": "Cheesecake Slice", "harga_jual": 26000}','127.0.0.1','2026-11-21 10:00:20'),
(1,1,1,'produk.buat','produk',21,'{"sku": "8991021", "nama": "Paket Sarapan Roti Telur", "harga_jual": 24000}','127.0.0.1','2026-11-21 10:00:21'),
(1,1,1,'produk.buat','produk',22,'{"sku": "8991022", "nama": "Biji Kopi Robusta Lampung 250g", "harga_jual": 55000}','127.0.0.1','2026-11-21 10:00:22'),
(1,1,3,'shift.buka','shift_kasir',1,'{"kas_awal": 200000}','127.0.0.1','2026-11-23 07:00:30'),
(1,1,3,'transaksi.konfirmasi','transaksi',1,'{"nomor": "TRX-261123-0001", "total": 50000, "metode": ["QRIS"]}','127.0.0.1','2026-11-23 08:05:00'),
(1,1,3,'transaksi.konfirmasi','transaksi',2,'{"nomor": "TRX-261123-0002", "total": 28000, "metode": ["Kartu"]}','127.0.0.1','2026-11-23 10:00:00'),
(1,1,3,'shift.tutup','shift_kasir',1,'{"kas_diharapkan": 200000, "kas_fisik": 200000, "selisih": 0}','127.0.0.1','2026-11-23 14:00:00'),
(1,1,8,'shift.buka','shift_kasir',2,'{"kas_awal": 250000}','127.0.0.1','2026-11-23 14:00:30'),
(1,1,8,'transaksi.konfirmasi','transaksi',3,'{"nomor": "TRX-261123-0003", "total": 92000, "metode": ["Tunai"]}','127.0.0.1','2026-11-23 17:43:00'),
(1,1,8,'transaksi.konfirmasi','transaksi',4,'{"nomor": "TRX-261123-0004", "total": 102000, "metode": ["Transfer"]}','127.0.0.1','2026-11-23 18:18:00'),
(1,1,8,'shift.tutup','shift_kasir',2,'{"kas_diharapkan": 342000, "kas_fisik": 342000, "selisih": 0}','127.0.0.1','2026-11-23 21:00:00'),
(1,1,4,'shift.buka','shift_kasir',3,'{"kas_awal": 200000}','127.0.0.1','2026-11-24 07:00:30'),
(1,3,7,'shift.buka','shift_kasir',4,'{"kas_awal": 150000}','127.0.0.1','2026-11-24 09:00:30'),
(1,3,7,'transaksi.konfirmasi','transaksi',5,'{"nomor": "TRX-261124-0001", "total": 145000, "metode": ["Kartu"]}','127.0.0.1','2026-11-24 10:20:00'),
(1,1,4,'transaksi.konfirmasi','transaksi',6,'{"nomor": "TRX-261124-0001", "total": 65000, "metode": ["Tunai"]}','127.0.0.1','2026-11-24 13:17:00'),
(1,1,1,'transaksi.refund','transaksi',6,'{"nomor": "TRX-261124-0001", "alasan": "Minuman tumpah saat disajikan, pelanggan meminta pengembalian dana"}','127.0.0.1','2026-11-24 13:53:00'),
(1,1,4,'shift.tutup','shift_kasir',3,'{"kas_diharapkan": 200000, "kas_fisik": 200000, "selisih": 0}','127.0.0.1','2026-11-24 14:00:00'),
(1,1,5,'shift.buka','shift_kasir',5,'{"kas_awal": 250000}','127.0.0.1','2026-11-24 14:00:30'),
(1,3,7,'shift.tutup','shift_kasir',4,'{"kas_diharapkan": 150000, "kas_fisik": 152000, "selisih": 2000}','127.0.0.1','2026-11-24 17:00:00'),
(1,1,5,'transaksi.konfirmasi','transaksi',7,'{"nomor": "TRX-261124-0002", "total": 38000, "metode": ["Tunai", "QRIS"]}','127.0.0.1','2026-11-24 18:27:00'),
(1,1,5,'shift.tutup','shift_kasir',5,'{"kas_diharapkan": 269000, "kas_fisik": 267000, "selisih": -2000}','127.0.0.1','2026-11-24 21:00:00');
INSERT INTO log_aktivitas (id_usaha,id_cabang,id_pengguna,aktivitas,entitas,id_entitas,detail,alamat_ip,dibuat_pada) VALUES
(1,1,2,'stok.penyesuaian','produk',1,'{"produk": "Kopi Susu Gula Aren", "perubahan": 30, "alasan": "Pembelian dari pemasok (faktur PB-2511-014)"}','127.0.0.1','2026-11-25 06:40:00'),
(1,1,2,'stok.penyesuaian','produk',6,'{"produk": "Air Mineral", "perubahan": 48, "alasan": "Pembelian dari pemasok (faktur PB-2511-014)"}','127.0.0.1','2026-11-25 06:41:00'),
(1,1,2,'stok.penyesuaian','produk',7,'{"produk": "Es Teh Lemon", "perubahan": 24, "alasan": "Pembelian dari pemasok (faktur PB-2511-014)"}','127.0.0.1','2026-11-25 06:42:00'),
(1,1,3,'shift.buka','shift_kasir',6,'{"kas_awal": 200000}','127.0.0.1','2026-11-25 07:00:30'),
(1,2,6,'shift.buka','shift_kasir',7,'{"kas_awal": 150000}','127.0.0.1','2026-11-25 09:00:30'),
(1,1,3,'transaksi.konfirmasi','transaksi',8,'{"nomor": "TRX-261125-0001", "total": 115000, "metode": ["QRIS"]}','127.0.0.1','2026-11-25 09:03:00'),
(1,1,3,'transaksi.konfirmasi','transaksi',9,'{"nomor": "TRX-261125-0002", "total": 100000, "metode": ["Kartu"]}','127.0.0.1','2026-11-25 09:50:00'),
(1,1,3,'shift.tutup','shift_kasir',6,'{"kas_diharapkan": 200000, "kas_fisik": 199000, "selisih": -1000}','127.0.0.1','2026-11-25 14:00:00'),
(1,1,4,'shift.buka','shift_kasir',8,'{"kas_awal": 250000}','127.0.0.1','2026-11-25 14:00:30'),
(1,2,6,'transaksi.konfirmasi','transaksi',10,'{"nomor": "TRX-261125-0001", "total": 83000, "metode": ["Tunai"]}','127.0.0.1','2026-11-25 16:28:00'),
(1,2,6,'shift.tutup','shift_kasir',7,'{"kas_diharapkan": 233000, "kas_fisik": 233000, "selisih": 0}','127.0.0.1','2026-11-25 17:00:00'),
(1,1,4,'transaksi.konfirmasi','transaksi',11,'{"nomor": "TRX-261125-0003", "total": 18000, "metode": ["QRIS"]}','127.0.0.1','2026-11-25 18:58:00'),
(1,1,4,'transaksi.konfirmasi','transaksi',12,'{"nomor": "TRX-261125-0004", "total": 78000, "metode": ["QRIS"]}','127.0.0.1','2026-11-25 19:46:00'),
(1,1,4,'shift.tutup','shift_kasir',8,'{"kas_diharapkan": 250000, "kas_fisik": 250000, "selisih": 0}','127.0.0.1','2026-11-25 21:00:00'),
(1,2,6,'stok.penyesuaian','produk',11,'{"produk": "Latte Panas", "perubahan": 20, "alasan": "Pengiriman dari gudang pusat"}','127.0.0.1','2026-11-26 06:45:00'),
(1,1,5,'shift.buka','shift_kasir',9,'{"kas_awal": 200000}','127.0.0.1','2026-11-26 07:00:30'),
(1,3,7,'shift.buka','shift_kasir',10,'{"kas_awal": 150000}','127.0.0.1','2026-11-26 09:00:30'),
(1,3,7,'transaksi.konfirmasi','transaksi',13,'{"nomor": "TRX-261126-0001", "total": 36000, "metode": ["QRIS"]}','127.0.0.1','2026-11-26 09:57:00'),
(1,1,5,'transaksi.konfirmasi','transaksi',14,'{"nomor": "TRX-261126-0001", "total": 64000, "metode": ["Tunai"]}','127.0.0.1','2026-11-26 12:19:00'),
(1,1,5,'transaksi.konfirmasi','transaksi',15,'{"nomor": "TRX-261126-0002", "total": 70000, "metode": ["Tunai"]}','127.0.0.1','2026-11-26 13:30:00'),
(1,1,5,'shift.tutup','shift_kasir',9,'{"kas_diharapkan": 334000, "kas_fisik": 334000, "selisih": 0}','127.0.0.1','2026-11-26 14:00:00'),
(1,1,3,'shift.buka','shift_kasir',11,'{"kas_awal": 250000}','127.0.0.1','2026-11-26 14:00:30'),
(1,3,7,'shift.tutup','shift_kasir',10,'{"kas_diharapkan": 150000, "kas_fisik": 150000, "selisih": 0}','127.0.0.1','2026-11-26 17:00:00'),
(1,1,3,'transaksi.konfirmasi','transaksi',16,'{"nomor": "TRX-261126-0003", "total": 80000, "metode": ["QRIS"]}','127.0.0.1','2026-11-26 18:47:00'),
(1,1,1,'transaksi.refund','transaksi',16,'{"nomor": "TRX-261126-0003", "alasan": "Produk tidak sesuai pesanan"}','127.0.0.1','2026-11-26 19:04:00'),
(1,1,3,'transaksi.konfirmasi','transaksi',17,'{"nomor": "TRX-261126-0004", "total": 55000, "metode": ["QRIS"]}','127.0.0.1','2026-11-26 20:12:00'),
(1,1,3,'shift.tutup','shift_kasir',11,'{"kas_diharapkan": 250000, "kas_fisik": 250000, "selisih": 0}','127.0.0.1','2026-11-26 21:00:00'),
(1,1,2,'stok.penyesuaian','produk',22,'{"produk": "Biji Kopi Robusta Lampung 250g", "perubahan": 10, "alasan": "Pembelian biji kopi dari petani Lampung Barat"}','127.0.0.1','2026-11-27 06:50:00'),
(1,1,2,'shift.buka','shift_kasir',12,'{"kas_awal": 200000}','127.0.0.1','2026-11-27 07:00:30'),
(1,2,6,'shift.buka','shift_kasir',13,'{"kas_awal": 150000}','127.0.0.1','2026-11-27 09:00:30'),
(1,2,6,'transaksi.konfirmasi','transaksi',19,'{"nomor": "TRX-261127-0001", "total": 42000, "metode": ["Tunai", "QRIS"]}','127.0.0.1','2026-11-27 10:27:00'),
(1,1,2,'shift.tutup','shift_kasir',12,'{"kas_diharapkan": 200000, "kas_fisik": 200000, "selisih": 0}','127.0.0.1','2026-11-27 14:00:00'),
(1,1,5,'shift.buka','shift_kasir',14,'{"kas_awal": 250000}','127.0.0.1','2026-11-27 14:00:30'),
(1,1,5,'transaksi.konfirmasi','transaksi',20,'{"nomor": "TRX-261127-0002", "total": 158000, "metode": ["Tunai"]}','127.0.0.1','2026-11-27 15:51:00'),
(1,2,6,'shift.tutup','shift_kasir',13,'{"kas_diharapkan": 171000, "kas_fisik": 166000, "selisih": -5000}','127.0.0.1','2026-11-27 17:00:00'),
(1,1,5,'shift.tutup','shift_kasir',14,'{"kas_diharapkan": 408000, "kas_fisik": 408000, "selisih": 0}','127.0.0.1','2026-11-27 21:00:00'),
(1,1,4,'shift.buka','shift_kasir',15,'{"kas_awal": 200000}','127.0.0.1','2026-11-28 07:00:30'),
(1,3,7,'shift.buka','shift_kasir',16,'{"kas_awal": 150000}','127.0.0.1','2026-11-28 09:00:30'),
(1,1,4,'transaksi.konfirmasi','transaksi',21,'{"nomor": "TRX-261128-0001", "total": 44000, "metode": ["Tunai"]}','127.0.0.1','2026-11-28 09:46:00'),
(1,3,7,'transaksi.konfirmasi','transaksi',22,'{"nomor": "TRX-261128-0001", "total": 26000, "metode": ["QRIS"]}','127.0.0.1','2026-11-28 10:44:00');
INSERT INTO log_aktivitas (id_usaha,id_cabang,id_pengguna,aktivitas,entitas,id_entitas,detail,alamat_ip,dibuat_pada) VALUES
(1,1,4,'transaksi.konfirmasi','transaksi',23,'{"nomor": "TRX-261128-0002", "total": 35000, "metode": ["Transfer"]}','127.0.0.1','2026-11-28 11:50:00'),
(1,1,4,'transaksi.konfirmasi','transaksi',24,'{"nomor": "TRX-261128-0003", "total": 30000, "metode": ["QRIS"]}','127.0.0.1','2026-11-28 13:01:00'),
(1,1,4,'shift.tutup','shift_kasir',15,'{"kas_diharapkan": 244000, "kas_fisik": 244000, "selisih": 0}','127.0.0.1','2026-11-28 14:00:00'),
(1,1,3,'shift.buka','shift_kasir',17,'{"kas_awal": 250000}','127.0.0.1','2026-11-28 14:00:30'),
(1,1,3,'transaksi.konfirmasi','transaksi',25,'{"nomor": "TRX-261128-0004", "total": 46000, "metode": ["Tunai"]}','127.0.0.1','2026-11-28 16:29:00'),
(1,1,3,'transaksi.konfirmasi','transaksi',26,'{"nomor": "TRX-261128-0005", "total": 5000, "metode": ["Tunai"]}','127.0.0.1','2026-11-28 16:40:00'),
(1,3,7,'shift.tutup','shift_kasir',16,'{"kas_diharapkan": 150000, "kas_fisik": 150000, "selisih": 0}','127.0.0.1','2026-11-28 17:00:00'),
(1,1,3,'shift.tutup','shift_kasir',17,'{"kas_diharapkan": 301000, "kas_fisik": 301000, "selisih": 0}','127.0.0.1','2026-11-28 21:00:00'),
(1,1,2,'stok.penyesuaian','produk',3,'{"produk": "Croissant Butter", "perubahan": -2, "alasan": "Stock opname: kemasan rusak"}','127.0.0.1','2026-11-28 21:30:00'),
(1,1,2,'stok.penyesuaian','produk',4,'{"produk": "Roti Cokelat", "perubahan": -1, "alasan": "Stock opname: kedaluwarsa"}','127.0.0.1','2026-11-28 21:32:00'),
(1,1,2,'stok.penyesuaian','produk',6,'{"produk": "Air Mineral", "perubahan": -3, "alasan": "Konsumsi internal karyawan"}','127.0.0.1','2026-11-28 21:35:00'),
(1,3,7,'stok.penyesuaian','produk',20,'{"produk": "Cheesecake Slice", "perubahan": -1, "alasan": "Stock opname: selisih hitung fisik"}','127.0.0.1','2026-11-28 21:40:00'),
(1,1,3,'shift.buka','shift_kasir',18,'{"kas_awal": 200000}','127.0.0.1','2026-11-29 07:00:30'),
(1,2,6,'shift.buka','shift_kasir',19,'{"kas_awal": 150000}','127.0.0.1','2026-11-29 09:00:30'),
(1,1,3,'transaksi.konfirmasi','transaksi',27,'{"nomor": "TRX-261129-0001", "total": 16000, "metode": ["QRIS"]}','127.0.0.1','2026-11-29 12:37:00'),
(1,1,3,'shift.tutup','shift_kasir',18,'{"kas_diharapkan": 200000, "kas_fisik": 200000, "selisih": 0}','127.0.0.1','2026-11-29 14:00:00'),
(1,1,3,'shift.buka','shift_kasir',20,'{"kas_awal": 250000}','127.0.0.1','2026-11-29 14:00:30'),
(1,1,3,'transaksi.konfirmasi','transaksi',28,'{"nomor": "TRX-261129-0002", "total": 59000, "metode": ["Kartu"]}','127.0.0.1','2026-11-29 14:53:00'),
(1,2,6,'transaksi.konfirmasi','transaksi',29,'{"nomor": "TRX-261129-0001", "total": 95000, "metode": ["Tunai"]}','127.0.0.1','2026-11-29 15:14:00'),
(1,2,6,'shift.tutup','shift_kasir',19,'{"kas_diharapkan": 245000, "kas_fisik": 245000, "selisih": 0}','127.0.0.1','2026-11-29 17:00:00');
-- Selesai. Cek cepat: SELECT COUNT(*) FROM transaksi; (harus 30)
