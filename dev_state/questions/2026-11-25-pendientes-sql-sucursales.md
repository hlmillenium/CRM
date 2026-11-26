# CRM — Pendientes de SQL, sucursales y divisiones

Fecha de referencia: 25-11-2026. Documento reconstruido a partir de información recuperada; verificar cada punto contra las fuentes vigentes. Este registro no autoriza ejecutar SQL ni implementar cambios.

## Decisiones y criterios registrados

- `BRANCH_ID` persistido debe ser obligatorio y referenciar la tabla objetivo `GLO_BRANCHES`. `BRANCH_ID = 0` corresponde a vista consolidada en sesión y no se persiste.
- Sucursales y divisiones se deshabilitan, no se eliminan.
- El catálogo de artículos es por división y el artículo se define primero en la sucursal principal. La propuesta y sus límites están en [stock_multideposito.md](../../agents/stock_multideposito.md).
- Mantener `CTC_ID` al tratar el reemplazo de `BCH_CRM`; el mecanismo concreto debe cotejarse con las decisiones originales y el esquema real.

## Preguntas y validaciones pendientes

1. **Maestros globales:** ¿Cómo representar y habilitar por división y sucursal los datos globales sin depender de una sucursal ficticia? Revisar las decisiones existentes antes de definir estructuras.
2. **Operaciones globales:** ¿Cómo representar reglas, permisos, auditoría y tareas que antes utilizaban `BRANCH_ID NULL`? Identificar registros existentes y resolver su tratamiento antes de exigir NOT NULL.
3. **Sucursal principal:** ¿Cómo garantizar exactamente una sucursal principal por división y manejar su alta, cambio o deshabilitación? Verificar `DIVISION_ID`, `BCH_HQ` y datos reales.
4. **BCH_CRM:** ¿Cómo completar su reemplazo y adaptar referencias de aplicación y sesión, conservando `CTC_ID`? Revisar compatibilidad, usuarios, permisos y sesiones.
5. **Nombre de sucursales:** ¿Está instalada `GLO_BRANCHES` o se conserva `GLO_BRANCHS`? Revisar claves, código, RBAC y pruebas antes de proponer cambios.
6. **SQL y dump:** ¿Cuáles son las sentencias exactas todavía faltantes frente a `computacioncom_crm(4).sql`? Comparar columnas, tipos, índices, claves existentes, duplicados y datos; no asumir que el resultado de una revisión anterior sigue vigente.
7. **Validación:** ¿Cómo ejecutar la validación en MariaDB 10.6 aislada, con recuperación ante ejecución parcial de DDL y registro de resultados?
8. **Stock:** mantener las preguntas existentes en [2026-11-20-pendientes-stock.md](2026-11-20-pendientes-stock.md), incluyendo saldos, precios, reservas, migración y depósitos.

## Antecedente SQL recuperado

[CRM_cambios_pendientes_dump_2.sql](../../database/antecedentes/CRM_cambios_pendientes_dump_2.sql) se recuperó de un archivo anterior creado el 25-11-2026. Su encabezado indica que se basa en `computacioncom_crm(2).sql`; contiene ALTER TABLE, eliminación de claves y modificaciones de nulabilidad. **Es un antecedente, no el SQL actualizado para el dump (4); no ejecutarlo sin revisión, validación y autorización aplicable.** No se ha confirmado que sea el último SQL generado en la conversación.

La revisión histórica informó siete campos de sucursal aún anulables y trece relaciones pendientes de moneda/contactos; estos números deben verificarse de nuevo y no prueban el estado de la base instalada.

## Continuidad

Consultar también [snapshot_crm_sql_2026_11_25FIN.md](../snapshots/snapshot_crm_sql_2026_11_25FIN.md), `AGENTS.md` y la documentación vigente. El dump puede contener datos y no se incorporó al repositorio en esta tarea.
