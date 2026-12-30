# Notas de desarrollo

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


## Directiva vigente — 2026-11-17

La arquitectura objetivo comprende CRM Ventas, CRM Servicio y Administración Central. Ventas y Service comparten identidad y login inicial, con acceso dirigido por roles: entrada directa a un único módulo permitido, selector si hay varios, denegación sin permisos. Cambiar de módulo requiere autenticación nueva; las sesiones son independientes. Administración Central conserva login/sesión separados. La línea base de código es Service en Laravel y PHP heredado en src; esto no autoriza migrar, borrar o modificar esos archivos.

La estructura objetivo mantiene aplicación, dependencias, configuración y datos privados bajo home/app, home/releases y home/shared, y expone en home/public_html solo el front controller y recursos aprobados. La ubicación física todavía está pendiente de aprobación del plan. La topología de producción/proxy no está verificada.


## Actualización consolidada 2026-10-30

Se aprobaron las reglas `ON DELETE RESTRICT` / `ON UPDATE RESTRICT`, la propuesta `SYS_USERS.PASSWORD_CHANGED_AT` en UTC, el cuestionario de proxy durante el instalador y la edición posterior exclusiva de `GLOBAL_ADMIN`. Vite/npm queda autorizado para generar assets preempaquetados y PHPMailer debe quedar fijado en `composer.lock`. `database/cambios7.sql` contiene las verificaciones SQL pendientes.

## Estado de plataforma 2026-11-10

- Laravel `13.39.0`, Livewire `4.4.8` y Composer fueron preparados en `src/laravel/`.
- El autoload, `artisan`, el descubrimiento de paquetes, las rutas base y la sintaxis PHP fueron validados.
- No se modificó la aplicación PHP heredada ni se ejecutó SQL sobre la base real.
- La pantalla de acceso quedó planificada para la próxima sesión. La implementación Laravel existente es una base de desarrollo y no debe usarse en producción hasta completar pruebas contra una copia de desarrollo.

## Decisiones vigentes de sucursales y configuración

- La HQ de `CRM Servicio` se determina por `GLO_BRANCHES.BCH_CRM = 2` y `BCH_HQ = 1`, con un máximo de una HQ por CRM. `BRANCH_ID = 1` no define la HQ.
- Las sucursales no se eliminan físicamente. Se deshabilitan mediante `BCH_DISABLED = 1`; una sucursal deshabilitada solo permite `READ` y `LIST`.
- `BCH_ID` es obligatorio y único en `GLO_BRANCHES`.
- `SYS_CONFIG` contiene valores globales. `GLO_BRANCH_CONFIG` contiene valores dependientes de sucursal y se identifica por `(CONFIG_ID, BRANCH_ID)`, con índice secundario `(BRANCH_ID, CONFIG_ID)`.
- La clave AES-256 y el IV son globales y compartidos. La configuración SMTP es global, salvo `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME`, que dependen de la sucursal.
- `GLO_TABLES` almacena valores globales y `GLO_BRANCH_TABLES` valores por sucursal. En ambas tablas `CONTENT_TYPE` es obligatorio y su validación de contenido corresponde al backend.
- Todo rollback debe quedar registrado en `SYS_ERRORLOG` y notificarse al usuario mediante HTML seguro.

## Decisiones confirmadas de inventario y usuarios

- `GLO_STK_ITEMS_MAIN.STK_QUANTITY` admite `NULL` como cantidad inicial pendiente; el primer ingreso debe tratarlo como cero.
- `GLO_STK_ITEMS_MOV` es el historial inmutable de compras, ventas, devoluciones, ajustes, reparaciones y transferencias. Las transferencias generan dos movimientos relacionados por `TRANSFER_ID`.
- Cada movimiento confirmado utiliza `MOV_REQUEST_ID` UUID v4 único y `USERS_ID` obligatorio, correlacionado con `SYS_AUDIT_LOGS.AUDIT_REQUEST_ID`.
- `USER_DISABLED`, `SESSION_VERSION` y `REQUIERES_PSW_CHANGE` forman parte del ciclo de vida seguro de `SYS_USERS`. No se eliminan usuarios y deben permanecer dos `GLOBAL_ADMIN` globales habilitados.
- La recuperación de emergencia usa 10 códigos de un solo uso almacenados únicamente como hashes; la regeneración normal requiere confirmación de ambos `GLOBAL_ADMIN`.
- El rechazo funcional de un egreso por stock insuficiente es una excepción: se registra exclusivamente en `SYS_AUDIT_LOGS` con `VALIDATION-STOCK-001`.

