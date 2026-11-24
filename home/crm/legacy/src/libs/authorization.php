<?php
declare(strict_types=1);

/** Acciones RBAC soportadas por los módulos de CRM. */
const CRM_AUTH_ACTIONS = ['CREATE', 'READ', 'UPDATE', 'DELETE', 'LIST', 'DISABLE'];

/**
 * Devuelve todos los roles declarados en PRIVILEGES.
 *
 * ROLE conserva compatibilidad con el formato actual de un único rol. ROLES
 * permite incorporar roles adicionales, por ejemplo LIST_SYS_USERS, sin
 * modificar la estructura de las tablas.
 */
function crm_auth_roles(array $privileges): array
{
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
    return array_values(array_unique($roles));
}

function crm_auth_has_role(array $privileges, string $role): bool
{
    return in_array($role, crm_auth_roles($privileges), true);
}

/** Normaliza la clave de tabla y acción antes de consultar los privilegios. */
function crm_auth_permission_key(string $table, string $action): array
{
    $table = strtoupper(trim($table));
    $action = strtoupper(trim($action));
    if ($table === '' || !in_array($action, CRM_AUTH_ACTIONS, true)) {
        throw new InvalidArgumentException('La autorización solicitada no es válida.');
    }
    return [$table, $action];
}

function crm_auth_table_actions(array $privileges, string $table): array
{
    $tables = $privileges['TABLES'] ?? [];
    if (!is_array($tables)) {
        return [];
    }
    $actions = $tables[$table] ?? $tables['*'] ?? [];
    if (!is_array($actions)) {
        return [];
    }
    return array_map(
        static fn ($action): string => strtoupper((string) $action),
        $actions
    );
}

/**
 * Evalúa una autorización sin confiar únicamente en que el menú haya ocultado
 * la opción. Toda URL y cada operación de escritura deben invocar esta función.
 */
function crm_auth_can(array $privileges, string $table, string $action, ?int $branchId = null): bool
{
    [$table, $action] = crm_auth_permission_key($table, $action);
    $branchId ??= (int) ($_SESSION['BRANCH_ID'] ?? 0);

    // La vista consolidada nunca puede crear, borrar ni deshabilitar.
    if ($branchId === 0 && in_array($action, ['CREATE', 'DELETE', 'DISABLE'], true)) {
        return false;
    }

    if ($branchId === 0 && !crm_auth_is_global($privileges)) {
        return false;
    }

    $roles = crm_auth_roles($privileges);
    if ($action === 'LIST' && in_array('LIST_' . $table, $roles, true)) {
        return true;
    }

    $actions = crm_auth_table_actions($privileges, $table);
    return in_array('*', $actions, true) || in_array($action, $actions, true);
}

/** Deniega acceso directo a una URL con un mensaje seguro y sin trazas. */
function crm_require_permission(string $table, string $action, ?int $branchId = null): void
{
    $privileges = is_array($_SESSION['PRIVILEGES'] ?? null) ? $_SESSION['PRIVILEGES'] : [];
    try {
        $allowed = crm_auth_can($privileges, $table, $action, $branchId);
    } catch (Throwable) {
        $allowed = false;
    }
    if (!$allowed) {
        http_response_code(403);
        exit('No tiene permisos para realizar esta operación.');
    }
}

function crm_menu_can(array $privileges, string $table, string $action): bool
{
    try {
        return crm_auth_can($privileges, $table, $action);
    } catch (Throwable) {
        return false;
    }
}
