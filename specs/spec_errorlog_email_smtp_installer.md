# Especificación: errores, email SMTP e instalador

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente:** Diseño pendiente de implementación completa en `CRM Servicio`. La autorización usa `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; los indicadores administrativos y nombres de componentes legados no forman parte del modelo vigente.

> Estado 2026-11-10: Laravel y Livewire están instalados en el espacio aislado. La auditoría inicial está conectada, pero los servicios completos de error, SMTP e instalador continúan pendientes de implementación funcional y validación contra una copia de desarrollo.

## Implementación Laravel

El instalador y la configuración SMTP se implementarán como servicios Laravel. Blade y Livewire renderizarán las pantallas; Alpine administrará únicamente estados visuales. La autorización se validará en servidor con middleware, Gates/Policies, `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.

La integración utilizará `SYS_USERS.USR_EMAIL`, `SYS_CONFIG`, `GLO_BRANCH_CONFIG`, `SYS_ERRORLOG` y `SYS_AUDIT_LOGS` existentes. No se crearán tablas paralelas de usuarios, permisos o sucursales. Las dependencias PHPMailer, Livewire, Alpine y los assets compilados se entregarán preempaquetados.

## Objetivo

Definir la base para implementar posteriormente el programa de instalación y la configuración de notificaciones de `crm_service`.

No modificar `AGENTS.md`, `home/crm/legacy/src/config/manual_config.php` ni `home/crm/legacy/src/config/credenciales_mysql.php`.

## Dependencia PHP

La librería elegida para enviar correo mediante un servidor SMTP externo es PHPMailer:

```bash
composer require phpmailer/phpmailer
```

El comando anterior se ejecutará únicamente durante el desarrollo o empaquetado del proyecto. El usuario final recibirá PHPMailer dentro de `vendor/` y no ejecutará Composer. PHPMailer se conectará mediante TLS/SSL al servidor SMTP configurado. No se utilizará el SMTP local del servidor web.

## Configuración global y por sucursal

La configuración SMTP principal y alternativa se guarda globalmente en `SYS_CONFIG`, sin `BRANCH_ID`. Solo `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` se guardan por sucursal en `GLO_BRANCH_CONFIG`.

```sql
INSERT INTO SYS_CONFIG (CONFIG_ID, CONTENT, NOTES) VALUES
('MAIL_ENABLED',       '0', '0=deshabilitado, 1=habilitado'),
('MAIL_PRIMARY_HOST',  '',  'Servidor SMTP principal'),
('MAIL_PRIMARY_PORT',  '465', 'Puerto SMTP principal'),
('MAIL_PRIMARY_USER',  '',  'Username SMTP principal'),
('MAIL_PRIMARY_PASS',  '',  'Contraseña SMTP principal cifrada'),
('MAIL_PRIMARY_SECURE','ssl', 'SSL/TLS SMTP principal'),
('MAIL_ALT_HOST',      '',  'Servidor SMTP alternativo'),
('MAIL_ALT_PORT',      '465', 'Puerto SMTP alternativo'),
('MAIL_ALT_USER',      '',  'Username SMTP alternativo'),
('MAIL_ALT_PASS',      '',  'Contraseña SMTP alternativa cifrada'),
('MAIL_ALT_SECURE',    'ssl', 'SSL/TLS SMTP alternativo');
```

Ejemplos solicitados durante la instalación:

- Username: `usuario@empresa.com.ar`;
- Outgoing Server: `mail.computacion.com.ar`;
- SMTP Port: `465`;
- seguridad: `SSL/TLS`.

Las contraseñas SMTP se almacenarán cifradas con la clave e IV globales. Nunca se mostrarán completas ni se registrarán en logs. El instalador permitirá elegir puerto y seguridad; los valores predeterminados serán `465` y `SSL/TLS`. `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` se resolverán desde `GLO_BRANCH_CONFIG` según la sucursal operativa.

La conmutación entre el servidor principal y el alternativo está definida en la sección `Conmutación SMTP y registro de fallos`.

La configuración SMTP global no se resolverá con `BRANCH_ID`. Los campos de remitente se resolverán con el `BRANCH_ID` de la sucursal operativa; no se utilizará `BRANCH_ID = 1` como fallback.

## Tabla de errores

Comando de creación previsto:

