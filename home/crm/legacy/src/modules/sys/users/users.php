<?php
declare(strict_types=1);

/** ABM de usuarios alineado con SYS_USERS y PRIVILEGES. */
require_once dirname(__DIR__, 3) . '/config/config.php';
require_once APP_ROOT . '/config/session.php';
require_once APP_ROOT . '/config/credenciales_mysql.php';
require_once APP_ROOT . '/libs/auth.php';
require_once APP_ROOT . '/libs/authorization.php';
crm_session_start();
crm_require_authenticated();

$sessionPrivileges = is_array($_SESSION['PRIVILEGES'] ?? null) ? $_SESSION['PRIVILEGES'] : [];
$usersCanCreate = crm_menu_can($sessionPrivileges, 'SYS_USERS', 'CREATE');
$usersCanRead = crm_menu_can($sessionPrivileges, 'SYS_USERS', 'READ');
$usersCanUpdate = crm_menu_can($sessionPrivileges, 'SYS_USERS', 'UPDATE');
$usersCanDelete = crm_menu_can($sessionPrivileges, 'SYS_USERS', 'DELETE');
$usersCanList = crm_menu_can($sessionPrivileges, 'SYS_USERS', 'LIST');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $requestedAction = (string) ($_POST['action'] ?? '');
    $permissionAction = [
        'create' => 'CREATE',
        'update' => 'UPDATE',
        'delete' => 'DELETE',
    ][$requestedAction] ?? null;
    if ($permissionAction === null) {
        http_response_code(400);
        exit('La operación solicitada no es válida.');
    }
    crm_require_permission('SYS_USERS', $permissionAction);
} elseif (isset($_GET['edit'])) {
    crm_require_permission('SYS_USERS', 'READ');
} else {
    crm_require_permission('SYS_USERS', 'LIST');
}

const USERS_ROLES = ['GLOBAL_ADMIN', 'BRANCH_ADMIN', 'GLOBAL_USER', 'BRANCH_USER', 'GENERAL_MANAGER', 'BRANCH_MANAGER', 'BRANCH_SUPERVISOR', 'BRANCH_SUPERVISOR_CASH', 'BACKUP_OPERATOR', 'BRANCH_CASHIER_MANAGER', 'BRANCH_CASHIER'];

