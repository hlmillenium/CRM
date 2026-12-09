# Preguntas pendientes de actualización — 2026-10-20

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Código pendiente y autorización

1. ¿Se autoriza actualizar `src/` para reemplazar las referencias de implementación `BCH_ENTITY` por `BCH_CRM` en `src/index.php`, `src/libs/auth.php`, `src/modules/sys/branches/change_entity.php` y `src/modules/sys/users/users.php`?
2. ¿Se debe conservar el nombre de sesión `$_SESSION['BCH_ENTITY']` por compatibilidad temporal o reemplazarlo por `$_SESSION['BCH_CRM']` en la misma tarea?
3. ¿Se autoriza revisar y actualizar las dependencias de código asociadas a la selección de CRM, validación de sucursal y cambio de entidad, sin incorporar lógica de CRM Ventas al alcance actual?

## SQL pendiente y autorización

4. El dump de trabajo ya define `GLO_BRANCHES.BCH_CRM`, pero los triggers `trg_GLO_BRANCHES_hq_insert` y `trg_GLO_BRANCHES_hq_update` todavía consultan `BCH_ENTITY`. ¿Se autoriza aplicar al dump el reemplazo por `BCH_CRM` y actualizar los mensajes de error de “entidad” a “CRM”?
5. ¿La unicidad de HQ debe aplicar a cada valor de `BCH_CRM` o exclusivamente a `BCH_CRM = 2` para CRM Servicio?
6. ¿Se autoriza comparar el esquema instalado con el dump protegido, incluyendo tipos, índices, triggers y columnas `BCH_CRM`, antes de preparar un diff SQL final?

## Evolución tecnológica

7. ¿Se aprueba iniciar únicamente un piloto aislado y reversible de Laravel + Blade + Livewire + Alpine.js cuando se cumplan los criterios documentados, sin migrar todo CRM Servicio?
8. ¿Qué módulo se considera candidato para el piloto, siempre que no altere autenticación, backups ni operaciones críticas?

## Estado de verificación

- No se modificó `src/` en esta actualización.
- No se modificó `database/computacioncom_crm.sql`.
- Las referencias pendientes de `BCH_ENTITY` en código y SQL requieren autorización específica antes de corregirse.
