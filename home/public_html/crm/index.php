<?php

use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

require dirname(__DIR__, 2) . '/crm/current/vendor/autoload.php';

$app = require_once dirname(__DIR__, 2) . '/crm/current/bootstrap/app.php';

$app->handleRequest(Request::capture());
