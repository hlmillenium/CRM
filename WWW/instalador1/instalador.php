<?php
declare(strict_types=1);

// Bootstrap nativo de instalador1: no carga Laravel ni archivos PHP auxiliares.
error_reporting(0);
ini_set('display_errors', '0');
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");

function crm_install1_escape(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}

function crm_install1_https(): bool
{
    return strtolower((string) ($_SERVER['HTTPS'] ?? '')) === 'on'
        || (string) ($_SERVER['SERVER_PORT'] ?? '') === '443';
}

function crm_install1_private_home(): ?string
{
    // In the repository layout HOME and WWW are siblings. On a hosting account,
    // the server HOME environment variable is the fallback runtime location.
    $projectHome = dirname(__DIR__, 2) . DIRECTORY_SEPARATOR . 'HOME';
    if (is_dir($projectHome) && !is_link($projectHome)) {
        $resolved = realpath($projectHome);
        return is_string($resolved) ? $resolved : null;
    }

    $environmentHome = getenv('HOME');
    if (is_string($environmentHome) && $environmentHome !== '' && $environmentHome[0] === '/') {
        $resolved = realpath($environmentHome);
        return is_string($resolved) && is_dir($resolved) ? $resolved : null;
    }

    // cPanel commonly places the installer directly under public_html or WWW.
    // Use this only for the private key destination, never for detection.
    $path = realpath(__DIR__);
    if (!is_string($path)) {
        return null;
    }
    $publicRoot = dirname($path);
    if (in_array(strtolower(basename($publicRoot)), ['public_html', 'www'], true)) {
        $candidate = dirname($publicRoot);
        return is_dir($candidate) ? realpath($candidate) : null;
    }
    return null;
}

function crm_install1_prepare_key_directory(string $home): ?string
{
    $crm = $home . DIRECTORY_SEPARATOR . 'crm';
    $config = $crm . DIRECTORY_SEPARATOR . '.config';
    $install = $config . DIRECTORY_SEPARATOR . 'install';

    foreach ([$crm, $config, $install] as $directory) {
        if (is_link($directory)) {
            return null;
        }
        if (is_dir($directory)) {
            continue;
        }
        if (file_exists($directory) || !@mkdir($directory, 0700) && !is_dir($directory)) {
            return null;
        }
        @chmod($directory, 0700);
    }

    $resolved = realpath($install);
    if (!is_string($resolved) || !is_writable($resolved)) {
        return null;
    }
    $documentRoot = $_SERVER['DOCUMENT_ROOT'] ?? null;
    $docroot = is_string($documentRoot) && $documentRoot !== '' ? realpath($documentRoot) : false;
    if (!is_string($docroot)
        || $resolved === $docroot
        || str_starts_with($resolved, $docroot . DIRECTORY_SEPARATOR)) {
        return null;
    }
    return $resolved;
}

