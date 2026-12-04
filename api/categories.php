<?php
require __DIR__ . '/lib/catalog.php';
run_api(function () {
    $c = ctx(); $m = $_SERVER['REQUEST_METHOD']; $db = pdo();
    if ($m === 'GET') json_response(['ok'=>true, 'data'=>categories_list($c)]);
    only_methods('POST', 'PUT', 'DELETE');
    $d = request_json();
    if ($m === 'POST') {
        $name = v_str($d, 'nama_kategori', 100, true); $warna = v_str($d, 'warna', 20);
        $db->prepare("INSERT INTO kategori(id_usaha,nama_kategori,warna,status) VALUES(?,?,?,'aktif')")->execute([$c['usaha'], $name, $warna]);
        json_response(['ok'=>true, 'message'=>'Kategori ditambahkan.', 'id_kategori'=>(int)$db->lastInsertId(), 'data'=>categories_list($c)], 201);
    }
    $id = (int)($d['id_kategori'] ?? 0);
    if ($id <= 0) throw new HttpError(422, 'VALIDASI', 'ID kategori wajib diisi.');
    if ($m === 'PUT') {
        $name = v_str($d, 'nama_kategori', 100, true);
        $st = $db->prepare("UPDATE kategori SET nama_kategori=?, warna=COALESCE(?,warna) WHERE id_kategori=? AND id_usaha=? AND status='aktif'");
        $st->execute([$name, v_str($d, 'warna', 20), $id, $c['usaha']]);
        json_response(['ok'=>true, 'message'=>'Kategori diperbarui.', 'data'=>categories_list($c)]);
    }
    $q = $db->prepare("SELECT COUNT(*) FROM produk WHERE id_kategori=? AND id_usaha=? AND status='aktif'");
    $q->execute([$id, $c['usaha']]);
    if ((int)$q->fetchColumn()) throw new HttpError(409, 'KATEGORI_MASIH_DIPAKAI', 'Kategori masih memiliki produk aktif. Pindahkan produknya dulu.');
    $st = $db->prepare("UPDATE kategori SET status='nonaktif' WHERE id_kategori=? AND id_usaha=?");
    $st->execute([$id, $c['usaha']]);
    if (!$st->rowCount()) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Kategori tidak ditemukan.');
    json_response(['ok'=>true, 'message'=>'Kategori dinonaktifkan.', 'data'=>categories_list($c)]);
});
