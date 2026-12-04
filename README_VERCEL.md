# Deploy Unicashier: Vercel + TiDB Cloud

## 1. Database (TiDB Cloud)
1. Daftar di tidbcloud.com, buat instance **Starter** (MySQL, gratis), region **Singapore**. Biarkan spending limit 0.
2. Buka **SQL Editor**. Jalankan seluruh isi `database/tidb/01_schema.sql`, lalu `database/tidb/02_demo_data.sql`.
3. Klik **Connect**, buat password. Catat Host, Port, User, Password.

## 2. Vercel
1. vercel.com -> **Add New Project** -> import repo, pilih branch `versi-vercel`.
   Jika branch tidak bisa dipilih saat import: setelah project dibuat, ubah di Settings (Production Branch) lalu redeploy.
2. Framework preset: **Container** (terdeteksi dari `Dockerfile.vercel`).
3. Isi **Environment Variables**:

| Name | Value |
|---|---|
| DB_HOST | host dari TiDB |
| DB_PORT | 4000 |
| DB_NAME | unicashier |
| DB_USER | user dari TiDB (lengkap dengan awalannya) |
| DB_PASSWORD | password dari TiDB |
| DB_SSL | true |

4. Deploy. Jika variabel diubah setelahnya, lakukan **Redeploy**.

## 3. Tes
1. `/api/health.php` harus menampilkan `"ok":true` dan jumlah_produk 10.
2. Login `owner@unicashier.test` / `owner123`, kasir `admin@unicashier.test` / `kasir123`.
3. Masuk sebagai Admin: buka shift, jual 2 barang, cek stok berkurang 2.
4. Batalkan pesanan yang belum dibayar, cek stok kembali.

## 4. Ganti password demo (wajib, password demo ada di repo publik)
Di terminal Mac: `htpasswd -nBC 10 x` lalu ketik password baru. Salin bagian setelah `x:`.
Di SQL Editor TiDB:

    UPDATE unicashier.pengguna SET kata_sandi='HASIL_HASH' WHERE email='owner@unicashier.test';

Ulangi untuk admin@, dina@, raka@.

## Catatan
- Container Runtime Vercel masih berstatus Beta.
- Server tidur bila lama tidak diakses, jadi permintaan pertama bisa lambat.
- Versi dengan trigger untuk tugas basis data tetap ada di branch `main`.
