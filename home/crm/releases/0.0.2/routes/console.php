<?php

use Illuminate\Support\Facades\Artisan;

Artisan::command('crm:status', function (): void {
    $this->info('CRM Laravel preparado.');
})->purpose('Verifica el estado básico de la aplicación CRM.');
