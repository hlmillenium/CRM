# Especificación RBAC de CRM

> **Estado vigente 2026-11-10:** Especificación activa para CRM Servicio. La autorización utiliza el RBAC normalizado del esquema vigente. La implementación inicial requiere pruebas contra una copia de desarrollo antes de considerarse operativa.

## Fuente de autorización

La autorización se determina exclusivamente mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. Gates, Policies y middleware son capas de integración y no pueden conceder permisos que no estén declarados en esas tablas.

Los permisos efectivos se combinan entre grupos activos: un `ALLOW` válido habilita la acción, un `DENY` explícito prevalece y toda tabla o acción no declarada queda denegada. El alcance efectivo nunca puede superar las sucursales autorizadas del usuario.

Las acciones normalizadas son `CREATE`, `READ`, `UPDATE`, `DELETE`, `LIST` y `DISABLE`. La interfaz puede ocultar opciones, pero toda acción se valida nuevamente en el servidor.

## Integración Laravel

La aplicación se implementará sobre Laravel 13, PHP 8.3+, Blade, Livewire 4, Alpine.js y Vite. El proveedor de usuario utilizará `SYS_USERS`; no se crearán tablas paralelas de usuarios, roles ni sucursales. Alpine solo administrará estados visuales.

## Identidad y grupos

- `USERS_ID` es el identificador técnico interno.
- `LOGIN_ID` es único globalmente, se compara sin distinguir mayúsculas/minúsculas, se normaliza y no se revela en mensajes de error.
- `SYS_GROUPS.GROUP_ID` es la clave primaria técnica, autoincremental e inmutable.
- `SYS_GROUPS.GROUP_CODE` es el identificador administrable del grupo: obligatorio, único sin distinguir mayúsculas/minúsculas y no puede comenzar con `DEL-` en un alta nueva.
- `SYS_GROUPS.GROUP_NAME` es descriptivo y no reemplaza a `GROUP_CODE`.
- `GLOBAL_ADMIN` puede modificar `GROUP_CODE` mientras el grupo esté habilitado; `BRANCH_ADMIN` no puede hacerlo. Se valida formato y unicidad, y cambiarlo no altera `GROUP_ID`, asignaciones ni permisos.
- Los usuarios y grupos no se eliminan físicamente. Al deshabilitar un usuario se antepone `DEL-` a `LOGIN_ID`; al deshabilitar un grupo se antepone `DEL-` a `GROUP_CODE`. Al rehabilitar se retira el prefijo y se valida unicidad; si existe conflicto, permanece deshabilitado.

## Sucursales y login

- `SYS_USERS.BRANCH_ID` es la sucursal predeterminada.
- `SYS_USER_BRANCHES` determina las sucursales autorizadas para usuarios de alcance `BRANCH`.
- Los usuarios globales pueden seleccionar cualquier sucursal activa autorizada y la vista consolidada, representada únicamente en sesión por `BRANCH_ID = 0`.
- Si no existen sucursales activas, los usuarios normales no completan el login. Un `GLOBAL_ADMIN` global puede ingresar solo para crear o habilitar una sucursal y debe seleccionar una sucursal activa antes de operar.
- El login valida usuario, contraseña, estado, `SESSION_VERSION`, `REQUIERES_PSW_CHANGE`, grupos activos, permisos y sucursal antes de crear el contexto operativo.
- Una sucursal seleccionada que se deshabilite durante la sesión bloquea escrituras, registra el evento y cierra la sesión de forma segura.

## Roles permitidos

`GLOBAL_ADMIN`, `BRANCH_ADMIN`, `GLOBAL_USER`, `BRANCH_USER`, `GENERAL_MANAGER`, `BRANCH_MANAGER`, `BRANCH_SUPERVISOR`, `BRANCH_SUPERVISOR_CASH`, `BACKUP_OPERATOR`, `BRANCH_CASHIER_MANAGER` y `BRANCH_CASHIER`.

`SCOPE = GLOBAL` habilita todas las sucursales permitidas por los permisos. `SCOPE = BRANCH` limita el acceso a las filas de `SYS_USER_BRANCHES`. No se aceptan alcances incompatibles en la misma cuenta sin autorización explícita de `GLOBAL_ADMIN`.

