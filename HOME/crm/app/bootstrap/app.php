<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

$app = Application::configure(basePath: dirname(__DIR__))
    ->withProviders([
        App\Providers\AppServiceProvider::class,
    ])
    ->withRouting(
        web: __DIR__ . '/../routes/web.php',
        commands: __DIR__ . '/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias([
            'crm.context' => App\Http\Middleware\EnsureCrmContext::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Los errores internos no deben exponerse al usuario final.
    })->create();

$homePath = dirname(__DIR__, 2);
$app->useEnvironmentPath($homePath . '/.config');
$app->loadEnvironmentFrom('.env');
$app->useStoragePath($homePath . '/shared/storage');
$app->usePublicPath(dirname($homePath) . '/public_html/crm');

return $app;
