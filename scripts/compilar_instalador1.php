<?php
declare(strict_types=1);

// Compila instalador1 con la versión oficial de version.json.
// Uso: php scripts/compilar_instalador1.php <archivo_salida>
// El archivo de salida conserva el resto del contenido y solo reemplaza la
// constante CRM_INSTALL1_VERSION. Falla si la versión no es MAJOR.MINOR.PATCH
// o si no existe la release versionada de instalador2 correspondiente.

$projectRoot = dirname(__DIR__);
$sourcePath = $projectRoot . DIRECTORY_SEPARATOR . 'WWW' . DIRECTORY_SEPARATOR . 'instalador1' . DIRECTORY_SEPARATOR . 'instalador.php';
$versionPath = $projectRoot . DIRECTORY_SEPARATOR . 'version.json';

if ($argc !== 2 || $argv[1] === '') {
    fwrite(STDERR, "Uso: php scripts/compilar_instalador1.php <archivo_salida>\n");
    exit(1);
}
$outputPath = $argv[1];

$rawVersion = @file_get_contents($versionPath);
$versionData = is_string($rawVersion) ? json_decode($rawVersion, true) : null;
$version = is_array($versionData) && is_string($versionData['version'] ?? null)
    ? $versionData['version']
    : '';
if (preg_match('/^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/D', $version) !== 1) {
    fwrite(STDERR, "version.json no contiene una versión válida MAJOR.MINOR.PATCH.\n");
    exit(1);
}

$releaseInstaller = $projectRoot . DIRECTORY_SEPARATOR . 'WWW' . DIRECTORY_SEPARATOR . 'instalador2'
    . DIRECTORY_SEPARATOR . 'releases' . DIRECTORY_SEPARATOR . $version
    . DIRECTORY_SEPARATOR . 'installer.php';
if (!is_file($releaseInstaller)) {
    fwrite(STDERR, "No existe la release versionada de instalador2 para $version: $releaseInstaller\n");
    exit(1);
}

$source = @file_get_contents($sourcePath);
if (!is_string($source)) {
    fwrite(STDERR, "No se pudo leer $sourcePath\n");
    exit(1);
}

$pattern = "/const CRM_INSTALL1_VERSION = '[^']*';/";
$compiled = preg_replace($pattern, "const CRM_INSTALL1_VERSION = '" . $version . "';", $source, 1, $count);
if (!is_string($compiled) || $count !== 1) {
    fwrite(STDERR, "No se encontró exactamente una constante CRM_INSTALL1_VERSION en $sourcePath\n");
    exit(1);
}

$outputDirectory = dirname($outputPath);
if (!is_dir($outputDirectory) && !@mkdir($outputDirectory, 0777, true) && !is_dir($outputDirectory)) {
    fwrite(STDERR, "No se pudo crear el directorio de salida: $outputDirectory\n");
    exit(1);
}
if (@file_put_contents($outputPath, $compiled) !== strlen($compiled)) {
    fwrite(STDERR, "No se pudo escribir $outputPath\n");
    exit(1);
}

fwrite(STDOUT, "instalador1 compilado con la versión $version: $outputPath\n");
