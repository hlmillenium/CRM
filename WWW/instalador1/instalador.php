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

    $writable = is_writable($directory);
    crm_install1_add_diagnostic(
        $diagnostics,
        'is_writable(' . $directory . ')',
        $writable,
        $writable ? 'PHP puede escribir en el directorio.' : 'PHP no tiene permiso efectivo de escritura.'
    );
    return $writable;
}

function crm_install1_validate_home_path(string $postedHome, array &$diagnostics): array
{
    $result = [
        'valid' => false,
        'exists' => false,
        'path' => null,
        'document_root' => null,
        'install_directory' => null,
        'script_name' => null,
        'error' => null,
    ];

    $documentRootValue = $_SERVER['DOCUMENT_ROOT'] ?? null;
    $resolvedDocumentRoot = is_string($documentRootValue) && $documentRootValue !== ''
        ? realpath($documentRootValue)
        : false;
    $result['document_root'] = is_string($resolvedDocumentRoot) ? $resolvedDocumentRoot : null;
    $scriptName = parse_url((string) ($_SERVER['SCRIPT_NAME'] ?? ''), PHP_URL_PATH);
    $result['script_name'] = is_string($scriptName) ? $scriptName : null;
    $installDirectory = realpath(__DIR__);
    $result['install_directory'] = is_string($installDirectory) ? $installDirectory : null;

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

    if (!is_string($resolvedDocumentRoot)) {
        $result['error'] = 'No se pudo resolver DocumentRoot para validar que HOME quede fuera del área pública.';
        return $result;
    }
    if (!is_string($scriptName) || $scriptName === '' || $scriptName[0] !== '/') {
        $result['error'] = 'No se pudo resolver la ruta pública efectiva de instalador1.';
        return $result;
    }

    $isPublicHome = $result['path'] === $resolvedDocumentRoot
        || str_starts_with($result['path'], $resolvedDocumentRoot . DIRECTORY_SEPARATOR);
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

    $checks['Directorio de descargas por ejecución: <HOME>/descargas/<fecha_hora>/'] = 'PENDIENTE';

    $homeFile = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    $homeFileOk = is_file($homeFile) && !is_link($homeFile) && is_readable($homeFile)
        && crm_install1_read_home_file($configDirectory) !== null;
    $checks['Archivo __DIR__/.config/home_dir.php: ' . $homeFile] = $homeFileOk ? 'OK' : 'FALTA';
    $checks['Archivo .env'] = 'PENDIENTE';
    $checks['Archivo .crypto'] = 'PENDIENTE';

    return $checks;
}

