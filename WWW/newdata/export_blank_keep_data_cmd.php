<?php
declare(strict_types=1);

/**
 * Exportador terminal standalone de base limpia CRM.
 *
 * Uso:
 *   php export_blank_keep_data_cmd.php
 *
 * - Busca en el directorio desde donde se ejecuta (getcwd()) todos los *.sql.
 * - Lista los archivos y pregunta si procesamos cada dump.
 * - Por cada dump procesado genera un ZIP con:
 *     blank_database.sql (solo estructura)
 *     tablas/<TABLA>.sql (estructura + datos de tablas maestras)
 *     database_manifest.json
 *     export_blank_keep_data.log
 * - Luego copia el ZIP final a:
 *     __DIR__../instalador2/releases/0.0.2/
 */

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    echo 'Este script solo puede ejecutarse desde terminal (CLI).';
    exit(1);
}

const CRM_CMD_KEEP_TABLES = [
    'GLO_ACCT_AR_PLEDGER_ACCT_TYPE',
    'GLO_ACCT_AR_SALES_AUTH_CODE2',
    'GLO_ACCT_AR_SALES_INVS_CONCEPTS_INC',
    'GLO_ACCT_AR_SALES_RECEIPTS_CODES',
    'GLO_ACCT_AR_TAX_DEF',
    'GLO_ACCT_AR_TAX_PAYER_TYPE',
    'GLO_AR_COUNTRIES',
    'GLO_AR_PROVINCES',
    'GLO_AR_TIN',
    'GLO_CURRENCY',
    'GLO_MEASURE_UNITS',
    'GLO_POSTAL_CODE',
    'SYS_CONFIG',
    'SYS_DATABASE_VERSIONS',
    'SYS_DISABLED_BEHAVIOR',
];

function crm_cmd_fail(string $message, int $code = 1): void
{
    fwrite(STDERR, '[ERROR] ' . $message . PHP_EOL);
    exit($code);
}

function crm_cmd_help(): void
{
    $script = basename(__FILE__);

    fwrite(
        STDOUT,
        "Uso: php $script\n\n"
        . "  Busca en el directorio actual (getcwd()) todos los dumps *.sql,\n"
        . "  muestra una lista y pregunta si se procesará cada archivo.\n\n"
        . "Salida: se genera en <directorio_del_script>/data/<run_id>/\n"
        . "ZIP: en el directorio actual de ejecución (getcwd())\n"
        . "Copia ZIP a: " . (__DIR__ . DIRECTORY_SEPARATOR . '..' . DIRECTORY_SEPARATOR . 'instalador2' . DIRECTORY_SEPARATOR . 'releases' . DIRECTORY_SEPARATOR . '0.0.2') . "\n"
    );
}

/**
 * Procesa el dump en una sola pasada:
 *  - arma blank_database.sql quitando todas las secciones de datos y reiniciando AUTO_INCREMENT=1;
 *  - acumula todas las secciones (estructura, datos, índices, AUTO_INCREMENT, filtros)
 *    de cada tabla de la lista de conservación para su SQL individual.
 */
