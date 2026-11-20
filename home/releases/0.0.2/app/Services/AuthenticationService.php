<?php

namespace App\Services;

use App\Models\SysUser;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

final class AuthenticationService
{
    private const PRIVILEGED_ROLES = ['GLOBAL_ADMIN', 'BRANCH_ADMIN'];

    public static function requiresPasswordChange(string $flag, ?string $changedAt): bool
    {
        return $flag === '1' || $changedAt === null
            || Carbon::parse($changedAt, 'UTC')->addDays(365)->lessThanOrEqualTo(now('UTC'));
    }

    public static function canEnterBranchRecovery(string $role, string $scope): bool
    {
        return $role === 'GLOBAL_ADMIN' && $scope === 'GLOBAL';
    }

    public function attempt(string $loginId, string $password, ?int $reauthUserId = null): ?SysUser
    {
        return DB::transaction(function () use ($loginId, $password, $reauthUserId): ?SysUser {
            $query = DB::table('SYS_USERS');
            $user = $reauthUserId === null
                ? $query->whereRaw('LOWER(LOGIN_ID) = LOWER(?)', [trim($loginId)])->lockForUpdate()->first()
                : $query->where('USERS_ID', $reauthUserId)->lockForUpdate()->first();

            if ($user === null || (string) $user->USER_DISABLED !== '0' || (string) $user->AUTH_ADMIN_LOCKED === '1') {
                return null;
            }

            if ($reauthUserId !== null) {
                if (!in_array((string) $user->ROLE, self::PRIVILEGED_ROLES, true)) {
                    return null;
                }

                if (!hash_equals(mb_strtolower((string) $user->LOGIN_ID), mb_strtolower(trim($loginId)))
                    || !password_verify($password, (string) $user->USER_PASS)) {
                    DB::table('SYS_USERS')->where('USERS_ID', $user->USERS_ID)->update([
                        'AUTH_ADMIN_LOCKED' => '1',
                        'SESSION_VERSION' => DB::raw('CASE WHEN SESSION_VERSION >= 18446744073709551615 THEN 1 ELSE SESSION_VERSION + 1 END'),
                    ]);
                    app(AuditService::class)->record('IP_REAUTH_ADMIN_LOCK', 'SECURITY', 'SYS_USERS', 'REJECTED', [
                        'user_id' => (int) $user->USERS_ID,
                    ]);
                    app(PrivilegedReauthenticationNotifier::class)->notify((int) $user->USERS_ID);
                    return null;
                }
            } else {
                if ($user->AUTH_LOCKED_UNTIL !== null && Carbon::parse($user->AUTH_LOCKED_UNTIL, 'UTC')->isFuture()) {
                    return null;
                }

                if ((int) $user->AUTH_LOCK_STAGE >= 2) {
                    DB::table('SYS_USERS')->where('USERS_ID', $user->USERS_ID)->update([
                        'AUTH_LOCKED_UNTIL' => null,
                        'AUTH_ADMIN_LOCKED' => '1',
                    ]);
                    app(AuditService::class)->record('LOGIN_ADMIN_LOCK', 'SECURITY', 'SYS_USERS', 'REJECTED', [
                        'user_id' => (int) $user->USERS_ID,
                    ]);
                    return null;
                }

                if (!password_verify($password, (string) $user->USER_PASS)) {
                    $this->recordFailure($user);
                    return null;
                }
            }

            DB::table('SYS_USERS')->where('USERS_ID', $user->USERS_ID)->update([
                'AUTH_FAILED_ATTEMPTS' => 0,
                'AUTH_LOCKED_UNTIL' => null,
                'AUTH_LOCK_STAGE' => 0,
                'SESSION_VERSION' => DB::raw('CASE WHEN SESSION_VERSION >= 18446744073709551615 THEN 1 ELSE SESSION_VERSION END'),
            ]);

            return new SysUser((array) DB::table('SYS_USERS')->where('USERS_ID', $user->USERS_ID)->first());
        });
    }

    private function recordFailure(object $user): void
    {
        $stage = (int) $user->AUTH_LOCK_STAGE;
        $attempts = (int) $user->AUTH_FAILED_ATTEMPTS + 1;
        $updates = ['AUTH_FAILED_ATTEMPTS' => $attempts];
        if (($stage === 0 && $attempts >= 5) || ($stage === 1 && $attempts >= 10)) {
            $minutes = $stage === 0 ? 15 : 30;
            $updates['AUTH_LOCKED_UNTIL'] = now('UTC')->addMinutes($minutes);
            $updates['AUTH_LOCK_STAGE'] = $stage + 1;
            app(AuditService::class)->record('LOGIN_TEMPORARY_LOCK', 'SECURITY', 'SYS_USERS', 'REJECTED', [
                'user_id' => (int) $user->USERS_ID,
                'minutes' => $minutes,
            ]);
        }
        DB::table('SYS_USERS')->where('USERS_ID', $user->USERS_ID)->update($updates);
    }
}
