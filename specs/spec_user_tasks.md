# Especificación de tareas pendientes por usuario

## Alcance

`SYS_USER_TASKS` representa trabajo pendiente asignado a un usuario. No reemplaza `SYS_DRAFTS`: los borradores representan formularios incompletos, mientras que las tareas representan acciones de trabajo asignadas o generadas por CRM.

`SYS_USER_TASK_EMAILS` registra la relación entre una tarea y sus emails automáticos, incluidos envíos pendientes, exitosos y fallidos.

## Origen de la tarea

- `CREATOR_TYPE = SYSTEM`: CRM crea la tarea sin usuario creador directo; `CREATED_BY_USERS_ID` queda `NULL`.
- `CREATOR_TYPE = USER`: un usuario crea o asigna la tarea; `CREATED_BY_USERS_ID` identifica al usuario.
- `CREATOR_TYPE = AUTOMATION`: una rutina automática crea la tarea; `CREATED_BY_USERS_ID` puede quedar `NULL`.
- `CREATOR_COMPONENT` identifica el módulo que originó la tarea, por ejemplo `AUTH`, `SMTP`, `BACKUP` o `SERVICE`.
- `CREATOR_EVENT` identifica el evento, por ejemplo `EMAIL_SEND_FAILED`.
- `CREATOR_REQUEST_ID` y `TASK_REQUEST_ID` permiten correlacionar la operación con auditoría y evitar duplicados.

## Asignación y sucursal

- `ASSIGNED_TO_USERS_ID` es obligatorio y referencia al usuario responsable.
- `CREATED_BY_USERS_ID` es nullable porque CRM puede crear tareas automáticamente.
- `BRANCH_ID` puede ser `NULL` para tareas globales.
- Nunca se persiste `BRANCH_ID = 0`; ese valor solo representa vista consolidada en sesión.
- El usuario solo puede consultar o modificar tareas según su rol, grupos, permisos y alcance de sucursales.

## Estados y prioridad

Estados permitidos por la aplicación:

```text
PENDING
IN_PROGRESS
COMPLETED
CANCELLED
EXPIRED
```

Prioridades:

```text
1 = crítica
2 = alta
3 = normal
4 = baja
5 = mínima
```

Las tareas no se eliminan físicamente. Al completarlas o cancelarlas se conserva el registro para auditoría.

## Emails asociados

`SYS_USER_TASK_EMAILS` permite registrar varios intentos o destinatarios para una misma tarea.

Estados de email:

```text
PENDING
SENT
FAILED
CANCELLED
```

- `EMAIL_ATTEMPTS` registra los intentos realizados.
- `EMAIL_LAST_ERROR` solo contiene un mensaje seguro y resumido.
- `EMAIL_NEXT_ATTEMPT_AT` permite reintentos controlados.
- `EMAIL_SENT_AT` registra el envío exitoso.
- `EMAIL_LOG_RECORD_ID` relaciona el intento con `SYS_EMAILS_LOG`.
- Los fallos de email no revierten ni bloquean la operación principal del CRM.
- Nunca se almacenan contraseñas, claves, tokens ni credenciales SMTP.

## Emails de login, usuarios y grupos

Todo email generado automáticamente por estas áreas debe crear o vincular una tarea en `SYS_USER_TASKS` y registrar cada destinatario o intento en `SYS_USER_TASK_EMAILS`.

Los eventos incluyen, según corresponda a la política vigente:

- `LOGIN_NO_EFFECTIVE_PERMISSION`: usuario sin grupos activos o sin permisos efectivos; se asigna a los `GLOBAL_ADMIN` habilitados.
- `PRIVILEGED_REAUTHENTICATION_FAILED`: fallo al reautenticar, tras cambio de IP, la cuenta original de rol `GLOBAL_ADMIN` o `BRANCH_ADMIN`; genera una tarea de revisión y un email pendiente para cada `GLOBAL_ADMIN` habilitado con dirección válida. No se incluyen contraseñas ni secretos.
- `LOGIN_CONCURRENT_ATTEMPT`: intento de sesión simultánea que requiere notificación; se asigna a los destinatarios de `SYS_USER_SESSION_POLICY_RECIPIENTS` o, si no existen, a los `GLOBAL_ADMIN` habilitados.
- `LOGIN_SESSION_REPLACED`: reemplazo confirmado de todas las sesiones anteriores.
- `LOGIN_SESSION_REPLACEMENT_REJECTED`: rechazo del reemplazo por decisión del usuario.
- `USER_OR_GROUP_SESSION_DISABLE`: deshabilitación de usuario o grupo después de confirmar el cierre de sesiones activas.
- `GLOBAL_ADMIN_CREDENTIAL_RESTRICTED`: intento restringido de modificar la credencial de otro `GLOBAL_ADMIN` o evento de recuperación que debe notificarse al destinatario administrativo definido.
- `EMAIL_SEND_FAILED`: email que no pudo enviarse; la tarea queda pendiente de revisión o reintento.

Para cada evento:

1. CRM crea la tarea con `CREATOR_TYPE = 'SYSTEM'`, `CREATOR_COMPONENT` y `CREATOR_EVENT`.
2. `CREATED_BY_USERS_ID` queda `NULL`, salvo que la tarea haya sido creada manualmente por un usuario.
3. Se crea un registro en `SYS_USER_TASK_EMAILS` por destinatario.
4. Cada reintento actualiza el registro del email y conserva su historial mediante `SYS_EMAILS_LOG`.
5. El envío se procesa después de completar la operación principal; un fallo de email no revierte ni bloquea el login, el cambio de usuario o la modificación de grupo.
6. La tarea, el envío y la auditoría comparten el request ID cuando el flujo lo genere.

## Autorización y auditoría

La consulta y modificación de tareas se validará mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. Toda acción no declarada queda denegada.

Las altas, asignaciones, cambios de estado, cancelaciones, reintentos y fallos de email deben registrarse en `SYS_AUDIT_LOGS` con `AUDIT_REQUEST_ID` cuando corresponda.

## SQL relacionado

La propuesta SQL se encuentra en `temp/cambios10.sql`. El archivo es una propuesta y no autoriza por sí mismo su ejecución sobre una base real.

## Estado 2026-11-04

Los eventos de login, sesiones, usuarios, grupos y fallos de email todavía deben vincularse completamente con `SYS_USER_TASKS`, `SYS_USER_TASK_EMAILS` y `SYS_EMAILS_LOG`. La propuesta ubicada en `temp/` continúa excluida del contexto ordinario y no se ejecuta.

## Actualización de contexto — 2026-11-12

- Las notificaciones derivadas de fallos de reautenticación, pausa de cuentas privilegiadas y errores críticos deberán vincularse a tareas y emails según las reglas existentes, sin incluir secretos.
- La existencia de estados en `SYS_DISABLED_BEHAVIOR` no activa por sí sola tareas de usuario.

## Continuidad de diseño — 2026-11-27

Las decisiones recientes distinguen roles de acceso y de responsabilidad y establecen que las tareas se asignen al rol responsable. La descripción anterior con usuario obligatorio y `BRANCH_ID NULL` representa la especificación histórica y no resuelve la transición frente al dump de referencia. Consultar `specs/spec_roles_responsabilidad_tareas_2026-11-27.md` y sus pendientes. No se cambió código ni esquema.
