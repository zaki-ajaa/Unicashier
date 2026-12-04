<?php
/** Penyimpanan sesi PHP di tabel app_sesi. */
class DbSessionHandler implements SessionHandlerInterface, SessionIdInterface, SessionUpdateTimestampHandlerInterface {
    private const UMUR = 43200; // 12 jam tanpa aktivitas

    public function open(string $path, string $name): bool { return true; }
    public function close(): bool { return true; }
    public function create_sid(): string { return bin2hex(random_bytes(32)); }

    private function ambil(string $id) {
        $st = pdo()->prepare('SELECT data FROM app_sesi WHERE id_sesi=? AND diubah>?');
        $st->execute([$id, time() - self::UMUR]);
        return $st->fetchColumn();
    }
    public function validateId(string $id): bool { return $this->ambil($id) !== false; }
    public function read(string $id): string|false { $d = $this->ambil($id); return $d === false ? '' : (string)$d; }
    public function write(string $id, string $data): bool {
        return pdo()->prepare('REPLACE INTO app_sesi(id_sesi,data,diubah) VALUES(?,?,?)')->execute([$id, $data, time()]);
    }
    public function updateTimestamp(string $id, string $data): bool { return $this->write($id, $data); }
    public function destroy(string $id): bool {
        return pdo()->prepare('DELETE FROM app_sesi WHERE id_sesi=?')->execute([$id]);
    }
    public function gc(int $max): int|false {
        $st = pdo()->prepare('DELETE FROM app_sesi WHERE diubah<?');
        $st->execute([time() - self::UMUR]);
        return $st->rowCount();
    }
}
