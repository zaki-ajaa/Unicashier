<?php
/**
 * UniCashier — inti API: koneksi, konteks demo, penanganan error, helper.
 * Kompatibel PHP 8.0+ (XAMPP) dan MySQL 8 / MariaDB 10.4+.
 *
 * AUTENTIKASI: mode 'login' (default) memakai sesi PHP (api/auth.php); pengguna dan peran dibaca dari database
 * (pengguna -> anggota_usaha -> peran) dan semua aturan akses ditegakkan di server. Mode 'demo' (config auth_mode)
 * hanya untuk uji lokal: peran dipilih lewat header X-Demo-Role (Admin|Owner).
 */
require_once __DIR__ . '/../response.php';

class HttpError extends Exception {
    public $status; public $codeName; public $details;
    public function __construct(int $status, string $codeName, string $message, array $details = []) {
        parent::__construct($message);
        $this->status = $status; $this->codeName = $codeName; $this->details = $details;
    }
}

function cfg(): array {
    static $c = null;
    if ($c === null) $c = require __DIR__ . '/../config.php';
    return $c;
}

function pdo(): PDO {
    static $p = null;
    if ($p !== null) return $p;
    $c = cfg();
    $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', $c['host'], $c['port'], $c['database']);
    try {
        $opts = [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ];
        if (!empty($c['ssl'])) {
            $opts[PDO::MYSQL_ATTR_SSL_CA] = $c['ssl_ca'];
            $opts[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = true;
        }
        $p = new PDO($dsn, $c['username'], $c['password'], $opts);
        $tz = preg_match('/^[+-]\d{2}:\d{2}$/', $c['db_timezone'] ?? '') ? $c['db_timezone'] : '+07:00';
        $p->exec("SET time_zone = '$tz'");
    } catch (PDOException $e) {
        error_log('UniCashier koneksi gagal: ' . $e->getMessage());
        fail(500, 'DB_TIDAK_TERHUBUNG', 'Koneksi MySQL gagal. Periksa XAMPP dan api/config.php.');
    }
    return $p;
}

/** Jalankan endpoint dengan penanganan error seragam. */
function run_api(callable $fn): void {
    try {
        $fn();
    } catch (HttpError $e) {
        fail($e->status, $e->codeName, $e->getMessage(), $e->details);
    } catch (PDOException $e) {
        $state = $e->errorInfo[0] ?? '';
        $no = (int)($e->errorInfo[1] ?? 0);
        if ($state === '45000') fail(409, 'ATURAN_DATA', (string)($e->errorInfo[2] ?? 'Operasi ditolak oleh aturan database.'));
        if ($no === 1062) fail(409, 'DATA_GANDA', 'Data yang sama sudah ada (SKU/barcode/nama harus unik).');
        if ($no === 1451 || $no === 1452) fail(409, 'RELASI_DATA', 'Data masih terkait dengan data lain atau referensinya tidak ada.');
        error_log('UniCashier SQL error: ' . $e->getMessage());
        fail(500, 'SERVER_ERROR', 'Terjadi kesalahan server. Periksa log error PHP.');
    } catch (Throwable $e) {
        error_log('UniCashier error: ' . $e->getMessage() . ' @' . $e->getFile() . ':' . $e->getLine());
        fail(500, 'SERVER_ERROR', 'Terjadi kesalahan server. Periksa log error PHP.');
    }
}

/** Transaksi database dengan retry otomatis untuk deadlock/lock-timeout. */
function with_tx(callable $fn, int $retries = 3) {
    $db = pdo();
    for ($i = 1; ; $i++) {
        try {
            $db->beginTransaction();
            $r = $fn($db);
            $db->commit();
            return $r;
        } catch (Throwable $e) {
            if ($db->inTransaction()) $db->rollBack();
            $no = ($e instanceof PDOException) ? (int)($e->errorInfo[1] ?? 0) : 0;
            if (in_array($no, [1213, 1205], true) && $i < $retries) { usleep(random_int(20000, 90000)); continue; }
            throw $e;
        }
    }
}

/** TiDB tidak mendukung trigger; di sana aplikasi mengerjakan sendiri pekerjaan trigger. */
function emulate_triggers(): bool {
    static $e = null;
    if ($e === null) $e = stripos((string)pdo()->query('SELECT VERSION()')->fetchColumn(), 'tidb') !== false;
    return $e;
}

/** Pengganti trg_produk_ai / trg_cabang_ai: siapkan baris stok 0 yang belum ada. */
function ensure_stock_rows(PDO $db, int $usaha): void {
    $db->prepare('INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok)
        SELECT c.id_cabang,p.id_produk,0 FROM cabang c JOIN produk p ON p.id_usaha=c.id_usaha
        WHERE c.id_usaha=? AND NOT EXISTS (SELECT 1 FROM stok_cabang s WHERE s.id_cabang=c.id_cabang AND s.id_produk=p.id_produk)')
       ->execute([$usaha]);
}

/** Pengganti trg_detail_transaksi_ai: validasi dan kurangi stok untuk satu baris penjualan. */
function sale_stock_deduct(PDO $db, int $idTransaksi, int $idProduk, float $qty): void {
    $st = $db->prepare('SELECT id_cabang FROM transaksi WHERE id_transaksi=?');
    $st->execute([$idTransaksi]);
    $cabang = (int)$st->fetchColumn();
    $st = $db->prepare('SELECT pakai_stok FROM produk WHERE id_produk=?');
    $st->execute([$idProduk]);
    if (!(int)$st->fetchColumn()) return;
    $st = $db->prepare('SELECT jumlah_stok FROM stok_cabang WHERE id_cabang=? AND id_produk=? FOR UPDATE');
    $st->execute([$cabang, $idProduk]);
    $row = $st->fetchColumn();
    if ($row === false) {
        $db->prepare('INSERT INTO stok_cabang(id_cabang,id_produk,jumlah_stok) VALUES(?,?,0)')->execute([$cabang, $idProduk]);
        $row = 0;
    }
    $before = (float)$row; $after = $before - $qty;
    if ($before < $qty) throw new HttpError(409, 'ATURAN_DATA', 'Stok tidak mencukupi pada cabang transaksi');
    $db->prepare('UPDATE stok_cabang SET jumlah_stok=? WHERE id_cabang=? AND id_produk=?')->execute([$after, $cabang, $idProduk]);
    $db->prepare("INSERT INTO riwayat_stok(id_cabang,id_produk,tipe,jumlah_perubahan,stok_sebelum,stok_sesudah,referensi_tipe,referensi_id,catatan)
        VALUES(?,?,'penjualan',?,?,?,'transaksi',?,'Pengurangan stok dari penjualan')")
       ->execute([$cabang, $idProduk, -$qty, $before, $after, $idTransaksi]);
}

/** Pengganti trg_transaksi_status_au. */
function log_status_change(PDO $db, int $idTransaksi, string $lama, string $baru, ?int $userId, ?string $alasan): void {
    if ($lama === $baru) return;
    $db->prepare('INSERT INTO riwayat_status_transaksi(id_transaksi,status_sebelumnya,status_baru,id_pengguna,alasan) VALUES(?,?,?,?,?)')
       ->execute([$idTransaksi, $lama, $baru, $userId, $alasan]);
}

function auth_mode(): string { return (cfg()['auth_mode'] ?? 'login') === 'demo' ? 'demo' : 'login'; }

/** Mulai sesi PHP dengan cookie aman (HttpOnly, SameSite=Lax). */
/** Simpan sesi PHP di database agar tetap ada di hosting serverless (Vercel). */
class DbSessionHandler implements SessionHandlerInterface {
    public function open(string $path, string $name): bool { return true; }
    public function close(): bool { return true; }
    public function read(string $id): string|false {
        $st = pdo()->prepare('SELECT data FROM php_sessions WHERE id = ? AND expires_at > NOW()');
        $st->execute([$id]);
        $d = $st->fetchColumn();
        return $d === false ? '' : (string)$d;
    }
    public function write(string $id, string $data): bool {
        $st = pdo()->prepare('REPLACE INTO php_sessions (id, data, expires_at) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 43200 SECOND))');
        return $st->execute([$id, $data]);
    }
    public function destroy(string $id): bool {
        return pdo()->prepare('DELETE FROM php_sessions WHERE id = ?')->execute([$id]);
    }
    public function gc(int $max_lifetime): int|false {
        $st = pdo()->prepare('DELETE FROM php_sessions WHERE expires_at < NOW()');
        $st->execute();
        return $st->rowCount();
    }
}

function auth_start(): void {
    if (session_status() === PHP_SESSION_ACTIVE) return;
    session_set_save_handler(new DbSessionHandler(), true);
    session_name('UNICASHIER');
    $https = !empty($_SERVER['HTTPS']) || ($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https';
    session_set_cookie_params(['lifetime' => 0, 'path' => '/', 'httponly' => true, 'secure' => $https, 'samesite' => 'Lax']);
    session_start();
}

/** Muat konteks (usaha, cabang, pengguna, peran) dari database untuk satu pengguna. */
function load_context(string $where, $arg): ?array {
    $c = cfg(); $usaha = (int)$c['demo_usaha_id']; $cabang = (int)$c['demo_cabang_id'];
    $db = pdo();
    $st = $db->prepare("SELECT p.id_pengguna, p.nama_lengkap, r.kode_peran
        FROM pengguna p
        JOIN anggota_usaha a ON a.id_pengguna=p.id_pengguna AND a.id_usaha=? AND a.status='aktif'
        JOIN peran r ON r.id_peran=a.id_peran
        WHERE $where AND p.status='aktif'");
    $st->execute([$usaha, $arg]);
    $u = $st->fetch();
    if (!$u) return null;
    $st = $db->prepare("SELECT c.nama_cabang, us.nama_usaha FROM cabang c JOIN usaha us ON us.id_usaha=c.id_usaha
        WHERE c.id_cabang=? AND c.id_usaha=? AND c.status='aktif' AND us.status='aktif'");
    $st->execute([$cabang, $usaha]);
    $cb = $st->fetch();
    if (!$cb) throw new HttpError(500, 'KONTEKS_TIDAK_VALID', 'Usaha/cabang di api/config.php tidak ditemukan di database.');
    return [
        'usaha' => $usaha, 'cabang' => $cabang, 'user_id' => (int)$u['id_pengguna'],
        'user_name' => $u['nama_lengkap'], 'role' => $u['kode_peran'] === 'OWNER' ? 'Owner' : 'Admin',
        'nama_usaha' => $cb['nama_usaha'], 'nama_cabang' => $cb['nama_cabang'],
    ];
}

function session_payload(array $c): array {
    return ['role' => $c['role'], 'userId' => (string)$c['user_id'], 'userName' => $c['user_name'], 'usaha' => $c['nama_usaha'], 'cabang' => $c['nama_cabang']];
}

/** Konteks permintaan saat ini: dari sesi login, atau (mode demo) dari header X-Demo-Role. */
function ctx(): array {
    static $x = null;
    if ($x !== null) return $x;
    $c = cfg();
    if (auth_mode() === 'login') {
        auth_start();
        $uid = (int)($_SESSION['uid'] ?? 0);
        session_write_close(); // lepas kunci sesi agar permintaan paralel (sinkronisasi) tidak saling menunggu
        if ($uid <= 0) throw new HttpError(401, 'BELUM_LOGIN', 'Silakan masuk terlebih dahulu.');
        $u = load_context('p.id_pengguna=?', $uid);
        if (!$u) throw new HttpError(401, 'SESI_TIDAK_VALID', 'Sesi berakhir atau akun tidak aktif. Silakan masuk kembali.');
    } else {
        $hdr = $_SERVER['HTTP_X_DEMO_ROLE'] ?? 'Admin';
        $email = ($hdr === 'Owner') ? $c['demo_owner_email'] : $c['demo_admin_email'];
        $u = load_context('p.email=?', $email);
        if (!$u) throw new HttpError(500, 'PENGGUNA_DEMO_HILANG', 'Pengguna demo belum ada. Import database/03_demo_data.sql pada database baru.');
    }
    pdo()->exec('SET @uc_user_id=' . (int)$u['user_id']);
    return $x = $u;
}

function require_role(string ...$roles): void {
    if (!in_array(ctx()['role'], $roles, true)) {
        throw new HttpError(403, 'DILARANG', 'Peran ' . ctx()['role'] . ' tidak berhak melakukan tindakan ini.');
    }
}

function method_is(string ...$m): bool { return in_array($_SERVER['REQUEST_METHOD'], $m, true); }
function only_methods(string ...$allowed): void {
    if (!in_array($_SERVER['REQUEST_METHOD'], $allowed, true)) {
        header('Allow: ' . implode(', ', $allowed));
        throw new HttpError(405, 'METODE_TIDAK_DIIZINKAN', 'Metode HTTP tidak diizinkan.');
    }
}


// ---- Teks UTF-8 tanpa mewajibkan ekstensi mbstring ----
function u_len(string $s): int { return function_exists('mb_strlen') ? mb_strlen($s, 'UTF-8') : (int)preg_match_all('/./su', $s); }
function u_sub(string $s, int $start, int $len): string {
    if (function_exists('mb_substr')) return mb_substr($s, $start, $len, 'UTF-8');
    preg_match_all('/./su', $s, $m); return implode('', array_slice($m[0], $start, $len));
}
function u_upper(string $s): string { return function_exists('mb_strtoupper') ? mb_strtoupper($s, 'UTF-8') : strtoupper($s); }

// ---- Uang: hitung dalam sen (integer) agar tidak ada galat floating point ----
function cents($v): int { return (int)round(((float)$v) * 100); }
function dec(int $cents): string { return number_format($cents / 100, 2, '.', ''); }
function rp_num($v): float { return round((float)$v, 2); }

// ---- Validasi input ----
function v_str(array $d, string $k, int $max, bool $required = false): ?string {
    $v = $d[$k] ?? null;
    if ($v === null || $v === '') { if ($required) throw new HttpError(422, 'VALIDASI', "Field '$k' wajib diisi.", ['field'=>$k]); return null; }
    if (!is_scalar($v)) throw new HttpError(422, 'VALIDASI', "Field '$k' tidak valid.", ['field'=>$k]);
    $v = trim((string)$v);
    if ($required && $v === '') throw new HttpError(422, 'VALIDASI', "Field '$k' wajib diisi.", ['field'=>$k]);
    if (u_len($v) > $max) throw new HttpError(422, 'VALIDASI', "Field '$k' maksimal $max karakter.", ['field'=>$k]);
    return $v === '' ? null : $v;
}
function v_num(array $d, string $k, float $min = 0, float $max = 1e12, bool $required = true): ?float {
    $v = $d[$k] ?? null;
    if ($v === null || $v === '') { if ($required) throw new HttpError(422, 'VALIDASI', "Field '$k' wajib diisi.", ['field'=>$k]); return null; }
    if (!is_numeric($v)) throw new HttpError(422, 'VALIDASI', "Field '$k' harus berupa angka.", ['field'=>$k]);
    $n = (float)$v;
    if ($n < $min || $n > $max) throw new HttpError(422, 'VALIDASI', "Field '$k' di luar rentang yang diizinkan.", ['field'=>$k]);
    return $n;
}

/** Catat aktivitas sensitif (audit). Jangan simpan rahasia di $detail. */
function audit(string $aktivitas, ?string $entitas, ?int $idEntitas, array $detail = []): void {
    $c = ctx();
    $st = pdo()->prepare('INSERT INTO log_aktivitas(id_usaha,id_cabang,id_pengguna,aktivitas,entitas,id_entitas,detail,alamat_ip) VALUES(?,?,?,?,?,?,?,?)');
    $st->execute([$c['usaha'], $c['cabang'], $c['user_id'], $aktivitas, $entitas, $idEntitas,
        json_encode($detail, JSON_UNESCAPED_UNICODE), substr($_SERVER['REMOTE_ADDR'] ?? '', 0, 45)]);
}