## Uso de `SYS_USERS.BRANCH_ID`

### Conclusión

`SYS_USERS.BRANCH_ID` tiene uso real en CRM y debe conservarse. No debe eliminarse de la tabla `SYS_USERS`.

### Usos actuales

El campo cumple las siguientes funciones:

- Define la sucursal predeterminada del usuario.
- Se utiliza durante el login para preseleccionar la sucursal.
- Permite seleccionar otra sucursal activa si la predeterminada está deshabilitada o no está autorizada.
 - La clave AES y el IV globales se reservan para configuraciones cifradas; no se utilizan para autorización.
- Se administra al crear y editar usuarios.
- Mantiene una relación referencial con `GLO_BRANCHES.BRANCH_ID`.

### Distinción de responsabilidades

Los campos y valores relacionados con sucursales tienen responsabilidades diferentes:

- `SYS_USERS.BRANCH_ID`: sucursal predeterminada del usuario.
 - `SYS_USER_BRANCHES`: sucursales autorizadas de los usuarios con alcance por sucursal.
- `$_SESSION['BRANCH_ID']`: sucursal elegida para la sesión actual.
- `BRANCH_ID = 0`: vista consolidada, válida únicamente dentro de la sesión y no persistible como sucursal real.

 `SYS_USERS.BRANCH_ID` es la sucursal predeterminada. La autorización se determina mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS`, `SYS_GROUP_PERMISSIONS` y `SYS_USER_BRANCHES`.

### Campo legado relacionado

El campo que está previsto tratar como legado es `USER_BRANCHS`, no `BRANCH_ID`.

 Antes de eliminar `USER_BRANCHS`, sus datos deben migrarse mediante PHP a `SYS_USER_BRANCHES`, validando los identificadores contra `GLO_BRANCHES` y verificando que cada usuario conserve sus accesos.

### Referencias de implementación

- `src/libs/auth.php`: autentica al usuario, lee `BRANCH_ID`, resuelve la criptografía y obtiene las sucursales autorizadas.
- `src/index.php`: utiliza `BRANCH_ID` para preseleccionar la sucursal durante el login.
- `src/modules/sys/users/users.php`: crea, actualiza y consulta `SYS_USERS.BRANCH_ID`.
 - `specs/spec_roles_rbac.md`: define `BRANCH_ID` como sucursal predeterminada y `SYS_USER_BRANCHES` como alcance autorizado.

### Restricción SQL

`database/computacioncom_crm.sql` permanece protegido. No se debe modificar para eliminar `SYS_USERS.BRANCH_ID` sin una autorización posterior y explícita conforme a las directivas del proyecto.

## Actualización de paletas 2026-10-28

Se aprobaron `PALETTE_BLUE`, `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE`, `PALETTE_ORANGE_MODERN` y `PALETTE_HIGH_CONTRAST`. `PALETTE_BLUE` es la predeterminada. `PALETTE_HIGH_CONTRAST` utiliza la variante seleccionada de `temp/alto6.html`. `PALETTE_USER_CHANGE = 0` deja el cambio de política exclusivamente en `GLOBAL_ADMIN`.

## Estado de trabajo 2026-10-30

La paleta se aplica inmediatamente después de guardar una configuración válida. Los recursos visuales se gestionan con `company_logo.png` y `service_image.jpg`; sus fallbacks son `company_logo_seguro.jpg` y `service_image_seguro.jpg`. El reemplazo requiere instalador autenticado durante la instalación o `GLOBAL_ADMIN` posteriormente, con reautenticación y auditoría. La implementación en `src/` y sus pruebas siguen pendientes y no se modifican en esta actualización.

## Actualización 2026-11-04

La base Laravel de identidad ya contiene autenticación, cambio obligatorio de contraseña, autorización por grupos/permisos, administración inicial de usuarios y grupos, asignaciones de grupos/sucursales, selección de sucursal y auditoría básica. La documentación debe distinguir estos componentes de las funcionalidades aún no probadas contra la base.

El código heredado se conserva para transición; solo se retiraron `src/template.php` y `src/temp_clear_session.php` con autorización.

## Actualización 2026-11-11

La prueba inicial de CRM Servicio se ejecuta contra MySQL/MariaDB de desarrollo, no contra SQLite. `TestCase` comprueba el driver y las tablas mínimas y revierte la transacción al terminar cada caso que accede a CRM. Los fixtures no deben asumir una base vacía.

La ejecución validada produjo 8 pruebas aprobadas en la suite general y 1 prueba aprobada en la suite de integración. JUnit se utiliza como formato técnico y TestDox HTML/TXT como formato humano. La pantalla de login y el flujo interactivo de sucursal siguen siendo el próximo objetivo de código.

## Actualización 2026-11-12

- Se cerraron decisiones de login, contraseña, sucursales, vista consolidada, auditoría, errores, menú y plantilla corporativa.
- Se aprobó `SYS_DISABLED_BEHAVIOR` con estados `0`, `1` y `2`; todavía requiere implementación y pruebas.
- Las pantallas no autenticadas son independientes de la plantilla corporativa y deben mostrar nombre e imagen de CRM Servicio.
- Login inválido usa el código `00001`; ausencia de sucursales mantiene `0002`. El resto del catálogo de errores continúa pendiente.
- CRM Servicio Laravel usa Argon2id para contraseñas nuevas y `password_verify()` para hashes nuevos y preexistentes. `PASSWORD_DEFAULT` permanece únicamente en código PHP legado.
- Si falla la reautenticación tras un cambio de IP, se pausa `GLOBAL_ADMIN` o `BRANCH_ADMIN` hasta revisión manual; se encola una tarea de seguridad y emails PENDING a cada `GLOBAL_ADMIN` habilitado con correo válido. PENDING no acredita envío.
- Sin sucursales activas, el flujo de recuperación se limita a `GLOBAL_ADMIN` con alcance global. `BACKUP_OPERATOR` conserva el flujo separado de backup global.
- Estado de pruebas registrado: suite focalizada previa, 20 pruebas/167 aserciones aprobadas; logout autenticado, 1 prueba/12 aserciones aprobadas por separado. La prueba Livewire de redirección por cambio obligatorio de contraseña sigue sin demostrar la redirección esperada. Ver `specs/spec_pruebas_crm_servicio.md`.
- Próximo paso técnico: resolver la redirección del cambio obligatorio, ejecutar la suite focalizada completa y probar los casos nuevos de login, hash, IP, roles, sucursales y tareas de notificación.

## Estado técnico verificado — 2026-11-13

- El middleware limita las actualizaciones Livewire durante el cambio obligatorio de contraseña al componente, ruta y llamadas autorizadas.
- `password_change_test.php` valida el cambio y sus denegaciones en la ruta real. `access_session_flows_test.php` agrega siete casos de login, RBAC, sucursales, consolidado, cambio de IP, pausas y notificaciones pendientes.
- La suite pertinente pasó con 35 tests y 417 assertions; el archivo E2E nuevo pasó con 7 tests/127 assertions. Las pruebas pasaron en orden normal y reverso. `php -l` pasó.
- Readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1`. No se ejecutó SMTP; PENDING solo refleja cola.
- El modo interactivo para recuperar una instalación sin sucursales no se implementó. Las preguntas sobre campos, controles y confirmaciones siguen abiertas. No se realizaron cambios SQL ni de dependencias.
- El snapshot de cierre es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md`.

## Ubicaciones físicas históricas — 2026-11-18

El PHP legado quedó en `home/crm/legacy/src/`; Laravel se ubica en `home/crm/releases/0.0.1/`; entorno y almacenamiento persistente están en `home/crm/shared/`; la raíz HTTP es `home/public_html/`. Las rutas antiguas `src/` citadas en el contenido previo son históricas.


## Continuidad vigente — 2026-11-24

- Release Laravel activo: `home/crm/releases/0.0.2/`, mediante la junction local `home/crm/current/`.
- La vista de login ya permite mostrar/ocultar contraseña y bloquea envíos repetidos. La ruta pública de Vite apunta a `home/public_html/crm/`.
- Las pruebas focalizadas de autenticación y Livewire pasaron con 14 tests y 214 assertions. La prueba manual y la suite integral siguen pendientes.
- Snapshot vigente: `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`.

## Actualización de instalador y rutas — 2026-12-25

- **Instalador1:** `WWW/instalador1/instalador.php` (archivo único) implementa localmente gate previo, captura de HOME, preparación de directorios, mapa `CRM_INSTALL_HOME_V2`, confirmación de rutas, `.env`, `.crypto`, revisión y cierre de fase 1. Se retiraron el paso de base de datos y `db_reviewed.json`; al cerrar fase 1 ya no emite `installer1_handoff`, conserva su marca interna para los flujos `clean`/`existing_confirmed` y redirige a la URL versionada `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`. Se compila con `scripts/compilar_instalador1.php`, que inyecta la versión de `version.json` en `CRM_INSTALL1_VERSION`.
- **Instalador2:** `WWW/instalador2/index.php` permanece en el repositorio como selector de releases; `releases/0.0.2/installer.php` implementa localmente HTTPS, sesión `__Host-Installer2SessionID`, validación de `home_dir.php`/`.env`/`.crypto`, clave privada `installer2_*.key` de 15 minutos, bloqueo persistente de 3 intentos/30 minutos y avisos de borrado manual; después ejecuta `preflight.php` de solo lectura. No es Laravel y no conecta a MariaDB.
- **Contrato aprobado y documentado (Opción A versionada, 2026-12-25):** los componentes públicos se instalan bajo una única `<raíz pública>` (`instalador.php` en la raíz, entrada pública versionada `releases/<versión>/instalador2/installer.php` y entradas/recursos públicos de CRM en `releases/<versión>/`). El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. `<raíz pública>/.config/home_dir.php` es el mapa único `CRM_INSTALL_HOME_V2` (`home`, `config_dir`, `storage_dir`, `routes.public_root`, `routes.public_url_path`, `releases`, `active_release`); instalador1 confirma raíz pública y URL en Rutas y permisos; la entrada versionada de instalador2 deriva la raíz con `dirname(__DIR__, 3)` sin búsqueda iterativa ni `REQUEST_URI`/`SCRIPT_NAME`, lee el mapa y valida `routes.public_root`; Laravel recibe `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH` como constantes antes de `bootstrap/app.php` y usa `useEnvironmentPath`/`useStoragePath`/`usePublicPath`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `releases/<versión>/` se rigen por su contrato público.
- **Estado real del código:** `WWW/instalador1/instalador.php` escribe `CRM_INSTALL_HOME_V2`, confirma rutas y genera el enlace versionado; el empaquetado invoca el compilador. `WWW/instalador2/releases/0.0.2/installer.php` lee `CRM_INSTALL_HOME_V2` (corregido 2026-12-27: antes de esa fecha exigía `CRM_INSTALL_HOME_V1`); `preflight.php` busca `$root` por candidatos; `WWW/crm/app/index.php` prueba candidatos `$base/crm` y `$base/HOME/crm`; `bootstrap/app.php` de Laravel usa `basename(...) === 'releases'`, `public_html/crm` y `shared/storage`. La adaptación de instalador2/Laravel, la alineación del empaquetado y el bloqueo HTTP están pendientes y el contrato no está probado en hosting. Se verificó aisladamente que Laravel 13.48.0 acepta `useEnvironmentPath`/`loadEnvironmentFrom`/`useStoragePath`/`usePublicPath` antes del bootstrap del kernel; falta prueba HTTP/CLI integral.
- **Caché/config:** si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; limpiar y regenerar tras cambiar `.env`, rutas o storage. `storage_dir` debe contener `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles.
- **Documentación:** se actualizaron `AGENTS.md` (autorización expresa `CAMBIAR DIRECTIVAS`), directivas de instalador, manuales y estructura; las preguntas abiertas restantes están en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` y las propuestas en `dev_state/improvements/2026-12-24-mejoras-rutas-documentacion.md`.
- **Sin cambios SQL en esta actualización.** `WWW/instalador1/instalador.php` y `scripts/compilar_instalador1.php` fueron modificados/creados localmente sin commit. Las pruebas y validaciones en servidor/HTTPS real siguen pendientes.

## Sincronización de `HOME/crm/app` y `HOME/crm/current` — 2026-12-26

- Se fijó `HOME/crm/app/` como **fuente única** y se sincronizó `HOME/crm/current/` desde ella (commit `d705467`, publicado en `main`). Ambos árboles quedaron idénticos (excluyendo `node_modules/`, `vendor/` y `storage/`): `app/bootstrap/app.php` adoptó la lógica *release-aware* de `current` (`basename(...) === 'releases'`), se creó `app/config/view.php` y se alinearon `readme.md` y `tests/README.md`.
- `HOME/crm/current/version.json` recibió `"desarrollo": true`, por lo que las cuatro copias de versión (raíz, `WWW/instalador2/releases/0.0.2/`, `HOME/crm/app/` y `HOME/crm/current/`) coinciden. Queda pendiente corregir `scripts/increment_version.ps1` para que preserve `desarrollo` y campos desconocidos.
- Sigue pendiente la migración de ambos `bootstrap/app.php` al mapa único §5.4 (constantes `CRM_CONFIG_DIR`/`CRM_STORAGE_DIR`/`CRM_PUBLIC_ROOT` y el punto de entrada que las define), documentada en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` §3.15.

