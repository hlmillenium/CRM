<?php

namespace Tests\Unit;

use App\Models\SysUser;
use App\Services\AuthorizationService;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

final class authorization_service_test extends TestCase
{
    protected bool $usesCrmDatabaseTransaction = true;

    protected function setUp(): void
    {
        parent::setUp();

        DB::table('GLO_BRANCHES')->insert([
            $this->branch(900001, 'T001', 'Casa central', '0'),
            $this->branch(900002, 'T002', 'Deshabilitada', '1'),
        ]);
        DB::table('SYS_USERS')->insert($this->user());
        DB::table('SYS_GROUPS')->insert([
            'GROUP_ID' => 1, 'GROUP_CODE' => 'OPERADORES', 'GROUP_NAME' => 'Operadores',
            'GROUP_DISABLED' => '0', 'GROUP_VERSION' => 1,
        ]);
        DB::table('SYS_USER_GROUPS')->insert(['USERS_ID' => 1, 'GROUP_ID' => 1, 'ACTIVE' => '1']);
        DB::table('SYS_USER_BRANCHES')->insert(['USERS_ID' => 1, 'BRANCH_ID' => 900001, 'ACTIVE' => '1']);
    }

    public function test_explicit_deny_prevails_over_allow(): void
    {
        DB::table('SYS_GROUP_PERMISSIONS')->insert([
            ['GROUP_ID' => 1, 'RESOURCE' => 'SYS_USERS', 'ACTION' => 'LIST', 'EFFECT' => 'ALLOW', 'SCOPE' => 'GLOBAL', 'BRANCH_ID' => 900001],
            ['GROUP_ID' => 1, 'RESOURCE' => 'SYS_USERS', 'ACTION' => 'LIST', 'EFFECT' => 'DENY', 'SCOPE' => 'GLOBAL', 'BRANCH_ID' => 900001],
        ]);

        self::assertFalse(app(AuthorizationService::class)->allows($this->sysUser(), 'SYS_USERS', 'LIST'));
        self::assertSame([], app(AuthorizationService::class)->permissions($this->sysUser()));
    }

    public function test_undeclared_permission_is_denied(): void
    {
        DB::table('SYS_GROUP_PERMISSIONS')->insert([
            'GROUP_ID' => 1, 'RESOURCE' => 'SYS_USERS', 'ACTION' => 'READ', 'EFFECT' => 'ALLOW', 'SCOPE' => 'GLOBAL', 'BRANCH_ID' => 900001,
        ]);

        self::assertFalse(app(AuthorizationService::class)->allows($this->sysUser(), 'SYS_USERS', 'DELETE'));
    }

    public function test_global_context_returns_only_active_service_branches(): void
    {
        $context = app(AuthorizationService::class)->context($this->sysUser());
        $branches = app(AuthorizationService::class)->activeBranchesFor($this->sysUser(), $context);

        self::assertSame('GLOBAL', $context['SCOPE']);
        $branchIds = array_column($branches, 'BRANCH_ID');
        self::assertContains(900001, $branchIds);
        self::assertNotContains(900002, $branchIds);
        self::assertNotEmpty($branches);
        self::assertSame(['0'], array_values(array_unique(DB::table('GLO_BRANCHES')->whereIn('BRANCH_ID', $branchIds)->pluck('BCH_DISABLED')->all())));
    }

    /** @return array<string, mixed> */
    private function branch(int $id, string $code, string $name, string $disabled): array
    {
        return [
            'BRANCH_ID' => $id, 'BCH_ID' => $code, 'DIVISION_ID' => '2', 'BCH_HQ' => '0',
            'BCH_COUNTRY' => 'AR', 'BCH_LANGUAGE' => 'ES', 'BCH_NAME' => $name,
            'BCH_ADRESS' => '', 'BCH_CONTACT' => '', 'BCH_TAX_INFO' => '',
            'BCH_DISABLED' => $disabled, 'BCH_TIMEZONE' => 'America/Argentina/Buenos_Aires',
            'BCH_DEF_CST_MODE' => '0',
            'BCH_DEF_CST_MAIN' => 0,
            'BCH_DEF_CST_BAL' => 0,
            'BCH_DEF_CST_BAL_MODE' => '0',
            'BCH_DEF_CURRENCY' => 0,
            'BCH_DEF_CURRENCY_MODE' => '0',
        ];
    }

    private function sysUser(): SysUser
    {
        return new SysUser($this->user());
    }

    /** @return array<string, mixed> */
    private function user(): array
    {
        return [
            'USERS_ID' => 1, 'LOGIN_ID' => 'operador1', 'ROLE' => 'GLOBAL_USER', 'BRANCH_ID' => 900001,
            'NAME' => 'Operador', 'USR_EMAIL' => 'operador1@example.test', 'USER_PASS' => password_hash('secret', PASSWORD_DEFAULT),
            'USER_DISABLED' => '0', 'AUTH_ADMIN_LOCKED' => '0', 'AUTH_FAILED_ATTEMPTS' => 0,
            'AUTH_LOCKED_UNTIL' => null, 'AUTH_LOCK_STAGE' => 0, 'SESSION_VERSION' => 1,
            'REQUIERES_PSW_CHANGE' => '0', 'PASSWORD_CHANGED_AT' => now(),
        ];
    }
}
