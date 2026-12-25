<?php

namespace Tests\Unit;

use App\Services\AuthenticationService;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

final class authentication_service_test extends TestCase
{
    protected bool $usesCrmDatabaseTransaction = true;

    protected function setUp(): void
    {
        parent::setUp();

        DB::table('GLO_BRANCHES')->insert([
            'BRANCH_ID' => 900001,
            'BCH_ID' => 'T001',
            'DIVISION_ID' => 2,
            'BCH_HQ' => '0',
            'BCH_COUNTRY' => 'AR',
            'BCH_LANGUAGE' => 'ES',
            'BCH_NAME' => 'Sucursal de prueba',
            'BCH_ADRESS' => '',
            'BCH_CONTACT' => '',
            'BCH_TAX_INFO' => '',
            'BCH_DISABLED' => '0',
            'BCH_TIMEZONE' => 'America/Argentina/Buenos_Aires',
            'BCH_DEF_STK_PR_MODE' => '0',
            'BCH_DEF_CST_MODE' => '0',
            'BCH_DEF_CST_MAIN' => 0,
            'BCH_DEF_CST_BAL' => 0,
            'BCH_DEF_CST_BAL_MODE' => '0',
            'BCH_DEF_CURRENCY' => 0,
            'BCH_DEF_CURRENCY_MODE' => '0',
        ]);
    }

    public function test_authenticates_an_enabled_user_with_a_valid_password(): void
    {
        DB::table('SYS_USERS')->insert($this->user(['USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT)]));

        $user = app(AuthenticationService::class)->attempt('operador1', 'Valid-Password-123');

        self::assertNotNull($user);
        self::assertSame(1, (int) $user->getKey());
    }

    public function test_rejects_a_disabled_user(): void
    {
        DB::table('SYS_USERS')->insert($this->user([
            'USER_DISABLED' => '1',
            'USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT),
        ]));

        self::assertNull(app(AuthenticationService::class)->attempt('operador1', 'Valid-Password-123'));
    }

    public function test_locks_after_five_failed_attempts(): void
    {
        DB::table('SYS_USERS')->insert($this->user(['USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT)]));

        for ($attempt = 1; $attempt <= 5; $attempt++) {
            self::assertNull(app(AuthenticationService::class)->attempt('operador1', 'incorrecta'));
        }

        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertSame(1, (int) $row->AUTH_LOCK_STAGE);
        self::assertNotNull($row->AUTH_LOCKED_UNTIL);
    }

    public function test_failed_privileged_reauthentication_pauses_the_same_account(): void
    {
        DB::table('SYS_USERS')->insert($this->user([
            'ROLE' => 'GLOBAL_ADMIN',
            'USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT),
        ]));
        $administratorId = DB::table('SYS_USERS')->insertGetId($this->user([
            'USERS_ID' => null,
            'LOGIN_ID' => 'adminnotify',
            'ROLE' => 'GLOBAL_ADMIN',
            'NAME' => 'Administrador de aviso',
            'USR_EMAIL' => 'adminnotify@example.test',
        ]), 'USERS_ID');

        self::assertNull(app(AuthenticationService::class)->attempt('operador1', 'incorrecta', 1));

        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertSame('1', (string) $row->AUTH_ADMIN_LOCKED);
        self::assertSame(0, (int) $row->AUTH_FAILED_ATTEMPTS);
        self::assertDatabaseHas('SYS_USER_TASKS', [
            'ASSIGNED_TO_USERS_ID' => $administratorId,
            'CREATOR_EVENT' => 'PRIVILEGED_REAUTHENTICATION_FAILED',
            'REFERENCE_ID' => 1,
        ]);
        self::assertDatabaseHas('SYS_USER_TASK_EMAILS', [
            'RECIPIENT_EMAIL' => 'adminnotify@example.test',
            'EMAIL_STATUS' => 'PENDING',
        ]);
    }

    public function test_successful_privileged_reauthentication_returns_the_bound_account(): void
    {
        DB::table('SYS_USERS')->insert($this->user([
            'ROLE' => 'GLOBAL_ADMIN',
            'USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT),
        ]));

        $user = app(AuthenticationService::class)->attempt('operador1', 'Valid-Password-123', 1);

        self::assertNotNull($user);
        self::assertSame(1, (int) $user->getKey());
        self::assertSame('GLOBAL_ADMIN', $user->getAttribute('ROLE'));
    }

    public function test_regular_account_cannot_use_privileged_reauthentication_marker(): void
    {
        DB::table('SYS_USERS')->insert($this->user([
            'USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT),
        ]));

        self::assertNull(app(AuthenticationService::class)->attempt('operador1', 'incorrecta', 1));

        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertSame('0', (string) $row->AUTH_ADMIN_LOCKED);
        self::assertSame(0, (int) $row->AUTH_FAILED_ATTEMPTS);
    }

    public function test_only_global_admin_may_continue_to_branch_recovery_without_active_branches(): void
    {
        self::assertTrue(AuthenticationService::canEnterBranchRecovery('GLOBAL_ADMIN', 'GLOBAL'));
        self::assertFalse(AuthenticationService::canEnterBranchRecovery('GLOBAL_USER', 'GLOBAL'));
        self::assertFalse(AuthenticationService::canEnterBranchRecovery('BRANCH_ADMIN', 'BRANCH'));
    }

    /** @return array<string, mixed> */
    private function user(array $overrides = []): array
    {
        return array_replace([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'operador1',
            'ROLE' => 'BRANCH_USER',
            'BRANCH_ID' => 900001,
            'NAME' => 'Operador de prueba',
            'USR_EMAIL' => 'operador1@example.test',
            'USER_PASS' => password_hash('irrelevante', PASSWORD_DEFAULT),
            'USER_DISABLED' => '0',
            'AUTH_ADMIN_LOCKED' => '0',
            'AUTH_FAILED_ATTEMPTS' => 0,
            'AUTH_LOCKED_UNTIL' => null,
            'AUTH_LOCK_STAGE' => 0,
            'SESSION_VERSION' => 1,
            'REQUIERES_PSW_CHANGE' => '0',
            'PASSWORD_CHANGED_AT' => now(),
        ], $overrides);
    }
}
