# Diagnóstico preliminar del instalador

Estado: implementado parcialmente en `WWW/instalador2/releases/0.0.2/`; no demuestra una instalación completa. Este documento describe el código revisado, no una prueba ejecutada en el servidor.

1. `WWW/instalador1/instalador.php` revisa `__DIR__/.config/`, prioriza `home_dir.php` y no lee contenidos. Sin estado pasa directamente a instalador2; con estado crea y valida una clave privada antes de continuar.
2. `WWW/instalador2/index.php` selecciona la release con versión válida más alta y delega a `releases/<versión>/installer.php`.
3. La entrada de release exige sesión segura creada por instalador1, HTTPS y autorización vigente. Luego determina `HOME/crm` y ejecuta [crm_preflight](../funciones/crm_preflight.md) desde `releases/0.0.2/preflight.php`.
4. La función comprueba PHP 8.4 para el CRM, extensiones, rutas, dependencias, la lectura de `<HOME físico del CRM>/.config/.env` y metadatos de la release activa.
5. Si todas las comprobaciones resultan verdaderas, responde 200 con un mensaje general; si alguna falla o hay una excepción, responde 503 con un mensaje general.

La fase 2 solo realiza este diagnóstico: no conecta a MariaDB, no inicia Laravel y no llama las funciones de `security.php`. La raíz privada se busca en ubicaciones convencionales relativas al árbol de publicación. La selección interactiva de otra raíz privada y el wizard de instalación siguen pendientes. El diagnóstico solo comprueba que `<HOME físico del CRM>/.config/.env` sea legible: no lo crea, modifica ni muestra su contenido.
