<?php

namespace Tests\Livewire;

use App\Models\SysUser;
use App\Services\AuthenticationService;
use App\Services\PrivilegeService;
use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\Request;
use Illuminate\Session\Store;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

final class access_session_flows_test extends TestCase
{
    protected bool $usesCrmDatabaseTransaction = true;

    private Store $crmTestSession;
    private string $lastResponseBody = '';

    protected function setUp(): void
    {
        parent::setUp();

        $this->crmTestSession = app('session.store');
        $this->crmTestSession->start();
        Auth::forgetGuards();
        Auth::shouldUse('web');
        $this->crmTestSession->flush();
    }

    protected function tearDown(): void
    {
        Auth::forgetGuards();
        $this->crmTestSession->flush();

        parent::tearDown();
    }

    public function test_livewire_login_rejects_invalid_credentials_with_generic_code_and_audit(): void
    {
        $snapshot = $this->getSnapshot(route('login.form', absolute: false));

        $response = $this->postLivewireUpdate($snapshot, [
            ['method' => 'authenticate', 'params' => []],
        ], [
            'loginId' => 'unknown-user-123',
            'password' => 'Wrong-Password-123!',
        ]);

        self::assertSame(200, $response->getStatusCode());
        self::assertStringContainsString('00001', (string) $response->getContent());
        self::assertDatabaseHas('SYS_AUDIT_LOGS', [
            'AUDIT_ACTION' => 'LOGIN_FAILED',
            'AUDIT_RESULT' => 'REJECTED',
        ]);
        self::assertFalse(Auth::check());
        self::assertNull($this->crmTestSession->get('crm.branch_id'));
    }

    public function test_livewire_login_rejects_valid_credentials_without_effective_permissions(): void
    {
        $branchId = $this->createBranch('Permisos vacíos');
        $user = $this->createUser($branchId, 'BRANCH_USER', 'sinpermisos');
        $snapshot = $this->getSnapshot(route('login.form', absolute: false));

        $response = $this->postLivewireUpdate($snapshot, [
            ['method' => 'authenticate', 'params' => []],
        ], [
            'loginId' => (string) $user->getAttribute('LOGIN_ID'),
            'password' => 'Valid-Password-123!',
        ]);

        self::assertSame(200, $response->getStatusCode());
        self::assertStringContainsString('00001', (string) $response->getContent());
        self::assertFalse(Auth::check());
        self::assertNull($this->crmTestSession->get('crm.branch_id'));
        self::assertDatabaseHas('SYS_AUDIT_LOGS', [
            'AUDIT_ACTION' => 'LOGIN_FAILED',
            'AUDIT_RESULT' => 'REJECTED',
        ]);
    }

