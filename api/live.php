<?php
require __DIR__ . '/lib/transactions.php';
require __DIR__ . '/lib/catalog.php';
// Sinkronisasi ringan (dipanggil berkala oleh antarmuka): stok, shift, dan transaksi 24 jam terakhir.
run_api(function () {
    only_methods('GET');
    $c = ctx();
    json_response(['ok'=>true,
        'session'=>['role'=>$c['role'], 'userId'=>(string)$c['user_id'], 'userName'=>$c['user_name'], 'usaha'=>$c['nama_usaha'], 'cabang'=>$c['nama_cabang']],
        'products'=>products_list($c), 'shift'=>shift_to_ui(shift_open_row(pdo(), $c)),
        'transactions'=>tx_query($c, ['since'=>time() - 86400, 'limit'=>1000]), 'serverTime'=>time() * 1000]);
});
