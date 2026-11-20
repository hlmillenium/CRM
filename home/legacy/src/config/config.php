<?php
declare(strict_types=1);

/**
 * Configuración central de rutas portátiles de la aplicación.
 *
 * APP_ROOT representa la carpeta /php del proyecto en el sistema de archivos.
 * Esta ruta se calcula desde __DIR__ para que los require e include no dependan
 * de la carpeta desde la que se ejecute el script ni de la instalación local.
 */
if (!defined('APP_ROOT')) {
    define('APP_ROOT', dirname(__DIR__));
}

/**
 * CONFIG_PATH identifica de forma absoluta la carpeta que contiene este archivo.
 */
if (!defined('CONFIG_PATH')) {
    define('CONFIG_PATH', __DIR__);
}

/**
 * CRM_ROOT identifica la raíz del proyecto o de la instalación pública.
 * En el repositorio, src/ se encuentra dentro de CRM_ROOT; en producción,
 * src/ se despliega directamente en la raíz pública.
 */
if (!defined('CRM_ROOT')) {
    define('CRM_ROOT', strtolower(basename(APP_ROOT)) === 'src' ? dirname(APP_ROOT) : APP_ROOT);
}

/**
 * Recupera y valida la versión oficial desde version.json.
 *
 * @throws RuntimeException si el archivo no existe o contiene una versión inválida.
 */
function crm_version(): string
{
    static $version;
    if (is_string($version)) {
        return $version;
    }

    $versionPath = CRM_ROOT . '/version.json';
    $versionContents = @file_get_contents($versionPath);
    if ($versionContents === false) {
        throw new RuntimeException('CRM version configuration is unavailable.');
    }

    $versionData = json_decode($versionContents, true);
    $candidate = is_array($versionData) ? ($versionData['version'] ?? null) : null;
    if (!is_string($candidate)
        || preg_match('/\A(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)\z/', $candidate) !== 1) {
        throw new RuntimeException('CRM version configuration is invalid.');
    }

    $version = $candidate;
    return $version;
}

/**
 * Devuelve la configuración de proxy declarada por el servidor.
 *
 * El modo directo es el valor predeterminado. El instalador podrá generar
 * estas variables en .htaccess cuando el administrador habilite un proxy.
 */
function crm_proxy_is_enabled(): bool
{
    return getenv('CRM_PROXY_ENABLED') === '1';
}

/** @return list<string> */
function crm_proxy_trusted_networks(): array
{
    $raw = (string) (getenv('CRM_TRUSTED_PROXY_CIDRS') ?: '');
    $networks = [];
    foreach (explode(',', $raw) as $network) {
        $network = trim($network);
        if ($network !== '' && strpos($network, '/') !== false) {
            [$address, $prefix] = explode('/', $network, 2);
            $ip = filter_var($address, FILTER_VALIDATE_IP);
            $prefixNumber = filter_var($prefix, FILTER_VALIDATE_INT);
            $maxPrefix = filter_var($address, FILTER_VALIDATE_IP, FILTER_FLAG_IPV6) ? 128 : 32;
            if ($ip !== false && $prefixNumber !== false && $prefixNumber >= 0 && $prefixNumber <= $maxPrefix) {
                $networks[] = $address . '/' . $prefixNumber;
            }
        }
    }
    return $networks;
}

function crm_ip_in_cidr(string $ip, string $cidr): bool
{
    [$network, $prefix] = explode('/', $cidr, 2);
    $ipBinary = inet_pton($ip);
    $networkBinary = inet_pton($network);
    if ($ipBinary === false || $networkBinary === false || strlen($ipBinary) !== strlen($networkBinary)) {
        return false;
    }

    $prefixLength = (int) $prefix;
    $fullBytes = intdiv($prefixLength, 8);
    $remainingBits = $prefixLength % 8;
    if ($fullBytes > 0 && substr($ipBinary, 0, $fullBytes) !== substr($networkBinary, 0, $fullBytes)) {
        return false;
    }
    if ($remainingBits === 0) {
        return true;
    }

    $mask = (0xFF << (8 - $remainingBits)) & 0xFF;
    return (ord($ipBinary[$fullBytes]) & $mask) === (ord($networkBinary[$fullBytes]) & $mask);
}

function crm_request_uses_trusted_proxy(): bool
{
    if (!crm_proxy_is_enabled()) {
        return false;
    }
    $remoteAddress = filter_var($_SERVER['REMOTE_ADDR'] ?? '', FILTER_VALIDATE_IP);
    if ($remoteAddress === false) {
        return false;
    }
    foreach (crm_proxy_trusted_networks() as $network) {
        if (crm_ip_in_cidr($remoteAddress, $network)) {
            return true;
        }
    }
    return false;
}

function crm_request_scheme(): string
{
    $directHttps = !empty($_SERVER['HTTPS']) && strtolower((string) $_SERVER['HTTPS']) !== 'off';
    if ($directHttps) {
        return 'https';
    }
    if (crm_request_uses_trusted_proxy()
        && strtolower(trim((string) ($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? ''))) === 'https') {
        return 'https';
    }
    return 'http';
}

function crm_request_host(): string
{
    $host = crm_request_uses_trusted_proxy()
        ? trim((string) ($_SERVER['HTTP_X_FORWARDED_HOST'] ?? ''))
        : trim((string) ($_SERVER['HTTP_HOST'] ?? $_SERVER['SERVER_NAME'] ?? ''));
    if ($host === '') {
        $host = 'localhost';
    }
    $validHostPattern = '/\A(?:localhost|[a-z0-9](?:[a-z0-9.-]*[a-z0-9])?|\[[0-9a-f:]+\])(?::\d{1,5})?\z/i';
    return preg_match($validHostPattern, $host) === 1 ? $host : 'localhost';
}

/**
 * Detecta la URL pública sin fijar dominio ni subdirectorio en el código.
 */
function crm_detect_base_url(): string
{
    $scriptName = str_replace('\\', '/', (string) ($_SERVER['SCRIPT_NAME'] ?? '/index.php'));
    $scriptDirectory = str_replace('\\', '/', dirname($scriptName));
    $basePath = $scriptDirectory === '.' || $scriptDirectory === '/' ? '' : '/' . trim($scriptDirectory, '/');
    return rtrim(crm_request_scheme() . '://' . crm_request_host() . $basePath, '/');
}

/**
 * BASE_URL se define después de session_start() para conservar la detección en
 * la sesión y evitar que cada módulo vuelva a calcularla por separado.
 */
function crm_initialize_base_url(): string
{
    $baseUrl = (string) ($_SESSION['BASE_URL'] ?? '');
    if ($baseUrl === '') {
        $baseUrl = crm_detect_base_url();
        $_SESSION['BASE_URL'] = $baseUrl;
    }
    if (!defined('BASE_URL')) {
        define('BASE_URL', rtrim($baseUrl, '/'));
    }
    return BASE_URL;
}

/*
 * Ejemplos de uso en otros archivos PHP:
 *
 * require_once APP_ROOT . '/config/config.php';
 * require_once APP_ROOT . '/config/database.php';
 *
 * Ejemplo de uso en HTML:
 *
 * <link rel="stylesheet" href="<?= htmlspecialchars(BASE_URL . '/assets/css/app.css', ENT_QUOTES, 'UTF-8') ?>">
 * <img src="<?= htmlspecialchars(BASE_URL . '/logo-phonemark-web-1536x240.png', ENT_QUOTES, 'UTF-8') ?>" alt="phonemark">
 */
