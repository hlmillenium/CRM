---
name: crm-installer
description: Design and implement the CRM installation wizard, environment checks, secure configuration, branch setup, encryption, SMTP, backup, and final verification.
---

> **Actualización documental 2026-12-25:** El flujo vigente del instalador se rige por `docs/manual_instalacion.md` y `docs/desarrollo/directivas/instalador/README.md`. El CRM se instala completo bajo una única `<raíz pública>` con `instalador.php` en la raíz, la entrada pública versionada `releases/<versión>/instalador2/installer.php` y las entradas públicas dentro de la misma raíz en `releases/<versión>/`. El mapa único es `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`), con `home`, `config_dir`, `storage_dir`, `routes.public_root`, `routes.public_url_path`, `releases` y `active_release`. Instalador1 ya no tiene paso de base de datos ni `db_reviewed.json` ni emite `installer1_handoff` al cerrar fase 1; implementa localmente el mapa `V2`, la confirmación de rutas y el enlace versionado (`scripts/compilar_instalador1.php` inyecta la versión de `version.json` en `CRM_INSTALL1_VERSION`). Instalador2 implementa localmente el paso 0 con clave privada y sesión `__Host-Installer2SessionID`; su adaptación al mapa `V2` (hoy lee `V1`), las constantes de Laravel, la alineación del empaquetado y el bloqueo HTTP de archivos internos están pendientes. Las referencias históricas a `src/`, wizard exclusivamente Laravel, `public_html/crm` o `shared/storage` como inferencias quedan subordinadas. Las recetas siguientes de SMTP/backup/seguridad siguen siendo requisitos de diseño, no acreditan implementación.

> **Actualización documental 2026-12-10:** La organización solicitada para GitHub usa `HOME/crm/app/`, `WWW/crm/app/` y `LEGACY/`. Nota 2026-12-25: el material histórico `LEGACY/` fue movido a `../CRM_PRIVATE/LEGACY/`, fuera de Git y del workspace; ver `AGENTS.md` §2.4 y §2.5. La ruta privada definitiva para `.env` es `<HOME físico del CRM>/.config/.env`. La localización privada es el nuevo paso 1; acceso, `.env` y `.crypto` pasan a los pasos 2, 3 y 4. Las referencias posteriores a rutas o números anteriores son históricas. Las adaptaciones de código y pruebas siguen pendientes.



> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


# CRM installer

> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


## Alcance vigente del repositorio