function crm_cmd_export_dump(string $inputFile, string $outputDir, string &$log): ?array
{
    $lines = @file($inputFile, FILE_IGNORE_NEW_LINES);
    if (!is_array($lines)) {
        $log .= "[ERROR] No se pudo leer el dump de entrada.\n";
        return null;
    }

    $keepMap = [];
    foreach (CRM_CMD_KEEP_TABLES as $table) {
        $keepMap[strtoupper($table)] = $table;
    }

    $structureHeader = '/^-- (?:Estructura de tabla para la tabla|Table structure for table) `([^`]+)`\s*$/u';
    $dataHeader = '/^-- (?:Volcado de datos para la tabla|Dumping data for table) `([^`]+)`\s*$/u';
    $tableSectionHeader = '/^-- (?:[ÍI]ndices de la tabla|Indices de la tabla|Indexes for table|AUTO_INCREMENT de la tabla|AUTO_INCREMENT for table|Filtros para la tabla|Filters for table|Restricciones para la tabla|Constraints for table) `([^`]+)`\s*$/u';
    $globalBoundary = '/^(?:-- -{5,}\s*$|-- (?:[ÍI]ndices para tablas volcadas|Indexes for dumped tables|AUTO_INCREMENT de las tablas volcadas|AUTO_INCREMENT for dumped tables|Restricciones para tablas volcadas|Constraints for dumped tables|Filtros para tablas volcadas|Filters for dumped tables)\s*$|COMMIT;)/u';

    $blankLines = [];
    $sections = [];
    $captureUpper = null;
    $droppingData = false;
    $tablesFound = [];
    $tablesWithData = [];

    foreach ($lines as $rawLine) {
        $blankLine = preg_replace('/AUTO_INCREMENT=\d+/', 'AUTO_INCREMENT=1', $rawLine) ?? $rawLine;

        if ($droppingData) {
            $isBoundary = preg_match($structureHeader, $rawLine) === 1
                || preg_match($dataHeader, $rawLine) === 1
                || preg_match($tableSectionHeader, $rawLine) === 1
                || preg_match($globalBoundary, $rawLine) === 1
                || preg_match('/^(?:CREATE TABLE|ALTER TABLE|DROP TABLE|COMMIT;)/', $rawLine) === 1;
            if (!$isBoundary) {
                if ($captureUpper !== null) {
                    $sections[$captureUpper]['lines'][] = $rawLine;
                }
                continue;
            }
            $droppingData = false;
        }

        if (preg_match($structureHeader, $rawLine, $match) === 1) {
            $upper = strtoupper($match[1]);
            $captureUpper = isset($keepMap[$upper]) ? $upper : null;
            if ($captureUpper !== null) {
                if (!isset($sections[$captureUpper])) {
                    $sections[$captureUpper] = ['table' => $keepMap[$captureUpper], 'lines' => []];
                }
                $sections[$captureUpper]['lines'][] = $rawLine;
            }
            $blankLines[] = $blankLine;
            continue;
        }

        if (preg_match($dataHeader, $rawLine, $match) === 1) {
            $upper = strtoupper($match[1]);
            $tablesWithData[$upper] = $match[1];
            $captureUpper = isset($keepMap[$upper]) ? $upper : null;
            if ($captureUpper !== null) {
                if (!isset($sections[$captureUpper])) {
                    $sections[$captureUpper] = ['table' => $keepMap[$captureUpper], 'lines' => []];
                }
                $sections[$captureUpper]['lines'][] = $rawLine;
            }
            $lastIndex = count($blankLines) - 1;
            if ($lastIndex >= 0 && trim($blankLines[$lastIndex]) === '--') {
                array_pop($blankLines);
            }
            $droppingData = true;
            continue;
        }

        if (preg_match($tableSectionHeader, $rawLine, $match) === 1) {
            $upper = strtoupper($match[1]);
            $captureUpper = isset($keepMap[$upper]) ? $upper : null;
            if ($captureUpper !== null) {
                if (!isset($sections[$captureUpper])) {
                    $sections[$captureUpper] = ['table' => $keepMap[$captureUpper], 'lines' => []];
                }
                $sections[$captureUpper]['lines'][] = $rawLine;
            }
            $blankLines[] = $blankLine;
            continue;
        }

        if (preg_match($globalBoundary, $rawLine) === 1) {
            $captureUpper = null;
            $blankLines[] = $blankLine;
            continue;
        }

        if (preg_match('/^CREATE TABLE `([^`]+)`/', $rawLine, $match) === 1) {
            $tablesFound[strtoupper($match[1])] = $match[1];
        }

        if ($captureUpper !== null) {
            $sections[$captureUpper]['lines'][] = $rawLine;
        }

        $blankLines[] = $blankLine;
    }

    foreach ($sections as $upper => $section) {
        while ($section['lines'] !== []) {
            $tail = trim((string) end($section['lines']));
            if ($tail !== '' && $tail !== '--') {
                break;
            }
            array_pop($section['lines']);
        }
        $sections[$upper]['lines'] = $section['lines'];
    }

    $blankFile = $outputDir . DIRECTORY_SEPARATOR . 'blank_database.sql';
    if (@file_put_contents($blankFile, implode("\n", $blankLines) . "\n") === false) {
        $log .= "[ERROR] No se pudo escribir blank_database.sql.\n";
        return null;
    }
    @chmod($blankFile, 0644);

    $blankSha = @hash_file('sha256', $blankFile);
    if (!is_string($blankSha)) {
        $log .= "[ERROR] No se pudo calcular SHA256 de blank_database.sql.\n";
        return null;
    }

    $tablesDir = $outputDir . DIRECTORY_SEPARATOR . 'tablas';
    if (!is_dir($tablesDir)) {
        if (!@mkdir($tablesDir, 0777, true) && !is_dir($tablesDir)) {
            $log .= "[ERROR] No se pudo crear el directorio de tablas.\n";
            return null;
        }
        @chmod($tablesDir, 0777);
    } elseif (is_link($tablesDir) || !is_writable($tablesDir)) {
        $log .= "[ERROR] El directorio de tablas no es escribible.\n";
        return null;
    }

    $generatedAt = gmdate('c');
    $inputName = basename($inputFile);
    $tableFiles = [];

    foreach (CRM_CMD_KEEP_TABLES as $table) {
        $upper = strtoupper($table);
        if (!isset($sections[$upper]) || $sections[$upper]['lines'] === []) {
            $tableFiles[$upper] = [
                'table' => $table,
                'file' => null,
                'relative' => null,
                'bytes' => 0,
                'sha256' => null,
                'found' => false,
            ];
            $log .= "[AVISO] Tabla sin sección exportable en el dump: $table\n";
            continue;
        }

        $fileName = $table . '.sql';
        $path = $tablesDir . DIRECTORY_SEPARATOR . $fileName;
        $content = "-- Exportación individual de tabla `$table` — CRM\n"
            . "-- Generado: $generatedAt\n"
            . "-- Origen: $inputName\n"
            . "SET FOREIGN_KEY_CHECKS=0;\n\n"
            . implode("\n", $sections[$upper]['lines'])
            . "\n\nSET FOREIGN_KEY_CHECKS=1;\n";

        if (@file_put_contents($path, $content) === false) {
            $log .= "[ERROR] No se pudo escribir tablas/$fileName.\n";
            return null;
        }
        @chmod($path, 0644);

        $sha = @hash_file('sha256', $path);
        $size = @filesize($path);
        $tableFiles[$upper] = [
            'table' => $table,
            'file' => $path,
            'relative' => 'tablas/' . $fileName,
            'bytes' => is_int($size) ? $size : 0,
            'sha256' => is_string($sha) ? $sha : null,
            'found' => true,
        ];

        $log .= "Tabla exportada: $table -> tablas/$fileName"
            . (is_string($sha) ? " (SHA256 $sha)" : '') . "\n";
    }

    $log .= 'Tablas en el dump: ' . count($tablesFound) . "\n";
    $log .= "blank_database.sql generado solo con estructura (sin INSERT).\n";
    $log .= 'Tablas con datos descartados del dump (' . count($tablesWithData) . '): '
        . implode(', ', array_values($tablesWithData)) . "\n";

    $missing = [];
    foreach (CRM_CMD_KEEP_TABLES as $table) {
        if (!isset($tablesFound[strtoupper($table)])) {
            $missing[] = $table;
        }
    }
    if ($missing !== []) {
        $log .= '[AVISO] Tablas de la lista de exportación ausentes en el dump: '
            . implode(', ', $missing) . "\n";
    }

    $log .= "SHA256 blank_database.sql: $blankSha\n";

    return [
        'blank_file' => $blankFile,
        'blank_sha256' => $blankSha,
        'tables_total' => count($tablesFound),
        'tables_with_data' => array_values($tablesWithData),
        'table_files' => $tableFiles,
    ];
}

