<?php
declare(strict_types=1);

// Bootstrap nativo de instalador1: no carga Laravel ni archivos PHP auxiliares.
error_reporting(0);
ini_set('display_errors', '0');
define('CRM_INSTALL1_CSP_NONCE', bin2hex(random_bytes(16)));
// Versión del paquete de instalador1. Se reemplaza en la compilación a partir
// de version.json (scripts/compilar_instalador1.php); debe coincidir con la
// release versionada de instalador2 (<raíz pública>/releases/<versión>/instalador2/).
const CRM_INSTALL1_VERSION = '0.0.2';
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; script-src 'nonce-" . CRM_INSTALL1_CSP_NONCE . "'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");

function crm_install1_escape(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}

function crm_install1_https(): bool
{
    return strtolower((string) ($_SERVER['HTTPS'] ?? '')) === 'on'
        || (string) ($_SERVER['SERVER_PORT'] ?? '') === '443';
}

function crm_install1_detect_routes(): array
{
    // Single source of truth for the public root: the installer file is
    // placed directly in <raíz pública>, so __DIR__ is the public root.
    // The public URL path is derived only from the physical relation between
    // realpath(__DIR__) and realpath(DOCUMENT_ROOT); SCRIPT_NAME/REQUEST_URI
    // are never used to guess it.
    $result = [
        'ok' => false,
        'error' => null,
        'public_root' => null,
        'document_root' => null,
        'public_url_path' => null,
        'public_url' => null,
        'installer_directory' => null,
    ];

    $installerDirectory = realpath(__DIR__);
    if (!is_string($installerDirectory) || !is_dir($installerDirectory)) {
        $result['error'] = 'No se pudo resolver la raíz pública física del instalador (__DIR__).';
        return $result;
    }
    $result['installer_directory'] = $installerDirectory;
    $result['public_root'] = $installerDirectory;

    $documentRootValue = $_SERVER['DOCUMENT_ROOT'] ?? null;
    $documentRoot = is_string($documentRootValue) && $documentRootValue !== ''
        ? realpath($documentRootValue)
        : false;
    if (!is_string($documentRoot) || !is_dir($documentRoot)) {
        $result['error'] = 'DOCUMENT_ROOT falta o no apunta a un directorio existente. El instalador se detiene sin inventar la ruta pública.';
        return $result;
    }
    $result['document_root'] = $documentRoot;

    $normalizedDocumentRoot = rtrim($documentRoot, DIRECTORY_SEPARATOR);
    if ($normalizedDocumentRoot === '') {
        $normalizedDocumentRoot = DIRECTORY_SEPARATOR;
    }
    $prefix = $normalizedDocumentRoot === DIRECTORY_SEPARATOR
        ? DIRECTORY_SEPARATOR
        : $normalizedDocumentRoot . DIRECTORY_SEPARATOR;
    if ($installerDirectory === $normalizedDocumentRoot) {
        $relativePath = '';
    } elseif (str_starts_with($installerDirectory, $prefix)) {
        $relativePath = substr($installerDirectory, strlen($prefix));
    } else {
        $result['error'] = 'La raíz pública física (' . $installerDirectory . ') no está contenida en el DocumentRoot (' . $documentRoot . '). El instalador se detiene sin inventar la ruta pública.';
        return $result;
    }
    $relativePath = trim(str_replace(DIRECTORY_SEPARATOR, '/', $relativePath), '/');
    $result['public_url_path'] = '/' . ($relativePath === '' ? '' : $relativePath . '/');

    $host = $_SERVER['HTTP_HOST'] ?? '';
    if (is_string($host) && $host !== '' && preg_match('/^[A-Za-z0-9.\-:\[\]]+$/', $host) === 1) {
        $result['public_url'] = 'https://' . $host . $result['public_url_path'];
    }

    $result['ok'] = true;
    return $result;
}

function crm_install1_read_home_map(string $configDirectory): ?array
{
    // Validate the full CRM_INSTALL_HOME_V2 map structurally. A V1, truncated
    // or mismatched map is considered incomplete: it is never completed by
    // inference and never overwritten automatically.
    $path = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    if (!is_file($path) || is_link($path) || !is_readable($path)) {
        return null;
    }
    $size = @filesize($path);
    if (!is_int($size) || $size <= 0 || $size > 8192) {
        return null;
    }
    // The map is a PHP file that returns its array only when the loader
    // defines CRM_INSTALL_MAP first. A direct HTTP request, or any foreign
    // include, hits the 404 guard and never exposes the routes.
    if (!defined('CRM_INSTALL_MAP')) {
        define('CRM_INSTALL_MAP', true);
    }
    try {
        $settings = require $path;
    } catch (\Throwable $exception) {
        return null;
    }
    if (!is_array($settings) || ($settings['format'] ?? null) !== 'CRM_INSTALL_HOME_V2') {
        return null;
    }

    $home = $settings['home'] ?? null;
    if (!is_string($home) || $home === '' || $home[0] !== '/' || strpos($home, "\0") !== false) {
        return null;
    }
    // Validate the submitted path without replacing the value stored by the
    // user with its canonical realpath representation.
    $resolvedHome = @realpath($home);
    if (!is_string($resolvedHome) || !is_dir($resolvedHome)) {
        return null;
    }

    $configDir = $settings['config_dir'] ?? null;
    if (!is_string($configDir) || $configDir === '' || $configDir[0] !== '/'
        || strpos($configDir, "\0") !== false) {
        return null;
    }
    if (rtrim($configDir, '/') !== rtrim($home, '/') . '/.config') {
        return null;
    }

    $routes = $settings['routes'] ?? null;
    if (!is_array($routes)) {
        return null;
    }
    foreach (['document_root', 'public_root', 'public_url_path', 'installer_directory'] as $field) {
        $value = $routes[$field] ?? null;
        if (!is_string($value) || $value === '' || $value[0] !== '/'
            || strpos($value, "\0") !== false) {
            return null;
        }
    }

    $detected = crm_install1_detect_routes();
    if (!$detected['ok']) {
        return null;
    }
    if ($routes['public_root'] !== $detected['public_root']
        || $routes['document_root'] !== $detected['document_root']
        || $routes['public_url_path'] !== $detected['public_url_path']
        || $routes['installer_directory'] !== $detected['installer_directory']) {
        return null;
    }

    return $settings;
}

function crm_install1_read_home_file(string $configDirectory): ?string
{
    $map = crm_install1_read_home_map($configDirectory);
    return $map === null ? null : (string) $map['home'];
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
        @chmod($directory, 0777);
        crm_install1_add_diagnostic($diagnostics, 'Comprobar directorio: ' . $directory, true, 'el directorio ya existe.');
    } elseif (file_exists($directory)) {
        crm_install1_add_diagnostic($diagnostics, 'Crear directorio: ' . $directory, false, 'la ruta existe, pero no es un directorio.');
        return false;
    } else {
        $created = @mkdir($directory, 0777);
        $exists = is_dir($directory);
        if ($created && $exists) {
            @chmod($directory, 0777);
        }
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

    $writable = is_writable($directory);
    crm_install1_add_diagnostic(
        $diagnostics,
        'is_writable(' . $directory . ')',
        $writable,
        $writable ? 'PHP puede escribir en el directorio.' : 'PHP no tiene permiso efectivo de escritura.'
    );
    return $writable;
}

function crm_install1_prepare_downloads_directory(string $home, array &$diagnostics = []): ?string
{
    $crmHome = rtrim($home, DIRECTORY_SEPARATOR);
    $base = $crmHome . DIRECTORY_SEPARATOR . 'descargas';

    foreach ([$crmHome, $base] as $directory) {
        if (is_link($directory)) {
            crm_install1_add_diagnostic($diagnostics, 'Rechazar enlace simbólico en descargas: ' . $directory, false, 'la ruta es un enlace simbólico.');
            return null;
        }
        if (!is_dir($directory)) {
            if (file_exists($directory)) {
                crm_install1_add_diagnostic($diagnostics, 'Preparar descargas: ' . $directory, false, 'la ruta existe y no es un directorio.');
                return null;
            }
            $created = @mkdir($directory, 0777);
            @chmod($directory, 0777);
            if (!$created && !is_dir($directory)) {
                crm_install1_add_diagnostic($diagnostics, 'mkdir(' . $directory . ', 0777)', false, 'PHP no pudo crear el directorio.');
                return null;
            }
            crm_install1_add_diagnostic($diagnostics, 'mkdir(' . $directory . ', 0777)', true, 'directorio creado.');
        } else {
            @chmod($directory, 0777);
        }
        if (!is_writable($directory)) {
            crm_install1_add_diagnostic($diagnostics, 'is_writable(' . $directory . ')', false, 'PHP no tiene permiso efectivo de escritura.');
            return null;
        }
    }

    if (isset($_SESSION) && is_array($_SESSION)) {
        $_SESSION['installer1_downloads_dir'] = $base;
    }
    crm_install1_add_diagnostic($diagnostics, 'Preparar directorio de descargas: ' . $base, true, 'directorio existente y escribible.');
    return $base;
}

