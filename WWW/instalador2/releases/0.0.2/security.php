<?php
declare(strict_types=1);

if (realpath((string) ($_SERVER['SCRIPT_FILENAME'] ?? '')) === __FILE__) {
    http_response_code(404);
    exit;
}

// Shared native gate; never returns configuration or credentials to HTTP clients.
function crm_development_read(string $path, bool $private): ?array
{
    clearstatcache(true, $path);
    if (is_link($path) || !is_file($path) || !is_readable($path)) {
        return null;
    }
    $mode = @fileperms($path);
    if ($mode === false || ($private && ($mode & 0077) !== 0)) {
        return null;
    }
    $raw = @file_get_contents($path, false, null, 0, 16385);
    if (!is_string($raw) || strlen($raw) > 16384) {
        return null;
    }
    $data = json_decode($raw, true, 16);
    return json_last_error() === JSON_ERROR_NONE && is_array($data) ? $data : null;
}

// Resolves the only paths this gate may read from the validated map:
// <home>/desarrollo.json and the active release version.json.
function crm_development_map_paths(array $map): ?array
{
    $home = $map['home'] ?? null;
    if (!is_string($home) || $home === '' || $home[0] !== '/' || strpos($home, "\0") !== false) {
        return null;
    }
    $active = $map['active_release'] ?? null;
    $releases = $map['releases'] ?? null;
    if (!is_string($active) || preg_match('/^\d+\.\d+\.\d+$/D', $active) !== 1
        || !is_array($releases) || !is_array($releases[$active] ?? null)) {
        return null;
    }
    $private = $releases[$active]['private'] ?? null;
    if (!is_string($private) || $private === '' || $private[0] !== '/'
        || strpos($private, "\0") !== false) {
        return null;
    }
    return [
        'development' => rtrim($home, '/') . '/desarrollo.json',
        'version' => rtrim($private, '/') . '/version.json',
    ];
}

function crm_development_config(array $map): ?array
{
    $paths = crm_development_map_paths($map);
    if ($paths === null) {
        return null;
    }
    $version = crm_development_read($paths['version'], false);
    if (($version['version'] ?? null) !== ($map['active_release'] ?? null)
        || ($version['desarrollo'] ?? null) !== true) {
        return null;
    }
    $config = crm_development_read($paths['development'], true);
    if (($config['habilitado'] ?? null) !== true
        || !is_string($config['clave_hash'] ?? null)
        || !is_array($config['operaciones'] ?? null)
        || !defined('PASSWORD_ARGON2ID')
        || password_get_info($config['clave_hash'])['algoName'] !== 'argon2id') {
        return null;
    }
    $allowed = ['crear_global_admin', 'recuperar_global_admin', 'desbloquear_usuario',
        'cerrar_sesiones', 'diagnostico', 'limpiar_cache'];
    foreach ($config['operaciones'] as $operation => $enabled) {
        if (!in_array($operation, $allowed, true) || !is_bool($enabled)) {
            return null;
        }
    }
    return $config;
}

// Call only after HTTPS, CSRF and rate-limit checks at the entry point.
function crm_development_authorize(array $map, string $operation, string $password): bool
{
    $config = crm_development_config($map);
    return $config !== null
        && ($config['operaciones'][$operation] ?? null) === true
        && strlen($password) <= 1024
        && password_verify($password, $config['clave_hash']);
}
