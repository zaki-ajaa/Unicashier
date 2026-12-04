<?php
// Kompatibilitas: endpoint lama memakai $pdo. Koneksi sebenarnya dikelola lib/app.php (fungsi pdo()).
require_once __DIR__ . '/lib/app.php';
$pdo = pdo();
$config = cfg();
