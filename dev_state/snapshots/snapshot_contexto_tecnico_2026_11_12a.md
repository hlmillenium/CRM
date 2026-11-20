# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12a

## Objetivo

Continuar el desarrollo de CRM Servicio como aplicación Laravel nueva sobre la base existente, conservando datos, identificadores y reglas de seguridad. La sesión consolidó decisiones funcionales de login, contraseñas, sucursales, vista consolidada, auditoría, errores, menú y plantilla corporativa.

## Estado actual

- El alcance activo es exclusivamente CRM Servicio. CRM Ventas permanece fuera de alcance.
- El desarrollo funcional continúa aislado en `src/laravel/` con Laravel 13, Livewire 4, Blade, Alpine integrado y Vite.
- La aplicación contiene una base inicial de autenticación sobre `SYS_USERS`, RBAC normalizado, usuarios, grupos, permisos, selección de sucursal y auditoría inicial.
- La plantilla corporativa persistente se utiliza únicamente después de login correcto, autorización efectiva y selección válida de sucursal o vista consolidada.
- Login, logout, errores y pantallas sin sesión válida utilizan una interfaz moderna independiente con `CRM SERVICIOS` e imagen del CRM.
- El dump actualizado contiene `SYS_DISABLED_BEHAVIOR` con 18 configuraciones iniciales. La aplicación todavía no aplica sus estados.
- La vista consolidada usa `BRANCH_ID = 0` solo en sesión y requiere una matriz explícita por módulo y tabla.

## Archivos modificados o agregados en esta actualización documental

- `AGENTS.md` recibió los bloques de decisiones y estado técnico del 2026-11-12, con autorización `CAMBIAR DIRECTIVAS`.
- Se actualizaron los agentes operativos y normativos de `agents/` con el nuevo contexto.
- Se actualizaron las skills CRM relevantes de `skills/`.
- Se actualizaron las especificaciones relevantes de `specs/`.
- Se actualizaron `docs/crm_service_manual_proyecto.md` y `docs/manual_mantenimiento.md`.
- Se actualizaron `dev_state/manuals/notas_de_desarrollo.md` y `dev_state/manuals/diccionario_terminos.md`.
- Se creó `dev_state/questions/2026-11-12-preguntas-pendientes-por-pantalla.md`.
- Se creó `dev_state/improvements/2026-11-12-mejoras-y-ideas.md`.
- Se creó este snapshot.

## Cambios preexistentes preservados

- `database/computacioncom_crm.sql` ya estaba modificado por el usuario y contiene tablas adelantadas, incluida `SYS_DISABLED_BEHAVIOR`.
- `specs/plantilla_corporativa.html` ya estaba presente como referencia visual.
- No se revirtieron ni reinterpretaron cambios preexistentes.

## Decisiones aceptadas

- Contraseñas de 12 a 128 caracteres, con complejidad obligatoria y sin reutilización de las últimas cinco cuando exista historial validado.
- Login con usuario y contraseña oculta, mensajes genéricos y códigos numéricos de cinco dígitos.
- Ausencia de sucursales activas: `Error 0002, indique este error al administrador del sistema`.
- Selección de sucursal posterior al login y sin cambio durante la misma sesión.
- Vista consolidada solo en sesión, con `BRANCH_ID = 0`, y matriz específica por tabla y módulo.
- `DENY` prevalece sobre `ALLOW`; lo no declarado queda denegado.
- Auditoría filtrada y exportable únicamente según rol, permisos y alcance.
- Cambio de IP invalida la sesión; el fallo de reautenticación pausa cuentas privilegiadas para revisión.
- `SYS_DISABLED_BEHAVIOR`: `0` autorización normal, `1` bloqueo para todos y `2` administración exclusiva de `GLOBAL_ADMIN`, con confirmación y auditoría.
- Plantilla corporativa solo para sesiones autenticadas; pantallas públicas y errores con interfaz moderna independiente.

## Problemas y limitaciones

- El flujo visual completo de login todavía no está implementado ni validado.
- La pausa por fallo de reautenticación, el historial de contraseñas y el catálogo completo de códigos requieren diseño técnico y pruebas.
- La matriz de visibilidad por tabla y módulo para la vista consolidada aún debe definirse.
- `SYS_DISABLED_BEHAVIOR` existe en el dump, pero aún no tiene integración funcional.
- Instalador, SMTP completo, backups, restauración, sesiones simultáneas, tareas de email y E2E continúan pendientes.
- Las decisiones SQL de nuevas estructuras requieren validación contra la copia de desarrollo y autorización específica.

## Pruebas realizadas

- Según el estado técnico previo, la suite general obtuvo 8 pruebas aprobadas y 1 omitida cuando no se define `CRM_INTEGRATION_DATABASE=1`.
- La suite de integración obtuvo 1 prueba aprobada y 7 assertions contra `crm_service_test`.
- Se verificó textualmente la presencia de `SYS_DISABLED_BEHAVIOR`, sus índices y 18 filas en el dump actualizado.
- Se revisó `specs/plantilla_corporativa.html` y se confirmó su estructura de barra superior, cabecera de tres renglones, contenido, pie y responsive hasta 900px.
- No se ejecutaron pruebas de código ni integración en esta actualización documental.

## Pendientes

- Resolver las preguntas de `dev_state/questions/2026-11-12-preguntas-pendientes-por-pantalla.md`.
- Preparar la matriz decisión → tabla → módulo → acción → rol → alcance → prueba.
- Implementar login moderno y selección de sucursal en una tarea separada.
- Implementar códigos numéricos seguros y su manual administrativo.
- Implementar y probar la política de cambio de IP y pausa privilegiada.
- Integrar `SYS_DISABLED_BEHAVIOR` después de validar esquema y autorización.
- Ampliar pruebas Feature, Security, Livewire e Integration.

## Próximo paso

Cerrar primero el catálogo de códigos numéricos, la política de reautenticación por cambio de IP y la matriz de visibilidad por tabla/módulo. Luego preparar una tarea separada para implementar el login visual y la selección de sucursal, con pruebas focalizadas y sin modificar el dump protegido.

## Restricciones y autorizaciones

- `CAMBIAR DIRECTIVAS` fue autorizado en esta sesión y se aplicó únicamente a la actualización documental de `AGENTS.md`.
- No se autorizó modificar código funcional de `src/`, dependencias, `vendor/`, credenciales, configuraciones protegidas ni ejecutar SQL.
- `database/computacioncom_crm.sql` permanece protegido para cambios automatizados; se conserva el estado actualizado manualmente por el usuario.
- No se ejecutaron `DROP`, `TRUNCATE`, `migrate:fresh`, migraciones ni reemplazos masivos.
- No se leyeron `temp/` ni archivos `*.md.bak`.
- Este snapshot documenta el estado y no autoriza por sí mismo la implementación de pendientes.
