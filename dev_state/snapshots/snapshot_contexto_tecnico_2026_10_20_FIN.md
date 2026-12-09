# Snapshot de Contexto Técnico — CRM — 2026-10-20

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Objetivo

Consolidar el estado de CRM Servicio después de actualizar las directivas y la documentación para utilizar `BCH_CRM`, registrar las pendientes de código y SQL, documentar la evaluación futura del stack Laravel + Blade + Livewire + Alpine.js y conservar una ruta segura de continuidad.

## Estado actual

- El alcance activo continúa limitado a CRM Servicio.
- CRM Ventas permanece fuera de alcance operativo.
- La documentación activa utiliza `GLO_BRANCHES.BCH_CRM`.
- `BCH_CRM = 1` corresponde a CRM Ventas y `BCH_CRM = 2` a CRM Servicio.
- La HQ de CRM Servicio se identifica mediante `BCH_CRM = 2` y `BCH_HQ = 1`.
- La autorización de usuarios continúa basada exclusivamente en el JSON cifrado de `SYS_USERS.PRIVILEGES`.
- `PRIVILEGES` debe contener `ROLE`, `SCOPE`, `BRANCH_IDS` y `TABLES`.
- `BRANCH_ID = 0` existe únicamente en sesión para la vista consolidada.
- La aplicación PHP existente continúa siendo la arquitectura operativa.
- Se registró un recordatorio para avisar cuando CRM Servicio esté preparado para un piloto controlado del nuevo stack.
- No se inició ninguna migración a Laravel, Blade, Livewire, Alpine.js o Tailwind CSS.

## Archivos modificados

- `AGENTS.md`
- `agents/desarrollo_notas_importantes.md`
- `dev_state/manuals/diccionario_terminos.md`
- `dev_state/manuals/notas_de_desarrollo.md`
- `dev_state/manuals/roles.md`
- `dev_state/questions/2026-10-15-pendientes-actualizacion.md`
- `docs/crm_service_manual_proyecto.md`
- `docs/crm_ventas_manual_proyecto.md`
- `docs/manual_configuracion_comun.md`
- `docs/manual_instalacion.md`
- `docs/manual_mantenimiento.md`
- `skills/crm-installer/SKILL.md`
- `specs/spec_roles_rbac.md`
- `specs/spec_rutina_instalacion.md`
- `dev_state/questions/2026-10-20-pendientes-actualizacion.md`
- `dev_state/improvements/2026-10-20-consistencia-y-evolucion-stack.md`
- `dev_state/snapshots/snapshot_contexto_tecnico_2026_10_20_FIN.md`

## Decisiones vigentes

- El nombre vigente del campo de CRM es `BCH_CRM`; no debe utilizarse `BCH_ENTITY` en documentación nueva ni en código nuevo.
- La autorización no utiliza identificadores de rol legados ni indicadores administrativos heredados.
- Laravel, Blade, Livewire y Alpine.js solo se evaluarán inicialmente mediante un piloto controlado, aislado y reversible.
- El nuevo stack no debe introducir una segunda fuente de roles o permisos.
- Alpine.js se limitará a comportamiento visual.
- Tailwind CSS se limitará a presentación.
- El usuario final no debería tener que instalar Composer o Node.js; los artefactos de producción se deberán construir previamente si el piloto se aprueba.

## Problemas y riesgos

- `src/` todavía contiene referencias de implementación a `BCH_ENTITY` y no fue modificado por la restricción expresa de no modificar código.
- El dump de trabajo define `GLO_BRANCHES.BCH_CRM`, pero sus triggers de HQ todavía consultan `BCH_ENTITY`.
- El SQL protegido presenta cambios de trabajo previos y no fue modificado en esta actualización.
- El esquema instalado puede diferir del dump de trabajo.
- Todavía no está definido si la unicidad de HQ debe aplicar a cada CRM o solo a CRM Servicio.
- La migración a Laravel/Livewire puede duplicar autenticación, autorización, sesiones, auditoría y despliegue si no se diseña un contrato común.

## Pruebas y validaciones realizadas

- Se revisaron referencias activas a `BCH_ENTITY`, `BCH_CRM`, `PRIVILEGES` y tecnologías del futuro stack.
- Se verificó que la documentación activa no conserva referencias a `BCH_ENTITY`.
- Se verificó la estructura actual de `SYS_USERS`: no existe un campo de rol independiente; el rol y permisos están en `PRIVILEGES`.
- Se verificó la definición de `GLO_BRANCHES` en el dump actual: utiliza `BCH_CRM`.
- Se confirmó que los triggers actuales del dump todavía usan `BCH_ENTITY`.
- Se verificó que no se modificó `src/` durante esta tarea.
- Se verificó que no se modificó `database/c8220_crm.sql` durante esta tarea.

## Pendientes

- Autorizar y actualizar `src/` para migrar referencias de `BCH_ENTITY` a `BCH_CRM`.
- Autorizar y aplicar el diff SQL de los triggers de HQ.
- Confirmar el alcance de unicidad de HQ.
- Comparar el esquema instalado con el dump protegido.
- Resolver las preguntas de `dev_state/questions/2026-10-20-pendientes-actualizacion.md`.
- Seleccionar un módulo candidato para el piloto Laravel + Blade + Livewire + Alpine.js.
- Definir pruebas de seguridad y reversión del piloto.

## Próximo paso

Resolver las preguntas pendientes. Luego, si se autoriza, preparar por separado el diff de código para `src/` y el diff SQL completo de los triggers, sin aplicarlos automáticamente. La evaluación del nuevo stack debe comenzar únicamente cuando se cumplan los criterios de piloto controlado.

## Restricciones y autorizaciones

- No modificar `src/config/manual_config.php`.
- No modificar `src/config/credenciales_mysql.php`.
- No modificar `database/c8220_crm.sql` sin mostrar el diff completo y recibir `ACTUALIZAR SQL`.
- No modificar `src/` sin autorización explícita para cambiar código.
- Modificar `AGENTS.md` requiere `CAMBIAR DIRECTIVAS`.
- No ejecutar cambios directos en la base instalada desde el repositorio.
- No exponer claves, IV, contraseñas, tokens, credenciales ni trazas sensibles.