## Administración de grupos y usuarios

- Solo `GLOBAL_ADMIN` puede crear, modificar, deshabilitar o eliminar lógicamente grupos y permisos.
- `BRANCH_ADMIN` puede asignar grupos existentes dentro de sus sucursales autorizadas, sin crear grupos ni modificar permisos.
- Un usuario sin grupos activos o sin permisos efectivos no completa el login; se audita el intento y se informa por email a los `GLOBAL_ADMIN` habilitados.
- Deben existir siempre al menos dos `GLOBAL_ADMIN` habilitados con permisos globales. Las operaciones que puedan reducir ese conjunto se rechazan mediante transacción y `SELECT ... FOR UPDATE`.
- Un `GLOBAL_ADMIN` no puede cambiar la contraseña de otro `GLOBAL_ADMIN`.
- Antes de deshabilitar usuarios o grupos se buscan sesiones activas. Se muestra el listado y se exige una primera y una segunda confirmación para cerrar todas las sesiones afectadas. Si la búsqueda falla, se bloquea la operación.

## Contraseñas y emails

- Las contraseñas se almacenan con `password_hash()` y se verifican con `password_verify()`.
- `PASSWORD_CHANGED_AT` se almacena en UTC. `NULL` o `REQUIERES_PSW_CHANGE = '1'` obliga el cambio; el vencimiento es a los 365 días.
- Cambiar contraseña, rol, grupos, permisos, alcance o estado incrementa atómicamente `SESSION_VERSION` e invalida las sesiones afectadas. La sesión del administrador que realiza el cambio se conserva salvo que se modifique su propia autorización.
- Todos los usuarios deben tener `USR_EMAIL` con formato `usuario@dominio`. La comparación es case-insensitive y no se permite reutilizar un email asignado a otro usuario. No existe verificación mediante correo.
- Solo `GLOBAL_ADMIN` puede cambiar el email de cualquier usuario. `BRANCH_ADMIN` solo puede cambiar emails dentro de su alcance. El usuario no puede cambiar su propio email.
- Cambiar el email no incrementa `SESSION_VERSION` ni invalida sesiones.

## Bloqueo de autenticación

Tras 5 intentos fallidos consecutivos se bloquea la autenticación durante 15 minutos; otros 5 intentos producen un bloqueo de 30 minutos; después se requiere desbloqueo administrativo. No existe una etapa automática de 60 minutos. El contador se reinicia solo con login exitoso o desbloqueo administrativo auditado. Los mensajes son genéricos y no revelan si el usuario existe.

## Sesiones simultáneas

- Una sesión está activa si tuvo actividad durante la última hora; se consulta `SYS_SESSIONS.last_activity` en el servidor.
- `GLOBAL_ADMIN` puede mantener sesiones simultáneas.
- Los demás usuarios requieren el permiso `SESSION_CONCURRENT_LOGIN`.
- La política individual se documenta en la futura tabla `SYS_USER_SESSION_POLICY`; puede habilitar sesiones simultáneas y definir notificación mediante `SESSION_CONCURRENT_LOGIN_NOTIFY`.
- Sin permiso, si existe una sesión activa se pregunta si el usuario desea cerrar todas las sesiones anteriores. Se solicita una segunda confirmación; si acepta, se invalidan todas y se crea la nueva sesión. Si rechaza, se conserva la sesión anterior y se rechaza el nuevo login.
- El email de notificación se envía después del resultado definitivo y es independiente del flujo del CRM. Si falla, se registra el error y no se revierte la sesión.
- Los destinatarios explícitos deben ser administradores habilitados con email válido. Sin destinatarios, se notifica a todos los `GLOBAL_ADMIN` habilitados.

## Auditoría

Los intentos de autenticación, cambios de usuarios y grupos, reemplazos de sesiones y notificaciones se registran en `SYS_AUDIT_LOGS` con usuario, resultado, IP, fecha/hora, sucursal cuando corresponda y `AUDIT_REQUEST_ID`. Nunca se registran contraseñas, tokens, claves ni secretos.

