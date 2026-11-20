<?php

namespace App\Services;

use App\Models\SysGroup;
use Illuminate\Contracts\Auth\Authenticatable;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use RuntimeException;

final class GroupService
{
    private const GROUP_CODE_PATTERN = '/^[A-Za-z0-9_-]{3,60}$/';

    /** @return array<int, SysGroup> */
    public function list(bool $includeDisabled = false): array
    {
        $this->authorize('LIST');

        $query = SysGroup::query()->orderBy('GROUP_DISABLED')->orderBy('GROUP_CODE');
        if (!$includeDisabled) {
            $query->where('GROUP_DISABLED', '0');
        }

        return $query->get()->all();
    }

    public function create(array $data): SysGroup
    {
        $this->authorize('CREATE');
        $this->validateInput($data, null, true);

        $group = DB::transaction(static function () use ($data): SysGroup {
            return SysGroup::query()->create([
                'GROUP_CODE' => trim((string) $data['GROUP_CODE']),
                'GROUP_NAME' => trim((string) $data['GROUP_NAME']),
                'GROUP_DESCRIPTION' => self::nullableText($data['GROUP_DESCRIPTION'] ?? null),
                'GROUP_DISABLED' => '0',
                'GROUP_VERSION' => 1,
                'CREATED_AT' => now(),
                'UPDATED_AT' => now(),
            ]);
        });
        app(AuditService::class)->record('GROUP_CREATE', 'SECURITY', 'SYS_GROUPS', 'SUCCESS', ['group_id' => $group->GROUP_ID]);
        return $group;
    }

    public function update(int $groupId, array $data): SysGroup
    {
        $this->authorize('UPDATE');
        $group = SysGroup::query()->whereKey($groupId)->firstOrFail();
        $this->validateInput($data, $group, false);

        $updated = DB::transaction(static function () use ($group, $data): SysGroup {
            $group->forceFill([
                'GROUP_CODE' => trim((string) $data['GROUP_CODE']),
                'GROUP_NAME' => trim((string) $data['GROUP_NAME']),
                'GROUP_DESCRIPTION' => self::nullableText($data['GROUP_DESCRIPTION'] ?? null),
                'GROUP_VERSION' => ((int) $group->GROUP_VERSION) + 1,
                'UPDATED_AT' => now(),
            ])->save();

            return $group->refresh();
        });
        app(AuditService::class)->record('GROUP_UPDATE', 'SECURITY', 'SYS_GROUPS', 'SUCCESS', ['group_id' => $groupId]);
        return $updated;
    }

    public function disable(int $groupId): SysGroup
    {
        $this->authorize('DISABLE');

        $disabled = DB::transaction(static function () use ($groupId): SysGroup {
            $group = SysGroup::query()->whereKey($groupId)->lockForUpdate()->firstOrFail();
            if ((string) $group->GROUP_DISABLED === '1') {
                return $group;
            }

            $baseCode = (string) $group->GROUP_CODE;
            $disabledCode = 'DEL-' . $baseCode;
            $suffix = 1;
            while (self::codeExists($disabledCode, $groupId)) {
                $disabledCode = 'DEL-' . $suffix . '-' . $baseCode;
                $suffix++;
            }

            $group->forceFill([
                'GROUP_CODE' => $disabledCode,
                'GROUP_DISABLED' => '1',
                'GROUP_VERSION' => ((int) $group->GROUP_VERSION) + 1,
                'UPDATED_AT' => now(),
            ])->save();

            return $group->refresh();
        });
        app(AuditService::class)->record('GROUP_DISABLE', 'SECURITY', 'SYS_GROUPS', 'SUCCESS', ['group_id' => $groupId]);
        return $disabled;
    }

    public function enable(int $groupId): SysGroup
    {
        $this->authorize('UPDATE');

        $enabled = DB::transaction(static function () use ($groupId): SysGroup {
            $group = SysGroup::query()->whereKey($groupId)->lockForUpdate()->firstOrFail();
            if ((string) $group->GROUP_DISABLED === '0') {
                return $group;
            }

            $code = preg_replace('/^DEL-(?:[0-9]+-)?/i', '', (string) $group->GROUP_CODE);
            if (!is_string($code) || $code === '' || self::codeExists($code, $groupId)) {
                throw ValidationException::withMessages([
                    'groupCode' => 'No se puede rehabilitar el grupo porque su código ya existe o no es válido.',
                ]);
            }

            $group->forceFill([
                'GROUP_CODE' => $code,
                'GROUP_DISABLED' => '0',
                'GROUP_VERSION' => ((int) $group->GROUP_VERSION) + 1,
                'UPDATED_AT' => now(),
            ])->save();

            return $group->refresh();
        });
        app(AuditService::class)->record('GROUP_ENABLE', 'SECURITY', 'SYS_GROUPS', 'SUCCESS', ['group_id' => $groupId]);
        return $enabled;
    }

    public function permissions(int $groupId): array
    {
        $this->authorize('LIST', 'SYS_GROUP_PERMISSIONS');
        return DB::table('SYS_GROUP_PERMISSIONS')->where('GROUP_ID', $groupId)->orderBy('RESOURCE')->orderBy('ACTION')->get()->all();
    }

