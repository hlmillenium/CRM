<?php
declare(strict_types=1);

/** Roles permitidos por el modelo RBAC vigente. */
const CRM_AUTH_ROLES = [
    'GLOBAL_ADMIN', 'BRANCH_ADMIN', 'GLOBAL_USER', 'BRANCH_USER',
    'GENERAL_MANAGER', 'BRANCH_MANAGER', 'BRANCH_SUPERVISOR',
    'BRANCH_SUPERVISOR_CASH', 'BACKUP_OPERATOR', 'BRANCH_CASHIER_MANAGER',
    'BRANCH_CASHIER',
];

/** El login actual corresponde exclusivamente a CRM Servicio. */
const CRM_AUTH_ENTITY = 2;
const CRM_AUTH_ENTITY_NAME = 'CRM Servicio';

function crm_auth_pdo(): PDO
{
    $dsn = 'mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME . ';charset=utf8mb4';
    return new PDO($dsn, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}

/** Convierte una clave o IV hexadecimal/Base64 a bytes con longitud exacta. */
function crm_auth_binary_secret(string $value, int $length): string
{
    $value = trim($value);
    if (ctype_xdigit($value) && strlen($value) === $length * 2) {
        $binary = hex2bin($value);
        if (is_string($binary)) {
            return $binary;
        }
    }
    $binary = base64_decode($value, true);
    if ($binary === false || strlen($binary) !== $length) {
        throw new RuntimeException('La configuración criptográfica no es válida.');
    }
    return $binary;
}

/** Recupera la clave y el IV de la sucursal de la cuenta. */
function crm_auth_crypto(PDO $pdo, int $branchId): array
{
    $statement = $pdo->prepare(
        'SELECT CONFIG_ID, CONTENT FROM SYS_CONFIG '
        . 'WHERE BRANCH_ID = :branch_id '
        . 'AND CONFIG_ID IN (:key_id, :iv_id)'
    );
    $statement->execute([
        'branch_id' => $branchId,
        'key_id' => 'DEFAULT_PU_KEY_____1',
        'iv_id' => 'DEFAULT_PU_IV______1',
    ]);
    $values = [];
    foreach ($statement->fetchAll() as $row) {
        $values[(string) $row['CONFIG_ID']] = (string) $row['CONTENT'];
    }
    return [
        'key' => crm_auth_binary_secret($values['DEFAULT_PU_KEY_____1'] ?? '', 32),
        'iv' => crm_auth_binary_secret($values['DEFAULT_PU_IV______1'] ?? '', 16),
    ];
}

/** Descifra PRIVILEGES y valida su estructura mínima antes de usarla. */
function crm_auth_decode_privileges(string $encoded, string $key, string $iv): array
{
    $ciphertext = base64_decode($encoded, true);
    if ($ciphertext === false || $ciphertext === '') {
        throw new RuntimeException('Los privilegios almacenados no son válidos.');
    }
    $plain = openssl_decrypt($ciphertext, 'aes-256-cbc', $key, OPENSSL_RAW_DATA, $iv);
    if (!is_string($plain) || $plain === '') {
        throw new RuntimeException('Los privilegios almacenados no pudieron validarse.');
    }
    $privileges = json_decode($plain, true, 8, JSON_THROW_ON_ERROR);
    if (!is_array($privileges)
        || !in_array($privileges['SCOPE'] ?? null, ['GLOBAL', 'BRANCH'], true)
        || !is_array($privileges['BRANCH_IDS'] ?? null)
        || !is_array($privileges['TABLES'] ?? null)) {
        throw new RuntimeException('Los privilegios almacenados no tienen el formato permitido.');
    }
    $roles = [];
    if (is_string($privileges['ROLE'] ?? null) && $privileges['ROLE'] !== '') {
        $roles[] = $privileges['ROLE'];
    }
    if (is_array($privileges['ROLES'] ?? null)) {
        foreach ($privileges['ROLES'] as $role) {
            if (is_string($role) && $role !== '') {
                $roles[] = $role;
            }
        }
    }
    $roles = array_values(array_unique($roles));
    if ($roles === []) {
        throw new RuntimeException('Los privilegios almacenados no tienen roles válidos.');
    }
    foreach ($roles as $role) {
        if (!in_array($role, CRM_AUTH_ROLES, true)
            && !preg_match('/\ALIST_(?:SYS|SERVICE)_[A-Z0-9_]+\z/', $role)) {
            throw new RuntimeException('Los privilegios almacenados contienen un rol no permitido.');
        }
    }
    $functionalRoles = array_values(array_filter(
        $roles,
        static fn (string $role): bool => !str_starts_with($role, 'LIST_')
    ));
    if ($functionalRoles === []) {
        throw new RuntimeException('Los privilegios almacenados no tienen un rol funcional.');
    }
    $privileges['ROLES'] = $roles;
    $privileges['ROLE'] = $functionalRoles[0];
    $privileges['BRANCH_IDS'] = array_values(array_filter(
        array_map(static fn ($id): int => (int) $id, $privileges['BRANCH_IDS']),
        static fn (int $id): bool => $id > 0
    ));
    return $privileges;
}

function crm_auth_is_global(array $privileges): bool
{
    return ($privileges['SCOPE'] ?? '') === 'GLOBAL';
}

function crm_auth_is_administrator(array $privileges): bool
{
    return in_array($privileges['ROLE'] ?? '', ['GLOBAL_ADMIN', 'BRANCH_ADMIN'], true);
}

/** Obtiene solo sucursales activas y devuelve datos seguros para la sesión/UI. */
function crm_auth_active_branches(PDO $pdo, int $entity = CRM_AUTH_ENTITY): array
{
    $statement = $pdo->prepare(
        'SELECT BRANCH_ID, BCH_NAME, BCH_CRM FROM GLO_BRANCHS '
        . 'WHERE COALESCE(BCH_DISABLED, :disabled_default) = :disabled_value '
        . 'AND BCH_CRM = :bch_crm '
        . 'ORDER BY BRANCH_ID ASC'
    );
    $statement->execute([
        'disabled_default' => '0',
        'disabled_value' => '0',
        'bch_crm' => $entity,
    ]);
    return $statement->fetchAll();
}

/** Devuelve las sucursales activas permitidas por PRIVILEGES. */
function crm_auth_allowed_branches(PDO $pdo, array $privileges, int $entity = CRM_AUTH_ENTITY): array
{
    $active = crm_auth_active_branches($pdo, $entity);
    if (crm_auth_is_global($privileges)) {
        return $active;
    }
    $allowed = array_flip($privileges['BRANCH_IDS']);
    return array_values(array_filter(
        $active,
        static fn (array $branch): bool => isset($allowed[(int) $branch['BRANCH_ID']])
    ));
}

/** Autentica por LOGIN_ID y devuelve los datos necesarios sin exponer secretos. */
function crm_authenticate(PDO $pdo, string $loginId, string $password): array
{
    $statement = $pdo->prepare(
        'SELECT USERS_ID, LOGIN_ID, BRANCH_ID, NAME, USER_PASS, PRIVILEGES '
        . 'FROM SYS_USERS WHERE LOWER(LOGIN_ID) = LOWER(:login_id) LIMIT 1'
    );
    $statement->execute(['login_id' => $loginId]);
    $user = $statement->fetch();
    if (!is_array($user) || !password_verify($password, (string) $user['USER_PASS'])) {
        throw new InvalidArgumentException('Usuario o clave incorrectos.');
    }

    $crypto = crm_auth_crypto($pdo, (int) $user['BRANCH_ID']);
    $privileges = crm_auth_decode_privileges((string) $user['PRIVILEGES'], $crypto['key'], $crypto['iv']);
    $user['PRIVILEGES_DECODED'] = $privileges;
    $user['ALLOWED_BRANCHES'] = crm_auth_allowed_branches($pdo, $privileges, CRM_AUTH_ENTITY);
    return $user;
}

function crm_auth_set_session(array $user, int $branchId): void
{
    $privileges = $user['PRIVILEGES_DECODED'];
    $allowedBranches = $user['ALLOWED_BRANCHES'];
    $allowedIds = array_map(
        static fn (array $branch): int => (int) $branch['BRANCH_ID'],
        $allowedBranches
    );
    if ($branchId !== 0 && !in_array($branchId, $allowedIds, true)) {
        throw new InvalidArgumentException('La sucursal seleccionada no está autorizada o no está activa.');
    }
    if ($branchId === 0 && !crm_auth_is_global($privileges)) {
        throw new InvalidArgumentException('La vista consolidada no está autorizada para este usuario.');
    }

    $defaultBranchId = (int) ($user['BRANCH_ID'] ?? 0);
    $auditBranchId = $branchId > 0 ? $branchId : 0;
    if ($auditBranchId < 1 && in_array($defaultBranchId, $allowedIds, true)) {
        $auditBranchId = $defaultBranchId;
    }
    if ($auditBranchId < 1 && isset($allowedIds[0])) {
        $auditBranchId = $allowedIds[0];
    }
    if ($auditBranchId < 1) {
        throw new InvalidArgumentException('No existe una sucursal válida para registrar la sesión.');
    }

    session_regenerate_id(true);
    $_SESSION['usuario_valido'] = (string) $user['USERS_ID'];
    $_SESSION['login_id'] = (string) $user['LOGIN_ID'];
    $_SESSION['usuario_nombre'] = (string) $user['NAME'];
    $_SESSION['PRIVILEGES'] = $privileges;
    $_SESSION['BRANCH_ID'] = $branchId;
    $_SESSION['BCH_CRM'] = CRM_AUTH_ENTITY;
    $_SESSION['CRM_MODULE'] = 'SERVICE';
    $_SESSION['AUDIT_BRANCH_ID'] = $auditBranchId;
    $_SESSION['ultima_actividad'] = time();
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}
