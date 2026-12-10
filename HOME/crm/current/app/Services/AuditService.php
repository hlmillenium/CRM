<?php

namespace App\Services;

use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Throwable;

final class AuditService
{
    public function record(string $action, string $type, ?string $table, string $result = 'SUCCESS', array $info = [], ?int $branchId = null): void
    {
        try {
            $user = Auth::user();
            DB::table('SYS_AUDIT_LOGS')->insert([
                'BRANCH_ID' => $branchId ?? (session('crm.audit_branch_id') ?: null),
                'AUDIT_APP' => 'COMMON',
                'AUDIT_ACTION' => substr($action, 0, 80),
                'AUDIT_TYPE' => substr($type, 0, 30),
                'AUDIT_TABLE' => $table,
                'AUDIT_USER' => $user?->getAttribute('LOGIN_ID'),
                'AUDIT_ROLE' => $user?->getAttribute('ROLE'),
                'AUDIT_INFO' => $info === [] ? null : json_encode($info, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
                'AUDIT_RESULT' => substr($result, 0, 20),
                'AUDIT_REQUEST_ID' => (string) Str::uuid(),
                'AUDIT_IP' => request()->ip(),
                'AUDIT_URI' => substr(request()->path(), 0, 255),
                'AUDIT_METHOD' => request()->method(),
            ]);
        } catch (Throwable) {
            // La auditoría no debe exponer secretos ni convertir un mensaje seguro en una traza.
        }
    }
}
