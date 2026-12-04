<?php
require_once __DIR__ . '/app.php';
require_once __DIR__ . '/shifts_stock.php';

function product_to_ui(array $r): array {
    return ['id'=>(int)$r['id_produk'], 'sku'=>$r['sku'] ?? '', 'barcode'=>$r['barcode'], 'name'=>$r['nama_produk'], 'desc'=>$r['deskripsi'],
        'cat'=>$r['kategori'], 'catId'=>$r['id_kategori'] === null ? null : (int)$r['id_kategori'], 'price'=>rp_num($r['harga_jual']), 'cost'=>rp_num($r['harga_modal']),
        'track'=>(bool)(int)$r['pakai_stok'], 'stock'=>(float)$r['stok'], 'min'=>(float)$r['stok_minimum'], 'unit'=>$r['satuan'],
        'icon'=>$r['kode_visual'] ?: initials($r['nama_produk'])];
}
function initials(string $n): string {
    $w = preg_split('/\s+/', trim($n)); $s = u_upper(u_sub($w[0], 0, 1) . (isset($w[1]) ? u_sub($w[1], 0, 1) : u_sub($w[0], 1, 1)));
    return $s !== '' ? $s : '??';
}
function products_list(array $c): array {
    $st = pdo()->prepare("SELECT p.id_produk,p.sku,p.barcode,p.nama_produk,p.deskripsi,p.harga_jual,p.harga_modal,p.pakai_stok,p.stok_minimum,p.satuan,p.kode_visual,
            p.id_kategori, COALESCE(k.nama_kategori,'Tanpa kategori') AS kategori, COALESCE(s.jumlah_stok,0) AS stok
        FROM produk p LEFT JOIN kategori k ON k.id_kategori=p.id_kategori
        LEFT JOIN stok_cabang s ON s.id_produk=p.id_produk AND s.id_cabang=?
        WHERE p.id_usaha=? AND p.status='aktif' ORDER BY p.nama_produk");
    $st->execute([$c['cabang'], $c['usaha']]);
    return array_map('product_to_ui', $st->fetchAll());
}
function product_one(array $c, int $id): array {
    $r = array_values(array_filter(products_list($c), fn($p) => $p['id'] === $id));
    if (!$r) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Produk tidak ditemukan.');
    return $r[0];
}
function categories_list(array $c): array {
    $st = pdo()->prepare("SELECT k.id_kategori,k.nama_kategori,k.warna,
            (SELECT COUNT(*) FROM produk p WHERE p.id_kategori=k.id_kategori AND p.status='aktif') AS jumlah_produk
        FROM kategori k WHERE k.id_usaha=? AND k.status='aktif' ORDER BY k.nama_kategori");
    $st->execute([$c['usaha']]);
    return array_map(fn($r) => ['id'=>(int)$r['id_kategori'], 'name'=>$r['nama_kategori'], 'color'=>$r['warna'], 'count'=>(int)$r['jumlah_produk']], $st->fetchAll());
}
function users_list(array $c): array {
    $st = pdo()->prepare("SELECT p.id_pengguna,p.nama_lengkap,p.email,p.status,r.kode_peran,r.nama_peran
        FROM pengguna p JOIN anggota_usaha a ON a.id_pengguna=p.id_pengguna AND a.id_usaha=? JOIN peran r ON r.id_peran=a.id_peran
        ORDER BY (r.kode_peran='OWNER') DESC, p.nama_lengkap");
    $st->execute([$c['usaha']]);
    return array_map(fn($r) => ['id'=>(string)$r['id_pengguna'], 'name'=>$r['nama_lengkap'], 'email'=>$r['email'], 'role'=>$r['nama_peran'], 'status'=>$r['status']], $st->fetchAll());
}

/** Bidang produk yang boleh diubah klien (whitelist; tidak ada id_usaha/status dari klien). */
function product_fields(array $d, bool $partial = false): array {
    $name = v_str($d, 'nama_produk', 160, true);
    $price = v_num($d, 'harga_jual', 0, 1e10); $cost = v_num($d, 'harga_modal', 0, 1e10, false) ?? 0.0;
    $min = v_num($d, 'stok_minimum', 0, 1e9, false) ?? 0.0;
    return ['nama'=>$name, 'harga'=>dec(cents($price)), 'modal'=>dec(cents($cost)), 'min'=>$min,
        'sku'=>v_str($d, 'sku', 60), 'barcode'=>v_str($d, 'barcode', 100), 'desc'=>v_str($d, 'deskripsi', 1000),
        'unit'=>v_str($d, 'satuan', 30) ?? 'pcs', 'track'=>!empty($d['pakai_stok']) ? 1 : 0, 'visual'=>v_str($d, 'kode_visual', 30)];
}
function check_category(array $c, ?int $cat): void {
    if ($cat === null) return;
    $q = pdo()->prepare("SELECT COUNT(*) FROM kategori WHERE id_kategori=? AND id_usaha=? AND status='aktif'");
    $q->execute([$cat, $c['usaha']]);
    if (!(int)$q->fetchColumn()) throw new HttpError(422, 'VALIDASI', 'Kategori tidak ditemukan pada usaha ini.');
}
