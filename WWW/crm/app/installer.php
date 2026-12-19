<?php
declare(strict_types=1);

// Entrada independiente de Laravel. No publica diagnósticos privados.
ini_set('display_errors', '0');
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'");
http_response_code(503);
$base = dirname(__DIR__, 3);
$root = null;
foreach ([$base . '/crm', $base . '/HOME/crm'] as $candidate) {
    if (is_readable($candidate . '/current/installer/preflight.php')) {
        $root = $candidate;
        break;
    }
}
$ready = false;
if (PHP_VERSION_ID >= 80000 && $root !== null) {
    try {
        require $root . '/current/installer/preflight.php';
        $ready = !in_array(false, crm_preflight($root), true);
    } catch (Throwable $e) {
        $ready = false;
    }
}
if ($ready) {
    http_response_code(200);
}
$message = $ready ? 'Comprobaciones iniciales correctas.' : 'El entorno requiere revisión por el administrador.';
?><!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Instalador CRM</title>
<style>body{font:16px system-ui,sans-serif;margin:2rem auto;padding:0 1rem;max-width:42rem;color:#20252b}main{border:1px solid #aaa;border-radius:8px;padding:1.5rem}a{color:inherit}</style></head>
<body><main><h1>Instalador CRM</h1><p><?= htmlspecialchars($message, ENT_QUOTES, 'UTF-8') ?></p><p>Comprobación preliminar de solo lectura.</p><p><a href="./installer.php">Volver a verificar</a></p></main></body></html>
