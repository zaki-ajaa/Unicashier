<?php
require_once __DIR__ . '/app.php';
require_once __DIR__ . '/shifts_stock.php';

/**
 * ALUR PESANAN (tanpa payment gateway):
 *   1. Pesanan dibuat  -> status Menunggu, stok langsung dikurangi (oleh PHP), belum ada pembayaran tercatat.
 *   2. Pembayaran terjadi DI LUAR sistem (uang tunai / perangkat QRIS / EDC / transfer).
 *   3. Kasir mengonfirmasi -> baris pembayaran dicatat, status Selesai.
 *   Menunggu -> Dibatalkan (stok kembali) | Selesai -> Refund atau Dibatalkan (void; khusus Owner; stok kembali).
 */

const UC_METODE = ['Tunai', 'QRIS', 'Transfer', 'Kartu'];

function tx_next_number(PDO $db, int $cabang, string $jenis, string $tanggal): int {
    $db->prepare('INSERT INTO penomoran(id_cabang,jenis,tanggal,terakhir) VALUES(?,?,?,1)
                  ON DUPLICATE KEY UPDATE terakhir=terakhir+1')->execute([$cabang, $jenis, $tanggal]);
    $st = $db->prepare('SELECT terakhir FROM penomoran WHERE id_cabang=? AND jenis=? AND tanggal=? FOR UPDATE');
    $st->execute([$cabang, $jenis, $tanggal]);
    return (int)$st->fetchColumn();
}

/** Cek, kurangi, dan catat stok untuk satu baris penjualan (pengganti trigger). Wajib di dalam transaksi DB. */
function tx_stock_deduct(PDO $db, int $cabang, int $pid, float $qty, int $idTx, int $userId): void {
    $st = $db->prepare('SELECT jumlah_stok FROM stok_cabang WHERE id_cabang=? AND id_produk=? FOR UPDATE');
    $st->execute([$cabang, $pid]);
    $row = $st->fetch();
    $before = $row ? (float)$row['jumlah_stok'] : 0.0;
    $after = round($before - $qty, 3);
    if (!$row || $after < 0) throw new HttpError(409, 'STOK_KURANG', 'Stok tidak mencukupi pada cabang transaksi', ['id_produk'=>$pid, 'stok'=>$before]);
    $db->prepare('UPDATE stok_cabang SET jumlah_stok=? WHERE id_cabang=? AND id_produk=?')->execute([$after, $cabang, $pid]);
    $db->prepare("INSERT INTO riwayat_stok(id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan)
        VALUES(?,?,?,'penjualan',?,?,?,'transaksi',?,'Pengurangan stok dari penjualan')")->execute([$cabang, $pid, $userId, -$qty, $before, $after, $idTx]);
}

/** Catat perubahan status transaksi (pengganti trigger). */
function tx_log_status(PDO $db, int $idTx, string $lama, string $baru, int $userId, ?string $alasan = null): void {
    $db->prepare('INSERT INTO riwayat_status_transaksi(id_transaksi,status_sebelumnya,status_baru,id_pengguna,alasan) VALUES(?,?,?,?,?)')
       ->execute([$idTx, $lama, $baru, $userId, $alasan]);
}

/** Validasi & normalisasi daftar pembayaran; total alokasi harus sama persis dengan tagihan. */
function parse_payments($payments, int $totalCents): array {
    if (!is_array($payments) || !$payments || count($payments) > 10) throw new HttpError(422, 'VALIDASI', 'Rincian pembayaran wajib diisi (maksimal 10 baris).');
    $rows = []; $sum = 0;
    foreach ($payments as $p) {
        if (!is_array($p)) throw new HttpError(422, 'VALIDASI', 'Rincian pembayaran tidak valid.');
        $m = $p['metode'] ?? '';
        if (!in_array($m, UC_METODE, true)) throw new HttpError(422, 'VALIDASI', 'Metode pembayaran tidak dikenal.');
        $alok = cents(v_num($p, 'jumlah', 0.01, 1e10));
        $terima = ($m === 'Tunai' && isset($p['diterima']) && $p['diterima'] !== '') ? cents(v_num($p, 'diterima', 0, 1e10)) : $alok;
        if ($terima < $alok) throw new HttpError(422, 'PEMBAYARAN_KURANG', 'Uang diterima lebih kecil dari bagian tagihan.');
        $kembali = ($m === 'Tunai') ? $terima - $alok : 0;
        $ref = v_str($p, 'referensi', 120);
        $rows[] = ['metode'=>$m, 'alok'=>$alok, 'terima'=>$terima, 'kembali'=>$kembali, 'ref'=>$ref];
        $sum += $alok;
    }
    if ($sum !== $totalCents) throw new HttpError(422, 'PEMBAYARAN_TIDAK_SESUAI',
        $sum < $totalCents ? 'Jumlah pembayaran masih kurang dari total tagihan.' : 'Jumlah pembayaran melebihi total tagihan (kelebihan tunai dicatat sebagai kembalian).',
        ['total'=>$totalCents/100, 'dibayar'=>$sum/100]);
    return $rows;
}

/** Konfirmasi pembayaran. $t = baris transaksi yang SUDAH dikunci FOR UPDATE; $shift = shift yang menerima uang. */
function tx_confirm_locked(PDO $db, array $c, array $t, array $payments, array $shift): void {
    if ($t['status'] !== 'Menunggu') throw new HttpError(409, 'STATUS_TIDAK_VALID', 'Pesanan ini sudah ' . strtolower($t['status']) . ' dan tidak dapat dikonfirmasi lagi.');
    $rows = parse_payments($payments, cents($t['total_akhir']));
    $ins = $db->prepare("INSERT INTO pembayaran(id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,dibayar_pada,id_shift)
        VALUES(?,?,?,?,?,?,'berhasil',NOW(),?)");
    foreach ($rows as $r) $ins->execute([$t['id_transaksi'], $r['metode'], dec($r['alok']), dec($r['terima']), dec($r['kembali']), $r['ref'], $shift['id_shift']]);
    $db->prepare("UPDATE transaksi SET status='Selesai', dikonfirmasi_pada=NOW(), id_pengguna_konfirmasi=? WHERE id_transaksi=?")
       ->execute([$c['user_id'], $t['id_transaksi']]);
    tx_log_status($db, (int)$t['id_transaksi'], 'Menunggu', 'Selesai', $c['user_id']);
    audit('transaksi.konfirmasi', 'transaksi', (int)$t['id_transaksi'], ['nomor'=>$t['nomor_transaksi'], 'total'=>(float)$t['total_akhir'],
        'metode'=>array_column($rows, 'metode')]);
}

function tx_create(array $d, array $c): array {
    $src = $d['sumber'] ?? 'kasir';
    if (!in_array($src, ['kasir', 'layar_pelanggan'], true)) throw new HttpError(422, 'VALIDASI', 'Sumber pesanan tidak valid.');
    if ($src === 'kasir') require_role('Admin');
    $items = $d['items'] ?? null;
    if (!is_array($items) || !$items || count($items) > 100) throw new HttpError(422, 'KERANJANG_KOSONG', 'Keranjang kosong atau terlalu banyak baris (maks 100).');
    $merged = [];
    foreach ($items as $it) {
        if (!is_array($it)) throw new HttpError(422, 'VALIDASI', 'Item tidak valid.');
        $pid = (int)($it['id_produk'] ?? 0);
        $qty = v_num($it, 'jumlah', 0.001, 9999);
        if ($pid <= 0) throw new HttpError(422, 'VALIDASI', 'Produk tidak valid.');
        $merged[$pid] = round(($merged[$pid] ?? 0) + $qty, 3);
    }
    ksort($merged); // urutan tetap -> menghindari deadlock antar transaksi serentak
    $dt = $d['diskon']['tipe'] ?? 'nominal';
    if (!in_array($dt, ['persen', 'nominal'], true)) throw new HttpError(422, 'VALIDASI', 'Tipe diskon tidak valid.');
    $dv = v_num($d['diskon'] ?? [], 'nilai', 0, 1e10, false) ?? 0.0;
    if ($dt === 'persen' && $dv > 100) throw new HttpError(422, 'VALIDASI', 'Diskon persen maksimal 100.');
    $method = $d['metode_rencana'] ?? null;
    if ($method !== null && $method !== '' && !in_array($method, UC_METODE, true)) throw new HttpError(422, 'VALIDASI', 'Metode pembayaran tidak dikenal.');
    $method = $method ?: null;
    $pemesan = v_str($d, 'nama_pemesan', 60); // penanda pesanan (bukan akun pelanggan)
    $note = v_str($d, 'catatan', 500);
    $key = v_str($d, 'kunci_idempotensi', 64);
    if ($key !== null && !preg_match('/^[A-Za-z0-9_\-]{8,64}$/', $key)) throw new HttpError(422, 'VALIDASI', 'Kunci idempotensi tidak valid.');
    $confirm = $d['konfirmasi'] ?? null; // {pembayaran:[...]} -> buat sekaligus konfirmasi (kasir menerima bayar di tempat)
    if ($confirm !== null && $src !== 'kasir') throw new HttpError(403, 'DILARANG', 'Pesanan layar pelanggan hanya dapat dikonfirmasi oleh kasir.');

    $db = pdo();
    if ($key !== null) { // submit ulang dengan kunci sama -> kembalikan transaksi yang sudah ada
        $st = $db->prepare('SELECT nomor_transaksi FROM transaksi WHERE id_cabang=? AND kunci_idempotensi=?');
        $st->execute([$c['cabang'], $key]);
        if ($n = $st->fetchColumn()) { $r = tx_find($c, $n); $r['duplikat'] = true; return $r; }
    }

    try {
        $nomor = with_tx(function (PDO $db) use ($c, $src, $merged, $dt, $dv, $method, $pemesan, $note, $key, $confirm) {
            $shift = shift_open_row($db, $c, true);
            if (!$shift) throw new HttpError(409, 'SHIFT_BELUM_DIBUKA', 'Shift kasir belum dibuka.');
            if ($src === 'kasir' && (int)$shift['id_pengguna'] !== $c['user_id']) throw new HttpError(409, 'SHIFT_BELUM_DIBUKA', 'Shift saat ini dibuka oleh ' . $shift['nama_lengkap'] . '. Buka shift atas nama Anda.');
            $ph = implode(',', array_fill(0, count($merged), '?'));
            $q = $db->prepare("SELECT id_produk,nama_produk,sku,harga_jual,harga_modal,pakai_stok FROM produk WHERE id_usaha=? AND status='aktif' AND id_produk IN ($ph)");
            $q->execute(array_merge([$c['usaha']], array_keys($merged)));
            $prod = [];
            foreach ($q->fetchAll() as $r) $prod[(int)$r['id_produk']] = $r;
            foreach (array_keys($merged) as $pid) if (!isset($prod[$pid])) throw new HttpError(422, 'PRODUK_TIDAK_VALID', 'Ada produk yang tidak ditemukan atau sudah nonaktif.', ['id_produk'=>$pid]);

            $lines = []; $sub = 0;
            foreach ($merged as $pid => $qty) {
                $line = (int)round(cents($prod[$pid]['harga_jual']) * $qty);
                $lines[$pid] = $line; $sub += $line;
            }
            $disc = ($dt === 'persen') ? (int)round($sub * $dv / 100) : min(cents($dv), $sub);
            $total = $sub - $disc;
            if ($total <= 0) throw new HttpError(422, 'TOTAL_TIDAK_VALID', 'Total transaksi harus lebih dari 0.');

            $tgl = $db->query('SELECT CURDATE()')->fetchColumn();
            $nomor = 'TRX-' . date('ymd', strtotime($tgl)) . '-' . sprintf('%04d', tx_next_number($db, $c['cabang'], 'transaksi', $tgl));
            $antrean = null;
            if ($src === 'layar_pelanggan') $antrean = 'A' . sprintf('%03d', tx_next_number($db, $c['cabang'], 'antrean', $tgl));
            $maker = (int)$shift['id_pengguna'];

            $db->prepare("INSERT INTO transaksi(nomor_transaksi,id_usaha,id_cabang,id_shift,id_pengguna,nama_pemesan,waktu_transaksi,subtotal,tipe_diskon,nilai_diskon,total_diskon,total_akhir,status,catatan,metode_rencana,sumber,nomor_antrean,kunci_idempotensi)
                VALUES(?,?,?,?,?,?,NOW(),?,?,?,?,?,'Menunggu',?,?,?,?,?)")
               ->execute([$nomor, $c['usaha'], $c['cabang'], $shift['id_shift'], $maker, $pemesan, dec($sub), $dt, dec(cents($dv)), dec($disc), dec($total), $note, $method, $src, $antrean, $key]);
            $idTx = (int)$db->lastInsertId();
            $ins = $db->prepare('INSERT INTO detail_transaksi(id_transaksi,id_produk,nama_produk_snapshot,sku_snapshot,jumlah,harga_satuan,harga_modal_snapshot,subtotal_baris,total_baris) VALUES(?,?,?,?,?,?,?,?,?)');
            foreach ($merged as $pid => $qty) {
                $p = $prod[$pid];
                $ins->execute([$idTx, $pid, $p['nama_produk'], $p['sku'], $qty, $p['harga_jual'], $p['harga_modal'], dec($lines[$pid]), dec($lines[$pid])]);
                if ((int)$p['pakai_stok']) tx_stock_deduct($db, $c['cabang'], $pid, (float)$qty, $idTx, $c['user_id']);
            }
            if ($confirm !== null) {
                $t = ['id_transaksi'=>$idTx, 'nomor_transaksi'=>$nomor, 'status'=>'Menunggu', 'total_akhir'=>dec($total)];
                tx_confirm_locked($db, $c, $t, is_array($confirm) ? ($confirm['pembayaran'] ?? []) : [], $shift);
            }
            return $nomor;
        });
    } catch (PDOException $e) {
        // Dua request dengan kunci idempotensi sama bersamaan: yang kalah balapan mengambil hasil yang menang.
        if ($key !== null && (int)($e->errorInfo[1] ?? 0) === 1062) {
            $st = $db->prepare('SELECT nomor_transaksi FROM transaksi WHERE id_cabang=? AND kunci_idempotensi=?');
            $st->execute([$c['cabang'], $key]);
            if ($n = $st->fetchColumn()) { $r = tx_find($c, $n); $r['duplikat'] = true; return $r; }
        }
        throw $e;
    }
    return tx_find($c, $nomor);
}

function tx_lock(PDO $db, array $c, string $nomor): array {
    $st = $db->prepare('SELECT id_transaksi,nomor_transaksi,status,total_akhir,id_cabang,id_shift FROM transaksi WHERE nomor_transaksi=? AND id_usaha=? AND id_cabang=? FOR UPDATE');
    $st->execute([$nomor, $c['usaha'], $c['cabang']]);
    $t = $st->fetch();
    if (!$t) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Transaksi tidak ditemukan.');
    return $t;
}

function tx_confirm(string $nomor, array $d, array $c): array {
    require_role('Admin');
    with_tx(function (PDO $db) use ($nomor, $d, $c) {
        $shift = shift_open_row($db, $c, true);
        if (!$shift || (int)$shift['id_pengguna'] !== $c['user_id']) throw new HttpError(409, 'SHIFT_BELUM_DIBUKA', 'Buka shift atas nama Anda untuk menerima pembayaran.');
        $t = tx_lock($db, $c, $nomor);
        tx_confirm_locked($db, $c, $t, $d['pembayaran'] ?? [], $shift);
    });
    return tx_find($c, $nomor);
}

/** aksi: batal (Menunggu->Dibatalkan), void (Selesai->Dibatalkan, Owner), refund (Selesai->Refund, Owner; refund penuh). */
function tx_cancel(string $nomor, string $aksi, array $d, array $c): array {
    if (!in_array($aksi, ['batal', 'void', 'refund'], true)) throw new HttpError(422, 'VALIDASI', 'Aksi tidak dikenal.');
    if ($aksi !== 'batal') require_role('Owner');
    $alasan = v_str($d, 'alasan', 255, true);
    if (u_len($alasan) < 3) throw new HttpError(422, 'VALIDASI', 'Alasan minimal 3 karakter.');
    with_tx(function (PDO $db) use ($nomor, $aksi, $alasan, $c) {
        $t = tx_lock($db, $c, $nomor);
        $need = ($aksi === 'batal') ? 'Menunggu' : 'Selesai';
        if ($t['status'] !== $need) throw new HttpError(409, 'STATUS_TIDAK_VALID', "Aksi tidak dapat dilakukan pada transaksi berstatus {$t['status']}.");
        $baru = ($aksi === 'refund') ? 'Refund' : 'Dibatalkan';
        stock_restore($db, (int)$t['id_cabang'], (int)$t['id_transaksi'], $aksi === 'refund' ? 'refund' : 'void', $alasan, $c['user_id']);
        if ($aksi !== 'batal') $db->prepare("UPDATE pembayaran SET status='dikembalikan' WHERE id_transaksi=? AND status='berhasil'")->execute([$t['id_transaksi']]);
        $db->prepare('UPDATE transaksi SET status=?, alasan_pembatalan=? WHERE id_transaksi=?')->execute([$baru, $alasan, $t['id_transaksi']]);
        tx_log_status($db, (int)$t['id_transaksi'], $t['status'], $baru, $c['user_id'], $alasan);
        audit('transaksi.' . $aksi, 'transaksi', (int)$t['id_transaksi'], ['nomor'=>$nomor, 'alasan'=>$alasan, 'total'=>(float)$t['total_akhir']]);
    });
    return tx_find($c, $nomor);
}

/* ---------------- pembacaan ---------------- */

function tx_find(array $c, string $nomor): array {
    $r = tx_query($c, ['nomor'=>$nomor, 'limit'=>1]);
    if (!$r) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Transaksi tidak ditemukan.');
    return $r[0];
}

/** Daftar transaksi dalam bentuk yang dipakai antarmuka. Filter: nomor, status, since (detik epoch), limit. */
function tx_query(array $c, array $f = []): array {
    $db = pdo();
    $w = ['t.id_usaha=?', 't.id_cabang=?']; $p = [$c['usaha'], $c['cabang']];
    if (isset($f['nomor'])) { $w[] = 't.nomor_transaksi=?'; $p[] = $f['nomor']; }
    if (isset($f['status'])) { $w[] = 't.status=?'; $p[] = $f['status']; }
    if (isset($f['since'])) { $w[] = 't.waktu_transaksi>=FROM_UNIXTIME(?)'; $p[] = (int)$f['since']; }
    $limit = max(1, min(50000, (int)($f['limit'] ?? 1000)));
    $st = $db->prepare("SELECT t.id_transaksi, t.nomor_transaksi, UNIX_TIMESTAMP(t.waktu_transaksi)*1000 AS ts, t.subtotal, t.total_diskon, t.total_akhir,
            t.status, t.id_pengguna, t.nama_pemesan, t.metode_rencana, t.sumber, t.nomor_antrean, t.alasan_pembatalan, t.catatan,
            UNIX_TIMESTAMP(t.dikonfirmasi_pada)*1000 AS konf_ms, t.id_shift, pg.nama_lengkap AS kasir
        FROM transaksi t JOIN pengguna pg ON pg.id_pengguna=t.id_pengguna
        WHERE " . implode(' AND ', $w) . " ORDER BY t.waktu_transaksi DESC, t.id_transaksi DESC LIMIT $limit");
    $st->execute($p);
    $rows = $st->fetchAll();
    if (!$rows) return [];
    $ids = array_map(fn($r) => (int)$r['id_transaksi'], $rows);
    $items = []; $pays = [];
    foreach (array_chunk($ids, 1000) as $chunk) {
        $ph = implode(',', array_fill(0, count($chunk), '?'));
        $q = $db->prepare("SELECT id_transaksi,id_produk,nama_produk_snapshot,jumlah,harga_satuan,harga_modal_snapshot FROM detail_transaksi WHERE id_transaksi IN ($ph) ORDER BY id_detail");
        $q->execute($chunk);
        foreach ($q->fetchAll() as $r) $items[(int)$r['id_transaksi']][] = ['id'=>(int)$r['id_produk'], 'q'=>(float)$r['jumlah'], 'name'=>$r['nama_produk_snapshot'], 'price'=>rp_num($r['harga_satuan']), 'cost'=>rp_num($r['harga_modal_snapshot'])];
        $q = $db->prepare("SELECT id_transaksi,metode,jumlah_dialokasikan,jumlah_diterima,kembalian,referensi,status,id_shift FROM pembayaran WHERE id_transaksi IN ($ph) AND status<>'gagal' ORDER BY id_pembayaran");
        $q->execute($chunk);
        foreach ($q->fetchAll() as $r) $pays[(int)$r['id_transaksi']][] = ['m'=>$r['metode'], 'amt'=>rp_num($r['jumlah_dialokasikan']), 'recv'=>rp_num($r['jumlah_diterima']), 'chg'=>rp_num($r['kembalian']), 'ref'=>$r['referensi'], 'st'=>$r['status'], 'sh'=>$r['id_shift'] === null ? null : (int)$r['id_shift']];
    }
    $out = [];
    foreach ($rows as $r) {
        $id = (int)$r['id_transaksi'];
        $it = $items[$id] ?? []; $py = $pays[$id] ?? [];
        $cost = 0; foreach ($it as $i) $cost += $i['cost'] * $i['q'];
        $method = count($py) > 1 ? 'Split' : (count($py) === 1 ? $py[0]['m'] : ($r['metode_rencana'] ?: 'Tunai'));
        $out[] = ['id'=>$r['nomor_transaksi'], 'ts'=>(int)$r['ts'], 'cust'=>$r['nama_pemesan'] ?: 'Tanpa nama', 'orderName'=>$r['nama_pemesan'],
            'cashier'=>(string)$r['id_pengguna'], 'cashierName'=>$r['kasir'], 'method'=>$method, 'planned'=>$r['metode_rencana'], 'status'=>$r['status'],
            'sub'=>rp_num($r['subtotal']), 'disc'=>rp_num($r['total_diskon']), 'total'=>rp_num($r['total_akhir']), 'cost'=>round($cost, 2),
            'items'=>$it, 'pay'=>$py, 'change'=>round(array_sum(array_column($py, 'chg')), 2), 'note'=>$r['alasan_pembatalan'] ?? '',
            'src'=>$r['sumber'], 'queue'=>$r['nomor_antrean'], 'confirmedAt'=>$r['konf_ms'] === null ? null : (int)$r['konf_ms'], 'shiftId'=>$r['id_shift'] === null ? null : (int)$r['id_shift']];
    }
    return $out;
}
