# Snapshot de Contexto Técnico — CRM

**Fecha:** 2026-10-26  
**Alcance:** CRM Servicio  
**Estado:** documentación y directivas actualizadas; cambios de código y SQL pendientes de autorización específica.

## Objetivo

Mantener el contexto técnico vigente de CRM Servicio, incluyendo arquitectura, reglas de seguridad, inventario, usuarios, sesiones, auditoría, recuperación administrativa y restricciones de trabajo.

## Estado actual

- El trabajo activo se denomina CRM y está limitado a CRM Servicio.
- CRM Ventas permanece fuera de alcance.
- La aplicación mantiene una arquitectura PHP modular por sistema y entidad bajo `src/modules/`.
- Las tablas usan prefijos `SYS_`, `SERVICE_` y `SALES_`; los módulos se nombran en minúsculas.
- La configuración dinámica, sucursales, RBAC, sesiones seguras, PDO con consultas preparadas, CSRF, XSS y auditoría son reglas obligatorias.
- La base objetivo se denomina `computacioncom_crm`; el dump SQL continúa protegido.
- Los cambios de inventario y usuarios están definidos como propuesta y requieren implementación posterior.

## Archivos modificados o creados durante la evolución documentada

Según el estado del árbol de trabajo y las tareas realizadas, existen cambios o archivos relacionados en:

- `AGENTS.md`
- `agents/desarrollo_notas_importantes.md`
- `agents/backup_verification.md`
- `skills/crm-installer/SKILL.md`
- `specs/spec_roles_rbac.md`
- `specs/spec_rutina_instalacion.md`
- `specs/spec_errorlog_email_smtp_installer.md`
- `docs/crm_service_manual_proyecto.md`
- `docs/manual_configuracion_comun.md`
- `docs/manual_instalacion.md`
- `docs/manual_mantenimiento.md`
- `dev_state/manuals/notas_de_desarrollo.md`
- `dev_state/manuals/roles.md`
- `dev_state/manuals/diccionario_terminos.md`
- `dev_state/questions/2026-10-26-pendientes-inventario-usuarios.md`
- `database/cambios.sql` — propuesta SQL, no ejecutada.
- `database/computacioncom_crm.sql` — archivo existente en el árbol de trabajo; no fue modificado por esta tarea.

También existen otros cambios previos en el árbol de trabajo. No deben atribuirse automáticamente a esta sesión sin revisar el diff correspondiente.

## Decisiones confirmadas

### Inventario

- `GLO_STK_ITEMS_MAIN.STK_QUANTITY` será `DECIMAL(28,8) NULL DEFAULT NULL`.
- `NULL` significa cantidad inicial aún no determinada y se interpreta como cero al realizar el primer ingreso.
- Ingresos, egresos, devoluciones, ajustes, reparaciones y transferencias se registran en `GLO_STK_ITEMS_MOV`.
- `GLO_STK_ITEMS_MOV.QUANTITY` será decimal positivo y `IN_OUT` determinará si suma o resta.
- Las transferencias generan dos movimientos correlacionados dentro de la misma transacción.
- No se permite stock negativo salvo que `STK_NEGATIVE_ENABLED = '1'`.
- Un egreso rechazado por stock insuficiente muestra un mensaje HTML seguro, registra auditoría en `SYS_AUDIT_LOGS` y usa el código `VALIDATION-STOCK-001`.
- Los errores inesperados hacen `ROLLBACK` y se registran en `SYS_ERRORLOG` mediante una conexión o transacción independiente.
- `MOV_REQUEST_ID` es UUID v4, único y sirve para idempotencia y correlación de auditoría.

### Usuarios y sesiones

- Los usuarios nunca se eliminan físicamente.
- `USER_DISABLED = '1'` impide el login.
- Siempre deben existir al menos dos usuarios habilitados con `ROLE = GLOBAL_ADMIN` y `SCOPE = GLOBAL`.
- Un administrador no puede deshabilitarse a sí mismo; la deshabilitación de otro usuario requiere advertencia visible, confirmación y bloqueo de sesiones activas.
- `SESSION_VERSION` invalida sesiones cuando cambia información crítica y tiene un reinicio transparente al login cerca del límite blando.
- `REQUIERES_PSW_CHANGE = '1'` fuerza el cambio de contraseña después de un reseteo administrativo.
- Las contraseñas se almacenan únicamente con `password_hash()` y se verifican con `password_verify()`.
- La recuperación de emergencia usa códigos de un solo uso almacenados como hashes; generar un nuevo conjunto invalida el anterior.

## Problemas y riesgos conocidos

- La propuesta SQL debe compararse con el esquema instalado antes de aplicarse.
- Debe definirse cómo migrar movimientos históricos y completar `MOV_REQUEST_ID`, `USERS_ID` y nuevos campos obligatorios.
- La política exacta de contraseña segura todavía no está cerrada.
- Falta decidir el punto de entrada técnico para recuperar el acceso cuando ambos administradores globales están bloqueados.
- Debe definirse el catálogo formal de `REFERENCE_TYPE` y `REFERENCE_ID`.
- Las restricciones `CHECK` y claves foráneas deben verificarse contra la versión de MySQL realmente instalada.
- El árbol de trabajo contiene cambios previos y archivos protegidos; cualquier modificación debe separarse y revisarse con diff.

## Pruebas y validaciones realizadas

- Se leyó `AGENTS.md` y el snapshot técnico anterior.
- Se revisó el archivo de requisitos de stock proporcionado por el usuario.
- Se comparó conceptualmente la estructura de stock con el dump disponible.
- Se revisaron las reglas de inventario, usuarios, sesiones, auditoría y recuperación.
- Se ejecutó `git diff --check` sobre las áreas documentales modificadas; no se detectaron errores de whitespace.
- Se revisó `git status --short` para identificar cambios previos, archivos protegidos y archivos no rastreados.
- No se ejecutó SQL, no se modificó la base de datos y no se modificó código de aplicación en esta tarea.

## Pendientes

1. Confirmar la política exacta de contraseñas.
2. Definir el mecanismo de recuperación de emergencia para ambos administradores globales.
3. Diseñar la migración de datos históricos de movimientos.
4. Confirmar referencias comerciales y de reparaciones.
5. Confirmar comportamiento exacto del umbral del 90% de `SESSION_VERSION`.
6. Comparar el esquema instalado con `database/computacioncom_crm.sql`.
7. Revisar y aprobar el diff completo antes de cualquier cambio SQL.
8. Implementar código únicamente después de la autorización correspondiente.

## Próximo paso

Resolver las preguntas pendientes de `dev_state/questions/2026-10-26-pendientes-inventario-usuarios.md`, luego preparar una propuesta revisable de implementación y pruebas. La base de datos se modificará solo después de mostrar el SQL y recibir la autorización exacta `ACTUALIZAR SQL`.

## Restricciones y autorizaciones

- No modificar `src/config/manual_config.php`.
- No modificar `src/config/credenciales_mysql.php`.
- No modificar `database/computacioncom_crm.sql` sin autorización exacta `ACTUALIZAR SQL` y sin mostrar antes el diff completo.
- No ejecutar cambios directos en la base de datos.
- Para modificar `AGENTS.md` se requiere `CAMBIAR DIRECTIVAS`.
- La autorización recibida para este snapshot y las mejoras solo permite crear los dos archivos documentales solicitados.
- Esta tarea no autoriza modificaciones de código, SQL, migraciones, despliegues ni cambios en sistemas externos.
