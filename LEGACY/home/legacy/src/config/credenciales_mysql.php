<?php
// 1. Intentar leer las variables de entorno desde el .htaccess
$db_host = getenv('DB_HOST');
$db_name = getenv('DB_NAME');
$db_user = getenv('DB_USER');
$db_pass = getenv('DB_PASS');
$db_port = getenv('DB_PORT');

// 2. Verificar si alguna de las variables críticas está vacía o no existe
if (!$db_host || !$db_name || !$db_user || !$db_pass || !$db_port) {
    // Definir la estructura HTML con estilos embebidos para mostrar el fallo de lectura
    ?>
    <!DOCTYPE html>
    <html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Error de Configuración del Servidor</title>
        <style>
            body {
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                background-color: #f8f9fa;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                margin: 0;
            }
            .error-container {
                background-color: #ffffff;
                border-left: 5px solid #dc3545;
                padding: 30px;
                border-radius: 4px;
                box-shadow: 0 4px 12px rgba(0,0,0,0.1);
                max-width: 500px;
                width: 100%;
            }
            .error-title {
                color: #dc3545;
                margin-top: 0;
                font-size: 20px;
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .error-message {
                color: #495057;
                line-height: 1.6;
                font-size: 15px;
            }
            .technical-details {
                background-color: #f1f3f5;
                padding: 10px;
                border-radius: 4px;
                font-family: monospace;
                font-size: 13px;
                color: #6c757d;
                margin-top: 15px;
            }
        </style>
    </head>
    <body>
        <div class="error-container">
            <h2 class="error-title">⚠️ Error Crítico de Configuración</h2>
            <p class="error-message">
                El entorno de la aplicación no se inició correctamente. El servidor web falló al leer una o más variables de entorno requeridas para la conexión a la base de datos.
            </p>
            <div class="technical-details">
                <strong>Origen del problema:</strong> Asegúrese de que el módulo <code>mod_env</code> de Apache esté activo y que el archivo <code>.htaccess</code> esté ubicado en la raíz correcta del proyecto.
            </div>
        </div>
    </body>
    </html>
    <?php
    // Detener la ejecución del script por completo para proteger la app
    exit;
}

// 3. Si todas las variables existen con éxito, definir las constantes globales
define('DB_HOST', $db_host);
define('DB_NAME', $db_name);
define('DB_USER', $db_user);
define('DB_PASS', $db_pass);
define('DB_PORT', $db_port);

?>
