# Especificación: backups globales y limpieza anual

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente:** Diseño de referencia para `CRM Servicio`. La ejecución de SQL y la modificación del dump están pausadas; esta especificación no autoriza cambios de esquema ni purgas.

> Estado 2026-10-27: la infraestructura Laravel fue preparada, pero la verificación de backups aún no tiene implementación funcional ni prueba contra la base real.

## Implementación Laravel

La rutina se implementará como servicio Laravel y componentes Blade/Livewire. Alpine.js solo controlará estados visuales; cada permiso de generación, descarga, restauración o purga se comprobará en el servidor mediante middleware, `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.

El despliegue incluirá dependencias PHP y assets compilados. La ejecución de backups continuará siendo global y conservará los datos existentes, sin filtros por sucursal.

## Algoritmo

```text
obtener fecha actual en America/Argentina/Buenos_Aires
si mes actual es enero o febrero:
    continuar normalmente

si mes actual es marzo o posterior y la limpieza anual no fue ejecutada:
    recordar la limpieza en cada login administrativo
    permitir el uso normal del sistema

GLOBAL_ADMIN puede ejecutar manualmente GLOBAL_BACKUP y PURGE_BACKUP desde el menú
BACKUP_OPERATOR puede ejecutar GLOBAL_BACKUP
BACKUP_OPERATOR no puede ejecutar el Backup de Purga
La interfaz de BACKUP_OPERATOR solo mostrará la opción Backup Global Completo y el servidor deberá rechazar cualquier otra opción o URL.
BACKUP_OPERATOR tiene alcance global, no selecciona sucursal y el Backup Global Completo siempre abarcará toda la base de datos.

GLOBAL_BACKUP debe ejecutarse diariamente de forma manual desde el menú por GLOBAL_ADMIN o BACKUP_OPERATOR. No habrá ejecución automática ni programación automática.

La recuperación desde cero en otro equipo nuevo utilizará dos conjuntos separados: `Conjunto 1 - Datos`, con la base de datos completa y todos sus objetos, y `Conjunto 2 - Código`, con código fuente, `vendor`, configuraciones y recursos. Ambos conjuntos serán totales dentro de su alcance y tendrán restricciones independientes.

El backup tendrá una única opción `GLOBAL_BACKUP`, que generará automáticamente ambos conjuntos. La rutina de recuperación permitirá seleccionar Datos, Código o ambos.

`GLOBAL_ADMIN` y `BACKUP_OPERATOR` pueden generar y descargar `Conjunto 1 - Datos` y `Conjunto 2 - Código`. Ambos conjuntos de `GLOBAL_BACKUP` estarán cifrados. La restauración y eliminación quedan sujetas a permisos separados. `PURGE_BACKUP` es la excepción y podrá permanecer en SQL plano sin cifrado.

`GLOBAL_ADMIN` puede restaurar o instalar cualquiera de los dos conjuntos, o ambos, en otro equipo y puede eliminarlos. `BACKUP_OPERATOR` no puede restaurar, instalar ni eliminar conjuntos.

La descarga de `GLOBAL_BACKUP` se hará directamente por partes desde una pantalla protegida, con autenticación HTTPS y autorización validada en el servidor para cada parte.

La opción de menú será `Descargar Backup global` con identificador `GLOBAL_BACKUP_DOWNLOAD` y solo estará disponible para `GLOBAL_ADMIN` y `BACKUP_OPERATOR`.

`GLOBAL_ADMIN` dispondrá también de `Descargar Backup de purga` (`PURGE_BACKUP_DOWNLOAD`). Esta opción no estará disponible para `BACKUP_OPERATOR` ni otros roles.

## Backup independiente de claves

CRM dispondrá de una operación `KEY_BACKUP`, independiente de `GLOBAL_BACKUP` y `PURGE_BACKUP`, para respaldar las claves criptográficas globales. Solo `GLOBAL_ADMIN` podrá solicitarla y deberá reautenticarse.

CRM generará una clave externa aleatoria de 32 bytes mediante `random_bytes(32)`. La clave se mostrará una sola vez por HTTPS y no se guardará en CRM, logs, emails ni dentro del paquete cifrado. El administrador deberá custodiarla externamente; si la pierde, el paquete será irrecuperable.

El paquete se cifrará con AES-256-GCM o un modo autenticado equivalente e incluirá únicamente claves globales, identificadores, versión, salt y nonce. Nunca incluirá contraseñas, tokens ni permisos descifrados en texto plano.

