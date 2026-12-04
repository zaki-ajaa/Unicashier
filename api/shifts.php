<?php
require __DIR__ . '/lib/shifts_stock.php';
run_api(function () {
    $c = ctx();
    if (method_is('GET')) {
        json_response(['ok'=>true, 'shift'=>shift_to_ui(shift_open_row(pdo(), $c)), 'riwayat'=>shift_history($c)]);
    }
    only_methods('POST');
    $d = request_json();
    $aksi = $d['action'] ?? '';
    if ($aksi === 'buka') json_response(['ok'=>true, 'message'=>'Shift dibuka.', 'shift'=>shift_open($d, $c)], 201);
    if ($aksi === 'tutup') {
        $r = shift_close($d, $c);
        json_response(['ok'=>true, 'message'=>'Shift ditutup, closing tersimpan.', 'closing'=>$r, 'riwayat'=>shift_history($c)]);
    }
    throw new HttpError(422, 'VALIDASI', "action harus 'buka' atau 'tutup'.");
});
