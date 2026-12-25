<?php

namespace App\Services;

use App\Models\SysUser;
use Illuminate\Contracts\Auth\Authenticatable;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use RuntimeException;

final class UserAdminService
{
    private const ROLES = [
        'GLOBAL_ADMIN', 'BRANCH_ADMIN', 'GLOBAL_USER', 'BRANCH_USER',
        'GENERAL_MANAGER', 'BRANCH_MANAGER', 'BRANCH_SUPERVISOR',
        'BRANCH_SUPERVISOR_CASH', 'BACKUP_OPERATOR', 'BRANCH_CASHIER_MANAGER',
        'BRANCH_CASHIER',
    ];

    /** @return array<int, object> */
    public function list(bool $includeDisabled = true): array
    {
        $this->authorize('LIST');
        $query = DB::table('SYS_USERS')
            ->select(['USERS_ID', 'LOGIN_ID', 'ROLE', 'BRANCH_ID', 'NAME', 'USR_EMAIL', 'USER_DISABLED', 'SESSION_VERSION', 'REQUIERES_PSW_CHANGE'])
            ->orderBy('USER_DISABLED')
            ->orderBy('LOGIN_ID');
        if (!$includeDisabled) {
            $query->where('USER_DISABLED', '0');
        }
        return $query->get()->all();
    }

    public function create(array $data): object
    {
        $this->authorize('CREATE');
        $this->validate($data, null, true);
        $password = (string) $data['PASSWORD'];
        $passwordHash = password_hash($password, PASSWORD_ARGON2ID);

        $created = DB::transaction(function () use ($data, $passwordHash): object {
            $now = now('UTC');
            $id = DB::table('SYS_USERS')->insertGetId([
                'LOGIN_ID' => trim((string) $data['LOGIN_ID']),
                'ROLE' => (string) $data['ROLE'],
                'BRANCH_ID' => (int) $data['BRANCH_ID'],
                'NAME' => trim((string) $data['NAME']),
                'USER_PASS' => $passwordHash,
                'PASSWORD_CHANGED_AT' => $now,
                'USR_EMAIL' => trim((string) $data['USR_EMAIL']),
                'USER_DISABLED' => '0',
                'SESSION_VERSION' => 1,
                'REQUIERES_PSW_CHANGE' => '0',
            ], 'USERS_ID');
            return DB::table('SYS_USERS')->where('USERS_ID', $id)->first();
        });
        app(AuditService::class)->record('USER_CREATE', 'SECURITY', 'SYS_USERS', 'SUCCESS', ['user_id' => (int) $created->USERS_ID]);
        return $created;
    }

    public function update(int $userId, array $data): object
    {
        $this->authorize('UPDATE');
        $user = DB::table('SYS_USERS')->where('USERS_ID', $userId)->first();
        if ($user === null || (string) $user->USER_DISABLED === '1') {
            throw ValidationException::withMessages(['form' => 'Solo se pueden editar usuarios habilitados.']);
        }
        $this->validate($data, $user, false);

        DB::transaction(function () use ($userId, $data): void {
            DB::table('SYS_USERS')->where('USERS_ID', $userId)->update([
                'NAME' => trim((string) $data['NAME']),
                'BRANCH_ID' => (int) $data['BRANCH_ID'],
                'USR_EMAIL' => trim((string) $data['USR_EMAIL']),
            ]);
        });

        $updated = DB::table('SYS_USERS')->where('USERS_ID', $userId)->first();
        app(AuditService::class)->record('USER_UPDATE', 'SECURITY', 'SYS_USERS', 'SUCCESS', ['user_id' => $userId]);
        return $updated;
    }

