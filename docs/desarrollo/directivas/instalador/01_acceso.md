# Paso 2 · Acceso al instalador

**Estado: transferencia de sesión protegida implementada localmente; wizard e integración funcional completa pendientes.** El instalador se distribuye en un ZIP separado que el usuario descomprime manualmente en el servidor. Contiene PHP nativo y no requiere Composer, Laravel ni herramientas adicionales.

## Acceso y transferencia

1. Instalador2 tiene autorización independiente con clave privada en archivo y sesión propia `__Host-Installer2SessionID`; no reutiliza ni destruye la sesión de instalador1. Rechazar el acceso directo sin clave válida (véase `temp/instalador2_requerimientos.md` §5.2–5.3).
2. Las solicitudes sensibles requieren HTTPS, sesión protegida y controles CSRF.
3. No pasar claves de confirmación ni datos de autorización en la URL.
4. La entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni `REQUEST_URI`/`SCRIPT_NAME`; lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2` y valida que `routes.public_root` coincida con la raíz derivada. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por su contrato. El mapa no se descarga ni se muestra por HTTP y el servidor debe denegar `.config/`. **Estado actual (actualizado el 2026-12-26):** `WWW/instalador2/releases/0.0.2/` implementa localmente la lectura/validación de `CRM_INSTALL_HOME_V2` con `routes.public_root` y el completado atómico; la integración Laravel, el bloqueo HTTP y la verificación en hosting están pendientes.
5. El punto 1a no solicita HOME. El punto 1b lo solicita si no puede resolverse y lo registra en el mapa (`home`, `config_dir`, `routes.public_root`, `routes.public_url_path`, entre otros campos).

## Contrato de rutas y mapa de instalación

- `<raíz pública>/.config/home_dir.php` (`__DIR__/.config/home_dir.php` junto al archivo único `instalador.php`) es el mapa único de instalación (`CRM_INSTALL_HOME_V2`). Rige la resolución de `HOME` privada, `config_dir`, `storage_dir`, releases y ruta pública para instalador1, instalador2 y Laravel.
- Laravel recibe las rutas desde ese mapa como constantes (`CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`, etc.) antes de cargar `bootstrap/app.php`; no usa `dirname`/`basename` para adivinar `.config`, `storage` o `public_html/crm`.
- Véase el [contrato completo en el manual](../../../manual_instalacion.md) y [configuración privada](03_configuracion_privada.md).

## ZIP de la aplicación

Después del paso 1, el usuario carga el ZIP de la aplicación y el instalador lo descomprime en el destino configurado. Debe preservar archivos existentes y detenerse ante conflictos que requieran sobrescritura no autorizada.

## Permisos finales

Al finalizar toda la instalación, el instalador quita el permiso `o+w` (`o-w`) de los directorios del árbol de instalación CRM. Conserva escritura únicamente en ubicaciones necesarias para la operación normal de PHP, como logs, sesiones, caché y almacenamiento. Verifica los permisos resultantes y no modifica rutas fuera del CRM.

[Volver al índice](README.md) · [Paso siguiente: .env](02_env.md)
