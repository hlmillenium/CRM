<?php

namespace App\Services;

use App\Models\SysUser;
use Illuminate\Support\Facades\DB;

final class AuthorizationService
{
    private const GLOBAL_ROLES = ['GLOBAL_ADMIN', 'GLOBAL_USER', 'GENERAL_MANAGER', 'BACKUP_OPERATOR'];

    public function context(SysUser $user): array
    {
        $role = (string) $user->getAttribute('ROLE');
        $scope = in_array($role, self::GLOBAL_ROLES, true) ? 'GLOBAL' : 'BRANCH';
        $branchIds = $scope === 'GLOBAL'
            ? DB::table('GLO_BRANCHES')->where('DIVISION_ID', 2)->where('BCH_DISABLED', '0')->pluck('BRANCH_ID')->map(fn ($id): int => (int) $id)->all()
            : DB::table('SYS_USER_BRANCHES')->where('USERS_ID', $user->getKey())->where('ACTIVE', '1')->where(fn ($q) => $q->whereNull('VALID_FROM')->orWhere('VALID_FROM', '<=', now()))->where(fn ($q) => $q->whereNull('VALID_UNTIL')->orWhere('VALID_UNTIL', '>=', now()))->pluck('BRANCH_ID')->map(fn ($id): int => (int) $id)->all();

        return ['ROLE' => $role, 'SCOPE' => $scope, 'BRANCH_IDS' => $branchIds, 'TABLES' => $this->permissions($user)];
    }

    public function permissions(SysUser $user): array
    {
        $rows = $this->permissionRows($user)->get();
        $resolved = [];
        foreach ($rows as $row) {
            $resource = strtoupper((string) $row->RESOURCE);
            $action = strtoupper((string) $row->ACTION);
            $resolved[$resource] ??= [];
            if (strtoupper((string) $row->EFFECT) === 'DENY') {
                $resolved[$resource][$action] = 'DENY';
            } elseif (($resolved[$resource][$action] ?? null) !== 'DENY') {
                $resolved[$resource][$action] = 'ALLOW';
            }
        }
        $resolved = array_map(static fn (array $actions): array => array_keys(array_filter($actions, static fn (string $effect): bool => $effect === 'ALLOW')), $resolved);
        return array_filter($resolved, static fn (array $actions): bool => $actions !== []);
    }

    public function allows(SysUser $user, string $resource, string $action, ?int $branchId = null): bool
    {
        $query = $this->permissionRows($user)->whereIn('permissions.RESOURCE', [strtoupper($resource), '*'])->whereIn('permissions.ACTION', [strtoupper($action), '*']);
        if ($branchId !== null && $branchId > 0) {
            $query->where(function ($q) use ($branchId): void { $q->whereNull('permissions.BRANCH_ID')->orWhere('permissions.BRANCH_ID', $branchId); });
        }
        $effects = $query->pluck('permissions.EFFECT')->map(fn ($effect): string => strtoupper((string) $effect));
        return !$effects->contains('DENY') && $effects->contains('ALLOW');
    }

    public function activeBranchesFor(SysUser $user, array $context): array
    {
        $query = DB::table('GLO_BRANCHES')->select(['BRANCH_ID', 'BCH_NAME', 'DIVISION_ID', 'BCH_TIMEZONE'])->where('DIVISION_ID', 2)->where('BCH_DISABLED', '0')->orderBy('BRANCH_ID');
        if (($context['SCOPE'] ?? null) !== 'GLOBAL') {
            $ids = array_values(array_filter(array_map('intval', $context['BRANCH_IDS'] ?? []), fn (int $id): bool => $id > 0));
            if ($ids === []) return [];
            $query->whereIn('BRANCH_ID', $ids);
        }
        return $query->get()->map(static fn ($branch): array => ['BRANCH_ID' => (int) $branch->BRANCH_ID, 'BCH_NAME' => (string) $branch->BCH_NAME, 'DIVISION_ID' => (int) $branch->DIVISION_ID, 'BCH_TIMEZONE' => (string) $branch->BCH_TIMEZONE])->all();
    }

    private function permissionRows(SysUser $user)
    {
        $now = now();
        return DB::table('SYS_USER_GROUPS as user_groups')
            ->join('SYS_GROUPS as groups', 'groups.GROUP_ID', '=', 'user_groups.GROUP_ID')
            ->join('SYS_GROUP_PERMISSIONS as permissions', 'permissions.GROUP_ID', '=', 'groups.GROUP_ID')
            ->where('user_groups.USERS_ID', $user->getKey())->where('user_groups.ACTIVE', '1')->where('groups.GROUP_DISABLED', '0')
            ->where(fn ($q) => $q->whereNull('user_groups.VALID_FROM')->orWhere('user_groups.VALID_FROM', '<=', $now))
            ->where(fn ($q) => $q->whereNull('user_groups.VALID_UNTIL')->orWhere('user_groups.VALID_UNTIL', '>=', $now))
            ->where(fn ($q) => $q->whereNull('permissions.VALID_FROM')->orWhere('permissions.VALID_FROM', '<=', $now))
            ->where(fn ($q) => $q->whereNull('permissions.VALID_UNTIL')->orWhere('permissions.VALID_UNTIL', '>=', $now));
    }
}
