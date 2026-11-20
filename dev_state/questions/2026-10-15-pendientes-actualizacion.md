# Preguntas pendientes de actualización — 2026-10-15

## Autorizaciones necesarias

1. La actualización de `AGENTS.md` con las últimas reglas de configuración, sucursales, tablas de valores y rollback fue autorizada y realizada; cualquier modificación futura requiere nuevamente la autorización exacta `CAMBIAR DIRECTIVAS`.
2. Para modificar o sincronizar `database/computacioncom_crm.sql` se requiere la autorización exacta `ACTUALIZAR SQL`. El dump permanece protegido y no fue modificado por esta tarea.

## Pendientes de implementación en código

- Revisar el instalador y los resolvers de configuración para separar `SYS_CONFIG` global de `GLO_BRANCH_CONFIG` por sucursal.
- Implementar la resolución de la HQ de CRM Servicio mediante `BCH_CRM = 2` y `BCH_HQ = 1`, sin usar `BRANCH_ID = 1` como regla.
- Impedir la eliminación física de sucursales; aplicar `BCH_DISABLED = 1` y limitar una sucursal deshabilitada a consultas y listados.
- Validar `BCH_ID` obligatorio y único desde backend y durante la instalación.
- Validar desde backend `CONTENT_TYPE` y el contenido de `GLO_TABLES` y `GLO_BRANCH_TABLES`, conforme a `specs/spec_configuration_tables_validation.md`.
- Implementar el registro de cada rollback en `SYS_ERRORLOG` después de revertir, usando una conexión o transacción independiente cuando sea necesario, y mostrar una notificación HTML segura.
- Revisar el flujo de configuración SMTP: transporte global; `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` por sucursal.
- Confirmar que la opción de poblar `GLO_BRANCH_TABLES` se ejecute desde configuración y no automáticamente al crear sucursales.

## Verificaciones pendientes

- Confirmar en la base instalada que la sucursal de CRM Servicio vigente tiene `BCH_CRM = 2` y `BCH_HQ = 1`.
- Comparar el esquema real con el dump protegido, especialmente `CONTENT_TYPE`, el tipo de `CONTENT`, `BCH_ID`, triggers y la separación de configuración.
- Ejecutar pruebas funcionales del backend una vez autorizada la modificación de código.

