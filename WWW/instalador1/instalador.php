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
    // Validate the submitted path without replacing the value stored by the
    // user with its canonical realpath representation.
    $resolved = @realpath($home);
    return is_string($resolved) && is_dir($resolved) ? $home : null;
}

function crm_install1_add_diagnostic(array &$diagnostics, string $operation, bool $ok, string $detail): void
{
    $diagnostics[] = [
        'operation' => $operation,
        'result' => ($ok ? 'OK: ' : 'ERROR: ') . $detail,
        'ok' => $ok,
    ];
}

function crm_install1_prepare_install_directory(string $directory, array &$diagnostics): bool
{
    if (is_link($directory)) {
        crm_install1_add_diagnostic($diagnostics, 'Rechazar enlace simbólico: ' . $directory, false, 'la ruta es un enlace simbólico.');
        return false;
    }

    if (is_dir($directory)) {
        crm_install1_add_diagnostic($diagnostics, 'Comprobar directorio: ' . $directory, true, 'el directorio ya existe.');
    } elseif (file_exists($directory)) {
        crm_install1_add_diagnostic($diagnostics, 'Crear directorio: ' . $directory, false, 'la ruta existe, pero no es un directorio.');
        return false;
    } else {
        $created = @mkdir($directory, 0777);
        $exists = is_dir($directory);
        crm_install1_add_diagnostic(
            $diagnostics,
            'mkdir(' . $directory . ', 0777)',
            $created && $exists,
            $created && $exists ? 'directorio creado.' : 'PHP no pudo crear el directorio; revisar permisos del directorio padre.'
        );
        if (!$created || !$exists) {
            return false;
        }
    }

    $chmodOk = @chmod($directory, 0777);
    $writable = is_writable($directory);
    $chmodResultOk = $chmodOk || $writable;
    crm_install1_add_diagnostic(
        $diagnostics,
        'chmod(' . $directory . ', 0777)',
        $chmodResultOk,
        $chmodOk
            ? 'permisos temporales aplicados.'
            : ($writable
                ? 'PHP no aplicó chmod, pero ya puede escribir en el directorio; se continúa.'
                : 'PHP no pudo aplicar los permisos temporales y tampoco tiene escritura efectiva.')
    );
    crm_install1_add_diagnostic(
        $diagnostics,
        'is_writable(' . $directory . ')',
        $writable,
        $writable ? 'PHP puede escribir en el directorio.' : 'PHP no tiene permiso efectivo de escritura.'
    );
    return $writable;
}

function crm_install1_save_home_file(string $configDirectory, string $home, array $routes, array &$diagnostics): bool
{
    if (!crm_install1_prepare_install_directory($configDirectory, $diagnostics)) {
        return false;
    }

    $settings = ['format' => 'CRM_INSTALL_HOME_V1', 'home' => $home, 'routes' => $routes];
    $json = json_encode($settings, JSON_UNESCAPED_SLASHES);
    if (!is_string($json)) {
        crm_install1_add_diagnostic($diagnostics, 'Codificar registro de rutas', false, 'no se pudo generar el contenido JSON.');
        return false;
    }
    crm_install1_add_diagnostic($diagnostics, 'Codificar registro de rutas', true, 'contenido generado.');
    $path = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    $contents = "<?php\nhttp_response_code(404);\nexit;\n// CRM_INSTALL_HOME_V1:" . base64_encode($json) . "\n";
    $handle = @fopen($path, 'x+b');
    if ($handle === false) {
        crm_install1_add_diagnostic(
            $diagnostics,
            'fopen(' . $path . ', x+b)',
            false,
            file_exists($path) || is_link($path)
                ? 'ya existe un registro; no se sobrescribió.'
                : 'PHP no pudo crear el archivo; revisar escritura y permisos del directorio.'
        );
        return false;
    }
    crm_install1_add_diagnostic($diagnostics, 'fopen(' . $path . ', x+b)', true, 'archivo creado sin sobrescribir contenido previo.');
    $fileModeOk = @chmod($path, 0600);
    crm_install1_add_diagnostic($diagnostics, 'chmod(' . $path . ', 0600)', $fileModeOk, $fileModeOk ? 'permisos del archivo aplicados.' : 'no se pudieron aplicar permisos al archivo.');
    $written = fwrite($handle, $contents);
    fflush($handle);
    fclose($handle);
    $writeOk = $written === strlen($contents);
    crm_install1_add_diagnostic($diagnostics, 'fwrite(' . $path . ')', $writeOk, $writeOk ? 'registro completo.' : 'escritura incompleta.');
    $finalModeOk = @chmod($path, 0600);
    crm_install1_add_diagnostic($diagnostics, 'chmod(' . $path . ', 0600)', $finalModeOk, $finalModeOk ? 'permisos restrictivos confirmados.' : 'no se pudieron confirmar permisos restrictivos.');
    if (!$writeOk || !$fileModeOk || !$finalModeOk) {
        @unlink($path);
        return false;
    }
    return true;
}

