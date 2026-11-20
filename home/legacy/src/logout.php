<?php
declare(strict_types=1);

require_once __DIR__ . '/config/config.php';
require_once APP_ROOT . '/config/session.php';

crm_session_start();
crm_require_authenticated();

// El cierre de sesión solo se acepta por POST con token CSRF ligado a la sesión.
$submittedToken = (string) ($_POST['csrf_token'] ?? '');
$sessionToken = (string) ($_SESSION['csrf_token'] ?? '');
if ($_SERVER['REQUEST_METHOD'] !== 'POST' || $sessionToken === ''
    || !hash_equals($sessionToken, $submittedToken)) {
    http_response_code(400);
    exit('Solicitud no válida.');
}

$_SESSION = [];
// ✔️ CÓDIGO CORREGIDO
if (ini_get('session.use_cookies')) {
    $cookie = session_get_cookie_params();
    
    // El array de opciones ahora se pasa directamente como TERCER parámetro
    setcookie(session_name(), '', [
        'expires' => time() - 42000,
        'path' => $cookie['path'],
        'domain' => $cookie['domain'],
        'secure' => $cookie['secure'],
        'httponly' => $cookie['httponly'],
        'samesite' => $cookie['samesite'] ?? 'Lax',
    ]);
}

session_destroy();
header('Location: ' . BASE_URL . '/index.php');
exit;
