<?php
require __DIR__ . '/lib/catalog.php';
run_api(function () {
    $c = ctx(); $m = $_SERVER['REQUEST_METHOD']; $db = pdo();
    if ($m === 'GET') json_response(['ok'=>true, 'data'=>products_list($c)]);
    only_methods('POST', 'PUT', 'DELETE');
    $d = request_json();
    if ($m === 'POST') {
        $f = product_fields($d);
        $cat = isset($d['id_kategori']) && $d['id_kategori'] !== '' ? (int)$d['id_kategori'] : null;
        check_category($c, $cat);
        $stokAwal = v_num($d, 'stok_awal', 0, 1e9, false) ?? 0.0;
        $id = with_tx(function (PDO $db) use ($c, $f, $cat, $stokAwal) {
            $db->prepare("INSERT INTO produk(id_usaha,id_kategori,sku,barcode,nama_produk,deskripsi,harga_jual,harga_modal,pakai_stok,stok_minimum,satuan,kode_visual,status) VALUES(?,?,?,?,?,?,?,?,?,?,?,?, 'aktif')")
               ->execute([$c['usaha'], $cat, $f['sku'], $f['barcode'], $f['nama'], $f['desc'], $f['harga'], $f['modal'], $f['track'], $f['min'], $f['unit'], $f['visual'] ?: initials($f['nama'])]);
            $id = (int)$db->lastInsertId();
            // Baris stok 0 untuk setiap cabang (pengganti trigger)
            $db->prepare('INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok) SELECT id_cabang,?,0 FROM cabang WHERE id_usaha=?')->execute([$id, $c['usaha']]);
            if ($f['track'] && $stokAwal > 0) {
                $db->prepare('SELECT id_stok FROM stok_cabang WHERE id_cabang=? AND id_produk=? FOR UPDATE')->execute([$c['cabang'], $id]);
                $db->prepare('UPDATE stok_cabang SET jumlah_stok=? WHERE id_cabang=? AND id_produk=?')->execute([$stokAwal, $c['cabang'], $id]);
                $db->prepare("INSERT INTO riwayat_stok(id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan) VALUES(?,?,?,'masuk',?,0,?,'produk','Stok awal produk baru')")
                   ->execute([$c['cabang'], $id, $c['user_id'], $stokAwal, $stokAwal]);
            }
            audit('produk.buat', 'produk', $id, ['nama'=>$f['nama'], 'harga'=>(float)$f['harga']]);
            return $id;
        });
        json_response(['ok'=>true, 'message'=>'Produk berhasil ditambahkan.', 'id_produk'=>$id, 'data'=>product_one($c, $id)], 201);
    }
    $id = (int)($d['id_produk'] ?? 0);
    if ($id <= 0) throw new HttpError(422, 'VALIDASI', 'ID produk wajib diisi.');
    if ($m === 'PUT') {
        $f = product_fields($d);
        $cat = isset($d['id_kategori']) && $d['id_kategori'] !== '' ? (int)$d['id_kategori'] : null;
        check_category($c, $cat);
        with_tx(function (PDO $db) use ($c, $f, $cat, $id) {
            $o = $db->prepare("SELECT harga_jual,harga_modal FROM produk WHERE id_produk=? AND id_usaha=? AND status='aktif' FOR UPDATE");
            $o->execute([$id, $c['usaha']]);
            $old = $o->fetch();
            if (!$old) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Produk tidak ditemukan.');
            $db->prepare('UPDATE produk SET id_kategori=?, sku=?, barcode=?, nama_produk=?, deskripsi=?, harga_jual=?, harga_modal=?, pakai_stok=?, stok_minimum=?, satuan=? WHERE id_produk=? AND id_usaha=?')
               ->execute([$cat, $f['sku'], $f['barcode'], $f['nama'], $f['desc'], $f['harga'], $f['modal'], $f['track'], $f['min'], $f['unit'], $id, $c['usaha']]);
            if (cents($old['harga_jual']) !== cents($f['harga']) || cents($old['harga_modal']) !== cents($f['modal']))
                audit('produk.ubah_harga', 'produk', $id, ['jual_dari'=>(float)$old['harga_jual'], 'jual_ke'=>(float)$f['harga'], 'modal_dari'=>(float)$old['harga_modal'], 'modal_ke'=>(float)$f['modal']]);
        });
        json_response(['ok'=>true, 'message'=>'Produk berhasil diperbarui.', 'data'=>product_one($c, $id)]);
    }
    $st = $db->prepare("UPDATE produk SET status='nonaktif' WHERE id_produk=? AND id_usaha=? AND status='aktif'");
    $st->execute([$id, $c['usaha']]);
    if (!$st->rowCount()) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Produk tidak ditemukan atau sudah nonaktif.');
    audit('produk.nonaktif', 'produk', $id);
    json_response(['ok'=>true, 'message'=>'Produk dinonaktifkan (data historis tetap aman).']);
});
