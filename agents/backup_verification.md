# Directiva de verificación de copias de seguridad

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


## Estado vigente

- El trabajo activo está limitado a `CRM Servicio`.
- La implementación y ejecución de cambios SQL está pausada.
- Esta directiva describe contratos de verificación; no autoriza modificar `database/computacioncom_crm.sql` ni ejecutar purgas sobre una base instalada.
- La autorización se determina mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`, no mediante funciones administrativas heredadas ni roles implícitos.

## Integración con Laravel

- La verificación se implementará como servicio y middleware de Laravel dentro de CRM Servicio.
- Los permisos se resolverán mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; la interfaz Livewire no sustituye la validación del servidor.
- Los assets de Livewire, Alpine y Vite se entregarán precompilados junto con el código del backup.
- La verificación conservará el alcance global del backup y no aceptará filtros por sucursal.

La verificación anual se ejecuta mediante middleware o servicio al cargar el dashboard Laravel para sesiones cuyo `SYS_USERS.ROLE` corresponda a un rol administrativo o gerencial autorizado por la política vigente.

- Enero y febrero: no se bloquea el acceso.
- Marzo a diciembre: se consulta la configuración global de `SYS_CONFIG` con `CONFIG_ID = 'LAST_BACKUP_DATE'`; no se filtra por `BRANCH_ID`.
- Una fecha del año anterior, ausente o inválida exige una copia antes de continuar.
- La confirmación usa el token CSRF de la sesión y registra `Y-m-d H:i:s` en la zona horaria `America/Argentina/Buenos_Aires`.
- No se deben mostrar ni registrar credenciales, claves, tokens ni detalles internos de PDO.

## Dependencia de notificaciones

La configuración SMTP es global y contempla servidor principal y alternativo. `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` son las únicas claves SMTP por sucursal. El instalador solicita `Username`, `Outgoing Server`, puerto `465` por defecto, SSL/TLS y contraseña cifrada. Si falla el principal, se registra `MAIL-SMTP-003`, se registra la conmutación con `MAIL-SMTP-004` y se utiliza el alternativo. Si fallan ambos, se registra `MAIL-SMTP-005` y se muestra un mensaje seguro al usuario.

La instalación debe crear o verificar `LAST_BACKUP_DATE` como configuración global con contenido vacío, validar el esquema y bloquear el instalador tras un cierre exitoso. No se deben eliminar datos automáticamente ante un fallo de instalación.
## Integridad del esquema respaldado

La verificación de un backup global debe confirmar que el conjunto de datos conserva la estructura y las relaciones referenciales del CRM. Como mínimo debe comprobar la existencia de las claves foráneas de `BRANCH_ID` hacia `GLO_BRANCHES.BRANCH_ID`, la relación de movimientos con artículos mediante `SERVICE_STK_STMO.STK_ID`, y las relaciones de partes y textos con órdenes mediante `ORDER_ID`.

No se deben aceptar como válidos backups que contengan relaciones duplicadas, claves foráneas incompletas o referencias a sucursales inexistentes. La vista consolidada `BRANCH_ID = 0` solo existe en sesión y no debe aparecer como una sucursal persistida.

## Reglas referenciales aprobadas — 2026-10-30

## Estado de integración 2026-11-04

- El backup global y la verificación de restauración todavía no están integrados funcionalmente en Laravel.
- No se debe presentar el login o el módulo de usuarios como evidencia de que la restauración, purga o backup ya fueron probados.
- La prueba de restauración deberá ejecutarse sobre una base temporal autorizada, conservar relaciones referenciales y registrar los fallos fuera de la transacción revertida.
- La lista de dependencias y preguntas de esta sesión se conserva en el snapshot `snapshot_contexto_tecnico_2026_11_04_FIN.md`.

La verificación de backups debe comprobar que las relaciones conservan `ON DELETE RESTRICT` y `ON UPDATE RESTRICT` —o `NO ACTION` equivalente— para sucursales, usuarios, movimientos, artículos, órdenes y detalles. Debe rechazar `CASCADE`, `SET NULL`, relaciones duplicadas, acciones referenciales distintas de la política aprobada y registros huérfanos. La política y las consultas de preparación se encuentran en `database/cambios7.sql`.

## Actualización de contexto — 2026-11-12

- La verificación futura deberá conservar `SYS_DISABLED_BEHAVIOR` y sus filas iniciales cuando se valide un backup global.
- La existencia de esa tabla en el dump no demuestra que la aplicación ya aplique estados `0`, `1` y `2`.
