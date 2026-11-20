$required = @('DB_HOST', 'DB_PORT', 'DB_DATABASE', 'DB_USERNAME', 'DB_PASSWORD')
foreach ($name in $required) {
    if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable($name, 'Process'))) {
        throw "Falta la variable de entorno de prueba: $name"
    }
}

$env:CRM_INTEGRATION_DATABASE = '1'
$env:DB_CONNECTION = 'mysql'

New-Item -ItemType Directory -Force storage/testing/results | Out-Null
$phpunitArguments = @(
    'test', '--testsuite=Integration',
    '--log-junit', 'storage/testing/results/integration-junit.xml',
    '--testdox-html', 'storage/testing/results/integration-testdox.html',
    '--testdox-text', 'storage/testing/results/integration-testdox.txt'
)
php artisan @phpunitArguments
