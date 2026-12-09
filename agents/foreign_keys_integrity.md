> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


📌 Reglas Generales de Deshabilitación

• Modificación de Índices Únicos: Al deshabilitar un registro, se debe anteponer el texto "***" antes del contenido del campo con índice único.
• Manejo de Duplicados: Si al deshabilitar el registro se genera un duplicado, se debe agregar un número creciente después del prefijo (ej. "***1*", "***2*" ).
• Rehabilitación de Registros: En caso de rehabilitar el registro, se debe remover el prefijo "***" (y su número si lo tuviera).
• Visibilidad en la Interfaz: Los registros deshabilitados no se muestran como opciones para agregar nueva información, pero sí aparecen en todos los listados del sistema.
• Permisos SQL: No se permiten operaciones de INSERT EN OTRAS TABLAS para registros deshabilitados, pero sí se permite el resto de las operaciones (SELECT, UPDATE).



🗂️ Comportamiento por Tabla


Módulo de Servicios (SERVICE_)

• SERVICE_CST_PAYM_TYPE
	• No se borran datos, se deshabilitan.
• SERVICE_KIND
	• No se borran datos, se deshabilitan.
• SERVICE_STATUS
	• No se borran datos, se deshabilitan.
• SERVICE_TXT_IN
	• No se borran datos, se deshabilitan.
• SERVICE_TXT_OBSERV
	• No se borran datos, se deshabilitan.
• SERVICE_TXT_PRESUP
	• No se borran datos, se deshabilitan.

Módulo de Sucursales y Configuración (SYS_BRANCH / SYS_CONFIG)

• GLO_BRANCHES
	• No se borran datos, se deshabilitan.
• GLO_BRANCH_CONFIG
	• No se borran datos.
• GLO_BRANCH_TABLES
	• No se borran datos, se deshabilitan.
• SYS_CONFIG
	• Sin UPDATE, sin DELETE en cascada.

Módulo de Contactos (GLO_CONTACTS_)

• GLO_CONTACTS_MAIN
	• No se borran datos, se deshabilitan.
• GLO_CONTACTS_BRANCH
	• No se borran datos, depende de GLO_CONTACTS_MAIN (los cuales no se borran).
• GLO_CONTACTS_MORE
	• No se borran datos, depende de GLO_CONTACTS_MAIN (los cuales no se borran).


Módulo de ordenes de trabajo en SEVICE (SERVICE_SVC_)
• SERVICE_SVC_NOTES
	• No se borran datos, su permanencia depende de SERVICE_SVC_ORDERS.
• SERVICE_SVC_ORDERS
	• No se borran datos, se deshabilitan.
• SERVICE_SVC_PARTS
	• No se borran datos, su permanencia depende de SERVICE_SVC_ORDERS.
• SERVICE_SVC_TEXTS
	• No se borran d

Módulo de Moneda y Facturación (GLO_CURRENCY / SYS_INVS)

• GLO_CURRENCY
	• No se borran datos, se deshabilitan.
• GLO_CURRENCY_BCH
	• No se borran datos, depende de GLO_CURRENCY (los cuales no se borran).
• GLO_INVS_HEADER
	• No se borran datos, se deshabilitan.
• GLO_INVS_MORE
	• No se borran datos, depende de GLO_INVS_HEADER (los cuales no se borran).



Módulo de Stock e Ítems (GLO_STK_)

• GLO_STK_ITEMS_MAIN
	• No se borran datos, se deshabilitan.
• GLO_STK_ITEMS_BRANCH
	• No se borran datos, depende de GLO_STK_ITEMS_MAIN (los cuales no se borran).
• GLO_STK_ITEMS_MORE
	• No se borran datos, depende de GLO_STK_ITEMS_MAIN (los cuales no se borran).
• GLO_STK_ITEMS_WEB
	• No se borran datos, depende de GLO_STK_ITEMS_MAIN (los cuales no se borran).
• GLO_STK_ITEMS_MOV
	• No se borran datos, depende de GLO_STK_ITEMS_MAIN (los cuales no se borran).

Tablas del Sistema y Logs (SYS_ Otros)


• GLO_MEASURE_UNITS
	• No se borran datos, se deshabilitan.
• GLO_POSTAL_CODE
	• No se borran datos, se deshabilitan.
• GLO_TABLES
	• (Sin especificar reglas en el archivo original).
• GLO_TREES
	• No se borran datos, se deshabilitan.
• SYS_USERS
	• No se borran datos, se deshabilitan.

## Reglas SQL aprobadas — 2026-10-30

Las claves foráneas de CRM Servicio utilizarán `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`. `NO ACTION` se admite como equivalente de otro motor. No se utilizarán `CASCADE` ni `SET NULL` para datos operativos o históricos.