/**
 * Extrae las tuplas VALUES de una sentencia INSERT como arreglos de valores.
 */
function crm_cmd_parse_sql_values(string $valuesSql): array
{
    $rows = [];
    $length = strlen($valuesSql);
    $i = 0;

    while ($i < $length) {
        if ($valuesSql[$i] !== '(') {
            $i++;
            continue;
        }

        $i++;
        $row = [];

        while ($i < $length) {
            while ($i < $length && ctype_space($valuesSql[$i])) {
                $i++;
            }

            if ($i < $length && $valuesSql[$i] === "'") {
                $i++;
                $value = '';
                while ($i < $length) {
                    $character = $valuesSql[$i];
                    if ($character === '\\' && $i + 1 < $length) {
                        $value .= $valuesSql[$i + 1];
                        $i += 2;
                        continue;
                    }
                    if ($character === "'") {
                        if ($i + 1 < $length && $valuesSql[$i + 1] === "'") {
                            $value .= "'";
                            $i += 2;
                            continue;
                        }
                        $i++;
                        break;
                    }
                    $value .= $character;
                    $i++;
                }
                $row[] = $value;
            } else {
                $start = $i;
                $depth = 0;
                while ($i < $length) {
                    $character = $valuesSql[$i];
                    if ($character === '(') {
                        $depth++;
                    } elseif ($character === ')') {
                        if ($depth === 0) {
                            break;
                        }
                        $depth--;
                    } elseif ($character === ',' && $depth === 0) {
                        break;
                    }
                    $i++;
                }

                $raw = trim(substr($valuesSql, $start, $i - $start));
                $row[] = strtoupper($raw) === 'NULL' ? null : $raw;
            }

            while ($i < $length && ctype_space($valuesSql[$i])) {
                $i++;
            }

            if ($i < $length && $valuesSql[$i] === ',') {
                $i++;
                continue;
            }

            if ($i < $length && $valuesSql[$i] === ')') {
                $i++;
                break;
            }

            if ($i < $length) {
                $i++;
            }
        }

        $rows[] = $row;
    }

    return $rows;
}

