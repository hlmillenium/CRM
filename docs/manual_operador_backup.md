# Manual del operador de backup

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente:** Este manual describe el rol `BACKUP_OPERATOR` de `CRM Servicio`. No amplía permisos ni autoriza ejecución automática, SQL, restauración o eliminación de archivos.

## Estado técnico 2026-10-27

La interfaz exclusiva del operador aún no fue implementada. La base Laravel está preparada, pero el rol, el middleware de acceso, la generación global y la verificación del backup deben probarse antes de habilitar este manual para uso operativo.

## 1. Alcance del rol

`BACKUP_OPERATOR` es un rol global dedicado exclusivamente a la generación y descarga del `GLOBAL_BACKUP`.

El operador no selecciona sucursal porque el backup siempre comprende toda la base de datos, sin filtros ni segmentación.

## 2. Interfaz permitida

Después del login, el operador accederá directamente a una interfaz exclusiva con únicamente estas opciones:

- Generar `GLOBAL_BACKUP`.
- Descargar Backup global mediante `GLOBAL_BACKUP_DOWNLOAD`.
- Descargar los conjuntos generados.
- Consultar el estado y progreso de una operación propia.
- Reanudar una operación interrumpida.
- Consultar resultados seguros y códigos de fallo.
- Cerrar sesión.

No se mostrarán otros menús, submenús ni opciones del CRM. El servidor deberá rechazar cualquier intento de acceder por URL a otra funcionalidad.

## 3. Frecuencia

El `GLOBAL_BACKUP` debe ejecutarse diariamente de forma manual. CRM no lo ejecutará ni programará automáticamente.

El sistema verificará los días laborables configurados durante la instalación. Si falta el backup correspondiente al último día laborable anterior, mostrará un aviso informativo a los administradores y gerentes; ese aviso no bloquea el uso del sistema.

## 4. Contenido del backup

Una única operación `GLOBAL_BACKUP` genera dos conjuntos:

### Conjunto 1 - Datos

Un archivo lógico con la base de datos completa:

- estructura;
- datos;
- índices;
- claves;
- vistas;
- procedimientos almacenados;
- funciones;
- triggers.

El conjunto de Datos debe conservar las claves foráneas del esquema: las referencias de `BRANCH_ID` hacia `GLO_BRANCHES.BRANCH_ID`, la relación de movimientos de stock con artículos mediante `STK_ID` y las relaciones de partes y textos con órdenes mediante `ORDER_ID`. La verificación debe rechazar relaciones duplicadas, referencias huérfanas o valores persistidos de `BRANCH_ID = 0`.

### Conjunto 2 - Código

Un conjunto completo de producción con:

- código fuente;
- `vendor`;
- configuraciones;
- recursos;
- `.htaccess`;
- secretos necesarios para una recuperación catastrófica.

Los dos conjuntos de `GLOBAL_BACKUP` se cifran. La recuperación posterior puede seleccionar Datos, Código o ambos.

## 5. Cifrado y clave

La clave de cifrado de `GLOBAL_BACKUP` se solicita durante la instalación, puede cambiarse desde la configuración autorizada y se almacena cifrada en `SYS_CONFIG`.

La recuperación catastrófica contempla tres mecanismos:

1. ingreso manual de la clave por `GLOBAL_ADMIN`;
2. copia externa bajo custodia de `GLOBAL_ADMIN`;
3. protección adicional de la clave almacenada mediante una clave maestra independiente.

El operador no puede restaurar, instalar ni eliminar backups y nunca debe solicitar ni registrar claves, contraseñas o secretos.

## 6. Archivos grandes y `timeout`

Para prevenir `timeout` de PHP, los conjuntos grandes se dividen físicamente en partes de una misma operación lógica.

- Tamaño predeterminado: `256 MiB` por parte.
- Hosting compartido: configurable entre `64 MiB` y `512 MiB`.
- Servidor dedicado: hasta `1 GiB`.

La generación y el cifrado se realizan por streaming. La pantalla muestra progreso y permite reanudar una operación interrumpida. Cada parte se verifica antes de considerar válido el backup completo.

## 7. Descarga

`BACKUP_OPERATOR` puede descargar los dos conjuntos cifrados generados por `GLOBAL_BACKUP`.

La descarga se realizará directamente por partes desde la pantalla protegida del operador. Cada solicitud validará nuevamente la sesión, el rol, la operación y la parte solicitada. No se utilizarán enlaces públicos ni enlaces temporales de un solo uso como mecanismo principal.

La descarga debe conservar:

- `manifest.json`;
- `checksums.sha256`;
- todas las partes del conjunto de Datos;
- todas las partes del conjunto de Código.

El operador debe comprobar que la descarga finalizó correctamente y conservar todos los archivos de una misma operación juntos.

## 8. Retención

La retención predeterminada es de 5 días para todos los backups. La cantidad puede configurarse durante la instalación o desde `CONFIGURACIÓN`.

El operador no elimina backups. CRM eliminará automáticamente los archivos vencidos y registrará la operación en `SYS_ERRORLOG`.

## 9. Diferencia con `PURGE_BACKUP`

`BACKUP_OPERATOR` no puede ejecutar `PURGE_BACKUP`.

Tampoco puede ver ni utilizar `PURGE_BACKUP_DOWNLOAD`.

El `PURGE_BACKUP` es una operación exclusiva de `GLOBAL_ADMIN`, se genera antes de una purga y puede permanecer en SQL plano sin cifrado según la política vigente.

## 10. Errores y finalización

Ante un fallo, el sistema debe:

## Actualización aprobada 2026-10-30

La verificación de backups debe comprobar las relaciones referenciales con `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, o `NO ACTION` equivalente, y rechazar `CASCADE`, `SET NULL`, huérfanos y restricciones duplicadas. Debe conservar la configuración global y los assets visuales compilados.

1. mostrar un mensaje HTML seguro;
2. registrar el detalle técnico seguro en `SYS_ERRORLOG`;
3. conservar el estado de las partes completadas;
4. permitir reintentar o reanudar sin duplicar una operación válida.

Nunca se mostrarán rutas internas, trazas, credenciales, claves, IV, tokens ni contraseñas.

## Actualización de operación de backup — 2026-11-12

- Las pantallas autenticadas de backup utilizarán la plantilla corporativa según permisos.
- Los errores sin sesión mostrarán la interfaz moderna independiente y código numérico seguro.
- Las verificaciones deberán conservar `SYS_DISABLED_BEHAVIOR` y no modificar el dump durante una restauración de prueba.
