<?php
declare(strict_types=1);

/**
 * Diagnóstico seguro y repetible de la instalación.
 * No ejecuta comandos del sistema ni modifica secretos o datos.
 */

function crm_installer_check(string $phase, string $code, bool $ok, string $message, string $action = ''): array
{
    return [
        'phase' => $phase,
        'code' => $code,
        'status' => $ok ? 'OK' : 'ERROR',
        'message' => $message,
        'action' => $action,
    ];
}

function crm_installer_verify_dependencies(): array
{
    $results = [];
    $requiredExtensions = ['pdo_mysql', 'openssl', 'json', 'mbstring'];
    foreach ($requiredExtensions as $extension) {
        $loaded = extension_loaded($extension);
        $results[] = crm_installer_check(
            'DEPENDENCIES',
            'INST-DEP-' . strtoupper(str_replace('_', '-', $extension)),
            $loaded,
            $loaded ? 'Extensión disponible.' : 'Falta una extensión PHP requerida.',
            $loaded ? '' : 'Habilite la extensión indicada y vuelva a verificar.'
        );
    }

    $autoload = dirname(__DIR__, 2) . '/vendor/autoload.php';
    $autoloadLoaded = is_file($autoload);
    if ($autoloadLoaded) {
        require_once $autoload;
    }
    $phpMailerLoaded = class_exists('PHPMailer\\PHPMailer\\PHPMailer');
    $results[] = crm_installer_check(
        'DEPENDENCIES',
        'INST-DEP-PHPMailer',
        $phpMailerLoaded,
        $phpMailerLoaded ? 'PHPMailer está disponible.' : 'PHPMailer no está disponible.',
        $phpMailerLoaded ? '' : 'Ejecute composer install --no-dev --optimize-autoloader y vuelva a verificar.'
    );

    $timezone = date_default_timezone_get() === 'America/Argentina/Buenos_Aires';
    $results[] = crm_installer_check(
        'ENVIRONMENT',
        'INST-TZ-001',
        $timezone,
        $timezone ? 'Zona horaria oficial configurada.' : 'La zona horaria oficial no está configurada.',
        $timezone ? '' : 'Configure America/Argentina/Buenos_Aires y vuelva a verificar.'
    );

    return $results;
}

function crm_installer_verify_database(PDO $pdo, int $branchId): array
{
    $results = [];
    $tables = ['GLO_BRANCHS', 'SYS_CONFIG', 'SYS_USERS', 'SYS_AUDIT_LOGS', 'SYS_ERRORLOG'];
    $placeholders = implode(',', array_fill(0, count($tables), '?'));
    $statement = $pdo->prepare(
        'SELECT TABLE_NAME FROM information_schema.TABLES '
        . "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ($placeholders)"
    );
    $statement->execute($tables);
    $found = array_fill_keys($statement->fetchAll(PDO::FETCH_COLUMN), true);
    foreach ($tables as $table) {
        $exists = isset($found[$table]);
        $results[] = crm_installer_check(
            'DATABASE',
            'INST-DB-' . $table,
            $exists,
            $exists ? 'Tabla disponible.' : 'Falta una tabla requerida.',
            $exists ? '' : 'Aplique el esquema y las migraciones desde el instalador.'
        );
    }

    $branch = $pdo->prepare('SELECT 1 FROM GLO_BRANCHS WHERE BRANCH_ID = :branch_id LIMIT 1');
    $branch->execute(['branch_id' => $branchId]);
    $branchExists = $branch->fetchColumn() !== false;
    $results[] = crm_installer_check(
        'BRANCH', 'INST-BRANCH-001', $branchExists,
        $branchExists ? 'Sucursal disponible.' : 'No existe la sucursal de instalación.',
        $branchExists ? '' : 'Cree o verifique la sucursal principal.'
    );

    $config = $pdo->prepare(
        'SELECT CONFIG_ID, CONTENT FROM SYS_CONFIG '
        . 'WHERE BRANCH_ID = :branch_id AND CONFIG_ID IN '
        . "('DEFAULT_PU_KEY_____1', 'DEFAULT_PU_IV______1', 'LAST_BACKUP_DATE')"
    );
    $config->execute(['branch_id' => $branchId]);
    $values = [];
    foreach ($config->fetchAll(PDO::FETCH_ASSOC) as $row) {
        $values[(string) $row['CONFIG_ID']] = (string) $row['CONTENT'];
    }
    foreach (['DEFAULT_PU_KEY_____1' => 32, 'DEFAULT_PU_IV______1' => 16] as $id => $length) {
        $valid = isset($values[$id]) && strlen(trim($values[$id])) >= $length;
        $results[] = crm_installer_check(
            'CRYPTO', 'INST-CRYPTO-' . substr($id, 0, 8), $valid,
            $valid ? 'Secreto criptográfico disponible.' : 'Falta o es inválido un secreto criptográfico.',
            $valid ? '' : 'Genere nuevamente la clave y el IV desde el instalador.'
        );
    }
    $lastBackupExists = array_key_exists('LAST_BACKUP_DATE', $values);
    $results[] = crm_installer_check(
        'BACKUP', 'INST-BACKUP-001', $lastBackupExists,
        $lastBackupExists ? 'LAST_BACKUP_DATE está configurado.' : 'Falta LAST_BACKUP_DATE.',
        $lastBackupExists ? '' : 'Cree LAST_BACKUP_DATE para la sucursal.'
    );

    return $results;
}

/** Ejecuta todas las comprobaciones y devuelve resultados sin datos sensibles. */
function crm_installer_verify_all(?PDO $pdo = null, int $branchId = 1): array
{
    $results = crm_installer_verify_dependencies();
    if ($pdo === null) {
        $results[] = crm_installer_check(
            'DATABASE', 'INST-DB-CONNECTION', false,
            'No se pudo comprobar la conexión a la base de datos.',
            'Corrija las variables del entorno y vuelva a verificar.'
        );
        return $results;
    }
    try {
        return array_merge($results, crm_installer_verify_database($pdo, $branchId));
    } catch (Throwable $exception) {
        $results[] = crm_installer_check(
            'DATABASE', 'INST-DB-VERIFY', false,
            'La verificación de la base de datos no pudo completarse.',
            'Revise la conexión y el esquema; luego vuelva a verificar.'
        );
        return $results;
    }
}

/** Renderiza resultados seguros para el instalador web. */
function crm_installer_results_html(array $results, string $retryAction): string
{
    $html = '<section class="installer-results" aria-live="polite"><h2>Resultado de la verificación</h2><ul>';
    foreach ($results as $result) {
        $status = htmlspecialchars((string) $result['status'], ENT_QUOTES, 'UTF-8');
        $phase = htmlspecialchars((string) $result['phase'], ENT_QUOTES, 'UTF-8');
        $code = htmlspecialchars((string) $result['code'], ENT_QUOTES, 'UTF-8');
        $message = htmlspecialchars((string) $result['message'], ENT_QUOTES, 'UTF-8');
        $action = htmlspecialchars((string) $result['action'], ENT_QUOTES, 'UTF-8');
        $html .= '<li><strong>' . $status . '</strong> [' . $phase . '] ' . $code . ': ' . $message;
        if ($action !== '') {
            $html .= '<br><span>Acción recomendada: ' . $action . '</span>';
        }
        $html .= '</li>';
    }
    $html .= '</ul><form method="post" action="' . htmlspecialchars($retryAction, ENT_QUOTES, 'UTF-8') . '">'
        . '<button type="submit">Volver a verificar</button></form></section>';
    return $html;
}