function crm_install1_validate_home_path(string $postedHome, array &$diagnostics): array
{
    $result = [
        'valid' => false,
        'exists' => false,
        'path' => null,
        'document_root' => null,
        'public_root' => null,
        'public_url_path' => null,
        'public_url' => null,
        'installer_directory' => null,
        'error' => null,
    ];

    $routes = crm_install1_detect_routes();
    $result['document_root'] = $routes['document_root'];
    $result['public_root'] = $routes['public_root'];
    $result['public_url_path'] = $routes['public_url_path'];
    $result['public_url'] = $routes['public_url'];
    $result['installer_directory'] = $routes['installer_directory'];

    $documentRootValue = $_SERVER['DOCUMENT_ROOT'] ?? null;
    crm_install1_add_diagnostic(
        $diagnostics,
        'Resolver DocumentRoot: ' . (is_string($documentRootValue) && $documentRootValue !== '' ? $documentRootValue : '(vacío)'),
        $routes['document_root'] !== null,
        $routes['document_root'] !== null
            ? 'DocumentRoot resuelto a ' . $routes['document_root'] . '.'
            : 'DOCUMENT_ROOT falta o no apunta a un directorio existente.'
    );
    crm_install1_add_diagnostic(
        $diagnostics,
        'Resolver directorio del instalador: ' . __DIR__,
        $routes['installer_directory'] !== null,
        $routes['installer_directory'] !== null
            ? 'raíz pública física confirmada.'
            : 'no se pudo resolver como directorio físico.'
    );
    crm_install1_add_diagnostic(
        $diagnostics,
        'Resolver raíz pública y camino público: ' . (string) ($routes['public_root'] ?? ''),
        $routes['ok'],
        $routes['ok']
            ? 'raíz pública contenida en DocumentRoot; camino público ' . $routes['public_url_path'] . '.'
            : (string) $routes['error']
    );

    if ($postedHome === '' || $postedHome[0] !== '/' || strpos($postedHome, "\0") !== false) {
        $result['error'] = 'Ingresá una ruta física absoluta que comience con /.';
        crm_install1_add_diagnostic($diagnostics, 'Validar ruta ingresada: ' . $postedHome, false, $result['error']);
        return $result;
    }

    $trimmed = rtrim($postedHome, '/');
    $leaf = basename($trimmed);
    if ($trimmed === '' || $leaf === '' || $leaf === '.' || $leaf === '..') {
        $result['error'] = 'La ruta ingresada no es un directorio válido.';
        crm_install1_add_diagnostic($diagnostics, 'Validar ruta ingresada: ' . $postedHome, false, $result['error']);
        return $result;
    }

    if (is_link($postedHome) || is_link($trimmed)) {
        $result['error'] = 'La ruta ingresada no puede ser un enlace simbólico.';
        crm_install1_add_diagnostic($diagnostics, 'Rechazar enlace simbólico: ' . $trimmed, false, $result['error']);
        return $result;
    }

    if (file_exists($trimmed)) {
        if (!is_dir($trimmed)) {
            $result['error'] = 'La ruta ingresada existe, pero no es un directorio.';
            crm_install1_add_diagnostic($diagnostics, 'Comprobar directorio: ' . $trimmed, false, $result['error']);
            return $result;
        }
        $canonical = realpath($trimmed);
        if (!is_string($canonical) || !is_dir($canonical)) {
            $result['error'] = 'No se pudo resolver el directorio ingresado.';
            crm_install1_add_diagnostic($diagnostics, 'Resolver ruta física: ' . $trimmed, false, $result['error']);
            return $result;
        }
        $result['exists'] = true;
        $result['path'] = $canonical;
    } else {
        $parent = realpath(dirname($trimmed));
        if (!is_string($parent) || !is_dir($parent)) {
            $result['error'] = 'El directorio padre de la ruta ingresada no existe. Creá primero el directorio padre o verificá la ruta.';
            crm_install1_add_diagnostic($diagnostics, 'Resolver directorio padre de: ' . $trimmed, false, $result['error']);
            return $result;
        }
        $canonical = rtrim($parent, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . $leaf;
        if (file_exists($canonical) || is_link($canonical)) {
            $result['error'] = 'La ruta ingresada existe con otro tipo de archivo o enlace simbólico.';
            crm_install1_add_diagnostic($diagnostics, 'Comprobar ruta de destino: ' . $canonical, false, $result['error']);
            return $result;
        }
        $result['path'] = $canonical;
    }

    $homePathValid = $result['path'] !== null;
    crm_install1_add_diagnostic(
        $diagnostics,
        'Validar ruta ingresada: ' . $postedHome,
        $homePathValid,
        $result['exists']
            ? 'el directorio existe y se resolvió correctamente.'
            : 'el directorio no existe; su padre existe y el usuario deberá crearlo antes de continuar.'
    );

    if ($result['document_root'] === null) {
        $result['error'] = 'No se pudo resolver DocumentRoot para validar que HOME quede fuera del área pública.';
        return $result;
    }
    if (!$routes['ok']) {
        $result['error'] = (string) $routes['error'];
        return $result;
    }

    $isPublicHome = $result['path'] === $result['document_root']
        || str_starts_with($result['path'], $result['document_root'] . DIRECTORY_SEPARATOR);
    crm_install1_add_diagnostic(
        $diagnostics,
        'Comprobar HOME fuera de DocumentRoot',
        $homePathValid && !$isPublicHome,
        $isPublicHome
            ? 'la ruta ingresada está dentro del área pública.'
            : (!$homePathValid
                ? 'no se pudo validar porque la ruta ingresada no es válida.'
                : 'la ruta ingresada queda fuera del área pública.')
    );
    if ($isPublicHome) {
        $result['error'] = 'La ruta debe existir como directorio físico y quedar fuera del DocumentRoot.';
        return $result;
    }

    $result['valid'] = true;
    return $result;
}

function crm_install1_php_requirements(): array
{
    return [
        'PHP 8.0 o superior' => version_compare(PHP_VERSION, '8.0.0', '>='),
        'Extensión ZipArchive' => class_exists(ZipArchive::class),
        'Transporte HTTP (cURL o allow_url_fopen)' => function_exists('curl_init')
            || filter_var((string) ini_get('allow_url_fopen'), FILTER_VALIDATE_BOOLEAN),
        'Sesiones PHP' => function_exists('session_start'),
        'random_bytes()' => function_exists('random_bytes'),
        'Funciones JSON' => function_exists('json_encode') && function_exists('json_decode'),
        'Funciones Base64' => function_exists('base64_encode') && function_exists('base64_decode'),
        'OpenSSL' => extension_loaded('openssl'),
        'AES-256-GCM' => function_exists('openssl_get_cipher_methods')
            && in_array('aes-256-gcm', array_map('strtolower', openssl_get_cipher_methods()), true),
        'hash_equals()' => function_exists('hash_equals'),
        'HTTPS efectivo' => crm_install1_https(),
    ];
}

function crm_install1_status_directory(string $path, bool $mustBeWritable = true): string
{
    if ($path === '' || is_link($path) || !is_dir($path)) {
        return 'FALTA';
    }
    if ($mustBeWritable && !is_writable($path)) {
        return 'FALTA';
    }
    return 'OK';
}

function crm_install1_status_checks(?string $home): array
{
    $checks = [];
    foreach (crm_install1_php_requirements() as $label => $passed) {
        $checks[$label] = $passed ? 'OK' : 'FALTA';
    }

    $configDirectory = __DIR__ . DIRECTORY_SEPARATOR . '.config';
    $checks['Directorio __DIR__/.config/ (instalador): ' . $configDirectory]
        = crm_install1_status_directory($configDirectory);

    if (is_string($home) && $home !== '') {
        $crmHome = rtrim($home, DIRECTORY_SEPARATOR);
        $homeStatus = is_dir($crmHome) && !is_link($crmHome) && is_writable($crmHome) ? 'OK' : 'FALTA';
        $checks['Directorio HOME privado del CRM (manual): ' . $crmHome] = $homeStatus;
        $checks['Directorio HOME/.config (instalador): ' . $crmHome . DIRECTORY_SEPARATOR . '.config']
            = crm_install1_status_directory($crmHome . DIRECTORY_SEPARATOR . '.config');
        $checks['Directorio HOME/.config/install (instalador): '
            . $crmHome . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . 'install']
            = crm_install1_status_directory($crmHome . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . 'install');
    } else {
        $checks['Directorio HOME privado del CRM (manual): <HOME ingresado>'] = 'PENDIENTE';
        $checks['Directorio HOME/.config (instalador): <HOME ingresado>/.config'] = 'PENDIENTE';
        $checks['Directorio HOME/.config/install (instalador): <HOME ingresado>/.config/install'] = 'PENDIENTE';
    }

    if (is_string($home) && $home !== '') {
        $downloadsBase = rtrim($home, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'descargas';
        $downloadsOk = !is_link($downloadsBase) && is_dir($downloadsBase) && is_writable($downloadsBase);
        $checks['Directorio de descargas por ejecución: ' . $downloadsBase] = $downloadsOk ? 'OK' : 'FALTA';
    } else {
        $checks['Directorio de descargas por ejecución: <HOME>/descargas/'] = 'PENDIENTE';
    }
    $homeFile = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    $homeFileOk = is_file($homeFile) && !is_link($homeFile) && is_readable($homeFile)
        && crm_install1_read_home_file($configDirectory) !== null;
    $checks['Archivo __DIR__/.config/home_dir.php: ' . $homeFile] = $homeFileOk ? 'OK' : 'FALTA';
    if (is_string($home) && $home !== '') {
        $crmHome = rtrim($home, DIRECTORY_SEPARATOR);
        $checks['Archivo .env: ' . $crmHome . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . '.env']
            = crm_install1_env_status($crmHome);
        $checks['Archivo .crypto: ' . crm_install1_crypto_target_path($crmHome)]
            = crm_install1_crypto_status($crmHome);
    } else {
        $checks['Archivo .env: <HOME>/.config/.env'] = 'PENDIENTE';
        $checks['Archivo .crypto: <HOME>/.config/.crypto'] = 'PENDIENTE';
    }

    return $checks;
}

function crm_install1_save_home_file(string $configDirectory, string $home, array $routes, array &$diagnostics): bool
{
    $mapRoutes = [
        'document_root' => $routes['document_root'] ?? null,
        'public_root' => $routes['public_root'] ?? null,
        'public_url_path' => $routes['public_url_path'] ?? null,
        'installer_directory' => $routes['installer_directory'] ?? null,
    ];
    foreach ($mapRoutes as $field => $value) {
        if (!is_string($value) || $value === '' || $value[0] !== '/') {
            crm_install1_add_diagnostic(
                $diagnostics,
                'Validar campo routes.' . $field,
                false,
                'la ruta de instalación no se pudo resolver; no se escribió home_dir.php.'
            );
            return false;
        }
    }

    if (!crm_install1_prepare_install_directory($configDirectory, $diagnostics)) {
        return false;
    }

    $remoteAddress = $_SERVER['REMOTE_ADDR'] ?? null;
    $remoteIp = is_string($remoteAddress) && filter_var($remoteAddress, FILTER_VALIDATE_IP) !== false
        ? $remoteAddress
        : null;
    // Instalador1 writes only the base fields of CRM_INSTALL_HOME_V2.
    // Instalador2 completes storage_dir, releases and active_release later
    // with an atomic update, preserving these fields.
    $settings = [
        'format' => 'CRM_INSTALL_HOME_V2',
        'home' => $home,
        'config_dir' => rtrim($home, '/') . '/.config',
        'routes' => $mapRoutes,
        'remote_ip' => $remoteIp,
        'created_at' => gmdate('Y-m-d\TH:i:s\Z'),
    ];
    // The map is a PHP file that returns the array, guarded by a constant
    // defined by the loader: a direct HTTP request gets 404 and never sees
    // the routes. No Base64 and no comment parsing on read.
    $exported = var_export($settings, true);
    if (!is_string($exported) || $exported === '') {
        crm_install1_add_diagnostic($diagnostics, 'Generar registro de rutas', false, 'no se pudo generar el contenido del mapa.');
        return false;
    }
    crm_install1_add_diagnostic($diagnostics, 'Generar registro de rutas', true, 'contenido generado.');
    $path = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    $contents = "<?php\n"
        . "// Mapa de instalación CRM_INSTALL_HOME_V2. NO MODIFICAR ESTE ARCHIVO.\n"
        . "// Solo entrega el mapa a quien lo carga definiendo CRM_INSTALL_MAP;\n"
        . "// un acceso HTTP directo responde 404 y no expone las rutas.\n"
        . "if (!defined('CRM_INSTALL_MAP')) {\n"
        . "    http_response_code(404);\n"
        . "    exit;\n"
        . "}\n\n"
        . "return " . $exported . ";\n";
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

function crm_install1_env_target_path(string $home): string
{
    return rtrim($home, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . '.env';
}

function crm_install1_env_defaults(): array
{
    return [
        'APP_NAME' => 'CRM',
        'APP_ENV' => 'production',
        'APP_KEY' => '',
        'APP_DEBUG' => 'false',
        'APP_URL' => '',
        'DB_CONNECTION' => 'mysql',
        'DB_HOST' => '127.0.0.1',
        'DB_PORT' => '3306',
        'DB_DATABASE' => '',
        'DB_USERNAME' => '',
        'DB_PASSWORD' => '',
        'SESSION_DRIVER' => 'database',
        'SESSION_TABLE' => 'SYS_SESSIONS',
        'SESSION_LIFETIME' => '60',
        'SESSION_COOKIE' => '__Host-SessionID',
        'CACHE_STORE' => 'file',
        'QUEUE_CONNECTION' => 'sync',
        'MAIL_MAILER' => 'log',
        'LOG_CHANNEL' => 'stack',
        'LOG_STACK' => 'single',
        'LOG_LEVEL' => 'warning',
    ];
}

function crm_install1_public_url_path(): ?string
{
    $map = crm_install1_read_home_map(__DIR__ . DIRECTORY_SEPARATOR . '.config');
    if ($map !== null) {
        return (string) $map['routes']['public_url_path'];
    }
    $routes = crm_install1_detect_routes();
    return $routes['ok'] ? $routes['public_url_path'] : null;
}

function crm_install1_app_url(): string
{
    $host = $_SERVER['HTTP_HOST'] ?? '';
    if (!is_string($host) || $host === '' || preg_match('/^[A-Za-z0-9.\-:\[\]]+$/', $host) !== 1) {
        return '';
    }
    $publicUrlPath = crm_install1_public_url_path();
    if (!is_string($publicUrlPath) || $publicUrlPath === '' || $publicUrlPath[0] !== '/'
        || substr($publicUrlPath, -1) !== '/') {
        return '';
    }
    return 'https://' . $host . $publicUrlPath . 'index.php';
}

function crm_install1_env_select_options(): array
{
    return [
        'APP_ENV' => [
            'production' => 'production — producción (errores ocultos, configuración optimizada)',
            'local' => 'local — desarrollo local',
            'staging' => 'staging — preproducción / pruebas',
            'testing' => 'testing — pruebas automatizadas',
        ],
        'APP_DEBUG' => [
            'false' => 'Desactivado',
            'true' => 'Activo',
        ],
        'DB_CONNECTION' => [
            'mysql' => 'mysql',
            'mariadb' => 'mariadb',
        ],
        'SESSION_DRIVER' => [
            'database' => 'database — tabla SYS_SESSIONS',
            'file' => 'file — archivos',
        ],
    ];
}

function crm_install1_env_groups(): array
{
    return [
        'Aplicación' => ['APP_NAME', 'APP_ENV', 'APP_KEY', 'APP_DEBUG', 'APP_URL'],
        'MariaDB' => ['DB_CONNECTION', 'DB_HOST', 'DB_PORT', 'DB_DATABASE', 'DB_USERNAME', 'DB_PASSWORD'],
        'Sesión CRM' => ['SESSION_DRIVER', 'SESSION_TABLE', 'SESSION_LIFETIME', 'SESSION_COOKIE'],
        'Framework' => ['CACHE_STORE', 'QUEUE_CONNECTION', 'MAIL_MAILER'],
        'Logs' => ['LOG_CHANNEL', 'LOG_STACK', 'LOG_LEVEL'],
    ];
}

function crm_install1_env_parse(string $contents): array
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
        if (preg_match('/^[A-Z][A-Z0-9_]*$/', $key) !== 1) {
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

function crm_install1_env_app_key_valid(string $key): bool
{
    if (str_starts_with($key, 'base64:')) {
        $decoded = base64_decode(substr($key, 7), true);
        return is_string($decoded) && strlen($decoded) === 32;
    }
    return strlen($key) === 32 && preg_match('/^[A-Za-z0-9+\/=]+$/', $key) === 1;
}

function crm_install1_env_inspect(string $home): array
{
    $path = crm_install1_env_target_path($home);
    $result = [
        'path' => $path,
        'exists' => false,
        'values' => [],
        'occurrences' => [],
        'key_state' => 'none',
        'key' => null,
        'error' => null,
    ];
    if (is_link($path)) {
        $result['key_state'] = 'unreadable';
        $result['error'] = 'El archivo .env es un enlace simbólico; no se modificó.';
        return $result;
    }
    if (file_exists($path)) {
        if (!is_file($path) || !is_readable($path)) {
            $result['key_state'] = 'unreadable';
            $result['error'] = 'No se pudo leer el archivo .env existente; no se modificó.';
            return $result;
        }
        $contents = @file_get_contents($path);
        if (!is_string($contents)) {
            $result['key_state'] = 'unreadable';
            $result['error'] = 'No se pudo leer el archivo .env existente; no se modificó.';
            return $result;
        }
        $parsed = crm_install1_env_parse($contents);
        $result['exists'] = true;
        $result['values'] = $parsed['values'];
        $result['occurrences'] = $parsed['occurrences'];
        $keys = array_values(array_unique(array_filter(
            $parsed['occurrences']['APP_KEY'] ?? [],
            static fn ($value): bool => trim((string) $value) !== ''
        )));
        if (count($keys) > 1) {
            $result['key_state'] = 'conflict';
            $result['error'] = 'Hay varias APP_KEY distintas en .env; corregí el archivo manualmente antes de continuar.';
            return $result;
        }
        if (count($keys) === 1) {
            $candidate = trim((string) $keys[0]);
            if (crm_install1_env_app_key_valid($candidate)) {
                $result['key_state'] = 'valid';
                $result['key'] = $candidate;
            } else {
                $result['key_state'] = 'invalid';
                $result['error'] = 'La APP_KEY existente no es válida; no se reemplazó.';
            }
            return $result;
        }
    }

    // Preserve a valid key from a previous location without moving or
    // overwriting that file. Only the key is reused when the target is new.
    $candidates = [
        rtrim($home, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'shared' . DIRECTORY_SEPARATOR . '.env',
        rtrim($home, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'crm' . DIRECTORY_SEPARATOR . 'shared' . DIRECTORY_SEPARATOR . '.env',
    ];
    foreach ($candidates as $candidatePath) {
        if (is_link($candidatePath) || !is_file($candidatePath) || !is_readable($candidatePath)) {
            continue;
        }
        $candidateContents = @file_get_contents($candidatePath);
        if (!is_string($candidateContents)) {
            continue;
        }
        $candidateParsed = crm_install1_env_parse($candidateContents);
        $candidateKeys = array_values(array_unique(array_filter(
            $candidateParsed['occurrences']['APP_KEY'] ?? [],
            static fn ($value): bool => trim((string) $value) !== ''
        )));
        if (count($candidateKeys) > 1) {
            $result['key_state'] = 'conflict';
            $result['error'] = 'Hay varias APP_KEY distintas en una ubicación anterior; no se reemplazó ninguna.';
            return $result;
        }
        if (count($candidateKeys) === 1) {
            $candidate = trim((string) $candidateKeys[0]);
            if (!crm_install1_env_app_key_valid($candidate)) {
                $result['key_state'] = 'invalid';
                $result['error'] = 'La APP_KEY de una ubicación anterior no es válida; no se reemplazó.';
                return $result;
            }
            $result['key_state'] = 'previous';
            $result['key'] = $candidate;
            return $result;
        }
    }
    return $result;
}

function crm_install1_env_status(string $home): string
{
    $inspect = crm_install1_env_inspect($home);
    if (!$inspect['exists'] || $inspect['error'] !== null) {
        return 'FALTA';
    }
    return $inspect['key_state'] === 'valid' ? 'OK' : 'FALTA';
}

function crm_install1_env_format_value(string $value): string
{
    if ($value === '') {
        return '';
    }
    if (preg_match('/^[A-Za-z0-9_.:\/@+\-=]+$/', $value) === 1) {
        return $value;
    }
    return '"' . str_replace(['\\', '"'], ['\\\\', '\\"'], $value) . '"';
}

function crm_install1_env_build_content(array $fields, array $existingValues): string
{
    $lines = ['# CRM .env · generado por instalador1', ''];
    $known = [];
    foreach (crm_install1_env_groups() as $group => $keys) {
        $lines[] = '# ==== ' . $group . ' ====';
        foreach ($keys as $key) {
            $known[] = $key;
            $value = isset($fields[$key]) && is_string($fields[$key]) ? $fields[$key] : '';
            $lines[] = $key . '=' . crm_install1_env_format_value($value);
        }
        $lines[] = '';
    }
    $extra = [];
    foreach ($existingValues as $key => $value) {
        if (in_array($key, $known, true) || !is_string($value)) {
            continue;
        }
        $extra[] = $key . '=' . crm_install1_env_format_value($value);
    }
    if ($extra !== []) {
        $lines[] = '# ==== Ajustes existentes ====';
        foreach ($extra as $line) {
            $lines[] = $line;
        }
        $lines[] = '';
    }
    return implode("\n", $lines);
}

function crm_install1_env_validate(array $values): ?string
{
    foreach ($values as $key => $value) {
        if (!is_string($value) || preg_match('/[\r\n\0]/', $value) === 1) {
            return 'Valor inválido para ' . $key . '.';
        }
    }
    if (trim($values['APP_NAME'] ?? '') === '') {
        return 'Ingresá APP_NAME.';
    }
    $options = crm_install1_env_select_options();
    $appEnv = (string) ($values['APP_ENV'] ?? '');
    if ($appEnv === '' || !array_key_exists($appEnv, $options['APP_ENV'])) {
        return 'APP_ENV debe ser una opción válida.';
    }
    if (!in_array($values['APP_DEBUG'] ?? '', ['true', 'false', '1', '0'], true)) {
        return 'APP_DEBUG debe ser Activo o Desactivado.';
    }
    $dbConnection = (string) ($values['DB_CONNECTION'] ?? '');
    if (!array_key_exists($dbConnection, $options['DB_CONNECTION'])) {
        return 'DB_CONNECTION debe ser mysql o mariadb.';
    }
    $port = (string) ($values['DB_PORT'] ?? '');
    if ($port !== '' && (!ctype_digit($port) || (int) $port < 1 || (int) $port > 65535)) {
        return 'DB_PORT debe ser numérico entre 1 y 65535.';
    }
    $sessionDriver = (string) ($values['SESSION_DRIVER'] ?? '');
    if (!array_key_exists($sessionDriver, $options['SESSION_DRIVER'])) {
        return 'SESSION_DRIVER debe ser database o file.';
    }
    if (($values['SESSION_TABLE'] ?? '') !== 'SYS_SESSIONS') {
        return 'SESSION_TABLE debe ser SYS_SESSIONS.';
    }
    $lifetime = (string) ($values['SESSION_LIFETIME'] ?? '');
    if ($lifetime !== '' && (!ctype_digit($lifetime) || (int) $lifetime < 1)) {
        return 'SESSION_LIFETIME debe ser un número entero positivo.';
    }
    $url = (string) ($values['APP_URL'] ?? '');
    if ($url !== '' && filter_var($url, FILTER_VALIDATE_URL) === false) {
        return 'APP_URL no es una URL válida.';
    }
    if (!crm_install1_env_app_key_valid((string) ($values['APP_KEY'] ?? ''))) {
        return 'APP_KEY no tiene un formato válido.';
    }
    return null;
}

function crm_install1_env_write(string $path, string $contents): ?string
{
    $directory = dirname($path);
    if (is_link($directory) || is_link($path)) {
        return 'La ruta de configuración es un enlace simbólico; no se escribió.';
    }
    if (!is_dir($directory) || !is_writable($directory)) {
        return 'El directorio de configuración no existe o no es escribible.';
    }
    if (file_exists($path) && !is_file($path)) {
        return 'La ruta de .env no es un archivo regular.';
    }
    if (file_exists($path) && !is_writable($path)) {
        return 'El archivo .env existente no es escribible.';
    }
    $temp = $path . '.tmp.' . bin2hex(random_bytes(4));
    $handle = @fopen($temp, 'x+b');
    if ($handle === false) {
        return 'No se pudo crear un archivo temporal en el directorio de configuración.';
    }
    $chmodOk = @chmod($temp, 0600);
    $written = fwrite($handle, $contents);
    fflush($handle);
    fclose($handle);
    if (!$chmodOk || $written !== strlen($contents)) {
        @unlink($temp);
        return 'No se pudo escribir el archivo temporal de configuración.';
    }
    if (!@rename($temp, $path)) {
        @unlink($temp);
        return 'No se pudo reemplazar el archivo .env.';
    }
    @chmod($path, 0600);
    return null;
}

function crm_install1_render_css(): string
{
    return ':root{color-scheme:dark}'
        . '*{box-sizing:border-box}'
        . 'body{font:16px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif;max-width:76rem;margin:2rem auto;padding:0 1rem;color:#f5f5f5;background:#000}'
        . 'main{border:0;border-radius:0;padding:1rem 0;background:transparent;box-shadow:none}'
        . 'h1{font-size:1.75rem;letter-spacing:-.02em;margin:0 0 1rem;color:#fff}'
        . 'h2{font-size:1.15rem;margin:1.5rem 0 .75rem;color:#fff}'
        . 'p{color:#cfcfcf}'
        . 'label{display:block;margin:.75rem 0 .25rem;color:#e5e5e5;font-size:.88rem;font-weight:600}'
        . 'input,select,button{display:block;font:inherit}'
        . 'input,select{width:100%;margin:.25rem 0 .75rem;padding:.7rem .8rem;color:#fff;background:#171717;border:1px solid #333;border-radius:4px;outline:none}'
        . 'input[type=checkbox]{width:auto;display:inline-block;margin:0 .45rem 0 0;padding:0;accent-color:#fff}'
        . 'input[readonly],select:disabled{color:#cfcfcf;background:#111;border-color:#2a2a2a}'
        . 'input::placeholder{color:#8a8a8a}'
        . 'input:focus,select:focus{border-color:#fff;background:#1f1f1f}'
        . 'input[readonly]:focus{border-color:#333;background:#111}'
        . 'button{margin:1rem 0 0;padding:.75rem 1.2rem;color:#000;background:#fff;border:1px solid #fff;border-radius:4px;font-weight:700;cursor:pointer}'
        . 'button:hover{background:#d4d4d4}'
        . 'button[disabled]{opacity:.45;cursor:not-allowed}'
        . 'fieldset{border:0;border-top:1px solid #333;border-radius:0;margin:1rem 0;padding:1rem 0;background:transparent}'
        . 'legend{padding:0;color:#fff;font-weight:700}'
        . 'table{width:100%;border-collapse:collapse;margin:1rem 0;background:transparent}'
        . 'th,td{padding:.55rem .3rem;text-align:left;border:0;border-bottom:1px solid #333;overflow-wrap:anywhere;font-size:.9rem}'
        . 'th{background:transparent;color:#fff;font-weight:700;border-bottom-color:#555;white-space:nowrap}'
        . 'th:last-child,td:last-child{min-width:9rem;white-space:nowrap}'
        . 'td{color:#d4d4d4}'
        . '.error{color:#f87171;background:transparent;border:0;border-left:2px solid #f87171;padding:.35rem .75rem;font-weight:700}'
        . '.result-error{color:#f87171;font-weight:700}'
        . '.result-ok{color:#4ade80;font-weight:700}'
        . '.result-pending{color:#fbbf24;font-weight:700}'
        . 'pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#111;border:1px solid #2a2a2a;border-radius:4px;padding:.75rem;color:#e5e5e5}'
        . 'code{overflow-wrap:anywhere;background:#1a1a1a;padding:.1rem .3rem;border-radius:3px;color:#fff}'
        . 'details{margin:1rem 0;border:0;border-top:1px solid #333;border-radius:0;padding:.75rem 0;background:transparent}'
        . 'summary{cursor:pointer;color:#fff;text-decoration:underline}'
        . 'a{color:#fff}'
        . '.layout{display:grid;grid-template-columns:minmax(0,3fr) minmax(0,2fr);gap:2rem;align-items:start}'
        . '.hint{color:#8a8a8a;font-size:.78rem;margin:.15rem 0 .6rem}'
        . '.field-actions{display:flex;gap:.75rem;flex-wrap:wrap;align-items:center}'
        . '.field-actions button{margin-top:.25rem}'
        . '.button-link{display:inline-block;margin:1rem .75rem 0 0;padding:.7rem 1.1rem;border:1px solid #fff;border-radius:4px;color:#fff;text-decoration:none;font-weight:700}'
        . '.button-link:hover{background:#111}'
        . '.crypto-row{display:flex;justify-content:space-between;align-items:center;gap:1rem;padding:.65rem 0;border-bottom:1px solid #333}'
        . '.crypto-row span:first-child{color:#e5e5e5;font-weight:600}'
        . '.review-list{display:grid;gap:.75rem;margin:1rem 0}'
        . '.review-item{display:block;padding:.85rem 1rem;border:1px solid #333;border-radius:4px;color:#fff;text-decoration:none}'
        . '.review-item:hover{border-color:#fff;background:#111}'
        . '.review-item strong{display:block;margin-bottom:.2rem}.review-item span{color:#bdbdbd;font-size:.85rem}'
        . '.review-box{margin:0 0 1rem;padding:.85rem 1rem;border:1px solid #333;border-radius:4px;color:#fff}'
        . '.review-box strong{display:block;margin-bottom:.35rem}'
        . '.review-box p{margin:.35rem 0;color:#bdbdbd;font-size:.85rem}'
        . '.review-box ol{margin:.35rem 0 0 1.2rem;padding:0;color:#bdbdbd;font-size:.85rem}'
        . '.review-box li{margin:.35rem 0}'
        . '.review-box code{color:#fff}'
        . '@media(max-width:900px){.layout{grid-template-columns:1fr}}';
}

function crm_install1_crypto_target_path(string $home): string
{
    return rtrim($home, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . '.config' . DIRECTORY_SEPARATOR . '.crypto';
}

function crm_install1_crypto_key_valid(string $key): bool
{
    if (!str_starts_with($key, 'base64:')) {
        return false;
    }
    $decoded = base64_decode(substr($key, 7), true);
    return is_string($decoded) && strlen($decoded) === 32;
}

function crm_install1_crypto_validate_data(array $data): ?string
{
    if (($data['format'] ?? null) !== 'CRM_CRYPTO_V1') {
        return 'Formato de .crypto inválido; se esperaba CRM_CRYPTO_V1.';
    }
    if (($data['algorithm'] ?? null) !== 'AES-256-GCM') {
        return 'Algoritmo de .crypto inválido; se esperaba AES-256-GCM.';
    }
    $active = $data['active_key_id'] ?? null;
    if (!is_string($active) || preg_match('/^[A-Za-z0-9_-]{1,32}$/', $active) !== 1) {
        return 'active_key_id inválido en .crypto.';
    }
    $keys = $data['keys'] ?? null;
    if (!is_array($keys) || $keys === []) {
        return 'La colección keys de .crypto es inválida o no contiene la clave activa.';
    }
    $normalizedKeys = [];
    foreach ($keys as $id => $key) {
        // json_decode() converts numeric-looking object keys (for example the
        // generated id "36169095") to integer array keys. Normalize the id to
        // string before validating its format.
        $idString = (string) $id;
        if (preg_match('/^[A-Za-z0-9_-]{1,32}$/', $idString) !== 1
            || !is_string($key) || !crm_install1_crypto_key_valid($key)) {
            return 'Una clave de .crypto no tiene formato válido (base64 de 32 bytes).';
        }
        $normalizedKeys[$idString] = $key;
    }
    if (!array_key_exists($active, $normalizedKeys)) {
        return 'La colección keys de .crypto es inválida o no contiene la clave activa.';
    }
    return null;
}

function crm_install1_crypto_inspect(string $home): array
{
    $path = crm_install1_crypto_target_path($home);
    $result = ['path' => $path, 'exists' => false, 'valid' => false, 'error' => null];
    if (is_link($path)) {
        $result['error'] = 'El archivo .crypto es un enlace simbólico; no se modificó.';
        return $result;
    }
    if (!file_exists($path)) {
        return $result;
    }
    $result['exists'] = true;
    if (!is_file($path) || !is_readable($path)) {
        $result['error'] = 'No se pudo leer el archivo .crypto existente; no se modificó.';
        return $result;
    }
    $contents = @file_get_contents($path);
    if (!is_string($contents)) {
        $result['error'] = 'No se pudo leer el archivo .crypto existente; no se modificó.';
        return $result;
    }
    $data = json_decode($contents, true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($data)) {
        $result['error'] = 'El archivo .crypto existente no contiene JSON válido; no se reemplazó.';
        return $result;
    }
    $validation = crm_install1_crypto_validate_data($data);
    if ($validation !== null) {
        $result['error'] = $validation . ' No se reemplazó.';
        return $result;
    }
    $result['valid'] = true;
    return $result;
}

function crm_install1_crypto_status(string $home): string
{
    $inspect = crm_install1_crypto_inspect($home);
    if (!$inspect['exists']) {
        return 'FALTA';
    }
    return $inspect['valid'] && $inspect['error'] === null ? 'OK' : 'FALTA';
}

function crm_install1_crypto_write(string $path, string $contents): ?string
{
    $directory = dirname($path);
    if (is_link($directory) || is_link($path)) {
        return 'La ruta de cifrado es un enlace simbólico; no se escribió.';
    }
    if (!is_dir($directory) || !is_writable($directory)) {
        return 'El directorio de configuración no existe o no es escribible.';
    }
    if (file_exists($path)) {
        return 'Ya existe .crypto; se conserva sin sobrescribir.';
    }
    $handle = @fopen($path, 'x+b');
    if ($handle === false) {
        return 'No se pudo crear .crypto de forma exclusiva.';
    }
    $chmodOk = @chmod($path, 0600);
    $written = fwrite($handle, $contents);
    fflush($handle);
    fclose($handle);
    if (!$chmodOk || $written !== strlen($contents)) {
        @unlink($path);
        return 'No se pudo escribir .crypto correctamente.';
    }
    @chmod($path, 0600);
    return null;
}

function crm_install1_render_crypto(
    string $message,
    string $home,
    string $csrf,
    array $inspect,
    ?string $error,
    array $checks
): void
{
    http_response_code($error === null ? 200 : 403);
    $checkRows = '';
    foreach ($checks as $name => $result) {
        $resultValue = (string) $result;
        $resultClass = $resultValue === 'OK'
            ? 'result-ok'
            : ($resultValue === 'PENDIENTE' ? 'result-pending' : 'result-error');
        $checkRows .= '<tr><td>' . crm_install1_escape((string) $name) . '</td><td class="' . $resultClass . '">'
            . crm_install1_escape($resultValue) . '</td></tr>';
    }
    $labels = ['Formato', 'Algoritmo', 'ID de clave activo', 'Clave'];
    $rows = '';
    $existsValid = ($inspect['valid'] ?? false) === true && $error === null;
    $missing = !($inspect['exists'] ?? false) && $error === null;
    foreach ($labels as $label) {
        $valueHtml = $existsValid
            ? '<span class="result-ok">Ok</span>'
            : ($missing ? '<span class="result-pending">Sin datos</span>' : '<span class="result-error">No válido</span>');
        $rows .= '<div class="crypto-row"><span>' . crm_install1_escape($label) . '</span>' . $valueHtml . '</div>';
    }
    $createForm = '';
    if ($missing) {
        $createForm = '<form method="post" action="?step=crypto" autocomplete="off">'
            . '<input type="hidden" name="installer_step" value="crypto">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($csrf) . '">'
            . '<button type="submit">Crear Crypto y Guardar</button></form>';
    }
    $safeMessage = crm_install1_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install1_escape($error) . '</p>';
    $target = crm_install1_escape(crm_install1_crypto_target_path($home));
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM · .crypto</title><style>' . crm_install1_render_css() . '</style></head><body><main>'
        . '<h1>Instalador CRM · Paso .crypto</h1><p>' . $safeMessage . '</p>'
        . '<p>Archivo destino: <code>' . $target . '</code></p>' . $safeError
        . '<div class="layout"><section><h2>Datos de .crypto</h2>' . $rows . $createForm
        . '<a class="button-link" href="?step=env">Volver a .env</a>'
        . '<a class="button-link" href="?step=review">Revisar configuración</a></section>'
        . '<aside><h2>Estado de la instalación</h2><table><thead><tr><th scope="col">Requisitos</th>'
        . '<th scope="col">Resultado</th></tr></thead><tbody>' . $checkRows . '</tbody></table></aside></div>'
        . '</main></body></html>';
    exit;
}

function crm_install1_crypto_step(string $home, string $csrf): void
{
    $message = 'Paso .crypto: clave global AES-256-GCM del CRM.';
    $inspect = crm_install1_crypto_inspect($home);
    $error = $inspect['error'];
    $step = $_SERVER['REQUEST_METHOD'] === 'POST' ? ($_POST['installer_step'] ?? '') : '';
    if ($step === 'crypto') {
        $postedCsrf = $_POST['csrf'] ?? null;
        if (!is_string($postedCsrf) || !hash_equals($csrf, $postedCsrf)) {
            $error = 'La solicitud expiró. Volvé a cargar la página.';
        } elseif ($error === null) {
            if ($inspect['exists']) {
                $error = 'Ya existe .crypto; se conserva sin sobrescribir.';
            } else {
                $keyId = bin2hex(random_bytes(4));
                $key = 'base64:' . base64_encode(random_bytes(32));
                $data = [
                    'format' => 'CRM_CRYPTO_V1',
                    'algorithm' => 'AES-256-GCM',
                    'active_key_id' => $keyId,
                    'keys' => [$keyId => $key],
                ];
                $json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
                if (!is_string($json)) {
                    $error = 'No se pudo generar el contenido JSON de .crypto.';
                } else {
                    $writeError = crm_install1_crypto_write($inspect['path'], $json . "\n");
                    if ($writeError !== null) {
                        $error = $writeError;
                    } else {
                        crm_install1_redirect_step('review');
                    }
                }
            }
        }
    }
    crm_install1_render_crypto($message, $home, $csrf, $inspect, $error, crm_install1_status_checks($home));
}

function crm_install1_redirect_step(string $step): void
{
    header('Location: ?step=' . rawurlencode($step), true, 303);
    exit;
}

function crm_install1_phase2_url(): string
{
    $host = $_SERVER['HTTP_HOST'] ?? '';
    if (!is_string($host) || $host === '' || preg_match('/^[A-Za-z0-9.\-:\[\]]+$/', $host) !== 1) {
        return '';
    }
    // The phase 2 URL is built only from routes.public_url_path confirmed and
    // stored in the map plus the version compiled from version.json; SCRIPT_NAME
    // is not used to guess the base path.
    $publicUrlPath = crm_install1_public_url_path();
    if (!is_string($publicUrlPath) || $publicUrlPath === '' || $publicUrlPath[0] !== '/'
        || substr($publicUrlPath, -1) !== '/') {
        return '';
    }
    if (preg_match('/^(0|[1-9]\\d*)\\.(0|[1-9]\\d*)\\.(0|[1-9]\\d*)$/D', CRM_INSTALL1_VERSION) !== 1) {
        return '';
    }
    return 'https://' . $host . $publicUrlPath . 'releases/' . CRM_INSTALL1_VERSION . '/instalador2/installer.php';
}

function crm_install1_render_checks_rows(array $checks): string
{
    $rows = '';
    foreach ($checks as $name => $result) {
        $resultValue = (string) $result;
        $resultClass = $resultValue === 'OK'
            ? 'result-ok'
            : ($resultValue === 'PENDIENTE' ? 'result-pending' : 'result-error');
        $rows .= '<tr><td>' . crm_install1_escape((string) $name) . '</td><td class="' . $resultClass . '">'
            . crm_install1_escape($resultValue) . '</td></tr>';
    }
    return $rows;
}

function crm_install1_render_home_review(string $home, string $csrf, array $checks): void
{
    $checkRows = crm_install1_render_checks_rows($checks);
    $map = crm_install1_read_home_map(__DIR__ . DIRECTORY_SEPARATOR . '.config');
    $routes = $map !== null ? $map['routes'] : crm_install1_detect_routes();
    $documentRoot = is_string($routes['document_root'] ?? null) ? $routes['document_root'] : 'No resuelto';
    $publicRoot = is_string($routes['public_root'] ?? null) ? $routes['public_root'] : 'No resuelta';
    $publicUrlPath = is_string($routes['public_url_path'] ?? null) ? $routes['public_url_path'] : 'No resuelto';
    $installerDirectory = is_string($routes['installer_directory'] ?? null)
        ? $routes['installer_directory']
        : __DIR__;
    $publicUrl = is_string($routes['public_url'] ?? null) ? $routes['public_url'] : '';
    if ($publicUrl === '') {
        $host = $_SERVER['HTTP_HOST'] ?? '';
        if (is_string($host) && $host !== '' && preg_match('/^[A-Za-z0-9.\-:\[\]]+$/', $host) === 1
            && is_string($routes['public_url_path'] ?? null)) {
            $publicUrl = 'https://' . $host . $routes['public_url_path'];
        } else {
            $publicUrl = 'No resuelta';
        }
    }
    $downloads = rtrim($home, DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'descargas';
    $rows = [
        'HOME registrado' => $home,
        'Raíz pública física (routes.public_root)' => $publicRoot,
        'DocumentRoot (routes.document_root)' => $documentRoot,
        'Camino público (routes.public_url_path)' => $publicUrlPath,
        'URL pública del CRM' => $publicUrl,
        'Directorio físico del instalador (routes.installer_directory)' => $installerDirectory,
        'Directorio de descargas' => $downloads,
    ];
    $rowsHtml = '';
    foreach ($rows as $label => $value) {
        $rowsHtml .= '<div class="crypto-row"><span>' . crm_install1_escape($label) . '</span><code>'
            . crm_install1_escape($value) . '</code></div>';
    }
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM · Rutas y permisos</title><style>' . crm_install1_render_css() . '</style></head><body><main>'
        . '<h1>Instalador CRM · Revisión de rutas y permisos</h1>'
        . '<div class="layout"><section><h2>Rutas y permisos</h2>' . $rowsHtml
        . '<a class="button-link" href="?step=review">Volver al menú de revisión</a></section>'
        . '<aside><h2>Estado de la instalación</h2><table><thead><tr><th scope="col">Requisitos</th>'
        . '<th scope="col">Resultado</th></tr></thead><tbody>' . $checkRows . '</tbody></table></aside></div>'
        . '</main></body></html>';
    exit;
}

function crm_install1_home_review(string $home, string $csrf): void
{
    crm_install1_render_home_review($home, $csrf, crm_install1_status_checks($home));
}

function crm_install1_render_routes_confirmation(string $home, string $csrf, array $routes, array $checks): void
{
    $checkRows = crm_install1_render_checks_rows($checks);
    $rows = [
        'HOME privado del CRM' => $home,
        'Raíz pública física (routes.public_root)' => (string) $routes['public_root'],
        'DocumentRoot (routes.document_root)' => (string) $routes['document_root'],
        'Camino público (routes.public_url_path)' => (string) $routes['public_url_path'],
        'URL pública del CRM' => (string) $routes['public_url'],
        'Directorio físico del instalador (routes.installer_directory)' => (string) $routes['installer_directory'],
    ];
    $rowsHtml = '';
    foreach ($rows as $label => $value) {
        $rowsHtml .= '<div class="crypto-row"><span>' . crm_install1_escape($label) . '</span><code>'
            . crm_install1_escape($value) . '</code></div>';
    }
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM · Confirmar rutas</title><style>' . crm_install1_render_css() . '</style></head><body><main>'
        . '<h1>Instalador CRM · Confirmar rutas</h1>'
        . '<p>Revisá que la raíz pública y la URL pública del CRM coincidan con el acceso real al sitio. '
        . 'Si no coinciden, detenete y corregí la configuración del servidor antes de continuar.</p>'
        . '<div class="layout"><section><h2>Rutas y permisos</h2>' . $rowsHtml
        . '<p>Todavía no se creó <code>.config/home_dir.php</code>. La confirmación explícita registra el mapa '
        . '<code>CRM_INSTALL_HOME_V2</code>.</p>'
        . '<form method="post" autocomplete="off">'
        . '<input type="hidden" name="installer_step" value="verify_home">'
        . '<input type="hidden" name="csrf" value="' . crm_install1_escape($csrf) . '">'
        . '<input type="hidden" name="home_path" value="' . crm_install1_escape($home) . '">'
        . '<input type="hidden" name="confirm_routes" value="1">'
        . '<button type="submit">Confirmar rutas y crear home_dir.php</button></form>'
        . '<a class="button-link" href="?">Cancelar</a></section>'
        . '<aside><h2>Estado de la instalación</h2><table><thead><tr><th scope="col">Requisitos</th>'
        . '<th scope="col">Resultado</th></tr></thead><tbody>' . $checkRows . '</tbody></table></aside></div>'
        . '</main></body></html>';
    exit;
}

function crm_install1_render_review(
    string $message,
    string $home,
    string $csrf,
    ?string $error,
    array $checks
): void {
    http_response_code($error === null ? 200 : 403);
    $checkRows = crm_install1_render_checks_rows($checks);
    $envOk = crm_install1_env_status($home) === 'OK';
    $cryptoOk = crm_install1_crypto_status($home) === 'OK';
    $homeOk = crm_install1_read_home_file(__DIR__ . DIRECTORY_SEPARATOR . '.config') !== null;
    $canClose = $envOk && $cryptoOk && $homeOk;
    $items = [
        '?step=home_review' => ['Rutas, HOME y descargas', 'Revisar rutas físicas, DocumentRoot, permisos y directorio de descargas.'],
        '?step=env' => ['Archivo .env', 'Revisar o editar la configuración del entorno y la APP_KEY.'],
        '?step=crypto' => ['Archivo .crypto', 'Revisar la configuración de la clave global AES-256-GCM.'],
    ];
    $itemsHtml = '';
    foreach ($items as $href => [$title, $description]) {
        $itemsHtml .= '<a class="review-item" href="' . crm_install1_escape($href) . '"><strong>'
            . crm_install1_escape($title) . '</strong><span>' . crm_install1_escape($description) . '</span></a>';
    }
    // Destination for instalador2 is derived from the confirmed installation
    // data (DocumentRoot + public_url_path + compiled version), never hardcoded.
    $reviewMap = crm_install1_read_home_map(__DIR__ . DIRECTORY_SEPARATOR . '.config');
    $reviewRoutes = is_array($reviewMap) && is_array($reviewMap['routes'] ?? null)
        ? $reviewMap['routes']
        : crm_install1_detect_routes();
    $reviewPublicRoot = is_string($reviewRoutes['public_root'] ?? null)
        ? $reviewRoutes['public_root']
        : __DIR__;
    $reviewDocumentRoot = is_string($reviewRoutes['document_root'] ?? null)
        ? $reviewRoutes['document_root']
        : 'No resuelto';
    $reviewPublicUrlPath = is_string($reviewRoutes['public_url_path'] ?? null)
        ? $reviewRoutes['public_url_path']
        : 'No resuelto';
    $reviewVersion = preg_match('/^(0|[1-9]\\d*)\\.(0|[1-9]\\d*)\\.(0|[1-9]\\d*)$/D', CRM_INSTALL1_VERSION) === 1
        ? CRM_INSTALL1_VERSION
        : '0.0.0';
    $installer2Directory = rtrim($reviewPublicRoot, '/') . '/releases/' . $reviewVersion . '/instalador2/';
    $installer2Instructions = '<div class="review-box"><strong>Instrucciones para instalador2</strong>'
        . '<p>Destino calculado desde los datos de instalación: DocumentRoot <code>'
        . crm_install1_escape($reviewDocumentRoot) . '</code> + camino público <code>'
        . crm_install1_escape($reviewPublicUrlPath) . '</code>.</p>'
        . '<ol>'
        . '<li>Copiá el contenido de <code>instalador2*.zip</code> a <code>'
        . crm_install1_escape($installer2Directory) . '</code>.</li>'
        . '<li>En esa carpeta debe estar un archivo similar, con otra fecha, a '
        . '<code>blank_data_export_20261229_172838.zip</code> '
        . '(por ejemplo <code>blank_data_export_YYYYMMDD_HHMMSS.zip</code>).</li>'
        . '</ol></div>';
    $closeHtml = '';
    if ($canClose) {
        $closeHtml = '<form method="post" action="?step=review" autocomplete="off">'
            . '<input type="hidden" name="installer_step" value="close_phase1">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($csrf) . '">'
            . '<button type="submit">Cerrar fase 1 y pasar a fase 2</button></form>';
    } else {
        $missing = [];
        if (!$homeOk) {
            $missing[] = 'home_dir.php';
        }
        if (!$envOk) {
            $missing[] = '.env';
        }
        if (!$cryptoOk) {
            $missing[] = '.crypto';
        }
        $closeHtml = '<p class="result-pending">Completá ' . crm_install1_escape(implode(', ', $missing))
            . ' para cerrar la fase 1.</p>';
    }
    $safeMessage = crm_install1_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install1_escape($error) . '</p>';
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM · Revisión de configuración</title><style>' . crm_install1_render_css() . '</style></head><body><main>'
        . '<h1>Instalador CRM · Revisión de configuración</h1><p>' . $safeMessage . '</p>' . $safeError
        . '<div class="layout"><section><h2>Configuración pantalla por pantalla</h2><div class="review-list">'
        . $itemsHtml . '</div>' . $installer2Instructions . $closeHtml . '</section>'
        . '<aside><h2>Estado de la instalación</h2><table><thead><tr><th scope="col">Requisitos</th>'
        . '<th scope="col">Resultado</th></tr></thead><tbody>' . $checkRows . '</tbody></table></aside></div>'
        . '</main></body></html>';
    exit;
}

function crm_install1_review_step(string $home, string $csrf): void
{
    $message = 'Revisión de la configuración del CRM.';
    $error = null;
    $step = $_SERVER['REQUEST_METHOD'] === 'POST' ? ($_POST['installer_step'] ?? '') : '';
    if ($step === 'close_phase1') {
        $postedCsrf = $_POST['csrf'] ?? null;
        if (!is_string($postedCsrf) || !hash_equals($csrf, $postedCsrf)) {
            $error = 'La solicitud expiró. Volvé a cargar la página.';
        } else {
            $homeOk = crm_install1_read_home_file(__DIR__ . DIRECTORY_SEPARATOR . '.config') !== null;
            $envOk = crm_install1_env_status($home) === 'OK';
            $cryptoOk = crm_install1_crypto_status($home) === 'OK';
            $url = crm_install1_phase2_url();
            if (!$homeOk || !$envOk || !$cryptoOk) {
                $error = 'No se puede cerrar la fase 1: falta configuración válida (.env y .crypto).';
            } elseif ($url === '') {
                $error = 'No se pudo resolver la URL de instalador2.';
            } elseif (!@session_regenerate_id(true)) {
                $error = 'No se pudo renovar la sesión segura.';
            } else {
                // Fase 2 ya no recibe installer1_handoff: instalador2 emite y
                // valida su propia clave privada tras comprobar las condiciones.
                header('Location: ' . $url, true, 303);
                exit;
            }
        }
    }
    crm_install1_render_review($message, $home, $csrf, $error, crm_install1_status_checks($home));
}

function crm_install1_dispatch_step(string $home, string $csrf, ?string $preflightMessage = null): void
{
    $step = isset($_GET['step']) && is_string($_GET['step']) ? $_GET['step'] : '';
    if ($step === 'env') {
        crm_install1_env_step($home, $csrf, $preflightMessage);
    }
    if ($step === 'crypto') {
        crm_install1_crypto_step($home, $csrf);
    }
    if ($step === 'review') {
        crm_install1_review_step($home, $csrf);
    }
    if ($step === 'home_review') {
        crm_install1_home_review($home, $csrf);
    }
    if (crm_install1_env_status($home) !== 'OK') {
        crm_install1_env_step($home, $csrf, $preflightMessage);
    }
    if (crm_install1_crypto_status($home) !== 'OK') {
        crm_install1_crypto_step($home, $csrf);
    }
    crm_install1_review_step($home, $csrf);
}

function crm_install1_render_env(
    string $message,
    string $home,
    string $csrf,
    array $values,
    string $appKeyState,
    bool $appKeyDefined,
    bool $dbPasswordStored,
    ?string $error,
    array $checks,
    bool $saved = false
): void
{
    http_response_code($error === null ? 200 : 403);
    $checkRows = '';
    foreach ($checks as $name => $result) {
        $resultValue = (string) $result;
        $resultClass = $resultValue === 'OK'
            ? 'result-ok'
            : ($resultValue === 'PENDIENTE' ? 'result-pending' : 'result-error');
        $checkRows .= '<tr><td>' . crm_install1_escape((string) $name) . '</td><td class="' . $resultClass . '">'
            . crm_install1_escape($resultValue) . '</td></tr>';
    }
    $selectOptions = crm_install1_env_select_options();
    $sessionDriver = isset($values['SESSION_DRIVER']) && is_string($values['SESSION_DRIVER'])
        ? $values['SESSION_DRIVER']
        : 'database';
    $fields = '';
    foreach (crm_install1_env_groups() as $group => $keys) {
        $groupHtml = '';
        foreach ($keys as $key) {
            $safeKey = crm_install1_escape($key);
            $id = 'env_' . $key;
            $value = isset($values[$key]) && is_string($values[$key]) ? $values[$key] : '';
            if ($key === 'APP_KEY') {
                $placeholder = $appKeyDefined
                    ? 'APP_KEY definida; se conserva y no es editable'
                    : 'Sin APP_KEY definida';
                $generateDisabled = $appKeyDefined ? ' disabled' : '';
                $groupHtml .= '<label for="' . $id . '">' . $safeKey . '</label>'
                    . '<input id="' . $id . '" name="env[' . $key . ']" type="text" value="'
                    . crm_install1_escape($value) . '" placeholder="' . crm_install1_escape($placeholder)
                    . '" readonly autocomplete="off">'
                    . '<div class="field-actions"><button type="submit" name="env_action" value="generate_key"'
                    . $generateDisabled . '>Generar</button></div>';
            } elseif ($key === 'DB_PASSWORD') {
                $placeholder = $dbPasswordStored
                    ? 'Se conserva la contraseña existente (dejar vacío)'
                    : 'Sin contraseña';
                $groupHtml .= '<label for="' . $id . '">' . $safeKey . '</label>'
                    . '<input id="' . $id . '" name="env[' . $key . ']" type="password" value="" placeholder="'
                    . crm_install1_escape($placeholder) . '" autocomplete="new-password">'
                    . '<label for="env_DB_PASSWORD_CONFIRM">Repetir DB_PASSWORD</label>'
                    . '<input id="env_DB_PASSWORD_CONFIRM" name="env[DB_PASSWORD_CONFIRM]" type="password" value=""'
                    . ' placeholder="Repetir contraseña" autocomplete="new-password">';
            } elseif (isset($selectOptions[$key]) && is_array($selectOptions[$key])) {
                if ($key === 'APP_DEBUG') {
                    if ($value === '1') {
                        $value = 'true';
                    } elseif ($value === '0') {
                        $value = 'false';
                    }
                }
                $optionsHtml = '';
                $known = false;
                foreach ($selectOptions[$key] as $optionValue => $optionLabel) {
                    $selected = $value === (string) $optionValue ? ' selected' : '';
                    if ($selected !== '') {
                        $known = true;
                    }
                    $optionsHtml .= '<option value="' . crm_install1_escape((string) $optionValue) . '"' . $selected . '>'
                        . crm_install1_escape((string) $optionLabel) . '</option>';
                }
                if (!$known && $value !== '') {
                    $optionsHtml .= '<option value="' . crm_install1_escape($value) . '" selected>'
                        . crm_install1_escape($value) . ' (valor actual)</option>';
                }
                $groupHtml .= '<label for="' . $id . '">' . $safeKey . '</label>'
                    . '<select id="' . $id . '" name="env[' . $key . ']">' . $optionsHtml . '</select>';
            } elseif ($key === 'SESSION_TABLE') {
                $display = $sessionDriver === 'database' ? '' : ' style="display:none"';
                $groupHtml .= '<div id="session_table_field"' . $display . '><label for="' . $id . '">' . $safeKey
                    . '</label><input id="' . $id . '" name="env[' . $key . ']" type="text" value="SYS_SESSIONS"'
                    . ' readonly autocomplete="off"></div>';
            } elseif ($key === 'APP_URL') {
                $groupHtml .= '<label for="' . $id . '">' . $safeKey . '</label>'
                    . '<input id="' . $id . '" name="env[' . $key . ']" type="text" value="'
                    . crm_install1_escape($value) . '" autocomplete="off">'
                    . '<p class="hint">Se calcula desde la URL efectiva del servidor; apunta a <code>.../index.php</code>.</p>';
            } else {
                $groupHtml .= '<label for="' . $id . '">' . $safeKey . '</label>'
                    . '<input id="' . $id . '" name="env[' . $key . ']" type="text" value="'
                    . crm_install1_escape($value) . '" autocomplete="off">';
            }
        }
        $fields .= '<fieldset><legend>' . crm_install1_escape($group) . '</legend>' . $groupHtml . '</fieldset>';
    }
    $safeMessage = crm_install1_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install1_escape($error) . '</p>';
    $target = crm_install1_escape(crm_install1_env_target_path($home));
    $script = '<script nonce="' . crm_install1_escape(CRM_INSTALL1_CSP_NONCE) . '">'
        . '(function(){var d=document.getElementById("env_SESSION_DRIVER");var w=document.getElementById("session_table_field");'
        . 'if(!d||!w){return;}function sync(){var db=d.value==="database";w.style.display=db?"":"none";'
        . 'var f=w.querySelector("input");if(f){f.disabled=!db;}}d.addEventListener("change",sync);sync();})();</script>';
    if ($saved) {
        // After a successful save only the next step remains visible so the
        // user is not confused by the save option and the continuation link.
        $sectionHtml = '<a class="button-link" href="?step=crypto">Continuar a .crypto</a>';
    } else {
        $sectionHtml = '<form method="post" autocomplete="off">'
            . '<input type="hidden" name="installer_step" value="env">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($csrf) . '">'
            . $fields
            . '<button type="submit" name="env_action" value="save">Guardar .env</button></form>'
            . '<a class="button-link" href="?step=crypto">Continuar a .crypto</a>'
            . '<a class="button-link" href="?step=review">Revisar configuración</a>'
            . $script;
    }
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM · .env</title><style>' . crm_install1_render_css() . '</style></head><body><main><h1>Instalador CRM · Paso .env</h1>'
        . '<p>' . $safeMessage . '</p><p>Archivo destino: <code>' . $target . '</code></p>' . $safeError
        . '<div class="layout"><section><h2>Datos de .env</h2>'
        . $sectionHtml . '</section>'
        . '<aside><h2>Estado de la instalación</h2><table><thead><tr><th scope="col">Requisitos</th>'
        . '<th scope="col">Resultado</th></tr></thead><tbody>' . $checkRows . '</tbody></table></aside></div>'
        . '</main></body></html>';
    exit;
}

function crm_install1_env_step(string $home, string $csrf, ?string $preflightMessage = null): void
{
    $message = $preflightMessage ?? 'Creá o editá el archivo .env privado del CRM.';
    $downloadDiagnostics = [];
    $downloadsDirectory = crm_install1_prepare_downloads_directory($home, $downloadDiagnostics);
    $inspect = crm_install1_env_inspect($home);
    $defaults = crm_install1_env_defaults();
    $existing = $inspect['values'];
    $computedUrl = crm_install1_app_url();
    $values = $defaults;
    if ($computedUrl !== '') {
        $values['APP_URL'] = $computedUrl;
    }
    foreach ($defaults as $key => $default) {
        if (in_array($key, ['APP_KEY', 'DB_PASSWORD'], true)) {
            continue;
        }
        if (array_key_exists($key, $existing) && is_string($existing[$key])) {
            $values[$key] = $existing[$key];
        }
    }
    if (($values['APP_URL'] ?? '') === '' && $computedUrl !== '') {
        $values['APP_URL'] = $computedUrl;
    }
    $values['SESSION_TABLE'] = 'SYS_SESSIONS';
    $existingKey = in_array($inspect['key_state'], ['valid', 'previous'], true) && is_string($inspect['key'])
        ? $inspect['key']
        : '';
    $values['APP_KEY'] = $existingKey;
    $error = $inspect['error'];
    $saved = false;
    $step = $_SERVER['REQUEST_METHOD'] === 'POST' ? ($_POST['installer_step'] ?? '') : '';
    if ($step === 'env') {
        $postedCsrf = $_POST['csrf'] ?? null;
        if (!is_string($postedCsrf) || !hash_equals($csrf, $postedCsrf)) {
            $error = 'La solicitud expiró. Volvé a cargar la página.';
        } elseif ($error === null) {
            $posted = $_POST['env'] ?? null;
            if (!is_array($posted)) {
                $posted = [];
            }
            foreach ($defaults as $key => $default) {
                if (in_array($key, ['APP_KEY', 'DB_PASSWORD'], true)) {
                    continue;
                }
                if ($key === 'SESSION_TABLE') {
                    continue;
                }
                if (array_key_exists($key, $posted) && is_string($posted[$key])) {
                    $values[$key] = $posted[$key];
                }
            }
            $values['SESSION_TABLE'] = 'SYS_SESSIONS';
            $action = isset($_POST['env_action']) && is_string($_POST['env_action']) ? $_POST['env_action'] : 'save';
            if ($action === 'generate_key') {
                if ($existingKey !== '') {
                    $error = 'Ya existe una APP_KEY definida; se conserva y no se regenera.';
                } else {
                    $values['APP_KEY'] = 'base64:' . base64_encode(random_bytes(32));
                    $message = 'APP_KEY generada. Revisá el resto de los campos y guardá el archivo.';
                }
            } else {
                $submittedKey = isset($posted['APP_KEY']) && is_string($posted['APP_KEY']) ? trim($posted['APP_KEY']) : '';
                $submittedPassword = isset($posted['DB_PASSWORD']) && is_string($posted['DB_PASSWORD'])
                    ? $posted['DB_PASSWORD']
                    : '';
                $confirmPassword = isset($posted['DB_PASSWORD_CONFIRM']) && is_string($posted['DB_PASSWORD_CONFIRM'])
                    ? $posted['DB_PASSWORD_CONFIRM']
                    : '';
                $appKey = '';
                if ($existingKey !== '') {
                    $appKey = $existingKey;
                    $values['APP_KEY'] = $existingKey;
                } elseif ($submittedKey !== '') {
                    if (!crm_install1_env_app_key_valid($submittedKey)) {
                        $error = 'APP_KEY no tiene un formato válido (base64 de 32 bytes).';
                    } else {
                        $appKey = $submittedKey;
                        $values['APP_KEY'] = $submittedKey;
                    }
                } else {
                    $appKey = 'base64:' . base64_encode(random_bytes(32));
                    $values['APP_KEY'] = $appKey;
                }
                if ($error === null && $submittedPassword !== $confirmPassword) {
                    $error = 'Las contraseñas no coinciden.';
                }
                if ($error === null) {
                    $password = $submittedPassword !== ''
                        ? $submittedPassword
                        : (array_key_exists('DB_PASSWORD', $existing) && is_string($existing['DB_PASSWORD'])
                            ? $existing['DB_PASSWORD']
                            : '');
                    $output = $values;
                    $output['APP_KEY'] = $appKey;
                    $output['DB_PASSWORD'] = $password;
                    $validation = crm_install1_env_validate($output);
                    if ($validation !== null) {
                        $error = $validation;
                    } else {
                        $contents = crm_install1_env_build_content($output, $existing);
                        $writeError = crm_install1_env_write($inspect['path'], $contents);
                        if ($writeError !== null) {
                            $error = $writeError;
                        } else {
                            $saved = true;
                            $message = 'Archivo .env guardado correctamente.';
                            $inspect = crm_install1_env_inspect($home);
                            $existing = $inspect['values'];
                            $values = $defaults;
                            if ($computedUrl !== '') {
                                $values['APP_URL'] = $computedUrl;
                            }
                            foreach ($defaults as $key => $default) {
                                if (in_array($key, ['APP_KEY', 'DB_PASSWORD'], true)) {
                                    continue;
                                }
                                if (array_key_exists($key, $existing) && is_string($existing[$key])) {
                                    $values[$key] = $existing[$key];
                                }
                            }
                            if (($values['APP_URL'] ?? '') === '' && $computedUrl !== '') {
                                $values['APP_URL'] = $computedUrl;
                            }
                            $values['SESSION_TABLE'] = 'SYS_SESSIONS';
                            $existingKey = $inspect['key_state'] === 'valid' && is_string($inspect['key'])
                                ? $inspect['key']
                                : '';
                            $values['APP_KEY'] = $existingKey;
                        }
                    }
                }
            }
        }
    }
    $appKeyDefined = is_string($values['APP_KEY'] ?? null) && $values['APP_KEY'] !== '';
    $dbPasswordStored = array_key_exists('DB_PASSWORD', $existing)
        && is_string($existing['DB_PASSWORD']) && $existing['DB_PASSWORD'] !== '';
    if ($downloadsDirectory === null && $error === null) {
        $error = 'No se pudo crear el directorio de descargas por ejecución en <HOME>/descargas/.';
    }
    crm_install1_render_env(
        $message,
        $home,
        $csrf,
        $values,
        (string) $inspect['key_state'],
        $appKeyDefined,
        $dbPasswordStored,
        $error,
        crm_install1_status_checks($home),
        $saved
    );
}

function crm_install1_render(
    string $message,
    ?string $keyName,
    string $csrf,
    ?string $error = null,
    array $checks = [],
    ?array $homeForm = null,
    array $diagnostics = [],
    ?array $homeInstructions = null,
    ?array $links = null
): void
{
    http_response_code($error === null ? 200 : 403);
    $safeMessage = crm_install1_escape($message);
    $safeError = $error === null ? '' : '<p class="error">' . crm_install1_escape($error) . '</p>';
    $checkTable = '';
    if ($checks !== []) {
        $checkRows = '';
        foreach ($checks as $name => $result) {
            $resultValue = (string) $result;
            $resultClass = $resultValue === 'OK'
                ? 'result-ok'
                : ($resultValue === 'PENDIENTE' ? 'result-pending' : 'result-error');
            $checkRows .= '<tr><td>' . crm_install1_escape((string) $name) . '</td><td class="' . $resultClass . '">'
                . crm_install1_escape($resultValue) . '</td></tr>';
        }
        $checkTable = '<table><thead><tr><th scope="col">Requisitos</th><th scope="col">Resultado</th></tr></thead><tbody>'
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
        $form = '<h2>Directorio HOME del CRM</h2><form method="post" autocomplete="off">'
            . '<input type="hidden" name="installer_step" value="home">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($homeForm['csrf']) . '">'
            . '<label for="home_path">Ingresá la ruta física absoluta del directorio HOME privado del CRM (no el home de tu usuario; debe quedar fuera de DocumentRoot)</label>'
            . '<input id="home_path" name="home_path" type="text" inputmode="text" value="'
            . crm_install1_escape($homeValue) . '" placeholder="/ruta/absoluta/del/crm_privado" required>'
            . '<button type="submit">Continuar</button></form>';
    }
    $instructions = '';
    if (is_array($homeInstructions) && is_string($homeInstructions['csrf'] ?? null)) {
        $instructionValue = is_string($homeInstructions['value'] ?? null) ? $homeInstructions['value'] : '';
        $displayPath = is_string($homeInstructions['path'] ?? null) && $homeInstructions['path'] !== ''
            ? $homeInstructions['path']
            : $instructionValue;
        $safePath = crm_install1_escape($displayPath);
        $shellPath = escapeshellarg($displayPath);
        $existsMessage = ($homeInstructions['exists'] ?? false) === true
            ? '<p>El directorio indicado ya existe. Si todavía no tiene los permisos temporales, aplicalos con una de las opciones siguientes y después pulsá el botón.</p>'
            : '<p>El directorio indicado todavía no existe. Crealo manualmente y asignale los permisos temporales con una de las dos opciones siguientes; después volvé a esta pantalla y pulsá el botón.</p>';
        $instructions = '<h2>Crear el directorio HOME del CRM</h2>'
            . '<p><strong>Ruta física del HOME del CRM:</strong> <code>' . $safePath . '</code></p>'
            . '<p>Importante: creá esta carpeta privada del CRM, no el home de tu usuario. Debe quedar fuera del área pública (DocumentRoot). El permiso 777 es temporal y se retirará al finalizar la instalación completa.</p>'
            . $existsMessage
            . '<details><summary>Ver comandos para terminal Linux (mkdir y chmod)</summary>'
            . '<p>Ejecutá estos comandos en la terminal del servidor:</p>'
            . '<pre><code>' . crm_install1_escape('mkdir -p ' . $shellPath) . "\n" . crm_install1_escape('chmod 777 ' . $shellPath) . '</code></pre>'
            . '<p>Si el hosting no permite determinar el usuario o grupo de PHP y la carpeta no queda escribible, consultá con el proveedor.</p>'
            . '</details>'
            . '<details><summary>Ver instrucciones para cPanel (crear carpeta y permisos 777)</summary>'
            . '<ol>'
            . '<li>En cPanel, abrí <strong>Administrador de archivos</strong> (File Manager).</li>'
            . '<li>Ubicate en el directorio padre de la ruta <code>' . $safePath . '</code> (la carpeta del CRM debe quedar fuera de <code>public_html</code> y no es el home del usuario).</li>'
            . '<li>Creá la carpeta con el nombre que corresponda a esa ruta usando <strong>Carpeta nueva</strong>.</li>'
            . '<li>Hacé clic derecho sobre la carpeta creada y elegí <strong>Permisos</strong> (o Permisos de archivo).</li>'
            . '<li>Escribí <strong>777</strong> en el permiso y confirmá. Es un permiso temporal de instalación.</li>'
            . '</ol></details>'
            . '<form method="post" autocomplete="off">'
            . '<input type="hidden" name="installer_step" value="verify_home">'
            . '<input type="hidden" name="csrf" value="' . crm_install1_escape($homeInstructions['csrf']) . '">'
            . '<input type="hidden" name="home_path" value="' . crm_install1_escape($instructionValue) . '">'
            . '<button type="submit">Comprobar home y crear archivo de configuración del mismo</button>'
            . '</form>';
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
    $linksHtml = '';
    if (is_array($links)) {
        foreach ($links as $href => $label) {
            if (!is_string($href) || !is_string($label) || $href === '' || $label === '') {
                continue;
            }
            $linksHtml .= '<a class="button-link" href="' . crm_install1_escape($href) . '">'
                . crm_install1_escape($label) . '</a>';
        }
        if ($linksHtml !== '') {
            $linksHtml = '<p>' . $linksHtml . '</p>';
        }
    }
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM</title><style>' . crm_install1_render_css() . '</style></head><body><main>'
        . '<h1>Instalador CRM</h1><p>' . $safeMessage . '</p>' . $checkTable . $diagnosticTable . $safeError
        . $linksHtml . $instructions . $form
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

// If <raíz pública> is not contained in DOCUMENT_ROOT the installer stops
// with a clear message; it never invents a URL or physical path.
$routeDetection = crm_install1_detect_routes();
if (!$routeDetection['ok']) {
    http_response_code(400);
    crm_install1_render(
        'No se pudo resolver la raíz pública del CRM.',
        null,
        '',
        (string) $routeDetection['error']
    );
}

// The marker is checked only at the approved installer1-local path. Its
// contents are never read before authorization.
$configDirectory = __DIR__ . DIRECTORY_SEPARATOR . '.config';
$existingInstallation = crm_install1_has_existing_state($configDirectory);
$preflightChecks = crm_install1_php_requirements();
$failedChecks = [];
foreach ($preflightChecks as $label => $passed) {
    if (!$passed) {
        $failedChecks[] = $label;
    }
}
$checkResults = crm_install1_status_checks(null);
$preflightMessage = 'Comprobaciones iniciales';
$preflightError = $failedChecks === []
    ? null
    : 'Antes de continuar, resolvé estos requisitos: ' . implode(', ', $failedChecks) . '.';
$handoff = $_SESSION['installer1_handoff'] ?? null;
$handoffValid = is_array($handoff)
    && in_array($handoff['mode'] ?? null, ['initial_setup', 'clean', 'existing_confirmed'], true)
    && is_int($handoff['created_at'] ?? null)
    && time() - $handoff['created_at'] <= 1800;

// "initial_setup" is issued only when no previous configuration exists. It
// stays valid in the same phase 1 session after the installer itself creates
// home_dir.php, so .env and .crypto can be completed without asking for the
// confirmation key. A new session on an existing installation has no handoff
// and must validate the key. Legacy "clean" markers are still invalidated as
// soon as previous configuration exists. "existing_confirmed" is the result
// of an accepted key and is preserved to avoid a loop.
if ($handoffValid && $existingInstallation && ($handoff['mode'] ?? null) === 'clean') {
    unset($_SESSION['installer1_handoff']);
    $handoffValid = false;
}

if ($handoffValid) {
    $savedHome = crm_install1_read_home_file($configDirectory);
    $checkResults = crm_install1_status_checks($savedHome);
    $homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    if ((file_exists($homeFilePath) || is_link($homeFilePath)) && $savedHome === null) {
        crm_install1_render(
            'El archivo .config/home_dir.php existe pero está incompleto o en formato anterior.',
            null,
            '',
            'Se requiere el formato CRM_INSTALL_HOME_V2. No se completó por inferencia ni se sobrescribió ningún archivo.'
        );
    }

    $installerStep = $_SERVER['REQUEST_METHOD'] === 'POST' ? ($_POST['installer_step'] ?? '') : '';
    if ($installerStep === 'home' || $installerStep === 'verify_home') {
        $postedCsrf = $_POST['csrf'] ?? null;
        $postedHome = $_POST['home_path'] ?? null;
        $diagnostics = [];
        if (!is_string($postedCsrf) || !is_string($_SESSION['installer1_csrf'] ?? null)
            || !hash_equals($_SESSION['installer1_csrf'], $postedCsrf)) {
            crm_install1_render($preflightMessage, null, '', 'La solicitud expiró. Volvé a cargar la página.', $checkResults);
        }
        if (!is_string($postedHome) || $postedHome === '') {
            crm_install1_add_diagnostic($diagnostics, 'Validar ruta ingresada', false, 'ingresá una ruta física absoluta que comience con /.');
            $homeForm = ['csrf' => $_SESSION['installer1_csrf'], 'value' => ''];
            crm_install1_render($preflightMessage, null, '', 'Ingresá una ruta física absoluta que comience con /.', $checkResults, $homeForm, $diagnostics);
        }

        $validation = crm_install1_validate_home_path($postedHome, $diagnostics);
        $checkResults = crm_install1_status_checks($postedHome);
        $homeError = $validation['error'];
        if ($homeError === null && $savedHome !== null && $savedHome !== $postedHome) {
            $homeError = 'El HOME ya está registrado y no se puede reemplazar desde este paso.';
        }
        if ($homeError !== null) {
            $homeForm = $savedHome === null
                ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => $postedHome]
                : null;
            crm_install1_render($preflightMessage, null, '', $homeError, $checkResults, $homeForm, $diagnostics);
        }

        $homeInstructions = [
            'csrf' => $_SESSION['installer1_csrf'],
            'value' => $postedHome,
            'exists' => $validation['exists'] === true,
            'path' => (string) $validation['path'],
        ];

        if ($installerStep === 'home') {
            crm_install1_render(
                'Directorio HOME del CRM por confirmar. Creá la carpeta privada del CRM (no el home de tu usuario) y asignale los permisos temporales indicados; después pulsá el botón de comprobación.',
                null,
                '',
                null,
                $checkResults,
                null,
                [],
                $homeInstructions
            );
        }

        if ($savedHome !== null) {
            crm_install1_render('El HOME ya está registrado.', null, '', null, $checkResults);
        }
        if (!$validation['exists'] || !is_dir((string) $validation['path'])) {
            crm_install1_add_diagnostic(
                $diagnostics,
                'Comprobar existencia del directorio: ' . $postedHome,
                false,
                'el directorio no existe; crealo manualmente con las instrucciones mostradas.'
            );
            crm_install1_render(
                'El directorio HOME del CRM todavía no existe.',
                null,
                '',
                'Creá el directorio indicado y asignale los permisos temporales antes de pulsar el botón.',
                $checkResults,
                null,
                $diagnostics,
                $homeInstructions
            );
        }

        $crmHome = rtrim($postedHome, DIRECTORY_SEPARATOR);
        $homeDirectoriesReady = true;
        foreach (['', '.config', '.config' . DIRECTORY_SEPARATOR . 'install'] as $relativePath) {
            $directory = $relativePath === ''
                ? $crmHome
                : $crmHome . DIRECTORY_SEPARATOR . $relativePath;
            if (!crm_install1_prepare_install_directory($directory, $diagnostics)) {
                $homeDirectoriesReady = false;
            }
        }
        if (!$homeDirectoriesReady) {
            crm_install1_render(
                'No se pudieron preparar los directorios del HOME del CRM.',
                null,
                '',
                'Hay pasos de preparación con error. Si una ruta requerida no existe o is_writable() figura ERROR, corregí ese paso antes de seguir.',
                $checkResults,
                null,
                $diagnostics,
                $homeInstructions
            );
        }
        $downloadsDirectory = crm_install1_prepare_downloads_directory($postedHome, $diagnostics);
        if ($downloadsDirectory === null) {
            crm_install1_render(
                'No se pudo preparar el directorio de descargas por ejecución.',
                null,
                '',
                'Revisá la tabla de diagnóstico; el directorio requerido es <HOME>/descargas/.',
                crm_install1_status_checks($postedHome),
                null,
                $diagnostics,
                $homeInstructions
            );
        }
        $routes = [
            'public_root' => $validation['public_root'],
            'document_root' => $validation['document_root'],
            'public_url_path' => $validation['public_url_path'],
            'public_url' => $validation['public_url'],
            'installer_directory' => $validation['installer_directory'],
        ];
        if ($routes['public_root'] === null || $routes['document_root'] === null
            || $routes['public_url_path'] === null || $routes['installer_directory'] === null) {
            crm_install1_render(
                'No se pudo resolver la raíz pública y el camino público del CRM.',
                null,
                '',
                'El instalador se detiene sin crear home_dir.php; verificá DOCUMENT_ROOT y el despliegue de instalador.php en la raíz pública.',
                crm_install1_status_checks($postedHome),
                null,
                $diagnostics,
                $homeInstructions
            );
        }
        if ($routes['public_url'] === null) {
            crm_install1_render(
                'No se pudo construir la URL pública del CRM con HTTPS.',
                null,
                '',
                'El instalador se detiene sin crear home_dir.php; verificá HTTP_HOST y el acceso HTTPS.',
                crm_install1_status_checks($postedHome),
                null,
                $diagnostics,
                $homeInstructions
            );
        }
        $confirmRoutes = $_POST['confirm_routes'] ?? null;
        if (!is_string($confirmRoutes) || $confirmRoutes !== '1') {
            // Explicit confirmation of public_root/document_root/public_url_path
            // and the HTTPS public URL is required before creating the map.
            crm_install1_render_routes_confirmation(
                $postedHome,
                (string) ($_SESSION['installer1_csrf'] ?? ''),
                $routes,
                crm_install1_status_checks($postedHome)
            );
        }
        if (!crm_install1_save_home_file($configDirectory, $postedHome, $routes, $diagnostics)) {
            $homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
            crm_install1_render(
                'No se pudo crear el registro de la ruta en: ' . $homeFilePath,
                null,
                '',
                'Revisá la tabla para ver qué paso falló; no se sobrescribió ningún archivo.',
                $checkResults,
                null,
                $diagnostics,
                $homeInstructions
            );
        }
        $checkResults = crm_install1_status_checks($postedHome);
        crm_install1_render(
            'HOME y rutas confirmados y registrados (CRM_INSTALL_HOME_V2). HOME: ' . $postedHome
                . ' | Raíz pública: ' . $routes['public_root']
                . ' | DocumentRoot: ' . $routes['document_root']
                . ' | Camino público: ' . $routes['public_url_path']
                . ' | URL pública del CRM: ' . $routes['public_url']
                . ' | Directorio físico del instalador: ' . $routes['installer_directory'],
            null,
            '',
            null,
            $checkResults,
            null,
            [],
            null,
            ['?step=env' => 'Continuar a .env']
        );
    }

    if ($savedHome !== null) {
        if (!is_string($_SESSION['installer1_csrf'] ?? null)) {
            $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
        }
        crm_install1_dispatch_step($savedHome, $_SESSION['installer1_csrf'], $preflightError);
    }

    if (!is_string($_SESSION['installer1_csrf'] ?? null)) {
        $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
    }
    $homeForm = $preflightError === null
        ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => '']
        : null;
    crm_install1_render($preflightMessage, null, '', $preflightError, $checkResults, $homeForm);
}

if (!$existingInstallation) {
    if (!session_regenerate_id(true)) {
        http_response_code(503);
        echo 'No se pudo preparar una sesión segura para continuar.';
        exit;
    }
    $_SESSION['installer1_handoff'] = ['mode' => 'initial_setup', 'created_at' => time()];
    $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
    $homeForm = $preflightError === null
        ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => '']
        : null;
    crm_install1_render($preflightMessage, null, '', $preflightError, $checkResults, $homeForm);
}

$homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
$existingHomeFile = file_exists($homeFilePath) || is_link($homeFilePath);
$privateHome = $existingHomeFile
    ? crm_install1_read_home_file($configDirectory)
    : null;
if ($existingHomeFile && $privateHome === null) {
    // A V1 or incomplete map is never completed by inference or overwritten.
    crm_install1_render(
        'El archivo .config/home_dir.php existe pero está incompleto o en formato anterior.',
        null,
        '',
        'Se requiere el formato CRM_INSTALL_HOME_V2. No se completó por inferencia ni se sobrescribió; se detuvo la instalación.'
    );
}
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
            crm_install1_dispatch_step($savedHome, $_SESSION['installer1_csrf'], $preflightError);
        }
        $homeForm = $preflightError === null
            ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => '']
            : null;
        crm_install1_render($preflightMessage, null, '', $preflightError, $checkResults, $homeForm);
    }
    $_SESSION['installer1_attempts'] = $attempts;
}

$message = 'La validación de instalación previa es obligatoria antes de continuar.';
crm_install1_render($message, $keyName, $csrf, $error);
