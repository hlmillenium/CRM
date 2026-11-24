<?php

namespace Tests\Feature;

use App\Http\Middleware\EnsureCrmContext;
use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\Request;
use Tests\TestCase;

final class route_access_test extends TestCase
{
    public function test_login_page_uses_the_crm_access_form(): void
    {
        $request = Request::create('/login', 'GET', [], [], [], ['REMOTE_ADDR' => '192.0.2.20']);
        $response = app(Kernel::class)->handle($request);

        self::assertSame(200, $response->getStatusCode());
        self::assertStringContainsString('CRM SERVICIOS', $response->getContent());
        self::assertStringContainsString('Iniciar sesión', $response->getContent());
        self::assertStringContainsString('autocomplete="username"', $response->getContent());
        self::assertStringContainsString('type="password"', $response->getContent());
    }

    public function test_root_route_uses_the_same_login_page(): void
    {
        $request = Request::create('/', 'GET', [], [], [], ['REMOTE_ADDR' => '192.0.2.20']);
        $response = app(Kernel::class)->handle($request);

        self::assertSame(200, $response->getStatusCode());
        self::assertStringContainsString('Iniciar sesión', $response->getContent());
    }

    public function test_logout_route_rejects_an_anonymous_request(): void
    {
        $request = Request::create('/logout', 'POST', [], [], [], ['REMOTE_ADDR' => '192.0.2.20']);
        $response = app(Kernel::class)->handle($request);

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('login'), $response->headers->get('Location'));
    }

    public function test_dashboard_redirects_an_anonymous_request_to_login(): void
    {
        $request = Request::create('/test-dashboard', 'GET');
        $request->setUserResolver(static fn () => null);
        $request->setLaravelSession(app('session.store'));

        $response = app(EnsureCrmContext::class)->handle($request, static fn () => response('ok'));

        self::assertSame(302, $response->getStatusCode());
        self::assertSame(route('login'), $response->headers->get('Location'));
    }
}