- La arquitectura objetivo abarca CRM Ventas, CRM Service y Administración Central; esta skill atiende el instalador dentro de la etapa aprobada.
- La implementación objetivo es Laravel 13 con PHP 8.3+, Blade, Livewire 4, Alpine.js y Vite. Esta skill puede preparar el instalador Laravel y sus verificaciones, pero no aplicar migraciones ni modificar `database/computacioncom_crm.sql`.
- La autorización se basa exclusivamente en `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; no usar indicadores administrativos heredados, `es_administrador`, `SERVICE_USERS` ni `SERVICE_CONFIG`.
- Registrar preguntas nuevas en `dev_state/questions/` y propuestas en `dev_state/improvements/`.

## Dependencias y datos

- Composer y npm son herramientas de desarrollo. El despliegue debe incluir dependencias PHP y assets compilados; el usuario final no ejecutará comandos de instalación.
- El release Laravel vigente registra sus versiones exactas en `composer.lock`. Vite/npm se utilizan para generar assets preempaquetados; el usuario final no los ejecutará. PHPMailer se fija en `composer.lock` con `^7.4` y se carga desde el paquete final. La versión 7.4 o superior reemplaza el requisito anterior de 6.x por los avisos de seguridad de esa rama.
- Laravel debe conectarse al esquema existente y conservar códigos postales, notas, datos de prueba, usuarios, sucursales e identificadores.
- No crear tablas paralelas de usuarios, roles o sucursales propias de Laravel.
- `SYS_SESSIONS` es la tabla definitiva de sesiones Laravel y `SYS_DRAFTS` conserva borradores durables. Su estado de aplicación debe verificarse contra la base de desarrollo; no se ejecutarán scripts automáticamente ni se modificará el dump protegido.
- Las migraciones deben ser aditivas, reversibles y ejecutarse primero sobre una copia de desarrollo.

## Documentación por producto

- Consultar `docs/manual_proyecto.md` como índice documental.
- Las reglas específicas de Servicio están en `docs/crm_service_manual_proyecto.md`.
- Las reglas comunes están en `docs/manual_configuracion_comun.md`.
- docs/crm_ventas_manual_proyecto.md describe requisitos del módulo Ventas; su existencia no amplía por sí sola el alcance de una tarea.

Use this skill for CRM installation, setup wizard, configuration-phase, migration-preparation, or installer-verification work.

## Workflow

- Preserve the sequential dependency order: preflight, dependencies, database, primary branch, cryptographic configuration, general settings, initial users, SMTP, backup, verification, and closure.
- The initial MySQL values come from the HTML setup screen. Generate `.htaccess` content for the user to save with the leading dot beside `index.php`; normal runtime credentials come from environment variables read by `credenciales_mysql.php`.
- Ask during installation whether CRM is behind a reverse proxy. If yes, collect trusted proxy types and IP ranges; never trust forwarded headers from unlisted clients.
- Ask whether a temporary database can be created for restoration tests, its name, and whether it uses the same or different credentials. Store test credentials encrypted in global `SYS_CONFIG`; never display or log them after entry.
- Resolve the CRM Service HQ using `GLO_BRANCHES.BCH_CRM = 2` and `BCH_HQ = 1`; never assume `BRANCH_ID = 1`. Enforce at most one HQ per CRM and require `BCH_ID` and `BCH_CRM` explicitly when creating a branch.
- Never physically delete a branch. Set `BCH_DISABLED = 1`; disabled branches allow only `READ` and `LIST` operations.
- Store global values in `SYS_CONFIG` and branch values in `GLO_BRANCH_CONFIG`. Use a unique `(CONFIG_ID, BRANCH_ID)` key. Store usage values in `GLO_TABLES` or `GLO_BRANCH_TABLES` according to scope and validate `CONTENT_TYPE` in the backend.
- Use one global AES-256 key and one global IV for all branches. SMTP is global except `MAIL_FROM_EMAIL` and `MAIL_FROM_NAME`, which are branch-scoped.
- Configure the private `archivos_crm` directory and validate actual PHP create/read/write/delete access. Prefer a location outside the public web root and do not grant world-writable permissions merely because the provider hides the web-server account.
- Present generated cryptographic values only during the explicitly authorized initial installation screen. Never expose them in later screens, logs, email, or errors.
- Keep installation idempotent and preserve prior valid configuration until replacement data has passed validation.
- During the database phase, verify referential integrity before continuing: all persisted `BRANCH_ID` values must reference `GLO_BRANCHES.BRANCH_ID`; `SERVICE_STK_STMO.STK_ID` must reference `SERVICE_STK_ITEMS.STK_ID`; and `SERVICE_SVC_PARTS.ORDER_ID` plus `SERVICE_SVC_TEXTS.ORDER_ID` must reference `SERVICE_SVC_ORDERS.ORDER_ID` without duplicate constraints.
- Before applying a foreign key, validate matching column types/sign and report orphan records with a safe retry result. Never persist the session-only consolidated value `BRANCH_ID = 0` in a branch foreign-key column.
- Before proposing or applying authentication, branch, or recovery indexes, check the existing column set/order and the installed case-insensitive collation for `SYS_USERS.LOGIN_ID`; do not use `IF NOT EXISTS`. Test on a restored development copy, record exact created index names, and keep a conditional rollback procedure. Indexes never replace RBAC or transactional validation.
- Treat `SYS_SESSIONS` as technical Laravel session storage only. Treat `SYS_DRAFTS.DRAFT_DATA` as validated JSON, use `DRAFT_VERSION` for optimistic concurrency, allow `BRANCH_ID = NULL` only for explicitly global drafts, never persist `BRANCH_ID = 0`, and move confirmed drafts to `COMMITTED` inside the business transaction. Draft expiration or cleanup must be controlled, auditable, and separate from global CRM purge.
- Treat `database/cambios7.sql` and `database/cambios8.sql` as diagnostic and conditional proposals only. Before any foreign-key normalization, query `INFORMATION_SCHEMA.KEY_COLUMN_USAGE` and `INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS`, validate types/sign/size/nullability/indexes/orphans, and confirm exact constraint names. Use `RESTRICT`/`NO ACTION`; reject `CASCADE` and `SET NULL`.
- For MySQL/MariaDB foreign-key changes, account for `ALTER TABLE` implicit commits: execute each replacement in a controlled sequence, verify it afterward, and retain a documented recovery procedure. Do not assume a proposed table or column name when diagnostics report a nomenclature mismatch or missing table.
- The one-time initial wizard may use a free, independent interface. Integrate post-install configuration phases under the system menu as `Configuración`, with protected submenus rather than exposing a general-purpose installer URL.

## Security and authorization

- Use prepared SQL statements, CSRF protection, secure sessions, password hashing, output escaping, and safe error codes.
- Do not modify protected files autonomously. For `AGENTS.md`, require the exact authorization `CAMBIAR DIRECTIVAS`; for protected SQL application, require `ACTUALIZAR SQL` after showing the complete SQL.
- Use `GLOBAL_ADMIN` as the only global administrator role. Do not generate or accept the former global-role name.
- Create and verify exactly two enabled `GLOBAL_ADMIN` users with `SCOPE = GLOBAL`; never allow an operation that leaves fewer than two enabled global administrators. For every disable, privilege, role, scope, deletion or recovery operation, lock candidate rows transactionally, count before and simulate after, reject below two, and audit the before/after counts.
- Support `SYS_USERS.USER_DISABLED`, `SYS_USERS.SESSION_VERSION`, and `SYS_USERS.REQUIERES_PSW_CHANGE` with the defaults and semantics defined in `AGENTS.md`. Disabled users must not authenticate and must never be physically deleted.
- Normalize `SESSION_VERSION` atomically at the approved threshold `16602069666353396454`: login uses compare-and-set to reset to `1`; security changes use a guarded `CASE` to continue at `2`. Never write `0` or allow unsigned overflow.
- Validate every new or changed password with this policy: 12–128 characters, at least one uppercase, lowercase, digit and special character, no user-identifying content, and no common or compromised password. Passwords expire after 365 days and must force a change at the next login; the last-change date requires a persisted field approved for the schema.
- After five consecutive failed attempts, block authentication for 15 minutes and record the event in `SYS_AUDIT_LOGS` without revealing whether the login exists. A further set of five failures causes a 30-minute block; when it ends, the account enters administrative lock with no automatic reset. There is no 60-minute stage. Reset counters only after a successful login or an approved, audited administrative unlock.
- Administrator-initiated resets for common users store only a hash, set `REQUIERES_PSW_CHANGE = '1'`, increment `SESSION_VERSION`, and force a different password at the next login. `GLOBAL_ADMIN` may change common-user passwords; `BRANCH_ADMIN` may recover common users in authorized branches; a `GLOBAL_ADMIN` may not change another `GLOBAL_ADMIN` password.
- Generate ten one-time recovery codes for each `GLOBAL_ADMIN` during installation, display them only once for external custody, store only their hashes, and require both global administrators to confirm normal regeneration. Common users do not receive recovery codes.
- Do not display passwords, privilege ciphertext/plaintext, keys, tokens, or credentials in ordinary installer output; any sensitive administrative disclosure requires explicit confirmation, reauthentication, and audit logging.
- Support the separate `KEY_BACKUP` flow only for `GLOBAL_ADMIN`: generate a 32-byte external key with `random_bytes(32)`, display it once over HTTPS, never store or email it, encrypt the package with an authenticated mode such as AES-256-GCM, and require reauthentication plus integrity confirmation for restore.

## Verification

Every phase must return a structured success or safe failure result, log technical details without secrets, and provide a retry path. Final verification must cover dependencies, PDO, required tables, migrations, the CRM Service HQ, key/IV validity without display, administrators, SMTP test, backup configuration, disabled-branch restrictions, rollback logging and installer locking.
## Actualización de recursos visuales 2026-10-28

Durante la instalación, solicitar y validar los recursos globales `COMPANY_________LOGO` y `SERVICE________IMAGE` en `SYS_CONFIG`. Registrar `PALETTE_BLUE` como paleta predeterminada y las paletas aprobadas alternativas, incluida `PALETTE_HIGH_CONTRAST` según `specs/spec_ui_identificadores_corporativos.md`. Inicializar `PALETTE_USER_CHANGE` con `0`; solo `GLOBAL_ADMIN` puede cambiar este valor desde configuración. Validar el JSON antes de almacenarlo y no mostrar secretos en la interfaz.

## Actualización aprobada 2026-10-30

- El wizard debe preguntar la topología del proxy, proxies encadenados, CIDR confiables IPv4/IPv6, encabezados aceptados, hosts públicos autorizados y la política ante encabezados inválidos. La configuración será editable durante el instalador y posteriormente solo por `GLOBAL_ADMIN`, con confirmación y auditoría.
- La propuesta aprobada para la fecha de cambio de contraseña es `SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL`, almacenada en UTC. Los valores `NULL` de usuarios existentes exigen cambio después de verificar la contraseña actual; no se infiere la fecha desde logs.
- Las claves foráneas deben usar `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`; `NO ACTION` es equivalente portable. Se rechazan `CASCADE` y `SET NULL`. Las comprobaciones preparatorias están en `database/cambios7.sql`.
- El empaquetado final debe validar PHP `>= 8.3`, Laravel 13, Livewire 4, PHPMailer `^7.4`, PHPUnit 12 para desarrollo, `PDO`, `pdo_mysql`, `OpenSSL`, `JSON`, `mbstring`, `vendor/autoload.php`, las versiones exactas de `composer.lock` y los assets Vite compilados. Alpine no se carga dos veces.

## Estado aprobado de recursos visuales 2026-10-30

## Estado técnico 2026-11-04

- El instalador Laravel aún no está implementado como wizard funcional.
- La autenticación, usuarios, grupos, permisos y selección de sucursal existentes constituyen dependencias previas, no una autorización para ejecutar SQL de instalación.
- El próximo wizard deberá reutilizar el autorizador normalizado y las validaciones de sucursal principal, criptografía, SMTP, backup y bloqueo del instalador.
- No se deben modificar el dump SQL ni las configuraciones protegidas durante la implementación del instalador.

- Aplicar la paleta inmediatamente después de guardar una configuración válida.
- Usar `home/public_html/crm/assets/company_logo.png` y `home/public_html/crm/assets/service_image.jpg` como recursos públicos operativos.
- Usar `home/public_html/crm/assets/company_logo_seguro.jpg` y `home/public_html/crm/assets/service_image_seguro.jpg` como fallbacks públicos.
- Validar el archivo nuevo antes de reemplazar el anterior; conservar el anterior si falla y explicar el motivo al usuario.
- Durante la instalación autoriza el instalador autenticado; después solo `GLOBAL_ADMIN`, con reautenticación y auditoría.
- No ejecutar una validación automática de imágenes en cada inicio.
- La implementación queda pendiente de código y pruebas; esta actualización no autoriza modificar `src/`.

## Actualización de contexto — 2026-11-12

- El login, logout y errores de instalación no usan la plantilla corporativa persistente; muestran una interfaz moderna con nombre e imagen de CRM Servicio.
- La pantalla de ausencia de sucursales activas muestra exactamente `Error 0002, indique este error al administrador del sistema`.
- La selección de sucursal se realiza después del login y no se cambia dentro de la misma sesión.

## Ubicaciones físicas históricas — 2026-11-18

Al 2026-11-18, Laravel residía en `home/crm/releases/0.0.1/`; `.env` y almacenamiento privado estaban en `home/crm/shared/`. El código PHP heredado estaba en `home/crm/legacy/src/`; el punto HTTP Laravel estaba en `home/public_html/crm/`. La ruta `home/crm/current` aún no se había creado.


## Estado del release activo — 2026-11-24

El release activo es `0.0.2`, accesible desde `home/crm/current`. Los assets Vite y la ruta pública se verificaron en `home/public_html/crm/`; el hosting de producción no se modificó.
