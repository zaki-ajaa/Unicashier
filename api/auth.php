<?php
/**
 * Autentikasi sesi.
 *  GET  auth.php                         -> {authenticated, session?}
 *  POST auth.php {action:"login",email,password}
 *  POST auth.php {action:"logout"}
 */
require __DIR__ . '/lib/app.php';
run_api(function () {
    only_methods('GET', 'POST');
    $cf = cfg();
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        if (auth_mode() === 'login') {
            auth_start(); $uid = (int)($_SESSION['uid'] ?? 0); session_write_close();
            if ($uid <= 0) json_response(['ok' => true, 'authenticated' => false, 'mode' => 'login']);
        }
        try { $c = ctx(); }
        catch (HttpError $e) { if ($e->status === 401) json_response(['ok' => true, 'authenticated' => false, 'mode' => auth_mode()]); throw $e; }
        json_response(['ok' => true, 'authenticated' => true, 'mode' => auth_mode(), 'session' => session_payload($c)]);
    }
    $d = request_json();
    $act = (string)($d['action'] ?? '');
    auth_start();
    if ($act === 'logout') {
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $p = session_get_cookie_params();
            setcookie(session_name(), '', time() - 42000, $p['path'], $p['domain'], $p['secure'], $p['httponly']);
        }
        session_destroy();
        json_response(['ok' => true, 'message' => 'Anda telah keluar.']);
    }
    if ($act !== 'login') throw new HttpError(422, 'AKSI_TIDAK_DIKENAL', 'Aksi tidak dikenal.');

    $email = strtolower(trim((string)($d['email'] ?? '')));
    $pw = (string)($d['password'] ?? '');
    if ($email === '' || $pw === '' || strlen($email) > 150 || strlen($pw) > 200) throw new HttpError(422, 'DATA_TIDAK_LENGKAP', 'Email dan kata sandi wajib diisi.');
    if ((int)($_SESSION['kunci_sampai'] ?? 0) > time()) {
        $sisa = (int)$_SESSION['kunci_sampai'] - time();
        throw new HttpError(429, 'TERLALU_BANYAK_PERCOBAAN', "Terlalu banyak percobaan. Coba lagi dalam $sisa detik.");
    }
    $db = pdo();
    $st = $db->prepare("SELECT p.id_pengguna, p.kata_sandi FROM pengguna p
        JOIN anggota_usaha a ON a.id_pengguna=p.id_pengguna AND a.id_usaha=? AND a.status='aktif'
        WHERE p.email=? AND p.status='aktif'");
    $st->execute([(int)$cf['demo_usaha_id'], $email]);
    $u = $st->fetch();
    // password_verify tetap dijalankan walau akun tidak ada agar waktu respons seragam
    $hash = $u ? (string)$u['kata_sandi'] : '$2y$10$abcdefghijklmnopqrstuuMZ0hQ1b9nXq6o8P3cY5kq0Z2e1wJt1G';
    $ok = password_verify($pw, $hash) && $u;
    if (!$ok) {
        usleep(350000);
        $_SESSION['gagal'] = (int)($_SESSION['gagal'] ?? 0) + 1;
        if ($_SESSION['gagal'] >= (int)($cf['login_max_gagal'] ?? 5)) { $_SESSION['gagal'] = 0; $_SESSION['kunci_sampai'] = time() + (int)($cf['login_kunci_detik'] ?? 60); }
        throw new HttpError(401, 'LOGIN_GAGAL', 'Email atau kata sandi salah.');
    }
    if (password_needs_rehash($hash, PASSWORD_DEFAULT)) {
        $db->prepare('UPDATE pengguna SET kata_sandi=? WHERE id_pengguna=?')->execute([password_hash($pw, PASSWORD_DEFAULT), $u['id_pengguna']]);
    }
    $db->prepare('UPDATE pengguna SET terakhir_login=NOW() WHERE id_pengguna=?')->execute([$u['id_pengguna']]);
    session_regenerate_id(true);
    $_SESSION = ['uid' => (int)$u['id_pengguna'], 'masuk_pada' => time()];
    session_write_close();
    $c = load_context('p.id_pengguna=?', (int)$u['id_pengguna']);
    json_response(['ok' => true, 'authenticated' => true, 'mode' => 'login', 'message' => 'Berhasil masuk.', 'session' => session_payload($c)]);
});
