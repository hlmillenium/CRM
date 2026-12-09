# Roles de CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> Estado vigente — 2026-11-17: los roles y permisos se reutilizan como base para la arquitectura objetivo de Ventas y Service; cada módulo puede tener permisos propios. Administración Central conserva acceso independiente. La validación de implementación sigue siendo específica de etapa y no se autoriza con este catálogo.

Este catálogo describe los roles y sus permisos normalizados. La línea base implementada corresponde principalmente a CRM Servicio; la arquitectura objetivo incluye CRM Ventas y Administración Central. La existencia del catálogo compartido no habilita un módulo ni concede acceso sin permisos explícitos.

## Regla general de alcance

```text
GLOBAL_* -> alcance sobre todas las sucursales
BRANCH_* -> alcance limitado mediante BRANCH_IDS
```

El campo `SCOPE` debe ser coherente con el rol:

- Los roles `GLOBAL_*` utilizan `SCOPE = GLOBAL` y no necesitan `BRANCH_IDS`.
- Los roles `BRANCH_*` utilizan `SCOPE = BRANCH` y deben definir `BRANCH_IDS` válidos.
- `GENERAL_MANAGER` y `BACKUP_OPERATOR` son roles de alcance global aunque su nombre no empiece por `GLOBAL_`.
- Un usuario puede tener varios roles simultáneamente. Los permisos de sus roles se acumulan; la ausencia de un permiso en todos sus roles implica acceso denegado.
- Los permisos concretos se determinan mediante `SYS_GROUP_PERMISSIONS` y las acciones declaradas por tabla.
- Una tabla o acción no declarada queda denegada.

## Asignación múltiple de roles

El modelo aprobado permite combinar un rol funcional con uno o más roles complementarios de listado. Por ejemplo:

```json
{
  "ROLES": ["BRANCH_USER", "LIST_SERVICE_CUSTOMERS", "LIST_SERVICE_SVC_ORDERS"],
  "SCOPE": "BRANCH",
  "BRANCH_IDS": [1]
}
```

En este ejemplo, el usuario conserva el alcance de `BRANCH_USER` y obtiene únicamente los listados de `SERVICE_CUSTOMERS` y `SERVICE_SVC_ORDERS`. Un rol de listado no amplía por sí mismo el alcance de sucursales ni concede permisos de creación, edición, eliminación o deshabilitación.

## Roles

| Rol | Alcance | Función principal |
|---|---|---|
| `GLOBAL_ADMIN` | `GLOBAL` | Puede realizar cualquier cambio, prueba y tarea administrativa de CRM; sus acciones se auditan. Puede operar backups globales y purgas manuales. |
| `BRANCH_ADMIN` | `BRANCH` | Administra una o varias sucursales autorizadas. |
| `GLOBAL_USER` | `GLOBAL` | Usuario con alcance global, sin privilegios administrativos salvo los declarados. |
| `BRANCH_USER` | `BRANCH` | Usuario limitado a las sucursales indicadas en `BRANCH_IDS`. |
| `GENERAL_MANAGER` | `GLOBAL` | Gerente general con funciones operativas globales según `TABLES`, sin administración total implícita. |
| `BRANCH_MANAGER` | `BRANCH` | Gerente de una o varias sucursales autorizadas. |
| `BRANCH_SUPERVISOR` | `BRANCH` | Supervisor operativo de sucursal. |
| `BRANCH_SUPERVISOR_CASH` | `BRANCH` | Supervisor de caja de sucursal. |
| `BACKUP_OPERATOR` | `GLOBAL` | Solo ejecuta y descarga `GLOBAL_BACKUP`; no puede ejecutar `PURGE_BACKUP`, restaurar, instalar ni eliminar backups. |
| `BRANCH_CASHIER_MANAGER` | `BRANCH` | Responsable o administrador de cajas de sucursal. |
| `BRANCH_CASHIER` | `BRANCH` | Operador de caja limitado a su alcance autorizado. |

## Reglas de seguridad de administradores

- Solo cuentan para el mínimo de seguridad los usuarios habilitados con `ROLE = GLOBAL_ADMIN` y `SCOPE = GLOBAL`.
- Deben existir al menos dos `GLOBAL_ADMIN` globales habilitados.
- `BRANCH_ADMIN` no cuenta para ese mínimo.
- Un administrador no puede deshabilitarse a sí mismo. Las acciones de deshabilitar, habilitar o modificar privilegios se auditan en `SYS_AUDIT_LOGS`.
- La información sensible de usuarios requiere solicitud, confirmación, reingreso de contraseña y auditoría.

## Roles complementarios de listado

