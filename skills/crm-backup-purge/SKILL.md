---
name: crm-backup-purge
description: Implement and review CRM global database backups and pre-deletion purges with strict authorization, verification, audit logging, and transactional safety.
---

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


# CRM backup and purge

> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> Estado técnico 2026-10-27: la base Laravel está preparada en `src/laravel/`, pero los servicios de backup y purga todavía no se implementaron ni se probaron. Esta skill no autoriza cambios SQL ni ejecución de backups sobre la base real.

## Ubicaciones vigentes — 2026-11-18

Laravel está en `home/crm/releases/<versión>/`; los datos persistentes están en `home/crm/shared/storage/`. Los backups deben almacenarse en la ubicación privada aprobada; nunca bajo `home/public_html/`. La reubicación no implementa ni autoriza ejecutar backups o purgas.

## Alcance vigente del repositorio

- El código activo corresponde a `CRM Servicio`.
- La implementación y ejecución de SQL están pausadas; esta skill no autoriza cambios en el dump ni purgas sobre una base instalada.
- Los backups son globales y no aceptan filtros por sucursal.
- Toda pregunta o decisión no resuelta debe registrarse en `dev_state/questions/`; las mejoras, en `dev_state/improvements/`.

## Integración Laravel

- El backup y la purga se implementarán como servicios Laravel con componentes Blade/Livewire y controles Alpine únicamente visuales.
- La autorización se validará en servidor mediante middleware, Policies, `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.
- El usuario final recibirá el runtime PHP, `vendor/` y assets compilados; no ejecutará Composer ni npm.
- La base existente y sus datos se conservarán; ninguna pantalla Livewire podrá ejecutar purgas sin las confirmaciones y transacciones definidas aquí.

## Documentación por producto

- Las reglas compartidas de backup, purga y configuración se documentan en `docs/manual_configuracion_comun.md` y `docs/manual_operador_backup.md`.
- Las diferencias propias de cada producto deben documentarse en `docs/crm_service_manual_proyecto.md` o `docs/crm_ventas_manual_proyecto.md`.
- La existencia del manual de Ventas no autoriza implementar ni ejecutar operaciones de Ventas.

Use this skill for CRM backup, retention, purge, restoration-test, or backup-verification work.

## Mandatory rules

- Treat backups and purges as global operations. Never accept or invent branch, region, or subdivision filters.
- Authorize manual `GLOBAL_BACKUP` execution for `GLOBAL_ADMIN` and `BACKUP_OPERATOR`; authorize manual `PURGE_BACKUP` execution only for `GLOBAL_ADMIN`. Do not implement automatic execution or scheduling.
- Support only the two defined modes: full database backup and pre-deletion purge backup.
- For a purge, use this order: begin transaction, export rows to be deleted, verify the export, delete rows, commit.
- On export or verification failure, roll back immediately and do not delete.
- After every rollback, record the rollback in `SYS_ERRORLOG` using an independent transaction or connection when necessary, and notify the user with safe HTML.
- Record every failure and recovery event in `SYS_ERRORLOG` using the project's safe error handling conventions.
- Treat `LAST_BACKUP_DATE`, backup policy values, and SMTP transport settings as global configuration. Only `MAIL_FROM_EMAIL` and `MAIL_FROM_NAME` are branch-specific.
- Do not expose credentials, secrets, SQL traces, internal paths, or raw exception details in user-facing output.
- Keep backups in the configured private `archivos_crm` directory and verify actual PHP filesystem access rather than relying on an undisclosed server username.
- Apply the retention policy only after confirming the current project specification; annual purge backups have a five-day retention decision.
- Global backup verification must preserve and validate the CRM foreign-key graph: branch columns reference `GLO_BRANCHES`, stock movements reference stock items, and order parts/texts reference service orders. Duplicate foreign keys must be rejected during verification.

## Verification

Verify that the backup exists, is non-empty, is readable, and contains the expected complete scope. If a temporary database is configured, use it only for the explicitly approved restoration test and keep its credentials encrypted in `SYS_CONFIG`.

## Safety boundary

Do not modify `database/computacioncom_crm.sql`, protected configuration files, or production data without the authorizations required by `AGENTS.md`. Present SQL before applying schema changes and require the exact authorization `ACTUALIZAR SQL`.
## Actualización de configuración visual 2026-10-28

Los backups globales deben incluir el logo, la imagen del servicio, las paletas aprobadas —incluida `PALETTE_HIGH_CONTRAST`—, `PALETTE_DEFAULT`, `PALETTE_USER_CHANGE` y las preferencias individuales `SYS_USERS.PALETTE_ACTIVE`. No se deben filtrar por sucursal. Las propuestas SQL pendientes no forman parte de una ejecución automática de backup o purga.

## Actualización aprobada 2026-10-30

## Estado técnico 2026-11-04

- Backup global, backup de purga y restauración siguen pendientes en Laravel.
- La nueva autenticación no habilita por sí sola operaciones de backup, restauración o purga.
- Cada operación futura deberá validar permisos en servidor, usar alcance global, registrar auditoría y comprobar la restauración antes de eliminar datos.

La verificación de backups debe comprobar `ON DELETE RESTRICT` y `ON UPDATE RESTRICT` —o `NO ACTION` equivalente— para relaciones de sucursales, usuarios, artículos, movimientos, órdenes y detalles. Debe rechazar `CASCADE`, `SET NULL`, registros huérfanos y restricciones duplicadas. Las consultas preparatorias están en `database/cambios7.sql`.

## Actualización de contexto — 2026-11-12

- La verificación futura deberá conservar `SYS_DISABLED_BEHAVIOR` y sus 18 filas iniciales en backups globales.
- La existencia de esa tabla no demuestra que la aplicación ya aplique sus estados.