    public function disable(int $userId): void
    {
        $this->authorize('DISABLE');
        $current = Auth::id();
        if ($current !== null && (int) $current === $userId) {
            throw ValidationException::withMessages(['form' => 'Un administrador no puede deshabilitarse a sí mismo.']);
        }

        DB::transaction(function () use ($userId): void {
            $target = DB::table('SYS_USERS')->where('USERS_ID', $userId)->lockForUpdate()->first();
            if ($target === null) {
                throw ValidationException::withMessages(['form' => 'El usuario no existe.']);
            }
            if ((string) $target->USER_DISABLED === '1') {
                return;
            }
            if ((string) $target->ROLE === 'GLOBAL_ADMIN' && $this->countGlobalAdmins($userId) < 2) {
                throw ValidationException::withMessages(['form' => 'La operación conservaría menos de dos GLOBAL_ADMIN habilitados.']);
            }

            $base = (string) $target->LOGIN_ID;
            $loginId = 'DEL-' . $base;
            $suffix = 1;
            while ($this->loginExists($loginId, $userId)) {
                $loginId = 'DEL-' . $suffix . '-' . $base;
                $suffix++;
            }
            DB::table('SYS_USERS')->where('USERS_ID', $userId)->update([
                'LOGIN_ID' => $loginId,
                'USER_DISABLED' => '1',
                'SESSION_VERSION' => DB::raw('CASE WHEN SESSION_VERSION = 18446744073709551615 THEN 1 ELSE SESSION_VERSION + 1 END'),
            ]);
        });
        app(AuditService::class)->record('USER_DISABLE', 'SECURITY', 'SYS_USERS', 'SUCCESS', ['user_id' => $userId]);
    }

    public function enable(int $userId): void
    {
        $this->authorize('UPDATE');
        DB::transaction(function () use ($userId): void {
            $target = DB::table('SYS_USERS')->where('USERS_ID', $userId)->lockForUpdate()->first();
            if ($target === null || (string) $target->USER_DISABLED !== '1') {
                throw ValidationException::withMessages(['form' => 'El usuario no está deshabilitado.']);
            }
            $loginId = preg_replace('/^DEL-(?:[0-9]+-)?/i', '', (string) $target->LOGIN_ID);
            if (!is_string($loginId) || $loginId === '' || $this->loginExists($loginId, $userId)) {
                throw ValidationException::withMessages(['loginId' => 'No se puede rehabilitar el usuario porque su LOGIN_ID ya existe o no es válido.']);
            }
            DB::table('SYS_USERS')->where('USERS_ID', $userId)->update([
                'LOGIN_ID' => $loginId,
                'USER_DISABLED' => '0',
                'SESSION_VERSION' => DB::raw('CASE WHEN SESSION_VERSION = 18446744073709551615 THEN 1 ELSE SESSION_VERSION + 1 END'),
            ]);
        });
        app(AuditService::class)->record('USER_ENABLE', 'SECURITY', 'SYS_USERS', 'SUCCESS', ['user_id' => $userId]);
    }

    public function groups(): array
    {
        $this->authorize('LIST', 'SYS_GROUPS');
        return DB::table('SYS_GROUPS')->where('GROUP_DISABLED', '0')->orderBy('GROUP_CODE')->get()->all();
    }

    public function branches(): array
    {
        $this->authorize('LIST', 'GLO_BRANCHES');
        return DB::table('GLO_BRANCHES')->where('DIVISION_ID', 2)->where('BCH_DISABLED', '0')->orderBy('BCH_NAME')->get()->all();
    }

    public function assignments(int $userId): array
    {
        $this->authorize('LIST', 'SYS_USER_GROUPS');
        return [
            'groups' => DB::table('SYS_USER_GROUPS')->where('USERS_ID', $userId)->where('ACTIVE', '1')->pluck('GROUP_ID')->map(fn ($id): int => (int) $id)->all(),
            'branches' => DB::table('SYS_USER_BRANCHES')->where('USERS_ID', $userId)->where('ACTIVE', '1')->pluck('BRANCH_ID')->map(fn ($id): int => (int) $id)->all(),
        ];
    }