La restauración exigirá reautenticación, validación de integridad y confirmación explícita antes de reemplazar claves activas. La operación será auditada sin registrar secretos.

Todos los archivos de `GLOBAL_BACKUP` se cifrarán, incluidos `.htaccess` y secretos. `PURGE_BACKUP` será la excepción y podrá permanecer en SQL plano sin cifrado. La clave se solicitará durante la instalación, podrá cambiarse y se almacenará cifrada en `SYS_CONFIG`. La recuperación deberá admitir simultáneamente ingreso manual de la clave, copia externa bajo custodia de `GLOBAL_ADMIN` y protección de la clave almacenada mediante una clave maestra independiente. La clave maestra no se guardará únicamente en el servidor ni dentro del mismo backup.
no aceptar branch_id ni filtros de sucursal

para purgar:
    iniciar transacción
    generar backup SQL plano global de los registros a eliminar
    verificar el backup
    si falla:
        registrar en SYS_ERRORLOG
        rollback inmediato
        ofrecer reintento o cancelación
    si se confirma la continuación:
        ejecutar DELETE
        registrar resultado
        commit

conservar GLOBAL_BACKUP y PURGE_BACKUP durante 5 días por defecto
permitir configurar la cantidad de días durante la instalación o desde CONFIGURACIÓN
eliminar automáticamente los archivos vencidos y registrar la operación en SYS_ERRORLOG
registrar la ejecución anual para impedir duplicados
```

## SQL parametrizado

```sql
Los backups y purgas no se resuelven por sucursal. Las configuraciones técnicas que deban persistirse en `SYS_CONFIG` se consultan con parámetros preparados y sin concatenación.

El backup de purga comprende como mínimo:

- `SYS_ERRORLOG`;
- `SYS_AUDIT_LOGS`;
- `SERVICE_STK_STMO`;
- `SERVICE_INVS_RECORDS`;
- `SALES_INVS_ITEMS`;
- `SALES_STK_STMO`.
```

La implementación PHP heredada está en `home/crm/legacy/src/libs/backup_verification.php`.

## Verificación de relaciones

Un `GLOBAL_BACKUP` válido debe conservar las claves foráneas del esquema y permitir comprobarlas durante la restauración. Deben existir las referencias de los campos `BRANCH_ID` hacia `GLO_BRANCHES.BRANCH_ID`, la referencia `SERVICE_STK_STMO.STK_ID` hacia `SERVICE_STK_ITEMS.STK_ID`, y las referencias `ORDER_ID` de partes y textos hacia `SERVICE_SVC_ORDERS.ORDER_ID`.

La verificación debe rechazar relaciones duplicadas, columnas incompatibles, registros huérfanos o valores persistidos de `BRANCH_ID = 0`. Ese valor solo representa la vista consolidada en sesión.

El resto de los usuarios utilizará el Front End corporativo completo definido en `AGENTS.md`, con sus zonas de cabecera, navegación y contenido.
## Actualización de verificación visual 2026-10-28

Los backups completos deben conservar la configuración visual global. La restauración debe verificar la existencia de los recursos de imagen, las paletas aprobadas —incluida `PALETTE_HIGH_CONTRAST`—, `PALETTE_DEFAULT`, `PALETTE_USER_CHANGE` y JSON parseable. También debe conservar `SYS_USERS.PALETTE_ACTIVE`, manteniendo `PALETTE_BLUE` como predeterminada cuando no exista un cambio posterior autorizado.

## Actualización aprobada 2026-10-30

## Estado de implementación 2026-11-04

La verificación de backups y restauración todavía no está implementada funcionalmente en Laravel. Las rutas de autenticación y administración no autorizan por sí solas `GLOBAL_BACKUP`, `PURGE_BACKUP` ni restauraciones.

La verificación del backup debe comprobar que las claves foráneas de sucursales, usuarios, artículos, movimientos, órdenes y detalles utilicen `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, o `NO ACTION` equivalente. Debe rechazar `CASCADE`, `SET NULL`, relaciones duplicadas y registros huérfanos. Las consultas preparatorias se encuentran en `database/cambios7.sql`.

## Actualización de contexto — 2026-11-12

- Los backups globales deben conservar `SYS_DISABLED_BEHAVIOR` y sus 18 configuraciones iniciales.
- La restauración debe distinguir entre tabla existente en el dump y comportamiento efectivamente implementado en Laravel.
- Las pantallas de backup autenticadas usarán la plantilla corporativa; las pantallas de error sin sesión usarán la interfaz moderna independiente.
