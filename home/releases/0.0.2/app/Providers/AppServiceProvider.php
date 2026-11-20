<?php

namespace App\Providers;

use App\Auth\SysUserProvider;
use App\Http\Middleware\EnsureCrmContext;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\ServiceProvider;
use Livewire\Livewire;

final class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // La configuración sensible se obtiene del entorno o de SYS_CONFIG.
    }

    public function boot(): void
    {
        Auth::provider('sys_users', static function ($app, array $config): SysUserProvider {
            return new SysUserProvider($app['hash']);
        });
        Livewire::addPersistentMiddleware(EnsureCrmContext::class);
    }
}
