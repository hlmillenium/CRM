<?php
declare(strict_types=1);

error_reporting(0);
ini_set('display_errors', '0');
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");

function crm_install2_escape(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}

function crm_install2_https(): bool
{
    return strtolower((string) ($_SERVER['HTTPS'] ?? '')) === 'on'
        || (string) ($_SERVER['SERVER_PORT'] ?? '') === '443';
}

function crm_install2_css(): string
{
    return <<<'CSS'
:root{color-scheme:dark}
*{box-sizing:border-box}
body{font:16px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif;max-width:76rem;margin:2rem auto;padding:0 1rem;color:#f5f5f5;background:#000}
h1{font-size:1.45rem;font-weight:700;margin:0 0 1rem}
h2{font-size:1.05rem;font-weight:600;margin:0 0 .75rem}
.layout{display:grid;grid-template-columns:minmax(0,3fr) minmax(0,2fr);gap:2rem;align-items:start}
section,aside{border-top:1px solid #333;padding-top:1rem}
table{width:100%;border-collapse:collapse;font-size:.86rem}
th,td{text-align:left;padding:.5rem .4rem;border-bottom:1px solid #2a2a2a;vertical-align:top}
th{color:#bdbdbd;font-weight:600}
.result-ok{color:#6ee7a8;font-weight:700}
.result-error{color:#ff8080;font-weight:700}
.result-pending{color:#f3c36b;font-weight:700}
label{display:block;font-weight:600;margin-bottom:.25rem}
input[type=password]{width:100%;max-width:30rem;padding:.65rem .7rem;margin:.35rem 0 .9rem;border:1px solid #666;background:#111;color:#fff;border-radius:4px;font:inherit}
button{padding:.7rem 1.1rem;border:1px solid #fff;border-radius:4px;background:#000;color:#fff;font-weight:700;cursor:pointer}
button:hover{background:#111}
code{color:#e5e5e5;background:#161616;padding:.1rem .3rem;border-radius:3px;word-break:break-word}
.error{color:#ff8080;font-weight:600}
.warning{color:#f3c36b;font-weight:600}
.hint{color:#a3a3a3;font-size:.85rem}
@media(max-width:900px){.layout{grid-template-columns:1fr}}
CSS;
}

function crm_install2_render_page(
    int $statusCode,
    string $heading,
    string $message,
    ?string $error,
    array $warnings,
    array $statuses,
    string $contentHtml
): void {
    http_response_code($statusCode);
    $statusRows = '';
    foreach ($statuses as $label => $value) {
        $valueText = (string) $value;
        if ($valueText === 'OK') {
            $class = 'result-ok';
        } elseif ($valueText === 'PENDIENTE') {
            $class = 'result-pending';
        } else {
            $class = 'result-error';
        }
        $statusRows .= '<tr><td>' . crm_install2_escape((string) $label) . '</td><td class="' . $class . '">'
            . crm_install2_escape($valueText) . '</td></tr>';
    }
    $warningHtml = '';
    foreach ($warnings as $warning) {
        $warningHtml .= '<p class="warning">' . crm_install2_escape((string) $warning) . '</p>';
    }
    $safeHeading = crm_install2_escape($heading);
    $safeMessage = crm_install2_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install2_escape($error) . '</p>';
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8">'
        . '<meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM · fase 2</title><style>' . crm_install2_css() . '</style></head><body>'
        . '<h1>' . $safeHeading . '</h1><div class="layout"><section><p>' . $safeMessage . '</p>'
        . $safeError . $warningHtml . $contentHtml . '</section><aside><h2>Estado de la instalación</h2>'
        . '<table><thead><tr><th scope="col">Requisitos</th><th scope="col">Resultado</th></tr></thead>'
        . '<tbody>' . $statusRows . '</tbody></table></aside></div></body></html>';
}

function crm_install2_home_base(string $home): string
{
    $trimmed = rtrim($home, "/\\");
    return $trimmed === '' ? DIRECTORY_SEPARATOR : $trimmed;
}

function crm_install2_config_path(string $home, string $file): string
{
    return crm_install2_home_base($home) . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . $file;
}

function crm_install2_home_dir_path(): string
{
    // Definición: home_dir.php vive en __DIR__/.config/home_dir.php junto al
    // archivo único de instalador1 colocado en la raíz pública (por ejemplo,
    // /crm/instalador.php). Instalador2 comparte esa raíz pública.
    $publicRoot = dirname(__DIR__, 3);
    return $publicRoot . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . 'home_dir.php';
}

function crm_install2_read_home(): array
{
    $path = crm_install2_home_dir_path();
    if (!file_exists($path) && !is_link($path)) {
        return ['status' => 'FALTA', 'home' => null];
    }
    if (is_link($path) || is_link(dirname($path)) || !is_file($path) || !is_readable($path)) {
        return ['status' => 'NO VÁLIDO', 'home' => null];
    }
    $contents = @file_get_contents($path, false, null, 0, 4097);
    if (!is_string($contents) || strlen($contents) > 4096
        || preg_match('/^\/\/ CRM_INSTALL_HOME_V1:([A-Za-z0-9+\/=]+)$/m', $contents, $matches) !== 1) {
        return ['status' => 'NO VÁLIDO', 'home' => null];
    }
    $decoded = base64_decode($matches[1], true);
    $settings = is_string($decoded) ? json_decode($decoded, true) : null;
    $home = is_array($settings) && ($settings['format'] ?? null) === 'CRM_INSTALL_HOME_V1'
        ? ($settings['home'] ?? null)
        : null;
    if (!is_string($home) || $home === '' || $home[0] !== '/') {
        return ['status' => 'NO VÁLIDO', 'home' => null];
    }
    $resolved = @realpath($home);
    if (!is_string($resolved) || !is_dir($resolved)) {
        return ['status' => 'NO VÁLIDO', 'home' => null];
    }
    return ['status' => 'OK', 'home' => $home];
}

function crm_install2_app_key_valid(string $key): bool
{
    if (str_starts_with($key, 'base64:')) {
        $decoded = base64_decode(substr($key, 7), true);
        return is_string($decoded) && strlen($decoded) === 32;
    }
    return strlen($key) === 32 && preg_match('/^[A-Za-z0-9+\/=]+$/D', $key) === 1;
}

function crm_install2_parse_env(string $contents): array
{
    $values = [];
    $occurrences = [];
    $lines = preg_split('/\r\n|\r|\n/', $contents);
    if (!is_array($lines)) {
        return ['values' => [], 'occurrences' => []];
    }
    foreach ($lines as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || $trimmed[0] === '#') {
            continue;
        }
        $separator = strpos($line, '=');
        if ($separator === false) {
            continue;
        }
        $key = trim(substr($line, 0, $separator));
        if (preg_match('/^[A-Z][A-Z0-9_]*$/D', $key) !== 1) {
            continue;
        }
        $value = trim(substr($line, $separator + 1));
        if (strlen($value) >= 2) {
            $first = $value[0];
            $last = $value[strlen($value) - 1];
            if (($first === '"' && $last === '"') || ($first === "'" && $last === "'")) {
                $value = substr($value, 1, -1);
            }
        }
        if (!array_key_exists($key, $values)) {
            $values[$key] = $value;
        }
        $occurrences[$key][] = $value;
    }
    return ['values' => $values, 'occurrences' => $occurrences];
}

function crm_install2_config_directory_safe(string $home): bool
{
    $config = crm_install2_home_base($home) . DIRECTORY_SEPARATOR . '.config';
    if (is_link($config)) {
        return false;
    }
    return !file_exists($config) || is_dir($config);
}

function crm_install2_check_env(string $home): string
{
    if (!crm_install2_config_directory_safe($home)) {
        return 'NO VÁLIDO';
    }
    $path = crm_install2_config_path($home, '.env');
    if (!file_exists($path) && !is_link($path)) {
        return 'FALTA';
    }
    if (is_link($path) || !is_file($path) || !is_readable($path)) {
        return 'NO VÁLIDO';
    }
    $contents = @file_get_contents($path, false, null, 0, 1048577);
    if (!is_string($contents) || strlen($contents) > 1048576) {
        return 'NO VÁLIDO';
    }
    $parsed = crm_install2_parse_env($contents);
    $appKeys = $parsed['occurrences']['APP_KEY'] ?? [];
    if (!is_array($appKeys) || $appKeys === []) {
        return 'NO VÁLIDO';
    }
    $uniqueKeys = array_values(array_unique($appKeys));
    if (count($uniqueKeys) !== 1 || !crm_install2_app_key_valid((string) $uniqueKeys[0])) {
        return 'NO VÁLIDO';
    }
    return 'OK';
}

function crm_install2_crypto_key_valid(string $key): bool
{
    if (!str_starts_with($key, 'base64:')) {
        return false;
    }
    $decoded = base64_decode(substr($key, 7), true);
    return is_string($decoded) && strlen($decoded) === 32;
}

function crm_install2_crypto_data_valid(array $data): bool
{
    if (($data['format'] ?? null) !== 'CRM_CRYPTO_V1'
        || ($data['algorithm'] ?? null) !== 'AES-256-GCM') {
        return false;
    }
    $active = $data['active_key_id'] ?? null;
    if (!is_string($active) || preg_match('/^[a-f0-9]{8}$/D', $active) !== 1) {
        return false;
    }
    $keys = $data['keys'] ?? null;
    if (!is_array($keys) || $keys === [] || !array_key_exists($active, $keys)) {
        return false;
    }
    foreach ($keys as $id => $key) {
        if (!is_string($id) || preg_match('/^[A-Za-z0-9_-]{1,32}$/D', $id) !== 1
            || !is_string($key) || !crm_install2_crypto_key_valid($key)) {
            return false;
        }
    }
    return true;
}

function crm_install2_check_crypto(string $home): string
{
    if (!crm_install2_config_directory_safe($home)) {
        return 'NO VÁLIDO';
    }
    $path = crm_install2_config_path($home, '.crypto');
    if (!file_exists($path) && !is_link($path)) {
        return 'FALTA';
    }
    if (is_link($path) || !is_file($path) || !is_readable($path)) {
        return 'NO VÁLIDO';
    }
    $contents = @file_get_contents($path, false, null, 0, 65537);
    if (!is_string($contents) || strlen($contents) > 65536) {
        return 'NO VÁLIDO';
    }
    $data = json_decode($contents, true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)
        || !crm_install2_crypto_data_valid($data)) {
        return 'NO VÁLIDO';
    }
    return 'OK';
}

function crm_install2_key_directory(string $home): array
{
    $config = crm_install2_home_base($home) . DIRECTORY_SEPARATOR . '.config';
    $install = $config . DIRECTORY_SEPARATOR . 'install';
    if (is_link($config) || is_link($install)) {
        return ['ok' => false, 'path' => null];
    }
    if (!is_dir($install) || !is_writable($install)) {
        return ['ok' => false, 'path' => null];
    }
    $resolved = @realpath($install);
    if (!is_string($resolved) || !is_dir($resolved) || !is_writable($resolved)) {
        return ['ok' => false, 'path' => null];
    }
    $documentRoot = $_SERVER['DOCUMENT_ROOT'] ?? null;
    $docroot = is_string($documentRoot) && $documentRoot !== '' ? @realpath($documentRoot) : false;
    if (is_string($docroot)
        && ($resolved === $docroot || str_starts_with($resolved, $docroot . DIRECTORY_SEPARATOR))) {
        return ['ok' => false, 'path' => null];
    }
    return ['ok' => true, 'path' => $install];
}

function crm_install2_throttle_default(): array
{
    return [
        'format' => 'CRM_INSTALL2_THROTTLE_V1',
        'failed_attempts' => 0,
        'failed_at' => null,
        'blocked_until' => null,
    ];
}

function crm_install2_throttle_path(string $directory): string
{
    return $directory . DIRECTORY_SEPARATOR . 'installer2_throttle.json';
}

function crm_install2_throttle_read(string $directory): array
{
    $path = crm_install2_throttle_path($directory);
    if (is_link($path)) {
        return ['ok' => false, 'error' => 'El archivo privado de control de intentos es un enlace simbólico.'];
    }
    if (!file_exists($path)) {
        return ['ok' => true, 'blocked' => false, 'data' => crm_install2_throttle_default()];
    }
    if (!is_file($path) || !is_readable($path)) {
        return ['ok' => false, 'error' => 'No se pudo leer el archivo privado de control de intentos.'];
    }
    $raw = @file_get_contents($path, false, null, 0, 4097);
    if (!is_string($raw) || strlen($raw) > 4096) {
        return ['ok' => false, 'error' => 'El archivo privado de control de intentos no es válido.'];
    }
    $data = json_decode($raw, true);
    $valid = json_last_error() === JSON_ERROR_NONE
        && is_array($data)
        && ($data['format'] ?? null) === 'CRM_INSTALL2_THROTTLE_V1'
        && is_int($data['failed_attempts'] ?? null)
        && $data['failed_attempts'] >= 0
        && $data['failed_attempts'] <= 100
        && (($data['failed_at'] ?? null) === null || is_int($data['failed_at'] ?? null))
        && (($data['blocked_until'] ?? null) === null || is_int($data['blocked_until'] ?? null));
    if (!$valid) {
        return ['ok' => false, 'error' => 'El archivo privado de control de intentos no es válido.'];
    }
    $now = time();
    $blockedUntil = $data['blocked_until'] ?? null;
    if (is_int($blockedUntil) && $blockedUntil <= $now) {
        $data = crm_install2_throttle_default();
        @unlink($path);
        $blockedUntil = null;
    }
    return [
        'ok' => true,
        'blocked' => is_int($blockedUntil) && $blockedUntil > $now,
        'data' => $data,
    ];
}

function crm_install2_throttle_write(string $directory, array $data): bool
{
    $path = crm_install2_throttle_path($directory);
    if (is_link($path) || is_link($directory) || !is_dir($directory) || !is_writable($directory)) {
        return false;
    }
    if (file_exists($path) && (!is_file($path) || is_link($path))) {
        return false;
    }
    $json = json_encode($data, JSON_UNESCAPED_SLASHES);
    if (!is_string($json)) {
        return false;
    }
    try {
        $temporary = $path . '.tmp.' . bin2hex(random_bytes(4));
    } catch (Throwable $exception) {
        return false;
    }
    $handle = @fopen($temporary, 'x+b');
    if ($handle === false) {
        return false;
    }
    $chmodOk = @chmod($temporary, 0600);
    $written = fwrite($handle, $json . "\n");
    fflush($handle);
    fclose($handle);
    if (!$chmodOk || $written !== strlen($json) + 1) {
        @unlink($temporary);
        return false;
    }
    if (!@rename($temporary, $path)) {
        @unlink($temporary);
        return false;
    }
    @chmod($path, 0600);
    return true;
}

function crm_install2_throttle_record_failure(string $directory): array
{
    $read = crm_install2_throttle_read($directory);
    if (($read['ok'] ?? false) !== true) {
        return $read;
    }
    $data = $read['data'];
    if (($read['blocked'] ?? false) === true) {
        return ['ok' => true, 'blocked' => true, 'data' => $data];
    }
    $now = time();
    $attempts = (int) $data['failed_attempts'] + 1;
    $data['failed_attempts'] = $attempts;
    $data['failed_at'] = $now;
    $data['blocked_until'] = $attempts >= 3 ? $now + 1800 : null;
    if (!crm_install2_throttle_write($directory, $data)) {
        return ['ok' => false, 'error' => 'No se pudo guardar el control privado de intentos.'];
    }
    return [
        'ok' => true,
        'blocked' => $data['blocked_until'] !== null,
        'data' => $data,
    ];
}

function crm_install2_throttle_clear(string $directory): void
{
    $path = crm_install2_throttle_path($directory);
    if (is_link($path)) {
        return;
    }
    if (file_exists($path) && @unlink($path)) {
        return;
    }
    if (file_exists($path) && is_file($path)) {
        crm_install2_throttle_write($directory, crm_install2_throttle_default());
    }
}

function crm_install2_valid_key_name(string $name): bool
{
    return preg_match('/^installer2_\d{8}_\d{6}_[a-f0-9]{8}\.key$/D', $name) === 1;
}

function crm_install2_cleanup_keys(string $directory): array
{
    $failed = [];
    if (is_link($directory) || !is_dir($directory)) {
        return $failed;
    }
    $entries = @scandir($directory);
    if (!is_array($entries)) {
        return $failed;
    }
    foreach ($entries as $entry) {
        if (!is_string($entry) || preg_match('/^installer2_[A-Za-z0-9_.-]+\.key$/D', $entry) !== 1) {
            continue;
        }
        $path = $directory . DIRECTORY_SEPARATOR . $entry;
        if (is_link($path) || !is_file($path)) {
            continue;
        }
        if (!@unlink($path)) {
            $failed[] = $entry;
        }
    }
    return array_values(array_unique($failed));
}

function crm_install2_issue_key(string $directory): ?array
{
    try {
        $key = bin2hex(random_bytes(32));
        $name = 'installer2_' . gmdate('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.key';
    } catch (Throwable $exception) {
        return null;
    }
    $path = $directory . DIRECTORY_SEPARATOR . $name;
    if (is_link($path) || file_exists($path)) {
        return null;
    }
    $handle = @fopen($path, 'x+b');
    if ($handle === false) {
        return null;
    }
    $chmodFirst = @chmod($path, 0600);
    $written = fwrite($handle, $key);
    fflush($handle);
    fclose($handle);
    if (!$chmodFirst || $written !== strlen($key) || !@chmod($path, 0600)) {
        @unlink($path);
        return null;
    }
    return ['name' => $name, 'path' => $path];
}

function crm_install2_challenge_valid(string $directory, $challenge): bool
{
    if (!is_array($challenge)) {
        return false;
    }
    $name = $challenge['name'] ?? null;
    $issuedAt = $challenge['issued_at'] ?? null;
    if (!is_string($name) || !crm_install2_valid_key_name($name) || !is_int($issuedAt)) {
        return false;
    }
    if (time() - $issuedAt > 900) {
        return false;
    }
    $path = $directory . DIRECTORY_SEPARATOR . $name;
    return is_file($path) && !is_link($path) && is_readable($path);
}

function crm_install2_key_warning(string $name): string
{
    return 'No se pudo eliminar automáticamente la clave HOME/.config/install/' . $name
        . '. Eliminala manualmente; la clave vence a los 15 minutos.';
}

function crm_install2_unique_names(array $names): array
{
    $clean = [];
    foreach ($names as $name) {
        if (is_string($name) && $name !== '') {
            $clean[] = $name;
        }
    }
    return array_values(array_unique($clean));
}

function crm_install2_render_auth_page(
    int $statusCode,
    array $statuses,
    string $message,
    ?string $error,
    array $warningNames,
    string $contentHtml
): void {
    $warnings = [];
    foreach (crm_install2_unique_names($warningNames) as $name) {
        $warnings[] = crm_install2_key_warning($name);
    }
    crm_install2_render_page(
        $statusCode,
        'Instalador CRM · fase 2',
        $message,
        $error,
        $warnings,
        $statuses,
        $contentHtml
    );
}

if (!crm_install2_https()) {
    http_response_code(403);
    echo 'El instalador requiere HTTPS.';
    exit;
}

ini_set('session.use_strict_mode', '1');
ini_set('session.use_only_cookies', '1');
ini_set('session.use_trans_sid', '0');
session_name('__Host-Installer2SessionID');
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

if (!is_string($_SESSION['installer2_csrf'] ?? null) || strlen($_SESSION['installer2_csrf']) !== 64) {
    try {
        $_SESSION['installer2_csrf'] = bin2hex(random_bytes(32));
    } catch (Throwable $exception) {
        http_response_code(503);
        echo 'No se pudo preparar la protección de la solicitud.';
        exit;
    }
}

$now = time();
$sessionExpired = false;
$auth = $_SESSION['installer2_auth'] ?? null;
if (is_array($auth) && is_int($auth['last_activity'] ?? null)) {
    if ($now - $auth['last_activity'] <= 900) {
        $_SESSION['installer2_auth']['last_activity'] = $now;
        $storedWarnings = $_SESSION['installer2_warnings'] ?? [];
        unset($_SESSION['installer2_warnings']);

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
                require_once __DIR__ . '/preflight.php';
                $ready = !in_array(false, crm_preflight($root), true);
            } catch (Throwable $exception) {
                $ready = false;
            }
        }
        $message = $ready
            ? 'Acceso autorizado. Las comprobaciones preliminares resultaron correctas.'
            : 'Acceso autorizado. El diagnóstico preliminar requiere revisión; el wizard completo sigue pendiente.';
        $warnings = [];
        if (is_array($storedWarnings)) {
            foreach (crm_install2_unique_names($storedWarnings) as $name) {
                $warnings[] = crm_install2_key_warning($name);
            }
        }
        crm_install2_render_page(
            $ready ? 200 : 503,
            'Instalador CRM · fase 2',
            $message,
            null,
            $warnings,
            [
                'Acceso a instalador2' => 'OK',
                'Sesión autorizada' => 'OK',
                'Diagnóstico preliminar' => $ready ? 'OK' : 'PENDIENTE',
            ],
            '<p class="hint">La autorización caduca tras 15 minutos de inactividad.</p>'
        );
        exit;
    }
    unset($_SESSION['installer2_auth']);
    $sessionExpired = true;
} elseif ($auth !== null) {
    unset($_SESSION['installer2_auth']);
    $sessionExpired = true;
}

$homeDirPath = crm_install2_home_dir_path();
$homeCheck = crm_install2_read_home();
$home = $homeCheck['home'];
$envPathLabel = is_string($home) ? crm_install2_config_path($home, '.env') : '<HOME>/.config/.env';
$cryptoPathLabel = is_string($home) ? crm_install2_config_path($home, '.crypto') : '<HOME>/.config/.crypto';
$envLabel = 'Archivo .env (' . $envPathLabel . ')';
$cryptoLabel = 'Archivo .crypto (' . $cryptoPathLabel . ')';
$envStatus = 'PENDIENTE';
$cryptoStatus = 'PENDIENTE';
$statuses = [
    'home_dir.php de instalador1 (' . $homeDirPath . ')' => $homeCheck['status'],
    $envLabel => $envStatus,
    $cryptoLabel => $cryptoStatus,
];
$allArtifactsOk = false;
if (is_string($home)) {
    $envStatus = crm_install2_check_env($home);
    $cryptoStatus = crm_install2_check_crypto($home);
    $statuses[$envLabel] = $envStatus;
    $statuses[$cryptoLabel] = $cryptoStatus;
    $allArtifactsOk = $homeCheck['status'] === 'OK'
        && $envStatus === 'OK'
        && $cryptoStatus === 'OK';
}

if (!$allArtifactsOk || !is_string($home)) {
    $artifactHint = '<p class="hint">Completá o corregí los artefactos en instalador1 y volvé a cargar esta página.</p>';
    $artifactChecks = [
        ['home_dir.php', $homeCheck['status'], $homeDirPath],
        ['.env', $envStatus, $envPathLabel],
        ['.crypto', $cryptoStatus, $cryptoPathLabel],
    ];
    foreach ($artifactChecks as [$artifactName, $artifactStatus, $artifactPath]) {
        if ($artifactStatus !== 'OK') {
            $artifactHint .= '<p class="hint">Ruta esperada de ' . crm_install2_escape($artifactName)
                . ': <code>' . crm_install2_escape($artifactPath) . '</code></p>';
        }
    }
    crm_install2_render_auth_page(
        403,
        $statuses,
        'Instalador2 no emite la clave de acceso hasta que todos los artefactos de la fase 1 sean válidos.',
        null,
        [],
        $artifactHint
    );
    exit;
}

$installDirPath = crm_install2_home_base($home) . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . 'install';
$keyDirectoryLabel = 'Directorio privado de claves (' . $installDirPath . ')';
$keyDirectory = crm_install2_key_directory($home);
if (($keyDirectory['ok'] ?? false) !== true || !is_string($keyDirectory['path'] ?? null)) {
    $statuses[$keyDirectoryLabel] = 'NO VÁLIDO';
    crm_install2_render_auth_page(
        503,
        $statuses,
        'No se pudo preparar el directorio privado de claves de instalador2.',
        null,
        [],
        '<p class="hint">Revisá la ruta <code>' . crm_install2_escape($installDirPath)
            . '</code>: debe existir, no ser un enlace simbólico y permitir escritura a PHP.</p>'
    );
    exit;
}
$directory = $keyDirectory['path'];
$statuses[$keyDirectoryLabel] = 'OK';

$throttlePath = crm_install2_throttle_path($directory);
$throttleLabel = 'Control de intentos (' . $throttlePath . ')';
$throttle = crm_install2_throttle_read($directory);
if (($throttle['ok'] ?? false) !== true) {
    $statuses[$throttleLabel] = 'NO VÁLIDO';
    crm_install2_render_auth_page(
        403,
        $statuses,
        'No se pudo verificar el control privado de intentos de acceso.',
        (string) ($throttle['error'] ?? 'El archivo de control no es válido.'),
        [],
        '<p class="hint">Revisá el archivo <code>' . crm_install2_escape($throttlePath) . '</code> antes de continuar.</p>'
    );
    exit;
}
if (($throttle['blocked'] ?? false) === true) {
    $statuses[$throttleLabel] = 'BLOQUEADO';
    crm_install2_render_auth_page(
        403,
        $statuses,
        'El acceso a instalador2 está bloqueado temporalmente por intentos fallidos.',
        null,
        [],
        '<p class="hint">Volvé a intentarlo después de 30 minutos. Archivo de control: <code>'
            . crm_install2_escape($throttlePath) . '</code></p>'
    );
    exit;
}
$statuses[$throttleLabel] = 'OK';
$keyAccessLabel = 'Clave privada de acceso (' . $directory . ')';

$csrf = $_SESSION['installer2_csrf'];
$warnings = [];
$error = null;
$message = 'Ingresá la clave privada para autorizar esta sesión de instalador2.';

$challenge = $_SESSION['installer2_challenge'] ?? null;
$challengeExpired = false;
if (is_array($challenge)) {
    $challengeName = $challenge['name'] ?? null;
    if (is_string($challengeName) && crm_install2_valid_key_name($challengeName)
        && !crm_install2_challenge_valid($directory, $challenge)) {
        $oldPath = $directory . DIRECTORY_SEPARATOR . $challengeName;
        if (is_file($oldPath) && !is_link($oldPath) && !@unlink($oldPath)) {
            $warnings[] = $challengeName;
        }
        unset($_SESSION['installer2_challenge']);
        $challenge = null;
        $challengeExpired = true;
    } elseif (!is_string($challengeName) || !crm_install2_valid_key_name($challengeName)) {
        unset($_SESSION['installer2_challenge']);
        $challenge = null;
        $challengeExpired = true;
    }
}
$challengeValid = crm_install2_challenge_valid($directory, $challenge);

$posted = ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST'
    && ($_POST['installer2_action'] ?? '') === 'validate_key';
if ($posted) {
    $postedCsrf = $_POST['csrf'] ?? null;
    if (!is_string($postedCsrf) || !hash_equals($csrf, $postedCsrf)) {
        $error = 'La solicitud expiró. Volvé a cargar la página.';
    } elseif (!$challengeValid || !is_array($challenge)) {
        $message = 'La clave anterior no está disponible o venció. Se emitió una clave nueva.';
    } else {
        $submitted = isset($_POST['installer2_key']) && is_string($_POST['installer2_key'])
            ? strtolower(trim($_POST['installer2_key']))
            : '';
        $keyPath = $directory . DIRECTORY_SEPARATOR . (string) $challenge['name'];
        $stored = @file_get_contents($keyPath, false, null, 0, 65);
        $storedKey = is_string($stored) ? trim($stored) : '';
        if (strlen($submitted) !== 64
            || preg_match('/^[a-f0-9]{64}$/D', $submitted) !== 1
            || $storedKey === ''
            || !hash_equals($storedKey, $submitted)) {
            $failure = crm_install2_throttle_record_failure($directory);
            if (($failure['ok'] ?? false) !== true) {
                $statuses[$throttleLabel] = 'NO VÁLIDO';
                crm_install2_render_auth_page(
                    503,
                    $statuses,
                    'No se pudo registrar el intento fallido de acceso.',
                    (string) ($failure['error'] ?? 'No se pudo guardar el control privado de intentos.'),
                    $warnings,
                    ''
                );
                exit;
            }
            if (($failure['blocked'] ?? false) === true) {
                if (!@unlink($keyPath) && is_file($keyPath) && !is_link($keyPath)) {
                    $warnings[] = (string) $challenge['name'];
                }
                unset($_SESSION['installer2_challenge']);
                $statuses[$throttleLabel] = 'BLOQUEADO';
                $blockWarnings = [];
                foreach (crm_install2_unique_names($warnings) as $name) {
                    $blockWarnings[] = crm_install2_key_warning($name);
                }
                crm_install2_render_page(
                    403,
                    'Instalador CRM · fase 2',
                    'Se alcanzó el límite de intentos. El acceso queda bloqueado durante 30 minutos.',
                    null,
                    $blockWarnings,
                    $statuses,
                    '<p class="hint">Volvé a intentarlo después de 30 minutos.</p>'
                );
                exit;
            }
            $error = 'La clave ingresada no es válida.';
            $message = 'Ingresá la clave privada para autorizar esta sesión de instalador2.';
            $challengeValid = true;
        } else {
            if (!@unlink($keyPath)) {
                $warnings[] = (string) $challenge['name'];
            }
            unset($_SESSION['installer2_challenge']);
            crm_install2_throttle_clear($directory);
            if (!@session_regenerate_id(true)) {
                $error = 'No se pudo renovar la sesión segura. Volvé a intentarlo.';
                $challengeValid = false;
            } else {
                $_SESSION['installer2_auth'] = ['last_activity' => time()];
                $_SESSION['installer2_csrf'] = bin2hex(random_bytes(32));
                if ($warnings !== []) {
                    $_SESSION['installer2_warnings'] = crm_install2_unique_names($warnings);
                }
                header('Location: ?', true, 303);
                exit;
            }
        }
    }
}

$challengeValid = crm_install2_challenge_valid($directory, $_SESSION['installer2_challenge'] ?? null);
if (!$challengeValid) {
    $cleanupFailed = crm_install2_cleanup_keys($directory);
    $warnings = crm_install2_unique_names(array_merge($warnings, $cleanupFailed));
    $issued = crm_install2_issue_key($directory);
    if ($issued === null) {
        $statuses[$keyAccessLabel] = 'NO VÁLIDO';
        crm_install2_render_auth_page(
            503,
            $statuses,
            'No se pudo crear una clave privada de acceso.',
            null,
            $warnings,
            '<p class="hint">Revisá los permisos de escritura del directorio <code>'
                . crm_install2_escape($directory) . '</code>.</p>'
        );
        exit;
    }
    $_SESSION['installer2_challenge'] = ['name' => $issued['name'], 'issued_at' => time()];
    $challenge = $_SESSION['installer2_challenge'];
    if ($sessionExpired) {
        $message = 'La sesión autorizada caducó por inactividad. Se emitió una clave nueva.';
    } elseif ($challengeExpired) {
        $message = 'La clave anterior venció o dejó de estar disponible. Se emitió una clave nueva.';
    }
    $statuses[$keyAccessLabel] = 'OK';
} else {
    $challenge = $_SESSION['installer2_challenge'];
    $statuses[$keyAccessLabel] = 'OK';
}

$challengeName = (string) $challenge['name'];
$keyLabel = $directory . DIRECTORY_SEPARATOR . $challengeName;
$formHtml = '<p>Leé la clave en <code>' . crm_install2_escape($keyLabel) . '</code> e ingresala para continuar.</p>'
    . '<p class="hint">La clave vence a los 15 minutos desde su emisión y se consume al validarla correctamente.</p>'
    . '<form method="post" action="" autocomplete="off">'
    . '<input type="hidden" name="installer2_action" value="validate_key">'
    . '<input type="hidden" name="csrf" value="' . crm_install2_escape($csrf) . '">'
    . '<label for="installer2_key">Clave de acceso</label>'
    . '<input id="installer2_key" name="installer2_key" type="password" value="" maxlength="64"'
    . ' autocomplete="off" autocapitalize="none" autocorrect="off" spellcheck="false" required>'
    . '<button type="submit">Validar clave</button></form>';

crm_install2_render_auth_page(
    200,
    $statuses,
    $message,
    $error,
    $warnings,
    $formHtml
);
