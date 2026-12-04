# Unicashier

Aplikasi kasir (Point of Sale) berbasis web untuk usaha kecil seperti kafe dan UMKM. Frontend memakai HTML, CSS, dan JavaScript, sedangkan backend berupa API PHP dengan database MySQL.

## Fitur

- Login pengguna
- Manajemen produk dan kategori
- Manajemen stok
- Transaksi penjualan dan riwayat transaksi
- Manajemen shift kasir
- Manajemen pengguna
- Layar tampilan pelanggan (`display.html`)
- Modul layar dan kafe (pesanan dengan nama pemesan)

> Sesuaikan daftar fitur di atas dengan kondisi aplikasimu yang sebenarnya.

## Teknologi

- Frontend: HTML, CSS, JavaScript
- Backend: PHP (API di folder `api/`)
- Database: MySQL / MariaDB
- Testing: Python (`tests/test_api.py`) dan Node.js (`tests/e2e_ui.js`)

## Struktur Proyek

```
Unicashier/
├── api/                  # Endpoint API PHP (auth, products, categories, stock, shifts, transactions, users, dll.)
│   └── lib/              # Fungsi pendukung
├── database/             # File SQL (jalankan berurutan)
│   ├── 01_unicashier_schema.sql
│   ├── 02_modul_layar_dan_kafe.sql
│   ├── 03_demo_data.sql
│   ├── 04_data_sampel_uas.sql
│   ├── 05_login.sql
│   └── 06_nama_pemesan.sql
├── tests/                # Skrip pengujian
├── index.html            # Halaman utama kasir
├── display.html          # Layar tampilan pelanggan
├── app.js                # Logika utama aplikasi
├── api-client.js         # Pemanggil API dari frontend
├── pages-extra.js        # Halaman tambahan
├── styles.css            # Gaya utama
├── display.css / display.js
└── upgrade.css
```

## Cara Menjalankan (Lokal dengan XAMPP)

1. Install [XAMPP](https://www.apachefriends.org/) lalu jalankan **Apache** dan **MySQL**.
2. Salin folder proyek ini ke `htdocs/` (misalnya `htdocs/Unicashier`).
3. Buka phpMyAdmin (`http://localhost/phpmyadmin`), buat database baru (misalnya `unicashier`).
4. Import file SQL di folder `database/` **secara berurutan** dari `01_` sampai `06_`.
5. Sesuaikan koneksi database di `api/config.php` (host, nama database, user, password).
6. Buka `http://localhost/Unicashier/` di browser.

## Konfigurasi

Jangan menyimpan password database asli di repository publik. Gunakan nilai contoh di `api/config.php` dan ubah sesuai lingkungan masing-masing.

## Pengujian

```bash
# Tes API (Python)
python tests/test_api.py

# Tes UI end-to-end (Node.js)
node tests/e2e_ui.js
```

Detail lengkap ada di `tests/README.md`.

## Deploy

Karena memakai PHP dan MySQL, aplikasi ini perlu hosting yang mendukung keduanya (misalnya shared hosting atau VPS). Langkah umum: upload kode, buat database di hosting, import file SQL, lalu ubah `api/config.php`.

## Pembuat

Dibuat oleh [zaki-ajaa](https://github.com/zaki-ajaa).