/**
 * Obtiene database_version desde el propio dump (sin conexión a base).
 */
function crm_cmd_dump_version(string $inputFile): ?string
{
    $content = @file_get_contents($inputFile);
    if (!is_string($content)) {
        return null;
    }

    $marker = 'INSERT INTO `SYS_DATABASE_VERSIONS`';
    $markerLength = strlen($marker);
    $contentLength = strlen($content);
    $offset = 0;
    $lastVersion = null;

    while (($start = strpos($content, $marker, $offset)) !== false) {
        $i = $start + $markerLength;
        $inString = false;
        $escaped = false;
        $ended = false;

        while ($i < $contentLength) {
            $character = $content[$i];
            if ($inString) {
                if ($escaped) {
                    $escaped = false;
                } elseif ($character === '\\') {
                    $escaped = true;
                } elseif ($character === "'") {
                    if ($i + 1 < $contentLength && $content[$i + 1] === "'") {
                        $i += 2;
                        continue;
                    }
                    $inString = false;
                }
            } elseif ($character === "'") {
                $inString = true;
            } elseif ($character === ';') {
                $ended = true;
                break;
            }

            $i++;
        }

        $statement = substr($content, $start, ($ended ? $i + 1 : $contentLength) - $start);
        $offset = $ended ? $i + 1 : $contentLength;

        $versionIndex = 1;
        if (preg_match('/^\s*INSERT INTO `SYS_DATABASE_VERSIONS`\s*\(([^)]*)\)/i', $statement, $columnMatch) === 1) {
            $columns = array_map(
                static fn(string $column): string => strtoupper(trim($column, " \t\n\r\0\x0B`")),
                explode(',', $columnMatch[1])
            );

            $foundIndex = array_search('VERSION', $columns, true);
            if ($foundIndex !== false) {
                $versionIndex = (int) $foundIndex;
            }
        }

        $valuesPosition = stripos($statement, 'VALUES');
        if ($valuesPosition === false) {
            continue;
        }

        $rows = crm_cmd_parse_sql_values(substr($statement, $valuesPosition + 6));
        foreach ($rows as $row) {
            if (isset($row[$versionIndex]) && is_string($row[$versionIndex]) && $row[$versionIndex] !== '') {
                $lastVersion = $row[$versionIndex];
            }
        }
    }

    return $lastVersion;
}

