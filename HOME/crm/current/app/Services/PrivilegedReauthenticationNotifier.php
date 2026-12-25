<?php

namespace App\Services;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class PrivilegedReauthenticationNotifier
{
    public function notify(int $pausedUserId): void
    {
        $requestId = (string) Str::uuid();

        try {
            DB::transaction(function () use ($pausedUserId, $requestId): void {
                $pausedUser = DB::table('SYS_USERS')
                    ->select(['USERS_ID', 'LOGIN_ID', 'NAME', 'ROLE', 'BRANCH_ID'])
                    ->where('USERS_ID', $pausedUserId)
                    ->first();
                if ($pausedUser === null) {
                    return;
                }

                $administrators = DB::table('SYS_USERS')
                    ->select(['USERS_ID', 'USR_EMAIL'])
                    ->where('ROLE', 'GLOBAL_ADMIN')
                    ->where('USER_DISABLED', '0')
                    ->where('AUTH_ADMIN_LOCKED', '0')
                    ->whereNotNull('USR_EMAIL')
                    ->where('USR_EMAIL', '<>', '')
                    ->orderBy('USERS_ID')
                    ->get();

                foreach ($administrators as $administrator) {
                    $recipientEmail = trim((string) $administrator->USR_EMAIL);
                    if (!filter_var($recipientEmail, FILTER_VALIDATE_EMAIL)) {
                        continue;
                    }

                    $taskRequestId = (string) Str::uuid();
                    $emailRequestId = (string) Str::uuid();
                    $taskId = DB::table('SYS_USER_TASKS')->insertGetId([
                        'ASSIGNED_TO_USERS_ID' => (int) $administrator->USERS_ID,
                        'BRANCH_ID' => (int) $pausedUser->BRANCH_ID,
                        'CREATOR_TYPE' => 'SYSTEM',
                        'CREATOR_COMPONENT' => 'AUTH',
                        'CREATOR_EVENT' => 'PRIVILEGED_REAUTHENTICATION_FAILED',
                        'CREATOR_REQUEST_ID' => $requestId,
                        'TASK_REQUEST_ID' => $taskRequestId,
                        'TASK_TYPE' => 'SECURITY_REVIEW',
                        'TASK_TITLE' => 'Revisar acceso privilegiado pausado',
                        'TASK_DESCRIPTION' => 'Una cuenta privilegiada fue pausada tras fallar su reautenticación. Verifique el evento y aplique el procedimiento administrativo aprobado.',
                        'TASK_STATUS' => 'PENDING',
                        'TASK_PRIORITY' => 1,
                        'REFERENCE_TYPE' => 'SYS_USERS',
                        'REFERENCE_ID' => $pausedUserId,
                        'TASK_DATA' => json_encode([
                            'login_id' => (string) $pausedUser->LOGIN_ID,
                            'role' => (string) $pausedUser->ROLE,
                        ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR),
                        'CREATED_BY_USERS_ID' => null,
                        'CREATED_AT' => now('UTC'),
                        'UPDATED_AT' => now('UTC'),
                    ], 'TASK_ID');

                    DB::table('SYS_USER_TASK_EMAILS')->insert([
                        'TASK_ID' => $taskId,
                        'EMAIL_REQUEST_ID' => $emailRequestId,
                        'RECIPIENT_EMAIL' => $recipientEmail,
                        'EMAIL_STATUS' => 'PENDING',
                        'EMAIL_ATTEMPTS' => 0,
                        'CREATED_AT' => now('UTC'),
                        'UPDATED_AT' => now('UTC'),
                    ]);
                }
            });
        } catch (\Throwable) {
            app(AuditService::class)->record(
                'IP_REAUTH_NOTIFICATION_QUEUE_FAILED',
                'SECURITY',
                'SYS_USER_TASKS',
                'REJECTED',
                ['user_id' => $pausedUserId, 'request_id' => $requestId]
            );
        }
    }
}