## Instalador2 · pasos 1 y 2, directivas y limpieza — 2026-12-27

- **Redefinición de pasos de instalador2:** **paso 1 = Acceso** (mecanismo propio `crm_install2_issue_key()`; sesión `__Host-Installer2SessionID`; clave de 15 min; throttle 3/30 min; **independiente** de instalador1). **paso 2 = Localizar/leer `home_dir.php` + verificación** (pantalla dividida, selector **Fase 1/Fase 2** por defecto Fase 2, alternable por `?fase=`). **Pasos 3+ pendientes.** Corregidos `docs/manual_instalacion.md §3`, `docs/desarrollo/directivas/instalador/README.md` y `04_base_de_datos.md`.
- **Implementación del paso 2** en `WWW/instalador2/releases/0.0.2/installer.php` (versión `0.0.2`; `version.json` sin cambios): **Fase 1** = lista de verificación de instalador1 (requisitos PHP, directorios, `home_dir.php`, `.env`, `.crypto`); **Fase 2** primer renglón `home_dir` = «Leído ok». Columnas **invertidas** respecto de instalador1 (`layout-invert`: estado a la izquierda, selector+lista a la derecha). Funciones nuevas: `crm_install2_status_class`, `_status_table`, `_php_requirements`, `_directory_status`, `_fase1_statuses`, `_fase2_statuses`, `_phase_tabs`; `render_page` reusa `_status_table`. Ficha: `docs/desarrollo/modulos/instalador/funciones/instalador2_paso2.md`.
- **Directivas y herramientas:** `AGENTS.md §2.2` (`temp/` → `out_of_scope_crm/`), **§2.2.1** (borrado de `*.md` vacíos) y **§14.00** (funciones duplicadas; nunca `git commit --no-verify`). `tools/duplicadas.php` + `.githooks/pre-commit` (`core.hooksPath=.githooks`).
- **Limpieza (2026-12-26):** 37 archivos obsoletos/duplicados eliminados; referencias colgantes corregidas en 19 `.md`. Consolidados: `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` y `dev_state/CRM_INSTALADORES_INSTRUCCIONES.md`.
- **Commits:** `c6c5571`, `d6c9f0f`, `eccafc6`, `45c6aa5`, `26cde49`, `e2a9d15`, `8bcf5a4`, `18707ba`, `a05dd44`.
- **Validaciones:** `php -l` OK en `installer.php`; `tools/duplicadas.php` OK (sin duplicados nuevos). **No** probado en hosting/HTTPS/MariaDB. **Sin cambios SQL.**
- **Pendientes:** pasos 3+ de instalador2; integración Laravel por constantes; bloqueo HTTP de archivos internos; pruebas en hosting. `AGENTS.md §5.1` aún numera pasos (requiere `CAMBIAR DIRECTIVAS`).