function crm_install1_save_home_file(string $configDirectory, string $home, array $routes, array &$diagnostics): bool
{
    if (!crm_install1_prepare_install_directory($configDirectory, $diagnostics)) {
        return false;
    }

    $remoteAddress = $_SERVER['REMOTE_ADDR'] ?? null;
    $remoteIp = is_string($remoteAddress) && filter_var($remoteAddress, FILTER_VALIDATE_IP) !== false
        ? $remoteAddress
        : null;
    $settings = [
        'format' => 'CRM_INSTALL_HOME_V1',
        'home' => $home,
        'remote_ip' => $remoteIp,
        'created_at' => gmdate('Y-m-d\TH:i:s\Z'),
        'routes' => $routes,
    ];
    $json = json_encode($settings, JSON_UNESCAPED_SLASHES);
    if (!is_string($json)) {
        crm_install1_add_diagnostic($diagnostics, 'Codificar registro de rutas', false, 'no se pudo generar el contenido JSON.');
        return false;
    }
    crm_install1_add_diagnostic($diagnostics, 'Codificar registro de rutas', true, 'contenido generado.');
    $path = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    $contents = "<?php\nhttp_response_code(404);\nexit;\n// NO MODIFICAR ESTE COMENTARIO: CRM_INSTALL_HOME_V1 contiene la configuración de rutas del instalador.\n// CRM_INSTALL_HOME_V1:" . base64_encode($json) . "\n";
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
    array $diagnostics = [],
    ?array $homeInstructions = null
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
            : '<p>El directorio indicado todavía no existe. Creálo manualmente y asignale los permisos temporales con una de las dos opciones siguientes; después volvé a esta pantalla y pulsá el botón.</p>';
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
    echo '<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        . '<title>Instalador CRM</title><style>body{font:16px system-ui,sans-serif;max-width:42rem;margin:3rem auto;padding:0 1rem;color:#20252b}main{border:1px solid #aaa;border-radius:8px;padding:1.5rem}label,input,button{display:block;margin:.8rem 0}input{box-sizing:border-box;width:100%;padding:.7rem;font:inherit}button{padding:.7rem 1rem;font:inherit}table{width:100%;border-collapse:collapse;margin:1rem 0}th,td{padding:.65rem;text-align:left;border:1px solid #aaa;overflow-wrap:anywhere}th{background:#f2f4f6}.error,.result-error{color:#a00;font-weight:700}.result-ok{color:#075b2a;font-weight:700}.result-pending{color:#7a5a00;font-weight:700}pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#f2f4f6;border:1px solid #aaa;border-radius:6px;padding:.7rem}code{overflow-wrap:anywhere}details{margin:1rem 0}summary{cursor:pointer;color:#0645ad;text-decoration:underline}</style></head><body><main>'
        . '<h1>Instalador CRM</h1><p>' . $safeMessage . '</p>' . $checkTable . $diagnosticTable . $safeError . $instructions . $form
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
    && in_array($handoff['mode'] ?? null, ['clean', 'existing_confirmed'], true)
    && is_int($handoff['created_at'] ?? null)
    && time() - $handoff['created_at'] <= 1800;

if ($handoffValid) {
    $savedHome = crm_install1_read_home_file($configDirectory);
    $checkResults = crm_install1_status_checks($savedHome);
    $homeFilePath = $configDirectory . DIRECTORY_SEPARATOR . 'home_dir.php';
    if ((file_exists($homeFilePath) || is_link($homeFilePath)) && $savedHome === null) {
        crm_install1_render(
            'No se pudo leer de forma segura la configuración de HOME existente.',
            null,
            '',
            'No se sobrescribió ningún archivo.'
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
        if (!crm_install1_save_home_file($configDirectory, $postedHome, [
            'document_root' => $validation['document_root'],
            'installer_directory' => $validation['install_directory'],
            'installer_public_path' => $validation['script_name'],
            'public_base_path' => is_string($validation['script_name']) ? dirname($validation['script_name']) : null,
        ], $diagnostics)) {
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
        $publicScriptPath = is_string($validation['script_name']) ? $validation['script_name'] : 'No resuelta';
        $checkResults = crm_install1_status_checks($postedHome);
        crm_install1_render(
            'HOME confirmado y registrado. HOME: ' . $postedHome
                . ' | DocumentRoot: ' . $validation['document_root']
                . ' | Ruta pública de instalador1: ' . $publicScriptPath
                . ' | Directorio físico del instalador: ' . $validation['install_directory'],
            null,
            '',
            null,
            $checkResults
        );
    }

    if ($savedHome !== null) {
        $checkResults = crm_install1_status_checks($savedHome);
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
    $_SESSION['installer1_handoff'] = ['mode' => 'clean', 'created_at' => time()];
    $_SESSION['installer1_csrf'] = bin2hex(random_bytes(32));
    $homeForm = $preflightError === null
        ? ['csrf' => $_SESSION['installer1_csrf'], 'value' => '']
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
        $checkResults = crm_install1_status_checks($savedHome);
        if ($savedHome !== null) {
            crm_install1_render(
                'HOME confirmado: ' . $savedHome,
                null,
                '',
                $preflightError,
                $checkResults
            );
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
