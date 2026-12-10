<?php

namespace App\Livewire\Auth;

use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Livewire\Component;
use App\Services\AuditService;
use App\Services\PasswordPolicy;

final class PasswordChange extends Component
{
    public string $currentPassword = '';
    public string $newPassword = '';
    public string $newPasswordConfirmation = '';

    public function mount(): void
    {
        if (!Auth::check()) {
            $this->redirectRoute('login', navigate: true);
        }
    }

    public function save(AuditService $audit, PasswordPolicy $passwordPolicy): mixed
    {
        $this->validate([
            'currentPassword' => ['required', 'string'],
            'newPassword' => ['required', 'string', 'same:newPasswordConfirmation', 'min:12', 'max:128'],
            'newPasswordConfirmation' => ['required', 'string'],
        ]);

        $userId = (int) Auth::id();
        $currentPassword = $this->currentPassword;
        $newPassword = $this->newPassword;
        DB::transaction(function () use ($userId, $currentPassword, $newPassword, $passwordPolicy): void {
            $row = DB::table('SYS_USERS')->where('USERS_ID', $userId)->lockForUpdate()->first();
            if (!$row || !password_verify($currentPassword, (string) $row->USER_PASS)) {
                throw ValidationException::withMessages(['currentPassword' => 'La contraseña actual no es correcta.']);
            }
            if (!$passwordPolicy->accepts($newPassword, (string) $row->LOGIN_ID, (string) $row->NAME, (string) $row->USR_EMAIL)) {
                throw ValidationException::withMessages(['newPassword' => 'La contraseña debe incluir mayúscula, minúscula, número y carácter especial, y no contener datos del usuario.']);
            }

            DB::table('SYS_USERS')->where('USERS_ID', $userId)->update([
                'USER_PASS' => password_hash($newPassword, PASSWORD_ARGON2ID),
                'PASSWORD_CHANGED_AT' => now('UTC'),
                'REQUIERES_PSW_CHANGE' => '0',
                'SESSION_VERSION' => DB::raw('CASE WHEN SESSION_VERSION >= 18446744073709551615 THEN 2 ELSE SESSION_VERSION + 1 END'),
            ]);
        });
        $audit->record('PASSWORD_CHANGE', 'SECURITY', 'SYS_USERS', 'SUCCESS', ['user_id' => $userId]);
        Auth::logout();
        request()->session()->invalidate();
        request()->session()->regenerateToken();
        session()->flash('authStatus', 'La contraseña fue actualizada. Inicie sesión nuevamente.');
        return redirect()->route('login');
    }

    public function render()
    {
        return view('livewire.auth.password-change')->layout('layouts.auth');
    }

    public function dehydrate(): void
    {
        $this->currentPassword = '';
        $this->newPassword = '';
        $this->newPasswordConfirmation = '';
    }

}
