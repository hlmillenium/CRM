# Paso 2 · Acceso al instalador

**Estado: transferencia de sesión protegida implementada localmente; wizard e integración funcional completa pendientes.** El instalador se distribuye en un ZIP separado que el usuario descomprime manualmente en el servidor. Contiene PHP nativo y no requiere Composer, Laravel ni herramientas adicionales.

## Acceso y transferencia

1. Instalador2 solo acepta una sesión transferida desde instalador1. Rechazar el acceso directo sin autorización válida.
2. Las solicitudes sensibles requieren HTTPS, sesión protegida y controles CSRF.
3. No pasar claves de confirmación ni datos de autorización en la URL.
4. HOME se obtiene de `__DIR__/.config/home_dir.php`; este archivo no se descarga ni se muestra por HTTP.
5. El punto 1a no solicita HOME. El punto 1b lo resuelve o lo solicita si no puede deducirse y lo registra en el archivo anterior.

## ZIP de la aplicación

Después del paso 1, el usuario carga el ZIP de la aplicación y el instalador lo descomprime en el destino configurado. Debe preservar archivos existentes y detenerse ante conflictos que requieran sobrescritura no autorizada.

## Permisos finales

Al finalizar toda la instalación, el instalador quita el permiso `o+w` (`o-w`) de los directorios del árbol de instalación CRM. Conserva escritura únicamente en ubicaciones necesarias para la operación normal de PHP, como logs, sesiones, caché y almacenamiento. Verifica los permisos resultantes y no modifica rutas fuera del CRM.

[Volver al índice](README.md) · [Paso siguiente: .env](02_env.md)
