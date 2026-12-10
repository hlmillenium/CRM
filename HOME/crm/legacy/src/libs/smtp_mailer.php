<?php
declare(strict_types=1);

use PHPMailer\PHPMailer\PHPMailer;

const CRM_MAIL_PRIMARY_FAILURE = 'MAIL-SMTP-003';
const CRM_MAIL_FAILOVER = 'MAIL-SMTP-004';
const CRM_MAIL_ALTERNATIVE_FAILURE = 'MAIL-SMTP-005';
const CRM_MAIL_ERRORLOG_FAILURE = 'MAIL-SMTP-006';

/** Carga PHPMailer sin ocultar errores de configuración al administrador del sistema. */
function crm_mail_load_library(): void
{
    $autoload = dirname(__DIR__, 2) . '/vendor/autoload.php';
    if (!is_file($autoload)) {
        throw new RuntimeException('La dependencia PHPMailer no está instalada.');
    }
    require_once $autoload;
}

/** Obtiene una configuración SMTP por sucursal sin incluir contraseñas en logs. */
function crm_mail_config(PDO $pdo, int $branchId): array
{
    $ids = [
        'MAIL_ENABLED',
        'MAIL_PRIMARY_HOST', 'MAIL_PRIMARY_PORT', 'MAIL_PRIMARY_USER',
        'MAIL_PRIMARY_PASS', 'MAIL_PRIMARY_SECURE',
        'MAIL_ALT_HOST', 'MAIL_ALT_PORT', 'MAIL_ALT_USER',
        'MAIL_ALT_PASS', 'MAIL_ALT_SECURE',
        'MAIL_FROM_EMAIL', 'MAIL_FROM_NAME',
        'DEFAULT_PU_KEY_____1', 'DEFAULT_PU_IV______1',
    ];
    $placeholders = implode(',', array_fill(0, count($ids), '?'));
    $statement = $pdo->prepare(
        'SELECT CONFIG_ID, CONTENT FROM SYS_CONFIG '
        . "WHERE BRANCH_ID = ? AND CONFIG_ID IN ($placeholders)"
    );
    $statement->execute(array_merge([$branchId], $ids));
    $values = [];
    foreach ($statement->fetchAll(PDO::FETCH_ASSOC) as $row) {
        $values[(string) $row['CONFIG_ID']] = (string) $row['CONTENT'];
    }

    return $values;
}

/** Convierte una clave/IV configurada en una representación binaria conocida. */
function crm_mail_binary_secret(string $value, int $length, string $label): string
{
    $value = trim($value);
    $binary = false;
    if (ctype_xdigit($value) && strlen($value) === $length * 2) {
        $binary = hex2bin($value);
    } else {
        $decoded = base64_decode($value, true);
        if ($decoded !== false && strlen($decoded) === $length) {
            $binary = $decoded;
        }
    }
    if (!is_string($binary) || strlen($binary) !== $length) {
        throw new RuntimeException('El secreto criptográfico ' . $label . ' no es válido.');
    }
    return $binary;
}

/** Descifra una contraseña SMTP almacenada como base64(ciphertext). */
function crm_mail_decrypt_password(string $encoded, string $key, string $iv): string
{
    $decoded = base64_decode($encoded, true);
    $cipher = 'aes-256-cbc';
    if ($decoded === false || $decoded === '') {
        throw new RuntimeException('La contraseña SMTP cifrada no es válida.');
    }
    $plain = openssl_decrypt($decoded, $cipher, $key, OPENSSL_RAW_DATA, $iv);
    if (!is_string($plain) || $plain === '') {
        throw new RuntimeException('No fue posible descifrar la contraseña SMTP.');
    }
    return $plain;
}

function crm_mail_request_id(): string
{
    if (!empty($_SERVER['CRM_REQUEST_ID']) && is_string($_SERVER['CRM_REQUEST_ID'])) {
        return $_SERVER['CRM_REQUEST_ID'];
    }
    return sprintf(
        '%s-%s-%s-%s-%s',
        bin2hex(random_bytes(4)), bin2hex(random_bytes(2)), bin2hex(random_bytes(2)),
        bin2hex(random_bytes(2)), bin2hex(random_bytes(6))
    );
}

/** Registra un fallo SMTP usando únicamente información técnica segura. */
function crm_mail_log_error(PDO $pdo, int $branchId, string $code, int $level, string $message, array $info, string $requestId): void
{
    $statement = $pdo->prepare(
        'INSERT INTO SYS_ERRORLOG '
        . '(BRANCH_ID, ER_CODE, ER_LEVEL, ER_TYPE, ER_ACTION, ER_TABLE, ER_USER, '
        . 'ER_MESSAGE, ER_INFO, ER_REQUEST_ID, ER_IP, ER_URI, ER_METHOD) '
        . 'VALUES (:branch_id, :code, :level, :type, :action, :table_name, :user_name, '
        . ':message, :info, :request_id, :ip, :uri, :method)'
    );
    $encodedInfo = json_encode($info, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR);
    $statement->execute([
        'branch_id' => $branchId,
        'code' => $code,
        'level' => $level,
        'type' => 'CONFIG',
        'action' => 'SEND_EMAIL',
        'table_name' => 'SYS_CONFIG',
        'user_name' => (string) ($_SESSION['usuario_valido'] ?? ''),
        'message' => $message,
        'info' => $encodedInfo,
        'request_id' => $requestId,
        'ip' => substr((string) ($_SERVER['REMOTE_ADDR'] ?? ''), 0, 45),
        'uri' => substr((string) ($_SERVER['REQUEST_URI'] ?? ''), 0, 255),
        'method' => substr((string) ($_SERVER['REQUEST_METHOD'] ?? ''), 0, 10),
    ]);
}

