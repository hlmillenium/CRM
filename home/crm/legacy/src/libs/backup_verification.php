<?php
declare(strict_types=1);

/**
 * Verificación anual de copias de seguridad para administradores.
 *
 * La fecha de negocio se interpreta en la zona horaria oficial del CRM.
 * La consulta siempre queda acotada por CONFIG_ID y BRANCH_ID.
 */

const CRM_BACKUP_CONFIG_ID = 'LAST_BACKUP_DATE';
const CRM_BACKUP_TIMEZONE = 'America/Argentina/Buenos_Aires';

function crm_backup_timezone(): DateTimeZone
{
    return new DateTimeZone(CRM_BACKUP_TIMEZONE);
}

function crm_backup_pdo(): PDO
{
    $dsn = 'mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME . ';charset=utf8mb4';

    return new PDO($dsn, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}

/** Devuelve la fecha guardada para la sucursal o null si aún no existe. */
function crm_backup_last_date(PDO $pdo, int $branchId): ?string
{
    $statement = $pdo->prepare(
        'SELECT CONTENT FROM SYS_CONFIG '
        . 'WHERE CONFIG_ID = :config_id AND BRANCH_ID = :branch_id LIMIT 1'
    );
    $statement->execute([
        'config_id' => CRM_BACKUP_CONFIG_ID,
        'branch_id' => $branchId,
    ]);
    $value = $statement->fetchColumn();

    return is_string($value) && trim($value) !== '' ? trim($value) : null;
}

/**
 * Indica si la verificación debe bloquear el flujo administrativo.
 * Enero y febrero quedan expresamente excluidos.
 */
function crm_backup_requires_action(?string $storedDate, ?DateTimeImmutable $now = null): bool
{
    $now ??= new DateTimeImmutable('now', crm_backup_timezone());

    if ((int) $now->format('n') < 3) {
        return false;
    }

    if ($storedDate === null) {
        return true;
    }

    try {
        $backupDate = new DateTimeImmutable($storedDate, crm_backup_timezone());
    } catch (Throwable) {
        return true;
    }

    return (int) $backupDate->format('Y') < (int) $now->format('Y');
}

/** Registra el momento de una copia confirmada usando la zona horaria del CRM. */
function crm_backup_mark_completed(PDO $pdo, int $branchId, ?DateTimeImmutable $now = null): void
{
    $now ??= new DateTimeImmutable('now', crm_backup_timezone());
    $content = $now->format('Y-m-d H:i:s');

    $startedTransaction = false;
    try {
        if (!$pdo->inTransaction()) {
            $pdo->beginTransaction();
            $startedTransaction = true;
        }

        $existing = $pdo->prepare(
            'SELECT CONFIG_ID FROM SYS_CONFIG '
            . 'WHERE CONFIG_ID = :config_id AND BRANCH_ID = :branch_id '
            . 'FOR UPDATE'
        );
        $existing->execute([
            'config_id' => CRM_BACKUP_CONFIG_ID,
            'branch_id' => $branchId,
        ]);

        $rowExists = $existing->fetchColumn() !== false;
        if ($rowExists) {
            $statement = $pdo->prepare(
                'UPDATE SYS_CONFIG SET CONTENT = :content '
                . 'WHERE CONFIG_ID = :config_id AND BRANCH_ID = :branch_id'
            );
        } else {
            $statement = $pdo->prepare(
                'INSERT INTO SYS_CONFIG (CONFIG_ID, CONTENT, BRANCH_ID, NOTES) '
                . 'VALUES (:config_id, :content, :branch_id, :notes)'
            );
        }

        $parameters = [
            'content' => $content,
            'config_id' => CRM_BACKUP_CONFIG_ID,
            'branch_id' => $branchId,
        ];
        if (!$rowExists) {
            $parameters['notes'] = 'Última copia de seguridad confirmada por un administrador';
        }
        $statement->execute($parameters);

        if ($startedTransaction) {
            $pdo->commit();
        }
    } catch (Throwable $exception) {
        if ($startedTransaction && $pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $exception;
    }
}
