<?php

namespace Tests\Livewire;

use App\Livewire\Auth\PasswordChange;
use App\Models\SysUser;
use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Auth;
use Illuminate\Session\Store;
use Tests\TestCase;

final class password_change_test extends TestCase
{
    protected bool $usesCrmDatabaseTransaction = true;

    private Store $crmTestSession;

    protected function setUp(): void
    {
        parent::setUp();

        $this->crmTestSession = app('session.store');
        $this->crmTestSession->start();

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
            'USER_PASS' => password_hash('Old-Password-123', PASSWORD_DEFAULT),
            'USER_DISABLED' => '0',
            'AUTH_ADMIN_LOCKED' => '0',
            'AUTH_FAILED_ATTEMPTS' => 0,
            'AUTH_LOCK_STAGE' => 0,
            'SESSION_VERSION' => 1,
            'REQUIERES_PSW_CHANGE' => '1',
            'PASSWORD_CHANGED_AT' => now(),
        ]);
    }

    public function test_forced_password_change_saves_argon2id_and_invalidates_session(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'USER_PASS' => password_hash('Old-Password-123', PASSWORD_DEFAULT),
        ]);

        $snapshot = $this->getPasswordChangeSnapshot($user);
        $response = $this->postLivewireUpdate($user, $snapshot, [
            ['method' => 'save', 'params' => []],
        ], [
            'currentPassword' => 'Old-Password-123',
            'newPassword' => 'New-Password-456!',
            'newPasswordConfirmation' => 'New-Password-456!',
        ]);

        self::assertSame(200, $response->getStatusCode());
        $payload = $response->getData(true);
        self::assertSame(route('login'), $payload['components'][0]['effects']['redirect'] ?? null);

        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertTrue(password_verify('New-Password-456!', (string) $row->USER_PASS));
        self::assertSame('argon2id', password_get_info((string) $row->USER_PASS)['algoName']);
        self::assertSame('0', (string) $row->REQUIERES_PSW_CHANGE);
        self::assertSame(2, (int) $row->SESSION_VERSION);
    }

    public function test_forced_password_change_blocks_livewire_updates_from_other_components(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'USER_PASS' => password_hash('Old-Password-123', PASSWORD_DEFAULT),
        ]);

        $loginPage = $this->kernelRequest(route('login', absolute: false), 'GET');
        self::assertSame(200, $loginPage->getStatusCode());
        $loginSnapshot = $this->extractSnapshot((string) $loginPage->getContent());
        $response = $this->postLivewireUpdate($user, $loginSnapshot, [
            ['method' => 'authenticate', 'params' => []],
        ], []);

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('crm.password.change'), $response->headers->get('Location'));
        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertTrue(password_verify('Old-Password-123', (string) $row->USER_PASS));
        self::assertSame('1', (string) $row->REQUIERES_PSW_CHANGE);
    }

    public function test_forced_password_change_blocks_livewire_calls_other_than_save(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'USER_PASS' => password_hash('Old-Password-123', PASSWORD_DEFAULT),
        ]);

        $snapshot = $this->getPasswordChangeSnapshot($user);
        $response = $this->passwordChangeMiddlewareResponse($user, $snapshot, [
            ['method' => 'render', 'params' => []],
        ], []);

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('crm.password.change'), $response->headers->get('Location'));
        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertTrue(password_verify('Old-Password-123', (string) $row->USER_PASS));
        self::assertSame('1', (string) $row->REQUIERES_PSW_CHANGE);
    }

    public function test_forced_password_change_blocks_multiple_save_calls_in_one_livewire_update(): void
    {
        $user = new SysUser([
            'USERS_ID' => 1,
            'LOGIN_ID' => 'admin001',
            'ROLE' => 'GLOBAL_ADMIN',
            'USER_PASS' => password_hash('Old-Password-123', PASSWORD_DEFAULT),
        ]);

        $snapshot = $this->getPasswordChangeSnapshot($user);
        $response = $this->postLivewireUpdate($user, $snapshot, [
            ['method' => 'save', 'params' => []],
            ['method' => 'save', 'params' => []],
        ], [
            'currentPassword' => 'Old-Password-123',
            'newPassword' => 'New-Password-456!',
            'newPasswordConfirmation' => 'New-Password-456!',
        ]);

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('crm.password.change'), $response->headers->get('Location'));
        $row = DB::table('SYS_USERS')->where('USERS_ID', 1)->first();
        self::assertTrue(password_verify('Old-Password-123', (string) $row->USER_PASS));
        self::assertSame('1', (string) $row->REQUIERES_PSW_CHANGE);
        self::assertSame(1, (int) $row->SESSION_VERSION);
    }

    private function getPasswordChangeSnapshot(SysUser $user): string
    {
        $this->authenticateForTest($user);
        $response = $this->kernelRequest(route('crm.password.change', absolute: false), 'GET');

        self::assertSame(200, $response->getStatusCode());

        $snapshot = $this->extractSnapshot((string) $response->getContent());
        $decoded = json_decode($snapshot, true);
        self::assertIsArray($decoded);
        self::assertArrayHasKey('memo', $decoded);
        self::assertSame('cambiar-contrasena', trim((string) ($decoded['memo']['path'] ?? ''), '/'));

        return $snapshot;
    }

    private function postLivewireUpdate(SysUser $user, string $snapshot, array $calls, array $updates)
    {
        $this->authenticateForTest($user);

        return $this->kernelRequest(route('default-livewire.update', absolute: false), 'POST', [
            '_token' => $this->crmTestSession->token(),
            'components' => [[
                'snapshot' => $snapshot,
                'calls' => $calls,
                'updates' => $updates,
            ]],
        ], true);
    }

    private function passwordChangeMiddlewareResponse(SysUser $user, string $snapshot, array $calls, array $updates)
    {
        $this->authenticateForTest($user);
        $request = Request::create(
            route('default-livewire.update', absolute: false),
            'POST',
            [],
            [],
            [],
            ['REMOTE_ADDR' => '127.0.0.1', 'HTTP_X_LIVEWIRE' => 'true'],
            json_encode([
                'components' => [[
                    'snapshot' => $snapshot,
                    'calls' => $calls,
                    'updates' => $updates,
                ]],
            ], JSON_THROW_ON_ERROR)
        );
        $request->headers->set('Content-Type', 'application/json');
        $request->setLaravelSession($this->crmTestSession);
        $request->setUserResolver(static fn (?string $guard = null) => Auth::guard($guard)->user());
        $route = app('router')->getRoutes()->match($request);
        $request->setRouteResolver(static fn () => $route);
        app()->instance('request', $request);

        return app(\App\Http\Middleware\EnsureCrmContext::class)->handle(
            $request,
            static fn () => response('Livewire action was allowed unexpectedly.')
        );
    }

    private function authenticateForTest(SysUser $user): void
    {
        Auth::shouldUse('web');
        Auth::guard('web')->login($user);
        $this->crmTestSession->put($this->forcedPasswordChangeSession());
    }

    private function kernelRequest(string $uri, string $method, array $payload = [], bool $livewire = false)
    {
        $server = ['REMOTE_ADDR' => '127.0.0.1', 'HTTP_ACCEPT' => 'application/json'];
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

    private function extractSnapshot(string $html): string
    {
        self::assertSame(1, preg_match('/wire:snapshot="([^"]+)"/', $html, $matches));
        $snapshot = html_entity_decode($matches[1], ENT_QUOTES | ENT_HTML5, 'UTF-8');
        self::assertIsArray(json_decode($snapshot, true));

        return $snapshot;
    }

    private function forcedPasswordChangeSession(): array
    {
        return [
            'crm.session_version' => '1',
            'crm.remote_ip' => '127.0.0.1',
            'crm.last_activity_at' => now()->timestamp,
        ];
    }
}
