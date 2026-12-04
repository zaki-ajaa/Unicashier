<?php
require __DIR__ . '/lib/app.php';
run_api(function () {
    $db = pdo(); $cf = cfg();
    $row = $db->query('SELECT DATABASE() AS database_name, VERSION() AS mysql_version')->fetch();
    $c = null;
    if (auth_mode() === 'demo') $c = ctx();
    json_response(['ok'=>true, 'message'=>'Koneksi UniCashier ke MySQL berhasil.', 'database'=>$row['database_name'], 'mysql_version'=>$row['mysql_version'],
        'jumlah_produk'=>(int)$db->query("SELECT COUNT(*) FROM produk WHERE status='aktif'")->fetchColumn(),
        'jumlah_transaksi'=>(int)$db->query('SELECT COUNT(*) FROM transaksi')->fetchColumn(),
        'demo_usaha_id'=>$cf['demo_usaha_id'], 'demo_cabang_id'=>$cf['demo_cabang_id'], 'pengguna_demo'=>$c ? $c['user_name'] : null, 'peran_demo'=>$c ? $c['role'] : null, 'mode'=>auth_mode() === 'login' ? 'login-sesi' : 'demo-tanpa-login']);
});
