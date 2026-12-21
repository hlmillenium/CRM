<?php
declare(strict_types=1);

error_reporting(0);
ini_set('display_errors', '0');
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'");

$https = strtolower((string) ($_SERVER['HTTPS'] ?? '')) === 'on'
    || (string) ($_SERVER['SERVER_PORT'] ?? '') === '443';
if (!$https) {
    http_response_code(403);
    echo 'El instalador requiere HTTPS.';
    exit;
}

ini_set('session.use_strict_mode', '1');
ini_set('session.use_only_cookies', '1');
ini_set('session.use_trans_sid', '0');
session_name('__Host-SessionID');
session_set_cookie_params([
    'lifetime' => 0,
    'path' => '/',
    'secure' => true,
    'httponly' => true,
    'samesite' => 'Strict',
]);
if (!session_start()) {
    http_response_code(503);
    echo 'No se pudo iniciar una sesión segura para el instalador.';
    exit;
}
$handoff = $_SESSION['installer1_handoff'] ?? null;
if (!is_array($handoff)
    || !in_array($handoff['mode'] ?? null, ['clean', 'existing_confirmed'], true)
    || !is_int($handoff['created_at'] ?? null)
    || time() - $handoff['created_at'] > 900) {
    http_response_code(403);
    echo 'El acceso directo a instalador2 fue rechazado. Iniciá el proceso desde instalador1.';
    exit;
}

// The existing phase-two diagnostic is preserved as a read-only check. The
// complete installation wizard remains pending and is not represented as done.
$base = dirname(__DIR__, 4);
$root = null;
foreach ([$base . '/crm', $base . '/HOME/crm'] as $candidate) {
    if (is_dir($candidate . '/current') && is_readable($candidate . '/current/version.json')) {
        $root = $candidate;
        break;
    }
}
$ready = false;
if (PHP_VERSION_ID >= 80000 && $root !== null) {
    try {
        require __DIR__ . '/preflight.php';
        $ready = !in_array(false, crm_preflight($root), true);
    } catch (Throwable $exception) {
        $ready = false;
    }
}
if ($ready) {
    http_response_code(200);
} else {
    http_response_code(503);
}
$message = $ready
    ? 'La autorización de instalador1 fue aceptada y las comprobaciones preliminares resultaron correctas.'
    : 'La autorización de instalador1 fue aceptada. El diagnóstico preliminar requiere revisión; el wizard completo sigue pendiente.';
?><!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Instalador CRM</title>
<style>body{font:16px system-ui,sans-serif;margin:2rem auto;padding:0 1rem;max-width:42rem;color:#20252b}main{border:1px solid #aaa;border-radius:8px;padding:1.5rem}</style></head>
<body><main><h1>Instalador CRM · fase 2</h1><p><?= htmlspecialchars($message, ENT_QUOTES, 'UTF-8') ?></p><p>Modo de acceso: <?= htmlspecialchars($handoff['mode'], ENT_QUOTES, 'UTF-8') ?>.</p></main></body></html>
