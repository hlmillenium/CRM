# Snapshot de Contexto Técnico — 2026-10-27B-FIN

## Objetivo

Desarrollar `CRM Servicio` como una aplicación nueva sobre Laravel, Blade, Livewire y Alpine.js, conservando los datos existentes y manteniendo `CRM Ventas` fuera de alcance. El usuario final recibirá un paquete preempaquetado, sin ejecutar Composer ni npm.

## Estado actual

- El código PHP heredado bajo `src/` se conserva sin mover ni sobrescribir.
- Se creó un espacio Laravel aislado en `src/laravel/`.
- Se instalaron Laravel `13.39.0`, Livewire `4.4.8` y dependencias PHP mediante Composer.
- Se generó `src/laravel/composer.lock` y existe `src/laravel/vendor/`.
- Laravel posee arranque, configuración de base MySQL/PostgreSQL, proveedor provisional para `SYS_USERS`, servicio provisional de privilegios, rutas y vistas mínimas.
- El login funcional se pospone para la próxima sesión. La base existente no debe considerarse autenticación operativa.
- No se instaló npm ni se configuró Vite.

## Archivos modificados o creados en esta etapa

- `AGENTS.md`.
- `agents/desarrollo_notas_importantes.md`.
- `skills/crm-installer/SKILL.md` y `skills/crm-backup-purge/SKILL.md`.
- Las especificaciones de instalación, RBAC, backups, errores, SMTP y preguntas resueltas en `specs/`.
- Los manuales técnicos pertinentes en `docs/`.
- `dev_state/manuals/notas_de_desarrollo.md`, `roles.md` y `diccionario_terminos.md`.
- `dev_state/questions/2026-10-27-pendientes-laravel-base-login.md`.
- `dev_state/improvements/2026-10-27-mejoras-base-laravel.md`.
- Este snapshot.
- En `src/laravel/` existen archivos nuevos de la base técnica y dependencias; en esta actualización documental no se modificó código.

El estado previo del repositorio también contiene cambios del usuario en `database/computacioncom_crm.sql`, una eliminación de `database/cambios.sql` y archivos SQL de propuesta. No fueron modificados en esta etapa.

## Decisiones

- Laravel 13 y PHP 8.3+ son el objetivo.
- Livewire 4 se utilizará junto con Blade y Alpine.js; Livewire ya incluye Alpine y no debe cargarse dos veces.
- `SYS_USERS.PRIVILEGES` es la única fuente de autorización.
- No se crearán tablas paralelas de usuarios, roles o sucursales.
- Se conservarán usuarios, sucursales, códigos postales, notas, datos de prueba e identificadores existentes.
- MySQL/MariaDB es el primer motor de validación; PostgreSQL se tratará mediante compatibilidad y pruebas separadas.
- Las migraciones deben ser aditivas, reversibles y no destructivas.
- El login tendrá diseño propio; después de autenticación y selección de sucursal se usará el Front End corporativo.

## Problemas y riesgos

- Falta probar conexión y autenticación contra el esquema real.
- La tabla `SYS_SESSIONS` propuesta todavía no existe en la base; `SYS_DRAFTS` también está pendiente.
- Debe verificarse que la clave AES y el IV globales actuales permitan descifrar `PRIVILEGES`.
- La selección de sucursal, vista consolidada, `SESSION_VERSION`, `REQUIERES_PSW_CHANGE`, auditoría y cambio de IP no están integrados funcionalmente.
- La regla de nomenclatura minúscula debe conciliarse con PSR-4 y los nombres de clases Laravel.
- Vite/npm y los assets de producción aún no están preparados.

## Pruebas realizadas

- `composer install --no-interaction --prefer-dist`: dependencias instaladas correctamente.
- `composer dump-autoload --optimize`: correcto.
- `php artisan about`: correcto.
- `php artisan route:list --except-vendor`: correcto; tres rutas base registradas.
- `php artisan package:discover --ansi`: correcto.
- `php -l` sobre `app/`, `bootstrap/`, `config/`, `routes/` y `public/`: correcto.
- No se probaron consultas contra la base ni autenticación real.

## Pendientes

- Implementar y probar el login completo.
- Implementar selección y fijación de sucursal, incluyendo `BACKUP_OPERATOR` y vista consolidada.
- Implementar middleware de usuario deshabilitado, versión de sesión, cambio obligatorio de contraseña, IP y auditoría.
- Configurar Vite/npm y empaquetar assets.
- Crear pruebas unitarias, integración, seguridad, responsive y de compatibilidad MySQL/PostgreSQL.
- Completar instalador, errores, SMTP, backups, purgas y módulos de CRM Servicio.

## Próximo paso

Reanudar con el login: validar el proveedor `SYS_USERS`, descifrado global de `PRIVILEGES`, políticas de contraseña, sesión segura, auditoría de acceso y selección de sucursal, primero contra una base de desarrollo conservando los datos existentes.

## Restricciones y autorizaciones

- No modificar `src/config/manual_config.php` ni `src/config/credenciales_mysql.php`.
- No modificar `database/computacioncom_crm.sql` sin mostrar el diff completo y recibir exactamente `ACTUALIZAR SQL`.
- No ejecutar SQL sobre la base real sin autorización específica.
- No crear usuarios, contraseñas, claves, IV ni datos de prueba en archivos del repositorio.
- No cambiar código ni dependencias durante esta actualización documental.
- CRM Ventas continúa fuera de alcance.
