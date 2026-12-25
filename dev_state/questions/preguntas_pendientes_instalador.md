# Preguntas pendientes del instalador y del mantenimiento

> Nota de estado 2026-10-29: las decisiones de sesiones, auditoría y recuperación de contraseñas fueron actualizadas en `dev_state/questions/2026-10-28-pendientes-estado-actual.md` y `dev_state/snapshots/snapshot_contexto_tecnico_2026_10_29_FIN.md`.

Este archivo conserva las decisiones que todavía requieren confirmación antes de implementar el instalador, las tareas programadas y las notificaciones.

> **Actualización 2026-12-24:** las preguntas abiertas del contrato de raíz pública, mapa `CRM_INSTALL_HOME_V2` y resolución de rutas de Laravel se registraron en `dev_state/questions/2026-12-24-instalador-rutas-y-pendientes.md`.

## Pendientes

Las siguientes decisiones ya fueron confirmadas y no deben volver a preguntarse:

- Los registros de `SYS_AUDIT_LOGS` y `SYS_ERRORLOG` se respaldan y luego se eliminan al superar 12 meses.
- La limpieza se ejecuta una vez por año desde el 1 de marzo y se recuerda en cada login administrativo hasta completarse, sin bloquear el uso normal del sistema.
- El texto del menú será `Resolución de problemas`.
- Se aprobó el catálogo inicial de códigos de error.
- SMTP: dos servidores globales (principal y alternativo), puerto predeterminado `465` y seguridad `SSL/TLS`; solo el remitente depende de la sucursal.
- Si falla el SMTP principal, se registra el error y se intenta el SMTP alternativo.
- Si también falla el SMTP alternativo, se informa al usuario y se registra el incidente completo.

### 1. Catálogo inicial de códigos de error

Catálogo aprobado:

- `CFG-PRIV-001`: privilegios vacíos, inválidos o ilegibles;
- `CFG-KEY-001`: clave AES inexistente o inválida;
- `CFG-IV-001`: IV inexistente o inválido;
- `MAIL-SMTP-001`: configuración SMTP incompleta;
- `MAIL-SMTP-002`: error de conexión SMTP;
- `BRN-001`: no existen sucursales activas;
- `AUTH-001`: credenciales inválidas;
- `SEC-001`: cambio de IP durante la sesión.

### 2. Configuración de los servidores SMTP

El instalador deberá solicitar dos configuraciones SMTP globales: un servidor principal y un servidor alternativo. Cada configuración solicitará:

- Username, por ejemplo `usuario@empresa.com.ar`;
- Outgoing Server, por ejemplo `mail.computacion.com.ar`;
- SMTP Port, con valor predeterminado `465`;
- seguridad cifrada SSL/TLS;
- contraseña SMTP, almacenada cifrada;
- email remitente, nombre remitente y destinatario de prueba.

Valores predeterminados aprobados: puerto `465` y seguridad `SSL/TLS`.

La conmutación al servidor alternativo es obligatoria cuando falla el principal. Cada fallo y el cambio de servidor deben registrarse en `SYS_ERRORLOG`.

### 3. Prueba de email durante la instalación

El instalador debe enviar un email de prueba antes de marcar la configuración SMTP como habilitada.

### 1. Ejecución de la limpieza anual

La limpieza anual se ejecutará desde `Configuración` mediante una acción protegida. Los backups y purgas son globales; `GLOBAL_ADMIN` podrá ejecutar manualmente `GLOBAL_BACKUP` y `PURGE_BACKUP`, mientras `BACKUP_OPERATOR` solo podrá ejecutar manualmente `GLOBAL_BACKUP`. No existirá ejecución ni programación automática.

La pantalla deberá mostrar el período que se eliminará, solicitar confirmación, generar el respaldo previo y permitir verificar cada resultado. La tarea será idempotente y conservará una marca de ejecución anual para evitar duplicados.

### 2. Proxy inverso

Falta definir, cuando exista, la lista de proxies confiables y sus direcciones IP o rangos autorizados.

## Decisiones ya confirmadas

- No se agregan campos nuevos a `SYS_USERS` para privilegios.
- `SYS_USERS.BRANCH_ID` es la sucursal predeterminada.
- El login permite seleccionar cualquier sucursal activa.
- La sucursal elegida se guarda en `$_SESSION['BRANCH_ID']`.
- Los permisos se guardan normalizados en `SYS_GROUP_PERMISSIONS` y se asignan a usuarios mediante `SYS_USER_GROUPS`.
- Los permisos se definen por tabla.
- Lo no declarado queda denegado.
- `SYS_CONFIG` guarda globalmente la clave AES, el IV y la configuración SMTP. `GLO_BRANCH_CONFIG` guarda por sucursal `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME`.
- Se utilizará PHPMailer con un SMTP externo.
- Los emails tendrán HTML y texto plano.
- Los errores se registran en `SYS_ERRORLOG`.
- Los administradores de sucursal reciben errores de su sucursal.
- Los administradores globales reciben errores de severidad 3 y 4.
- Los errores pendientes se informan al administrador durante el login.
- La opción de mantenimiento permanecerá en `AUXILIARES`; `ABML Users` se ubicará en `CONFIGURACIÓN`.
