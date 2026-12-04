<?php
// Di Vercel nilai dibaca dari Environment Variables; di XAMPP memakai nilai cadangan (default).
// JANGAN menulis password database cloud di file ini.
return [
    'host' => getenv('DB_HOST') ?: '127.0.0.1',
    'port' => (int)(getenv('DB_PORT') ?: 3306),
    'database' => getenv('DB_NAME') ?: 'unicashier',
    'username' => getenv('DB_USER') ?: 'root',
    'password' => getenv('DB_PASSWORD') ?: '',
    // true untuk database cloud (TiDB mewajibkan koneksi TLS)
    'ssl' => getenv('DB_SSL') === 'true',
    // Konteks demo (BELUM ADA LOGIN). ID dari database/03_demo_data.sql pada database baru.
    'demo_usaha_id' => 1,
    'demo_cabang_id' => 1,
    // Peran di antarmuka (Admin/Owner) dipetakan ke akun demo ini lewat header X-Demo-Role.
    'demo_owner_email' => 'owner@unicashier.test',
    'demo_admin_email' => 'admin@unicashier.test',
    // Autentikasi: 'login' = wajib masuk (sesi PHP, default); 'demo' = tanpa login, peran dari header X-Demo-Role (HANYA uji lokal).
    // Variabel lingkungan UNICASHIER_AUTH=demo dapat dipakai untuk menjalankan tes lama tanpa login.
    'auth_mode' => getenv('UNICASHIER_AUTH') ?: 'login',
    // Pembatasan percobaan masuk gagal per sesi browser (sederhana; untuk produksi tambahkan pembatasan per IP di server web).
    'login_max_gagal' => 5,
    'login_kunci_detik' => 60,
    // Zona waktu sesi database (WIB). Samakan dengan zona waktu usaha.
    'db_timezone' => '+07:00',
    // Jumlah maksimum transaksi (12 bulan terakhir) yang dimuat ke dashboard.
    'state_max_transaksi' => (int)(getenv('STATE_MAX_TRANSAKSI') ?: 2000),
];
