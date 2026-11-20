# Snapshot de Contexto Técnico — CRM

**Fecha:** 2026-10-27  
**Alcance:** CRM Servicio  
**Estado:** decisiones pendientes revisadas; dump actualizado; no se ejecutaron cambios directos en la base.

## Decisiones confirmadas

### Contraseñas

- Longitud mínima: 12 caracteres.
- Longitud máxima: 128 caracteres.
- Debe contener al menos una mayúscula, una minúscula, un número y un carácter especial.
- No se permiten espacios.
- Una contraseña nueva debe ser distinta de la anterior.
- Las contraseñas se almacenan únicamente mediante `password_hash()` y se validan con `password_verify()`.

### Recuperación de administradores globales

- Durante la instalación se generan 10 códigos aleatorios de recuperación.
- Los códigos originales se muestran una sola vez y se almacenan únicamente como hashes.
- Cada código es de un solo uso.
- Generar un nuevo conjunto invalida completamente el anterior y requiere confirmación de ambos `GLOBAL_ADMIN`.
- La recuperación se inicia desde una opción específica de la pantalla de login: `Recuperación de administradores`.
- Después de recuperar el acceso se exige una nueva contraseña, se incrementa `SESSION_VERSION`, se invalidan las sesiones anteriores y se conserva el mínimo de dos `GLOBAL_ADMIN` habilitados.

### Inventario y movimientos

- No existen movimientos históricos en la base que requieran migración.
- No se creará ningún usuario técnico de migración.
- Los movimientos nuevos deben utilizar `MOV_REQUEST_ID` UUID v4 único y `USERS_ID` obligatorio.
- `REFERENCE_TYPE` utilizará valores controlados como `PURCHASE`, `SALE`, `REPAIR`, `ADJUSTMENT` y `TRANSFER`.
- `REFERENCE_ID` almacenará el identificador de la operación relacionada.

### `SESSION_VERSION`

- Es `BIGINT UNSIGNED` y nunca utiliza el valor `0`.
- Se incrementa mediante operación SQL atómica ante cambios de seguridad.
- La sesión se invalida si su versión difiere de la almacenada en la base.
- Al llegar o superar el 90% del máximo, el contador se reinicia transparentemente a `1` durante un login válido y se actualiza en la base.
- La explicación funcional en castellano fue agregada a `docs/crm_service_manual_proyecto.md`.

## Estado del dump SQL

- `database/computacioncom_crm.sql` representa el backup de la base real.
- El dump actualizado incluye la FK `fk_service_svc_parts_order` desde `SERVICE_SVC_PARTS.ORDER_ID` hacia `SERVICE_SVC_ORDERS.ORDER_ID`.
- El dump actualizado conserva un único índice `UNIQUE` sobre `GLO_STK_ITEMS_MOV.MOV_REQUEST_ID` y ya no contiene `uq_GLO_STK_ITEMS_MOV_request`.
- `database/cambios.sql` queda como registro histórico y no debe ejecutarse.
- No se ejecutó SQL desde el agente ni se modificó la base real.

## Autorización para cambios SQL

Cualquier modificación futura de `database/computacioncom_crm.sql` requiere:

1. mostrar el diff completo;
2. recibir exactamente `ACTUALIZAR SQL`;
3. aplicar el cambio únicamente después de esa autorización.

## Próximo paso

Preparar la primera tarea de implementación del Backlog de CRM Servicio, respetando las directivas de `AGENTS.md`, la arquitectura modular, PDO con consultas preparadas, CSRF, XSS, sesiones seguras, RBAC, auditoría y separación por sucursal.