    public function test_livewire_login_with_one_authorized_branch_sets_session_and_audits_success(): void
    {
        $branchId = $this->createBranch('Sucursal autorizada');
        $user = $this->createUser($branchId, 'BRANCH_USER', 'operadoruno');
        $this->grantPermission($user, 'SERVICE_SVC_ORDERS', 'LIST');
        DB::table('SYS_USER_BRANCHES')->insert([
            'USERS_ID' => $user->getAttribute('USERS_ID'),
            'BRANCH_ID' => $branchId,
            'ACTIVE' => '1',
        ]);
        $snapshot = $this->getSnapshot(route('login.form', absolute: false));

        $response = $this->postLivewireUpdate($snapshot, [
            ['method' => 'authenticate', 'params' => []],
        ], [
            'loginId' => (string) $user->getAttribute('LOGIN_ID'),
            'password' => 'Valid-Password-123!',
        ]);

        self::assertSame(200, $response->getStatusCode());
        $payload = $response->getData(true);
        $effects = $payload['components'][0]['effects'] ?? [];
        $userRow = DB::table('SYS_USERS')->where('USERS_ID', $user->getAttribute('USERS_ID'))->first();
        $auditActions = DB::table('SYS_AUDIT_LOGS')
            ->where('AUDIT_USER', $user->getAttribute('LOGIN_ID'))
            ->pluck('AUDIT_ACTION')
            ->all();
        $diagnostics = sprintf(
            'effect_keys=%s; html_00001=%s; html_generic=%s; authenticated=%s; branch_set=%s; branch_zero=%s; login_pending=%s; user_locked=%s; failed_attempts=%d; session_version=%d; login_success_audit=%s; login_failed_audit=%s',
            implode(',', array_keys($effects)),
            str_contains((string) ($effects['html'] ?? ''), '00001') ? 'yes' : 'no',
            str_contains((string) ($effects['html'] ?? ''), 'No fue posible completar') ? 'yes' : 'no',
            Auth::check() ? 'yes' : 'no',
            $this->crmTestSession->get('crm.branch_id') === null ? 'no' : 'yes',
            $this->crmTestSession->get('crm.branch_id') === 0 ? 'yes' : 'no',
            (bool) $this->crmTestSession->get('crm.login_pending') ? 'yes' : 'no',
            (string) ($userRow->AUTH_ADMIN_LOCKED ?? '') === '1' ? 'yes' : 'no',
            (int) ($userRow->AUTH_FAILED_ATTEMPTS ?? 0),
            (int) ($userRow->SESSION_VERSION ?? 0),
            in_array('LOGIN_SUCCESS', $auditActions, true) ? 'yes' : 'no',
            in_array('LOGIN_FAILED', $auditActions, true) ? 'yes' : 'no'
        );
        self::assertSame(
            route('crm.dashboard'),
            $effects['redirect'] ?? null,
            $diagnostics
        );
        self::assertSame($branchId, (int) $this->crmTestSession->get('crm.branch_id'));
        self::assertSame($branchId, (int) $this->crmTestSession->get('crm.audit_branch_id'));
        self::assertFalse((bool) $this->crmTestSession->get('crm.login_pending'));
        self::assertSame(0, DB::table('GLO_BRANCHES')->where('BRANCH_ID', 0)->count());
        self::assertDatabaseHas('SYS_AUDIT_LOGS', [
            'AUDIT_ACTION' => 'LOGIN_SUCCESS',
            'AUDIT_RESULT' => 'SUCCESS',
        ]);
    }

    public function test_global_login_selects_consolidated_view_only_in_session(): void
    {
        $branchId = $this->createBranch('Sucursal global');
        $user = $this->createUser($branchId, 'GLOBAL_USER', 'globaluno');
        $this->grantPermission($user, 'SERVICE_SVC_ORDERS', 'LIST');
        $snapshot = $this->getSnapshot(route('login.form', absolute: false));

        $loginResponse = $this->postLivewireUpdate($snapshot, [
            ['method' => 'authenticate', 'params' => []],
        ], [
            'loginId' => (string) $user->getAttribute('LOGIN_ID'),
            'password' => 'Valid-Password-123!',
        ]);

        $loginPayload = $loginResponse->getData(true);
        $loginEffects = $loginPayload['components'][0]['effects'] ?? [];
        self::assertSame(
            route('crm.branch.select'),
            $loginEffects['redirect'] ?? null,
            'Effect keys=' . implode(',', array_keys($loginEffects))
                . '; pending=' . (string) $this->crmTestSession->get('crm.login_pending')
                . '; branch=' . var_export($this->crmTestSession->get('crm.branch_id'), true)
                . '; error=' . (str_contains((string) ($loginEffects['html'] ?? ''), '00001') ? 'generic' : 'none')
        );
        self::assertNull($this->crmTestSession->get('crm.branch_id'));
        self::assertTrue((bool) $this->crmTestSession->get('crm.login_pending'));

        $branchSnapshot = $this->getSnapshot(route('crm.branch.select', absolute: false));
        self::assertStringContainsString('Información Consolidada de CRM Servicio', (string) $this->lastResponseBody);
        $selectionResponse = $this->postLivewireUpdate($branchSnapshot, [
            ['method' => 'confirm', 'params' => []],
        ], [
            'selectedBranchId' => 0,
        ]);

        self::assertSame(200, $selectionResponse->getStatusCode());
        self::assertSame(route('crm.dashboard'), $selectionResponse->getData(true)['components'][0]['effects']['redirect'] ?? null);
        self::assertSame(0, (int) $this->crmTestSession->get('crm.branch_id'));
        self::assertNull($this->crmTestSession->get('crm.audit_branch_id'));
        self::assertFalse((bool) $this->crmTestSession->get('crm.login_pending'));
        self::assertSame(0, DB::table('GLO_BRANCHES')->where('BRANCH_ID', 0)->count());
        $audit = DB::table('SYS_AUDIT_LOGS')->where('AUDIT_ACTION', 'BRANCH_SELECTED')->first();
        self::assertNotNull($audit);
        self::assertNull($audit->BRANCH_ID);
        self::assertStringContainsString('"branch_id":0', (string) $audit->AUDIT_INFO);
    }