## Instalador2 · verificación de acceso a MySQL — 2026-12-27

- **Implementado localmente** en `WWW/instalador2/releases/0.0.2/installer.php`: pantalla `?paso=base-datos` posterior al paso 2, con pantalla dividida (estado a la izquierda, acciones a la derecha). Lee `.env` del `config_dir` del mapa, valida `DB_CONNECTION`/`DB_HOST`/`DB_PORT`/`DB_DATABASE`/`DB_USERNAME`/`DB_PASSWORD` sin mostrar valores, conecta solo por PDO (`pdo_mysql`) sin seleccionar base, ejecuta `SELECT 1` y consulta preparada de solo lectura a `information_schema.SCHEMATA`; errores seguros sin credenciales ni trazas; botón de reintento. Si la base existe pregunta si se conserva, sin modificar ni borrar datos; si no existe instruye creación manual. Acciones con CSRF y sesión autorizada.
- **Funciones nuevas:** `crm_install2_env_unique_value`, `crm_install2_db_config`, `crm_install2_db_verify`. Ficha: `docs/desarrollo/modulos/instalador/funciones/instalador2_base_datos.md`.
- **Validaciones:** `php -l` OK; `tools/duplicadas.php` OK; pruebas aisladas con árbol temporal (GET/POST, CSRF inválido, configuración DB válida/duplicada/incompleta/puerto inválido, fallo de conexión seguro sin contraseña) aprobadas. **No** probado en hosting/HTTPS/MariaDB real; el `.env` local `/home/hjl/crm/.config/.env` sigue ilegible para `hjl`. **Sin cambios SQL.** No se tocó `version.json` ni `AGENTS.md` en esta tarea.

