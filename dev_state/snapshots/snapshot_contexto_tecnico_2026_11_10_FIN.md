# Snapshot de Contexto Técnico CRM Servicio — 2026-11-10

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Objetivo

Implementar CRM Servicio como una aplicación Laravel 13 nueva sobre la base existente, conservando datos, identificadores y reglas aprobadas, sin incorporar lógica de CRM Ventas ni migrar el PHP heredado.

## Estado actual

- La aplicación aislada se encuentra en `src/laravel/`.
- El stack objetivo es Laravel `13.39.0`, Livewire `4.4.8` y PHP `8.3` o superior; el entorno de trabajo reportó PHP `8.5.11`.
- Existe una base de proveedor `SYS_USERS`, autenticación, cambio obligatorio de contraseña, selección de sucursal, contexto de sesión, usuarios, grupos, permisos y auditoría básica.
- La autorización usa `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; `DENY` prevalece y lo no declarado queda denegado.
- Las sucursales se validan con `GLO_BRANCHES.BCH_CRM = 2`; `BRANCH_ID = 0` solo representa vista consolidada en sesión.
- La pantalla de acceso visual y la validación funcional completa se implementarán en la próxima sesión.
- La aplicación no está aprobada para producción.

## Archivos modificados documentalmente el 2026-11-10

- `AGENTS.md`
- `agents/desarrollo_notas_importantes.md`
- `skills/crm-tests-etapa/SKILL.md`
- `specs/spec_roles_rbac.md`
- `specs/spec_errorlog_email_smtp_installer.md`
- `specs/spec_pruebas_crm_servicio.md`
- `docs/crm_service_manual_proyecto.md`
- `docs/manual_mantenimiento.md`
- `dev_state/manuals/notas_de_desarrollo.md`
- `dev_state/questions/2026-11-10-preguntas-pendientes-por-pantalla.md`
- `dev_state/improvements/2026-11-10-mejoras-pruebas-documentacion.md`

No se modificaron `src/`, dependencias, `vendor/`, base de datos ni archivos protegidos.

## Decisiones

- El alcance activo continúa limitado a CRM Servicio.
- No se crearán tablas paralelas de usuarios, roles o sucursales propias de Laravel.
- Las pruebas se organizarán en `src/laravel/tests/unit/`, `feature/`, `integration/`, `livewire/`, `security/`, `fixtures/` y `support/`.
- Las pruebas de integración se realizarán contra una copia de desarrollo MySQL/MariaDB.
- Los reportes temporales se conservarán en `src/laravel/storage/testing/` sin secretos.

## Problemas y limitaciones

- No se ejecutaron pruebas funcionales contra una copia real de MySQL/MariaDB.
- La pantalla de acceso todavía no tiene su implementación visual final.
- Las sesiones simultáneas, reemplazo de sesiones y notificaciones están incompletos.
- La auditoría básica existe, pero falta validar request IDs, rollback con conexión independiente y `SYS_ERRORLOG` integral.
- El instalador, SMTP, backups, restauración, purgas y carga final de recursos visuales siguen pendientes.
- Vite/Tailwind y los assets finales todavía requieren configuración y validación.
- Las decisiones SQL pendientes continúan documentándose sin modificar el dump protegido.

## Pruebas realizadas

- `php -l` correcto en los archivos PHP modificados previamente.
- `php artisan route:list` correcto para las rutas existentes.
- `php artisan package:discover` correcto.
- `php artisan about` correcto en la validación previa.
- Revisión estática de referencias del PHP heredado.
- No se ejecutaron pruebas funcionales ni de integración contra la base de desarrollo en esta actualización.

## Pendientes

- Resolver las preguntas de `dev_state/questions/2026-11-10-preguntas-pendientes-por-pantalla.md`.
- Implementar la pantalla de acceso en la próxima sesión.
- Preparar la estructura real de tests y la matriz requisito → prueba.
- Obtener y validar una copia autorizada de desarrollo de MySQL/MariaDB.
- Probar autenticación, RBAC, sucursales, sesiones, usuarios, grupos, auditoría y reversión.
- Completar instalador, SMTP, backups, restauración, Vite/Tailwind y plantilla corporativa.

## Próximo paso

Implementar la pantalla de acceso y, a continuación, crear las primeras pruebas unitarias y Feature de autenticación sobre una copia de desarrollo, sin tocar la base real.

## Restricciones y autorizaciones

- CRM Ventas queda fuera de alcance.
- `database/computacioncom_crm.sql` permanece protegido.
- `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- No se modifica código en esta actualización.
- No se ejecutan `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos sobre una base real.
- `temp/` y `*.md.bak` se excluyen del contexto ordinario.
- Las decisiones SQL pendientes deben permanecer en `dev_state/questions/` hasta autorización posterior.
