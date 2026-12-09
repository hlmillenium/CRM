# Especificación de revisión referencial de CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> Estado: reglas documentales incorporadas desde `database/cambios7.sql` y `database/cambios8.sql` el 2026-10-30. No autoriza DDL ni modifica el dump protegido.

## Prevalidación obligatoria

Antes de corregir una clave foránea, consultar `INFORMATION_SCHEMA.KEY_COLUMN_USAGE` y `INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS` para identificar la tabla, columna, restricción, tabla referenciada y acciones actuales. Además, verificar tipos, signo, tamaño, nulabilidad, índices y registros huérfanos.

Los nombres de restricciones propuestos por un archivo externo son referencias y no deben utilizarse sin confirmar que coinciden exactamente con el esquema instalado.

## Política de acciones referenciales

Las relaciones de CRM Servicio deben utilizar:

- `ON DELETE RESTRICT`;
- `ON UPDATE RESTRICT`;
- `NO ACTION` solo cuando sea el equivalente operativo aceptado por el motor.

No se permiten `CASCADE` ni `SET NULL` para las relaciones operativas o históricas alcanzadas por esta política. `BRANCH_ID = 0` es únicamente un valor de sesión y nunca se persiste en una columna protegida por una FK de sucursal.

## Aplicación controlada

En MySQL/MariaDB, `ALTER TABLE` puede generar commit implícito. La sustitución de cada restricción debe ejecutarse individualmente, verificarse después y contar con recuperación documentada. No se debe presentar un conjunto de `DROP FOREIGN KEY` y `ADD CONSTRAINT` como una única transacción reversible.

## Discrepancias del diagnóstico

`cambios7.sql` utiliza la referencia `SERVICE_STK_STMO` en su descripción, pero su consulta de huérfanos utiliza `GLO_STK_ITEMS_MOV` y `GLO_STK_ITEMS_MAIN`, e informa que `SERVICE_STK_STMO` no existe. Esta relación queda pendiente de reconciliar contra el esquema real; no se debe crear DDL por inferencia.

Las validaciones informadas como cero huérfanos para partes, textos y usuarios de movimientos son evidencia histórica del diagnóstico, no sustituyen una nueva verificación sobre la copia de desarrollo.

## Actualización de contexto — 2026-11-12

- `SYS_DISABLED_BEHAVIOR` no autoriza por sí misma relaciones nuevas ni cambios de acciones referenciales.
- Sus nombres de tabla y columna deben validarse antes de que una aplicación los consuma.
