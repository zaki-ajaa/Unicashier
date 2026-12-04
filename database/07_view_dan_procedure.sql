-- =========================================================
-- UNICASHIER
-- FILE 07: VIEW DAN STORED PROCEDURE
-- Jalankan setelah file 01 sampai 06.
-- Database: MySQL / MariaDB (InnoDB)
-- =========================================================

-- =========================================================
-- 1. VIEW: PRODUK TERLARIS
-- Menampilkan jumlah produk terjual, jumlah transaksi,
-- dan pendapatan dari transaksi yang sudah selesai.
-- =========================================================

CREATE OR REPLACE VIEW v_produk_terlaris AS
SELECT
    p.id_produk,
    p.nama_produk,
    COALESCE(k.nama_kategori, 'Tanpa Kategori') AS nama_kategori,
    SUM(dt.jumlah) AS total_terjual,
    COUNT(DISTINCT t.id_transaksi) AS jumlah_transaksi,
    SUM(dt.total_baris) AS total_pendapatan
FROM detail_transaksi AS dt
INNER JOIN transaksi AS t
    ON t.id_transaksi = dt.id_transaksi
INNER JOIN produk AS p
    ON p.id_produk = dt.id_produk
LEFT JOIN kategori AS k
    ON k.id_kategori = p.id_kategori
WHERE t.status = 'Selesai'
GROUP BY
    p.id_produk,
    p.nama_produk,
    k.nama_kategori;


-- =========================================================
-- 2. STORED PROCEDURE: PENYESUAIAN STOK
-- Nilai positif = menambah stok.
-- Nilai negatif = mengurangi stok.
-- Stok baru dan riwayatnya disimpan dalam satu transaksi.
-- =========================================================

DROP PROCEDURE IF EXISTS sp_penyesuaian_stok;

DELIMITER $$

CREATE PROCEDURE sp_penyesuaian_stok(
    IN p_id_cabang BIGINT UNSIGNED,
    IN p_id_produk BIGINT UNSIGNED,
    IN p_jumlah_perubahan DECIMAL(15,3),
    IN p_id_pengguna BIGINT UNSIGNED,
    IN p_catatan TEXT
)
BEGIN
    DECLARE v_stok_sebelum DECIMAL(15,3) DEFAULT NULL;
    DECLARE v_stok_sesudah DECIMAL(15,3) DEFAULT NULL;
    DECLARE v_stok_ditemukan BOOLEAN DEFAULT TRUE;

    -- Jika terjadi kesalahan SQL, batalkan transaksi.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Menangani kondisi ketika data stok tidak ditemukan.
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_stok_ditemukan = FALSE;

    IF p_jumlah_perubahan IS NULL OR p_jumlah_perubahan = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Jumlah perubahan stok tidak boleh nol atau NULL';
    END IF;

    START TRANSACTION;

    -- Ambil stok saat ini sekaligus kunci barisnya.
    SELECT jumlah_stok
      INTO v_stok_sebelum
      FROM stok_cabang
     WHERE id_cabang = p_id_cabang
       AND id_produk = p_id_produk
     FOR UPDATE;

    IF v_stok_ditemukan = FALSE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Data stok untuk cabang dan produk tidak ditemukan';
    END IF;

    SET v_stok_sesudah = v_stok_sebelum + p_jumlah_perubahan;

    IF v_stok_sesudah < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Penyesuaian gagal karena stok tidak mencukupi';
    END IF;

    -- Perbarui jumlah stok.
    UPDATE stok_cabang
       SET jumlah_stok = v_stok_sesudah
     WHERE id_cabang = p_id_cabang
       AND id_produk = p_id_produk;

    -- Simpan catatan perubahan stok.
    INSERT INTO riwayat_stok (
        id_cabang,
        id_produk,
        id_pengguna,
        tipe,
        jumlah_perubahan,
        stok_sebelum,
        stok_sesudah,
        referensi_tipe,
        catatan
    )
    VALUES (
        p_id_cabang,
        p_id_produk,
        p_id_pengguna,
        'penyesuaian',
        p_jumlah_perubahan,
        v_stok_sebelum,
        v_stok_sesudah,
        'penyesuaian',
        p_catatan
    );

    COMMIT;
END$$

DELIMITER ;


-- =========================================================
-- 3. CONTOH PENGUJIAN
-- Jalankan perintah di bawah secara terpisah setelah
-- memastikan ID cabang, produk, dan pengguna tersedia.
-- =========================================================

-- Melihat daftar produk terlaris:
-- SELECT *
-- FROM v_produk_terlaris
-- ORDER BY total_terjual DESC;

-- Contoh menambah stok sebanyak 10:
-- CALL sp_penyesuaian_stok(1, 1, 10, 1, 'Penambahan stok');

-- Contoh mengurangi stok sebanyak 2:
-- CALL sp_penyesuaian_stok(1, 1, -2, 1, 'Pengurangan stok');


-- =========================================================
-- 4. VERIFIKASI OBJEK DATABASE
-- =========================================================

-- SHOW FULL TABLES WHERE Table_type = 'VIEW';
-- SHOW PROCEDURE STATUS WHERE Db = DATABASE();