    public function test_branch_user_cannot_select_an_active_but_unauthorized_branch(): void
    {
        $authorizedBranch = $this->createBranch('Sucursal autorizada');
        $unauthorizedBranch = $this->createBranch('Sucursal no autorizada');
        $user = $this->createUser($authorizedBranch, 'BRANCH_USER', 'operadorbranch');
        $this->grantPermission($user, 'SERVICE_SVC_ORDERS', 'LIST');
        DB::table('SYS_USER_BRANCHES')->insert([
            'USERS_ID' => $user->getAttribute('USERS_ID'),
            'BRANCH_ID' => $authorizedBranch,
            'ACTIVE' => '1',
        ]);
        $this->authenticateForBranchSelection($user);
        $snapshot = $this->getSnapshot(route('crm.branch.select', absolute: false));

        $response = $this->postLivewireUpdate($snapshot, [
            ['method' => 'confirm', 'params' => []],
        ], [
            'selectedBranchId' => $unauthorizedBranch,
        ]);

        self::assertSame(200, $response->getStatusCode());
        $payload = $response->getData(true);
        self::assertStringContainsString(
            'La sucursal seleccionada no está autorizada.',
            (string) ($payload['components'][0]['effects']['html'] ?? '')
        );
        self::assertNull($this->crmTestSession->get('crm.branch_id'));
        self::assertTrue((bool) $this->crmTestSession->get('crm.login_pending'));
        self::assertSame(0, DB::table('SYS_AUDIT_LOGS')->where('AUDIT_ACTION', 'BRANCH_SELECTED')->count());
    }

