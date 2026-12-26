# CRM Servicio — espacio Laravel

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Directiva vigente — 2026-11-17

Este release contiene la línea base Laravel de CRM Servicio. La arquitectura objetivo suma CRM Ventas y Administración Central. Ventas y Service compartirán identidad/login inicial, con acceso enrutado por roles; al cambiar de módulo se requiere autenticación nueva y las sesiones son independientes. Administración Central conserva login y sesión propias.

La estructura mantiene el código Laravel, vendor, configuración, storage y secretos fuera de la raíz web. La entrada web y recursos requeridos por HTTP de CRM se ubican en `home/public_html/crm/`; la raíz `home/public_html/` puede alojar otros usos.

Este directorio contiene la aplicación Laravel de CRM Servicio en la línea base actual.

## Estado del release 0.0.2 — 2026-11-18

- La aplicación PHP existente ubicada directamente bajo `src/` se conserva sin mover ni sobrescribir.
- Este espacio es aislado y reversible.
- Registro histórico: CRM Ventas estaba fuera del alcance de aquella tarea.
- Se actualizaron Laravel a `13.43.0` y sus dependencias compatibles. Livewire permanece en `4.4.8`, que ya estaba actualizado dentro del constraint `^4.0`.
- `composer.lock` y `vendor/` reflejan el conjunto resuelto para este release.
- Blade está incluido en Laravel. Livewire incluye Alpine.js; no se carga una segunda instancia.
- Se configuraron Vite `8.3.8`, `laravel-vite-plugin` `3.2.1` y Tailwind CSS `4.3.5` mediante `package.json` y `package-lock.json`.
- Vite compila los assets y el manifest en `home/public_html/crm/build/`, listos para servirse bajo `/crm/build/`.
- Node/npm se usan solo para desarrollo y empaquetado; el usuario final recibe `vendor/` y los assets compilados.
- Todavía no se ejecutan migraciones ni se modifica la base de datos.
- Estado histórico del 2026-10-27: la integración de login se encontraba en preparación. El login inicial de CRM Servicio ya existe en la línea base actual; el login común con Ventas sigue siendo objetivo futuro.


## Estructura objetivo

- `app/`: clases Laravel, servicios, middleware, Policies y componentes Livewire.
- `bootstrap/`: arranque de Laravel.
- `config/`: configuración del framework y adaptadores CRM.
- `database/`: migraciones aditivas y seeders controlados; no contiene una copia modificable del dump protegido.
- public/: entrada y assets del árbol Laravel; en el despliegue objetivo se mapea selectivamente a `home/public_html/crm/` sin exponer el resto del proyecto.
- `resources/`: vistas Blade, estilos y recursos frontend.
- `routes/`: rutas web protegidas y rutas del instalador.
- `storage/`: caché, logs y archivos temporales de Laravel.
- `tests/`: pruebas unitarias, integración, seguridad y responsive.

## Reglas de integración

- La autenticación utilizará `SYS_USERS` mediante un proveedor personalizado.
- La autorización se basa en SYS_USERS.ROLE, SYS_USER_GROUPS y SYS_GROUP_PERMISSIONS; una acción no declarada queda denegada.
- `GLO_BRANCHES`, `BRANCH_ID`, `SESSION_VERSION` y `REQUIERES_PSW_CHANGE` conservarán las reglas de CRM.
- Se preservarán los datos existentes, incluidos códigos postales, notas, datos de prueba, usuarios, sucursales e identificadores.
- Las dependencias y assets de producción se generarán durante el desarrollo y se entregarán preempaquetados.
- El despliegue final deberá incluir `vendor/`, el autoload y los assets compilados; el usuario final no ejecutará Composer ni npm.
- No se expondrán `home/crm/releases/`, el código, `vendor/`, `.env` ni `storage/`; solo se publica la entrada web prevista y los assets compilados de `home/public_html/crm/`.

## Validaciones realizadas

- `composer update laravel/framework livewire/livewire --with-all-dependencies`: correcto; Laravel quedó en `13.43.0`, Livewire en `4.4.8` y no se encontraron avisos de vulnerabilidad.
- `npm install`: correcto; cero vulnerabilidades reportadas.
- `npm run build`: correcto; manifest y CSS compilado generados en `home/public_html/crm/build/`.
- Laravel ejecutó `artisan package:discover` correctamente durante la actualización de Composer.
- `php artisan about`: correcto.
- `php artisan route:list`: correcto; las rutas base fueron registradas.
- `php artisan package:discover`: correcto; Livewire y sus dependencias fueron descubiertos.
- `php -l`: sintaxis PHP correcta en `app/`, `bootstrap/`, `config/`, `routes/` y `public/`.

La conexión contra la base real y la ejecución de cambios SQL no forman parte de esta preparación.

## Ubicaciones físicas históricas — 2026-11-18

Este release es `home/crm/releases/0.0.2/`. Al 2026-11-18, la configuración y almacenamiento se resolvían desde `home/crm/shared/`; la entrada web estaba en `home/public_html/crm/`. La ruta `home/crm/current` aún no se había creado; el enlace de despliegue quedaba pendiente de verificar con el hosting.


## Estado verificado del login — 2026-11-24

Este es el release activo local mediante `home/crm/current/`. La pantalla permite mostrar/ocultar contraseña y muestra estado de validación durante el envío. La suite focalizada de autenticación y acceso Livewire pasó con 14 tests/214 assertions. La aceptación manual en navegador queda pendiente.

## Continuidad documental — 2026-11-27

Las decisiones recientes sobre roles, permisos y tareas se documentan en `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`. Son objetivos y pendientes de diseño; esta nota no afirma cambios en el release ni validación nueva. El estado local y las pruebas anteriores conservan las fechas y límites indicados arriba.

## Actualización de rutas y configuración — 2026-12-24

> **Nota documental:** las referencias anteriores a `home/public_html/crm/` y `home/crm/shared/` describen el estado histórico local. El contrato vigente se documenta en `docs/manual_instalacion.md` y `docs/estructura_directorios_crm.md`.

- Los componentes públicos del CRM se instalan bajo una única `<raíz pública>` (por ejemplo `/var/www/html/crm/`), con `instalador.php`, `instalador2/`, entradas públicas y `.config/home_dir.php` en la misma raíz.
- `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`) es el mapa único con `home` (raíz privada), `config_dir`, `storage_dir`, `routes.public_root`, `routes.public_url_path`, `releases` y `active_release`. Es regular, sin enlace simbólico, `0600`, responde 404 directo y `.config/` debe estar denegado por el servidor.
- La entrada pública de Laravel debe leer el mapa, validar `routes.public_root`, resolver la release y definir `CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH` antes de cargar `bootstrap/app.php`. `bootstrap/app.php` debe usar esas constantes con `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`.
- El código actual de `bootstrap/app.php` todavía calcula rutas con heurísticas (`basename(...) === 'releases'`, `public_html/crm`, `shared/storage`) y debe migrarse al contrato; esta nota no autoriza cambios de código ni declara implementada la integración.
- Si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras cambiar `.env`, rutas o storage se limpia y regenera la caché. `storage_dir` debe contener `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles. La prueba integral HTTP/CLI en hosting sigue pendiente; solo se verificó aisladamente el mecanismo de Laravel 13.48.0.
