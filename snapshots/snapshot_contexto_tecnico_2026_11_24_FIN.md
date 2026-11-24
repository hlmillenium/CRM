# Snapshot de Contexto Técnico CRM — 2026-11-24 FIN

## Objetivo

Actualizar el contexto documental de CRM, consolidar el estado del login después de la primera implementación comprobable, registrar preguntas y sugerencias, y dejar una guía segura para retomar el trabajo. Esta actualización documental no modifica código ni archivos protegidos.

## Arquitectura y estructura actuales

- Proyecto Laravel de CRM Servicio: `home/crm/releases/0.0.2/`.
- Release activo local: `home/crm/current`, una junction Windows que apunta a `home/crm/releases/0.0.2/`.
- Código legado: `home/crm/legacy/src/`.
- Árbol fuente futuro de módulos: `home/crm/app/Modules/`.
- Configuración y almacenamiento compartidos: `home/crm/shared/`.
- Entrada web y assets: `home/public_html/crm/`; la raíz `home/public_html/` puede servir otros usos.
- El front controller resuelve Composer/Laravel por `home/crm/current/`. `bootstrap/app.php` usa `home/public_html/crm/` como public path y allí está el manifiesto Vite.
- El symlink de producción, DocumentRoot, reglas de reescritura y permisos de hosting no se verificaron ni cambiaron.

## Estado actual del login

- Laravel autentica contra `SYS_USERS`, aplica permisos normalizados, auditoría, bloqueo escalonado, selección de sucursal y cambio obligatorio de contraseña según las reglas vigentes.
- La vista del login permite mostrar/ocultar contraseña y deshabilita el envío mientras procesa la autenticación.
- La ejecución focalizada valida autenticación, usuario deshabilitado, bloqueo, reautenticación privilegiada, permisos, sucursales, vista global, auditoría y tareas de notificación.
- No hay aceptación manual en navegador registrada para esta entrega. La suite integral y otros módulos siguen pendientes.

## Archivos modificados

### Documentación actualizada en esta tarea

- Directivas y agentes: `AGENTS.md`; `agents/agente_codigo_tests.md`; `agents/agente_ejecutor_qa.md`; `agents/agente_programador_php_laravel.md`; `agents/desarrollo_notas_importantes.md`; `agents/protocolo_aprobacion_agentes.md`.
- Skills y especificaciones: `skills/crm-installer/SKILL.md`; `skills/crm-tests-etapa/SKILL.md`; `specs/spec_pruebas_crm_servicio.md`.
- Documentación de proyecto: `docs/crm_service_manual_proyecto.md`; `docs/manual_configuracion_comun.md`; `docs/manual_instalacion.md`; `docs/manual_mantenimiento.md`; `docs/manual_proyecto.md`; `docs/plan_reorganizacion_directorios.md`.
- Estado de desarrollo: `dev_state/manuals/diccionario_terminos.md`; `dev_state/manuals/notas_de_desarrollo.md`; `dev_state/manuals/roles.md`; `dev_state/questions/2026-11-24-preguntas-pendientes.md`; `dev_state/improvements/2026-11-24-mejoras-y-sugerencias.md`.
- Releases y pruebas: `home/crm/releases/0.0.1/readme.md`; `home/crm/releases/0.0.2/readme.md`; `home/crm/releases/0.0.2/tests/README.md`.
- Snapshot: `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`.

### Archivos de implementación de la tarea de login anterior del 2026-11-24

- `home/public_html/crm/index.php`: carga el release por `home/crm/current/`.
- `home/crm/releases/0.0.2/bootstrap/app.php`: configura `home/public_html/crm/` como raíz pública de Laravel.
- `home/crm/releases/0.0.2/resources/views/livewire/auth/login.blade.php`: control local para mostrar/ocultar contraseña y estado de envío.

Git puede mostrar también `home/crm/current/readme.md` y `home/crm/current/tests/README.md`; son rutas que atraviesan la junction y corresponden a los README del release 0.0.2, no a copias independientes.

## Decisiones y problemas

- En Windows se usa junction local porque crear symlink simbólico requirió privilegios de administrador. Producción requiere configurar el symlink que soporte el hosting.
- La primera ejecución Livewire dio HTTP 500 porque Vite buscaba el manifiesto bajo `home/crm/public_html/crm`. Se corrigió el public path para usar `home/public_html/crm/`.
- Una ejecución combinada inicial falló en un caso de vista consolidada; el caso aislado pasó y la ejecución combinada repetida pasó completa.
- Al comienzo de esta actualización documental, `git status` ya mostraba `M database/computacioncom_crm.sql`. No se abrió, editó ni revirtió; queda señalado como cambio preexistente al trabajo documental.

## Pruebas realizadas

- `php artisan test tests/unit/authentication_service_test.php tests/livewire/access_session_flows_test.php`: **14 tests aprobados, 214 assertions** en la base aislada `crm_service_test`.
- Caso global aislado: **1 test aprobado, 26 assertions**.
- `php -l bootstrap/app.php` y `php -l app/Livewire/Auth/Login.php`: sin errores de sintaxis.
- Se verificó que la junction apunta al release 0.0.2, que `artisan` y `version.json` responden por `current`, y que el manifiesto Vite está en `home/public_html/crm/build/manifest.json`.
- No se ejecutó la suite integral, readiness de integración, SMTP, migraciones, SQL ni pruebas de producción.

## Pendientes

- Probar manualmente el login desde el navegador en un entorno cuya conexión esté confirmada como base de pruebas.
- Ejecutar las suites restantes y readiness solo con `CRM_INTEGRATION_DATABASE=1` explícito y la base aislada verificada.
- Completar la revisión visual/accesible del formulario y los recorridos de usuario.
- Verificar configuración del hosting antes de preparar un despliegue.
- Resolver las preguntas registradas en `dev_state/questions/2026-11-24-preguntas-pendientes.md`.

## Próximo paso

Abrir el login desde el entorno local de prueba, confirmar primero que usa la base aislada y recorrer credenciales válidas/inválidas, bloqueo, cambio obligatorio y selección de sucursal. Registrar observaciones de la interfaz y corregirlas en una tarea autorizada.

## Restricciones y autorizaciones

- Para esta tarea se autorizó actualizar documentación, preguntas, mejoras y snapshot; se indicó expresamente no modificar código ni archivos protegidos.
- Esta actualización no editó código, dependencias, `.env`, credenciales, SQL ni configuración del hosting.
- No modificar `database/computacioncom_crm.sql` sin autorización específica. Su estado modificado ya estaba visible al inicio de esta tarea.
- No se ejecutaron migraciones ni acciones remotas/de producción; no se hizo stage ni commit.