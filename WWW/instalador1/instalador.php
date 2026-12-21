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
    // Use the account-provided runtime value only; repository placeholders and
    // nearby directory names are not reliable HOME detection.
    $environmentHome = getenv('HOME');
    if (is_string($environmentHome) && $environmentHome !== '' && $environmentHome[0] === '/') {
        $resolved = realpath($environmentHome);
        return is_string($resolved) && is_dir($resolved) ? $resolved : null;
    }
    return null;
}

function crm_install1_read_home_file(string $configDirectory): ?string
{
    $path = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    if (!is_file($path) || is_link($path) || !is_readable($path)) {
        return null;
    }
    $contents = @file_get_contents($path);
    if (!is_string($contents) || strlen($contents) > 4096
        || preg_match('/^\/\/ CRM_INSTALL_HOME_V1:([A-Za-z0-9+\/=]+)$/m', $contents, $matches) !== 1) {
        return null;
    }
    $decoded = base64_decode($matches[1], true);
    $settings = is_string($decoded) ? json_decode($decoded, true) : null;
    $home = is_array($settings) && ($settings['format'] ?? null) === 'CRM_INSTALL_HOME_V1'
        ? ($settings['home'] ?? null)
        : null;
    if (!is_string($home) || $home === '' || $home[0] !== '/') {
        return null;
    }
    $resolved = realpath($home);
    return is_string($resolved) && is_dir($resolved) ? $resolved : null;
}

function crm_install1_save_home_file(string $configDirectory, string $home, array $routes): bool
{
    if (is_link($configDirectory)) {
        return false;
    }
    if (!is_dir($configDirectory)
        && (!@mkdir($configDirectory, 0700) || !is_dir($configDirectory))) {
        return false;
    }
    @chmod($configDirectory, 0700);

    $settings = ['format' => 'CRM_INSTALL_HOME_V1', 'home' => $home, 'routes' => $routes];
    $json = json_encode($settings, JSON_UNESCAPED_SLASHES);
    if (!is_string($json)) {
        return false;
    }
    $path = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    $contents = "<?php\nhttp_response_code(404);\nexit;\n// CRM_INSTALL_HOME_V1:" . base64_encode($json) . "\n";
    $handle = @fopen($path, 'x+b');
    if ($handle === false) {
        return false;
    }
    @chmod($path, 0600);
    $written = fwrite($handle, $contents);
    fflush($handle);
    fclose($handle);
    if ($written !== strlen($contents) || !@chmod($path, 0600)) {
        @unlink($path);
        return false;
    }
    return true;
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
    $publicPath = parse_url($scriptPath, PHP_URL_PATH);
    if (!is_string($publicPath) || $publicPath === '' || $publicPath[0] !== '/') {
        return null;
    }

    // Keep the active public subdirectory. The repository's phase-1 directory
    // name does not necessarily appear in the hosting URL (for example,
    // /crm/instalador.php is served from WWW/instalador1/instalador.php).
    $scriptDirectory = dirname($publicPath);
    if (strtolower(basename($scriptDirectory)) === 'instalador1') {
        $scriptDirectory = dirname($scriptDirectory);
    }

    $publicBasePath = rtrim(str_replace('\\', '/', $scriptDirectory), '/');
    if ($publicBasePath === '.' || $publicBasePath === DIRECTORY_SEPARATOR) {
        $publicBasePath = '';
    }

    return $publicBasePath . '/instalador2/';
}