## Instalador2 · validación de ruta física — 2026-12-27

- **Implementado localmente en `0.0.2`** (sin cambiar `version.json` ni crear versión nueva): `crm_install2_install_path_check()` y `crm_install2_install_path_html()` en `WWW/instalador2/releases/0.0.2/installer.php`.
- Verifica que `__DIR__` sea `<raíz pública>/releases/<versión>/instalador2`. Si el instalador está en `<raíz pública>/releases/<versión>` sin `instalador2` (caso detectado en `/var/www/html/crm/releases/0.0.2/installer.php`, que derivaba `/var/www/html/.config/home_dir.php`), muestra estado `FUERA DE LUGAR`, ruta actual, destino exacto sugerido (`.../releases/0.0.2/instalador2`) y explicación de las rutas de `home_dir.php` actual y esperada; bloquea con 403 antes de emitir la clave y con 503 en sesión autorizada.
- **Validaciones:** `php -l` OK; `tools/duplicadas.php` OK; pruebas con árbol temporal: layout sin `instalador2` detectado con destino esperado, layout correcto `OK`, layout con `instalador2` fuera de `releases/<versión>` rechazado, HTML 403 con aviso y ruta esperada, layout correcto sin `FUERA DE LUGAR`. Sin cambios SQL ni en `/var/www/html`.