Estos roles identifican el permiso específico para acceder a una opción funcional de listado de una tabla completa. La opción permite recorrer los registros autorizados y exportarlos en los cuatro formatos habilitados: PDF, Excel `.xlsx`, LibreOffice `.ods` y CSV. No otorgan por sí mismos alcance global, acceso a una sucursal ni permisos de creación, edición, eliminación o deshabilitación. Deben respetar el `SCOPE` y los `BRANCH_IDS` del usuario.

Los listados formarán parte de un sistema de informes. Cada informe tendrá definido por CRM su formato, sus columnas y su consulta funcional; el usuario podrá listar todas las columnas incluidas en el informe, sin seleccionar columnas dinámicamente. El autorizador solo controlará si el usuario puede ejecutar el informe/listado. No habrá permisos independientes por columna.

La autorización de cada informe/listado utilizará el rol específico `LIST_<TABLA_COMPLETA>`, por ejemplo `LIST_SERVICE_CUSTOMERS`. El nombre del rol debe conservar el prefijo completo del sistema y de la tabla para identificar de forma directa el recurso autorizado.

En la primera versión, la definición de cada informe —consulta, columnas, filtros, validaciones y formatos— estará implementada en archivos PHP. A partir de la versión 2.0 se prevé implementar un generador de informes configurable mediante base de datos. Esta decisión no autoriza todavía modificaciones en el esquema SQL.

Durante la primera versión, cada informe se ubicará dentro del módulo funcional al que pertenece y formará parte del PHP de la tabla correspondiente. No habrá un identificador de informe independiente en esta etapa. La posible centralización, identificación formal o reorganización de los informes se evaluará a partir de la versión 2.0.

Una misma tabla podrá tener más de un informe en la primera versión. Cada informe podrá definir de forma independiente sus filtros, columnas, validaciones y formatos de exportación.

Cada ejecución de un informe y cada exportación deberán registrarse en `SYS_AUDIT_LOGS` como auditoría funcional, con el usuario, la sucursal o vista global, la tabla y el informe ejecutado, el formato de salida cuando corresponda, la fecha y la cantidad de registros resultantes. Los valores de los filtros no se registrarán. Los errores técnicos de la operación corresponden a `SYS_ERRORLOG`.

Cada informe tendrá filtros predefinidos por CRM. El usuario podrá completar esos filtros antes de ejecutar el listado, y la consulta solo devolverá los registros que cumplan los filtros ingresados y las restricciones de autorización vigentes. Cada informe definirá individualmente sus filtros obligatorios, filtros opcionales, validaciones y formatos de exportación habilitados entre PDF, Excel `.xlsx`, LibreOffice `.ods` y CSV.

Los filtros y sus valores predeterminados serán definidos por el PHP de cada informe. No se obtendrán de la configuración general del entorno ni de la instalación; esta última solo determina formatos regionales generales.

Cada vez que se abra un informe, sus filtros deberán iniciar con los valores predeterminados definidos por CRM. No se conservarán automáticamente los valores utilizados en ejecuciones anteriores.

El informe no se ejecutará automáticamente al abrirse. La ejecución deberá ser una decisión explícita del usuario mediante la opción `Listar` o `Consultar`, después de revisar o completar los filtros.

Cada informe deberá ofrecer la opción `Restablecer filtros`, que devolverá todos sus filtros a los valores predeterminados definidos por CRM sin ejecutar automáticamente la consulta.

Todos los formatos habilitados para un mismo informe deberán utilizar las mismas columnas y el mismo orden. Solo podrá variar la presentación propia de cada formato.

El formato CSV se generará con codificación UTF-8 y BOM para conservar correctamente caracteres Unicode y favorecer la compatibilidad con Excel y LibreOffice. Windows-1252/CP-1252 no será la codificación predeterminada.

El separador de columnas del CSV (`;` o `,`) se consultará y definirá antes de implementar cada informe; no se establece un separador global en esta etapa.

Los formatos generales de fecha, hora y números de los informes se definirán mediante una página de configuración durante la instalación de CRM. Esa configuración será global y se aplicará a todos los informes, salvo que una especificación posterior autorice una excepción.

La página de instalación ofrecerá perfiles regionales predefinidos, como `es-ar`, `es-es` y `en-us`, para establecer esos formatos generales.

El perfil regional predeterminado durante la instalación será `es-ar`.

El perfil regional podrá modificarse posteriormente desde `CONFIGURACIÓN`; el cambio no afectará la sesión actual y comenzará a aplicarse desde el próximo inicio de sesión.

En los informes, `BRANCH_ID = 0` representa exclusivamente la vista global mantenida en sesión: el resultado incluye datos de todas las sucursales autorizadas. Cuando `BRANCH_ID > 0`, el resultado se limita a la sucursal seleccionada. Los usuarios con alcance global podrán elegir la vista global o una sucursal; los usuarios limitados a sucursal no podrán seleccionar `BRANCH_ID = 0`. El valor `0` nunca se persiste en tablas que requieran una sucursal real.

