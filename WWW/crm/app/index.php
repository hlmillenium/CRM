<?php

use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

$base = dirname(__DIR__, 3);
$privateRoot = null;
foreach ([$base . '/crm', $base . '/HOME/crm'] as $candidate) {
    if (is_readable($candidate . '/current/vendor/autoload.php')
        && is_readable($candidate . '/current/bootstrap/app.php')) {
        $privateRoot = $candidate;
        break;
    }
}

if ($privateRoot === null) {
    http_response_code(503);
    exit('CRM no disponible.');
}

require $privateRoot . '/current/vendor/autoload.php';

$app = require_once $privateRoot . '/current/bootstrap/app.php';

$app->handleRequest(Request::capture());