## Instalador1/2 · estado local y revisión documental — 2026-12-30

- **Instalador1 (cambios locales):** `crm_install1_prepare_install_directory()` aplica `@chmod(0777)` a directorios existentes y creados; `crm_install1_prepare_downloads_directory()` también lo aplica a `<HOME>` y `<HOME>/descargas` (discrepancia pendiente respecto de la directiva de no reaplicar `chmod` sobre el HOME ingresado). Tras guardar `.env` correctamente se muestra solo **«Continuar a .crypto»**. La pantalla de revisión agrega **«Instrucciones para instalador2»** con el destino calculado `<raíz pública>/releases/<versión>/instalador2/` y el ejemplo de ZIP de datos.
- **Instalador2 (cambios locales):** extracción del ZIP de datos en `data/` con caché por SHA-256 (`crm_install2_db_export_prepare`, `_extract`, `_entry_name`, `_marker`, `_remove_tree`); lectura del manifiesto (`crm_install2_db_manifest`), normalización de versión (`crm_install2_db_version_normalize`) y comparación de solo lectura contra `SYS_DATABASE_VERSIONS` (`crm_install2_db_version_info`, `_status`, `_table_status`, `_html`); acciones como recuadros con botón **«Proceder»**. Ficha: `docs/desarrollo/modulos/instalador/funciones/instalador2_base_datos.md`.
- **Discrepancia pendiente de decisión:** el generador `WWW/newdata/export_blank_keep_data_cmd.php` produce `blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip` (p. ej. `blank_data_export_computacioncom_crm_20261230_132620_0daef2.zip`), pero `crm_install2_db_export_zip()` solo acepta `blank_data_export_YYYYMMDD_HHMMSS.zip`. El ZIP nuevo no sería detectado por instalador2 hasta optar por ajustar el generador o ampliar el patrón del instalador.
- **Documentación actualizada:** fichas y directivas de instalador1/instalador2, `docs/manual_instalacion.md`, `WWW/newdata/info/crear_base_limpia.md` y snapshot `dev_state/snapshots/snapshot_contexto_tecnico_2026_12_30_FIN.md`. `concepts_brief.md` permanece sin ubicar en la raíz (pendiente de decisión). `AGENTS.md` se actualizó con autorización `CAMBIAR DIRECTIVAS`: §5.5 (estado del contrato de rutas) y §14.15 (estado local de instaladores 2026-12-30).
- **Validaciones:** solo revisión documental; sin cambios PHP, SQL, `version.json` ni pruebas en hosting/MariaDB.