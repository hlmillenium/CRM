<?php
declare(strict_types=1);

require_once dirname(__DIR__, 3) . '/config/config.php';
require_once APP_ROOT . '/config/session.php';
require_once APP_ROOT . '/config/credenciales_mysql.php';
require_once APP_ROOT . '/libs/auth.php';
require_once APP_ROOT . '/libs/authorization.php';

crm_session_start();
crm_require_authenticated();

$privileges = is_array($_SESSION['PRIVILEGES'] ?? null) ? $_SESSION['PRIVILEGES'] : [];
if (($privileges['ROLE'] ?? '') !== 'GLOBAL_ADMIN') {
    http_response_code(403);
    exit('No tiene permisos para cambiar el CRM de una sucursal.');
}
crm_require_permission('GLO_BRANCHS', 'UPDATE');

function change_entity_escape(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}

function change_entity_csrf(): string
{
    $_SESSION['csrf_token'] ??= bin2hex(random_bytes(32));
    return (string) $_SESSION['csrf_token'];
}

function change_entity_validate_csrf(): void
{
    $expected = (string) ($_SESSION['csrf_token'] ?? '');
    $received = (string) ($_POST['csrf_token'] ?? '');
    if ($expected === '' || $received === '' || !hash_equals($expected, $received)) {
        throw new InvalidArgumentException('El formulario venció. Recargue la página e intente nuevamente.');
    }
}

function change_entity_branch_id(string $value): int
{
    $branchId = filter_var(trim($value), FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    if ($branchId === false) {
        throw new InvalidArgumentException('La sucursal seleccionada no es válida.');
    }
    return (int) $branchId;
}

function change_entity_value(string $value): string
{
    if (!in_array($value, ['1', '2'], true)) {
        throw new InvalidArgumentException('El proyecto seleccionado no es válido.');
    }
    return $value;
}

function change_entity_pdo(): PDO
{
    return new PDO(
        'mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME . ';charset=utf8mb4',
        DB_USER,
        DB_PASS,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );
}

$branches = [];
$errorMessage = '';
$successMessage = (string) ($_SESSION['change_entity_flash'] ?? '');
unset($_SESSION['change_entity_flash']);

try {
    $pdo = change_entity_pdo();

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        change_entity_validate_csrf();
        $branchId = change_entity_branch_id((string) ($_POST['branch_id'] ?? ''));
        $entity = change_entity_value((string) ($_POST['bch_crm'] ?? ''));
        if ((string) ($_POST['confirm_change'] ?? '') !== '1') {
            throw new InvalidArgumentException('Debe confirmar que el cambio modifica el CRM y la función de la sucursal.');
        }

        $branchStatement = $pdo->prepare(
            'SELECT BRANCH_ID, BCH_NAME, BCH_CRM FROM GLO_BRANCHS WHERE BRANCH_ID = :branch_id LIMIT 1'
        );
        $branchStatement->execute(['branch_id' => $branchId]);
        $branch = $branchStatement->fetch();
        if (!is_array($branch)) {
            throw new InvalidArgumentException('La sucursal seleccionada no existe.');
        }

        $oldEntity = (string) ($branch['BCH_CRM'] ?? '');
        if ($oldEntity === $entity) {
            throw new InvalidArgumentException('La sucursal ya pertenece al proyecto seleccionado.');
        }

        $entityNames = ['1' => 'CRM Ventas', '2' => 'CRM Servicio'];
        $pdo->beginTransaction();
        try {
            $update = $pdo->prepare(
                'UPDATE GLO_BRANCHS SET BCH_CRM = :bch_crm WHERE BRANCH_ID = :branch_id'
            );
            $update->execute(['bch_crm' => $entity, 'branch_id' => $branchId]);

            $audit = $pdo->prepare(
                'INSERT INTO SYS_AUDIT_LOGS
                    (BRANCH_ID, AUDIT_APP, AUDIT_ACTION, AUDIT_TYPE, AUDIT_TABLE, AUDIT_USER, AUDIT_INFO, AUDIT_RESULT)
                 VALUES (:branch_id, :audit_app, :action, :type, :table_name, :user_name, :info, :result)'
            );
            $audit->execute([
                'branch_id' => $branchId,
                'audit_app' => 'SERVICE',
                'action' => 'CHANGE_CRM',
                'type' => 'CONFIG',
                'table_name' => 'GLO_BRANCHS',
                'user_name' => (string) ($_SESSION['login_id'] ?? $_SESSION['usuario_valido'] ?? 'GLOBAL_ADMIN'),
                'info' => 'Sucursal movida de ' . ($entityNames[$oldEntity] ?? 'CRM anterior') . ' a ' . $entityNames[$entity] . '.',
                'result' => 'SUCCESS',
            ]);
            $pdo->commit();
        } catch (Throwable $exception) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            throw $exception;
        }

        $_SESSION['change_entity_flash'] = 'La entidad de la sucursal fue modificada. El cambio se aplicará a partir del próximo inicio de sesión de los usuarios afectados.';
        header('Location: ' . BASE_URL . '/modules/sys/branches/change_entity.php');
        exit;
    }

    $branches = $pdo->query(
        'SELECT BRANCH_ID, BCH_NAME, BCH_CRM, BCH_DISABLED FROM GLO_BRANCHS ORDER BY BRANCH_ID ASC'
    )->fetchAll();
} catch (InvalidArgumentException $exception) {
    $errorMessage = $exception->getMessage();
} catch (Throwable $exception) {
    error_log('CRM change entity operation failed.');
    $errorMessage = 'No fue posible completar el cambio solicitado.';
}

