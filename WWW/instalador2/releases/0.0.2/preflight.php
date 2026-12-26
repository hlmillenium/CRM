<?php
declare(strict_types=1);

if (realpath((string) ($_SERVER['SCRIPT_FILENAME'] ?? '')) === __FILE__) {
    http_response_code(404);
    exit;
}

// Read-only diagnostic used only after installer1 grants the phase-two session.
// Every path comes from the validated CRM_INSTALL_HOME_V2 map; no layout
// inference (current/, shared/storage, HOME.php or request paths).
function crm_preflight(array $map): array
{
    $configDir = is_string($map['config_dir'] ?? null) && ($map['config_dir'] ?? '') !== ''
        && $map['config_dir'][0] === '/' ? rtrim($map['config_dir'], '/') : '';
    $storageDir = is_string($map['storage_dir'] ?? null) && ($map['storage_dir'] ?? '') !== ''
        && $map['storage_dir'][0] === '/' ? rtrim($map['storage_dir'], '/') : '';
    $activeRelease = $map['active_release'] ?? null;
    $releases = $map['releases'] ?? null;
    $release = '';
    if (is_string($activeRelease)
        && preg_match('/^\d+\.\d+\.\d+$/D', $activeRelease) === 1
        && is_array($releases)
        && is_array($releases[$activeRelease] ?? null)
        && is_string($releases[$activeRelease]['private'] ?? null)
        && $releases[$activeRelease]['private'] !== ''
        && $releases[$activeRelease]['private'][0] === '/') {
        $release = rtrim($releases[$activeRelease]['private'], '/');
    }
    $storageReady = $storageDir !== ''
        && is_dir($storageDir)
        && is_dir($storageDir . '/framework/views') && is_writable($storageDir . '/framework/views')
        && is_dir($storageDir . '/framework/sessions') && is_writable($storageDir . '/framework/sessions')
        && is_dir($storageDir . '/framework/cache') && is_writable($storageDir . '/framework/cache')
        && is_dir($storageDir . '/logs') && is_writable($storageDir . '/logs');
    $checks = [
        'PHP compatible con CRM (8.4 o superior)' => PHP_VERSION_ID >= 80400,
        'PDO MySQL' => extension_loaded('pdo_mysql'),
        'OpenSSL' => extension_loaded('openssl'),
        'Mbstring' => extension_loaded('mbstring'),
        'JSON' => extension_loaded('json'),
        'Mapa de instalación completo' => $release !== '' && $configDir !== '' && $storageDir !== '',
        'Release activo' => $release !== '' && is_dir($release),
        'Dependencias Composer' => $release !== '' && is_readable($release . '/vendor/autoload.php'),
        'Bootstrap Laravel' => $release !== '' && is_readable($release . '/bootstrap/app.php'),
        'Configuración privada (.config/.env)' => $configDir !== '' && is_readable($configDir . '/.env'),
        'Almacenamiento privado' => $storageReady,
        'Caché de bootstrap' => $release !== ''
            && is_dir($release . '/bootstrap/cache')
            && is_writable($release . '/bootstrap/cache'),
    ];
    $path = $release !== '' ? $release . '/version.json' : '';
    $raw = $path !== '' && is_readable($path) ? @file_get_contents($path, false, null, 0, 8192) : false;
    $version = is_string($raw) ? json_decode($raw, true, 16) : null;
    $checks['Metadatos de versión válidos'] = is_array($version)
        && is_string($version['version'] ?? null)
        && $version['version'] === $activeRelease
        && preg_match('/^\d+\.\d+\.\d+$/D', $version['version']) === 1
        && is_bool($version['desarrollo'] ?? null);
    return $checks;
}
