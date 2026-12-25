<?php

namespace Tests\Integration;

use Illuminate\Support\Facades\DB;
use Tests\TestCase;

final class database_readiness_test extends TestCase
{
    public function test_development_database_is_explicitly_enabled_for_integration_tests(): void
    {
        if ((string) env('CRM_INTEGRATION_DATABASE', '0') !== '1') {
            self::markTestSkipped('Definí CRM_INTEGRATION_DATABASE=1 únicamente con una copia aislada de MySQL/MariaDB.');
        }

        self::assertSame('mysql', DB::connection()->getDriverName());
        foreach (['SYS_USERS', 'SYS_USER_GROUPS', 'SYS_GROUPS', 'SYS_GROUP_PERMISSIONS', 'GLO_BRANCHES', 'SYS_AUDIT_LOGS'] as $table) {
            self::assertTrue(DB::getSchemaBuilder()->hasTable($table), "Falta la tabla requerida: {$table}");
        }
    }
}