function crm_cmd_zip(string $outputDir, array $files, string $zipFileName): ?string
{
    if (!class_exists('ZipArchive')) {
        fwrite(STDERR, "[AVISO] La extensión ZIP de PHP no está disponible; no se generó el ZIP.\n");
        return null;
    }

    $zipPath = $outputDir . DIRECTORY_SEPARATOR . $zipFileName;

    $zip = new ZipArchive();
    if ($zip->open($zipPath, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
        fwrite(STDERR, "[AVISO] No se pudo crear el ZIP de salida: $zipPath\n");
        return null;
    }

    foreach ($files as $name => $path) {
        if (is_string($path) && is_file($path) && is_readable($path)) {
            $zip->addFile($path, $name);
        }
    }

    if (!$zip->close()) {
        @unlink($zipPath);
        fwrite(STDERR, "[AVISO] No se pudo finalizar el ZIP de salida.\n");
        return null;
    }

    return $zipPath;
}

function crm_cmd_slug(string $name): string
{
    $name = trim($name);
    if ($name === '') {
        return 'dump';
    }

    $name = preg_replace('/[^a-zA-Z0-9._-]+/', '_', $name) ?? $name;
    $name = trim($name, '._-');
    return $name !== '' ? $name : 'dump';
}

function crm_cmd_ask_yes_no(string $prompt, bool $defaultNo = true): bool
{
    $suffix = $defaultNo ? ' (s/N): ' : ' (S/n): ';
    fwrite(STDOUT, $prompt . $suffix);

    $line = fgets(STDIN);
    if (!is_string($line)) {
        return false;
    }

    $ans = strtolower(trim($line));
    if ($ans === '') {
        return !$defaultNo;
    }

    return in_array($ans, ['s', 'si', 'sí', 'y', 'yes', '1'], true);
}

$argcLocal = (int) ($GLOBALS['argc'] ?? 0);
$argvLocal = (array) ($GLOBALS['argv'] ?? []);

if ($argcLocal > 1) {
    $arg1 = trim((string) ($argvLocal[1] ?? ''));
    if ($arg1 === '-h' || $arg1 === '--help') {
        crm_cmd_help();
        exit(0);
    }
    crm_cmd_help();
    crm_cmd_fail('El script no requiere argumentos (ejecuta sin parámetros).', 2);
}

$execDir = getcwd();
if ($execDir === false || !is_dir($execDir) || !is_writable($execDir)) {
    crm_cmd_fail('El directorio desde donde se ejecuta (getcwd) no es válido/escribible: ' . (string) $execDir);
}

$destDir = __DIR__ . DIRECTORY_SEPARATOR . '..' . DIRECTORY_SEPARATOR . 'instalador2' . DIRECTORY_SEPARATOR . 'releases' . DIRECTORY_SEPARATOR . '0.0.2';
$realDestDir = realpath($destDir);
if ($realDestDir === false || !is_dir($realDestDir) || !is_writable($realDestDir)) {
    crm_cmd_fail('El directorio destino no existe o no es escribible: ' . $destDir);
}

// Busca *.sql en el directorio de ejecución (case-insensitive aproximado).
$sqlFiles = [];
$it = @scandir($execDir);
if (is_array($it)) {
    foreach ($it as $entry) {
        $full = $execDir . DIRECTORY_SEPARATOR . $entry;
        if (!is_file($full) || !is_readable($full)) {
            continue;
        }
        $ext = strtolower(pathinfo($entry, PATHINFO_EXTENSION));
        if ($ext === 'sql') {
            $sqlFiles[] = $full;
        }
    }
}

sort($sqlFiles);

fwrite(STDOUT, "Exportador terminal — Base limpia CRM\n");
fwrite(STDOUT, "Directorio de ejecución (getcwd): $execDir\n");
fwrite(STDOUT, "Copia destino: $realDestDir\n\n");

if ($sqlFiles === []) {
    fwrite(STDOUT, "No se encontraron archivos *.sql en el directorio de ejecución.\n");
    exit(0);
}

fwrite(STDOUT, 'Dumps detectados (' . count($sqlFiles) . "):\n");
foreach ($sqlFiles as $idx => $fullPath) {
    $n = $idx + 1;
    fwrite(STDOUT, '  ' . $n . ') ' . basename($fullPath) . "\n");
}

// Directorio base de salida (por dump, creamos subcarpeta con run_id).
$dataBaseDir = __DIR__ . DIRECTORY_SEPARATOR . 'data';
if (!is_dir($dataBaseDir)) {
    if (!@mkdir($dataBaseDir, 0777, true) && !is_dir($dataBaseDir)) {
        crm_cmd_fail('No se pudo crear el directorio base de salida: ' . $dataBaseDir);
    }
    @chmod($dataBaseDir, 0777);
}
if (!is_writable($dataBaseDir)) {
    crm_cmd_fail('El directorio base de salida no es escribible: ' . $dataBaseDir);
}

$zipArg = $execDir; // dejamos ZIP en el directorio de ejecución como antes (pero con nombre único)
$processed = 0;
$copiedZips = [];

foreach ($sqlFiles as $fullPath) {
    $realInput = realpath($fullPath);
    if ($realInput === false) {
        fwrite(STDERR, '[AVISO] No se pudo resolver path real: ' . $fullPath . "\n");
        continue;
    }

    $base = basename($realInput);
    $baseNoExt = pathinfo($base, PATHINFO_FILENAME);

    $doProcess = crm_cmd_ask_yes_no('Procesar dump: ' . $baseNoExt, true);
    if (!$doProcess) {
        fwrite(STDOUT, "  -> Saltado: $base\n\n");
        continue;
    }

    $runId = date('Ymd_His') . '_' . bin2hex(random_bytes(3));
    $runOutDir = $dataBaseDir . DIRECTORY_SEPARATOR . crm_cmd_slug($baseNoExt) . '_' . $runId;

    if (!@mkdir($runOutDir, 0777, true) && !is_dir($runOutDir)) {
        fwrite(STDERR, "[ERROR] No se pudo crear el directorio de salida del run: $runOutDir\n");
        continue;
    }
    @chmod($runOutDir, 0777);

    $log = '[' . date('c') . "] Inicio de exportación de base limpia (CLI).\n";
    $log .= "Entrada: $realInput\n";
    $log .= "Salida: $runOutDir\n";
    $log .= "ZIP: $zipArg\n\n";

    fwrite(STDOUT, "\n=== Procesando: $base ===\n");
    fwrite(STDOUT, "Salida (run): $runOutDir\n");

    // 1) Exporta blank_database + tablas
    $stats = crm_cmd_export_dump($realInput, $runOutDir, $log);
    if ($stats === null) {
        fwrite(STDERR, $log);
        fwrite(STDERR, "[ERROR] Falló el export en: $base\n");
        continue;
    }

    // 2) database_version + database_manifest.json
    $databaseVersion = crm_cmd_dump_version($realInput);
    if ($databaseVersion === null) {
        $databaseVersion = 'unknown';
        $log .= "[AVISO] No se pudo determinar database_version desde el dump.\n";
    }
    $log .= "database_version: $databaseVersion\n";

    $manifestFile = $runOutDir . DIRECTORY_SEPARATOR . 'database_manifest.json';
    $manifest = [
        'format' => 'CRM_DATABASE_MANIFEST_V1',
        'database_version' => $databaseVersion,
        'generated_at' => date('c'),
        'blank_sql_sha256' => $stats['blank_sha256'],
    ];

    $manifestJson = json_encode($manifest, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
    if (!is_string($manifestJson)) {
        fwrite(STDERR, "[ERROR] No se pudo serializar database_manifest.json para: $base\n");
        continue;
    }

    if (@file_put_contents($manifestFile, $manifestJson . "\n") === false) {
        fwrite(STDERR, "[ERROR] No se pudo escribir database_manifest.json para: $base\n");
        continue;
    }
    @chmod($manifestFile, 0644);

    $log .= "Manifiesto: $manifestFile\n";
    $log .= '[' . date('c') . "] Exportación finalizada correctamente.\n";

    // 3) Log final
    $logFile = $runOutDir . DIRECTORY_SEPARATOR . 'export_blank_keep_data.log';
    if (@file_put_contents($logFile, $log) === false) {
        fwrite(STDERR, "[ERROR] No se pudo escribir export_blank_keep_data.log para: $base\n");
        continue;
    }
    @chmod($logFile, 0644);

    // 4) Armar ZIP
    foreach ($stats['table_files'] as $entry) {
        if (($entry['found'] ?? false) === true) {
            fwrite(
                STDOUT,
                '  Tabla exportada: ' . $entry['table']
                . ' -> ' . $entry['relative']
                . ' (' . number_format((int) $entry['bytes']) . " bytes)\n"
            );
        } else {
            fwrite(STDOUT, '  [AVISO] Tabla ausente en el dump: ' . $entry['table'] . "\n");
        }
    }

    $zipFiles = [
        'blank_database.sql' => $stats['blank_file'],
        'database_manifest.json' => $manifestFile,
        'export_blank_keep_data.log' => $logFile,
    ];

    foreach ($stats['table_files'] as $entry) {
        if (($entry['found'] ?? false) === true && is_string($entry['relative'] ?? null)) {
            $zipFiles[$entry['relative']] = $entry['file'];
        }
    }

    $zipFileName = 'blank_data_export_'
        . crm_cmd_slug($baseNoExt)
        . '_' . $runId
        . '.zip';

    $zipPath = crm_cmd_zip($zipArg, $zipFiles, $zipFileName);

    fwrite(STDOUT, 'Tablas en el dump: ' . $stats['tables_total'] . "\n");
    fwrite(STDOUT, 'SHA256 blank_database.sql: ' . $stats['blank_sha256'] . "\n");
    fwrite(STDOUT, "database_version: $databaseVersion\n");
    fwrite(STDOUT, "Manifiesto: $manifestFile\n");
    fwrite(STDOUT, "Log: $logFile\n");
    fwrite(STDOUT, 'ZIP: ' . ($zipPath ?? '(no generado)') . "\n");

    if (!is_string($zipPath) || !is_file($zipPath)) {
        fwrite(STDERR, "[AVISO] No se generó ZIP para: $base\n\n");
        continue;
    }

    // 5) Copiar ZIP al destino
    $destZipPath = $realDestDir . DIRECTORY_SEPARATOR . basename($zipPath);
    if (!@copy($zipPath, $destZipPath)) {
        fwrite(STDERR, "[ERROR] No se pudo copiar el ZIP al destino: $destZipPath\n");
        continue;
    }
    @chmod($destZipPath, 0644);

    $processed++;
    $copiedZips[] = $destZipPath;

    fwrite(STDOUT, "-> Copiado OK: $destZipPath\n\n");
}

fwrite(STDOUT, "Proceso finalizado. Dumps procesados: $processed\n");
if ($copiedZips !== []) {
    fwrite(STDOUT, "ZIP copiados:\n");
    foreach ($copiedZips as $zp) {
        fwrite(STDOUT, '  - ' . $zp . "\n");
    }
}
