<?php

use App\Http\Middleware\EnsureCrmContext;
use App\Livewire\Auth\BranchSelection;
use App\Livewire\Auth\Login;
use App\Livewire\Auth\PasswordChange;
use App\Livewire\Dashboard;
use App\Livewire\Sys\Groups;
use App\Livewire\Sys\Users;
use App\Services\AuditService;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Route;

Route::middleware(EnsureCrmContext::class)->group(function (): void {
    Route::get('/', Login::class)->name('login');
    Route::get('/login', Login::class)->name('login.form');
});

Route::middleware(['auth', EnsureCrmContext::class])->group(function (): void {
    Route::get('/sucursal', BranchSelection::class)->name('crm.branch.select');
    Route::get('/cambiar-contrasena', PasswordChange::class)->name('crm.password.change');
    Route::get('/dashboard', Dashboard::class)->name('crm.dashboard');
    Route::get('/configuracion/grupos', Groups::class)->name('crm.sys.groups');
    Route::get('/configuracion/usuarios', Users::class)->name('crm.sys.users');
});

Route::post('/logout', function (AuditService $audit) {
    $audit->record('LOGOUT', 'SECURITY', 'SYS_USERS');
    Auth::logout();
    request()->session()->invalidate();
    request()->session()->regenerateToken();
    return redirect()->route('login');
})->middleware('auth')->name('logout');
