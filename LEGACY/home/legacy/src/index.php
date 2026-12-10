<?php
declare(strict_types=1);

require_once __DIR__ . '/config/config.php';
require_once APP_ROOT . '/config/session.php';
require_once APP_ROOT . '/config/credenciales_mysql.php';
require_once APP_ROOT . '/libs/auth.php';

crm_session_start();

// Los usuarios autenticados no vuelven al formulario de inicio de sesión.
if (!empty($_SESSION['usuario_valido']) && is_string($_SESSION['usuario_valido'])) {
    $lastActivity = $_SESSION['ultima_actividad'] ?? null;
    if (is_int($lastActivity) && (time() - $lastActivity) < 3600) {
        header('Location: ' . BASE_URL . '/dashboard.php');
        exit;
    }

    $_SESSION = [];
    session_regenerate_id(true);
}

/** Devuelve el valor escapado que puede insertarse con seguridad en HTML. */
function login_escape(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}


$loginError = '';
$loginUser = '';
$branchOptions = [];
$showBranchSelection = false;
$branchSelectionDefault = 0;

if (empty($_SESSION['login_csrf'])) {
    $_SESSION['login_csrf'] = bin2hex(random_bytes(32));
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $password = (string) ($_POST['password'] ?? '');
    $csrfToken = (string) ($_POST['csrf_token'] ?? '');

    if (!hash_equals((string) $_SESSION['login_csrf'], $csrfToken)) {
        $loginError = 'La sesión del formulario expiró. Recargue la página e intente nuevamente.';
    } elseif (($_POST['action'] ?? 'login') === 'select_branch') {
        $pendingUser = $_SESSION['pending_login_user'] ?? null;
        $branchId = filter_var($_POST['branch_id'] ?? null, FILTER_VALIDATE_INT);
        if (!is_array($pendingUser) || $branchId === false || $branchId < 0) {
            $loginError = 'La selección de sucursal expiró. Inicie sesión nuevamente.';
        } else {
            try {
                crm_auth_set_session($pendingUser, (int) $branchId);
                unset($_SESSION['pending_login_user']);
                $pdo = crm_auth_pdo();
                $logStatement = $pdo->prepare(
                    'INSERT INTO SYS_AUDIT_LOGS '
                    . '(BRANCH_ID, AUDIT_APP, AUDIT_ACTION, AUDIT_TYPE, AUDIT_TABLE, AUDIT_USER, AUDIT_INFO, AUDIT_RESULT) '
                    . 'VALUES (:branch_id, :audit_app, :action, :type, :table_name, :user_name, :info, :result)'
                );
                $logStatement->execute([
                    'branch_id' => (int) $_SESSION['AUDIT_BRANCH_ID'],
                    'audit_app' => 'SERVICE', 'action' => 'LOGIN_SUCCESS', 'type' => 'AUTH', 'table_name' => 'SYS_USERS',
                    'user_name' => (string) $_SESSION['login_id'],
                    'info' => 'Ingreso del usuario al sistema',
                    'result' => 'SUCCESS',
                ]);
                header('Location: ' . BASE_URL . '/dashboard.php');
                exit;
            } catch (Throwable $exception) {
                error_log('CRM login branch selection failure.');
                $loginError = 'No fue posible seleccionar la sucursal. Intente nuevamente.';
            }
        }
        $branchOptions = is_array($pendingUser['ALLOWED_BRANCHES'] ?? null)
            ? $pendingUser['ALLOWED_BRANCHES'] : [];
        if (is_array($pendingUser)
            && (($pendingUser['PRIVILEGES_DECODED']['SCOPE'] ?? '') === 'GLOBAL')) {
            array_unshift($branchOptions, [
                'BRANCH_ID' => 0,
                'BCH_NAME' => 'Información Consolidada de ' . CRM_AUTH_ENTITY_NAME,
                'BCH_CRM' => CRM_AUTH_ENTITY,
            ]);
        }
        $branchSelectionDefault = (int) ($pendingUser['DEFAULT_BRANCH_ID'] ?? 0);
        $showBranchSelection = is_array($pendingUser) && count($branchOptions) > 0;
    } else {
        $loginUser = trim((string) ($_POST['login_id'] ?? ''));

        if (!preg_match('/\A[A-Za-z0-9]{8,32}\z/', $loginUser)
        || $password === '' || strlen($password) > 1024) {
            $loginError = 'Usuario o clave incorrectos.';
        } else {
        try {
            $pdo = crm_auth_pdo();
            $user = crm_authenticate($pdo, $loginUser, $password);
            $branchOptions = $user['ALLOWED_BRANCHES'];
            $defaultBranchId = (int) ($user['BRANCH_ID'] ?? 0);
            $defaultIsAllowed = false;
            foreach ($branchOptions as $branchOption) {
                if ((int) ($branchOption['BRANCH_ID'] ?? 0) === $defaultBranchId) {
                    $defaultIsAllowed = true;
                    break;
                }
            }
            if (($user['PRIVILEGES_DECODED']['SCOPE'] ?? '') === 'GLOBAL') {
                if (count($branchOptions) === 0) {
                    $loginError = 'No puede ingresar a ninguna sucursal del sistema. Por favor, comuníquese con su supervisor.';
                } else {
                    array_unshift($branchOptions, [
                        'BRANCH_ID' => 0,
                        'BCH_NAME' => 'Información Consolidada de ' . CRM_AUTH_ENTITY_NAME,
                        'BCH_CRM' => CRM_AUTH_ENTITY,
                    ]);
                    $branchSelectionDefault = $defaultIsAllowed ? $defaultBranchId : 0;
                    $_SESSION['pending_login_user'] = [
                        'USERS_ID' => $user['USERS_ID'],
                        'LOGIN_ID' => $user['LOGIN_ID'],
                        'NAME' => $user['NAME'],
                        'BRANCH_ID' => $user['BRANCH_ID'],
                        'PRIVILEGES_DECODED' => $user['PRIVILEGES_DECODED'],
                        'ALLOWED_BRANCHES' => $user['ALLOWED_BRANCHES'],
                        'DEFAULT_BRANCH_ID' => $branchSelectionDefault,
                    ];
                    $showBranchSelection = true;
                }
            } elseif (count($branchOptions) === 1) {
                crm_auth_set_session($user, (int) $branchOptions[0]['BRANCH_ID']);
                $logStatement = $pdo->prepare(
                    'INSERT INTO SYS_AUDIT_LOGS '
                    . '(BRANCH_ID, AUDIT_APP, AUDIT_ACTION, AUDIT_TYPE, AUDIT_TABLE, AUDIT_USER, AUDIT_INFO, AUDIT_RESULT) '
                    . 'VALUES (:branch_id, :audit_app, :action, :type, :table_name, :user_name, :info, :result)'
                );
                $logStatement->execute([
                    'branch_id' => (int) $_SESSION['AUDIT_BRANCH_ID'],
                    'audit_app' => 'SERVICE', 'action' => 'LOGIN_SUCCESS', 'type' => 'AUTH', 'table_name' => 'SYS_USERS',
                    'user_name' => (string) $user['LOGIN_ID'], 'info' => 'Ingreso del usuario al sistema',
                    'result' => 'SUCCESS',
                ]);
                header('Location: ' . BASE_URL . '/dashboard.php');
                exit;
            } elseif (count($branchOptions) > 1) {
                $_SESSION['pending_login_user'] = [
                    'USERS_ID' => $user['USERS_ID'],
                    'LOGIN_ID' => $user['LOGIN_ID'],
                    'NAME' => $user['NAME'],
                    'BRANCH_ID' => $user['BRANCH_ID'],
                    'PRIVILEGES_DECODED' => $user['PRIVILEGES_DECODED'],
                    'ALLOWED_BRANCHES' => $user['ALLOWED_BRANCHES'],
                    'DEFAULT_BRANCH_ID' => $defaultIsAllowed ? $defaultBranchId : (int) $branchOptions[0]['BRANCH_ID'],
                ];
                $branchSelectionDefault = (int) $_SESSION['pending_login_user']['DEFAULT_BRANCH_ID'];
                $showBranchSelection = true;
            } elseif (count($branchOptions) === 0) {
                $loginError = 'No puede ingresar a ninguna sucursal del sistema. Por favor, comuníquese con su supervisor.';
            }
        } catch (Throwable $exception) {
            error_log('CRM login failure.');
            $loginError = $exception instanceof InvalidArgumentException
                ? 'Usuario o clave incorrectos.'
                : 'No fue posible iniciar sesión. Intente nuevamente más tarde.';
        }
    }
}
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Acceso | CRM Servicios</title>
    <link rel="stylesheet" href="<?= login_escape(BASE_URL . '/global.css') ?>">
</head>
<body>
<main class="login-page">
    <section class="login-card" aria-labelledby="login-title">
        <h1 id="login-title">CRM SERVICIOS</h1>
        <h2>Iniciar sesión</h2>
        <?php if ($loginError !== ''): ?>
            <p class="notice notice--error" role="alert"><?= login_escape($loginError) ?></p>
        <?php endif; ?>
        <?php if ($showBranchSelection): ?>
            <p>Seleccione la sucursal o la vista de <?= login_escape(CRM_AUTH_ENTITY_NAME) ?> con la que trabajará.</p>
            <form class="login-form" method="post" action="<?= login_escape(BASE_URL . '/index.php') ?>">
                <input type="hidden" name="action" value="select_branch">
                <input type="hidden" name="csrf_token" value="<?= login_escape((string) $_SESSION['login_csrf']) ?>">
                <div class="field">
                    <label for="branch_id">Sucursal</label>
                    <select id="branch_id" name="branch_id" required>
                        <option value="">Seleccione una sucursal</option>
                        <?php foreach ($branchOptions as $branch): ?>
                            <option value="<?= login_escape((string) $branch['BRANCH_ID']) ?>" <?= (int) $branch['BRANCH_ID'] === $branchSelectionDefault ? 'selected' : '' ?>>
                                <?= login_escape((string) $branch['BCH_NAME']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <button class="button" type="submit">Continuar</button>
            </form>
        <?php else: ?>
            <form class="login-form" method="post" action="<?= login_escape(BASE_URL . '/index.php') ?>" autocomplete="on">
                <input type="hidden" name="csrf_token" value="<?= login_escape((string) $_SESSION['login_csrf']) ?>">
                <div class="field">
                    <label for="login_id">Usuario</label>
                    <input id="login_id" name="login_id" maxlength="32" pattern="[A-Za-z0-9]{8,32}" required
                           autocomplete="username" value="<?= login_escape($loginUser) ?>">
                </div>
                <div class="field">
                    <label for="password">Clave</label>
                    <input id="password" name="password" type="password" maxlength="1024" required autocomplete="current-password">
                </div>
                <button class="button" type="submit">Ingresar</button>
            </form>
        <?php endif; ?>
    </section>
</main>
</body>
</html>
