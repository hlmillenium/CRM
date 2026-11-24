<?php

namespace App\Services;

use App\Models\SysUser;

final class PrivilegeService
{
    public function __construct(private AuthorizationService $authorization)
    {
    }

    public function decodeFor(SysUser $user): array
    {
        return $this->authorization->context($user);
    }

    /**
     * Devuelve las sucursales activas de CRM Servicio autorizadas para el usuario.
     * La vista consolidada se representa fuera de la base, únicamente en sesión.
     */
    public function activeBranchesFor(SysUser $user, array $privileges): array
    {
        return $this->authorization->activeBranchesFor($user, $privileges);
    }
}
