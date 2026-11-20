# Snapshot de Contexto Técnico — 2026-10-28 FIN

## Objetivo

Desarrollar CRM Servicio como una aplicación nueva sobre Laravel 13, Blade, Livewire 4 y Alpine.js, conservando la base de datos y los datos existentes, con seguridad, RBAC desde `SYS_USERS.PRIVILEGES`, control por sucursal y una imagen corporativa configurable.

## Estado actual

- El espacio Laravel aislado continúa en `src/laravel/`.
- Laravel 13.39.0 y Livewire 4.4.8 están instalados; `composer.lock` y `vendor/` existen.
- El login funcional, la selección de sucursal, las sesiones seguras, la auditoría y la integración contra la base real continúan pendientes.
- CRM Ventas permanece fuera del alcance de implementación.
- La plantilla corporativa se aplicará a toda página HTML, incluidos listados, formularios y errores. Las páginas de impresión y PDF tendrán diseño propio.
- El logo y la imagen de servicio se resolverán desde `SYS_CONFIG` mediante `COMPANY_________LOGO` y `SERVICE________IMAGE`.
- `PALETTE_BLUE` es la paleta predeterminada. También están aprobadas `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE` y `PALETTE_ORANGE_MODERN`.
- `PALETTE_USER_CHANGE` inicia en `0`; solo `GLOBAL_ADMIN` puede modificar esa política.
- La ampliación de `SYS_CONFIG.CONTENT` fue confirmada por el usuario.

## Archivos modificados

- `AGENTS.md`.
- `agents/desarrollo_notas_importantes.md`.
- `skills/crm-installer/SKILL.md`.
- `skills/crm-backup-purge/SKILL.md`.
- `specs/spec_roles_rbac.md`.
- `specs/spec_rutina_instalacion.md`.
- `specs/spec_errorlog_email_smtp_installer.md`.
- `specs/spec_backup_verification.md`.
- `docs/manual_configuracion_comun.md`.
- `docs/manual_instalacion.md`.
- `docs/manual_mantenimiento.md`.
- `docs/crm_service_manual_proyecto.md`.
- `docs/manual_proyecto.md`.
- `dev_state/manuals/notas_de_desarrollo.md`.
- `dev_state/manuals/roles.md`.
- `dev_state/manuals/diccionario_terminos.md`.

## Archivos creados

- `dev_state/questions/2026-10-28-pendientes-estado-actual.md`.
- `dev_state/improvements/2026-10-28-mejoras-paletas-y-trabajo.md`.
- Los ejemplos HTML de paletas en `dev_state/improvements/`.
- Este snapshot.

## Decisiones

- Toda salida HTML usa la plantilla corporativa salvo impresión específica.
- `PALETTE_BLUE` es la paleta corporativa inicial.
- Los textos principales y sobre fondos claros usan `#000000`.
- Los recursos visuales son configuración global y no dependen de sucursal.
- `PALETTE_USER_CHANGE = 0` impide que usuarios comunes cambien la paleta.
- Solo `GLOBAL_ADMIN` puede modificar la política de cambio.
- Las propuestas SQL no se aplican automáticamente.

## Problemas y riesgos

- No se probó todavía el login contra el esquema real.
- `SYS_SESSIONS` y `SYS_DRAFTS` siguen pendientes de autorización y validación.
- Falta confirmar clave e IV globales para descifrar `PRIVILEGES`.
- Falta definir la persistencia individual si se habilita `PALETTE_USER_CHANGE = 1`.
- Persisten decisiones abiertas de contraseñas, recuperación, sucursales, stock histórico, zona horaria, proxies y reglas de claves foráneas.
- Los recursos visuales requieren validación de MIME, tamaño, dimensiones y contenido.

## Pruebas realizadas

- Se verificó el inventario documental del repositorio.
- Se confirmó la existencia de los seis ejemplos HTML de paletas alternativas y del ejemplo de paleta cálida.
- Se revisaron las preguntas pendientes existentes y se creó una lista consolidada.
- No se ejecutaron SQL, migraciones, pruebas contra la base real ni cambios de código.

## Pendientes

- Implementar y probar el login completo.
- Resolver sesiones, selección de sucursal, auditoría, `SESSION_VERSION`, `REQUIERES_PSW_CHANGE` y cambio de IP.
- Definir persistencia individual de paleta si se habilita el cambio para usuarios comunes.
- Validar e integrar recursos visuales en el instalador y en la plantilla Blade.
- Autorizar y revisar por separado cualquier migración SQL.
- Configurar Vite/npm y preparar assets de producción.
- Ejecutar pruebas unitarias, integración, seguridad, responsive y compatibilidad MySQL/PostgreSQL.

## Próximo paso

Resolver primero las preguntas de login, sesiones y persistencia de paleta; luego implementar la plantilla Blade corporativa y validar el flujo contra una copia de desarrollo de la base, sin modificar el dump protegido.

## Restricciones y autorizaciones

- `CAMBIAR DIRECTIVAS` fue autorizado para esta actualización documental.
- Las modificaciones de código en `src/` y sus dependencias fueron excluidas expresamente.
- No se modificaron `src/config/manual_config.php`, `src/config/credenciales_mysql.php` ni `database/computacioncom_crm.sql`.
- No se ejecutaron migraciones ni operaciones contra la base real.
