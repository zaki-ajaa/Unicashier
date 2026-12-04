<?php
require __DIR__ . '/lib/transactions.php';
require __DIR__ . '/lib/catalog.php';
// Satu panggilan untuk memuat seluruh data awal antarmuka (katalog, shift, transaksi 12 bulan).
run_api(function () {
    only_methods('GET');
    $c = ctx(); $cf = cfg();
    $since = time() - 366 * 86400;
    json_response(['ok'=>true, 'demo_mode'=>true,
        'session'=>['role'=>$c['role'], 'userId'=>(string)$c['user_id'], 'userName'=>$c['user_name'], 'usaha'=>$c['nama_usaha'], 'cabang'=>$c['nama_cabang']],
        'categories'=>categories_list($c), 'products'=>products_list($c), 'users'=>users_list($c),
        'shift'=>shift_to_ui(shift_open_row(pdo(), $c)), 'closings'=>shift_history($c),
        'transactions'=>tx_query($c, ['since'=>$since, 'limit'=>(int)$cf['state_max_transaksi']]), 'serverTime'=>time() * 1000]);
});
