<?php
function json_response(array $data, int $status = 200) {
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PARTIAL_OUTPUT_ON_ERROR);
    exit;
}
// Format error konsisten: {ok:false, message, error:{code,message,details}}
function fail(int $status, string $code, string $message, array $details = []) {
    json_response(['ok'=>false, 'message'=>$message, 'error'=>['code'=>$code,'message'=>$message,'details'=>(object)$details]], $status);
}
function request_json(): array {
    $raw = file_get_contents('php://input');
    $data = json_decode($raw ?: '{}', true);
    if (!is_array($data)) fail(400, 'JSON_TIDAK_VALID', 'Format JSON tidak valid.');
    return $data;
}
