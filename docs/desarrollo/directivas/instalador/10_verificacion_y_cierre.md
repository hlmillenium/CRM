# 10 · Verificación final y cierre

> **Vigencia 2026-12-23:** Es el paso 9. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [preparación inicial](01_acceso.md). `.env` se ubica en `<HOME físico del CRM>/.config/.env` y `.crypto` en `<HOME físico del CRM>/.config/.crypto`. No se acredita implementación completa ni pruebas en hosting.


Comprobar los resultados de las fases aplicables, presentar un resumen sin secretos y controlar el cierre del instalador. Verificar que los pasos sensibles queden protegidos y que no se puedan repetir de forma no autorizada. Registrar resultados de pruebas y limitaciones con evidencia.

**Estado:** el menú de Revisión de configuración y el botón **Cerrar fase 1 y pasar a fase 2** están implementados localmente en instalador1; el cierre exige `home_dir.php`, `.env` y `.crypto` válidos y redirige a `instalador2/`. La verificación en hosting y el wizard de instalador2 siguen pendientes. No declarar concluida la instalación por el solo hecho de que el diagnóstico preliminar o la prueba de acceso muestren OK.

**Pendiente obligatorio de permisos:** durante la instalación, el usuario crea manualmente el HOME privado del CRM y le asigna temporalmente `777` mediante las instrucciones de terminal Linux o cPanel. Instalador1 comprueba la escritura con `is_writable` sin reaplicar `chmod` sobre ese HOME y puede dejar temporalmente con permisos `0777` los directorios que crea (`.config` y `.config/install` del HOME, y `<directorio del instalador>/.config`). La ruta `<HOME ingresado>` es la raíz CRM literal indicada por el usuario; no se agrega otro subdirectorio `crm`. El archivo `home_dir.php` incluye la nota `NO MODIFICAR ESTE COMENTARIO` y el JSON con `remote_ip` y `created_at`, además de `home` y `routes`. Al finalizar la instalación completa, instalador2 debe retirar el permiso `o+w` de esos directorios, aplicar permisos restrictivos compatibles con la operación normal, conservar escritura solo en ubicaciones runtime necesarias y verificar cada resultado. No declarar la instalación finalizada si esa limpieza o su verificación falla.

[Volver al índice](README.md)