function crm_install1_prepare_key_directory(string $home): ?string
{
    // The user-entered HOME is the CRM root itself. Do not append another
    // "crm" directory to the submitted path.
    $crm = $home;
    $config = $crm . DIRECTORY_SEPARATOR . '.config';
    $install = $config . DIRECTORY_SEPARATOR . 'install';

    foreach ([$crm, $config, $install] as $directory) {
        if (is_link($directory)) {
            return null;
        }
        if (is_dir($directory)) {
            // Keep installation directories writable until final cleanup.
            @chmod($directory, 0777);
            if (!is_writable($directory)) {
                return null;
            }
            continue;
        }
        if (file_exists($directory) || !@mkdir($directory, 0777) && !is_dir($directory)) {
            return null;
        }
        @chmod($directory, 0777);
        if (!is_writable($directory)) {
            return null;
        }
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
    ?array $homeForm = null,
    array $diagnostics = []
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
    $diagnosticTable = '';
    if ($diagnostics !== []) {
        $diagnosticRows = '';
        foreach ($diagnostics as $diagnostic) {
            $operation = is_string($diagnostic['operation'] ?? null) ? $diagnostic['operation'] : 'Operación';
            $result = is_string($diagnostic['result'] ?? null) ? $diagnostic['result'] : 'ERROR: resultado no disponible.';
            $resultClass = ($diagnostic['ok'] ?? false) === true ? 'result-ok' : 'result-error';
            $diagnosticRows .= '<tr><td>' . crm_install1_escape($operation) . '</td><td class="' . $resultClass . '">'
                . crm_install1_escape($result) . '</td></tr>';
        }
        $diagnosticTable = '<h2>Diagnóstico de directorios y permisos</h2><table><thead><tr>'
            . '<th scope="col">Comando u operación</th><th scope="col">Resultado</th></tr></thead><tbody>'
            . $diagnosticRows . '</tbody></table>';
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
            . '<p>Leé la clave en <code>HOME/.config/install/' . $safeName . '</code> e ingresala para continuar.</p>'
            . '<form method="post" autocomplete="off">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($csrf) . '">'
            . '<label for="confirmation">Clave de confirmación</label>'
            . '<input id="confirmation" name="confirmation" type="password" inputmode="text" maxlength="64" required autocomplete="off">'
            . '<button type="submit">Validar y continuar</button></form>';
    }
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM</title><style>body{font:16px system-ui,sans-serif;max-width:42rem;margin:3rem auto;padding:0 1rem;color:#20252b}main{border:1px solid #aaa;border-radius:8px;padding:1.5rem}label,input,button{display:block;margin:.8rem 0}input{box-sizing:border-box;width:100%;padding:.7rem;font:inherit}button{padding:.7rem 1rem;font:inherit}table{width:100%;border-collapse:collapse;margin:1rem 0}th,td{padding:.65rem;text-align:left;border:1px solid #aaa;overflow-wrap:anywhere}th{background:#f2f4f6}.error,.result-error{color:#a00;font-weight:700}.result-ok{color:#075b2a;font-weight:700}</style></head><body><main>'
        . '<h1>Instalador CRM</h1><p>' . $safeMessage . '</p>' . $checkTable . $diagnosticTable . $safeError . $form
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
        $diagnostics = [];
        if (!is_string($postedCsrf) || !is_string($_SESSION['installer1_csrf'] ?? null)
            || !hash_equals($_SESSION['installer1_csrf'], $postedCsrf)) {
            crm_install1_render($preflightMessage, null, '', 'La solicitud expiró. Volvé a cargar la página.', $checkResults);
        }
        if (!is_string($postedHome) || $postedHome === '' || $postedHome[0] !== '/') {
            crm_install1_add_diagnostic($diagnostics, 'Validar ruta ingresada', false, 'ingresá una ruta física absoluta que comience con /.');
            $homeError = 'Ingresá una ruta física absoluta que comience con /.';
        } else {
            // Keep the exact submitted string for persistence and comparison.
            // realpath() is used only to validate the target and its location.
            $validatedHome = @realpath($postedHome);
            $homeAlreadyExists = is_string($validatedHome) && is_dir($validatedHome);
            $homeCanBeCreated = false;
            if (!$homeAlreadyExists) {
                $homeParentPath = dirname($postedHome);
                $homeLeaf = basename($postedHome);
                $validatedHomeParent = @realpath($homeParentPath);
                if (is_string($validatedHomeParent) && is_dir($validatedHomeParent)
                    && $homeLeaf !== '' && $homeLeaf !== '.' && $homeLeaf !== '..'
                    && !file_exists($postedHome) && !is_link($postedHome)) {
                    $validatedHome = rtrim($validatedHomeParent, DIRECTORY_SEPARATOR)
                        . DIRECTORY_SEPARATOR . $homeLeaf;
                    $homeCanBeCreated = true;
                }
            }
            $homePathValid = $homeAlreadyExists || $homeCanBeCreated;
            $documentRootValue = $_SERVER['DOCUMENT_ROOT'] ?? null;
            $resolvedDocumentRoot = is_string($documentRootValue) && $documentRootValue !== ''
                ? realpath($documentRootValue)
                : false;
            $scriptName = parse_url((string) ($_SERVER['SCRIPT_NAME'] ?? ''), PHP_URL_PATH);
            $installDirectory = realpath(__DIR__);
            crm_install1_add_diagnostic(
                $diagnostics,
                'Resolver DocumentRoot: ' . (is_string($documentRootValue) ? $documentRootValue : '(vacío)'),
                is_string($resolvedDocumentRoot),
                is_string($resolvedDocumentRoot) ? 'DocumentRoot resuelto a ' . $resolvedDocumentRoot . '.' : 'DOCUMENT_ROOT falta o no apunta a un directorio existente.'
            );
            crm_install1_add_diagnostic(
                $diagnostics,
                'Resolver directorio del instalador: ' . __DIR__,
                is_string($installDirectory) && is_dir($installDirectory),
                is_string($installDirectory) ? 'directorio físico confirmado.' : 'no se pudo resolver como directorio físico.'
            );
            crm_install1_add_diagnostic(
                $diagnostics,
                'Resolver ruta pública: ' . (is_string($_SERVER['SCRIPT_NAME'] ?? null) ? $_SERVER['SCRIPT_NAME'] : '(vacía)'),
                is_string($scriptName) && $scriptName !== '' && $scriptName[0] === '/',
                is_string($scriptName) && $scriptName !== '' && $scriptName[0] === '/' ? 'ruta pública válida.' : 'no se pudo resolver la ruta pública de instalador1.'
            );
            if (is_string($installDirectory)) {
                $installerWritable = is_writable($installDirectory);
                crm_install1_add_diagnostic(
                    $diagnostics,
                    'is_writable(' . $installDirectory . ')',
                    $installerWritable,
                    $installerWritable ? 'PHP puede crear el subdirectorio .config.' : 'PHP no puede crear .config; revisar permisos del directorio padre con el hosting.'
                );
            }
            crm_install1_add_diagnostic(
                $diagnostics,
                'Validar ruta ingresada: ' . $postedHome,
                $homePathValid,
                $homeAlreadyExists
                    ? 'el directorio existe y se conservó literalmente.'
                    : ($homeCanBeCreated
                        ? 'el directorio no existe; su padre existe y se intentará crear la ruta ingresada literalmente.'
                        : 'no existe un directorio padre válido para crear la ruta, o la ruta ya existe con otro tipo de archivo.')
            );
            $isPublicHome = is_string($validatedHome) && is_string($resolvedDocumentRoot)
                && ($validatedHome === $resolvedDocumentRoot
                    || str_starts_with($validatedHome, $resolvedDocumentRoot . DIRECTORY_SEPARATOR));
            crm_install1_add_diagnostic(
                $diagnostics,
                'Comprobar HOME fuera de DocumentRoot',
                $homePathValid && is_string($resolvedDocumentRoot) && !$isPublicHome,
                $isPublicHome
                    ? 'la ruta ingresada está dentro del área pública.'
                    : (!is_string($resolvedDocumentRoot)
                        ? 'no se pudo validar porque DocumentRoot no está disponible.'
                        : (!$homePathValid
                            ? 'no se pudo validar porque la ruta ingresada no es válida.'
                            : 'la ruta ingresada queda fuera del área pública.'))
            );
            $homeDirectoriesReady = false;
            if (is_string($resolvedDocumentRoot)
                && is_string($scriptName) && $scriptName !== '' && $scriptName[0] === '/'
                && is_string($installDirectory)
                && $homePathValid && !$isPublicHome
                && ($savedHome === null || $savedHome === $postedHome)) {
                $homeDirectoriesReady = true;
                foreach (['', '.config', '.config' . DIRECTORY_SEPARATOR . 'install'] as $relativePath) {
                    $directory = $relativePath === ''
                        ? $postedHome
                        : $postedHome . DIRECTORY_SEPARATOR . $relativePath;
                    if (!crm_install1_prepare_install_directory($directory, $diagnostics)) {
                        $homeDirectoriesReady = false;
                    }
                }
            }
            if (!is_string($resolvedDocumentRoot)) {
                $homeError = 'No se pudo resolver DocumentRoot para validar que HOME quede fuera del área pública.';
            } elseif (!is_string($scriptName) || $scriptName === '' || $scriptName[0] !== '/') {
                $homeError = 'No se pudo resolver la ruta pública efectiva de instalador1.';
            } elseif (!$homePathValid
                || $validatedHome === DIRECTORY_SEPARATOR || $isPublicHome) {
                $homeError = 'La ruta debe existir como directorio físico y quedar fuera del DocumentRoot.';
            } elseif ($savedHome !== null && $savedHome !== $postedHome) {
                $homeError = 'El HOME ya está registrado y no se puede reemplazar desde este paso.';
            } elseif ($savedHome === null && !is_string($installDirectory)) {
                $homeError = 'No se pudo resolver el directorio físico de instalador1.';
            } elseif ($savedHome === null && !$homeDirectoriesReady) {
                $homeError = 'Hay pasos de preparación con error. Si un chmod falla pero is_writable() figura OK, podés continuar. Si una ruta requerida no existe o is_writable() figura ERROR, corregí ese paso antes de seguir.';
            } elseif ($savedHome === null && !crm_install1_save_home_file($configDirectory, $postedHome, [
                'document_root' => $resolvedDocumentRoot,
                'installer_directory' => $installDirectory,
                'installer_public_path' => $scriptName,
                'public_base_path' => dirname($scriptName),
            ], $diagnostics)) {
                $homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
                $homeError = 'No se pudo crear el registro de la ruta en: ' . $homeFilePath
                    . '. Revisá la tabla para ver qué paso falló; no se sobrescribió ningún archivo.';
            } else {
                $publicScriptPath = is_string($scriptName) ? $scriptName : 'No resuelta';
                crm_install1_render(
                    'HOME confirmado y registrado. HOME: ' . $postedHome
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
        crm_install1_render($preflightMessage, null, '', $homeError ?? 'No se pudo validar HOME.', $checkResults, $homeForm, $diagnostics);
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
