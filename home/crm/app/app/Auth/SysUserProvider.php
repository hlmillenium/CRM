<?php

namespace App\Auth;

use App\Models\SysUser;
use Illuminate\Contracts\Auth\Authenticatable as UserContract;
use Illuminate\Contracts\Auth\UserProvider;
use Illuminate\Contracts\Hashing\Hasher;
use Illuminate\Support\Facades\DB;

final class SysUserProvider implements UserProvider
{
    public function __construct(private Hasher $hasher)
    {
    }

    public function retrieveById($identifier): ?UserContract
    {
        $row = DB::table('SYS_USERS')->where('USERS_ID', $identifier)->first();
        return $row ? new SysUser((array) $row) : null;
    }

    public function retrieveByToken($identifier, $token): ?UserContract
    {
        return null;
    }

    public function updateRememberToken(UserContract $user, $token): void
    {
        // CRM no habilita remember-me para evitar sesiones persistentes.
    }

    public function retrieveByCredentials(array $credentials): ?UserContract
    {
        $loginId = trim((string) ($credentials['LOGIN_ID'] ?? ''));
        if ($loginId === '') {
            return null;
        }

        $row = DB::table('SYS_USERS')
            ->whereRaw('LOWER(LOGIN_ID) = LOWER(?)', [$loginId])
            ->where('USER_DISABLED', '0')
            ->first();

        return $row ? new SysUser((array) $row) : null;
    }

    public function validateCredentials(UserContract $user, array $credentials): bool
    {
        $plain = (string) ($credentials['password'] ?? '');
        return $plain !== '' && password_verify($plain, $user->getAuthPassword());
    }

    public function rehashPasswordIfRequired(UserContract $user, array $credentials, bool $force = false): void
    {
        // La política CRM exige password_hash/password_verify; no se rehashifica
        // automáticamente hasta definir la política de migración de hashes.
    }
}
