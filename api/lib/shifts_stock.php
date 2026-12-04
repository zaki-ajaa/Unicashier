<?php
require_once __DIR__ . '/app.php';

/* =====================  STOK  ===================== */

/** Kembalikan stok HANYA sebesar yang dulu benar-benar dikeluarkan transaksi (dibaca dari riwayat_stok). */
function stock_restore(PDO $db, int $cabang, int $idTx, string $tipe, string $alasan, int $userId): void {
    $q = $db->prepare("SELECT id_produk, SUM(-jumlah_perubahan) AS qty FROM riwayat_stok
        WHERE referensi_tipe='transaksi' AND referensi_id=? AND tipe='penjualan' GROUP BY id_produk ORDER BY id_produk");
    $q->execute([$idTx]);
    $sel = $db->prepare('SELECT jumlah_stok FROM stok_cabang WHERE id_cabang=? AND id_produk=? FOR UPDATE');
    $upd = $db->prepare('UPDATE stok_cabang SET jumlah_stok=? WHERE id_cabang=? AND id_produk=?');
    $ins = $db->prepare('INSERT INTO riwayat_stok(id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan)
        VALUES(?,?,?,?,?,?,?,?,?,?)');
    foreach ($q->fetchAll() as $r) {
        $pid = (int)$r['id_produk']; $qty = (float)$r['qty'];
        if ($qty <= 0) continue;
        $sel->execute([$cabang, $pid]);
        $row = $sel->fetch();
        if ($row === false) { $db->prepare('INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok) VALUES(?,?,0)')->execute([$cabang, $pid]); $before = 0.0; }
        else $before = (float)$row['jumlah_stok'];
        $after = $before + $qty;
        $upd->execute([$after, $cabang, $pid]);
        $ins->execute([$cabang, $pid, $userId, $tipe, $qty, $before, $after, 'transaksi', $idTx, $alasan]);
    }
}

function stock_adjust(array $d, array $c): array {
    $pid = (int)($d['id_produk'] ?? 0);
    $delta = v_num($d, 'perubahan', -1000000, 1000000);
    $note = v_str($d, 'catatan', 255, true);
    if ($pid <= 0) throw new HttpError(422, 'VALIDASI', 'Produk wajib dipilih.');
    if (abs($delta) < 0.0005) throw new HttpError(422, 'VALIDASI', 'Jumlah perubahan tidak boleh nol.');
    if (u_len($note) < 3) throw new HttpError(422, 'VALIDASI', 'Alasan penyesuaian minimal 3 karakter.');
    return with_tx(function (PDO $db) use ($pid, $delta, $note, $c) {
        $p = $db->prepare('SELECT pakai_stok, nama_produk FROM produk WHERE id_produk=? AND id_usaha=?');
        $p->execute([$pid, $c['usaha']]);
        $pr = $p->fetch();
        if (!$pr) throw new HttpError(404, 'TIDAK_DITEMUKAN', 'Produk tidak ditemukan.');
        if (!(int)$pr['pakai_stok']) throw new HttpError(409, 'STOK_TIDAK_DILACAK', 'Produk ini tidak melacak stok.');
        $s = $db->prepare('SELECT jumlah_stok FROM stok_cabang WHERE id_cabang=? AND id_produk=? FOR UPDATE');
        $s->execute([$c['cabang'], $pid]);
        $row = $s->fetch();
        if ($row === false) { $db->prepare('INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok) VALUES(?,?,0)')->execute([$c['cabang'], $pid]); $before = 0.0; }
        else $before = (float)$row['jumlah_stok'];
        $after = round($before + $delta, 3);
        if ($after < 0) throw new HttpError(409, 'STOK_NEGATIF', 'Penyesuaian membuat stok menjadi negatif.', ['stok_saat_ini'=>$before]);
        $db->prepare('UPDATE stok_cabang SET jumlah_stok=? WHERE id_cabang=? AND id_produk=?')->execute([$after, $c['cabang'], $pid]);
        $db->prepare("INSERT INTO riwayat_stok(id_cabang,id_produk,id_pengguna,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,catatan)
            VALUES(?,?,?,'penyesuaian',?,?,?,'manual',?)")->execute([$c['cabang'], $pid, $c['user_id'], $delta, $before, $after, $note]);
        audit('stok.penyesuaian', 'produk', $pid, ['dari'=>$before, 'ke'=>$after, 'alasan'=>$note]);
        return ['id_produk'=>$pid, 'stok'=>$after];
    });
}

function stock_movements(array $c, int $pid, int $limit = 30): array {
    $limit = max(1, min(200, $limit));
    $st = pdo()->prepare("SELECT r.tipe, r.jumlah_perubahan, r.stok_sebelum, r.stok_sesudah, r.catatan, r.referensi_tipe,
            UNIX_TIMESTAMP(r.dibuat_pada)*1000 AS ts, u.nama_lengkap AS pengguna, t.nomor_transaksi
        FROM riwayat_stok r JOIN produk p ON p.id_produk=r.id_produk AND p.id_usaha=?
        LEFT JOIN pengguna u ON u.id_pengguna=r.id_pengguna
        LEFT JOIN transaksi t ON r.referensi_tipe='transaksi' AND t.id_transaksi=r.referensi_id
        WHERE r.id_cabang=? AND r.id_produk=? ORDER BY r.id_riwayat_stok DESC LIMIT $limit");
    $st->execute([$c['usaha'], $c['cabang'], $pid]);
    return array_map(function ($r) {
        return ['tipe'=>$r['tipe'], 'ubah'=>(float)$r['jumlah_perubahan'], 'sebelum'=>(float)$r['stok_sebelum'], 'sesudah'=>(float)$r['stok_sesudah'],
            'catatan'=>$r['catatan'], 'ts'=>(int)$r['ts'], 'pengguna'=>$r['pengguna'], 'transaksi'=>$r['nomor_transaksi']];
    }, $st->fetchAll());
}

/* =====================  SHIFT  ===================== */

const UC_PECAHAN = [100000, 50000, 20000, 10000, 5000, 2000, 1000, 500];

/** Shift terbuka di cabang (satu laci kas per cabang). $share=true mengunci baca agar penutupan shift menunggu. */
function shift_open_row(PDO $db, array $c, bool $share = false): ?array {
    $sql = "SELECT s.id_shift, s.id_pengguna, s.kas_awal, UNIX_TIMESTAMP(s.waktu_buka)*1000 AS at_ms, u.nama_lengkap
            FROM shift_kasir s JOIN pengguna u ON u.id_pengguna=s.id_pengguna
            WHERE s.id_cabang=? AND s.status='terbuka' ORDER BY s.waktu_buka DESC, s.id_shift DESC LIMIT 1" . ($share ? ' LOCK IN SHARE MODE' : '');
    $st = $db->prepare($sql);
    $st->execute([$c['cabang']]);
    $r = $st->fetch();
    return $r ?: null;
}

function shift_to_ui(?array $r): ?array {
    if (!$r) return null;
    return ['id'=>(int)$r['id_shift'], 'open'=>true, 'cashier'=>(string)$r['id_pengguna'], 'cashierName'=>$r['nama_lengkap'],
            'at'=>(int)$r['at_ms'], 'opening'=>rp_num($r['kas_awal'])];
}

function shift_open(array $d, array $c): array {
    require_role('Admin');
    $kas = v_num($d, 'kas_awal', 0, 1e10);
    $cat = v_str($d, 'catatan', 255);
    return with_tx(function (PDO $db) use ($kas, $cat, $c) {
        // Kunci baris cabang agar dua permintaan "buka shift" serentak tidak lolos bersamaan.
        $db->prepare('SELECT id_cabang FROM cabang WHERE id_cabang=? FOR UPDATE')->execute([$c['cabang']]);
        $cur = shift_open_row($db, $c);
        if ($cur) throw new HttpError(409, 'SHIFT_SUDAH_TERBUKA', 'Shift sudah terbuka (oleh ' . $cur['nama_lengkap'] . '). Tutup shift tersebut terlebih dahulu.');
        $db->prepare("INSERT INTO shift_kasir(id_cabang,id_pengguna,waktu_buka,kas_awal,catatan_buka,status) VALUES(?,?,NOW(),?,?,'terbuka')")
           ->execute([$c['cabang'], $c['user_id'], dec(cents($kas)), $cat]);
        $id = (int)$db->lastInsertId();
        audit('shift.buka', 'shift_kasir', $id, ['kas_awal'=>$kas]);
        return shift_to_ui(shift_open_row($db, $c));
    });
}

/** Ringkasan uang masuk per metode untuk satu shift (berdasarkan shift yang MENERIMA pembayaran). */
function shift_summary(PDO $db, int $idShift): array {
    $st = $db->prepare("SELECT p.metode, SUM(p.jumlah_dialokasikan) AS total
        FROM pembayaran p JOIN transaksi t ON t.id_transaksi=p.id_transaksi
        WHERE p.id_shift=? AND p.status='berhasil' AND t.status='Selesai' GROUP BY p.metode");
    $st->execute([$idShift]);
    $m = ['Tunai'=>0, 'QRIS'=>0, 'Transfer'=>0, 'Kartu'=>0];
    foreach ($st->fetchAll() as $r) $m[$r['metode']] = rp_num($r['total']);
    return $m;
}

function shift_close(array $d, array $c): array {
    require_role('Admin');
    $fisik = v_num($d, 'kas_fisik', 0, 1e10);
    $cat = v_str($d, 'catatan', 255);
    $pec = $d['pecahan'] ?? [];
    if (!is_array($pec)) throw new HttpError(422, 'VALIDASI', 'Format pecahan tidak valid.');
    $rows = []; $sumPec = 0;
    foreach ($pec as $nom => $lembar) {
        $nom = (int)$nom; $lembar = (int)$lembar;
        if (!in_array($nom, UC_PECAHAN, true) || $lembar < 0 || $lembar > 1000000) throw new HttpError(422, 'VALIDASI', 'Pecahan uang tidak valid.');
        if ($lembar > 0) { $rows[] = [$nom, $lembar]; $sumPec += $nom * $lembar; }
    }
    if ($rows && $sumPec !== (int)round($fisik)) throw new HttpError(422, 'PECAHAN_TIDAK_SESUAI', 'Total pecahan tidak sama dengan uang fisik yang dimasukkan.');
    return with_tx(function (PDO $db) use ($fisik, $cat, $rows, $c) {
        $cur = shift_open_row($db, $c);
        if (!$cur) throw new HttpError(409, 'SHIFT_TIDAK_ADA', 'Tidak ada shift terbuka.');
        $st = $db->prepare("SELECT id_shift, id_pengguna, kas_awal, status FROM shift_kasir WHERE id_shift=? FOR UPDATE");
        $st->execute([$cur['id_shift']]);
        $sh = $st->fetch();
        if (!$sh || $sh['status'] !== 'terbuka') throw new HttpError(409, 'SHIFT_TIDAK_ADA', 'Shift sudah ditutup.');
        if ((int)$sh['id_pengguna'] !== $c['user_id']) throw new HttpError(403, 'DILARANG', 'Shift hanya dapat ditutup oleh kasir yang membukanya.');
        $idShift = (int)$sh['id_shift'];
        $q = $db->prepare("SELECT nomor_transaksi FROM transaksi WHERE id_shift=? AND status='Menunggu' ORDER BY id_transaksi");
        $q->execute([$idShift]);
        $pending = $q->fetchAll(PDO::FETCH_COLUMN);
        if ($pending) throw new HttpError(409, 'ADA_PESANAN_MENUNGGU', count($pending) . ' pesanan masih menunggu pembayaran. Konfirmasi atau batalkan dulu sebelum menutup shift.', ['pesanan'=>$pending]);
        $sum = shift_summary($db, $idShift);
        $expected = cents($sh['kas_awal']) + cents($sum['Tunai']);
        $selisih = cents($fisik) - $expected;
        if ($selisih !== 0 && ($cat === null || u_len($cat) < 3)) throw new HttpError(422, 'CATATAN_WAJIB', 'Isi catatan penyebab selisih sebelum menutup shift.');
        $nonTunai = cents($sum['QRIS']) + cents($sum['Transfer']) + cents($sum['Kartu']);
        $db->prepare("UPDATE shift_kasir SET waktu_tutup=NOW(), kas_diharapkan=?, kas_fisik=?, selisih_kas=?, total_non_tunai=?, catatan_tutup=?, status='ditutup' WHERE id_shift=?")
           ->execute([dec($expected), dec(cents($fisik)), dec($selisih), dec($nonTunai), $cat, $idShift]);
        $ins = $db->prepare('INSERT INTO detail_closing(id_shift,nominal_uang,jumlah_lembar,total) VALUES(?,?,?,?)');
        foreach ($rows as [$nom, $lembar]) $ins->execute([$idShift, $nom, $lembar, $nom * $lembar]);
        audit('shift.tutup', 'shift_kasir', $idShift, ['diharapkan'=>$expected/100, 'fisik'=>$fisik, 'selisih'=>$selisih/100]);
        return ['id'=>$idShift, 'expected'=>$expected/100, 'counted'=>$fisik, 'variance'=>$selisih/100, 'note'=>$cat];
    });
}

function shift_history(array $c, int $limit = 50): array {
    $limit = max(1, min(200, $limit));
    $st = pdo()->prepare("SELECT s.id_shift, UNIX_TIMESTAMP(s.waktu_tutup)*1000 AS ts, u.nama_lengkap, s.kas_diharapkan, s.kas_fisik, s.selisih_kas, s.catatan_tutup
        FROM shift_kasir s JOIN pengguna u ON u.id_pengguna=s.id_pengguna
        WHERE s.id_cabang=? AND s.status='ditutup' ORDER BY s.waktu_tutup DESC, s.id_shift DESC LIMIT $limit");
    $st->execute([$c['cabang']]);
    return array_map(function ($r) {
        return ['id'=>(int)$r['id_shift'], 'ts'=>(int)$r['ts'], 'cashier'=>$r['nama_lengkap'], 'expected'=>rp_num($r['kas_diharapkan']),
                'counted'=>rp_num($r['kas_fisik']), 'variance'=>rp_num($r['selisih_kas']), 'note'=>$r['catatan_tutup'] ?? ''];
    }, $st->fetchAll());
}