La sucursal o vista global se selecciona al inicio de la sesión y queda fija durante esa sesión. El usuario no podrá cambiarla ni quitarla mediante los filtros del informe; el alcance de sucursal se aplicará automáticamente como restricción obligatoria.

Para cambiar de sucursal o pasar de la vista global a una sucursal, el usuario deberá cerrar sesión e iniciar sesión nuevamente.

CRM mantiene separados los proyectos `CRM Ventas` y `CRM Servicio` mediante `GLO_BRANCHES.BCH_CRM`: el valor `1` corresponde a CRM Ventas y el valor `2` corresponde a CRM Servicio. Cuando `BRANCH_ID > 0`, el CRM se obtiene de la sucursal seleccionada y el informe solo puede consultar tablas del proyecto correspondiente. Cuando `BRANCH_ID = 0`, el usuario global debe seleccionar explícitamente un CRM (`BCH_CRM = 1` o `BCH_CRM = 2`); la vista global incluye únicamente sucursales del CRM elegido y nunca mezcla ambos proyectos.

CRM deberá mostrar siempre mediante HTML la zona horaria activa utilizada por la sesión. La ubicación exacta del indicador visual queda pendiente de definición.

Al diseñar cada informe se debe consultar al usuario si la vista global incluirá únicamente sucursales activas o también registros históricos de sucursales deshabilitadas. Esta decisión queda pendiente y debe confirmarse individualmente para cada listado.

La exportación debe utilizar únicamente el resultado filtrado de la consulta funcional actual e incluir todos los registros que cumplan esos filtros, aunque estén distribuidos en varias páginas. La paginación es visual y no debe limitar el archivo exportado. No se permitirá exportar todos los registros de la tabla ignorando los filtros aplicados por el usuario o por las restricciones de autorización.

Si los filtros no devuelven registros, el informe debe mostrar un mensaje informativo indicando que no existen registros que cumplan la condición y no debe generar una exportación vacía.

Si el volumen de registros puede provocar problemas de memoria, tiempo de ejecución o generación del archivo, el informe debe detener la operación antes de exportar, informar claramente al usuario y solicitar filtros más restrictivos para obtener un listado menor.

Si la generación del informe o la exportación falla después de iniciarse, se debe mostrar un mensaje seguro con un código de error, registrar el detalle técnico en `SYS_ERRORLOG` y ofrecer únicamente reintentar o cancelar la operación.

Los archivos de informes se descargarán directamente al finalizar la generación y no se almacenarán como archivos persistentes en `archivos_crm`.

El nombre de cada archivo exportado se generará automáticamente e incluirá el informe, la tabla, la sucursal o vista global y la fecha y hora de generación. Cuando `BRANCH_ID > 0`, la fecha y hora utilizarán la zona horaria guardada en `GLO_BRANCHES` para esa sucursal. Cuando `BRANCH_ID = 0`, el informe global utilizará la zona horaria predeterminada/global guardada en la configuración general de CRM. Las modificaciones se aplicarán desde el próximo inicio de sesión.

El permiso no habilita consultas `SELECT` arbitrarias, construcción libre de consultas ni acceso directo a la estructura SQL. La autorización para consultas `SELECT` específicas se definirá en una etapa futura.

Su integración con el autorizador común queda pendiente de implementación. Mientras tanto, esta sección documenta la nomenclatura funcional aprobada.

| Rol | Tabla autorizada para listar |
|---|---|
| `LIST_SYS_USERS` | `SYS_USERS` |
| `LIST_GLO_BRANCHES` | `GLO_BRANCHES` |
| `LIST_SYS_CONFIG` | `SYS_CONFIG` |
| `LIST_SYS_ERRORLOG` | `SYS_ERRORLOG` |
| `LIST_SERVICE_CHARGE` | `SERVICE_CHARGE` |
| `LIST_SERVICE_CUSTOMERS` | `SERVICE_CUSTOMERS` |
| `LIST_SERVICE_INVS_HEADER` | `SERVICE_INVS_HEADER` |
| `LIST_SERVICE_INVS_RECORDS` | `SERVICE_INVS_RECORDS` |
| `LIST_SERVICE_KIND` | `SERVICE_KIND` |
| `LIST_SERVICE_STATUS` | `SERVICE_STATUS` |
| `LIST_SERVICE_STK_ITEMS` | `SERVICE_STK_ITEMS` |
| `LIST_SERVICE_STK_STMO` | `SERVICE_STK_STMO` |
| `LIST_SERVICE_STK_TREE` | `SERVICE_STK_TREE` |
| `LIST_SERVICE_SUPPLIERS` | `SERVICE_SUPPLIERS` |
| `LIST_SERVICE_SVC_ORDERS` | `SERVICE_SVC_ORDERS` |
| `LIST_SERVICE_SVC_PARTS` | `SERVICE_SVC_PARTS` |
| `LIST_SERVICE_SVC_TEXTS` | `SERVICE_SVC_TEXTS` |
| `LIST_SERVICE_TAX_KIND` | `SERVICE_TAX_KIND` |
| `LIST_SERVICE_TXT_IN` | `SERVICE_TXT_IN` |
| `LIST_SERVICE_TXT_OBSERV` | `SERVICE_TXT_OBSERV` |
| `LIST_SERVICE_TXT_PRESUP` | `SERVICE_TXT_PRESUP` |