    public function savePermission(int $groupId, array $data): void
    {
        $this->authorize('UPDATE', 'SYS_GROUP_PERMISSIONS');
        $resource = strtoupper(trim((string) ($data['RESOURCE'] ?? '')));
        $action = strtoupper(trim((string) ($data['ACTION'] ?? '')));
        $effect = strtoupper(trim((string) ($data['EFFECT'] ?? '')));
        $scope = strtoupper(trim((string) ($data['SCOPE'] ?? 'GLOBAL')));
        if (!preg_match('/^[A-Z0-9_*]{1,128}$/', $resource) || !in_array($action, ['CREATE', 'READ', 'UPDATE', 'DELETE', 'LIST', 'DISABLE', '*'], true) || !in_array($effect, ['ALLOW', 'DENY'], true) || !in_array($scope, ['GLOBAL', 'BRANCH'], true)) {
            throw ValidationException::withMessages(['permission' => 'El permiso no tiene un formato válido.']);
        }
        if ($scope === 'BRANCH' && (int) ($data['BRANCH_ID'] ?? 0) <= 0) {
            throw ValidationException::withMessages(['permission' => 'Un permiso de alcance BRANCH requiere una sucursal válida.']);
        }
        DB::transaction(function () use ($groupId, $resource, $action, $effect, $scope, $data): void {
            $group = SysGroup::query()->whereKey($groupId)->lockForUpdate()->firstOrFail();
            if ((string) $group->GROUP_DISABLED === '1') throw ValidationException::withMessages(['permission' => 'No se pueden modificar permisos de un grupo deshabilitado.']);
            $query = DB::table('SYS_GROUP_PERMISSIONS')->where('GROUP_ID', $groupId)->where('RESOURCE', $resource)->where('ACTION', $action)->where('SCOPE', $scope);
            if ($scope === 'BRANCH') $query->where('BRANCH_ID', (int) $data['BRANCH_ID']); else $query->whereNull('BRANCH_ID');
            $existing = $query->lockForUpdate()->first();
            $values = ['EFFECT' => $effect, 'UPDATED_AT' => now(), 'CONDITIONS_JSON' => null];
            if ($existing) $query->update($values);
            else DB::table('SYS_GROUP_PERMISSIONS')->insert($values + ['GROUP_ID' => $groupId, 'RESOURCE' => $resource, 'ACTION' => $action, 'SCOPE' => $scope, 'BRANCH_ID' => $scope === 'BRANCH' ? (int) $data['BRANCH_ID'] : null, 'CREATED_AT' => now()]);
        });
    }

    private function authorize(string $action, string $resource = 'SYS_GROUPS'): void
    {
        $user = Auth::user();
        if (!$user instanceof Authenticatable || (string) $user->getAttribute('ROLE') !== 'GLOBAL_ADMIN') {
            throw new RuntimeException('GROUP-AUTH-001');
        }

        $now = now();
        $permissions = DB::table('SYS_USER_GROUPS as user_groups')
            ->join('SYS_GROUPS as groups', 'groups.GROUP_ID', '=', 'user_groups.GROUP_ID')
            ->join('SYS_GROUP_PERMISSIONS as permissions', 'permissions.GROUP_ID', '=', 'groups.GROUP_ID')
            ->where('user_groups.USERS_ID', $user->getAuthIdentifier())
            ->where('user_groups.ACTIVE', '1')
            ->where('groups.GROUP_DISABLED', '0')
            ->whereIn('permissions.RESOURCE', [$resource, '*'])
            ->whereIn('permissions.ACTION', [$action, '*'])
            ->where('permissions.SCOPE', 'GLOBAL')
            ->where(function ($query) use ($now): void {
                $query->whereNull('permissions.VALID_FROM')
                    ->orWhere('permissions.VALID_FROM', '<=', $now);
            })
            ->where(function ($query) use ($now): void {
                $query->whereNull('permissions.VALID_UNTIL')
                    ->orWhere('permissions.VALID_UNTIL', '>=', $now);
            })
            ->pluck('permissions.EFFECT')
            ->map(static fn ($effect): string => strtoupper((string) $effect));

        if ($permissions->contains('DENY') || !$permissions->contains('ALLOW')) {
            throw new RuntimeException('GROUP-AUTH-002');
        }
    }

    private function validateInput(array $data, ?SysGroup $current, bool $creating): void
    {
        $code = trim((string) ($data['GROUP_CODE'] ?? ''));
        $name = trim((string) ($data['GROUP_NAME'] ?? ''));

        if (!preg_match(self::GROUP_CODE_PATTERN, $code) || str_starts_with(strtoupper($code), 'DEL-')) {
            throw ValidationException::withMessages([
                'groupCode' => 'El código debe tener entre 3 y 60 caracteres alfanuméricos, guion o guion bajo, y no puede comenzar con DEL-.',
            ]);
        }
        if ($name === '' || mb_strlen($name) > 60) {
            throw ValidationException::withMessages([
                'groupName' => 'El nombre es obligatorio y no puede superar 60 caracteres.',
            ]);
        }
        if (!$creating && $current !== null && (string) $current->GROUP_DISABLED === '1') {
            throw ValidationException::withMessages([
                'groupCode' => 'Un grupo deshabilitado debe rehabilitarse antes de modificar sus datos.',
            ]);
        }
        if (self::codeExists($code, $current?->GROUP_ID)) {
            throw ValidationException::withMessages([
                'groupCode' => 'El código de grupo ya está registrado.',
            ]);
        }
    }

    private static function codeExists(string $code, mixed $exceptId = null): bool
    {
        return SysGroup::query()
            ->whereRaw('LOWER(GROUP_CODE) = LOWER(?)', [$code])
            ->when($exceptId !== null, static fn ($query) => $query->where('GROUP_ID', '<>', $exceptId))
            ->exists();
    }

    private static function nullableText(mixed $value): ?string
    {
        $text = trim((string) ($value ?? ''));
        return $text === '' ? null : mb_substr($text, 0, 255);
    }
}