function users_escape(string $value): string { return htmlspecialchars($value, ENT_QUOTES, 'UTF-8'); }
function users_pdo(): PDO
{
    return new PDO('mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME . ';charset=utf8mb4', DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}

/** Recupera clave e IV sin exponerlos a la interfaz ni a los logs. */
function users_crypto(PDO $pdo, int $branchId): array
{
    $statement = $pdo->prepare('SELECT CONFIG_ID, CONTENT FROM SYS_CONFIG WHERE BRANCH_ID = :branch_id AND CONFIG_ID IN (:key_id, :iv_id)');
    $statement->execute(['branch_id' => $branchId, 'key_id' => 'DEFAULT_PU_KEY_____1', 'iv_id' => 'DEFAULT_PU_IV______1']);
    $values = [];
    foreach ($statement->fetchAll() as $row) { $values[(string) $row['CONFIG_ID']] = (string) $row['CONTENT']; }
    $decode = static function (string $value, int $length): string {
        $value = trim($value);
        if (ctype_xdigit($value) && strlen($value) === $length * 2) {
            $binary = hex2bin($value);
            if (is_string($binary)) { return $binary; }
        }
        $binary = base64_decode($value, true);
        if ($binary === false || strlen($binary) !== $length) { throw new RuntimeException('La configuración criptográfica no es válida.'); }
        return $binary;
    };
    return ['key' => $decode($values['DEFAULT_PU_KEY_____1'] ?? '', 32), 'iv' => $decode($values['DEFAULT_PU_IV______1'] ?? '', 16)];
}

function users_encrypt_privileges(array $privileges, array $crypto): string
{
    $json = json_encode($privileges, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE);
    $encrypted = openssl_encrypt($json, 'aes-256-cbc', $crypto['key'], OPENSSL_RAW_DATA, $crypto['iv']);
    if ($encrypted === false) { throw new RuntimeException('No fue posible proteger los privilegios.'); }
    return base64_encode($encrypted);
}

function users_decrypt_privileges(?string $encoded, array $crypto): array
{
    $decoded = base64_decode((string) $encoded, true);
    $plain = $decoded === false ? false : openssl_decrypt($decoded, 'aes-256-cbc', $crypto['key'], OPENSSL_RAW_DATA, $crypto['iv']);
    $privileges = is_string($plain) ? json_decode($plain, true) : null;
    if (!is_array($privileges)) { throw new RuntimeException('Los privilegios almacenados no son válidos.'); }
    $roles = [];
    if (is_string($privileges['ROLE'] ?? null) && $privileges['ROLE'] !== '') { $roles[] = $privileges['ROLE']; }
    if (is_array($privileges['ROLES'] ?? null)) {
        foreach ($privileges['ROLES'] as $role) {
            if (is_string($role) && $role !== '') { $roles[] = $role; }
        }
    }
    $roles = array_values(array_unique($roles));
    foreach ($roles as $role) {
        if (!in_array($role, USERS_ROLES, true) && !preg_match('/\ALIST_(?:SYS|SERVICE)_[A-Z0-9_]+\z/', $role)) {
            throw new RuntimeException('Los privilegios almacenados contienen un rol no permitido.');
        }
    }
    $functionalRoles = array_values(array_filter($roles, static fn (string $role): bool => !str_starts_with($role, 'LIST_')));
    if ($functionalRoles === []) { throw new RuntimeException('Los privilegios almacenados no tienen un rol funcional.'); }
    $privileges['ROLES'] = $roles;
    $privileges['ROLE'] = $functionalRoles[0];
    return $privileges;
}

function users_id(string $value): int
{
    $id = filter_var(trim($value), FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    if ($id === false) { throw new InvalidArgumentException('El identificador interno no es válido.'); }
    return (int) $id;
}
function users_login(string $value): string
{
    $value = trim($value);
    if (!preg_match('/\A[A-Za-z0-9]{8,32}\z/', $value)) { throw new InvalidArgumentException('El LOGIN_ID debe tener entre 8 y 32 caracteres alfanuméricos.'); }
    return $value;
}
function users_name(string $value): string
{
    $value = trim($value);
    if ($value === '' || strlen($value) > 50 || !preg_match('/\A[\p{L}\p{M}]+(?:[ .\'-][\p{L}\p{M}]+)*\z/u', $value)) { throw new InvalidArgumentException('El nombre no es válido.'); }
    return $value;
}
function users_email(string $value): ?string
{
    $value = trim($value);
    if ($value === '') { return null; }
    if (strlen($value) > 150 || filter_var($value, FILTER_VALIDATE_EMAIL) === false) { throw new InvalidArgumentException('El email no es válido.'); }
    return $value;
}
function users_role(string $value): string
{
    if (!in_array($value, USERS_ROLES, true)) { throw new InvalidArgumentException('El rol seleccionado no es válido.'); }
    return $value;
}
function users_validate_role_scope(string $role, string $scope): void
{
    $globalRoles = ['GLOBAL_ADMIN', 'GLOBAL_USER', 'GENERAL_MANAGER', 'BACKUP_OPERATOR'];
    $branchRoles = ['BRANCH_ADMIN', 'BRANCH_USER', 'BRANCH_MANAGER', 'BRANCH_SUPERVISOR', 'BRANCH_SUPERVISOR_CASH', 'BRANCH_CASHIER_MANAGER', 'BRANCH_CASHIER'];
    if (!in_array($scope, ['GLOBAL', 'BRANCH'], true)) { throw new InvalidArgumentException('El alcance seleccionado no es válido.'); }
    if ($scope === 'GLOBAL' && in_array($role, $branchRoles, true)) { throw new InvalidArgumentException('El rol seleccionado requiere alcance de sucursal.'); }
    if ($scope === 'BRANCH' && in_array($role, $globalRoles, true)) { throw new InvalidArgumentException('El rol seleccionado requiere alcance global.'); }
}
function users_additional_roles(string $value, string $scope): array
{
    $roles = [];
    foreach (preg_split('/\s*,\s*/', trim($value), -1, PREG_SPLIT_NO_EMPTY) as $role) {
        $role = strtoupper($role);
        if (!in_array($role, USERS_ROLES, true)
            && !preg_match('/\ALIST_(?:SYS|SERVICE)_[A-Z0-9_]+\z/', $role)) {
            throw new InvalidArgumentException('La lista de roles contiene un rol no válido.');
        }
        if ($scope === 'BRANCH' && in_array($role, ['GLOBAL_ADMIN', 'GLOBAL_USER', 'GENERAL_MANAGER', 'BACKUP_OPERATOR'], true)) {
            throw new InvalidArgumentException('Un usuario de sucursal no puede recibir un rol global.');
        }
        $roles[$role] = $role;
    }
    return array_values($roles);
}
function users_table_permissions(string $value, array $roles): array
{
    if (in_array('GLOBAL_ADMIN', $roles, true)) { return ['*' => ['*']]; }
    if (trim($value) === '') { return []; }
    $decoded = json_decode($value, true);
    if (!is_array($decoded)) { throw new InvalidArgumentException('TABLES debe contener un JSON válido.'); }
    $allowedActions = CRM_AUTH_ACTIONS;
    $tables = [];
    foreach ($decoded as $table => $actions) {
        if (!is_string($table) || !preg_match('/\A(?:SYS|SERVICE)_[A-Z0-9_]+\z/', $table) || !is_array($actions)) {
            throw new InvalidArgumentException('TABLES contiene una tabla o una lista inválida.');
        }
        $normalizedActions = [];
        foreach ($actions as $action) {
            $action = strtoupper((string) $action);
            if (!in_array($action, $allowedActions, true)) {
                throw new InvalidArgumentException('TABLES contiene una acción inválida.');
            }
            $normalizedActions[$action] = $action;
        }
        $tables[$table] = array_values($normalizedActions);
    }
    return $tables;
}
function users_branch_ids(string $value, string $scope, string $role): array
{
    if (!in_array($scope, ['GLOBAL', 'BRANCH'], true)) { throw new InvalidArgumentException('El alcance seleccionado no es válido.'); }
    if ($scope === 'GLOBAL') { return []; }
    $ids = [];
    foreach (preg_split('/\s*,\s*/', trim($value), -1, PREG_SPLIT_NO_EMPTY) as $item) {
        $id = filter_var($item, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if ($id === false) { throw new InvalidArgumentException('BRANCH_IDS contiene un valor inválido.'); }
        $ids[(int) $id] = (int) $id;
    }
    if ($ids === [] || str_starts_with($role, 'GLOBAL_')) { throw new InvalidArgumentException('El rol y el alcance requieren sucursales autorizadas válidas.'); }
    return array_values($ids);
}
function users_csrf(): string { $_SESSION['csrf_token'] ??= bin2hex(random_bytes(32)); return (string) $_SESSION['csrf_token']; }
function users_validate_csrf(): void
{
    $expected = (string) ($_SESSION['csrf_token'] ?? '');
    $received = (string) ($_POST['csrf_token'] ?? '');
    if ($expected === '' || $received === '' || !hash_equals($expected, $received)) { throw new InvalidArgumentException('El formulario venció. Recargue la página e intente nuevamente.'); }
}
function users_redirect(): never { header('Location: ' . BASE_URL . '/modules/sys/users/users.php'); exit; }

$pdo = users_pdo();
$users = [];
$editUser = null;
$successMessage = (string) ($_SESSION['users_flash'] ?? '');
unset($_SESSION['users_flash']);
$errorMessage = '';

try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        users_validate_csrf();
        $action = (string) ($_POST['action'] ?? '');
        $userId = users_id((string) ($_POST['users_id'] ?? ''));
        if ($action === 'delete') {
            if ($userId === (int) $_SESSION['usuario_valido']) { throw new InvalidArgumentException('No puede eliminar la cuenta con la que inició sesión.'); }
            $statement = $pdo->prepare('DELETE FROM SYS_USERS WHERE USERS_ID = :users_id');
            $statement->execute(['users_id' => $userId]);
            $_SESSION['users_flash'] = 'Usuario eliminado correctamente.';
            users_redirect();
        }
        $loginId = users_login((string) ($_POST['login_id'] ?? ''));
        $name = users_name((string) ($_POST['name'] ?? ''));
        $branchId = users_id((string) ($_POST['branch_id'] ?? ''));
        $email = users_email((string) ($_POST['usr_email'] ?? ''));
        $role = users_role((string) ($_POST['role'] ?? ''));
        $scope = (string) ($_POST['scope'] ?? '');
        users_validate_role_scope($role, $scope);
        $branchIds = users_branch_ids((string) ($_POST['branch_ids'] ?? ''), $scope, $role);
        $roles = array_values(array_unique(array_merge(
            [$role],
            users_additional_roles((string) ($_POST['roles'] ?? ''), $scope)
        )));
        $tables = users_table_permissions((string) ($_POST['table_permissions'] ?? ''), $roles);
        $privileges = [
            'ROLES' => $roles,
            'ROLE' => $role,
            'SCOPE' => $scope,
            'BRANCH_IDS' => $branchIds,
            'TABLES' => $tables,
        ];
        $encodedPrivileges = users_encrypt_privileges($privileges, users_crypto($pdo, $branchId));
        if ($action === 'create') {
            $password = (string) ($_POST['new_password'] ?? '');
            if (strlen($password) < 8 || strlen($password) > 128) { throw new InvalidArgumentException('La clave debe tener entre 8 y 128 caracteres.'); }
            $hash = password_hash($password, PASSWORD_DEFAULT);
            if ($hash === false) { throw new RuntimeException('No fue posible proteger la clave.'); }
            $statement = $pdo->prepare('INSERT INTO SYS_USERS (USERS_ID, LOGIN_ID, BRANCH_ID, NAME, USER_PASS, USR_EMAIL, PRIVILEGES) VALUES (:users_id, :login_id, :branch_id, :name, :user_pass, :usr_email, :privileges)');
            $statement->execute(['users_id' => $userId, 'login_id' => $loginId, 'branch_id' => $branchId, 'name' => $name, 'user_pass' => $hash, 'usr_email' => $email, 'privileges' => $encodedPrivileges]);
        } elseif ($action === 'update') {
            $originalId = users_id((string) ($_POST['original_users_id'] ?? ''));
            $parameters = ['users_id' => $userId, 'login_id' => $loginId, 'branch_id' => $branchId, 'name' => $name, 'usr_email' => $email, 'privileges' => $encodedPrivileges, 'original_users_id' => $originalId];
            $passwordSql = '';
            $password = (string) ($_POST['new_password'] ?? '');
            if ($password !== '') {
                if (strlen($password) < 8 || strlen($password) > 128) { throw new InvalidArgumentException('La nueva clave debe tener entre 8 y 128 caracteres.'); }
                $parameters['user_pass'] = password_hash($password, PASSWORD_DEFAULT);
                $passwordSql = ', USER_PASS = :user_pass';
            }
            $statement = $pdo->prepare('UPDATE SYS_USERS SET USERS_ID = :users_id, LOGIN_ID = :login_id, BRANCH_ID = :branch_id, NAME = :name, USR_EMAIL = :usr_email, PRIVILEGES = :privileges' . $passwordSql . ' WHERE USERS_ID = :original_users_id');
            $statement->execute($parameters);
        } else { throw new InvalidArgumentException('La operación solicitada no es válida.'); }
        $_SESSION['users_flash'] = $action === 'create' ? 'Usuario creado correctamente.' : 'Usuario actualizado correctamente.';
        users_redirect();
    }
    $branchStatement = $pdo->prepare(
        'SELECT BRANCH_ID, BCH_NAME FROM GLO_BRANCHS '
        . 'WHERE COALESCE(BCH_DISABLED, :disabled_default) = :disabled_value '
        . 'AND BCH_CRM = :crm ORDER BY BRANCH_ID'
    );
    $branchStatement->execute([
        'disabled_default' => '0',
        'disabled_value' => '0',
        'crm' => (int) ($_SESSION['BCH_CRM'] ?? CRM_AUTH_ENTITY),
    ]);
    $branches = $branchStatement->fetchAll();
    if (isset($_GET['edit'])) {
        $statement = $pdo->prepare('SELECT USERS_ID, LOGIN_ID, BRANCH_ID, NAME, USR_EMAIL, PRIVILEGES FROM SYS_USERS WHERE USERS_ID = :users_id LIMIT 1');
        $statement->execute(['users_id' => users_id((string) $_GET['edit'])]);
        $editUser = $statement->fetch() ?: null;
        if (is_array($editUser)) {
            $editCrypto = users_crypto($pdo, (int) $editUser['BRANCH_ID']);
            $editUser['PRIVILEGES_DECODED'] = users_decrypt_privileges($editUser['PRIVILEGES'], $editCrypto);
        }
    }
    $usersStatement = $pdo->prepare(
        'SELECT USERS_ID, LOGIN_ID, BRANCH_ID, NAME, USR_EMAIL, PRIVILEGES '
        . 'FROM SYS_USERS ORDER BY USERS_ID ASC'
    );
    $usersStatement->execute();
    foreach ($usersStatement->fetchAll() as $user) {
        try {
            $userCrypto = users_crypto($pdo, (int) $user['BRANCH_ID']);
            $user['PRIVILEGES_DECODED'] = users_decrypt_privileges($user['PRIVILEGES'], $userCrypto);
        } catch (Throwable) {
            $user['PRIVILEGES_DECODED'] = ['ROLE' => 'INVALID', 'SCOPE' => 'INVALID', 'BRANCH_IDS' => []];
        }
        $users[] = $user;
    }
} catch (InvalidArgumentException $exception) { $errorMessage = $exception->getMessage(); }
catch (Throwable $exception) { error_log('CRM users operation failed.'); $errorMessage = 'No fue posible completar la operación solicitada.'; }

$isEditing = is_array($editUser);
$form = $isEditing ? $editUser : ['USERS_ID' => '', 'LOGIN_ID' => '', 'BRANCH_ID' => (string) ($_SESSION['BRANCH_ID'] ?? 1), 'NAME' => '', 'USR_EMAIL' => '', 'PRIVILEGES_DECODED' => ['ROLE' => 'BRANCH_USER', 'ROLES' => ['BRANCH_USER'], 'SCOPE' => 'BRANCH', 'BRANCH_IDS' => [], 'TABLES' => []]];
$formPrivileges = $form['PRIVILEGES_DECODED'];
$formAdditionalRoles = array_values(array_filter(
    is_array($formPrivileges['ROLES'] ?? null) ? $formPrivileges['ROLES'] : [],
    static fn (string $role): bool => $role !== (string) ($formPrivileges['ROLE'] ?? '')
));
$formTablePermissions = json_encode(
    is_array($formPrivileges['TABLES'] ?? null) ? $formPrivileges['TABLES'] : [],
    JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE
);
if (!is_string($formTablePermissions)) { $formTablePermissions = '{}'; }
?>
<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>ABM de usuarios | CRM Servicio</title><link rel="stylesheet" href="<?= users_escape(BASE_URL . '/global.css') ?>"></head>
<body><div class="app-shell"><?php require APP_ROOT . '/menu.php'; ?><main class="content-area"><section class="content-panel"><div class="users-page">
<section class="users-card"><h1><?= $isEditing ? 'Modificar usuario' : 'Alta de usuario' ?></h1><?php if ($successMessage !== ''): ?><p class="notice notice--success" role="status"><?= users_escape($successMessage) ?></p><?php endif; ?><?php if ($errorMessage !== ''): ?><p class="notice notice--error" role="alert"><?= users_escape($errorMessage) ?></p><?php endif; ?>
<?php if ($usersCanCreate || ($isEditing && $usersCanUpdate)): ?><form class="users-form" method="post" action="<?= users_escape(BASE_URL . '/modules/sys/users/users.php') ?>" autocomplete="off"><input type="hidden" name="csrf_token" value="<?= users_escape(users_csrf()) ?>"><input type="hidden" name="action" value="<?= $isEditing ? 'update' : 'create' ?>"><?php if ($isEditing): ?><input type="hidden" name="original_users_id" value="<?= users_escape((string) $form['USERS_ID']) ?>"><?php endif; ?>
<div class="field"><label for="users_id">Identificador interno</label><input id="users_id" name="users_id" inputmode="numeric" required value="<?= users_escape((string) $form['USERS_ID']) ?>"></div><div class="field"><label for="login_id">LOGIN_ID</label><input id="login_id" name="login_id" maxlength="32" pattern="[A-Za-z0-9]{8,32}" required value="<?= users_escape((string) $form['LOGIN_ID']) ?>"></div><div class="field"><label for="name">Nombre</label><input id="name" name="name" maxlength="50" required value="<?= users_escape((string) $form['NAME']) ?>"></div><div class="field"><label for="usr_email">Email</label><input id="usr_email" name="usr_email" type="email" maxlength="150" value="<?= users_escape((string) ($form['USR_EMAIL'] ?? '')) ?>"></div>
<div class="field"><label for="branch_id">Sucursal predeterminada</label><select id="branch_id" name="branch_id" required><?php foreach (($branches ?? []) as $branch): ?><option value="<?= users_escape((string) $branch['BRANCH_ID']) ?>" <?= (string) $form['BRANCH_ID'] === (string) $branch['BRANCH_ID'] ? 'selected' : '' ?>><?= users_escape((string) $branch['BCH_NAME']) ?></option><?php endforeach; ?></select></div><div class="field"><label for="role">Rol funcional principal</label><select id="role" name="role" required><?php foreach (USERS_ROLES as $role): ?><option value="<?= users_escape($role) ?>" <?= ($formPrivileges['ROLE'] ?? '') === $role ? 'selected' : '' ?>><?= users_escape($role) ?></option><?php endforeach; ?></select></div><div class="field"><label for="roles">Roles adicionales, separados por coma</label><input id="roles" name="roles" value="<?= users_escape(implode(',', $formAdditionalRoles)) ?>" placeholder="LIST_SERVICE_CUSTOMERS,LIST_SYS_USERS"></div><div class="field"><label for="scope">Alcance</label><select id="scope" name="scope" required><option value="GLOBAL" <?= ($formPrivileges['SCOPE'] ?? '') === 'GLOBAL' ? 'selected' : '' ?>>GLOBAL</option><option value="BRANCH" <?= ($formPrivileges['SCOPE'] ?? '') === 'BRANCH' ? 'selected' : '' ?>>BRANCH</option></select></div><div class="field"><label for="branch_ids">BRANCH_IDS (separados por coma)</label><input id="branch_ids" name="branch_ids" value="<?= users_escape(implode(',', array_map('strval', $formPrivileges['BRANCH_IDS'] ?? []))) ?>"></div><div class="field"><label for="table_permissions">TABLES (JSON de acciones)</label><textarea id="table_permissions" name="table_permissions" rows="8" placeholder='{"SERVICE_CUSTOMERS":["READ","LIST"]}'><?= users_escape($formTablePermissions) ?></textarea></div><div class="field"><label for="new_password"><?= $isEditing ? 'Nueva clave (opcional)' : 'Clave' ?></label><input id="new_password" name="new_password" type="password" minlength="8" maxlength="128" <?= $isEditing ? '' : 'required' ?> autocomplete="new-password"></div><div class="actions"><button class="button" type="submit"><?= $isEditing ? 'Actualizar usuario' : 'Crear usuario' ?></button><?php if ($isEditing): ?><a class="button button--secondary" href="<?= users_escape(BASE_URL . '/modules/sys/users/users.php') ?>">Cancelar</a><?php endif; ?></div></form><?php endif; ?></section>
<section class="users-card"><h2>Usuarios registrados</h2><div class="table-scroll"><table class="users-table"><thead><tr><th>ID</th><th>LOGIN_ID</th><th>Nombre</th><th>Rol</th><th>Alcance</th><th>Acciones</th></tr></thead><tbody><?php foreach ($users as $user): ?><tr><td><?= users_escape((string) $user['USERS_ID']) ?></td><td><?= users_escape((string) $user['LOGIN_ID']) ?></td><td><?= users_escape((string) $user['NAME']) ?></td><td><?= users_escape((string) ($user['PRIVILEGES_DECODED']['ROLE'] ?? 'INVALID')) ?></td><td><?= users_escape((string) ($user['PRIVILEGES_DECODED']['SCOPE'] ?? 'INVALID')) ?></td><td class="table-actions"><?php if ($usersCanUpdate): ?><a class="button" href="<?= users_escape(BASE_URL . '/modules/sys/users/users.php?edit=' . rawurlencode((string) $user['USERS_ID'])) ?>">Editar</a><?php endif; ?><?php if ($usersCanDelete && (int) $user['USERS_ID'] !== (int) $_SESSION['usuario_valido']): ?><form method="post" action="<?= users_escape(BASE_URL . '/modules/sys/users/users.php') ?>"><input type="hidden" name="csrf_token" value="<?= users_escape(users_csrf()) ?>"><input type="hidden" name="action" value="delete"><input type="hidden" name="users_id" value="<?= users_escape((string) $user['USERS_ID']) ?>"><button class="button button--danger" type="submit">Eliminar</button></form><?php endif; ?></td></tr><?php endforeach; ?></tbody></table></div></section>
</div></section></main></div></body></html>
