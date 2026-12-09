# Snapshot de Contexto Técnico — CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha: 2026-10-30  
Proyecto: CRM Servicio  
Alcance: aplicación Laravel nueva sobre la base existente

## Objetivo

Implementar CRM Servicio sobre Laravel 13, Blade, Livewire 4 y Alpine.js, reutilizando las tablas existentes, integrando autenticación sobre `SYS_USERS`, autorización desde `PRIVILEGES`, sucursales mediante `GLO_BRANCHES` y configuración global/por sucursal sin incorporar CRM Ventas.

## Estado actual

- El trabajo se encuentra en fase de documentación, decisión y preparación.
- Laravel y Livewire están instalados en `src/laravel/` con `composer.lock`.
- Existe una base provisional de login, selección de sucursal, dashboard y contexto de CRM.
- La conexión de desarrollo a `computacioncom_crm` fue verificada anteriormente con PDO/mysqli sin ejecutar escrituras.
- `SYS_USERS` está sin usuarios en la base verificada; la sucursal HQ de CRM Servicio existe y la configuración criptográfica fue detectada.
- La tabla `GLO_STK_ITEMS_MOV` no tiene datos; no corresponde migrar movimientos históricos en el estado actual.
- Los recursos visuales existentes y aprobados son `company_logo.png`, `service_image.jpg`, `company_logo_seguro.jpg` y `service_image_seguro.jpg`.

## Archivos modificados en esta actualización

- `agents/desarrollo_notas_importantes.md`
- `skills/crm-installer/SKILL.md`
- `specs/spec_rutina_instalacion.md`
- `docs/manual_configuracion_comun.md`
- `dev_state/manuals/notas_de_desarrollo.md`
- `dev_state/questions/2026-10-30-pendientes-crm.md`
- `dev_state/questions/2026-10-30-preguntas-pendientes-por-pantalla.md`
- `dev_state/questions/2026-10-30-pendientes-autorizacion-agents-src.md`
- `dev_state/questions/2026-10-30-pendientes-imagen-corporativa.md`
- `dev_state/improvements/2026-10-30-mejoras-flujo-trabajo.md`
- `dev_state/snapshots/snapshot_contexto_tecnico_2026_10_30_FIN.md`
- `test/preguntas_pendientes_por_pantalla.md`

## Decisiones consolidadas

### Imagen corporativa y paletas

- La paleta válida se aplica inmediatamente después de guardarse.
- El logo operativo es `src/images/company_logo.png`.
- La imagen de servicio operativa es `src/images/service_image.jpg`.
- Los fallbacks son `src/images/company_logo_seguro.jpg` y `src/images/service_image_seguro.jpg`.
- Los archivos se cargan manualmente y se validan antes de reemplazar el anterior.
- Si fallan, se conserva el anterior y se explica ampliamente el motivo.
- Durante la instalación autoriza el instalador autenticado; posteriormente solo `GLOBAL_ADMIN`, con reautenticación y auditoría.
- `BRANCH_ADMIN` y usuarios comunes no reemplazan imágenes.
- No se validan automáticamente las imágenes en cada inicio.

### Base y seguridad

- La base objetivo es `computacioncom_crm`.
- `PRIVILEGES` es la fuente única de autorización.
- `BRANCH_ID = 0` existe solo en sesión para vista consolidada.
- Las FKs deben usar `RESTRICT` o `NO ACTION`, sin `CASCADE` ni `SET NULL`.
- Las relaciones de `cambios7.sql` y `cambios8.sql` requieren prevalidación, diff completo y autorización SQL.
- `AGENTS.md` requiere `CAMBIAR DIRECTIVAS` para cualquier modificación.

## Problemas y riesgos

- El login todavía no cubre todo el ciclo de seguridad: expiración, `SESSION_VERSION`, bloqueos, recuperación, auditoría completa y pruebas de concurrencia.
- La implementación de carga de imágenes aún no existe en `src/`.
- El dump y el esquema instalado pueden divergir; no se ha autorizado sincronizarlos.
- El directorio `src/images/` es una solución manual temporal y requiere controles de permisos del servidor.
- La lista de preguntas históricas contiene duplicados; el inventario canónico nuevo los organiza y excluye decisiones cerradas.
- Existen discrepancias de nomenclatura en diagnósticos referenciales, especialmente `SERVICE_STK_STMO` frente a `GLO_STK_ITEMS_MOV`/`GLO_STK_ITEMS_MAIN`.

## Pruebas realizadas

- Búsqueda documental de preguntas y decisiones pendientes.
- Verificación de existencia y formato de `company_logo_seguro.jpg`: JPEG válido de 2624×400.
- Verificación de existencia y formato de `service_image_seguro.jpg`: JPEG válido de 1376×768.
- Verificación previa de `company_logo.png`: PNG válido de 1536×240.
- `git diff --check` sobre los archivos documentales modificados.
- Verificación de que el listado canónico y la copia de `test/` sean idénticos.
- No se ejecutó SQL ni se realizaron escrituras en la base.

## Pendientes

- Resolver las preguntas del inventario canónico y por pantalla.
- Definir permisos exactos de filesystem para `src/images/`.
- Implementar en `src/` el flujo de login completo y el flujo autorizado de imágenes.
- Completar pruebas de autenticación, RBAC, sucursales, sesiones, auditoría, responsive, SMTP y reversión.
- Comparar formalmente el esquema instalado con el dump protegido.
- Obtener `CAMBIAR DIRECTIVAS` antes de actualizar `AGENTS.md`.
- Obtener `ACTUALIZAR SQL` antes de cualquier cambio de esquema o dump.

## Próximo paso

Trabajar una pregunta por vez desde `dev_state/questions/2026-10-30-preguntas-pendientes-por-pantalla.md`, comenzando por login y seguridad. Después de cerrar decisiones, preparar una tarea separada de implementación en `src/` con pruebas específicas.

## Restricciones y autorizaciones

- No modificar `AGENTS.md` sin escribir exactamente `CAMBIAR DIRECTIVAS`.
- No modificar `database/computacioncom_crm.sql` ni ejecutar DDL sin mostrar el diff completo y recibir exactamente `ACTUALIZAR SQL`.
- `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- CRM Ventas está fuera de alcance.
- No se modificó código en esta actualización porque el usuario solicitó no modificarlo.
- Las credenciales, claves, IV, tokens y secretos no se incluyen en este snapshot.
