# Pendientes — tareas de usuario y emails automáticos — 2026-11-03

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Estado

La especificación funcional fue aprobada y se documentó en `specs/spec_user_tasks.md`. El SQL propuesto está en `temp/cambios10.sql` y todavía no fue ejecutado.

## Pendientes de SQL

1. Restablecer la conexión con la base remota. El último intento devolvió MySQL `2006: server has gone away`.
2. Verificar en la base remota la existencia real de `SYS_USER_TASKS`, `SYS_USER_TASK_EMAILS`, `SYS_USERS`, `GLO_BRANCHES` y `SYS_EMAILS_LOG` antes de aplicar cualquier DDL.
3. Confirmar que los tipos e índices de `SYS_USERS.USERS_ID`, `GLO_BRANCHES.BRANCH_ID` y `SYS_EMAILS_LOG.EM_LOG_RECORD_ID` sean compatibles con las claves foráneas de `cambios10.sql`.
4. Ejecutar una prueba de duplicidad/idempotencia antes de crear tareas y registros de email.
5. Revisar la política de retención de tareas y registros de emails antes de una instalación real.

## Pendientes de aplicación

1. Implementar la creación automática de tareas para eventos de login, sesiones, usuarios y grupos.
2. Implementar el registro de un elemento en `SYS_USER_TASK_EMAILS` por destinatario y por intento.
3. Vincular cada envío con `SYS_EMAILS_LOG` mediante `EMAIL_LOG_RECORD_ID`.
4. Procesar emails después de la operación principal sin bloquear ni revertir el flujo del CRM.
5. Implementar reintentos, estados `PENDING`, `SENT`, `FAILED` y `CANCELLED`, y mensajes de error seguros.
6. Aplicar `SESSION_CONCURRENT_LOGIN` desde `SYS_GROUP_PERMISSIONS` sobre `SYS_SESSIONS`.
7. Auditar tareas, envíos, reintentos y fallos con `AUDIT_REQUEST_ID`.

## Validación pendiente

- Pruebas de creación por `SYSTEM`, `USER` y `AUTOMATION`.
- Pruebas de tareas globales con `BRANCH_ID = NULL`.
- Pruebas de destinatarios explícitos y destinatarios `GLOBAL_ADMIN` por defecto.
- Pruebas de fallo de email sin rollback de la operación principal.
- Pruebas de permisos, alcance por sucursal y acceso a tareas.
- Pruebas de no exposición de contraseñas, tokens, claves, payloads ni credenciales SMTP.
