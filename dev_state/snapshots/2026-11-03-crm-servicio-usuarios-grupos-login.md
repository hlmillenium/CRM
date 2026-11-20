# Snapshot técnico CRM Servicio — 2026-11-03

## Estado aprobado

- El desarrollo activo es únicamente CRM Servicio.
- La autorización no utiliza `SYS_USERS.PRIVILEGES`. La fuente exclusiva es `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.
- Los permisos de grupos se combinan: `ALLOW` habilita, `DENY` explícito prevalece y lo no declarado queda denegado.
- `SYS_USERS.BRANCH_ID` es la sucursal predeterminada. `SYS_USER_BRANCHES` define el alcance por sucursal. `BRANCH_ID = 0` solo existe en sesión para vista consolidada.
- Sin sucursales activas, solo un `GLOBAL_ADMIN` global puede ingresar para crear o habilitar una sucursal; no puede operar hasta seleccionar una sucursal activa.
- Deben existir al menos dos `GLOBAL_ADMIN` habilitados con permisos globales.
- Solo `GLOBAL_ADMIN` administra grupos y permisos. `BRANCH_ADMIN` asigna grupos existentes dentro de sus sucursales autorizadas.
- Un usuario sin grupos activos o permisos efectivos no completa el login y se informa a los `GLOBAL_ADMIN` por email. El email es independiente del resultado del CRM.
- `PASSWORD_CHANGED_AT` se almacena en UTC; el vencimiento es de 365 días. `NULL` o `REQUIERES_PSW_CHANGE = '1'` obliga el cambio.
- El bloqueo de autenticación es de 15 minutos tras 5 fallos, 30 minutos tras otros 5 y luego administrativo.
- Todos los usuarios requieren `USR_EMAIL` con formato `usuario@dominio`; no se envía verificación por correo y no se permite reutilizar un email, sin distinguir mayúsculas/minúsculas.
- Solo administradores modifican emails: `GLOBAL_ADMIN` para cualquiera y `BRANCH_ADMIN` dentro de su alcance. El usuario no modifica el propio. Cambiar el email no invalida sesiones.
- `SYS_GROUPS.GROUP_ID` es técnico, autoincremental e inmutable. `GROUP_CODE` es obligatorio, único case-insensitive y administrable por `GLOBAL_ADMIN` mientras el grupo esté habilitado; `BRANCH_ADMIN` no puede modificarlo. `GROUP_NAME` es descriptivo.
- Usuarios y grupos no se eliminan físicamente. Al deshabilitar se antepone `DEL-` a `LOGIN_ID` o `GROUP_CODE`; al rehabilitar se retira el prefijo y se valida unicidad.

## Sesiones simultáneas

- `GLOBAL_ADMIN` puede mantener sesiones simultáneas.
- Los demás usuarios requieren `SESSION_CONCURRENT_LOGIN`.
- La política individual se diseñará en `SYS_USER_SESSION_POLICY`, pendiente de autorización SQL.
- Sin permiso, se pregunta si se desean cerrar todas las sesiones anteriores. Se exige una segunda confirmación; si acepta se invalidan todas y se crea la nueva; si rechaza, se conserva la anterior.
- Una sesión activa tuvo actividad durante la última hora. Antes de deshabilitar usuarios o grupos se consultan las sesiones, se muestra el listado y se exige doble confirmación. Si la búsqueda falla, se bloquea la operación.
- Los eventos se auditan con request ID. El email se envía después del resultado y no condiciona la operación.
- `LOGIN_ID` debe tener 8-32 caracteres alfanuméricos. `GROUP_CODE` debe tener 3-60 caracteres con letras, números, guion o guion bajo; no puede comenzar con `DEL-` en altas nuevas.
- No se implementará migración automática desde modelos antiguos ni desde `USER_BRANCHS`.
- `SESSION_CONCURRENT_LOGIN` será una acción de `SYS_GROUP_PERMISSIONS` sobre `SYS_SESSIONS`. Los destinatarios se guardan en `SYS_USER_SESSION_POLICY_RECIPIENTS` y las notificaciones se registran primero en `SYS_EMAILS_LOG`.
- El listado de sesiones activas muestra solo identificador parcial, IP, agente resumido, última actividad y dispositivo/navegador inferido.

## Estado de implementación

Estas decisiones documentales todavía requieren adaptación del código heredado y de la aplicación Laravel provisional. No se realizaron cambios en `src/` ni en el esquema SQL protegido.

## Pendientes relacionados con tareas y emails

La especificación y el SQL propuesto para `SYS_USER_TASKS` y `SYS_USER_TASK_EMAILS` están documentados, pero no fueron ejecutados. La lista operativa se conserva en `dev_state/questions/2026-11-03-pendientes-tareas-emails.md`.