function crm_install1_render(
    string $message,
    ?string $keyName,
    string $csrf,
    ?string $error = null,
    array $checks = [],
    ?array $homeForm = null
): void
{
    http_response_code($error === null ? 200 : 403);
    $safeMessage = crm_install1_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install1_escape($error) . '</p>';
    $checkTable = '';
    if ($checks !== []) {
        $checkRows = '';
        foreach ($checks as $name => $result) {
            $checkRows .= '<tr><td>' . crm_install1_escape((string) $name) . '</td><td>'
                . crm_install1_escape((string) $result) . '</td></tr>';
        }
        $checkTable = '<table><thead><tr><th scope="col">Requisito</th><th scope="col">Resultado</th></tr></thead><tbody>'
            . $checkRows . '</tbody></table>';
    }
    $form = '';
    if (is_array($homeForm) && is_string($homeForm['csrf'] ?? null)) {
        $homeValue = is_string($homeForm['value'] ?? null) ? $homeForm['value'] : '';
        $form = '<h2>Localización de HOME</h2><form method="post" autocomplete="off">'
            . '<input type="hidden" name="installer_step" value="home">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($homeForm['csrf']) . '">'
            . '<label for="home_path">HOME detectado (confirmalo o corregilo) o ingresá su ruta física absoluta</label>'
            . '<input id="home_path" name="home_path" type="text" inputmode="text" value="'
            . crm_install1_escape($homeValue) . '" placeholder="/ruta/absoluta/al/home" required>'
            . '<button type="submit">Confirmar HOME</button></form>';
    }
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
        . '<title>Instalador CRM</title><style>body{font:16px system-ui,sans-serif;max-width:42rem;margin:3rem auto;padding:0 1rem;color:#20252b}main{border:1px solid #aaa;border-radius:8px;padding:1.5rem}label,input,button{display:block;margin:.8rem 0}input{box-sizing:border-box;width:100%;padding:.7rem}button{padding:.7rem 1rem}table{width:100%;border-collapse:collapse;margin:1rem 0}th,td{padding:.65rem;text-align:left;border:1px solid #aaa}th{background:#f2f4f6}.error{color:#a00}</style></head><body><main>'
        . '<h1>Instalador CRM</h1><p>' . $safeMessage . '</p>' . $checkTable . $safeError . $form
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

// The marker is checked only at the approved installer1-local path. Its
// contents are never read before authorization.
$configDirectory = __DIR__ . DIRECTORY_SEPARATOR . '.config';
$existingInstallation = crm_install1_has_existing_state($configDirectory);
$preflightChecks = [
    'PHP 8.0 o superior' => version_compare(PHP_VERSION, '8.0.0', '>='),
    'Extensión ZipArchive' => class_exists(ZipArchive::class),
    'Transporte HTTP (cURL o allow_url_fopen)' => function_exists('curl_init')
        || filter_var((string) ini_get('allow_url_fopen'), FILTER_VALIDATE_BOOLEAN),
];
$failedChecks = [];
$checkResults = [];
foreach ($preflightChecks as $label => $passed) {
    $checkResults[$label] = $passed ? 'OK' : 'FALTA';
    if (!$passed) {
        $failedChecks[] = $label;
    }
}
$preflightMessage = 'Comprobaciones iniciales';
$preflightError = $failedChecks === []
    ? null
    : 'Antes de continuar, resolvé estos requisitos: ' . implode(', ', $failedChecks) . '.';
$handoff = $_SESSION['installer1_handoff'] ?? null;
$handoffValid = is_array($handoff)
    && in_array($handoff['mode'] ?? null, ['clean', 'existing_confirmed'], true)
    && is_int($handoff['created_at'] ?? null)
    && time() - $handoff['created_at'] <= 1800;

if ($handoffValid) {
    $savedHome = crm_install1_read_home_file($configDirectory);
    $homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    if ((file_exists($homeFilePath) || is_link($homeFilePath)) && $savedHome === null) {
        crm_install1_render(
            'No se pudo leer de forma segura la configuración de HOME existente.',
            null,
            '',
            'No se sobrescribió ningún archivo.'
        );
    }

    if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['installer_step'] ?? '') === 'home') {
        $postedCsrf = $_POST['csrf'] ?? null;
        $postedHome = $_POST['home_path'] ?? null;
        if (!is_string($postedCsrf) || !is_string($_SESSION['installer1_csrf'] ?? null)
            || !hash_equals($_SESSION['installer1_csrf'], $postedCsrf)) {
            crm_install1_render($preflightMessage, null, '', 'La solicitud expiró. Volvé a cargar la página.', $checkResults);
        }
        if (!is_string($postedHome) || $postedHome === '' || $postedHome[0] !== '/') {
            $homeError = 'Ingresá una ruta física absoluta que comience con /.';
        } else {
            $resolvedHome = realpath($postedHome);
            $documentRootValue = $_SERVER['DOCUMENT_ROOT'] ?? null;
            $resolvedDocumentRoot = is_string($documentRootValue) && $documentRootValue !== ''
                ? realpath($documentRootValue)
                : false;
            $scriptName = parse_url((string) ($_SERVER['SCRIPT_NAME'] ?? ''), PHP_URL_PATH);
            $installDirectory = realpath(__DIR__);
            $isPublicHome = is_string($resolvedHome) && is_string($resolvedDocumentRoot)
                && ($resolvedHome === $resolvedDocumentRoot
                    || str_starts_with($resolvedHome, $resolvedDocumentRoot . DIRECTORY_SEPARATOR));
            if (!is_string($resolvedDocumentRoot)) {
                $homeError = 'No se pudo resolver DocumentRoot para validar que HOME quede fuera del área pública.';
            } elseif (!is_string($scriptName) || $scriptName === '' || $scriptName[0] !== '/') {
                $homeError = 'No se pudo resolver la ruta pública efectiva de instalador1.';
            } elseif (!is_string($resolvedHome) || !is_dir($resolvedHome)
                || $resolvedHome === DIRECTORY_SEPARATOR || $isPublicHome) {
                $homeError = 'La ruta debe existir como directorio físico y quedar fuera del DocumentRoot.';
            } elseif ($savedHome !== null && $savedHome !== $resolvedHome) {
                $homeError = 'El HOME ya está registrado y no se puede reemplazar desde este paso.';
            } elseif ($savedHome === null && !is_string($installDirectory)) {
                $homeError = 'No se pudo resolver el directorio físico de instalador1.';
            } elseif ($savedHome === null && !crm_install1_save_home_file($configDirectory, $resolvedHome, [
                'document_root' => $resolvedDocumentRoot,
                'installer_directory' => $installDirectory,
                'installer_public_path' => $scriptName,
                'public_base_path' => dirname($scriptName),
            ])) {
                $homeError = 'No se pudo registrar HOME de forma privada; no se reemplazó ningún archivo.';
            } else {
                $publicScriptPath = is_string($scriptName) ? $scriptName : 'No resuelta';
                crm_install1_render(
                    'HOME confirmado y registrado. HOME: ' . $resolvedHome
                        . ' | DocumentRoot: ' . $resolvedDocumentRoot
                        . ' | Ruta pública de instalador1: ' . $publicScriptPath
                        . ' | Directorio físico del instalador: ' . $installDirectory,
                    null,
                    '',
                    null,
                    $checkResults
                );
            }
        }
        $homeForm = ['csrf' => $_SESSION['installer1_csrf'], 'value' => is_string($postedHome) ? $postedHome : ''];
        crm_install1_render($preflightMessage, null, '', $homeError ?? 'No se pudo validar HOME.', $checkResults, $homeForm);
    }

    if ($savedHome !== null) {
        $scriptName = parse_url((string) ($_SERVER['SCRIPT_NAME'] ?? ''), PHP_URL_PATH);
        $publicScriptPath = is_string($scriptName) ? $scriptName : 'No resuelta';
        $documentRootValue = $_SERVER['DOCUMENT_ROOT'] ?? null;
        $resolvedDocumentRoot = is_string($documentRootValue) && $documentRootValue !== ''
            ? realpath($documentRootValue)
            : false;
        crm_install1_render(
            'HOME confirmado: ' . $savedHome . ' | DocumentRoot: '
                . (is_string($resolvedDocumentRoot) ? $resolvedDocumentRoot : 'No resuelto')
                . ' | Ruta pública de instalador1: ' . $publicScriptPath
                . ' | Directorio físico del instalador: ' . __DIR__,
            null,
            '',
            null,
            $checkResults
        );
    }

    if (!is_string($_SESSION['installer1_csrf'] ?? null)) {
        $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
    }
    $candidateHome = crm_install1_private_home() ?? '';
    $homeForm = $preflightError === null
        ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => $candidateHome]
        : null;
    crm_install1_render($preflightMessage, null, '', $preflightError, $checkResults, $homeForm);
}

