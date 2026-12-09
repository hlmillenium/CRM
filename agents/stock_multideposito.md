# Directiva y propuesta de stock multidepósito

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha: 2026-11-20. Alcance: inventario compartido por divisiones.

La propuesta se implementará en una etapa futura, cuando se aborde el desarrollo de Stock. Su implementación y ejecución SQL quedan pendientes de una instrucción y autorización específicas para esa etapa.

Este documento conserva las referencias y decisiones del borrador de reingeniería. El mapeo y las decisiones técnicas identificadas como propuestas requieren revisión; no acreditan que el esquema instalado coincida con el diseño. No autoriza ejecutar DDL ni modificar el dump protegido.

## División y sucursales

- El catálogo de artículos es independiente por división. El artículo se define primero en la sucursal principal de su división; las demás sucursales administran sus datos locales autorizados.
- El modelo objetivo denomina la tabla de sucursales `GLO_BRANCHES`, con `BRANCH_ID`, `DIVISION_ID` y `BCH_HQ`; las divisiones se identifican mediante `GLO_DIVISIONS.DIVISION_ID`. El dump revisado contiene el nombre anterior de la tabla de sucursales; confirmar el estado instalado antes de asumir que el renombrado se aplicó.
- El renombrado de la tabla, sus claves foráneas y las referencias de aplicación deben revisarse en conjunto. La sucursal principal se determina por `BCH_HQ` dentro de la división.

## Reglas de saldos y trazabilidad

- Las sucursales pueden tener varios depósitos y ubicaciones. Las reservas, movimientos y entregas deben conservar la ubicación y, cuando corresponda, lote o serie.
- `STKBR_AVAILABLE` representa la cantidad disponible; `STKBR_TOTAL` suma el stock físico disponible y el asignado de la sucursal. El stock asignado se obtiene de las reservas. `SCRAP` y vencidos se mantienen separados del disponible y del total.
- `STKBR_ON_ORDER_STOCK` se deriva de compras y transferencias abiertas. Sus documentos aún requieren diseño; no tratarlo como saldo editable adicional.
- Los agrupamientos de caja, palé u otros se guardan en JSON validado como información descriptiva, sin conversión de unidades.
- Compras, devoluciones, destinatarios de tareas y política final de `SCRAP`/vencidos quedan pendientes. Consultar `dev_state/questions/2026-10-26-pendientes-inventario-usuarios.md`.

## Mapeo propuesto de tablas heredadas

| Origen | Destino propuesto |
|---|---|
| `GLO_STK_ITEMS_MAIN` | `GLO_STK_PRODUCTS`, `GLO_STK_PRODUCT_DETAILS` y saldos por ubicación. `STK_CRM` se sustituye por `DIVISION_ID`; `STK_QUANTITY` por saldos y `STK_TAX_INFO` por asignaciones fiscales. `STK_PACK_GROUPS_JSON` conserva agrupamientos. |
| `GLO_STK_ITEMS_MORE` | `GLO_STK_PRODUCT_DETAILS`; `STKM_ASOCIATED_ITEMS` pasa a relaciones entre productos. `STKM_LAST_MOVEMENT` se obtiene del kardex. |
| `GLO_STK_ITEMS_MOV` | `GLO_STK_MOVEMENTS`, con ubicación y, cuando corresponda, lote y serie. |
| `GLO_STK_ITEMS_PX_BRANCH` | Listas, precios base por sucursal y renglones de lista. |
| `GLO_STK_ITEMS_STK_BRANCH` | Costos administrados por HQ, políticas por sucursal, reservas y saldos. |
| `GLO_STK_ITEMS_TAX` | Asignación fiscal heredada del artículo y excepciones por sucursal. |
| `GLO_STK_ITEMS_WEB` | `GLO_STK_PRODUCT_WEB`, conservando sus atributos. |

No duplicar los agregados `STKBR_TOTAL`, `STKBR_ALLOCATED_STOCK` y `STKBR_ON_ORDER_STOCK` como fuentes independientes. Revisar el mapeo de todos los campos y la conservación de sus datos antes de una migración.

## Relaciones externas pendientes de cotejo

- `GLO_STK_PRODUCTS.STK_QTY_UNIT` con la clave de `GLO_MEASURE_UNITS`.
- `GLO_STK_PRODUCTS.STK_TREE` con la clave de `GLO_TREES`.
- Las referencias de moneda e impuestos con sus maestros y claves reales.
- `GLO_STK_MOVEMENTS.USERS_ID` con `SYS_USERS.USERS_ID`, tras cotejar tipo y signo. El significado del campo heredado `USER_ID` requiere revisión.
- `GLO_STK_RESERVATIONS.SALES_ORDER_ID` y `SALES_ORDER_LINE_ID` con las tablas de ventas cuando se definan.

No crear esas claves por inferencia. Verificar tablas, tipos, signo, tamaños, índices, datos huérfanos y restricciones existentes en el esquema objetivo.

## Condiciones técnicas de la propuesta

- Motores iniciales: MySQL/MariaDB. No utilizar procedimientos almacenados. La compatibilidad con otros motores requiere revisión separada.
- El borrador utiliza `BIGINT UNSIGNED` para los identificadores y asignación de IDs desde la aplicación; confirmar que coincidan con cada clave referenciada y con el mecanismo de generación aprobado.
- El borrador representa ciertos campos heredados `TEXT` mediante `VARCHAR(4000)`. Esto es una propuesta sujeta a comprobar longitudes reales, capacidad por fila y conservación de datos; no truncar valores ni tratar ese límite como aprobado.
- El borrador distribuye restricciones en sentencias `ALTER TABLE` individuales. En una instalación parcialmente aplicada, inspeccionar primero tablas, índices y claves existentes; validar el orden y las dependencias antes de ejecutar cada sentencia.
- Cualquier cambio SQL requiere la autorización y el procedimiento vigentes. MySQL/MariaDB puede confirmar DDL implícitamente; preparar recuperación y reversión verificables.


## Dependencia de acceso y sucursales — 2026-11-20

La aplicación Service existente utiliza el nombre anterior de la tabla de sucursales y BCH_CRM; el cambio objetivo a divisiones y GLO_BRANCHES afecta autenticación, sucursales, RBAC, auditoría y pruebas. El diagnóstico de lectura y el plan propuesto están en dev_state/manuals/diagnostico_sucursales_divisiones_2026-11-20.md. Su revisión no autoriza implementar Stock ni ejecutar SQL.
