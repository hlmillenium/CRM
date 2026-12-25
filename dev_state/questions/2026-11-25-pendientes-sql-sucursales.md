# CRM — Pendientes de SQL, sucursales y divisiones

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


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
5. **Nombre de sucursales:** ¿Está instalada `GLO_BRANCHES` o se conserva el nombre anterior de la tabla de sucursales? Revisar claves, código, RBAC y pruebas antes de proponer cambios.
6. **SQL y dump:** ¿Cuáles son las sentencias exactas todavía faltantes frente a `computacioncom_crm (1)(1).sql`? Comparar columnas, tipos, índices, claves existentes, duplicados y datos; no asumir que el resultado de una revisión anterior sigue vigente.
7. **Validación:** ¿Cómo ejecutar la validación en MariaDB 10.6 aislada, con recuperación ante ejecución parcial de DDL y registro de resultados?
8. **Stock:** mantener las preguntas existentes en [2026-11-20-pendientes-stock.md](2026-11-20-pendientes-stock.md), incluyendo saldos, precios, reservas, migración y depósitos.
9. **Clientes compartidos por sucursal:** el diseño propuesto está en [diseno_clientes_por_sucursal.md](../manuals/diseno_clientes_por_sucursal.md). Requiere definir nombres finales de `BCH_DEF_CONTACTS`/`BCH_DEF_CONTACTS_MODE`, política de edición, sucursal de referencia inicial y autorización SQL para agregar los campos.

## Dump de referencia

El usuario indicó que el dump más completo es `computacioncom_crm (1)(1).sql`, generado el 25-11-2026 a las 19:12:19, de 600449 bytes, SHA-256 `afc03cb44e95b6d06f135848f053c6a93210876dbc73585209a0cb4933b7540a`. El archivo original está disponible en la biblioteca del usuario (ID `libfile_468d8797055c8191bad33bbb266cf278`); contiene datos y no se ha subido al repositorio. El SQL de antecedente basado en dump 2 se retiró de la rama principal por indicación del usuario.

La revisión histórica informó siete campos de sucursal aún anulables y trece relaciones pendientes de moneda/contactos; estos números deben verificarse de nuevo y no prueban el estado de la base instalada.

## Continuidad

Consultar también [snapshot_crm_sql_2026_11_25FIN.md](../snapshots/snapshot_crm_sql_2026_11_25FIN.md), `AGENTS.md` y la documentación vigente. El dump puede contener datos y no se incorporó al repositorio en esta tarea.
