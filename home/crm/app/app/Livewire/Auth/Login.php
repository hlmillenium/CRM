<?php

namespace App\Livewire\Auth;

use App\Services\AuditService;
use App\Services\AuthenticationService;
use App\Services\PrivilegeService;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Livewire\Component;
use Throwable;

final class Login extends Component
{
    public string $loginId = '';
    public string $password = '';
    public bool $showPassword = false;

    public function authenticate(AuthenticationService $authentication, PrivilegeService $privilegeService, AuditService $audit): void
    {
        $this->validate([
            'loginId' => ['required', 'string', 'max:32'],
            'password' => ['required', 'string', 'max:128'],
        ]);

        try {
            $remoteIp = request()->server('REMOTE_ADDR');
            if (!is_string($remoteIp) || $remoteIp === '') {
                $this->addError('loginId', 'No fue posible completar el acceso.');
                return;
            }
            $reauthUserId = session('crm.reauth_user_id');
            $user = $authentication->attempt(
                $this->loginId,
                $this->password,
                is_numeric($reauthUserId) ? (int) $reauthUserId : null
            );
            if (!$user) {
                $audit->record('LOGIN_FAILED', 'AUTH', 'SYS_USERS', 'REJECTED', ['reason' => 'credentials_or_lock']);
                session()->forget('crm.reauth_user_id');
                $this->addError('loginId', 'Error 00001. Usuario o contraseña incorrectos.');
                return;
            }

            $privileges = $privilegeService->decodeFor($user);
            if (($privileges['TABLES'] ?? []) === []) {
                $audit->record('LOGIN_FAILED', 'AUTH', 'SYS_USERS', 'REJECTED', ['reason' => 'authorization']);
                $this->addError('loginId', 'Error 00001. Usuario o contraseña incorrectos.');
                return;
            }
            $backupOperator = ($privileges['ROLE'] ?? null) === 'BACKUP_OPERATOR';
            $global = ($privileges['SCOPE'] ?? null) === 'GLOBAL';
            $branches = $backupOperator ? [] : $privilegeService->activeBranchesFor($user, $privileges);
            $globalAdminRecovery = AuthenticationService::canEnterBranchRecovery(
                (string) ($privileges['ROLE'] ?? ''),
                (string) ($privileges['SCOPE'] ?? '')
            );
            if (!$backupOperator && $branches === [] && !$globalAdminRecovery) {
                $audit->record('LOGIN_FAILED', 'AUTH', 'SYS_USERS', 'REJECTED', ['reason' => 'no_active_branch']);
                $this->addError('loginId', 'Error 0002, indique este error al administrador del sistema');
                return;
            }

            session()->forget('crm');
            Auth::login($user);
            session()->regenerate();
            session([
                'crm.privileges' => $privileges,
                'crm.session_version' => (string) $user->getAttribute('SESSION_VERSION'),
                'crm.remote_ip' => $remoteIp,
                'crm.last_activity_at' => now()->timestamp,
                'crm.requires_password_change' => AuthenticationService::requiresPasswordChange(
                    (string) $user->getAttribute('REQUIERES_PSW_CHANGE'), $user->getAttribute('PASSWORD_CHANGED_AT')
                ),
                'crm.entity' => 2,
                'crm.bch_crm' => 2,
                'crm.login_pending' => true,
            ]);
            $audit->record('LOGIN_SUCCESS', 'SECURITY', 'SYS_USERS');

            if (session('crm.requires_password_change')) {
                $this->redirectRoute('crm.password.change');
                return;
            }
            if ($backupOperator) {
                session(['crm.branch_id' => 0, 'crm.audit_branch_id' => null, 'crm.login_pending' => false]);
                $this->redirectRoute('crm.dashboard');
                return;
            }
            if (count($branches) === 1 && !$global) {
                session([
                    'crm.branch_id' => (int) $branches[0]['BRANCH_ID'],
                    'crm.branch_name' => (string) $branches[0]['BCH_NAME'],
                    'crm.audit_branch_id' => (int) $branches[0]['BRANCH_ID'],
                    'crm.login_pending' => false,
                ]);
                $this->redirectRoute('crm.dashboard');
                return;
            }
            $this->redirectRoute('crm.branch.select');
        } catch (Throwable) {
            Log::warning('CRM: error interno de autenticación.');
            if (Auth::check()) {
                Auth::logout();
                session()->invalidate();
                session()->regenerateToken();
            }
            $this->addError('loginId', 'No fue posible completar el acceso.');
        }
    }

    // Las propiedades públicas se serializan en el snapshot enviado al navegador.
    public function dehydrate(): void
    {
        $this->password = '';
    }

    public function render()
    {
        return view('livewire.auth.login')->layout('layouts.auth');
    }
}
