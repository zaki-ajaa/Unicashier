<?php
require __DIR__ . '/lib/catalog.php';
run_api(function () {
    $c = ctx();
    if (method_is('GET')) {
        $pid = (int)($_GET['id_produk'] ?? 0);
        if ($pid <= 0) throw new HttpError(422, 'VALIDASI', 'id_produk wajib diisi.');
        json_response(['ok'=>true, 'data'=>stock_movements($c, $pid, (int)($_GET['limit'] ?? 30))]);
    }
    only_methods('POST');
    $r = stock_adjust(request_json(), $c);
    json_response(['ok'=>true, 'message'=>'Stok berhasil disesuaikan.', 'data'=>$r]);
});
