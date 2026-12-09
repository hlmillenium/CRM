# Especificación de índices y borradores de CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> Estado: reglas documentales incorporadas desde las propuestas externas `cambios2.sql` y `cambios3.sql` el 2026-10-30. No autoriza ejecutar DDL, modificar el dump protegido ni crear tablas en la base.

## Índices de autenticación y RBAC

Las propuestas de índices para `SYS_USERS`, `GLO_BRANCHES` y las tablas de recuperación son optimizaciones sujetas a revisión. Antes de considerar un índice aplicable se debe:

1. Restaurar el dump en una copia de desarrollo.
2. Comparar índices existentes por nombre, columnas y orden.
3. Verificar la collation y la comparación case-insensitive de `SYS_USERS.LOGIN_ID`.
4. Ejecutar únicamente el bloque correspondiente al motor instalado.
5. Registrar los índices realmente creados y conservar una reversión condicionada.

No se debe usar `IF NOT EXISTS`, porque puede ocultar que el esquema instalado no coincide con el esperado. Un índice no concede permisos, no reemplaza una validación RBAC y no reemplaza la comprobación transaccional de la sucursal principal.

Los nombres propuestos en `cambios2.sql` son referencias de diseño y deben compararse con el esquema real antes de reutilizarse:

- `idx_sys_users_login_disabled`;
- `idx_sys_users_branch_disabled`;
- `idx_GLO_BRANCHES_crm_disabled_hq`;
- `idx_sys_recovery_codes_set_used`;
- `idx_sys_recovery_sets_status_created`.

## Sesiones y borradores

`SYS_SESSIONS` es almacenamiento técnico del driver de sesión Laravel. Su payload no debe utilizarse como almacenamiento permanente de negocio.

`SYS_DRAFTS` debe cumplir estas reglas de aplicación:

- `DRAFT_DATA` contiene JSON validado por el servicio Laravel;
- `DRAFT_VERSION` se utiliza para concurrencia optimista;
- `BRANCH_ID` debe ser una sucursal real cuando el borrador es de sucursal;
- `BRANCH_ID NULL` solo se admite para borradores explícitamente globales;
- `BRANCH_ID = 0` nunca se persiste;
- antes de leer, actualizar, confirmar o descartar se validan `USERS_ID`, sucursal, `ROLE`, `SCOPE` y `TABLES`;
- al confirmar, la operación definitiva y el cambio a `COMMITTED` se realizan dentro de la misma transacción;
- cancelación, vencimiento y limpieza deben conservar la auditoría requerida;
- la limpieza de borradores vencidos es independiente de la purga global de CRM.

## Reglas referenciales

Las propuestas externas que incluyen `ON DELETE SET NULL` u `ON UPDATE CASCADE` no forman parte de esta especificación. La política vigente de CRM Servicio continúa siendo `RESTRICT` o `NO ACTION` equivalente, sin cascadas ni `SET NULL`.

## Actualización de contexto — 2026-11-12

- `SYS_DISABLED_BEHAVIOR` es una tabla de metadatos de comportamiento y no sustituye RBAC, claves foráneas ni validaciones de aplicación.
- Sus índices deben verificarse contra el esquema real antes de cualquier propuesta adicional de DDL.