function crm_mail_safe_failure_info(string $server, array $config, Throwable $exception, int $attempt): array
{
    return [
        'server_role' => $server,
        'host' => $config['host'],
        'port' => $config['port'],
        'secure' => $config['secure'],
        'attempt' => $attempt,
        'exception_type' => get_class($exception),
        'transport_error' => substr(preg_replace('/\s+/', ' ', $exception->getMessage()) ?: 'SMTP transport error', 0, 500),
    ];
}

function crm_mail_send_with_config(array $config, array $message): void
{
    crm_mail_load_library();
    $mailer = new PHPMailer(true);
    $mailer->isSMTP();
    $mailer->Host = $config['host'];
    $mailer->Port = $config['port'];
    $mailer->SMTPAuth = true;
    $mailer->Username = $config['user'];
    $mailer->Password = $config['password'];
    $mailer->Timeout = 30;
    $mailer->SMTPKeepAlive = false;
    $mailer->SMTPSecure = strtolower($config['secure']) === 'tls'
        ? PHPMailer::ENCRYPTION_STARTTLS
        : PHPMailer::ENCRYPTION_SMTPS;
    $mailer->setFrom($message['from_email'], $message['from_name']);
    $mailer->addAddress($message['to_email'], $message['to_name'] ?? '');
    $mailer->Subject = $message['subject'];
    $mailer->isHTML(true);
    $mailer->Body = $message['html_body'];
    $mailer->AltBody = $message['text_body'];
    $mailer->send();
}

/** Envía un email con failover y devuelve false solo cuando ambos servidores fallan. */
function crm_mail_send(PDO $pdo, int $branchId, array $message): bool
{
    $requestId = crm_mail_request_id();
    $values = crm_mail_config($pdo, $branchId);
    if (($values['MAIL_ENABLED'] ?? '0') !== '1') {
        return false;
    }

    $key = crm_mail_binary_secret($values['DEFAULT_PU_KEY_____1'] ?? '', 32, 'de sucursal');
    $iv = crm_mail_binary_secret($values['DEFAULT_PU_IV______1'] ?? '', 16, 'de sucursal');
    $common = [
        'from_email' => $values['MAIL_FROM_EMAIL'] ?? '',
        'from_name' => $values['MAIL_FROM_NAME'] ?? 'CRM',
    ];
    $servers = [
        'PRIMARY' => [
            'host' => $values['MAIL_PRIMARY_HOST'] ?? '', 'port' => (int) ($values['MAIL_PRIMARY_PORT'] ?? 465),
            'user' => $values['MAIL_PRIMARY_USER'] ?? '', 'secure' => $values['MAIL_PRIMARY_SECURE'] ?? 'ssl',
            'password' => crm_mail_decrypt_password($values['MAIL_PRIMARY_PASS'] ?? '', $key, $iv),
        ],
        'ALTERNATIVE' => [
            'host' => $values['MAIL_ALT_HOST'] ?? '', 'port' => (int) ($values['MAIL_ALT_PORT'] ?? 465),
            'user' => $values['MAIL_ALT_USER'] ?? '', 'secure' => $values['MAIL_ALT_SECURE'] ?? 'ssl',
            'password' => crm_mail_decrypt_password($values['MAIL_ALT_PASS'] ?? '', $key, $iv),
        ],
    ];

    $lastException = null;
    foreach ($servers as $index => $server) {
        $attempt = $index === 'PRIMARY' ? 1 : 2;
        try {
            crm_mail_send_with_config($server, array_merge($common, $message));
            if ($index === 'ALTERNATIVE') {
                crm_mail_log_error($pdo, $branchId, CRM_MAIL_FAILOVER, 1, 'Se utilizó el servidor SMTP alternativo.', [
                    'server_role' => 'ALTERNATIVE', 'request_id' => $requestId,
                    'reason' => 'PRIMARY_FAILURE',
                ], $requestId);
            }
            return true;
        } catch (Throwable $exception) {
            $lastException = $exception;
            try {
                crm_mail_log_error(
                    $pdo, $branchId,
                    $index === 'PRIMARY' ? CRM_MAIL_PRIMARY_FAILURE : CRM_MAIL_ALTERNATIVE_FAILURE,
                    $index === 'PRIMARY' ? 1 : 2,
                    $index === 'PRIMARY'
                        ? 'Falló el servidor SMTP principal.'
                        : 'Falló el servidor SMTP alternativo; el email no pudo enviarse.',
                    crm_mail_safe_failure_info($index, $server, $exception, $attempt),
                    $requestId
                );
            } catch (Throwable $logException) {
                error_log('No fue posible registrar el error SMTP: ' . $logException->getMessage());
                if ($index === 'ALTERNATIVE') {
                    throw new RuntimeException('MAIL-SMTP-006', 0, $logException);
                }
            }
        }
    }

    if ($lastException instanceof Throwable) {
        return false;
    }
    return false;
}