Los eventos de sesión incluyen `LOGIN_CONCURRENT_ALLOWED`, `LOGIN_SESSION_REPLACEMENT_REQUESTED`, `LOGIN_SESSIONS_REPLACED`, `LOGIN_SESSION_REPLACEMENT_REJECTED`, `LOGIN_CONCURRENT_DENIED`, `LOGIN_NOTIFICATION_SENT` y `LOGIN_NOTIFICATION_FAILED`.

## Estado de implementación 2026-11-10

La base Laravel ya contiene un autorizador que consulta las tablas normalizadas, componentes de usuarios y grupos, asignaciones de grupos/sucursales, selección de sucursal y cambio obligatorio de contraseña. La implementación todavía requiere pruebas contra una copia de desarrollo y completar sesiones simultáneas, notificaciones y auditoría integral.

El campo legado `SYS_USERS.PRIVILEGES` no forma parte de la autorización vigente y no debe ser reintroducido en nuevos componentes.

## Validación de pruebas 2026-11-11

La implementación inicial de `AuthorizationService` fue validada contra MySQL/MariaDB con un usuario global, una sucursal activa y una sucursal deshabilitada. Se comprobó que `DENY` prevalece sobre `ALLOW`, que lo no declarado se deniega y que el contexto global solo retorna sucursales activas de CRM Servicio. La cantidad total de sucursales no se fija en el test porque la copia de desarrollo puede contener datos preexistentes.

## Decisiones funcionales aceptadas — 2026-11-12

- La pantalla de login no muestra sucursal antes de autenticar. La selección se realiza después del login y no puede cambiarse sin cerrar sesión.
- `BRANCH_ID = 0` solo representa la vista consolidada en sesión. Cada módulo y tabla debe definir visibilidad, columnas y acciones permitidas.
- El estado `2` de `SYS_DISABLED_BEHAVIOR` queda reservado a `GLOBAL_ADMIN`, con confirmación y auditoría. El estado `1` bloquea a todos y el estado `0` usa RBAC normal.
- Un cambio de IP invalida la sesión. Un fallo de reautenticación pausa las cuentas privilegiadas para revisión; no se pausa una cuenta solo por detectar la variación de IP.

### Precisión aprobada para reautenticación por cambio de IP — 2026-11-12

- La identidad que debe reautenticarse queda vinculada por ID a la sesión invalidada en el servidor. El formulario no puede cambiar esa identidad.
- Si la contraseña falla, se pausa manualmente esa cuenta solo cuando el rol vigente es `GLOBAL_ADMIN` o `BRANCH_ADMIN`. La pausa se mantiene hasta revisión y desbloqueo administrativo.
- Se crea una tarea de seguridad con un registro de email `PENDING` por cada `GLOBAL_ADMIN` habilitado con una dirección válida. Esta etapa encola el aviso; el envío efectivo depende del procesador de emails.
- El bloqueo preventivo no se activa por el mero cambio de IP ni por una reautenticación fallida de un rol no privilegiado.
- Si no existen sucursales activas, el modo de recuperación queda reservado a `GLOBAL_ADMIN` de alcance `GLOBAL`. `BACKUP_OPERATOR` conserva acceso a su operación global de backup.

## Validación de rutas de acceso — 2026-11-13

- Las pruebas Livewire por ruta real validan login, rechazo por permisos, alcance de sucursal, selección consolidada y bloqueo de una sucursal no autorizada.
- La vista consolidada conserva `BRANCH_ID = 0` exclusivamente en sesión; no se persiste como sucursal real.
- La reautenticación tras cambio de IP conserva la identidad vinculada en servidor. El fallo pausa `GLOBAL_ADMIN` y `BRANCH_ADMIN` y encola tareas/emails `PENDING` para administradores globales habilitados.
- La suite pertinente aprobó 35 tests/417 assertions. Esto valida los casos cubiertos; no completa la matriz de acceso por todas las tablas ni la aceptación para producción.
- La recuperación sin sucursales activas sigue condicionada a resolver las preguntas en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Continuidad de roles y tareas — 2026-11-27

Se acordó distinguir roles de acceso y roles de responsabilidad; el catálogo de tareas referencia permisos existentes, con granularidad por menú, pantalla, recurso, campo, acción y alcance. El diseño físico y su compatibilidad con grupos y permisos existentes están pendientes. Consultar `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`. No se afirma que esta ampliación esté implementada.