Aplicación obligatoria:

- Todas las relaciones `BRANCH_ID -> GLO_BRANCHES.BRANCH_ID`.
- `SERVICE_STK_STMO.STK_ID -> SERVICE_STK_ITEMS.STK_ID`.
- `SERVICE_SVC_PARTS.ORDER_ID -> SERVICE_SVC_ORDERS.ORDER_ID`.
- `SERVICE_SVC_TEXTS.ORDER_ID -> SERVICE_SVC_ORDERS.ORDER_ID`.
- `GLO_STK_ITEMS_MOV.USERS_ID -> SYS_USERS.USERS_ID`.

Las sucursales, usuarios, artículos, órdenes y movimientos no se eliminan físicamente ni cambian sus identificadores. Se deshabilitan mediante la lógica de aplicación. `BRANCH_ID = 0` solo existe en sesión. Antes de crear o corregir una relación se deben validar tipos, signo, tamaño, índices, duplicados y huérfanos. `database/cambios7.sql` contiene las verificaciones preparatorias y no ejecuta DDL automáticamente.

## Correcciones SQL preparadas

Las correcciones de acciones referenciales identificadas en el esquema actual se preparan en `database/cambios8.sql`. El archivo contempla:

- `SERVICE_SVC_PARTS.SVCP_ORDER_ID -> SERVICE_SVC_ORDERS.SVC_ORDER_ID`;
- `SERVICE_SVC_TEXTS.SVCT_ORDER_ID -> SERVICE_SVC_ORDERS.SVC_ORDER_ID`;
- `SYS_DRAFTS.BRANCH_ID -> GLO_BRANCHES.BRANCH_ID`;
- `SYS_DRAFTS.USERS_ID -> SYS_USERS.USERS_ID`;
- `SYS_SESSIONS.user_id -> SYS_USERS.USERS_ID`.

Todas deben quedar con `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`. La ejecución requiere validar previamente los nombres de restricciones, los tipos de columnas y los registros relacionados, y luego obtener `ACTUALIZAR SQL`. `cambios7.sql` conserva las consultas y resultados de diagnóstico anteriores.

## Prevalidación de índices y reversión segura — 2026-10-30

Las propuestas de índices para autenticación, sucursales y recuperación administrativa no autorizan por sí mismas DDL ni modifican el dump protegido. Antes de crear cualquier índice se debe:

- comprobar que no exista otro índice con el mismo conjunto y orden de columnas;
- verificar la comparación case-insensitive de `SYS_USERS.LOGIN_ID` con la collation instalada;
- evitar `IF NOT EXISTS`, porque puede ocultar diferencias entre motores o esquemas;
- ejecutar la revisión sobre una copia de desarrollo restaurada desde el dump;
- registrar el nombre exacto de cada índice creado y conservar un procedimiento de reversión condicionado a comprobar que fue creado por la propuesta.

Los índices solo optimizan consultas; no sustituyen las validaciones de autorización, sucursal, unicidad de HQ, transacciones ni las restricciones de seguridad de la aplicación.

## Normalización referencial y revisión de `cambios7.sql` / `cambios8.sql` — 2026-10-30

Los archivos son propuestas de diagnóstico y DDL condicionado. Antes de cualquier cambio se deben consultar las relaciones actuales en `INFORMATION_SCHEMA.KEY_COLUMN_USAGE` y `INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS`, verificar tipos, signo, tamaño, índices, nulabilidad, huérfanos y nombres exactos de las restricciones.

Las relaciones aprobadas deben usar `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, o `NO ACTION` cuando sea el equivalente operativo del motor. No se aceptan `CASCADE` ni `SET NULL` para estas relaciones de CRM Servicio. `BRANCH_ID = 0` continúa siendo exclusivamente un valor de sesión.

En MySQL/MariaDB, `ALTER TABLE` puede producir commit implícito. Cada reemplazo de restricción debe ejecutarse de forma controlada, con verificación posterior y plan de reversión documentado; no se debe tratar como una transacción reversible única.

No se deben asumir como válidos los nombres de tablas, columnas o restricciones escritos en una propuesta. Si el diagnóstico contiene una tabla inexistente o una nomenclatura divergente, se debe detener esa relación concreta y registrar la discrepancia antes de preparar DDL.

## Actualización de contexto — 2026-11-12

- `SYS_DISABLED_BEHAVIOR` es una tabla de comportamiento administrativo y no reemplaza las claves foráneas ni autoriza cambios DDL adicionales.
- Sus nombres de tablas y columnas deberán validarse contra `INFORMATION_SCHEMA` antes de que la aplicación los utilice.