    public function test_ip_change_binds_reauthentication_and_failed_global_admin_reauth_queues_review(): void
    {
        $branchId = $this->createBranch('Sucursal admin');
        $administrator = $this->createUser($branchId, 'GLOBAL_ADMIN', 'globaladminuno');
        $recipient = $this->createUser($branchId, 'GLOBAL_ADMIN', 'globaladmindos', 'notify-admin@example.test');
        $privileges = app(PrivilegeService::class)->decodeFor($administrator);
        Auth::guard('web')->login($administrator);
        $this->crmTestSession->put([
            'crm.privileges' => $privileges,
            'crm.session_version' => (string) $administrator->getAttribute('SESSION_VERSION'),
            'crm.remote_ip' => '127.0.0.1',
            'crm.last_activity_at' => now()->timestamp,
            'crm.requires_password_change' => false,
            'crm.entity' => 2,
            'crm.branch_id' => $branchId,
            'crm.branch_name' => 'Sucursal admin',
            'crm.audit_branch_id' => $branchId,
            'crm.login_pending' => false,
        ]);

        $dashboardResponse = $this->kernelRequest(route('crm.dashboard', absolute: false), 'GET', remoteIp: '127.0.0.2');

        self::assertSame(302, $dashboardResponse->getStatusCode());
        self::assertSame(route('login'), $dashboardResponse->headers->get('Location'));
        self::assertFalse(Auth::check());
        self::assertSame((int) $administrator->getAttribute('USERS_ID'), (int) $this->crmTestSession->get('crm.reauth_user_id'));
        self::assertDatabaseHas('SYS_AUDIT_LOGS', [
            'AUDIT_ACTION' => 'SESSION_IP_CHANGED',
            'AUDIT_RESULT' => 'REJECTED',
        ]);

        $loginSnapshot = $this->getSnapshot(route('login.form', absolute: false));
        $reauthResponse = $this->postLivewireUpdate($loginSnapshot, [
            ['method' => 'authenticate', 'params' => []],
        ], [
            'loginId' => (string) $administrator->getAttribute('LOGIN_ID'),
            'password' => 'Incorrect-Password-123!',
        ]);

        self::assertSame(200, $reauthResponse->getStatusCode());
        self::assertStringContainsString('00001', (string) $reauthResponse->getContent());
        self::assertNull($this->crmTestSession->get('crm.reauth_user_id'));
        $paused = DB::table('SYS_USERS')->where('USERS_ID', $administrator->getAttribute('USERS_ID'))->first();
        self::assertSame('1', (string) $paused->AUTH_ADMIN_LOCKED);
        self::assertDatabaseHas('SYS_USER_TASKS', [
            'ASSIGNED_TO_USERS_ID' => $recipient->getAttribute('USERS_ID'),
            'CREATOR_EVENT' => 'PRIVILEGED_REAUTHENTICATION_FAILED',
            'REFERENCE_ID' => $administrator->getAttribute('USERS_ID'),
            'TASK_STATUS' => 'PENDING',
        ]);
        self::assertDatabaseHas('SYS_USER_TASK_EMAILS', [
            'RECIPIENT_EMAIL' => 'notify-admin@example.test',
            'EMAIL_STATUS' => 'PENDING',
        ]);
    }

    public function test_failed_branch_admin_reauthentication_also_pauses_and_queues_review(): void
    {
        $branchId = $this->createBranch('Sucursal de branch admin');
        $branchAdministrator = $this->createUser($branchId, 'BRANCH_ADMIN', 'branchadminuno');
        $recipient = $this->createUser($branchId, 'GLOBAL_ADMIN', 'globalrecipient', 'notify-branch@example.test');

        self::assertNull(app(AuthenticationService::class)->attempt(
            (string) $branchAdministrator->getAttribute('LOGIN_ID'),
            'Incorrect-Password-123!',
            (int) $branchAdministrator->getAttribute('USERS_ID')
        ));

        $paused = DB::table('SYS_USERS')->where('USERS_ID', $branchAdministrator->getAttribute('USERS_ID'))->first();
        self::assertSame('1', (string) $paused->AUTH_ADMIN_LOCKED);
        self::assertDatabaseHas('SYS_USER_TASKS', [
            'ASSIGNED_TO_USERS_ID' => $recipient->getAttribute('USERS_ID'),
            'CREATOR_EVENT' => 'PRIVILEGED_REAUTHENTICATION_FAILED',
            'REFERENCE_ID' => $branchAdministrator->getAttribute('USERS_ID'),
            'TASK_STATUS' => 'PENDING',
        ]);
        self::assertDatabaseHas('SYS_USER_TASK_EMAILS', [
            'RECIPIENT_EMAIL' => 'notify-branch@example.test',
            'EMAIL_STATUS' => 'PENDING',
        ]);
    }

