# Pendientes derivados de cambios2.sql a cambios5.sql

Fecha: 2026-10-30  
Alcance: CRM Servicio

Estos archivos externos fueron leídos como propuestas documentales y SQL. No autorizan ejecución, migraciones ni modificación de `database/computacioncom_crm.sql`.

## Reglas incorporadas

Se incorporaron a los documentos vigentes las siguientes reglas no conflictivas:

- validar índices existentes por nombre, columnas y orden antes de crear otros;
- no usar `IF NOT EXISTS` para ocultar diferencias de esquema;
- comprobar la comparación case-insensitive de `LOGIN_ID`;
- probar primero sobre una copia de desarrollo;
- registrar los nombres de índices creados y conservar una reversión condicionada;
- tratar `SYS_SESSIONS` como almacenamiento técnico;
- validar `SYS_DRAFTS.DRAFT_DATA` como JSON;
- usar `DRAFT_VERSION` para concurrencia optimista;
- no persistir `BRANCH_ID = 0`;
- separar la limpieza de borradores de la purga global.

## Conflictos no adoptados

`cambios3.sql` propone `ON DELETE SET NULL` y `ON UPDATE CASCADE` para relaciones de sesiones y borradores. Esa propuesta contradice la política aprobada de CRM Servicio, que exige `RESTRICT` o `NO ACTION` equivalente. No se incorpora como directiva.

`cambios4.sql` y `cambios5.sql` indican que `SYS_CONFIG.CONTENT` es `VARCHAR(256)`. La base real verificada el 2026-10-30 informa `TEXT` con longitud máxima de 65535 caracteres. Por lo tanto, no se incorpora una ampliación de capacidad basada en esa premisa.

Las directivas de `PALETTE_BLUE`, `PALETTE_USER_CHANGE` y los recursos visuales ya estaban documentadas en `AGENTS.md`, `skills/crm-installer/SKILL.md` y la documentación vigente. No se duplican desde los archivos externos.

## Decisiones SQL pendientes

- Comparar los índices propuestos con los índices reales de la base de desarrollo.
- Confirmar si cada índice aporta una mejora medible antes de preparar DDL.
- Revisar las relaciones de `SYS_SESSIONS` y `SYS_DRAFTS` con la política `RESTRICT` vigente.
- Mostrar el SQL completo y obtener `ACTUALIZAR SQL` antes de cualquier ejecución autorizada.