```sql
CREATE TABLE SYS_ERRORLOG (
  ER_ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  BRANCH_ID BIGINT UNSIGNED DEFAULT NULL,
  ER_DT TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ER_CODE VARCHAR(30) NOT NULL,
  ER_LEVEL DECIMAL(2,0) NOT NULL DEFAULT 1,
  ER_TYPE VARCHAR(30) NOT NULL,
  ER_ACTION VARCHAR(80) DEFAULT NULL,
  ER_TABLE VARCHAR(64) DEFAULT NULL,
  ER_USER VARCHAR(50) DEFAULT NULL,
  ER_MESSAGE VARCHAR(255) NOT NULL,
  ER_INFO TEXT DEFAULT NULL,
  ER_REQUEST_ID CHAR(36) DEFAULT NULL,
  ER_IP VARCHAR(45) DEFAULT NULL,
  ER_URI VARCHAR(255) DEFAULT NULL,
  ER_METHOD VARCHAR(10) DEFAULT NULL,
  ER_RESOLVED CHAR(1) NOT NULL DEFAULT '0',
  ER_RESOLVED_DT TIMESTAMP NULL DEFAULT NULL,
  ER_RESOLVED_BY VARCHAR(50) DEFAULT NULL,
  PRIMARY KEY (ER_ID),
  KEY IDX_ERRORLOG_BRANCH_DT (BRANCH_ID, ER_DT),
  KEY IDX_ERRORLOG_CODE_DT (ER_CODE, ER_DT),
  KEY IDX_ERRORLOG_RESOLVED (ER_RESOLVED)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;
```

## Severidad y tipos

- `1`: informativo o advertencia.
- `2`: error funcional recuperable.
- `3`: error grave o de seguridad.
- `4`: error crítico.

### Excepción de auditoría para stock insuficiente

El rechazo de un egreso por stock insuficiente no se registrará en `SYS_ERRORLOG`. Se registrará exclusivamente en `SYS_AUDIT_LOGS` con:

- código `VALIDATION-STOCK-001`;
- `AUDIT_APP = 'SERVICE'`;
- `AUDIT_TYPE = 'VALIDATION'`;
- `AUDIT_TABLE = 'GLO_STK_ITEMS_MOV'`;
- `AUDIT_RESULT = 'REJECTED'`;
- cantidad solicitada, stock disponible, usuario, sucursal y `AUDIT_REQUEST_ID`.

La interfaz mostrará un mensaje HTML seguro indicando que la cantidad solicitada supera el stock actual.

Tipos de error permitidos: `CONFIG`, `SECURITY`, `DATABASE`, `SESSION`, `AUTH`, `VALIDATION`, `CONCURRENCY` y `SYSTEM`. `USER_CHOICE` se reserva para decisiones informativas del usuario y no constituye un error.

Los registros `USER_CHOICE` usarán códigos separados con el formato `CHOICE-COMPONENT-NNN`, sin reutilizar códigos de error. La decisión de no ejecutar una prueba de restauración se registrará con `CHOICE-BACKUP-001` y severidad `1`.

## Notificaciones

Cuando un error impida completar una tarea:

1. Se muestra al usuario un mensaje claro con `ER_CODE`.
2. Se registra el error en `SYS_ERRORLOG`.
3. Se notifica por email a los administradores de la sucursal.
4. Los errores de severidad 3 o 4 se notifican también a los administradores globales.

Los emails tendrán versión HTML y texto plano, e incluirán código, severidad, usuario, sucursal, fecha, acción afectada y enlace a `Resolución de problemas`.

Los destinatarios se obtendrán desde `SYS_USERS.USR_EMAIL`, leyendo el rol, grupos, permisos y alcance normalizados del usuario.

## Conmutación SMTP y registro de fallos

El envío seguirá este orden:

1. Intentar el servidor SMTP principal.
2. Si falla, registrar el incidente y sus datos técnicos seguros en `SYS_ERRORLOG`.
3. Registrar el cambio de servidor SMTP.
4. Intentar el servidor SMTP alternativo.
5. Si el alternativo funciona, completar el envío y conservar ambos registros.
6. Si el alternativo también falla, registrar el segundo incidente y mostrar un mensaje seguro al usuario indicando que el email no pudo enviarse.

Códigos de error:

