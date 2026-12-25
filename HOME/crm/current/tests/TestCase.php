<?php

namespace Tests;

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\DB;

require_once __DIR__ . '/support/crm_sqlite_schema.php';

abstract class TestCase extends BaseTestCase
{
    protected bool $usesCrmDatabaseTransaction = false;

    protected function setUp(): void
    {
        parent::setUp();
        $this->app->usePublicPath(dirname(__DIR__) . DIRECTORY_SEPARATOR . 'public');
        $this->withoutVite();

        if (!$this->usesCrmDatabaseTransaction) {
            return;
        }

        self::assertSame('mysql', DB::connection()->getDriverName());
        self::assertSame('crm_service_test', DB::connection()->getDatabaseName());
        foreach (['SYS_USERS', 'SYS_USER_GROUPS', 'SYS_USER_BRANCHES', 'SYS_GROUPS', 'SYS_GROUP_PERMISSIONS', 'GLO_BRANCHES', 'SYS_AUDIT_LOGS'] as $table) {
            self::assertTrue(DB::getSchemaBuilder()->hasTable($table), "Falta la tabla requerida en crm_service_test: {$table}");
        }

        DB::beginTransaction();
    }

    protected function tearDown(): void
    {
        if ($this->usesCrmDatabaseTransaction && DB::transactionLevel() > 0) {
            DB::rollBack();
        }

        parent::tearDown();
    }

    public function createApplication(): Application
    {
        $app = require dirname(__DIR__) . '/bootstrap/app.php';
        $app->make(Kernel::class)->bootstrap();
        return $app;
    }
}
