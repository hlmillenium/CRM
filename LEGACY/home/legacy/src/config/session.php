<?php
declare(strict_types=1);

/** Inicia una sesión con cookies endurecidas antes de leer datos del usuario. */
function crm_session_start(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    session_name('__Host-SessionID');
    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');
    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'secure' => crm_request_scheme() === 'https',
        'httponly' => true,
        'samesite' => 'Strict',
    ]);
    session_start();
    crm_initialize_base_url();
}

/**
 * Finaliza toda sesión ausente, inválida o inactiva durante una hora y vuelve
 * al formulario de acceso usando la ruta pública central de la aplicación.
 */
function crm_require_authenticated(): void
{
    $userId = $_SESSION['usuario_valido'] ?? null;
    $lastActivity = $_SESSION['ultima_actividad'] ?? null;

    if (!is_string($userId) || $userId === '' || !is_int($lastActivity)
        || (time() - $lastActivity) >= 3600) {
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $cookie = session_get_cookie_params();
            setcookie(session_name(), '', time() - 42000, [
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
    }

    // La actividad más reciente renueva la ventana de autenticación de una hora.
    $_SESSION['ultima_actividad'] = time();
}

/** Persiste la última actividad del navegador en el registro de acceso activo. */
function crm_touch_access(PDO $pdo): void
{
    $statement = $pdo->prepare(
        'UPDATE SERVICE_UACCESS SET LAST_ACTIVITY = CURRENT_TIMESTAMP WHERE SESSION_HASH = :session_hash'
    );
    $statement->execute(['session_hash' => hash('sha256', session_id())]);
}
