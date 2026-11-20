<?php
declare(strict_types=1);

/**
 * Bootstrap inicial del instalador de CRM.
 *
 * Este archivo no incluye credenciales_mysql.php: durante el bootstrap las
 * credenciales llegan temporalmente desde el formulario y permanecen solo en
 * memoria durante la petición actual.
 */
require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/config/session.php';

if (crm_request_scheme() !== 'https') {
    http_response_code(400);
    ?>
    <!DOCTYPE html>
    <html lang="es">
    <head><meta charset="UTF-8"><title>Instalación segura | CRM</title></head>
    <body>
        <h1>Instalación no disponible</h1>
        <p>La instalación inicial requiere HTTPS. Configure el certificado o el proxy confiable y vuelva a verificar.</p>
    </body>
    </html>
    <?php
    exit;
}

crm_session_start();

const CRM_INSTALLER_PHASE = 'BOOTSTRAP';
const CRM_INSTALLER_LOCK_FILE = '/../archivos_crm/.crm_installation_complete';

/** Escapa texto antes de insertarlo en HTML. */
function crm_installer_escape(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
}

/** Devuelve una ruta privada de bloqueo sin crearla ni exponerla al usuario. */
function crm_installer_lock_path(): string
{
    return __DIR__ . CRM_INSTALLER_LOCK_FILE;
}

/** Valida nombres de base sin interpolarlos en consultas SQL. */
function crm_installer_valid_database_name(string $database): bool
{
    return preg_match('/\A[a-zA-Z0-9_]{1,64}\z/', $database) === 1;
}

/** Valida host y puerto recibidos del formulario. */
function crm_installer_valid_host(string $host): bool
{
    return $host !== '' && strlen($host) <= 253
        && preg_match('/\A[a-zA-Z0-9][a-zA-Z0-9.:-]*\z/', $host) === 1;
}

function crm_installer_valid_port(string $port): bool
{
    return filter_var($port, FILTER_VALIDATE_INT, [
        'options' => ['min_range' => 1, 'max_range' => 65535],
    ]) !== false;
}

function crm_installer_csrf_token(): string
{
    if (empty($_SESSION['crm_installer_csrf'])) {
        $_SESSION['crm_installer_csrf'] = bin2hex(random_bytes(32));
    }
    return (string) $_SESSION['crm_installer_csrf'];
}

function crm_installer_request_id(): string
{
    if (empty($_SESSION['crm_installer_request_id'])) {
        $_SESSION['crm_installer_request_id'] = bin2hex(random_bytes(16));
    }
    return (string) $_SESSION['crm_installer_request_id'];
}

function crm_installer_safe_error(string $code, string $message): array
{
    return ['code' => $code, 'message' => $message];
}

if (is_file(crm_installer_lock_path())) {
    http_response_code(403);
    $error = crm_installer_safe_error(
        'CONFIG-INSTALLER-001',
        'La instalación inicial ya fue cerrada. Utilice las fases protegidas de Configuración.'
    );
} else {
    $error = null;
}

$result = null;
$form = [
    'host' => 'localhost',
    'port' => '3306',
    'user' => '',
    'database' => '',
];