## Aplicaciones

 El acceso previsto a las aplicaciones se documentará mediante recursos y acciones de `SYS_GROUP_PERMISSIONS`:

```json
{
  "APPLICATIONS": ["SERVICE", "SALES"]
}
```

- `SERVICE` permite ingresar a CRM Servicio.
- `SALES` permite ingresar a CRM Ventas.
- La ausencia de una aplicación implica acceso denegado.
- Inicialmente, `GLOBAL_ADMIN` y `GLOBAL_USER` podrán utilizar ambas aplicaciones cuando ese campo sea validado por el flujo de login.
- La implementación activa valida como mínimo `ROLE`, `SCOPE`, `BRANCH_IDS` y `TABLES`; `APPLICATIONS` queda pendiente de integración completa.
- No se debe agregar lógica nueva de `CRM Ventas` mientras el módulo permanezca pausado.

## Modelo normalizado de permisos

```json
{
  "ROLES": ["BRANCH_USER"],
  "SCOPE": "BRANCH",
  "BRANCH_IDS": [1],
  "TABLES": {
    "SERVICE_CUSTOMERS": ["READ", "LIST"]
  }
}
```

Para `GLOBAL_ADMIN` se permite:

```json
{
  "ROLES": ["GLOBAL_ADMIN"],
  "SCOPE": "GLOBAL",
  "BRANCH_IDS": [],
  "TABLES": {"*": ["*"]}
}
```
## Regla de paletas 2026-10-28

## Actualización consolidada 2026-10-30

La configuración de proxy posterior a la instalación solo puede ser editada por `GLOBAL_ADMIN`. La fecha de cambio de contraseña propuesta es `SYS_USERS.PASSWORD_CHANGED_AT`, y los usuarios existentes sin fecha deben cambiarla tras validar la contraseña actual. Las relaciones de usuarios y sucursales usan `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`; no se eliminan usuarios ni sucursales físicamente.

El permiso para cambiar la política de paletas no se deriva de indicadores administrativos legados ni de un rol implícito. Se valida desde `SYS_GROUP_PERMISSIONS` y `SYS_CONFIG.PALETTE_USER_CHANGE`; con valor `0`, solo `GLOBAL_ADMIN` puede modificar la política. La preferencia individual válida se guarda en `SYS_USERS.PALETTE_ACTIVE` y no concede permisos adicionales.

## Estado de implementación 2026-11-10

El catálogo de roles se utiliza como referencia para la administración Laravel. La autorización efectiva se resuelve mediante grupos activos, permisos vigentes, efecto `ALLOW`/`DENY` y alcance de sucursal. El catálogo no sustituye las pruebas funcionales contra una copia de desarrollo ni autoriza cambios SQL.

## Estado histórico de validación de acceso — 2026-11-13

La suite focalizada de acceso y sesión aprobó 35 tests y 417 assertions. Se validaron los recorridos de login válido e inválido, usuario sin permisos, autorización de sucursal, vista consolidada con `BRANCH_ID = 0` en sesión, rechazo de sucursal no autorizada, cambio de IP y pausa/notificaciones pendientes para `GLOBAL_ADMIN` y `BRANCH_ADMIN`. El encolado con estado `PENDING` no acredita envío SMTP.

El resultado es cobertura focalizada y no certifica el sistema para producción. La matriz integral de visibilidad y acciones por rol, módulo y tabla en vista consolidada, junto con la recuperación cuando no hay sucursales activas, permanece pendiente de definición. No se modificó el modelo SQL ni se autoriza hacerlo por esta actualización documental.


## Verificación reciente de roles y login — 2026-11-24

La ejecución focalizada pasó con 14 tests/214 assertions: cubre permisos, login, selección de sucursal y vista global. La matriz completa de acciones por tabla/módulo y su aceptación manual siguen pendientes; PENDING no implica entrega SMTP.

## Continuidad de roles — 2026-11-27

Las decisiones recientes distinguen roles de acceso/permisos y roles de responsabilidad/tareas. Su asignación a HQ, división y personas, y su relación con los grupos existentes requieren diseño y validación. El catálogo histórico previo no demuestra que la implementación actual soporte por completo esta separación. Ver `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`.
