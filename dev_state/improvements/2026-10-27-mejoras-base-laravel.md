# Mejoras e ideas: base Laravel 2026-10-27

Estas propuestas no están implementadas ni autorizan cambios por sí mismas.

- Crear un comando de empaquetado que verifique `composer.lock`, `vendor/`, assets compilados, permisos de `storage/`, ausencia de `.env` y ausencia de secretos antes de generar el paquete final.
- Incorporar una matriz de pruebas para MySQL/MariaDB y PostgreSQL que compruebe consultas preparadas, comparación case-insensitive de `LOGIN_ID`, cifrado global y filtros por sucursal.
- Implementar primero un `SysUserProvider` probado en aislamiento y después los middlewares de usuario deshabilitado, `SESSION_VERSION`, cambio de contraseña y selección de sucursal.
- Agregar pruebas de seguridad para cookie `__Host-SessionID`, cambio de IP, regeneración de sesión, CSRF, mensajes genéricos y cierre ante sucursal deshabilitada.
- Crear un verificador documental que detecte referencias obsoletas a `src/installer.php`, dependencias no instaladas, `BRANCH_ID = 1` como HQ y afirmaciones de que Laravel aún no está preparado.
- Mantener una lista de archivos protegidos y una comprobación automática que rechace cambios en `credenciales_mysql.php`, `manual_config.php` y el dump SQL.
- Preparar un paquete de assets reproducible con Vite, pero mantener una página de diagnóstico sin assets compilados para detectar fallas de despliegue sin mostrar una pantalla blanca.
