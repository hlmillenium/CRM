<?php
declare(strict_types=1);

require_once __DIR__ . '/config/config.php';
require_once APP_ROOT . '/config/session.php';
require_once APP_ROOT . '/config/credenciales_mysql.php';
require_once APP_ROOT . '/libs/auth.php';
require_once APP_ROOT . '/libs/backup_verification.php';

crm_session_start();
crm_require_authenticated();

$backupRequired = false;
$backupError = '';
$backupSuccess = '';

$sessionPrivileges = is_array($_SESSION['PRIVILEGES'] ?? null) ? $_SESSION['PRIVILEGES'] : [];
if (crm_auth_is_administrator($sessionPrivileges)) {
    try {
        $branchId = filter_var($_SESSION['BRANCH_ID'] ?? 1, FILTER_VALIDATE_INT);
        if ($branchId === false || $branchId < 0) {
            throw new RuntimeException('La sucursal de sesión no es válida.');
        }

        // La vista consolidada no es una sucursal persistente. La verificación
        // global de backups queda pendiente de la implementación GLOBAL_BACKUP.
        if ($branchId === 0) {
            $backupRequired = false;
        } else {
            $backupPdo = crm_backup_pdo();

            if ($_SERVER['REQUEST_METHOD'] === 'POST'
                && ($_POST['backup_action'] ?? '') === 'confirm') {
                $expectedToken = (string) ($_SESSION['csrf_token'] ?? '');
                $receivedToken = (string) ($_POST['csrf_token'] ?? '');
                if ($expectedToken === '' || $receivedToken === ''
                    || !hash_equals($expectedToken, $receivedToken)) {
                    throw new InvalidArgumentException('El formulario de backup venció.');
                }

                // Este punto debe ejecutarse después de que el proceso de backup real
                // haya informado éxito. En esta versión, el administrador confirma
                // explícitamente la realización de la copia.
                crm_backup_mark_completed($backupPdo, $branchId);
                $backupSuccess = 'La fecha de la copia de seguridad fue actualizada correctamente.';
            }

            $backupRequired = crm_backup_requires_action(
                crm_backup_last_date($backupPdo, $branchId)
            );
        }
    } catch (Throwable $exception) {
        error_log('Error en verificación de backup del CRM: ' . $exception->getMessage());
        $backupError = 'No fue posible verificar la copia de seguridad. Código: BACKUP-CHECK-001.';
        $backupRequired = true;
    }
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CRM Servicios</title>
    <link rel="stylesheet" href="<?= htmlspecialchars(BASE_URL . '/global.css', ENT_QUOTES, 'UTF-8') ?>">
</head>
<body>
<div class="app-shell">
    <?php require APP_ROOT . '/menu.php'; ?>
    <main class="content-area">
        <section class="content-panel" aria-label="Área de contenido">
            <?php if ($backupRequired): ?>
                <h2 class="content-panel__title">Copia de seguridad requerida</h2>
                <p class="content-panel__message">
                    Antes de continuar, realice la copia de seguridad anual y confirme que finalizó correctamente.
                </p>
                <?php if ($backupError !== ''): ?>
                    <p class="notice notice--error" role="alert">
                        <?= htmlspecialchars($backupError, ENT_QUOTES, 'UTF-8') ?>
                    </p>
                <?php endif; ?>
                <form method="post" action="<?= htmlspecialchars(BASE_URL . '/dashboard.php', ENT_QUOTES, 'UTF-8') ?>">
                    <input type="hidden" name="csrf_token" value="<?= htmlspecialchars((string) $_SESSION['csrf_token'], ENT_QUOTES, 'UTF-8') ?>">
                    <input type="hidden" name="backup_action" value="confirm">
                    <button class="button" type="submit">Confirmar backup realizado</button>
                </form>
            <?php else: ?>
                <h2 class="content-panel__title">Bienvenido</h2>
                <?php if ($backupSuccess !== ''): ?>
                    <p class="notice notice--success" role="status">
                        <?= htmlspecialchars($backupSuccess, ENT_QUOTES, 'UTF-8') ?>
                    </p>
                <?php endif; ?>
                <p class="content-panel__message">Seleccione una opción del menú para continuar.</p>
            <?php endif; ?>
        </section>
    </main>
</div>
</body>
</html>