if ($_SERVER['REQUEST_METHOD'] === 'POST' && $error === null) {
    $csrf = (string) ($_POST['csrf_token'] ?? '');
    if (!hash_equals(crm_installer_csrf_token(), $csrf)) {
        $error = crm_installer_safe_error(
            'SECURITY-INSTALLER-001',
            'La sesión del formulario expiró. Recargue la página e intente nuevamente.'
        );
    } else {
        $form['host'] = trim((string) ($_POST['db_host'] ?? ''));
        $form['port'] = trim((string) ($_POST['db_port'] ?? ''));
        $form['user'] = trim((string) ($_POST['db_user'] ?? ''));
        $form['database'] = trim((string) ($_POST['db_name'] ?? ''));
        $password = (string) ($_POST['db_pass'] ?? '');

        if (!crm_installer_valid_host($form['host'])
            || !crm_installer_valid_port($form['port'])
            || $form['user'] === ''
            || strlen($form['user']) > 128
            || !crm_installer_valid_database_name($form['database'])) {
            $error = crm_installer_safe_error(
                'VALIDATION-INSTALLER-001',
                'Revise host, puerto, usuario y nombre de base. El nombre de base solo admite letras, números y guion bajo.'
            );
        } elseif (strlen($password) > 4096) {
            $error = crm_installer_safe_error(
                'VALIDATION-INSTALLER-002',
                'La contraseña recibida no tiene un formato válido.'
            );
        } else {
            try {
                $dsn = 'mysql:host=' . $form['host'] . ';port=' . $form['port'] . ';charset=utf8mb4';
                $pdo = new PDO($dsn, $form['user'], $password, [
                    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                    PDO::ATTR_EMULATE_PREPARES => false,
                ]);
                $statement = $pdo->prepare(
                    'SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA '
                    . 'WHERE SCHEMA_NAME = :schema_name LIMIT 1'
                );
                $statement->execute(['schema_name' => $form['database']]);
                $exists = $statement->fetchColumn() !== false;

                if ($exists) {
                    $error = crm_installer_safe_error(
                        'DATABASE-INSTALLER-001',
                        'La base indicada ya existe. Por seguridad, el instalador no la modificará.'
                    );
                } else {
                    $_SESSION['crm_installer_bootstrap'] = [
                        'host' => $form['host'],
                        'port' => $form['port'],
                        'user' => $form['user'],
                        'database' => $form['database'],
                        'confirmed_at' => time(),
                    ];
                    $result = [
                        'code' => 'DATABASE-INSTALLER-002',
                        'message' => 'La conexión fue validada y la base no existe. Confirme para continuar con la creación y las fases del instalador.',
                    ];
                }
            } catch (Throwable $exception) {
                error_log('CRM installer bootstrap failure [' . crm_installer_request_id() . ']');
                $error = crm_installer_safe_error(
                    'DATABASE-INSTALLER-003',
                    'No fue posible validar la conexión temporal. Revise los datos e intente nuevamente.'
                );
            }
            unset($password, $pdo, $statement);
        }
    }
}

$csrfToken = crm_installer_csrf_token();
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Instalación inicial | CRM</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 2rem auto; max-width: 52rem; padding: 0 1rem; }
        label { display: block; margin-top: 1rem; font-weight: 600; }
        input { box-sizing: border-box; max-width: 32rem; padding: .55rem; width: 100%; }
        button { margin-top: 1.25rem; padding: .65rem 1rem; }
        .notice { border-left: .3rem solid #174ea6; padding: .8rem 1rem; background: #eef4ff; }
        .error { border-left-color: #b3261e; background: #fff0ef; }
        .warning { border-left-color: #9a6700; background: #fff8e1; }
    </style>
</head>
<body>
<main>
    <h1>Instalación inicial de CRM</h1>
    <p>Esta pantalla valida temporalmente el acceso MySQL. La contraseña no se guarda en archivos, sesiones persistentes, logs ni mensajes.</p>

    <?php if ($error !== null): ?>
        <div class="notice error" role="alert">
            <strong><?= crm_installer_escape($error['code']) ?></strong>
            <p><?= crm_installer_escape($error['message']) ?></p>
            <p>Solicitud: <?= crm_installer_escape(crm_installer_request_id()) ?></p>
        </div>
    <?php elseif ($result !== null): ?>
        <div class="notice" role="status">
            <strong><?= crm_installer_escape($result['code']) ?></strong>
            <p><?= crm_installer_escape($result['message']) ?></p>
        </div>
        <div class="notice warning">
            La creación de la base y la aplicación del esquema todavía no se ejecutan en este incremento. El siguiente paso requerirá confirmación explícita y validación del esquema/migraciones.
        </div>
    <?php endif; ?>

    <?php if ($error === null && $result === null): ?>
        <form method="post" action="<?= crm_installer_escape(BASE_URL . '/installer.php') ?>" autocomplete="off">
            <input type="hidden" name="csrf_token" value="<?= crm_installer_escape($csrfToken) ?>">
            <label for="db_host">MySQL Host</label>
            <input id="db_host" name="db_host" value="<?= crm_installer_escape($form['host']) ?>" maxlength="253" required>

            <label for="db_port">MySQL Port</label>
            <input id="db_port" name="db_port" value="<?= crm_installer_escape($form['port']) ?>" inputmode="numeric" required>

            <label for="db_user">MySQL Username</label>
            <input id="db_user" name="db_user" value="<?= crm_installer_escape($form['user']) ?>" maxlength="128" required>

            <label for="db_pass">MySQL Password</label>
            <input id="db_pass" name="db_pass" type="password" maxlength="4096" autocomplete="new-password">

            <label for="db_name">Database Name</label>
            <input id="db_name" name="db_name" value="<?= crm_installer_escape($form['database']) ?>" maxlength="64" pattern="[A-Za-z0-9_]+" required>

            <button type="submit">Validar conexión</button>
        </form>
    <?php endif; ?>
</main>
</body>
</html>
