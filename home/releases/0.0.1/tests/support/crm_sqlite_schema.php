<?php

namespace Tests\Support;

/**
 * Compatibility marker for the initial test layout.
 *
 * Database-backed tests now use the real crm_service_test schema and the
 * transaction managed by Tests\TestCase. No tables are created here.
 */
trait CrmTestDatabase
{
}