function crm_install1_issue_confirmation(string $directory): ?array
{
    try {
        $key = bin2hex(random_bytes(32));
        $name = 'confirm_' . gmdate('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.key';
        $path = $directory . DIRECTORY_SEPARATOR . $name;
        $handle = @fopen($path, 'x+b');
        if ($handle === false) {
            return null;
        }
        $written = fwrite($handle, $key);
        fflush($handle);
        fclose($handle);
        if ($written !== strlen($key) || !@chmod($path, 0600)) {
            @unlink($path);
            return null;
        }
        return ['name' => $name, 'path' => $path];
    } catch (Throwable $exception) {
        return null;
    }
}

function crm_install1_has_existing_state(string $configDirectory): bool
{
    $homeFile = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    if (file_exists($homeFile) || is_link($homeFile)) {
        return true;
    }
    $publicDirectory = dirname($configDirectory);
    if (!is_dir($publicDirectory) || !is_readable($publicDirectory) || !is_executable($publicDirectory)) {
        return true;
    }
    $publicEntries = @scandir($publicDirectory);
    if (!is_array($publicEntries)) {
        return true;
    }
    if (!in_array(basename($configDirectory), $publicEntries, true)) {
        return false;
    }
    if (is_link($configDirectory) || !is_dir($configDirectory)
        || !is_readable($configDirectory) || !is_executable($configDirectory)) {
        return true;
    }
    $configEntries = @scandir($configDirectory);
    if (!is_array($configEntries)) {
        return true;
    }
    foreach ($configEntries as $entry) {
        if ($entry !== '.' && $entry !== '..') {
            return true;
        }
    }
    return false;
}

function crm_install1_phase2_path(string $scriptPath): ?string
{
    $normalized = '/' . ltrim($scriptPath, '/');
    if (preg_match('~/instalador1/instalador\.php$~D', $normalized) !== 1) {
        return null;
    }
    $path = preg_replace('~/instalador1/instalador\.php$~D', '/instalador2/', $normalized);
    return is_string($path) ? $path : null;
}

function crm_install1_render(string $message, ?string $keyName, string $csrf, ?string $error = null): void
{
    http_response_code($error === null ? 200 : 403);
    $safeMessage = crm_install1_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install1_escape($error) . '</p>';
    $form = '';
    if ($keyName !== null) {
        $safeName = crm_install1_escape($keyName);
        $form = '<p>Existe una instalación previa o un estado de instalación registrado.</p>'
            . '<p>Leé la clave en <code>HOME/crm/.config/install/' . $safeName . '</code> e ingresala para continuar.</p>'
            . '<form method="post" autocomplete="off">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($csrf) . '">'
            . '<label for="confirmation">Clave de confirmación</label>'
            . '<input id="confirmation" name="confirmation" type="password" inputmode="text" maxlength="64" required autocomplete="off">'
            . '<button type="submit">Validar y continuar</button></form>';
    }
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM</title><style>body{font:16px system-ui,sans-serif;max-width:42rem;margin:3rem auto;padding:0 1rem;color:#20252b}main{border:1px solid #aaa;border-radius:8px;padding:1.5rem}label,input,button{display:block;margin:.8rem 0}input{box-sizing:border-box;width:100%;padding:.7rem}button{padding:.7rem 1rem}.error{color:#a00}</style></head><body><main>'
        . '<h1>Instalador CRM</h1><p>' . $safeMessage . '</p>' . $safeError . $form
        . '</main></body></html>';
    exit;
}

if (!crm_install1_https()) {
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

$scriptPath = parse_url((string) ($_SERVER['SCRIPT_NAME'] ?? ''), PHP_URL_PATH);
$requestPath = parse_url((string) ($_SERVER['REQUEST_URI'] ?? ''), PHP_URL_PATH);
if (!is_string($scriptPath) || $scriptPath === '') {
    http_response_code(400);
    echo 'No se pudo resolver la ruta pública del instalador.';
    exit;
}
$phase2Path = crm_install1_phase2_path($scriptPath);
if ($phase2Path === null) {
    http_response_code(400);
    echo 'La ruta pública no coincide con la ubicación de instalador1.';
    exit;
}
$routeWarning = is_string($requestPath) && $requestPath !== $scriptPath
    ? 'La ruta solicitada no coincide con la ruta de ejecución; se usó la ruta del script.'
    : '';

// The marker is checked only at the approved installer1-local path. Its
// contents are never read before authorization.
$configDirectory = __DIR__ . DIRECTORY_SEPARATOR . '.config';
$existingInstallation = crm_install1_has_existing_state($configDirectory);
if (!$existingInstallation) {
    if (!session_regenerate_id(true)) {
        http_response_code(503);
        echo 'No se pudo preparar una sesión segura para continuar.';
        exit;
    }
    $_SESSION['installer1_handoff'] = ['mode' => 'clean', 'created_at' => time()];
    session_write_close();
    header('Location: ' . $phase2Path, true, 303);
    exit;
}

$privateHome = crm_install1_private_home();
$keyDirectory = is_string($privateHome) ? crm_install1_prepare_key_directory($privateHome) : null;
if ($keyDirectory === null) {
    crm_install1_render(
        'Se detectó un archivo de configuración de instalación, pero no se pudo preparar el almacenamiento privado de la clave.',
        null,
        '',
        'El instalador se detuvo sin leer ni modificar la configuración existente.'
    );
}

$challenge = $_SESSION['installer1_confirmation'] ?? null;
$challengeName = is_array($challenge) && is_string($challenge['name'] ?? null) ? $challenge['name'] : '';
$challengePath = preg_match('/^confirm_\d{8}_\d{6}_[a-f0-9]{8}\.key$/D', $challengeName) === 1
    ? $keyDirectory . DIRECTORY_SEPARATOR . $challengeName
    : '';
$challengeValid = $challengePath !== ''
    && is_file($challengePath)
    && !is_link($challengePath)
    && is_int($challenge['issued_at'] ?? null)
    && time() - $challenge['issued_at'] <= 900;
if (!$challengeValid) {
    if ($challengePath !== '' && is_file($challengePath) && !is_link($challengePath)) {
        @unlink($challengePath);
    }
    $issued = crm_install1_issue_confirmation($keyDirectory);
    if ($issued === null) {
        crm_install1_render('No se pudo crear una clave privada de confirmación.', null, '', 'No se modificó la configuración existente.');
    }
    $challenge = ['name' => $issued['name'], 'issued_at' => time()];
    $_SESSION['installer1_confirmation'] = $challenge;
}
$keyName = $challenge['name'];
if (preg_match('/^confirm_\d{8}_\d{6}_[a-f0-9]{8}\.key$/D', $keyName) !== 1) {
    unset($_SESSION['installer1_confirmation']);
    crm_install1_render('No se pudo validar el estado de autorización.', null, '', 'Volvé a abrir instalador1.');
}

if (!is_string($_SESSION['installer1_csrf'] ?? null)) {
    $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
}
$csrf = $_SESSION['installer1_csrf'];
$error = null;
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $attempts = is_array($_SESSION['installer1_attempts'] ?? null) ? $_SESSION['installer1_attempts'] : ['count' => 0, 'started_at' => time()];
    if (time() - (int) ($attempts['started_at'] ?? 0) >= 900) {
        $attempts = ['count' => 0, 'started_at' => time()];
    }
    $submittedCsrf = $_POST['csrf'] ?? null;
    $submittedKey = $_POST['confirmation'] ?? null;
    $keyPath = $keyDirectory . DIRECTORY_SEPARATOR . $keyName;
    $storedKey = is_file($keyPath) && !is_link($keyPath)
        ? @file_get_contents($keyPath, false, null, 0, 65)
        : false;
    if ((int) ($attempts['count'] ?? 0) >= 5) {
        $error = 'Se alcanzó el límite de intentos. Volvé a intentarlo después de 15 minutos.';
    } elseif (!is_string($submittedCsrf) || !hash_equals($csrf, $submittedCsrf)) {
        $error = 'La solicitud expiró. Volvé a cargar la página.';
    } elseif (!is_string($submittedKey) || strlen($submittedKey) !== 64 || !is_string($storedKey)) {
        $attempts['count'] = (int) ($attempts['count'] ?? 0) + 1;
        $error = 'La clave ingresada no es válida.';
    } elseif (!hash_equals(trim($storedKey), $submittedKey)) {
        $attempts['count'] = (int) ($attempts['count'] ?? 0) + 1;
        $error = 'La clave ingresada no es válida.';
    } elseif (!session_regenerate_id(true)) {
        $error = 'No se pudo renovar la sesión segura. La clave sigue vigente; volvé a intentarlo.';
    } else {
        @unlink($keyPath);
        unset($_SESSION['installer1_confirmation'], $_SESSION['installer1_csrf'], $_SESSION['installer1_attempts']);
        $_SESSION['installer1_handoff'] = ['mode' => 'existing_confirmed', 'created_at' => time()];
        session_write_close();
        header('Location: ' . $phase2Path, true, 303);
        exit;
    }
    $_SESSION['installer1_attempts'] = $attempts;
}

$message = 'La validación de instalación previa es obligatoria antes de continuar.';
if ($routeWarning !== '') {
    $message .= ' ' . $routeWarning;
}
crm_install1_render($message, $keyName, $csrf, $error);
