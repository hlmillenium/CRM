# Pendientes derivados de cambios7.sql y cambios8.sql

Fecha: 2026-10-30  
Alcance: CRM Servicio

Estos archivos fueron leídos desde `database/` como propuestas documentales y SQL condicionado. No se ejecutaron sentencias, no se aplicaron `ALTER TABLE` y no se modificó el dump protegido.

## Reglas incorporadas

- consultar `INFORMATION_SCHEMA.KEY_COLUMN_USAGE` y `INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS` antes y después de revisar FKs;
- confirmar nombres exactos de restricciones;
- validar tipos, signo, tamaño, nulabilidad, índices y registros huérfanos;
- usar `RESTRICT` o `NO ACTION` equivalente, rechazando `CASCADE` y `SET NULL`;
- considerar el posible commit implícito de `ALTER TABLE` en MySQL/MariaDB y ejecutar cada reemplazo de forma controlada;
- verificar el resultado posterior y conservar un procedimiento de recuperación.

## Pendientes y discrepancias

El diagnóstico informa relaciones con `CASCADE` que deberían normalizarse a `RESTRICT`, pero los `ALTER TABLE` no se ejecutaron. La ejecución futura requiere mostrar el SQL completo, validar nuevamente la base de desarrollo y recibir exactamente `ACTUALIZAR SQL`.

`cambios7.sql` describe `SERVICE_STK_STMO`, mientras que sus consultas usan `GLO_STK_ITEMS_MOV` y `GLO_STK_ITEMS_MAIN` e informan que `SERVICE_STK_STMO` no existe. No se debe inferir una relación ni crear DDL hasta reconciliar esa nomenclatura con el esquema real.

Los conteos históricos de huérfanos informados como cero para partes, textos y usuarios de movimientos no sustituyen una nueva verificación sobre la copia de desarrollo.
