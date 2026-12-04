<?php
require __DIR__ . '/lib/catalog.php';
run_api(function () {
    only_methods('GET');
    json_response(['ok'=>true, 'data'=>users_list(ctx())]);
});
