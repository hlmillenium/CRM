# Snapshot de Contexto Técnico — CRM — 2026-10-15

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


## Objetivo

Consolidar el estado de `CRM Servicio` al cierre de la sesión, actualizar la documentación no protegida, registrar preguntas y mejoras, y dejar explícitos los límites para continuar el desarrollo sin perder decisiones de negocio.

## Estado actual

- El alcance activo es únicamente `CRM Servicio`; `CRM Ventas` permanece fuera de alcance.
- Las reglas confirmadas fueron reflejadas en documentación, especificaciones, skills y manuales no protegidos.
- La implementación y ejecución de cambios SQL siguen pausadas.
- El código de `src/` no fue modificado en esta tarea.
- `AGENTS.md` y `database/c8220_crm.sql` ya tenían cambios de trabajo previos y fueron preservados; no se sobrescribieron.

## Archivos modificados en esta tarea

- `agents/desarrollo_notas_importantes.md`
- `agents/backup_verification.md`
- `skills/crm-installer/SKILL.md`
- `skills/crm-backup-purge/SKILL.md`
- `docs/manual_configuracion_comun.md`
- `docs/crm_service_manual_proyecto.md`
- `docs/manual_instalacion.md`
- `docs/manual_mantenimiento.md`
- `specs/spec_rutina_instalacion.md`
- `specs/spec_errorlog_email_smtp_installer.md`
- `specs/spec_roles_rbac.md`
- `dev_state/manuals/notas_de_desarrollo.md`
- `dev_state/manuals/diccionario_terminos.md`
- `dev_state/questions/preguntas_pendientes_instalador.md`
- `dev_state/questions/2026-10-15-pendientes-actualizacion.md`
- `dev_state/improvements/2026-10-15-configuracion-sucursales-y-validacion.md`

## Decisiones vigentes

- La HQ de CRM Servicio se identifica con `GLO_BRANCHES.BCH_ENTITY = 2` y `BCH_HQ = 1`; solo puede existir una HQ por entidad. `BRANCH_ID = 1` no es la regla de HQ.
- No se eliminan físicamente sucursales. Se usa `BCH_DISABLED = 1`; una sucursal deshabilitada solo permite consultas y listados.
- `BCH_ID` es obligatorio y único.
- `SYS_CONFIG` es global. `GLO_BRANCH_CONFIG` depende de sucursal y usa unicidad `(CONFIG_ID, BRANCH_ID)` más índice `(BRANCH_ID, CONFIG_ID)`.
- La clave AES-256 y el IV son globales y compartidos por las sucursales.
- La configuración SMTP es global, excepto `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME`, que dependen de sucursal.
- `GLO_TABLES` contiene valores globales; `GLO_BRANCH_TABLES` contiene valores por sucursal. La unicidad de esta última usa `TABLE_ID`, `TABLE_NAME` y `BRANCH_ID`.
- `CONTENT_TYPE` es obligatorio en ambas tablas y el backend debe validar su correspondencia con `CONTENT`.
- Todo rollback debe registrarse en `SYS_ERRORLOG` luego de revertirse y notificarse al usuario mediante HTML seguro.

## Problemas y riesgos

- El esquema real y el dump pueden no estar completamente sincronizados después de cambios aplicados manualmente por el usuario.
- El intento de imponer unicidad de HQ mediante columna generada falló con MariaDB `#1901`; la solución aprobada utiliza triggers y fue probada con errores controlados `#1644` para insertar o actualizar una segunda HQ.
- Permanecen referencias de diseño que requieren migración coordinada de instalador, configuración, autenticación, sucursales, auditoría y validaciones.

## Pruebas realizadas

- Se revisó el estado del repositorio y se preservaron las modificaciones existentes.
- Se verificó que el intento con columna generada para `BCH_HQ_ENTITY` no era compatible con el motor usado.
- Se probó el trigger de inserción de una segunda HQ y el trigger de actualización a HQ; ambos rechazaron la operación con el mensaje seguro esperado.
- Se ejecutó revisión textual de documentación para localizar referencias a SMTP por sucursal, `LAST_BACKUP_DATE`, HQ, configuración y rollback.
- Se validó sintácticamente el parche documental mediante aplicación controlada de cambios; falta la revisión final del diff del repositorio.

## Pendientes

- Obtener `CAMBIAR DIRECTIVAS` antes de modificar nuevamente `AGENTS.md`.
- Obtener `ACTUALIZAR SQL` antes de modificar o sincronizar el dump protegido.
- Implementar las adaptaciones pendientes en `src/` y sus dependencias, con autorización explícita.
- Confirmar el esquema real y el estado de `CONTENT_TYPE`, `CONTENT`, índices y triggers.
- Resolver las preguntas registradas en `dev_state/questions/2026-10-15-pendientes-actualizacion.md`.

## Próximo paso

Revisar y aprobar las preguntas pendientes. Luego, si se autoriza, actualizar directivas con `CAMBIAR DIRECTIVAS`; posteriormente planificar una tarea separada para código y una sincronización SQL autorizada.

## Restricciones y autorizaciones

- No modificar `src/config/manual_config.php`, `src/config/credenciales_mysql.php` ni `database/c8220_crm.sql` sin autorización específica.
- No modificar código durante esta sesión: la solicitud actual ordenó documentar y solicitar autorización.
- No ejecutar cambios directos en la base instalada desde el repositorio.
- No exponer claves, IV, contraseñas, tokens, credenciales, trazas SQL ni datos sensibles.
- La autorización exacta requerida para directivas es `CAMBIAR DIRECTIVAS`; para el dump SQL es `ACTUALIZAR SQL`.