$csrfToken = change_entity_csrf();
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cambiar CRM de la sucursal | CRM Servicio</title>
    <link rel="stylesheet" href="<?= change_entity_escape(BASE_URL . '/global.css') ?>">
</head>
<body>
<div class="app-shell">
    <?php require APP_ROOT . '/menu.php'; ?>
    <main class="content-area">
        <section class="content-panel">
            <div class="users-page">
                <section class="users-card">
                    <h1>Cambiar CRM de la sucursal</h1>
                    <p class="notice notice--warning">Advertencia: mover una sucursal cambia el CRM asociado y su función dentro de la organización. Las sesiones activas no se modifican; el cambio se aplicará desde los próximos inicios de sesión.</p>
                    <?php if ($successMessage !== ''): ?><p class="notice notice--success" role="status"><?= change_entity_escape($successMessage) ?></p><?php endif; ?>
                    <?php if ($errorMessage !== ''): ?><p class="notice notice--error" role="alert"><?= change_entity_escape($errorMessage) ?></p><?php endif; ?>
                    <form method="post" action="<?= change_entity_escape(BASE_URL . '/modules/sys/branches/change_entity.php') ?>" autocomplete="off">
                        <input type="hidden" name="csrf_token" value="<?= change_entity_escape($csrfToken) ?>">
                        <div class="field">
                            <label for="branch_id">Sucursal</label>
                            <select id="branch_id" name="branch_id" required>
                                <option value="">Seleccione una sucursal</option>
                                <?php foreach ($branches as $branch): ?>
                                    <option value="<?= change_entity_escape((string) $branch['BRANCH_ID']) ?>">
                                        <?= change_entity_escape((string) $branch['BRANCH_ID'] . ' - ' . (string) $branch['BCH_NAME'] . ' - ' . ((string) $branch['BCH_CRM'] === '1' ? 'CRM Ventas' : 'CRM Servicio') . ((string) $branch['BCH_DISABLED'] === '1' ? ' - Deshabilitada' : '')) ?>
                                    </option>
                                <?php endforeach; ?>
                            </select>
                        </div>
                        <div class="field">
                            <label for="bch_crm">Nuevo CRM</label>
                            <select id="bch_crm" name="bch_crm" required>
                                <option value="">Seleccione el proyecto</option>
                                <option value="1">CRM Ventas</option>
                                <option value="2">CRM Servicio</option>
                            </select>
                        </div>
                        <label class="field"><input type="checkbox" name="confirm_change" value="1" required> Confirmo que este cambio modifica el CRM y la función de la sucursal dentro de la organización.</label>
                        <div class="actions"><button class="button button--danger" type="submit">Cambiar CRM de la sucursal</button></div>
                    </form>
                </section>
            </div>
        </section>
    </main>
</div>
</body>
</html>
