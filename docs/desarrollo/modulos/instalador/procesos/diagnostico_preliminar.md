# Diagnóstico preliminar del instalador

Estado: implementado parcialmente en la release `0.0.2`; no demuestra una instalación completa. Este documento describe el código revisado, no una prueba ejecutada en el servidor.

1. `home/public_html/crm/installer.php` prepara cabeceras, determina `home/crm` y comienza con respuesta HTTP 503.
2. Si PHP es al menos 8.0 y puede leer `current/installer/preflight.php`, carga el archivo y ejecuta [crm_preflight](../funciones/crm_preflight.md).
3. La función comprueba PHP 8.4 para el CRM, extensiones, rutas, dependencias, la lectura de `<raíz privada CRM>/.crm/config/.env` y metadatos de la release activa.
4. Si todas las comprobaciones resultan verdaderas, responde 200 con un mensaje general; si alguna falla o hay una excepción, conserva 503 y muestra un mensaje general. Ofrece volver a verificar.

La entrada actual solo realiza este diagnóstico: no genera ni valida el código de acceso de la prueba separada, no conecta a MariaDB, no inicia Laravel y no llama las funciones de `security.php`. La raíz privada se busca en las ubicaciones convencionales `crm/` o `HOME/crm/` relativas al directorio base detectado; la selección interactiva de otra raíz privada sigue pendiente del paso 1. El diagnóstico solo comprueba que `.crm/config/.env` sea legible: no lo crea, modifica ni muestra su contenido.
