# Snapshot de Contexto Técnico: estado actual de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


**Fecha:** 2026-10-14  
**Proyecto:** CRM Servicio  
**Versión oficial:** 0.0.1  
**Estado del snapshot:** cierre documental de contexto

## Objetivo

Conservar el estado técnico y documental de CRM al finalizar la reorganización de manuales y la revisión de preguntas y mejoras pendientes. Este snapshot permite retomar el trabajo sin perder el alcance, las decisiones ni las restricciones vigentes.

## Estado actual

- El desarrollo activo continúa limitado a `CRM Servicio`.
- `CRM Ventas` permanece fuera del alcance de implementación. Se creó únicamente su marco documental futuro.
- La separación documental distingue manuales específicos por producto y documentación común.
- `SYS_USERS.BRANCH_ID` se conserva como sucursal predeterminada del usuario.
- `PRIVILEGES.BRANCH_IDS` continúa siendo la fuente de autorización de sucursales.
- `$_SESSION['BRANCH_ID']` contiene la sucursal o vista consolidada elegida para la sesión.
- `BRANCH_ID = 0` solo representa la vista consolidada en sesión y no debe persistirse en columnas de sucursal real.
- La definición del campo de zona horaria por sucursal está pendiente de autorización SQL. La propuesta documentada es `GLO_BRANCHES.BCH_TIMEZONE VARCHAR(64)` con identificadores IANA.
- El último commit confirmado es `76e40f2` (`Documentar directivas y notas de desarrollo`).
- Existen cambios documentales posteriores sin commit.

## Archivos modificados o creados en el estado actual

### Cambios sin commit

- `agents/desarrollo_notas_importantes.md`
- `docs/manual_proyecto.md`
- `docs/crm_service_manual_proyecto.md` (nuevo)
- `docs/crm_ventas_manual_proyecto.md` (nuevo)
- `docs/manual_configuracion_comun.md` (nuevo)
- `skills/crm-installer/SKILL.md`
- `skills/crm-backup-purge/SKILL.md`
- `specs/spec_roles_rbac.md`
- `specs/spec_rutina_instalacion.md`

### Cambios confirmados en el commit anterior

- `AGENTS.md`
- `dev_state/manuals/notas_de_desarrollo.md`

## Decisiones confirmadas

- `CRM Servicio` y `CRM Ventas` deben tener manuales de proyecto separados.
- Las capacidades comunes, especialmente el menú `CONFIGURACIÓN`, deben documentarse una sola vez en `docs/manual_configuracion_comun.md`.
- `docs/manual_proyecto.md` funciona como índice documental.
- El contenido específico anterior del manual general fue conservado en `docs/crm_service_manual_proyecto.md`.
- `docs/crm_ventas_manual_proyecto.md` describe un marco futuro y no autoriza desarrollar Ventas.
- `SYS_USERS.BRANCH_ID` no se elimina; `USER_BRANCHS` es el campo legado que deberá migrarse antes de una eventual eliminación.
- La vista global usa `BRANCH_ID = 0` únicamente en la sesión.
- Las preguntas SQL se registran en `dev_state/questions/` y las mejoras en `dev_state/improvements/`.
- La modificación del dump requiere mostrar el diff completo y recibir la autorización exacta `ACTUALIZAR SQL`.

## Problemas y riesgos conocidos

- La implementación completa del instalador, migraciones y cambios de esquema sigue pendiente.
- `SERVICE_UACCESS` es utilizado por `crm_touch_access()`, pero no forma parte del esquema vigente revisado.
- Está pendiente definir cómo descifrará un administrador global los `PRIVILEGES` de usuarios de distintas sucursales.
- Está pendiente resolver el flujo inicial de login para roles globales.
- Debe definirse una ruta o controlador exclusivo para `BACKUP_OPERATOR`.
- Debe seleccionarse el primer flujo funcional de CRM Servicio.
- Permanecen pendientes las reglas `ON DELETE` y `ON UPDATE` de relaciones SQL no autorizadas.
- Faltan llamadas activas actualizadas de `sys_save_debug()` en todos los módulos.
- Falta definir la lista de proxies confiables y sus rangos IP.
- La zona horaria de `GLO_BRANCHES` requiere definición y autorización SQL.

## Pruebas y validaciones realizadas

- Se verificó que el repositorio no contiene cambios en `src/`, `database/` ni en los archivos protegidos.
- Se comprobó la existencia de los tres archivos de preguntas en `dev_state/questions/`.
- Se comprobó la existencia de los dos archivos de mejoras en `dev_state/improvements/`.
- Se validaron las referencias de los nuevos manuales desde `docs/`, `agents/`, `skills/` y `specs/`.
- `git diff --check` no informó errores de formato en los cambios rastreados.
- Se verificó que los nuevos documentos terminan correctamente en salto de línea.
- En la validación técnica previa, los archivos PHP pasaron `php -l` y no se ejecutaron consultas contra MySQL.
- No se ejecutaron pruebas funcionales ni cambios SQL durante esta actualización documental.

## Pendientes

Las preguntas activas están registradas en:

- `dev_state/questions/2026-10-09-pendientes-codigo-servicio.md`
- `dev_state/questions/preguntas_pendientes_instalador.md`
- `dev_state/questions/pregunta_zona_horaria_vista_global.md`

Las sugerencias están registradas en:

- `dev_state/improvements/2026-10-09-mejoras-trabajo-servicio.md`
- `dev_state/improvements/propuesta_actualizacion_agents.md` (propuesta histórica ya aplicada en `AGENTS.md`)

También queda pendiente confirmar, implementar y validar el siguiente flujo funcional de CRM Servicio después de resolver la base común de autorización y auditoría.

## Próximo paso recomendado

Resolver las preguntas de arquitectura que bloquean la implementación común, priorizando:

1. estrategia de claves para `PRIVILEGES` multi-sucursal;
2. `SERVICE_UACCESS` y la política de revalidación de sesión;
3. flujo de login global y ruta exclusiva de `BACKUP_OPERATOR`;
4. definición del primer módulo funcional de CRM Servicio;
5. definición documentada de `BCH_TIMEZONE` y posterior preparación del diff SQL, sin aplicarlo todavía.

Después de esas decisiones, actualizar las especificaciones correspondientes y preparar una entrega pequeña con pruebas automatizadas antes de implementar módulos funcionales.

## Restricciones y autorizaciones

- No implementar lógica de `CRM Ventas` sin autorización explícita adicional.
- No modificar `database/c8220_crm.sql` durante la pausa SQL.
- No modificar `src/config/manual_config.php` ni `src/config/credenciales_mysql.php`.
- Todo acceso SQL debe usar PDO y consultas preparadas.
- Toda modificación de SQL requiere diff completo y la autorización exacta `ACTUALIZAR SQL`.
- Toda modificación de `AGENTS.md` requiere la autorización exacta `CAMBIAR DIRECTIVAS`.
- No persistir `BRANCH_ID = 0` en tablas que requieran una sucursal real.
- No mostrar ni registrar secretos, claves AES, IV, contraseñas, tokens ni trazas sensibles.
- Los cambios documentales actuales todavía no están confirmados en un commit.

