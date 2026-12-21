<?php
declare(strict_types=1);

if (realpath((string) ($_SERVER['SCRIPT_FILENAME'] ?? '')) === __FILE__) {
    http_response_code(404);
    exit;
}

// Read-only diagnostic used only after installer1 grants the phase-two session.
function crm_preflight(string $root): array
{
    $release = $root . '/current';
    $checks = [
        'PHP compatible con CRM (8.4 o superior)' => PHP_VERSION_ID >= 80400,
        'PDO MySQL' => extension_loaded('pdo_mysql'),
        'OpenSSL' => extension_loaded('openssl'),
        'Mbstring' => extension_loaded('mbstring'),
        'JSON' => extension_loaded('json'),
        'Release activo' => is_dir($release),
        'Dependencias Composer' => is_readable($release . '/vendor/autoload.php'),
        'Bootstrap Laravel' => is_readable($release . '/bootstrap/app.php'),
        'Configuración privada (.crm/config/.env)' => is_readable($root . '/.crm/config/.env'),
        'Almacenamiento privado' => is_dir($root . '/shared/storage') && is_writable($root . '/shared/storage'),
        'Caché de bootstrap' => is_dir($release . '/bootstrap/cache') && is_writable($release . '/bootstrap/cache'),
    ];
    $path = $release . '/version.json';
    $raw = is_readable($path) ? @file_get_contents($path, false, null, 0, 8192) : false;
    $version = is_string($raw) ? json_decode($raw, true) : null;
    $checks['Metadatos de versión válidos'] = is_array($version)
        && isset($version['version']) && is_string($version['version'])
        && preg_match('/^\d+\.\d+\.\d+$/D', $version['version']) === 1
        && isset($version['desarrollo']) && is_bool($version['desarrollo']);
    return $checks;
}