if (!$existingInstallation) {
    if (!session_regenerate_id(true)) {
        http_response_code(503);
        echo 'No se pudo preparar una sesión segura para continuar.';
        exit;
    }
    $_SESSION['installer1_handoff'] = ['mode' => 'clean', 'created_at' => time()];
    $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
    $candidateHome = crm_install1_private_home() ?? '';
    $homeForm = $preflightError === null
        ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => $candidateHome]
        : null;
    crm_install1_render($preflightMessage, null, '', $preflightError, $checkResults, $homeForm);
}

$homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
$privateHome = (file_exists($homeFilePath) || is_link($homeFilePath))
    ? crm_install1_read_home_file($configDirectory)
    : null;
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
        $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
        $savedHome = crm_install1_read_home_file($configDirectory);
        if ($savedHome !== null) {
            crm_install1_render(
                'HOME confirmado: ' . $savedHome,
                null,
                '',
                $preflightError,
                $checkResults
            );
        }
        $candidateHome = crm_install1_private_home() ?? '';
        $homeForm = $preflightError === null
            ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => $candidateHome]
            : null;
        crm_install1_render($preflightMessage, null, '', $preflightError, $checkResults, $homeForm);
    }
    $_SESSION['installer1_attempts'] = $attempts;
}

$message = 'La validación de instalación previa es obligatoria antes de continuar.';
crm_install1_render($message, $keyName, $csrf, $error);
