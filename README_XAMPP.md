# UniCashier — Menjalankan dengan XAMPP (versi dinamis)

Sistem kini **terhubung penuh ke MySQL**: produk, stok, shift, transaksi, closing, dan dashboard semuanya berasal dari database. Tidak ada lagi data simulasi. Tampilan tetap sama.

## A. Persiapan
1. Install XAMPP (PHP 8.0+).
2. Ekstrak folder `UniCashier_Prototype_v2` ke `C:\xampp\htdocs\unicashier`.
3. Jalankan **Apache** dan **MySQL** di XAMPP Control Panel, lalu buka `http://localhost/phpmyadmin`.

## B. Import database (urutan wajib, pada database BARU)
Jika sebelumnya sudah pernah mengimpor versi lama, **hapus dulu database `unicashier`** (tab Operations/Operasi > Drop) karena strukturnya berubah. Lalu import satu per satu:
1. `database/01_unicashier_schema.sql`
2. `database/03_demo_data.sql` (10 produk + stok awal dan akun demo yang bisa login, kata sandi di-hash bcrypt)
3. Untuk database lama yang sudah memakai skema sebelumnya, backup dahulu lalu jalankan `database/04_nama_pemesan.sql` satu kali untuk memigrasikan nama pemesan dan menghapus tabel yang tidak dipakai.
4. Untuk database lama yang akun demonya masih bertanda `!demo-tanpa-login`, jalankan `database/05_login.sql` satu kali (kata sandi yang sudah Anda ubah tidak ditimpa).

## C. Konfigurasi
Buka `api/config.php` (bawaan XAMPP: host `127.0.0.1`, port `3306`, user `root`, password kosong).

## D. Uji koneksi
`http://localhost/unicashier/api/health.php` harus menampilkan `"ok": true`.

## E. Pakai aplikasi
Buka **`http://localhost/unicashier/`** (bukan klik `index.html`). Jika backend tidak terjangkau, aplikasi menampilkan pesan "Backend belum terhubung" dan tidak menampilkan data palsu.

### Alur simulasi transaksi (tanpa payment gateway)
1. **Closing Kasir > Buka shift** (saldo awal laci).
2. **Kasir**: pilih produk, diskon (opsional), nama pemesan (opsional), lalu **Bayar**. Ada dua pilihan:
   - **Konfirmasi pembayaran**: uang sudah diterima (tunai, atau pelanggan sudah membayar lewat perangkat QRIS/EDC/transfer di luar sistem). Isi no. referensi bila ada. Transaksi langsung **Selesai**.
   - **Bayar nanti**: pesanan dibuat berstatus **Menunggu** (stok sudah dikurangi). Setelah uang diterima, buka **Transaksi > aksi baris > Konfirmasi pembayaran diterima**.
3. **Mode pelanggan** (layar swalayan): pelanggan memilih menu lalu mendapat nomor antrean. Pesanan masuk ke kasir sebagai **Menunggu** (muncul otomatis ±6 detik, juga dari perangkat lain). Kasir mengonfirmasi setelah pembayaran diterima.
4. **Batalkan pesanan** (status Menunggu) mengembalikan stok. **Refund/Void** hanya Owner (ganti peran di menu akun), mengembalikan stok dan wajib alasan.
5. **Closing**: hitung uang fisik per pecahan. Selisih wajib diberi catatan. Closing **ditolak** bila masih ada pesanan Menunggu.

Dashboard dan laporan terisi dari transaksi yang Anda buat. Biaya operasional di dashboard masih angka tetap (belum ada modul pengeluaran).

## Login dan akun demo
Aplikasi meminta login (sesi PHP, cookie HttpOnly + SameSite=Lax). Peran **ditegakkan di server**; layar login hanya memudahkan memilih akun.

| Peran | Email | Kata sandi |
|---|---|---|
| Admin/Kasir | `admin@unicashier.test`, `dina@unicashier.test`, `raka@unicashier.test` | `kasir123` |
| Owner | `owner@unicashier.test` | `owner123` |

- **Ganti kata sandi demo** sebelum dipakai di luar uji lokal, dan ubah `DEMO_HINT` di `app.js` menjadi `false` agar akun demo tidak tampil di layar login.
- Pembatasan percobaan masuk hanya per sesi browser (5 kali gagal = kunci 60 detik). Untuk internet publik tambahkan pembatasan per IP, HTTPS, dan CSRF token.
- Layar pelanggan (`#kiosk`) dibuka dari perangkat yang sudah login sebagai Admin/Kasir.
- Mode lama tanpa login hanya untuk uji lokal: set `'auth_mode' => 'demo'` di `api/config.php` (atau variabel lingkungan `UNICASHIER_AUTH=demo`).
- **Alur shift:** Kasir wajib membuka shift (hitung kas awal) sebelum transaksi, lalu menutup shift di akhir hari. Halaman Kasir menampilkan bagian "Buka shift untuk mulai transaksi" bila shift tertutup.

## Catatan teknis
- Satu laci kas per cabang: hanya satu shift terbuka pada satu waktu.
- Zona waktu sesi database diatur WIB (`db_timezone` di config).
- Layar pelanggan kedua (`display.html`, `Ctrl+Shift+D`) masih memakai mekanisme browser lokal (satu perangkat). Lintas perangkat memerlukan WebSocket/SSE (Tahap 5).
- Dashboard memuat transaksi 12 bulan terakhir (maks. `state_max_transaksi`). Untuk volume besar perlu agregasi di server.
- Uji otomatis ada di folder `tests/`.

## Versi final (9 Nov 2026) — antarmuka terhubung database
`index.html`, `app.js`, `pages-extra.js`, `api-client.js`, `styles.css`, `upgrade.css` sudah termasuk. Tidak perlu patch tambahan.
- **Mode pelanggan** (menu "Mode pelanggan" atau `http://localhost/<folder>/#kiosk`): pelanggan memilih menu, mengisi nama (opsional), memilih cara bayar di kasir, lalu **Kirim pesanan ke kasir**. Pesanan masuk database dengan status *Menunggu* dan nomor antrean (A001, A002, …).
- **Kasir** melihat pesanan itu otomatis (sinkronisasi tiap 6 detik, ada notifikasi dan banner "pesanan menunggu pembayaran"), lalu menekan **Konfirmasi**, memilih metode dan jumlah diterima. Status berubah menjadi *Selesai*. Pesanan yang tidak jadi dapat **Batalkan** (stok kembali).
- Closing kasir ditolak server selama masih ada pesanan *Menunggu*.
- Pelanggan = **nama pemesan** (opsional, kolom `transaksi.nama_pemesan`). Menu Kategori dan Pelanggan dihapus; kategori baru dibuat dari form Produk.
- Akun: **Admin/Kasir** (Kasir, Transaksi, Closing kasir, Mode pelanggan, Produk, Stok) dan **Owner** (Dashboard, Transaksi, Laporan, Produk, Stok, Pengguna, Pengaturan). Refund/void hanya Owner.
Database lama: jalankan `database/04_nama_pemesan.sql` sekali. Database baru: import 01, 02, 03 saja.