    private function createBranch(string $name): int
    {
        $branchId = random_int(910000, 999999);
        DB::table('GLO_BRANCHES')->insert([
            'BRANCH_ID' => $branchId,
            'BCH_ID' => 'T' . random_int(100, 999),
            'DIVISION_ID' => 2,
            'BCH_HQ' => '0',
            'BCH_COUNTRY' => 'AR',
            'BCH_LANGUAGE' => 'ES',
            'BCH_NAME' => $name,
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

        return $branchId;
    }

    private function createUser(int $branchId, string $role, string $loginId, string $email = 'test@example.test'): SysUser
    {
        $userId = DB::table('SYS_USERS')->insertGetId([
            'LOGIN_ID' => $loginId . random_int(1000, 9999),
            'ROLE' => $role,
            'BRANCH_ID' => $branchId,
            'NAME' => $loginId,
            'USR_EMAIL' => $email,
            'USER_PASS' => password_hash('Valid-Password-123!', PASSWORD_DEFAULT),
            'USER_DISABLED' => '0',
            'AUTH_ADMIN_LOCKED' => '0',
            'AUTH_FAILED_ATTEMPTS' => 0,
            'AUTH_LOCKED_UNTIL' => null,
            'AUTH_LOCK_STAGE' => 0,
            'SESSION_VERSION' => 1,
            'REQUIERES_PSW_CHANGE' => '0',
            'PASSWORD_CHANGED_AT' => now(),
        ], 'USERS_ID');

        return new SysUser((array) DB::table('SYS_USERS')->where('USERS_ID', $userId)->first());
    }

    private function grantPermission(SysUser $user, string $resource, string $action): void
    {
        $groupId = DB::table('SYS_GROUPS')->insertGetId([
            'GROUP_CODE' => 'TEST_' . random_int(100000, 999999),
            'GROUP_NAME' => 'Grupo de prueba',
            'GROUP_DISABLED' => '0',
            'GROUP_VERSION' => 1,
        ], 'GROUP_ID');

        DB::table('SYS_USER_GROUPS')->insert([
            'USERS_ID' => $user->getAttribute('USERS_ID'),
            'GROUP_ID' => $groupId,
            'ACTIVE' => '1',
        ]);
        DB::table('SYS_GROUP_PERMISSIONS')->insert([
            'GROUP_ID' => $groupId,
            'RESOURCE' => $resource,
            'ACTION' => $action,
            'EFFECT' => 'ALLOW',
            'SCOPE' => 'GLOBAL',
        ]);
    }

    private function authenticateForBranchSelection(SysUser $user): void
    {
        $privileges = app(PrivilegeService::class)->decodeFor($user);
        Auth::guard('web')->login($user);
        $this->crmTestSession->put([
            'crm.privileges' => $privileges,
            'crm.session_version' => (string) $user->getAttribute('SESSION_VERSION'),
            'crm.remote_ip' => '127.0.0.1',
            'crm.last_activity_at' => now()->timestamp,
            'crm.requires_password_change' => false,
            'crm.entity' => 2,
            'crm.login_pending' => true,
        ]);
    }

    private function getSnapshot(string $uri): string
    {
        $response = $this->kernelRequest($uri, 'GET');
        self::assertSame(200, $response->getStatusCode());
        $html = (string) $response->getContent();
        $this->lastResponseBody = $html;
        self::assertSame(1, preg_match('/wire:snapshot="([^"]+)"/', $html, $matches));

        return html_entity_decode($matches[1], ENT_QUOTES | ENT_HTML5, 'UTF-8');
    }

    private function postLivewireUpdate(string $snapshot, array $calls, array $updates)
    {
        return $this->kernelRequest(route('default-livewire.update', absolute: false), 'POST', [
            '_token' => $this->crmTestSession->token(),
            'components' => [[
                'snapshot' => $snapshot,
                'calls' => $calls,
                'updates' => $updates,
            ]],
        ], livewire: true);
    }

    private function kernelRequest(string $uri, string $method, array $payload = [], bool $livewire = false, string $remoteIp = '127.0.0.1')
    {
        Auth::shouldUse('web');
        $server = ['REMOTE_ADDR' => $remoteIp, 'HTTP_ACCEPT' => 'application/json'];
        if ($livewire) {
            $server['HTTP_X_LIVEWIRE'] = 'true';
            $server['HTTP_X_CSRF_TOKEN'] = $this->crmTestSession->token();
            $server['CONTENT_TYPE'] = 'application/json';
        }

        $content = $method === 'POST' ? json_encode($payload, JSON_THROW_ON_ERROR) : null;
        $request = Request::create($uri, $method, [], [], [], $server, $content);
        $request->setLaravelSession($this->crmTestSession);
        $request->setUserResolver(static fn (?string $guard = null) => Auth::guard($guard)->user());

        return app(Kernel::class)->handle($request);
    }
}
