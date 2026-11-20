<?php
declare(strict_types=1);

/**
 * Biblioteca de persistencia de depuración.
 * La cabecera del módulo debe iniciar y validar la sesión antes de invocarla;
 * esta dependencia no debe producir redirecciones ni iniciar sesiones por sí sola.
 */

/**
 * Registra un evento de depuración en SYS_AUDIT_LOGS cuando el nivel
 * configurado por sys_debug() habilita el nivel solicitado.
 *
 * Las fechas se generan en MySQL para mantener un único origen temporal. La
 * consulta utiliza exclusivamente parámetros PDO, evitando inyección SQL.
 * Los campos de texto se limitan a la capacidad real de la tabla para impedir
 * errores por desbordamiento y se registra la excepción sin revelarla al
 * usuario final.
 *
 * @param int    $level       Nivel solicitado por la llamada al registro.
 * @param string $action      Acción realizada.
 * @param string $type        Tipo de evento.
 * @param string $table       Tabla o contexto afectado.
 * @param string $user        Usuario que ejecutó la acción.
 * @param string $info        Información adicional o JSON de depuración.
 * @param int    $branchId    Sucursal persistente asociada al evento.
 * @return bool True si se insertó el registro; false si fue omitido o falló.
 */
function sys_save_debug(
    int $level,
    string $action,
    string $type,
    string $table,
    string $user,
    string $info,
    int $branchId
): bool {
    require_once dirname(__DIR__, 2) . '/config/manual_config.php';
    require_once dirname(__DIR__, 2) . '/config/credenciales_mysql.php';

    /* La función central decide si el nivel solicitado debe persistirse. */
    $debugLevel = sys_debug();
    if ($level < 1 || $debugLevel <= 0 || $debugLevel < $level) {
        return false;
    }

    /**
     * Recorta por bytes sin romper una secuencia UTF-8 cuando mbstring está
     * disponible; esto respeta los límites CHAR/TINYTEXT de la tabla.
     */
    $limitText = static function (string $value, int $maxBytes): string {
        $value = trim($value);

        if (function_exists('mb_strcut')) {
            return mb_strcut($value, 0, $maxBytes, 'UTF-8');
        }

        return substr($value, 0, $maxBytes);
    };

    $action = $limitText($action, 20);
    $type = $limitText($type, 20);
    $table = $limitText($table, 20);
    $user = $limitText($user, 20);
    $info = $limitText($info, 255);

    if ($branchId < 1) {
        return false;
    }

    try {
        /* PDO fuerza el uso de una conexión con excepciones y emulación SQL desactivada. */
        $pdo = new PDO(
            sprintf(
                'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
                DB_HOST,
                DB_PORT,
                DB_NAME
            ),
            DB_USER,
            DB_PASS,
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_EMULATE_PREPARES => false,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            ]
        );

        /* Los valores dinámicos se envían como parámetros, nunca concatenados. */
        $statement = $pdo->prepare(
            'INSERT INTO SYS_AUDIT_LOGS
                (BRANCH_ID, AUDIT_APP, AUDIT_ACTION, AUDIT_TYPE, AUDIT_TABLE, AUDIT_USER, AUDIT_INFO, AUDIT_RESULT)
             VALUES (:branch_id, :audit_app, :action, :type, :table_name, :user_name, :info, :result)'
        );

        return $statement->execute([
            'branch_id' => $branchId,
            'audit_app' => 'SERVICE',
            'action' => $action,
            'type' => $type,
            'table_name' => $table,
            'user_name' => $user,
            'info' => $info,
            'result' => 'SUCCESS',
        ]);
    } catch (Throwable $exception) {
        /* No se expone información de conexión ni SQL al navegador. */
        error_log('sys_save_debug: no se pudo guardar el registro de depuración.');
        return false;
    }
}

