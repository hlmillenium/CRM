# Snapshot de Contexto Técnico CRM Servicio — 2026-11-04

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Objetivo

Implementar CRM Servicio como aplicación Laravel 13 nueva sobre la base existente, conservando datos, identificadores y reglas aprobadas, sin incorporar lógica de CRM Ventas.

## Estado actual

- Laravel `13.39.0`, Livewire `4.4.8`, PHP disponible `8.5.11`.
- La aplicación aislada está en `src/laravel/`.
- El flujo Laravel contiene login, cambio obligatorio de contraseña, selección de sucursal, contexto de sesión, usuarios, grupos, permisos y auditoría básica.
- La autorización nueva consulta `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; ya no depende del campo legado `SYS_USERS.PRIVILEGES`.
- Los usuarios se administran sobre `SYS_USERS`; los grupos sobre `SYS_GROUPS`; las asignaciones usan `SYS_USER_GROUPS` y `SYS_USER_BRANCHES`.
- La selección usa sucursales `GLO_BRANCHES` con `BCH_CRM = 2`; `BRANCH_ID = 0` solo existe en sesión para vista consolidada.
- La cookie Laravel está configurada como `__Host-SessionID`, `Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/` y sin dominio.
- Se retiraron, con autorización explícita, `src/template.php` y `src/temp_clear_session.php`.

## Archivos modificados durante la sesión

- `src/laravel/app/Http/Middleware/EnsureCrmContext.php`
- `src/laravel/app/Livewire/Auth/BranchSelection.php`
- `src/laravel/app/Livewire/Auth/Login.php`
- `src/laravel/app/Livewire/Auth/PasswordChange.php`
- `src/laravel/app/Livewire/Sys/Groups.php`
- `src/laravel/app/Livewire/Sys/Users.php`
- `src/laravel/app/Models/SysGroup.php`
- `src/laravel/app/Services/AuthenticationService.php`
- `src/laravel/app/Services/AuthorizationService.php`
- `src/laravel/app/Services/AuditService.php`
- `src/laravel/app/Services/GroupService.php`
- `src/laravel/app/Services/PrivilegeService.php`
- `src/laravel/app/Services/UserAdminService.php`
- `src/laravel/resources/views/livewire/auth/password-change.blade.php`
- `src/laravel/resources/views/livewire/dashboard.blade.php`
- `src/laravel/resources/views/livewire/sys/groups.blade.php`
- `src/laravel/resources/views/livewire/sys/users.blade.php`
- `src/laravel/routes/web.php`

## Decisiones vigentes

- El alcance activo es únicamente CRM Servicio.
- `GLOBAL_ADMIN` administra usuarios, grupos y permisos; no se conceden permisos por indicadores legados.
- `ALLOW` habilita y `DENY` prevalece; lo no declarado queda denegado.
- Los registros operativos no se eliminan físicamente; usuarios y grupos se deshabilitan y se conserva su identificador técnico.
- Se mantienen al menos dos `GLOBAL_ADMIN` habilitados con permisos globales.
- Los cambios de contraseña, grupos, asignaciones y estado incrementan `SESSION_VERSION`.
- La sucursal seleccionada se valida al iniciar sesión y nuevamente en el middleware de contexto.
- No se ejecutan migraciones ni cambios directos al dump SQL sin autorización posterior.

## Problemas y limitaciones

- No se ejecutaron pruebas funcionales contra una copia real de MySQL/MariaDB.
- La política de sesiones simultáneas y reemplazo de sesiones todavía no está completa.
- El instalador Laravel, SMTP, backups globales, restauración, purgas y carga de recursos visuales siguen pendientes.
- La auditoría básica está conectada, pero falta validar request IDs compartidos, rollback con conexión independiente y notificaciones.
- La vista todavía no tiene la implementación final de la plantilla corporativa, tokens Tailwind ni assets Vite.
- El worktree ya contenía cambios previos en documentación y `database/computacioncom_crm.sql`; no fueron corregidos ni revertidos.

## Pruebas realizadas

- `php -l` correcto en los archivos PHP modificados.
- `php artisan route:list` correcto para login, sucursal, cambio de contraseña, usuarios y grupos.
- `php artisan package:discover` correcto.
- `php artisan about` correcto para Laravel, PHP, entorno, drivers y sesión.
- Revisión estática de referencias del PHP legado.
- No se probó login real porque no se ejecutó conexión contra la base de desarrollo.

## Pendientes

- Resolver las preguntas de `dev_state/questions/2026-11-04-preguntas-pendientes-por-pantalla.md`.
- Implementar sesiones simultáneas, cierre confirmado de sesiones y notificaciones.
- Completar auditoría y `SYS_ERRORLOG` de todos los caminos de error y rollback.
- Implementar instalador Laravel y verificación posterior.
- Preparar pruebas PHPUnit/Livewire y pruebas de integración contra una copia de desarrollo.
- Configurar y validar Vite/Tailwind y la plantilla corporativa.
- Definir el retiro controlado del PHP legado restante.

## Próximo paso

Crear una copia de desarrollo de la base, verificar el esquema de autenticación y ejecutar pruebas de login, RBAC, grupos, usuarios, asignaciones y sucursales sin tocar la base real protegida.

## Restricciones y autorizaciones

- `database/computacioncom_crm.sql` permanece protegido.
- `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- `temp/` y `*.md.bak` se excluyen del contexto ordinario.
- No se permiten `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos sobre una base real.
- Las decisiones SQL pendientes se documentan en `dev_state/questions/`.
- La modificación de `AGENTS.md` fue autorizada en esta sesión mediante `CAMBIAR DIRECTIVAS`; futuros cambios de directivas requieren una autorización equivalente.