    public function syncAssignments(int $userId, array $groupIds, array $branchIds): void
    {
        $this->authorize('UPDATE', 'SYS_USER_GROUPS');
        DB::transaction(function () use ($userId, $groupIds, $branchIds): void {
            DB::table('SYS_USERS')->where('USERS_ID', $userId)->lockForUpdate()->firstOrFail();
            $now = now();
            DB::table('SYS_USER_GROUPS')->where('USERS_ID', $userId)->where('ACTIVE', '1')->update(['ACTIVE' => '0', 'UPDATED_AT' => $now]);
            foreach (array_values(array_unique(array_map('intval', $groupIds))) as $groupId) {
                if ($groupId <= 0) continue;
                DB::table('SYS_USER_GROUPS')->insert(['USERS_ID' => $userId, 'GROUP_ID' => $groupId, 'ACTIVE' => '1', 'VALID_FROM' => $now, 'ASSIGNED_BY_USERS_ID' => Auth::id(), 'CREATED_AT' => $now, 'UPDATED_AT' => $now]);
            }
            DB::table('SYS_USER_BRANCHES')->where('USERS_ID', $userId)->where('ACTIVE', '1')->update(['ACTIVE' => '0', 'UPDATED_AT' => $now]);
            foreach (array_values(array_unique(array_map('intval', $branchIds))) as $branchId) {
                if ($branchId <= 0 || !$this->activeServiceBranch($branchId)) continue;
                DB::table('SYS_USER_BRANCHES')->insert(['USERS_ID' => $userId, 'BRANCH_ID' => $branchId, 'ACTIVE' => '1', 'VALID_FROM' => $now, 'ASSIGNED_BY_USERS_ID' => Auth::id(), 'CREATED_AT' => $now, 'UPDATED_AT' => $now]);
            }
            DB::table('SYS_USERS')->where('USERS_ID', $userId)->update(['SESSION_VERSION' => DB::raw('CASE WHEN SESSION_VERSION >= 18446744073709551615 THEN 2 ELSE SESSION_VERSION + 1 END')]);
        });
        app(AuditService::class)->record('USER_ASSIGNMENTS_UPDATE', 'SECURITY', 'SYS_USER_GROUPS', 'SUCCESS', ['user_id' => $userId, 'group_count' => count($groupIds), 'branch_count' => count($branchIds)]);
    }

    private function authorize(string $action, string $resource = 'SYS_USERS'): void
    {
        $user = Auth::user();
        if (!$user instanceof Authenticatable || (string) $user->getAttribute('ROLE') !== 'GLOBAL_ADMIN') {
            throw new RuntimeException('USER-AUTH-001');
        }
        $now = now();
        $permissions = DB::table('SYS_USER_GROUPS as user_groups')
            ->join('SYS_GROUPS as groups', 'groups.GROUP_ID', '=', 'user_groups.GROUP_ID')
            ->join('SYS_GROUP_PERMISSIONS as permissions', 'permissions.GROUP_ID', '=', 'groups.GROUP_ID')
            ->where('user_groups.USERS_ID', $user->getAuthIdentifier())
            ->where('user_groups.ACTIVE', '1')->where('groups.GROUP_DISABLED', '0')
            ->whereIn('permissions.RESOURCE', [$resource, '*'])
            ->whereIn('permissions.ACTION', [$action, '*'])->where('permissions.SCOPE', 'GLOBAL')
            ->where(fn ($q) => $q->whereNull('permissions.VALID_FROM')->orWhere('permissions.VALID_FROM', '<=', $now))
            ->where(fn ($q) => $q->whereNull('permissions.VALID_UNTIL')->orWhere('permissions.VALID_UNTIL', '>=', $now))
            ->pluck('permissions.EFFECT')->map(static fn ($effect): string => strtoupper((string) $effect));
        if ($permissions->contains('DENY') || !$permissions->contains('ALLOW')) {
            throw new RuntimeException('USER-AUTH-002');
        }
    }

