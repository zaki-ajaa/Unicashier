<?php
require __DIR__ . '/lib/transactions.php';
run_api(function () {
    $c = ctx();
    if (method_is('GET')) {
        if (isset($_GET['nomor'])) json_response(['ok'=>true, 'data'=>tx_find($c, (string)$_GET['nomor'])]);
        $f = ['limit'=>(int)($_GET['limit'] ?? 500)];
        if (isset($_GET['status'])) {
            if (!in_array($_GET['status'], ['Menunggu', 'Selesai', 'Refund', 'Dibatalkan'], true)) throw new HttpError(422, 'VALIDASI', 'Status tidak valid.');
            $f['status'] = $_GET['status'];
        }
        if (isset($_GET['since'])) $f['since'] = (int)$_GET['since'];
        json_response(['ok'=>true, 'data'=>tx_query($c, $f)]);
    }
    only_methods('POST');
    $d = request_json();
    $aksi = $d['action'] ?? 'buat';
    if ($aksi === 'buat') {
        $r = tx_create($d, $c);
        $dup = !empty($r['duplikat']);
        json_response(['ok'=>true, 'message'=>$dup ? 'Pesanan sudah pernah dibuat (permintaan ganda diabaikan).' : ($r['status'] === 'Selesai' ? 'Pesanan dibuat dan pembayaran dikonfirmasi.' : 'Pesanan dibuat, menunggu konfirmasi pembayaran.'), 'data'=>$r], $dup ? 200 : 201);
    }
    $nomor = v_str($d, 'nomor', 40, true);
    if ($aksi === 'konfirmasi') json_response(['ok'=>true, 'message'=>'Pembayaran dikonfirmasi.', 'data'=>tx_confirm($nomor, $d, $c)]);
    if (in_array($aksi, ['batal', 'void', 'refund'], true)) {
        $label = ['batal'=>'Pesanan dibatalkan.', 'void'=>'Transaksi di-void.', 'refund'=>'Transaksi direfund.'][$aksi];
        json_response(['ok'=>true, 'message'=>$label, 'data'=>tx_cancel($nomor, $aksi, $d, $c)]);
    }
    throw new HttpError(422, 'VALIDASI', 'action tidak dikenal.');
});
