# Uji otomatis UniCashier

Dijalankan terhadap backend PHP + MySQL **sungguhan** (database dibuat ulang tiap kali; jangan jalankan pada database berisi data penting).

## Prasyarat
Python 3, Node.js 18+, klien `mysql` di PATH, PHP 8+, dan `npm i jsdom@24` (hanya untuk uji UI).

## Cara menjalankan
1. Buat ulang database: `mysql -e "DROP DATABASE IF EXISTS unicashier"` lalu impor `database/01..03*.sql` berurutan.
2. Jalankan server: `PHP_CLI_SERVER_WORKERS=6 php -S 127.0.0.1:8080 -t .` (dari folder proyek; worker banyak diperlukan untuk uji balapan).
3. Uji API: `python3 tests/test_api.py` (76 skenario).
4. Buat ulang database lagi (langkah 1), lalu uji UI: `node tests/e2e_ui.js` (50 skenario, memakai `index.html` + skrip asli di DOM virtual).

Akun MySQL yang dipakai mengikuti `api/config.php` (root tanpa password, seperti XAMPP).
Catatan: skenario balapan stok memakai produk id 8 (stok demo 9) dan id 10; jangan ubah data demo bila ingin hasilnya sama.