    private function validate(array $data, ?object $current, bool $creating): void
    {
        $loginId = trim((string) ($data['LOGIN_ID'] ?? ($current->LOGIN_ID ?? '')));
        $name = trim((string) ($data['NAME'] ?? ''));
        $role = (string) ($data['ROLE'] ?? '');
        $email = trim((string) ($data['USR_EMAIL'] ?? ''));
        $branchId = (int) ($data['BRANCH_ID'] ?? 0);
        if (!preg_match('/^[A-Za-z0-9]{8,32}$/', $loginId) || str_starts_with(strtoupper($loginId), 'DEL-')) {
            throw ValidationException::withMessages(['loginId' => 'LOGIN_ID debe tener entre 8 y 32 caracteres alfanuméricos.']);
        }
        if ($this->loginExists($loginId, $current?->USERS_ID)) {
            throw ValidationException::withMessages(['loginId' => 'LOGIN_ID ya registrado.']);
        }
        if ($name === '' || mb_strlen($name) > 50) {
            throw ValidationException::withMessages(['name' => 'El nombre es obligatorio y no puede superar 50 caracteres.']);
        }
        if ($creating && !in_array($role, self::ROLES, true)) {
            throw ValidationException::withMessages(['role' => 'El rol seleccionado no es válido.']);
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 150 || $this->emailExists($email, $current?->USERS_ID)) {
            throw ValidationException::withMessages(['email' => 'El email no es válido o ya está registrado.']);
        }
        if (!$this->activeServiceBranch($branchId)) {
            throw ValidationException::withMessages(['branchId' => 'La sucursal debe estar activa y pertenecer a CRM Servicio.']);
        }
        if ($creating && !app(PasswordPolicy::class)->accepts((string) ($data['PASSWORD'] ?? ''), $loginId, $name, $email)) {
            throw ValidationException::withMessages(['password' => 'La contraseña debe tener 12-128 caracteres, mayúscula, minúscula, número y carácter especial, sin datos del usuario.']);
        }
    }

    private function activeServiceBranch(int $branchId): bool
    {
        return $branchId > 0 && DB::table('GLO_BRANCHES')->where('BRANCH_ID', $branchId)->where('DIVISION_ID', 2)->where('BCH_DISABLED', '0')->exists();
    }

    private function loginExists(string $loginId, mixed $exceptId = null): bool
    {
        return DB::table('SYS_USERS')->whereRaw('LOWER(LOGIN_ID) = LOWER(?)', [$loginId])->when($exceptId !== null, fn ($q) => $q->where('USERS_ID', '<>', $exceptId))->exists();
    }

    private function emailExists(string $email, mixed $exceptId = null): bool
    {
        return DB::table('SYS_USERS')->whereRaw('LOWER(USR_EMAIL) = LOWER(?)', [$email])->when($exceptId !== null, fn ($q) => $q->where('USERS_ID', '<>', $exceptId))->exists();
    }

    private function countGlobalAdmins(?int $exceptId = null): int
    {
        return DB::table('SYS_USERS as users')->where('users.ROLE', 'GLOBAL_ADMIN')->where('users.USER_DISABLED', '0')
            ->when($exceptId !== null, fn ($q) => $q->where('users.USERS_ID', '<>', $exceptId))
            ->whereExists(function ($query): void {
                $query->selectRaw('1')->from('SYS_USER_GROUPS as ug')->join('SYS_GROUPS as g', 'g.GROUP_ID', '=', 'ug.GROUP_ID')->join('SYS_GROUP_PERMISSIONS as gp', 'gp.GROUP_ID', '=', 'g.GROUP_ID')->whereColumn('ug.USERS_ID', 'users.USERS_ID')->where('ug.ACTIVE', '1')->where('g.GROUP_DISABLED', '0')->where('gp.SCOPE', 'GLOBAL')->where('gp.EFFECT', 'ALLOW');
            })->count();
    }
}
