# Snapshot de Contexto Técnico — CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha: 2026-11-03  
Estado: cierre documental de la sesión

## Objetivo

Desarrollar CRM Servicio sobre Laravel 13, PHP 8.3+, Blade, Livewire 4, Alpine.js y Vite, integrándolo con la base existente y conservando sus datos. CRM Ventas permanece fuera del alcance actual.

Esta sesión consolidó la plantilla corporativa, los identificadores visuales, las paletas aprobadas, la personalización individual y la primera variante formal de alto contraste.

## Estado actual

- La aplicación Laravel aislada existe en `src/laravel/`; el login todavía requiere integración y validación completa contra la base real.
- La autorización vigente utiliza `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; no se utiliza `SYS_USERS.PRIVILEGES`.
- La plantilla corporativa está documentada en `specs/spec_plantilla_corporativa.md`.
- Los identificadores visuales están documentados en `specs/spec_ui_identificadores_corporativos.md`.
- `PALETTE_BLUE` es la paleta predeterminada.
- Están aprobadas `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE`, `PALETTE_ORANGE_MODERN` y `PALETTE_HIGH_CONTRAST`.
- `PALETTE_HIGH_CONTRAST` utiliza la variante seleccionada de `temp/alto6.html`: verde oscuro, texto violeta claro sobre las áreas verdes, superficies claras, amarillo de resaltado y foco visible.
- `SYS_USERS.PALETTE_ACTIVE VARCHAR(30)` existe en el dump local y representa la preferencia individual.
- `SYS_CONFIG.PALETTE_DEFAULT` representa la paleta global; `SYS_CONFIG.PALETTE_USER_CHANGE` controla si se habilita la selección individual.
- `SYS_USERS.PALETTE_USER_CHANGE` aparece en el dump, pero su semántica no está aprobada y no se utiliza.
- `GLO_BRANCHES.BCH_COUNTRY` y `GLO_BRANCHES.BCH_TIMEZONE` aparecen en el dump revisado. `GLO_BRANCHES.BCH_LANGUAGE CHAR(2)` continúa como cambio estructural propuesto, sin ejecutar.

## Archivos modificados o creados en esta sesión

- `AGENTS.md`.
- `agents/desarrollo_notas_importantes.md`.
- `skills/crm-installer/SKILL.md`.
- `skills/crm-backup-purge/SKILL.md`.
- `specs/spec_ui_identificadores_corporativos.md`.
- `specs/spec_plantilla_corporativa.md`.
- `specs/spec_backup_verification.md`.
- `docs/manual_instalacion.md`.
- `docs/crm_service_manual_proyecto.md`.
- `docs/manual_configuracion_comun.md`.
- `dev_state/manuals/roles.md`.
- `dev_state/manuals/diccionario_terminos.md`.
- `dev_state/questions/2026-11-03-preguntas-paletas-individuales.md`.
- `dev_state/improvements/2026-11-03-mejoras-paletas-y-contexto.md`.
- `dev_state/snapshots/2026-11-03-crm-servicio-usuarios-grupos-login.md` ya existía como snapshot específico de usuarios, grupos y login.
- `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_03_FIN.md` es este snapshot consolidado.

Los cambios previos del usuario en el worktree se conservaron. No se sobrescribieron archivos históricos ni se modificaron archivos de `temp/` durante la actualización documental.

## Decisiones consolidadas

- La plantilla corporativa usa una cabecera de tres renglones: título del CRM, imagen del servicio, metadatos, tareas y menú.
- El logo y la imagen del servicio se resuelven mediante `SYS_CONFIG` y conservan sus colores originales.
- Los componentes utilizan roles semánticos de paleta y no colores fijos por pantalla.
- La paleta individual se guarda en `SYS_USERS.PALETTE_ACTIVE` cuando la política global lo permite.
- `PALETTE_GRAPHITE` y `PALETTE_HIGH_CONTRAST` son paletas distintas.
- La paleta individual no modifica permisos, sucursal, datos, logo ni imagen corporativa.
- El backup se muestra únicamente a `GLOBAL_ADMIN`.
- `crm.action.new_order` y `crm.action.view_tasks` se implementarán en una etapa futura y no tienen definición funcional vigente.

## Problemas y limitaciones

- La conexión con la base remota falló anteriormente con MySQL error 2006 (`server has gone away`) antes de autenticar; no se ejecutó SQL.
- El dump `database/computacioncom_crm.sql` está protegido y ya presentaba modificaciones previas en el worktree; no se modificó en esta sesión.
- `BCH_LANGUAGE` requiere validación de esquema y autorización SQL antes de cualquier cambio.
- Las definiciones de paleta se almacenarán como JSON validado en `SYS_CONFIG.CONTENT`, con una clave por paleta. `PALETTE_DEFAULT` guarda el identificador global y `SYS_USERS.PALETTE_ACTIVE` la preferencia individual. Ante ausencia o invalidez se utiliza `PALETTE_BLUE`.
- La implementación funcional de login, RBAC, sesiones, auditoría, selección de sucursal y paletas aún no está completa.

## Pruebas realizadas

- Revisión textual de `AGENTS.md`, agents, skills, specs, docs y dev_state relacionados con paletas, imagen corporativa y plantilla.
- Confirmación en el dump local de `SYS_USERS.PALETTE_ACTIVE`, `SYS_USERS.PALETTE_USER_CHANGE`, `GLO_BRANCHES.BCH_COUNTRY` y `GLO_BRANCHES.BCH_TIMEZONE`.
- Validación de existencia de `temp/alto6.html`, `specs/spec_plantilla_corporativa.md`, `specs/spec_ui_identificadores_corporativos.md` y los archivos de estado creados.
- Validación textual de roles de color, paletas aprobadas, restricciones de accesibilidad y referencias a `PALETTE_HIGH_CONTRAST`.
- No se ejecutaron migraciones, SQL, pruebas contra la base remota ni modificaciones de código.

## Pendientes

- Implementar el almacenamiento y validador JSON de paletas en `SYS_CONFIG.CONTENT`, sin ejecutar todavía SQL sobre la base real.
- Definir si los cambios de paleta individual se registran en `SYS_AUDIT_LOGS`.
- Validar la estructura real de la base remota.
- Autorizar y documentar cualquier cambio SQL para `BCH_LANGUAGE` u otras estructuras pendientes.
- Implementar el resolvedor de paletas en Laravel y sus pruebas.
- Implementar la plantilla Blade/Livewire con tokens de paleta.
- Validar contraste y comportamiento responsive en navegadores reales.
- Completar login, RBAC, sucursales, sesiones, auditoría y reversión.

## Próximo paso

Resolver las preguntas pendientes de `dev_state/questions/2026-11-03-preguntas-paletas-individuales.md`, comenzando por la persistencia JSON en `SYS_CONFIG.CONTENT`. Después implementar el servicio de resolución de paletas en una rama de desarrollo, sin tocar el dump protegido.

## Restricciones y autorizaciones

- CRM Servicio es el único alcance activo; CRM Ventas queda fuera.
- `temp/` es material temporal y no forma parte del estado vigente salvo solicitud explícita.
- Los archivos `*.md.bak` están excluidos.
- No modificar `database/computacioncom_crm.sql`, credenciales, configuraciones protegidas ni archivos de seguridad sin autorización específica.
- No ejecutar SQL directo ni migraciones sobre la base real.
- No se autorizó modificar código en esta sesión; `src/` y sus dependencias fueron revisados únicamente de forma documental.
- Las actualizaciones realizadas fueron documentales y de estado, dentro del alcance aprobado.