- `MAIL-SMTP-003`: falló el servidor SMTP principal.
- `MAIL-SMTP-004`: se activó el servidor SMTP alternativo después del fallo principal.
- `MAIL-SMTP-005`: falló el servidor SMTP alternativo después del fallo principal; el email no pudo enviarse.
- `MAIL-SMTP-006`: se produjo un error al registrar el incidente SMTP en `SYS_ERRORLOG`.

El campo `ER_INFO` debe conservar, como mínimo, servidor lógico (`PRIMARY` o `ALTERNATIVE`), host sin credenciales, puerto, seguridad, código de transporte si está disponible, tipo de excepción normalizado, cantidad de intento, request ID y relación con el otro registro. Nunca se guardarán contraseñas, claves, tokens ni el contenido completo de la excepción si contiene secretos.

Los campos de contexto (`BRANCH_ID`, `ER_USER`, `ER_IP`, `ER_URI`, `ER_METHOD`, fecha y request ID) se completarán con el contexto de la solicitud. El mensaje mostrado al usuario no debe revelar host interno, credenciales, trazas ni detalles de PHPMailer.

## Privilegios

Los permisos se guardarán en `SYS_GROUP_PERMISSIONS` y se asociarán a usuarios mediante `SYS_USER_GROUPS`:

```json
{
  "ROLE": "BRANCH_ADMIN",
  "SCOPE": "BRANCH",
  "BRANCH_IDS": [2],
  "TABLES": {
    "SERVICE_CUSTOMERS": ["CREATE", "READ", "UPDATE", "DELETE", "LIST", "DISABLE"]
  }
}
```

Un permiso no declarado queda denegado. Un administrador central puede utilizar:

```json
{
  "ROLE": "GLOBAL_ADMIN",
  "SCOPE": "GLOBAL",
  "TABLES": {"*": ["*"]}
}
```

## Limpieza anual

`SYS_AUDIT_LOGS`, `SYS_ERRORLOG` y las tablas críticas definidas por la política de purga se conservarán durante 12 meses. Desde el 1 de marzo se recordará la limpieza pendiente sin bloquear el uso normal. Durante la ejecución anual se realizará una única tarea que:

1. Identifica los registros que cumplen 12 meses.
2. Genera un backup SQL plano global antes de eliminar.
3. Verifica el backup y solicita confirmación.
4. Elimina los registros vencidos dentro de una transacción.
5. Registra el resultado y todos los errores en `SYS_ERRORLOG`.

La tarea debe ser idempotente y guardar el año de ejecución para impedir ejecuciones duplicadas.

La ejecución será administrativa desde el sistema, mediante una opción protegida para `GLOBAL_ADMIN`. No se utilizarán cron ni tareas programadas del sistema operativo como mecanismo principal.
## Actualización de configuración visual 2026-10-28

Los recursos visuales y las paletas son configuración global. No deben copiarse a `GLO_BRANCH_CONFIG` ni resolverse por `BRANCH_ID`. Las claves globales incluyen `COMPANY_________LOGO`, `SERVICE________IMAGE`, las paletas aprobadas y `PALETTE_USER_CHANGE`.

## Actualización aprobada 2026-10-30

## Estado de implementación 2026-11-10

La aplicación Laravel dispone de auditoría básica para autenticación, cambio de contraseña, selección de sucursal, usuarios y grupos. La integración completa de `SYS_ERRORLOG`, notificaciones SMTP, rollback independiente y tareas de email sigue pendiente de pruebas y validación contra la base de desarrollo.

El empaquetado final debe incluir PHPMailer `^7.4` con versión exacta fijada en `composer.lock`, `vendor/autoload.php` y assets Vite compilados. Debe validarse la carga de `PHPMailer\PHPMailer\PHPMailer` y no se permitirá que el usuario final ejecute Composer, npm o Vite. La directiva del 2026-12-18 sustituye el requisito previo `^6.9` debido a avisos de seguridad de PHPMailer 6.x.

## Actualización de contexto — 2026-11-12

- El usuario verá códigos numéricos seguros. Códigos ya aprobados: `00001` para credenciales inválidas y la excepción `0002` para ausencia de sucursales activas. Los códigos descriptivos internos permanecen en `SYS_ERRORLOG` y `SYS_AUDIT_LOGS` sin secretos.
- `Error 0002, indique este error al administrador del sistema` es el mensaje aprobado para ausencia de sucursales activas.
- Login, logout y errores sin sesión válida usan interfaz moderna independiente; las operaciones autenticadas usan la plantilla corporativa.
