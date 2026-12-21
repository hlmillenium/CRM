<?php
declare(strict_types=1);

// The public phase-two entrypoint selects only a validated installer release.
error_reporting(0);
ini_set('display_errors', '0');
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'");

$releaseRoot = __DIR__ . DIRECTORY_SEPARATOR . 'releases';
$selected = null;
$selectedVersion = null;
if (is_dir($releaseRoot) && !is_link($releaseRoot)) {
    foreach (new DirectoryIterator($releaseRoot) as $entry) {
        if ($entry->isDot() || !$entry->isDir() || $entry->isLink()) {
            continue;
        }
        $version = $entry->getFilename();
        if (preg_match('/^\d+\.\d+\.\d+$/D', $version) !== 1) {
            continue;
        }
        $manifestPath = $entry->getPathname() . DIRECTORY_SEPARATOR . 'version.json';
        if (is_link($manifestPath) || !is_file($manifestPath) || !is_readable($manifestPath)) {
            continue;
        }
        $raw = @file_get_contents($manifestPath, false, null, 0, 8193);
        if (!is_string($raw) || strlen($raw) > 8192) {
            continue;
        }
        $manifest = json_decode($raw, true, 16);
        if (json_last_error() !== JSON_ERROR_NONE
            || !is_array($manifest)
            || ($manifest['version'] ?? null) !== $version
            || !is_bool($manifest['desarrollo'] ?? null)
            || is_link($entry->getPathname() . DIRECTORY_SEPARATOR . 'installer.php')
            || !is_file($entry->getPathname() . DIRECTORY_SEPARATOR . 'installer.php')) {
            continue;
        }
        if ($selectedVersion === null || version_compare($version, $selectedVersion, '>')) {
            $selected = $entry->getPathname();
            $selectedVersion = $version;
        }
    }
}

if (!is_string($selected) || !is_file($selected . DIRECTORY_SEPARATOR . 'installer.php')) {
    http_response_code(503);
    echo 'No hay una release válida de instalador2 disponible.';
    exit;
}

require $selected . DIRECTORY_SEPARATOR . 'installer.php';
