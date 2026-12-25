<?php

namespace Tests\Security;

use App\Http\Middleware\EnsureCrmContext;
use App\Models\SysUser;
use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

final class session_version_test extends TestCase
{
    protected bool $usesCrmDatabaseTransaction = true;

    protected function setUp(): void
    {
        parent::setUp();

        DB::table('GLO_BRANCHES')->insert([
            'BRANCH_ID' => 900001,
            'BCH_ID' => 'T001',
            'BCH_NAME' => 'Sucursal de prueba',
            'DIVISION_ID' => 2,
            'BCH_HQ' => '0',
            'BCH_COUNTRY' => 'AR',
            'BCH_LANGUAGE' => 'ES',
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
        DB::table('SYS_USERS')->insert([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'BRANCH_ID' => 900001,
            'NAME' => 'Administrador',
            'USR_EMAIL' => 'admin@example.test',
            'USER_PASS' => password_hash('Valid-Password-123', PASSWORD_DEFAULT),
            'USER_DISABLED' => '0',
            'AUTH_ADMIN_LOCKED' => '0',
            'AUTH_FAILED_ATTEMPTS' => 0,
            'AUTH_LOCK_STAGE' => 0,
            'SESSION_VERSION' => 2,
            'REQUIERES_PSW_CHANGE' => '0',
            'PASSWORD_CHANGED_AT' => now(),
        ]);
    }

    public function test_stale_session_version_is_rejected(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'SESSION_VERSION' => 2,
        ]);
        $this->actingAs($user);

        $session = app('session.store');
        $session->put([
            'crm.session_version' => '1',
            'crm.login_pending' => false,
            'crm.branch_id' => 900001,
            'crm.privileges' => ['ROLE' => 'GLOBAL_ADMIN'],
        ]);
        $request = Request::create('/test-dashboard', 'GET');
        $request->setUserResolver(static fn () => $user);
        $request->setLaravelSession($session);

        $response = app(EnsureCrmContext::class)->handle($request, static fn () => response('ok'));

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('login'), $response->headers->get('Location'));
        self::assertFalse(auth()->check());
    }

    public function test_ip_change_invalidates_session_and_preserves_privileged_reauthentication_id(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'SESSION_VERSION' => 2,
        ]);
        $this->actingAs($user);

        $session = app('session.store');
        $session->put([
            'crm.session_version' => '2',
            'crm.remote_ip' => '192.0.2.10',
            'crm.last_activity_at' => now()->timestamp,
            'crm.login_pending' => false,
            'crm.branch_id' => 900001,
        ]);
        $request = Request::create('/test-dashboard', 'GET', [], [], [], ['REMOTE_ADDR' => '192.0.2.11']);
        $request->setUserResolver(static fn () => $user);
        $request->setLaravelSession($session);

        $response = app(EnsureCrmContext::class)->handle($request, static fn () => response('ok'));

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(1, (int) $session->get('crm.reauth_user_id'));
        self::assertArrayNotHasKey('login_web', $session->all());
    }

    public function test_inactivity_expiry_invalidates_session_without_ip_reauthentication_marker(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'SESSION_VERSION' => 2,
        ]);
        $this->actingAs($user);

        $session = app('session.store');
        $session->put([
            'crm.session_version' => '2',
            'crm.remote_ip' => '192.0.2.10',
            'crm.last_activity_at' => now()->subHour()->timestamp,
            'crm.login_pending' => false,
            'crm.branch_id' => 900001,
        ]);
        $request = Request::create('/test-dashboard', 'GET', [], [], [], ['REMOTE_ADDR' => '192.0.2.10']);
        $request->setUserResolver(static fn () => $user);
        $request->setLaravelSession($session);

        $response = app(EnsureCrmContext::class)->handle($request, static fn () => response('ok'));

        self::assertSame(302, $response->getStatusCode());
        self::assertNull($session->get('crm.reauth_user_id'));
        self::assertFalse(auth()->check());
    }

    public function test_mandatory_password_change_redirects_away_from_dashboard(): void
    {
        DB::table('SYS_USERS')->where('USERS_ID', 1)->update(['REQUIERES_PSW_CHANGE' => '1']);
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'SESSION_VERSION' => 2,
        ]);
        $this->actingAs($user);

        $session = app('session.store');
        $session->put([
            'crm.session_version' => '2',
            'crm.remote_ip' => '192.0.2.10',
            'crm.last_activity_at' => now()->timestamp,
            'crm.login_pending' => false,
            'crm.branch_id' => 900001,
            'crm.requires_password_change' => false,
        ]);
        $request = Request::create('/dashboard', 'GET', [], [], [], ['REMOTE_ADDR' => '192.0.2.10']);
        $request->setUserResolver(static fn () => $user);
        $request->setRouteResolver(static fn () => new class {
            public function named(string $name): bool
            {
                return $name === 'crm.dashboard';
            }
        });
        $request->setLaravelSession($session);

        $response = app(EnsureCrmContext::class)->handle($request, static fn () => response('panel'));

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('crm.password.change'), $response->headers->get('Location'));
    }

    public function test_session_rejects_branch_missing_from_the_authorized_scope(): void
    {
        DB::table('SYS_USERS')->where('USERS_ID', 1)->update(['ROLE' => 'BRANCH_USER']);
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'BRANCH_USER',
            'SESSION_VERSION' => 2,
        ]);
        $this->actingAs($user);

        $session = app('session.store');
        $session->put([
            'crm.session_version' => '2',
            'crm.remote_ip' => '192.0.2.10',
            'crm.last_activity_at' => now()->timestamp,
            'crm.login_pending' => false,
            'crm.branch_id' => 900001,
            'crm.privileges' => ['ROLE' => 'BRANCH_USER', 'SCOPE' => 'BRANCH', 'BRANCH_IDS' => []],
        ]);
        $request = Request::create('/test-dashboard', 'GET', [], [], [], ['REMOTE_ADDR' => '192.0.2.10']);
        $request->setUserResolver(static fn () => $user);
        $request->setLaravelSession($session);

        $response = app(EnsureCrmContext::class)->handle($request, static fn () => response('panel'));

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('login'), $response->headers->get('Location'));
    }

    public function test_authenticated_logout_invalidates_the_session(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'SESSION_VERSION' => 2,
        ]);
        $this->actingAs($user);

        $request = Request::create('/logout', 'POST', [], [], [], ['REMOTE_ADDR' => '192.0.2.10']);
        $request->setUserResolver(static fn () => $user);
        $request->setLaravelSession(app('session.store'));
        $response = app(Kernel::class)->handle($request);

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('login'), $response->headers->get('Location'));
        self::assertFalse(auth()->check());
    }
}
