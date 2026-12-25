<?php

namespace App\Http\Middleware;

use App\Livewire\Auth\PasswordChange;
use App\Services\AuditService;
use App\Services\AuthenticationService;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\Response;

final class EnsureCrmContext
{
    public function handle(Request $request, Closure $next): Response
    {
        $loginRoute = $request->routeIs('login', 'login.form');
        if ($request->user() === null) {
            return $loginRoute ? $next($request) : redirect()->route('login');
        }

        $session = $request->session();
        $user = DB::table('SYS_USERS')->where('USERS_ID', $request->user()->getAuthIdentifier())->first();
        if ($user === null || (string) $user->USER_DISABLED !== '0'
            || (string) $user->AUTH_ADMIN_LOCKED === '1'
            || (string) $user->SESSION_VERSION !== (string) $session->get('crm.session_version')) {
            return $this->endSession($request, 'SESSION_REVOKED');
        }

        // HTTPS directo: solo la dirección del par remoto vincula el acceso a su sesión.
        $remoteIp = $request->server('REMOTE_ADDR');
        if (!is_string($remoteIp) || $remoteIp === '' || $remoteIp !== $session->get('crm.remote_ip')) {
            return $this->endSession($request, 'SESSION_IP_CHANGED', null, $user);
        }
        $now = now()->timestamp;
        if ($now - (int) $session->get('crm.last_activity_at') >= 3600) {
            return $this->endSession($request, 'SESSION_IDLE_TIMEOUT');
        }
        $session->put('crm.last_activity_at', $now);

        $requiresChange = AuthenticationService::requiresPasswordChange(
            (string) $user->REQUIERES_PSW_CHANGE, $user->PASSWORD_CHANGED_AT
        );
        $session->put('crm.requires_password_change', $requiresChange);
        if ($request->routeIs('crm.password.change')) {
            if (request()->routeIs('*livewire.update') && !$this->isPasswordChangeLivewireUpdate($request)) {
                return redirect()->route('crm.password.change');
            }

            return $next($request);
        }
        if ($requiresChange) {
            if ($this->isPasswordChangeLivewireUpdate($request)) {
                return $next($request);
            }

            return redirect()->route('crm.password.change');
        }

        if ($session->get('crm.login_pending', false) || $session->get('crm.branch_id') === null) {
            return $request->routeIs('crm.branch.select') ? $next($request) : redirect()->route('crm.branch.select');
        }

        $branchId = (int) $session->get('crm.branch_id');
        if ($branchId === 0 && !in_array($user->ROLE, ['GLOBAL_ADMIN', 'GLOBAL_USER', 'GENERAL_MANAGER', 'BACKUP_OPERATOR'], true)) {
            return $this->endSession($request, 'SESSION_INVALID_SCOPE');
        }
        if ($branchId > 0 && !DB::table('GLO_BRANCHES')->where('BRANCH_ID', $branchId)
            ->where('DIVISION_ID', 2)->where('BCH_DISABLED', '0')->exists()) {
            return $this->endSession($request, 'SESSION_BRANCH_DISABLED', 'La sucursal seleccionada ya no está disponible.');
        }
        if ($branchId > 0
            && ($session->get('crm.privileges.SCOPE') !== 'GLOBAL')
            && !in_array($branchId, array_map('intval', $session->get('crm.privileges.BRANCH_IDS', [])), true)) {
            return $this->endSession($request, 'SESSION_BRANCH_UNAUTHORIZED');
        }

        // También impide volver a seleccionar sucursal reutilizando un snapshot Livewire.
        if ($loginRoute || $request->routeIs('crm.branch.select')) {
            return redirect()->route('crm.dashboard');
        }
        return $next($request);
    }

    private function isPasswordChangeLivewireUpdate(Request $request): bool
    {
        if (!request()->routeIs('*livewire.update') || !$request->headers->has('X-Livewire')) {
            return false;
        }

        $components = $request->input('components');
        if (!is_array($components) || count($components) !== 1) {
            return false;
        }

        $component = reset($components);
        if (!is_array($component) || !is_string($component['snapshot'] ?? null)) {
            return false;
        }

        $snapshot = json_decode($component['snapshot'], true);
        if (!is_array($snapshot)) {
            return false;
        }

        $componentName = $snapshot['memo']['name'] ?? null;
        $componentPath = $snapshot['memo']['path'] ?? null;
        if (!is_string($componentName) || !is_string($componentPath)) {
            return false;
        }

        try {
            $componentClass = app('livewire.factory')->resolveComponentClass($componentName);
        } catch (\Throwable) {
            return false;
        }

        $passwordChangePath = parse_url(route('crm.password.change', absolute: false), PHP_URL_PATH);
        if ($componentClass !== PasswordChange::class
            || !is_string($passwordChangePath)
            || trim($componentPath, '/') !== trim($passwordChangePath, '/')) {
            return false;
        }

        $calls = $component['calls'] ?? null;
        if (!is_array($calls) || count($calls) > 1) {
            return false;
        }

        foreach ($calls as $call) {
            if (!is_array($call) || ($call['method'] ?? null) !== 'save') {
                return false;
            }
        }

        return true;
    }

    private function endSession(
        Request $request,
        string $event,
        ?string $message = null,
        ?object $user = null
    ): Response
    {
        app(AuditService::class)->record($event, 'SECURITY', 'SYS_USERS', 'REJECTED');
        $reauthUserId = $event === 'SESSION_IP_CHANGED'
            && $user !== null
            && in_array((string) $user->ROLE, ['GLOBAL_ADMIN', 'BRANCH_ADMIN'], true)
                ? (int) $user->USERS_ID
                : null;
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        if ($reauthUserId !== null) {
            $request->session()->put('crm.reauth_user_id', $reauthUserId);
        }

        return redirect()->route('login')->with(
            'authStatus',
            $message ?? 'La sesión dejó de ser válida. Inicie sesión nuevamente.'
        );
    }
}
