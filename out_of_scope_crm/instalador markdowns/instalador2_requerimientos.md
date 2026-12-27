# Instalador2 — Especificación de requerimientos, integración y checklist

> **Documento temporal de trabajo.** Fecha: 2026-12-25.
> **Naturaleza:** consolidación documental y de revisión en solo lectura. **No autoriza** cambios de código, SQL, configuración, dependencias, despliegues ni pruebas en hosting. **No acredita** implementación ni pruebas funcionales.
> **Decisiones aprobadas:** las decisiones del usuario para el paso 0 de instalador2 están en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` §D; las decisiones de rutas y mapa de instalación están en §F. El código implementa localmente el paso 0 con parte de ese contrato; la derivación de `<raíz pública>` con `dirname(__DIR__, 3)` ya está en `installer.php`, mientras que la lectura/validación del mapa `CRM_INSTALL_HOME_V2` (`routes.public_root`), el `preflight.php` sin inferencias de layout, el bloqueo HTTP y el empaquetado versionado siguen pendientes de implementación (§3.2).
> **Actualización documental — 2026-12-25:** el contrato de rutas se alineó a la **Opción A versionada**: la entrada pública de fase 2 es `<raíz pública>/releases/<versión>/instalador2/installer.php`, que deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2` y valida que `routes.public_root` coincida con la raíz derivada. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`; el servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por su propio contrato. `WWW/instalador1/instalador.php` ya implementa localmente el mapa `CRM_INSTALL_HOME_V2`, la confirmación de rutas y el enlace versionado, y se compila con `scripts/compilar_instalador1.php` (constante `CRM_INSTALL1_VERSION` tomada de `version.json`). Estos cambios locales se publicaron después en el commit `107f25f` (mapa `V2` de instalador1 y enlace versionado); al 2026-12-25 la punta verificada de `main` es `8e1755f`, con el paso 0 de instalador2 publicado desde `7ca0f6c` (§3.1 y §12).
> **Estado de cierre publicado — 2026-12-24:** el paso 0 (instalador2) y el retiro de base de datos/`db_reviewed.json`/handoff (instalador1) se publicaron en `main` con el commit `7ca0f6c` (`origin/main`). La documentación de `AGENTS.md` (autorización `CAMBIAR DIRECTIVAS`), `docs/`, `agents/`, `skills/`, `specs/`, `dev_state/manuals/`, `HOME/crm/app/readme.md` y `HOME/crm/current/readme.md` se actualizó y publicó en el mismo commit. El contrato de mapa `CRM_INSTALL_HOME_V2` y las constantes de Laravel siguen documentados; instalador1 lo implementa localmente y la adaptación de instalador2/Laravel está **pendiente de implementación en código**; `temp/env_hjl` quedó fuera del commit.
> **Actualización — 2026-12-26:** `HOME/crm/app/` quedó como **fuente única** y se sincronizó `HOME/crm/current/` desde ella (commit `d705467`, publicado en `main`); ambos árboles son idénticos (excluyendo `node_modules/`, `vendor/` y `storage/`) y `HOME/crm/current/version.json` ya incluye `"desarrollo": true`. Quedan resueltas las referencias de §3.2 y §7 a la divergencia `app`/`current` y a la falta de `desarrollo` en `current`; siguen pendientes la migración al mapa `V2`/constantes y el empaquetado. Punta verificada de `main`: `3a13d8d`.
> **Commits posteriores en `main` (2026-12-25):** `107f25f` (mapa `V2` de instalador1 y enlace versionado), `6f14c13` (higiene de Git y retiro de material privado del repositorio), `4194221`, `f30b4e9`, `90c4413` y `3b903e9` (fichas, estado, directivas, archivos estándar y CI de GitHub), `a6ebf60`/`c6b9ba1`/`1bdb88f` (renombrado a `GLO_BRANCHES`, `DIVISION_ID` y clientes por sucursal), `3fcc16f`/`f57a87b`/`f8f4955` (pruebas, ejemplos de configuración y dump), `ba88164` (actualización de dependencias) y `f46ed58` (inclusión de `vendor/` y `node_modules/`), `c5b8917` (diagnóstico de pruebas en el CI), `f243897` (directivas de `temp/` y datos sensibles en GitHub) y `8e1755f` (empaquetado de ZIP, Laravel y GitHub Actions documentados). Punta verificada de `main`: `8e1755f`.
> **Cuestionario asociado:** las decisiones no definidas detectadas aquí se listan en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`; las preguntas abiertas de cierre están en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` y las mejoras en `dev_state/improvements/2026-12-24-mejoras-rutas-documentacion.md`.

## 1. Propósito y alcance

Consolidar todo lo que debe hacer **instalador2**, su relación con **instalador1**, con el despliegue de la aplicación CRM en Laravel y con el cierre de la instalación.

- **Fase:** posterior a instalador1. Se ejecuta después del cierre de la fase 1.
- **Ubicación de archivos:** en despliegue, la entrada pública versionada es `<raíz pública>/releases/<versión>/instalador2/installer.php` (misma raíz pública que `instalador.php`); en el repositorio, `WWW/instalador2/` como origen/empaquetado (conserva `index.php` como selector de releases y `releases/<versión>/`). El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`.
- **Tecnología:** PHP nativo, compatible como mínimo con PHP 8.0; **no es Laravel** y no depende de Composer, Livewire ni Vite. Puede contener varios archivos PHP nativos.
- **Alcance de este documento:** instalador2 completo e integración con instalador1 y CRM.
- **Límite de fuentes:** se revisó documentación vigente y código del repositorio en modo lectura. Las referencias históricas contradictorias se señalan como conflictos o pendientes, no como hechos.

## 2. Fuentes consultadas

- `AGENTS.md` (secciones 1–13).
- `docs/desarrollo/directivas/instalador/README.md`.
- `docs/desarrollo/directivas/instalador/01_localizacion_privada.md`.
- `docs/desarrollo/directivas/instalador/01_acceso.md`.
- `docs/desarrollo/directivas/instalador/02_env.md`.
- `docs/desarrollo/directivas/instalador/03_crypto.md`.
- `docs/desarrollo/directivas/instalador/04_base_de_datos.md` a `10_verificacion_y_cierre.md`.
- `docs/desarrollo/directivas/instalador/validacion_instalacion_previa.md`.
- `docs/desarrollo/directivas/instalador/estado_configuracion_instalador1.md`.
- `docs/desarrollo/directivas/instalador/estado_integracion_pasos_2_3.md`.
- `docs/estructura_directorios_crm.md`.
- `docs/manual_instalacion.md`.
- `agents/instalador_dos_niveles.md`.
- `skills/crm-installer/SKILL.md`.
- `specs/preguntas_resueltas_instalador_backups.md`.
- `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` (consolida las preguntas de instalador; los archivos de origen fueron retirados el 2026-12-26).
- `dev_state/improvements/2026-12-24-mejoras-rutas-documentacion.md`.
- `docs/desarrollo/modulos/instalador/README.md`, `docs/desarrollo/modulos/instalador/funciones/instalador2_paso0.md`, `docs/desarrollo/modulos/instalador/procesos/diagnostico_preliminar.md`.
- `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` (consolida el cuestionario). Los snapshots temporales `temp/snapshot_github_2026-12-25.md` y `temp/instalador markdowns/snapshot_instaladores_2026-12-25.md` fueron retirados el 2026-12-26. La cita anterior a `temp/rutas_sin_adivinanza_brainstorm.md` se retira: ese archivo no existe en el repositorio.
- `dev_state/manuals/empaquetado_github_actions_2026-12-25.md`, `dev_state/manuals/verificacion_github_seguridad_2026-12-25.md`, `dev_state/manuals/notas_de_desarrollo.md`, `dev_state/manuals/instalador_estado_2026-11-30.md`.
- `dev_state/improvements/2026-12-25-propuesta-adecuacion-github.md`.
- `docs/manual_proyecto.md`, `README.md`.
- `.github/workflows/ci.yml`, `.github/workflows/empaquetar-crm.yml`.
- `config_files_examples/env_testing_expample.txt`, `config_files_examples/crypto_example.txt`, `config_files_examples/home_dir_example.php` (ejemplos sin claves reales).
- `AGENTS.md` (actualizado el 2026-12-24 y corregido el 2026-12-25 con autorización `CAMBIAR DIRECTIVAS`; §5.5 mapa de instalación y rutas de Laravel y contrato versionado).
- Código revisado en solo lectura:
  - `WWW/instalador2/index.php` (selector de releases en el repositorio).
  - `WWW/instalador2/releases/0.0.2/installer.php`, `preflight.php`, `security.php`, `version.json`.
  - `WWW/instalador2/source/preflight.php` y `security.php` (retirados el 2026-12-25 por ser duplicados de la release).
  - `WWW/instalador1/instalador.php` (mapa `V2`, rutas confirmadas, enlace versionado y cierre de fase 1).
  - `scripts/compilar_instalador1.php` (compilación de `CRM_INSTALL1_VERSION` desde `version.json`).
  - `WWW/crm/index.php` y `WWW/crm/app/index.php`.
  - `HOME/crm/app/bootstrap/app.php`, `routes/web.php`.
  - Estructura de `HOME/crm/`, `WWW/` y `version.json`.
  - `.github/workflows/ci.yml` y `.github/workflows/empaquetar-crm.yml`.
  - `HOME/crm/app/version.json` y `HOME/crm/current/version.json`.

## 3. Estado verificado en el repositorio (solo lectura)

### 3.1 Existente e implementado localmente

| Elemento | Evidencia observada |
| --- | --- |
| Entrada pública de fase 2 | En despliegue, la entrada es `<raíz pública>/releases/<versión>/instalador2/installer.php` (Opción A versionada). En el repositorio, `WWW/instalador2/index.php` permanece como selector de la release de mayor versión válida bajo `WWW/instalador2/releases/<versión>/` usando `version.json` (`version` coincidente y `desarrollo` booleano), rechaza enlaces simbólicos, exige `installer.php`; responde `503` si no hay release válida. |
| Instalador1 | `WWW/instalador1/instalador.php` (2287 líneas, SHA-256 `eacb46f230c037992f730845cd0f493b046c513a6866ece9ff108e7076476595`) con `const CRM_INSTALL1_VERSION = '0.0.2';`. `scripts/compilar_instalador1.php` inyecta la versión de `version.json` y exige que exista `WWW/instalador2/releases/<versión>/installer.php`. |
| Release local | `WWW/instalador2/releases/0.0.2/` con `installer.php` (893 líneas, SHA-256 `86877c2ca082a0fa2f8159f59e267396f86ce52b4d505c9266ba23a651142ab7`), `preflight.php` (34 líneas, `699389053b730039b271a194acb71fc36820fa09b9552d9c0fea24abffcd1de8`), `security.php` (60 líneas, `2944347d1015f89923b137fa5ae5ef3afbcb76d06162b23e81759adca85375be`) y `version.json` (`version: 0.0.2`, `desarrollo: true`, `d804cd1139906404935afeb02ad105882070242d257eaf0111049cb7914b0f93`). La copia de trabajo `WWW/instalador2/source/` (su `preflight.php` divergía solo en un comentario, SHA-256 `751f1540fd972a5e8138911fe489223a91e7f82c7e0dc77d07e55459175f8319`) se retiró el 2026-12-25 por ser duplicado de la release. |
| Control de acceso local del paso 0 | `installer.php` exige HTTPS, sesión propia `__Host-Installer2SessionID` (`Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/`), valida `home_dir.php`, `.env` y `.crypto`, emite/consume clave privada `installer2_*.key` con caducidad de 15 minutos y bloqueo persistente de 3 intentos/30 minutos en `installer2_throttle.json`. Ya no usa `installer1_handoff`. La derivación de la raíz pública ya está implementada con `dirname(__DIR__, 3)` en `crm_install2_home_dir_path()`; lo pendiente es que la lectura exige `CRM_INSTALL_HOME_V1` y no valida el formato `CRM_INSTALL_HOME_V2` ni `routes.public_root` (§5.4). |
| Cabeceras de seguridad | `Cache-Control: no-store…`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, CSP restrictiva. |
| Diagnóstico preliminar | `preflight.php` implementa `crm_preflight($root)` en modo solo lectura; comprueba PHP 8.4+, extensiones (`pdo_mysql`, `openssl`, `mbstring`, `json`), `current`, `vendor/autoload.php`, `bootstrap/app.php`, `.config/.env`, almacenamiento, caché de bootstrap y `version.json`. Aún usa rutas inferidas, no el mapa. |
| Utilidades de desarrollo | `security.php` implementa lectura validada de `version.json` y `desarrollo.json`, exigencia de `desarrollo: true`, hash Argon2id, permiso privado sin bits de mundo/grupo, y lista de operaciones habilitadas. |
| `installer1_handoff` | Su lectura/emisión de fase 2 fue retirada localmente; instalador1 conserva la marca interna de sus flujos y la clave de confirmación. |
| Aplicación Laravel | Existe base en `HOME/crm/app/` y `HOME/crm/current/`: login, cambio de contraseña, selección de sucursal, usuarios, grupos, permisos y auditoría básica. `bootstrap/app.php` aún calcula entorno, storage y ruta pública con heurísticas (`basename(...) === 'releases'`, `public_html/crm`, `shared/storage`); debe migrar al contrato de mapa y constantes (§5.4). |
| Entrada CRM | `WWW/crm/index.php` existe como portal con enlaces a `/crm/app/index.php` y `../instalador1/instalador.php`. `WWW/crm/app/index.php` aún prueba candidatos `$base/crm` y `$base/HOME/crm`; debe migrar a la lectura del mapa desde la raíz pública. |
| Verificación de Laravel 13.48.0 | Prueba aislada el 2026-12-24: `useEnvironmentPath`, `loadEnvironmentFrom`, `useStoragePath` y `usePublicPath` aceptaron rutas externas y `LoadEnvironmentVariables` cargó un `.env` externo ficticio. No fue prueba HTTP/CLI completa. |
| Workflows | `.github/workflows/ci.yml` (push/PR a `main` y `workflow_dispatch`; servicio `mariadb:10.6`; PHP 8.4 con `shivammathur/setup-php@v2`; importa `database/computacioncom_crm.sql` en `crm_service_test`; ejecuta `php artisan test` con paso de diagnóstico y publica `reportes-pruebas`) y `.github/workflows/empaquetar-crm.yml` (`workflow_dispatch`; genera `dist_maestro/` y sube el artifact `paquete-crm-listo`). No hay tags, Releases ni `checksums.txt`. |
| Seguridad de GitHub | Verificada manualmente el 2026-12-25 (`dev_state/manuals/verificacion_github_seguridad_2026-12-25.md`): repositorio privado, ruleset `AI RULE` activo sobre `main` (PR con 1 aprobación, check `tests`, bloqueo de force-push y de borrado), secret scanning y push protection activos, permisos de Actions de solo lectura, colaboradores/deploy keys/webhooks/secrets vacíos. |
| Publicación y documentación | Paso 0 de instalador2, retiro de base de datos de instalador1 y documentación publicados en `7ca0f6c` (2026-12-24); mapa `V2` de instalador1 y enlace versionado publicados en `107f25f`. Punta verificada de `main` al 2026-12-25: `8e1755f`. `temp/` está excluido de Git (`.gitignore`: `/temp/`); `temp/env_hjl` no se publicó. |

### 3.2 Pendiente, ausente o no verificado

- **Mapa de instalación y entradas versionadas (§5.4):** `WWW/instalador1/instalador.php` implementa localmente el mapa `CRM_INSTALL_HOME_V2`, la confirmación de `routes.public_root`/`routes.public_url_path` y el enlace versionado; `scripts/compilar_instalador1.php` inyecta `CRM_INSTALL1_VERSION` desde `version.json`. **Pendiente:** adaptación de instalador2 (`installer.php`, `preflight.php`, `security.php`) a `CRM_INSTALL_HOME_V2` (la derivación `dirname(__DIR__, 3)` ya está en `installer.php`; falta la lectura/validación del mapa y de `routes.public_root`); entrada pública de CRM y `bootstrap/app.php` todavía usan inferencias de layout; bloqueo HTTP de archivos internos de `releases/<versión>/instalador2/` y alineación del empaquetado/entradas públicas versionadas.
- **Empaquetado real de los ZIP (verificado el 2026-12-25):** `instalador.zip` empaqueta todo `WWW/instalador2/` en lugar del contenido de `WWW/instalador2/releases/<versión>/` en la raíz; `crm.zip` empaqueta `HOME/` y `WWW/crm/` completos, incluidos `node_modules/` y la copia duplicada `HOME/crm/current/`. No se genera `checksums.txt` ni el layout versionado, y no hay tags ni Releases (`dev_state/manuals/empaquetado_github_actions_2026-12-25.md` §4-§5).
- **Layout de despliegue ausente en el repositorio:** no existe todavía `<raíz pública>/instalador.php` ni `<raíz pública>/releases/<versión>/instalador2/`; `WWW/instalador1/` y `WWW/instalador2/` son ubicaciones de origen/empaquetado. La entrada de instalador2 ya calcula `dirname(__DIR__, 3)`, pero aplicada a esa ubicación de repositorio resuelve `WWW/`, no una raíz pública real.
- **Estado del CI:** `ci.yml` importa el dump en `crm_service_test` y ejecuta `php artisan test` con un paso que publica el diagnóstico cuando falla. El último resultado conocido de `main` figura como fallido en «Ejecutar pruebas» según el snapshot temporal de GitHub del 2026-12-25 (documento retirado el 2026-12-26); no es verificable sin token o `gh`.
- **Documentos temporales de referencia:** `temp/rutas_sin_adivinanza_brainstorm.md` (citado como fuente) no existe, y los snapshots de `temp/` describen `1bdb88f` como punta y el repositorio como público, lo que no corresponde al estado verificado del 2026-12-25 (§12).
- El **wizard completo de instalador2** y sus módulos/pasos no existen en el código revisado.
- La release `0.0.2` de instalador2 implementa el paso 0 y, tras autorizar, ejecuta el diagnóstico de solo lectura; el wizard completo sigue pendiente.
- Despliegue de `crm.zip` en las ubicaciones definitivas, validación de hashes, protección contra conflicto/sobrescritura y rollback: no implementado en instalador2.
- El **Paso 2 de verificación** de instalador1 (archivo exacto creado manualmente, un solo uso, 15 minutos, consumo) está definido pero pendiente de implementar.
- La creación/ajuste de `WWW/crm/index.php` como redirección al ingreso versionado está pendiente según documentación.
- Configuración de proxy, base de datos/schema, división y sucursal, configuración general, usuarios/permisos, notificaciones/respaldo y verificación final dentro de instalador2: no implementados en el código revisado.
- Limpieza/verificación final de permisos (`o-w`) desde instalador2: no implementada en el código revisado; documentada como obligatoria.
- Pruebas funcionales en hosting/HTTPS real, proxy, permisos efectivos, recuperación de claves y arranque completo de Laravel: no acreditadas.
- `HOME/crm/current/version.json` **ya contiene** el booleano `desarrollo` (sincronizado con `app` el 2026-12-26, commit `d705467`); las cuatro copias (raíz, release de instalador2, `app` y `current`) coinciden. Ver §12.

## 4. Principios y límites obligatorios

1. **PHP nativo:** instalador2 no carga Laravel, Composer, vendor, Livewire ni Vite para su propio funcionamiento.
2. **Preservación:** no sobrescribir configuraciones, claves, secretos, archivos existentes ni datos sin autorización. Un fallo de lectura no habilita regenerar ni reemplazar.
3. **Sin operaciones destructivas:** prohibidos `DROP`, `TRUNCATE`, `migrate:fresh`, borrados masivos, recreación de bases o cambios de esquema sin autorización SQL separada, respaldo y pruebas previas.
4. **Seguridad:** HTTPS, sesión segura, CSRF, autorización, límites de intentos, prevención de repetición, escape de salida (`htmlspecialchars(..., ENT_QUOTES, 'UTF-8')`), errores sin trazas ni secretos.
5. **Secretos:** no mostrar ni registrar contraseñas, claves, tokens, credenciales, IV ni contenido de `.env`/`.crypto` fuera de las excepciones expresamente aprobadas para pantallas de instalación.
6. **Sin SQL/commandos arbitrarios:** instalador2 no acepta SQL libre ni comandos del sistema enviados por el usuario.
7. **Idempotencia y reanudación:** cada módulo debe poder retomarse sin duplicar efectos; conservar lo válido y pedir solo lo faltante.
8. **Integridad y evidencia:** no declarar completada la instalación si falla una verificación obligatoria o la limpieza de permisos.

## 5. Entrada, selección y acceso

### 5.1 Entrada pública y releases

- La URL pública de fase 2 es `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php` (por ejemplo `https://sitio/crm/releases/0.0.2/instalador2/installer.php`), construida por instalador1 desde `routes.public_url_path` confirmado y la versión compilada (`CRM_INSTALL1_VERSION`); no se fija dominio ni subdirectorio en código.
- La entrada pública versionada es `<raíz pública>/releases/<versión>/instalador2/installer.php`; `<raíz pública>` es el directorio que contiene `instalador.php`, `releases/<versión>/instalador2/installer.php`, las entradas públicas de CRM en `releases/<versión>/` y `.config/home_dir.php`. La entrada deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni uso de `REQUEST_URI`/`SCRIPT_NAME`, y lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2`. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`.
- En el repositorio, `WWW/instalador2/index.php` permanece como selector de releases; el empaquetado debe alinearse para generar la distribución pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php`. Las releases de repositorio bajo `WWW/instalador2/releases/<MAJOR.MINOR.PATCH>/` deben conservar `version.json` válido (`version` igual al directorio y `desarrollo` booleano) y no ser enlaces simbólicos.
- La versión seleccionada debe ser coherente con la versión del paquete/instalación cuando corresponda.
- El acceso HTTP debe permitirse únicamente a `installer.php` dentro de `releases/<versión>/instalador2/`; el servidor debe denegar el acceso directo a `security.php`, `preflight.php`, `version.json` y demás archivos internos. Las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por su contrato público. La release no expone rutas ni configuración y valida el mapa `CRM_INSTALL_HOME_V2` antes de continuar.

### 5.2 Paso 0 aprobado: autorización independiente con clave privada en archivo

> **Decisión aprobada el 2026-12-24 (ver `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` §D).** Reemplaza el handoff `installer1_handoff`. Implementado localmente en `WWW/instalador2/releases/0.0.2/installer.php`; la lectura y validación del mapa `CRM_INSTALL_HOME_V2` desde la entrada versionada (§5.4) sigue pendiente, aunque la derivación de la raíz con `dirname(__DIR__, 3)` ya está en el código.

- **Independencia de fases:** instalador1 e instalador2 operan con sesiones PHP independientes. Instalador1 deja de emitir `installer1_handoff` al cerrar la fase 1 y de usarlo para transferir a fase 2; conserva la marca interna para sus flujos `clean`/`existing_confirmed` y la clave de confirmación para reinstalaciones. Al cerrar la fase 1 solo redirige a instalador2.
- **Sesión propia:** instalador2 usa su propia cookie/sesión, `__Host-Installer2SessionID` (ver §5.3), y no reutiliza ni destruye la sesión de instalador1.
- **Resolución de raíz pública y HOME sin sesión de instalador1:** la definición es `__DIR__/.config/home_dir.php` junto al archivo único de instalador1 colocado en `<raíz pública>/instalador.php` (por ejemplo `/var/www/html/crm/instalador.php` → `/var/www/html/crm/.config/home_dir.php`). Instalador2 no busca `.config/home_dir.php` en directorios superiores: su entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva la raíz con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin `REQUEST_URI`/`SCRIPT_NAME`, y lee `<raíz pública>/.config/home_dir.php`. Debe ser un archivo regular, legible, sin enlace simbólico, de formato `CRM_INSTALL_HOME_V2`, con `routes.public_root` coincidente con la raíz derivada y `home` (raíz privada) absoluto y existente.
- **Requisitos previos a emitir la clave:** antes de emitir cualquier clave, instalador2 exige y valida estructuralmente todos estos artefactos de fase 1:
  - `<raíz pública>/.config/home_dir.php` (`__DIR__/.config/home_dir.php` junto a instalador1): formato `CRM_INSTALL_HOME_V2` con `home`, `config_dir`, `routes.public_root`, `routes.document_root`, `routes.public_url_path`; `routes.public_root` debe coincidir con la raíz pública resuelta por la entrada. Los campos de despliegue (`storage_dir`, `releases`, `active_release`) son obligatorios cuando correspondan a la fase de instalación2; su ausencia no se completa por inferencia.
  - `<config_dir>/.env` (por defecto `<HOME>/.config/.env`): archivo legible, sin enlaces simbólicos, con `APP_KEY` válida basada en base64 de 32 bytes y sin valores `APP_KEY` duplicados en conflicto.
  - `<config_dir>/.crypto` (por defecto `<HOME>/.config/.crypto`): archivo legible, sin enlaces simbólicos, JSON con formato `CRM_CRYPTO_V1`, algoritmo `aes-256-gcm`, `active_key_id` de 8 hexadecimales y clave activa decodificable de 32 bytes.
  - No se exige `db_reviewed.json`: su creación, validación y compuerta fueron retiradas de instalador1 y de los requisitos de instalador2 (P-27 resuelta).
  - Si falta o no es válido alguno de los tres artefactos, instalador2 muestra el estado sin exponer contenido sensible y **no emite clave**.
- **Emisión automática:** al abrir instalador2 y superar la validación anterior, se genera automáticamente una clave aleatoria de 32 bytes (64 caracteres hexadecimales) en `<config_dir>/install/installer2_YYYYMMDD_HHMMSS_<8hex>.key` (por defecto `<HOME>/.config/install/...`), con permisos restrictivos `0600` y sin enlaces simbólicos. La pantalla muestra únicamente la ruta/nombre lógico del archivo, nunca la clave.
- **Claves previas:** antes de emitir una clave nueva se intenta eliminar todo archivo previo `installer2_*.key` del directorio privado de instalador2, dejando una sola clave activa.
- **Vigencia de la clave:** vence a los **15 minutos desde su emisión**. Si no se valida dentro del plazo, se intenta eliminar; al recargar instalador2 se revalidan los artefactos de fase 1 y se emite una clave nueva.
- **Validación:** exige HTTPS, CSRF, comparación en tiempo constante y nunca acepta la clave por URL. **Tres (3) intentos fallidos** invalidan la clave actual y activan un **bloqueo persistente de 30 minutos** en `<config_dir>/install/installer2_throttle.json` (por defecto `<HOME>/.config/install/installer2_throttle.json`; formato `CRM_INSTALL2_THROTTLE_V1`, `blocked_until` UTC y `failed_at`, permisos `0600`, escritura atómica y eliminación al vencer); nuevas sesiones siguen bloqueadas hasta cumplir los 30 minutos.
- **Consumo:** al validar correctamente se intenta eliminar el archivo de clave, se regenera el ID de sesión propia y se autoriza la sesión. Si falla la eliminación de la clave validada o de claves previas, **no se aborta la instalación**: se muestra un aviso seguro con el nombre/ruta para que el usuario las elimine manualmente; las claves vencen a los 15 minutos.
- **Caducidad de la sesión autorizada:** la autorización dura **15 minutos de inactividad**, renovables con cada interacción autenticada del usuario. Al caducar, se revalidan los artefactos de fase 1, se emite automáticamente una clave nueva y se solicita ingresarla de nuevo.
- **Protección:** claves, contenido de `.env`/`.crypto`, credenciales y tokens nunca se muestran ni registran en logs, auditoría o mensajes de error. La clave de confirmación de instalador1 se conserva para reinstalaciones; `installer1_handoff` se elimina por completo del flujo de fase 2.

### 5.3 Sesión y cabeceras

- HTTPS obligatorio; denegar por defecto si no se puede verificar.
- Cada instalador tiene sesión independiente: instalador2 usa la cookie `__Host-Installer2SessionID`, `Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/`, sin `Domain`; `session.use_strict_mode=1`, `use_only_cookies=1`, `use_trans_sid=0`. No reutiliza ni destruye la sesión de instalador1.
- Regenerar ID de sesión en transiciones de autorización/cierre.
- Cabeceras sin caché y de protección (`nosniff`, `DENY`, CSP restrictiva).
- No confiar en `X-Forwarded-*` salvo proxy declarado y confiable. El desarrollo local opera sin proxy; la topología de hosting/producción debe verificarse y no suponerse.

### 5.4 Resolución de HOME y rutas — contrato de mapa único

> **Decisiones aprobadas el 2026-12-24 (ver `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` §F).** Reglas objetivo; su implementación en el código está pendiente. El principio es que cada componente lea un único mapa y no adivine rutas.

- **`<raíz pública>`:** directorio físico que contiene todos los componentes públicos del CRM en la misma raíz: `instalador.php` (archivo único de instalador1), `releases/<versión>/instalador2/installer.php`, las entradas y recursos públicos de CRM en `releases/<versión>/` y `.config/home_dir.php`. Está contenida en el DocumentRoot. Ejemplo: `DocumentRoot = /var/www/html`, `<raíz pública> = /var/www/html/crm`, `public_url_path = /crm/`. Si la URL tiene varios componentes, por ejemplo `/sistema/crm/`, la raíz pública es `/var/www/html/sistema/crm`. No se mueven componentes fuera de esa raíz ni se infiere la raíz pública recorriendo segmentos de la URI o directorios ancestros.
- **Detección en instalador1:** `__DIR__` de `instalador.php` **es** `<raíz pública>`. Se compara `realpath(__DIR__)` con `realpath(DOCUMENT_ROOT)` para obtener el camino relativo completo. Si la raíz pública no está contenida en DocumentRoot, el instalador se detiene con un mensaje claro y no inventa una URL. En el paso **Rutas y permisos** muestra `public_root`, `document_root`, `public_url_path` y la URL pública (con HTTPS, por ejemplo `https://<sitio>/sistema/crm/`) y pide confirmación explícita al usuario. `REQUEST_URI` no se usa para deducir la ruta física.
- **Mapa único:** `<raíz pública>/.config/home_dir.php` es la fuente de verdad. Formato objetivo `CRM_INSTALL_HOME_V2`, archivo regular, legible, sin enlace simbólico, permisos `0600`, con respuesta 404 a acceso HTTP directo y denegación de `.config/` a nivel de servidor web. No contiene secretos. **Representación (2026-12-26):** archivo PHP que retorna el array del mapa, precedido por el guard `if (!defined('CRM_INSTALL_MAP')) { http_response_code(404); exit; }`; el lector define `CRM_INSTALL_MAP` y hace `require` (nunca `require_once`). Sin Base64 ni parseo de comentarios. Campos mínimos:

| Campo | Ejemplo | Escritor / uso |
| --- | --- | --- |
| `format` | `CRM_INSTALL_HOME_V2` | Debe validarse estrictamente. |
| `home` | `/home/usuario/crm_privado` | Raíz privada ingresada por el usuario; conservar valor literal. |
| `config_dir` | `/home/usuario/crm_privado/.config` | Directorio de `.env`, `.crypto` e `install/`. |
| `storage_dir` | `<ruta efectiva>` | Almacenamiento escritor por Laravel; lo registra instalador2 al desplegar. El valor concreto se define en el despliegue. |
| `routes.document_root` | `/var/www/html` | `realpath` del DocumentRoot. |
| `routes.public_root` | `/var/www/html/crm` | `realpath` de `<raíz pública>`; debe coincidir con `dirname(__DIR__, 3)` de la entrada versionada de instalador2 y con la raíz de la entrada pública de CRM. |
| `routes.public_url_path` | `/crm/` o `/sistema/crm/` | Camino de URL con barra inicial y final; base para construir enlaces y la URL versionada `releases/<versión>/instalador2/installer.php`. |
| `routes.installer_directory` | `/var/www/html/crm` | `__DIR__` de instalador1. |
| `releases` | `{"0.0.2": {"private":"...","public":"..."}}` | Mapa de versiones desplegadas; lo completa instalador2. |
| `active_release` | `0.0.2` | Versión principal; la define instalador2/despliegue. |
| `remote_ip`, `created_at` | IP o `null`, ISO 8601 UTC | Metadatos existentes; conservar. |

- **Instalador2:** su entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni uso de `REQUEST_URI`/`SCRIPT_NAME`; lee `<raíz pública>/.config/home_dir.php`, valida el formato `CRM_INSTALL_HOME_V2` y que `routes.public_root` coincida con la raíz derivada. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por su contrato público. **Estado actual:** `WWW/instalador2/releases/0.0.2/installer.php` ya deriva la raíz con `dirname(__DIR__, 3)`, pero aún lee `CRM_INSTALL_HOME_V1` y no valida `routes.public_root`; la lectura del mapa `V2`, el bloqueo HTTP y el empaquetado versionado están pendientes de implementar y verificar.
- **Laravel web:** la entrada pública (por ejemplo `<raíz pública>/index.php` o `<raíz pública>/<versión>/index.php`) lee el mismo mapa desde una ruta relativa fija a su ubicación (`__DIR__` o `dirname(__DIR__)`), valida `routes.public_root` contra la raíz calculada, resuelve la release con `releases`/`active_release` y define constantes antes de cargar `vendor/autoload.php` y `bootstrap/app.php`: `CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` (directorio público efectivo de la release) y `CRM_PUBLIC_URL_PATH`. `bootstrap/app.php` usa esas constantes con `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`; no usa `dirname`/`basename` para adivinar el árbol, `public_html` ni `shared/storage`. Los archivos `config/*.php` de Laravel permanecen dentro de la release.
- **Laravel CLI:** `artisan` y los demás puntos de entrada (colas, pruebas) deben cargar el mismo mapa mediante el layout fijo de la release privada o una ruta privada generada; definen las mismas constantes antes de `bootstrap/app.php`. Si un punto de entrada no puede resolver el mapa, falla de forma controlada; no busca rutas alternativas.
- **Caché de configuración:** si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras cambiar `.env`, rutas o storage hay que limpiar y regenerar la caché. `storage_dir` y su subestructura (`framework/views`, `framework/sessions`, `framework/cache`, `logs`) deben existir y ser escribibles. El `public path` debe apuntar al directorio donde están los assets compilados de la release.
- **Instalación previa:** en una instalación previa, instalador1 lee de `home_dir.php` únicamente lo necesario antes de autorizar; no infiere HOME desde nombres de usuario, `$_SERVER['HOME']`, `getenv('HOME')`, `~` ni vecinos. Un `home_dir.php` de formato anterior o con campos obligatorios ausentes se considera incompleto: no se completa por suposición ni se sobrescribe automáticamente.
- Mostrar rutas relativas al DocumentRoot y rutas físicas resueltas antes de actuar, sin asumir mapeos del hosting.

### 5.5 Modo desarrollo y recuperación

- Solo si `version.json` del release activo tiene `desarrollo === true` y existe `desarrollo.json` privado válido (permisos restrictivos, `habilitado: true`, hash Argon2id, operaciones booleanas permitidas) puede habilitarse recuperación.
- `false`, ausencia o error **deniegan** por defecto.
- En producción se ignora completamente `desarrollo.json` y se excluyen rutas/código de recuperación del paquete.
- Operaciones previstas: creación/recuperación de `GLOBAL_ADMIN`, desbloqueo, cierre de sesiones, diagnóstico, limpieza de caché, verificación de directorios, errores e instalación. Cualquier ampliación o recorte requiere definición; ver cuestionario.

## 6. Flujo y módulos de instalación2

> **Estado documental:** el orden de módulos de instalador2 está marcado en el README como pendiente de listar/proponer y aprobar. La tabla siguiente consolida los pasos documentados (2 a 10) y su estado; la asignación definitiva de responsabilidades entre instalador1 e instalador2 debe aprobarse (ver cuestionario).

### 6.1 Módulo de acceso y diagnóstico inicial

1. Resolver `<raíz pública>` en la entrada versionada `releases/<versión>/instalador2/installer.php` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa ni `REQUEST_URI`/`SCRIPT_NAME`, leer y validar `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`, `routes.public_root` coincidente); el servidor permite HTTP solo a `installer.php` dentro de `releases/<versión>/instalador2/` y deniega los archivos internos.
2. Validar artefactos de fase 1 (`home_dir.php`/mapa de instalador1, `.env` y `.crypto` en `config_dir`), emitir la clave privada de instalador2 y validarla en su sesión propia según §5.2; no usar `installer1_handoff` ni exigir `db_reviewed.json`.
3. Mantener HTTPS, sesión independiente `__Host-Installer2SessionID`, CSRF, límites de intentos y anti-repetición.
4. Ejecutar/reutilizar diagnóstico preliminar **de solo lectura** usando las rutas del mapa (`config_dir`, `storage_dir`, `releases`), no valores inferidos.
5. Revisar qué está completo, incompleto o ausente en cada módulo.
6. Si falta algo, mostrar resumen sin contraseñas/claves y solicitar solo lo faltante, un módulo por paso.
7. Guardar cada módulo al terminarlo para permitir retomar.
8. Rechazar repetición no autorizada de pasos ya cerrados.

### 6.2 Módulo .env y APP_KEY

- Ruta privada: `<config_dir>/.env` según el mapa (`<HOME físico del CRM>/.config/.env` por defecto).
- Verificar PHP, extensiones, directorios, permisos y generación aleatoria segura.
- Buscar configuración/clave existentes, incluidas ubicaciones anteriores en transición (`HOME/crm/shared/.env`); no mover ni sobrescribir automáticamente.
- Si existe `APP_KEY` válida, conservarla. Si hay varias claves distintas o una existente no se puede validar, detenerse sin sustituir.
- Solo en instalación nueva y sin clave conservable, generar `APP_KEY` adecuada a Laravel.
- Preservar ajustes desconocidos; registrar solo valores disponibles; no exponer claves.
- `APP_URL` dinámica derivada de la solicitud, terminada en `/index.php`, apuntando al ingreso versionado.
- Permisos restrictivos (`0600`), fuera de `public_html` y releases.
- Validar formato y uso efectivo por Laravel; comprobar caché de configuración cuando corresponda.
- La `APP_KEY` solo puede mostrarse en el campo no editable de la pantalla `.env` según la excepción aprobada (actualmente implementada en instalador1).
- **Estado:** implementación local reportada en instalador1; instalador2 debe verificar/conciliar la responsabilidad (pendiente de definición).

### 6.3 Módulo .crypto y claves del CRM

- Ruta privada: `<config_dir>/.crypto` según el mapa (`<HOME físico del CRM>/.config/.crypto` por defecto).
- Formato aprobado `CRM_CRYPTO_V1` (JSON): `format`, `algorithm` aes-256-gcm, `active_key_id` aleatorio de 8 hex, `keys` con valor `base64:<32 bytes>`.
- Clave AES-256 de 32 bytes con aleatoriedad segura; AES-256-GCM, nonce de 12 bytes único por operación con la misma clave, etiqueta de autenticación de 16 bytes; rechazar descifrado si falla autenticación; prohibido IV fijo.
- Si `.crypto` existe, conservarla siempre; si es inválido, ilegible o ambiguo, detenerse sin sobrescribir ni regenerar.
- No mostrar ni registrar claves; requisitos OpenSSL y AES-256-GCM obligatorios.
- Límites de uso, rotación, inventario de datos, custodia, recuperación y respaldo: pendientes de definición.
- **Estado:** implementación local reportada en instalador1; instalador2 debe verificar y conciliar (pendiente de definición).

### 6.4 Módulo Base de datos

- Solicitar/validar configuración de conexión sin exponer credenciales.
- Comprobar conexión, esquema existente y dependencias (incluida verificación de compatibilidad con versiones activas cuando haya varias).
- Conservar todos los datos; cualquier cambio de esquema o carga requiere autorización aplicable, respaldo verificable y pruebas previas.
- No recrear bases, no ejecutar `DROP`/`TRUNCATE`/`migrate:fresh` ni cambios SQL sin autorización.
- Instalador1 no realiza ninguna operación de base de datos ni crea o valida `db_reviewed.json` (retirado el 2026-12-24). La ayuda manual de creación de base, usuario y permisos (Linux/MariaDB, cPanel y phpMyAdmin) se traslada a instalador2, pendiente de implementación y definición del flujo.
- Antes de continuar con integridad, verificar referencias y orfandad conforme a directivas SQL vigentes; no crear restricciones duplicadas; `BRANCH_ID = 0` nunca en columnas con FK de sucursal.
- **Estado:** sin operaciones de base en instalador1; ayuda y validación real de conexión/esquema en instalador2 pendientes de definición.

#### 6.4.1 Paso 2 aprobado (parcial, 2026-12-24; pendiente de implementación)

> **Decisiones E-01 a E-07** (`dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` §E). Preguntas de base de datos suspendidas hasta la próxima sección.

- **Orden:** después de validar la clave del paso 0, instalador2 pasa directamente al paso de base de datos; primero conectividad y luego existencia de la base indicada.
- **PDO obligatorio:** todo acceso a la base de datos se realiza exclusivamente mediante PDO con consultas preparadas y parámetros enlazados; sin concatenación SQL, sin SQL libre y sin escrituras en esta etapa.
- **Conectividad:** comprobar mediante PDO la conexión al servidor MariaDB/MySQL usando `DB_CONNECTION`, `DB_HOST`, `DB_PORT`, `DB_USERNAME` y `DB_PASSWORD` de `<config_dir>/.env`, sin seleccionar base de datos en esta primera comprobación. Si falla, mostrar un error seguro sin credenciales ni trazas y permitir corregir solo los campos `DB_*` de `.env` y reintentar.
- **Existencia:** con PDO y una consulta preparada de solo lectura, consultar `information_schema.SCHEMATA` para verificar si existe exactamente el valor de `DB_DATABASE`. Si no existe, informar y mostrar instrucciones para crearla manualmente, sin crear ni modificar nada en el servidor; permitir corregir `DB_DATABASE` u otros campos `DB_*` y volver a verificar.
- **Creación controlada diferida:** no se implementa todavía la creación controlada de una base vacía con confirmación; queda pendiente para otra sección (P-28).
- **Base existente:** si la base existe, preguntar al usuario si desea conservar esa instalación de base de datos. Si responde que no, no modificar ni borrar nada y mostrar instrucciones, sin continuar automáticamente. Si responde que sí, continuar en un paso posterior con la validación contra el listado de estructura/objetos definidos (pendiente).
- **Interfaz:** pantalla dividida con el listado/tabla de estado de las comprobaciones y el formulario/acciones en el otro lado, incorporando las nuevas comprobaciones al listado general de la instalación.
- **Reordenamiento pendiente (2026-12-24):** el usuario indicó mover la pantalla de ayuda de creación de base de datos a instalador2 y ordenar el flujo como: primero el ingreso, luego comprobar si la base existe; si no existe, ofrecer esa pantalla de ayuda; si existe, continuar al punto de base de datos. El alcance exacto de “el ingreso”, el tratamiento de una base existente y el punto de base de datos quedan pendientes de definición (ver E-08).
- **Pendiente:** P-27 quedó resuelta por retiro de `db_reviewed.json` en ambos instaladores; P-28 (creación controlada y validación de estructura) permanece suspendida hasta la próxima sección.

### 6.5 Módulo División y sucursal

- Verificar la división y la sucursal real requeridas para operar; cotejar el **esquema instalado** antes de operar.
- La documentación señala que el esquema revisado usa `GLO_DIVISIONS` y `GLO_BRANCHES`; existen referencias históricas y un conflicto abierto con `DIVISION_ID`/columnas anteriores. No asumir nombres ni valores sin verificación.
- No usar la vista consolidada (`BRANCH_ID = 0`) como sucursal real ni persistirla en columnas con FK de sucursal.
- No permitir eliminación física de sucursales; deshabilitar mediante `BCH_DISABLED = 1`. Una sucursal deshabilitada solo admite `READ` y `LIST`.
- La sucursal principal de CRM Service se identifica por la combinación documentada `BCH_CRM = 2` y `BCH_HQ = 1` (o el equivalente vigente que resulte de conciliar el esquema); no asumir `BRANCH_ID` fijo.
- Evitar más de una HQ para el CRM correspondiente. Si no puede establecerse, mostrar causa, instrucciones y botón para volver a verificar; no interrumpir abruptamente.
- Confirmaciones destructivas (como vaciado de sucursales) solo con confirmación explícita, autorización y respaldo; prevalecen las reglas de preservación de datos del AGENTS.md.
- **Estado:** pendiente conciliar referencias antiguas del código/esquema y reglas de sucursal principal; no implementado en instalador2.

### 6.6 Módulo Configuración general

- Configurar valores generales tras verificar dependencias, separando valores privados, entorno y datos de la aplicación.
- Validar y conservar configuración anterior ante fallos; almacenar valores globales en `SYS_CONFIG` y por sucursal en `GLO_BRANCH_CONFIG`, con clave única `(CONFIG_ID, BRANCH_ID)` según directivas.
- Recursos obligatorios `COMPANY_________LOGO` y `SERVICE________IMAGE` en `SYS_CONFIG`, validando imágenes y conservando anteriores si falla.
- Paleta predeterminada `PALETTE_BLUE`; paletas aprobadas alternativas; `PALETTE_USER_CHANGE` inicializado en `0` y solo modificable por `GLOBAL_ADMIN`; validar JSON en `CONTENT`.
- Proxy inverso: preguntar si existe; si aplica, solicitar topología, proxies encadenados, IP/CIDR IPv4/IPv6 confiables, encabezados aceptados, hosts públicos autorizados y política ante encabezados inválidos. Sin proxy, ignorar encabezados reenviados; solo aceptarlos desde proxy confiable declarado. Configuración editable luego solo por `GLOBAL_ADMIN` con confirmación y auditoría.
- Directorio privado `archivos_crm` para backups/archivos internos: preferir fuera del área pública; validar con operaciones reales de crear, escribir, leer y eliminar un archivo de prueba; no otorgar permisos generales si pueden evitarse.
- SMTP por sucursal en `SYS_CONFIG`: host, puerto, usuario, contraseña cifrada, seguridad, remitente, nombre del remitente y estado; puerto/seguridad elegibles; predeterminados `465`/SSL-TLS; timeout 30 s, tres reintentos y correo de prueba obligatorio.
- Respaldo: solicitar clave de cifrado de backups y guardarla cifrada en `SYS_CONFIG`; preguntar retención (valor predeterminado 5 días) y tamaño de parte si corresponde a la instalación; preguntar por base temporal de pruebas de restauración, nombre y credenciales (almacenadas cifradas en `SYS_CONFIG`); `CHOICE-BACKUP-001` nivel 1 si se rechaza la prueba.
- Valores efectivos, catálogos, alcance exacto y orden: requieren conciliación (pendiente).

### 6.7 Módulo Usuarios y permisos

- Prever creación inicial protegida de administradores y asignación de grupos, permisos y sucursales usando `SYS_USERS`, `SYS_USER_GROUPS`, `SYS_GROUP_PERMISSIONS`, `SYS_USER_BRANCHES`; no usar indicadores legados (`USER_ROLE`, `es_administrador`, etc.).
- Deben existir siempre al menos **dos** usuarios habilitados con `ROLE = GLOBAL_ADMIN`, `SCOPE = GLOBAL` y permisos globales activos; no asumir IDs fijos. El arranque inicial debe permitir alcanzar ese estado de forma controlada y transaccional (bloqueo, conteo antes/después, rechazo si baja de dos, auditoría).
- Contraseñas nuevas con `PASSWORD_ARGON2ID`; política de 12–128 caracteres con mayúscula, minúscula, número y especial, sin datos identificables ni contraseñas comunes; `REQUIERES_PSW_CHANGE` y `SESSION_VERSION` según directivas; fecha de último cambio en `PASSWORD_CHANGED_AT` pendiente de validación/implementación.
- Códigos de recuperación de administradores globales: conjunto de 10 códigos aleatorios de un solo uso, mostrados una sola vez y guardados solo como hash (discrepancia detectada sobre si son 10 por conjunto o por administrador; ver cuestionario).
- Roles, alcance, permisos por tabla/acción y denegación por defecto según AGENTS.md; toda operación sensible auditada sin secretos.
- **Estado:** pendiente resolver arranque inicial, compatibilidad de sucursales y permisos globales; no asumir implementado.

### 6.8 Módulo Notificaciones y respaldo

- Configurar SMTP con prueba de envío obligatoria; verificar destinatarios/roles administradores conforme a tablas normalizadas.
- Configurar respaldo global, retención, cifrado de archivos y llaves según directivas; verificar que el respaldo/verificación funcione antes de permitir purgas.
- Verificación de restauración: preguntar disponibilidad de base temporal, nombre y credenciales (cifradas); registrar decisión de no probar como `USER_CHOICE` con código `CHOICE-BACKUP-001`.
- Verificar estructura de `archivos_crm` y protección de acceso.
- No implementar programación automática de backups/purgas.
- **Estado:** fases previstas; detalles, políticas y validación en el entorno requieren cotejo.

### 6.9 Módulo Verificación final y cierre

- Comprobar resultados de fases aplicables, dependencias, PDO, tablas requeridas, migraciones/pendientes autorizados, sucursal principal, validez de claves/IV sin mostrarlas, administradores globales, SMTP probado, configuración de respaldo, restricciones de sucursal deshabilitada, registro de rollback y bloqueo del instalador.
- Presentar resumen sin secretos; registrar resultados de pruebas y limitaciones con evidencia.
- **Paso 2 de verificación de instalador1** (archivo con nombre/contenido exactos, un solo uso, 15 minutos, consumo) debe estar resuelto antes de cerrar la transferencia según directivas.
- Impedir repetición no autorizada del instalador; aplicar bloqueo/retiro de acceso al concluir.
- **Limpieza obligatoria de permisos:** retirar `o+w` de los directorios del árbol CRM creados con permisos temporales (`777`: HOME privado, `.config`, `.config/install`, `<directorio instalador>/.config`, etc.), conservar escritura solo en runtime necesario (logs, sesiones, caché, almacenamiento) y verificar cada resultado. No modificar permisos fuera del árbol CRM. **No declarar la instalación finalizada si la limpieza o su verificación falla.**
- **Estado:** pendiente; no implementado en instalador2.

## 7. Despliegue e integración con CRM

- Instalador2 asume el despliegue del paquete de aplicación (`crm.zip`) en las ubicaciones acordadas (estructura objetivo: release privada `HOME/crm/releases/<versión>/` y recursos/entrada públicos `WWW/crm/<versión>/`; estructura objetivo del repositorio: `HOME/crm/app/`, `HOME/crm/current/`, `WWW/crm/`).
- Antes de extraer, validar SHA-256 contra `checksums.txt`; no extraer ZIP cuyo hash no coincida. Conservar `instalador.zip`, `crm.zip` y `checksums.txt`; no borrar automáticamente.
- Al extraer, prevenir path traversal y enlaces simbólicos maliciosos; preservar archivos existentes y detenerse ante conflictos que requieran sobrescritura no autorizada.
- Verificar que la versión pública coincida con la release privada y con `version.json` del release activo.
- Verificar arranque de Laravel sin exponer secretos con las rutas del mapa: autoload/vendor, bootstrap, `config_dir/.env`, `storage_dir`, caché y ruta pública de la release. El bootstrap de Laravel recibe constantes explícitas; no debe calcular `.config`, `storage` ni `public_html` por `dirname`/`basename`.
- Crear/ajustar la entrada general `<raíz pública>/index.php` como redirección al ingreso versionado (pendiente de definición del mecanismo común de versión principal). Las entradas públicas leen `<raíz pública>/.config/home_dir.php` desde su ubicación fija y validan `routes.public_root`.
- Completar en el mapa, al desplegar, `storage_dir`, `releases` (con ruta privada y pública de cada versión) y `active_release`; conservar `home`, `config_dir`, `routes.public_root`, `routes.document_root` y `routes.public_url_path`. Toda actualización del mapa debe ser atómica, con validación previa, permisos `0600` y sin sobrescribir si está incompleto o hay enlaces simbólicos.
- No publicar `vendor/`, `.env`, `.crypto`, `storage/`, configuración, claves ni código privado.
- **Discrepancias de integración detectadas en código actual:**
  - `HOME/crm/app/bootstrap/app.php` y `HOME/crm/current/bootstrap/app.php` quedaron idénticos tras la sincronización del 2026-12-26 (commit `d705467`): ambos usan `basename(...) === 'releases'` junto con `public_html/crm` y `shared/storage`. Sigue siendo una inferencia de layout que contradice el contrato de mapa único (§5.4/§5.5) y su migración a constantes está pendiente.
  - `preflight.php` busca `.config/.env` en `$root/.config/.env` y `shared/storage` en `$root/shared/storage`; debe usar las rutas del mapa (`config_dir`, `storage_dir`, `releases`).
  - `WWW/instalador2/index.php` y `WWW/crm/app/index.php` todavía calculan o prueban rutas por convenciones de repositorio; deben alinearse con `<raíz pública>` versionada y el mapa. `WWW/instalador1/instalador.php` ya implementa localmente el mapa `V2`, las rutas confirmadas y el enlace versionado.
  - `WWW/crm/index.php` no redirige aún al ingreso versionado.
- **Empaquetado verificado (2026-12-25):** `.github/workflows/empaquetar-crm.yml` corre solo con `workflow_dispatch`, compila `instalador.php` y produce `instalador.zip` (todo `WWW/instalador2/`), `crm.zip` (`HOME/` + `WWW/crm/`, incluidos `node_modules/` y la copia duplicada `HOME/crm/current/`) y el artifact `paquete-crm-listo`; no genera `checksums.txt`, no aplica el layout `<raíz pública>/releases/<versión>/` y no publica tags ni Releases (`dev_state/manuals/empaquetado_github_actions_2026-12-25.md` §4-§5).
- La validación en hosting de estas discrepancias es obligatoria antes de considerar integrada la instalación.

## 8. Integración con instalador1 y preservación

- Instalador1 produce: `<raíz pública>/.config/home_dir.php` (mapa `CRM_INSTALL_HOME_V2` con `home`, `config_dir`, `routes.public_root`, `routes.document_root`, `routes.public_url_path`, `installer_directory`, `remote_ip`, `created_at`; junto a instalador1), `<HOME>/.config/install/` con claves, `<HOME>/descargas/`, `.env` y `.crypto` (implementación local). No crea ni valida `db_reviewed.json` (retirado el 2026-12-24). Al cerrar la fase 1 ya **no** emite `installer1_handoff`: redirige a la URL versionada `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`. La versión proviene de `CRM_INSTALL1_VERSION`, inyectada en el empaquetado por `scripts/compilar_instalador1.php` desde `version.json`. Su clave de confirmación para reinstalaciones se conserva.
- Instalador1 en el paso **Rutas y permisos** confirma con el usuario `public_root` y `public_url_path`; registra la confirmación en el mapa. Si `<raíz pública>` no está contenida en DocumentRoot, no continúa.
- Instalador2 produce en el paso 0 su propia clave privada `installer2_*.key` bajo `<config_dir>/install/` (por defecto `<HOME>/.config/install/`) y su registro privado de control del bloqueo de intentos; no reutiliza la sesión de instalador1. Al desplegar la release, completa en el mapa `storage_dir`, `releases` y `active_release` con actualización atómica.
- Instalador2 debe leer lo producido usando únicamente las rutas del mapa ya validadas; no calcular rutas por su cuenta ni sobrescribir sin necesidad ni regenerar secretos.
- Mantener archivos y claves existentes ante errores; cualquier transición desde `HOME/crm/shared/.env` o `home/public_html/` requiere planificación y verificación, sin mover automáticamente.
- Las descargas y los archivos de configuración deben quedar documentados e inventariados para reanudación.

## 9. Errores, auditoría y registro

- No mostrar trazas SQL, rutas internas sensibles, claves, IV, tokens ni contraseñas.
- Usar mensajes claros con código `CATEGORIA-COMPONENTE-NNN` cuando un error impida continuar; distinto formato `CHOICE-...` para decisiones informativas.
- Toda operación sensible debe ser auditable sin secretos; si hay conexión a base, considerar `SYS_AUDIT_LOGS`/`SYS_ERRORLOG` según directivas, distinguiendo errores de auditoría funcional.
- Los `ROLLBACK` deben registrarse en `SYS_ERRORLOG` por conexión/transacción independiente y notificarse al usuario con código seguro.
- El detalle y catálogo definitivo de códigos/registro para instalador2 está pendiente de definición.

## 10. Pruebas y criterios de aceptación

> No se ejecutaron pruebas funcionales en esta revisión documental. Las pruebas mínimas y su evidencia deben registrarse al implementar.

| ID | Escenario | Resultado esperado |
| --- | --- | --- |
| T-01 | Acceso directo a `instalador2/` sin clave válida o con artefactos de fase 1 incompletos | Rechazo seguro; no emite clave si falta o es inválido algún artefacto; sin fuga de información |
| T-02 | Artefactos de fase 1 completos y válidos | Emite automáticamente clave privada, muestra solo ruta/nombre; al validar la clave autoriza sesión propia sin handoff |
| T-03 | Clave vencida (>15 min desde emisión) o incorrecta | Rechazo seguro; si venció se intenta eliminar y al recargar se revalida fase 1 y se emite nueva |
| T-03A | Tres intentos fallidos de clave | Se invalida la clave y se bloquea la emisión/validación 30 minutos de forma persistente entre sesiones |
| T-03B | Sesión autorizada inactiva 15 minutos | Se revalidan artefactos de fase 1, se emite clave nueva y se exige ingresarla; cada interacción autenticada renueva la inactividad |
| T-03C | Sesión de instalador1 existente al entrar a instalador2 | Instalador2 usa `__Host-Installer2SessionID` propia sin reutilizar ni destruir la sesión de instalador1 |
| T-03D | Falla la eliminación de la clave validada o de claves previas | Muestra aviso seguro con nombre/ruta para borrado manual y continúa sin abortar; las claves vencen a los 15 minutos |
| T-03E | Existen claves `installer2_*.key` previas sin usar | Se intenta eliminarlas antes de emitir la nueva; si falla el borrado se avisa y sigue habiendo una sola clave nueva vigente |
| T-04 | HTTPS ausente | Rechazo |
| T-05 | CSRF ausente/incorrecto en POST sensible | Rechazo sin efectos |
| T-06 | Repetición de un paso ya cerrado | Rechazo/bloqueo idempotente |
| T-07 | `.env` existente con `APP_KEY` válida | Se conserva; no se regenera |
| T-08 | `.env` con dos `APP_KEY` distintas o ilegible | Se detiene sin sustituir |
| T-09 | `.crypto` existente válido | Se conserva; estado OK |
| T-10 | `.crypto` inválido/ilegible | Se detiene sin sobrescribir ni regenerar |
| T-11 | Base de datos existente con datos | No se altera esquema/datos sin autorización |
| T-11A | Falla la conectividad PDO con los datos actuales de `.env` | Error seguro sin credenciales; se permite corregir campos `DB_*` y reintentar sin escribir en la base |
| T-11B | La base indicada en `DB_DATABASE` no existe | Se informa y muestran instrucciones; no se crea ni modifica nada en el servidor; se permite corregir datos y volver a verificar |
| T-11C | La base existe y el usuario responde si desea conservarla | Si no: no se modifica/borra nada y se muestran instrucciones; si sí: queda registro para validar estructura en paso posterior |
| T-11D | Acceso a la base de datos en el paso 2 | Todo acceso usa PDO con consultas preparadas y solo lectura; sin SQL concatenado ni escrituras |
| T-12 | Fallo de verificación de sucursal principal | Mensaje de causa, instrucciones y reintento |
| T-13 | Menos de dos `GLOBAL_ADMIN` habilitados | Operación bloqueada/rechazada y auditada |
| T-14 | Archivo ZIP con hash incorrecto o ruta maliciosa | No se extrae; error seguro |
| T-15 | Error de SMTP en correo de prueba | Se informa fallo y no se declara completado |
| T-16 | Permisos `o+w` temporales existentes al finalizar | Se retiran y se verifica; si falla, instalación no se cierra |
| T-17 | `desarrollo: false` o `desarrollo.json` ausente/ inválido | Herramientas de recuperación denegadas |
| T-18 | Producción: rutas/código de recuperación | Excluidos e ignorados; prueba negativa |
| T-19 | Instalación interrumpida en un módulo | Retoma sin duplicar ni corromper configuración |
| T-20 | Prueba en hosting/HTTPS real y proxy declarado | Evidencia documentada; sin suponer topología |
| T-21 | Arranque de Laravel con configuración resultante | Aplicación operativa y login accesible; `.env`, storage y public path tomados del mapa y de las constantes |
| T-22 | Revisión de que nunca se exponen secretos | Logs, pantallas y errores sin contraseñas/claves/IV |
| T-23 | Instalador1 en `/crm` o `/sistema/crm` | `public_root` y `public_url_path` derivados por `realpath` y confirmados; el mapa guarda la raíz correcta |
| T-24 | Instalador1 con raíz pública fuera de DocumentRoot o sin `DOCUMENT_ROOT` confiable | Se detiene con mensaje claro; no inventa URL ni ruta |
| T-25 | Entrada versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` | Deriva la raíz con `dirname(__DIR__, 3)` (desplazamiento fijo de tres niveles), lee `/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2`, valida `routes.public_root` y la coincidencia con la raíz derivada; no busca en ancestros ni usa `REQUEST_URI`/`SCRIPT_NAME` |
| T-26 | Acceso HTTP directo a archivos internos de `releases/<versión>/instalador2/` (`security.php`, `preflight.php`, `version.json`) | Rechazado o impedido por el servidor; HTTP permitido únicamente a `installer.php` dentro de `releases/<versión>/instalador2/`; las entradas y recursos públicos de CRM bajo `releases/<versión>/` rigen su propio contrato |
| T-27 | Laravel web con `.env` y storage fuera de la release | Laravel carga `config_dir/.env`, `storage_dir` y `public path` de la release desde constantes del mapa; no usa `public_html` ni `shared/storage` inferidos |
| T-28 | `php artisan` en la release privada | Carga el mismo mapa y define las mismas rutas; falla controladamente si el mapa falta o no coincide |
| T-29 | Caché de configuración existente al cambiar `.env` o rutas | Se documenta y ejecuta limpieza/regeneración; el comportamiento de caché de Laravel queda verificado |

Criterios de aceptación generales:
- Flujo completo desde instalador1 hasta cierre de instalador2 sin pasos manuales no documentados.
- Cuestionario de indefinidos resuelto para todo lo que condicione seguridad, datos o rutas.
- Evidencia de pruebas registrada; no confundir diseño con implementación.
- Sin regresiones sobre datos existentes ni configuraciones previas.

## 11. Checklist consolidada

### Acceso y seguridad
- [x] Entrada `WWW/instalador2/index.php` que valida releases desde `version.json` (implementado localmente).
- [x] Control de acceso anterior por handoff `installer1_handoff` de 15 minutos retirado de instalador2 (implementado localmente).
- [x] Sesión segura migrada a `__Host-Installer2SessionID`, HTTPS y cabeceras de protección (implementado localmente).
- [x] Paso 0 aprobado implementado: leer el mapa de instalador1 (solo `home`; todavía exige `CRM_INSTALL_HOME_V1`), validar estructuralmente `.env` y `.crypto`, emitir/consumir clave privada `installer2_*.key` y mostrar avisos de borrado manual (implementado localmente y publicado en `7ca0f6c`; falta prueba funcional HTTPS).
- [x] Retirada la validación de base de datos y `db_reviewed.json` de instalador1 y de los requisitos de instalador2 (implementado localmente y publicado en `7ca0f6c`; P-27 resuelta).
- [x] Documentación del contrato de mapa/rutas y del estado actual publicada en `7ca0f6c` (AGENTS, docs, agents, skills, specs, dev_state/manuals y readmes de HOME) y actualizada después (`107f25f`, `f243897`, `8e1755f`). `temp/` no se versiona.
- [x] Seguridad del repositorio verificada y ajustada el 2026-12-25: repositorio privado, ruleset `AI RULE` activo sobre `main`, secret scanning y push protection, Actions de solo lectura (`dev_state/manuals/verificacion_github_seguridad_2026-12-25.md`).
- [x] Bloqueo persistente de 3 intentos fallidos durante 30 minutos en `<HOME>/.config/install/installer2_throttle.json` (`CRM_INSTALL2_THROTTLE_V1`, `0600`, escritura atómica) (implementado localmente; falta prueba funcional).
- [x] Retirada la emisión de `installer1_handoff` al cerrar fase 1 en instalador1 y su lectura en instalador2; se conserva la marca interna de instalador1 para sus flujos `clean` y `existing_confirmed` y la clave de confirmación de instalador1 (implementado localmente).
- [x] Sesión independiente `__Host-Installer2SessionID` con caducidad de 15 minutos de inactividad renovable por interacción (implementado localmente; falta prueba funcional).
- [ ] CSRF, límites de intentos y anti-repetición en todos los pasos del wizard (pendiente).
- [ ] Protección frente a proxy/HTTPS en hosting real con topología verificada (pendiente).
- [ ] `desarrollo.json` y herramientas de recuperación integradas con producción excluida (parcial: helpers aislados; pendiente integración y pruebas).

### Módulos del wizard
- [ ] Lista y orden definitivo de módulos aprobada.
- [ ] Módulo de revisión de estado inicial y resumen sin secretos.
- [x] Diagnóstico preliminar de solo lectura (`preflight.php`) (implementado localmente).
- [ ] Paso 2 aprobado (parcial): comprobar conectividad PDO, existencia de base y pregunta de conservación; PDO preparado y solo lectura.
- [ ] Permitir corrección de campos `DB_*` de `.env` conservando `APP_KEY` y el resto de ajustes (pendiente de conciliar con P-02).
- [ ] Verificación/edición conciliada de `.env` y `APP_KEY`.
- [ ] Verificación/edición conciliada de `.crypto`.
- [ ] Validación real de conexión, esquema y dependencias de base de datos.
- [ ] Módulo de división y sucursal según esquema instalado.
- [ ] Módulo de configuración general (recursos, paletas, proxy, SMTP, `archivos_crm`, backup).
- [ ] Módulo de usuarios y permisos con mínimo dos `GLOBAL_ADMIN`.
- [ ] Módulo de notificaciones y respaldo con prueba SMTP y verificación de backup.
- [ ] Módulo de verificación final y cierre.
- [ ] Paso 2 de verificación de instalador1 implementado/integrado.

### Mapa de instalación y rutas
- [x] `home_dir.php` con formato `CRM_INSTALL_HOME_V2` y campos base `home`, `config_dir`, `routes.public_root`, `routes.document_root`, `routes.public_url_path`, `routes.installer_directory` implementado localmente en instalador1 y publicado en `107f25f` (no validado en hosting). Representación cambiada el 2026-12-26 a `return []` + guard `CRM_INSTALL_MAP` (sin Base64) y publicada en `dc4a6a5`/`3500186`.
- [x] Confirmación de raíz pública y URL en el paso Rutas y permisos de instalador1; rechazo si no está contenida en DocumentRoot (implementado localmente; no validado en hosting).
- [x] Enlace versionado de instalador1 a `releases/<versión>/instalador2/installer.php` con versión compilada por `scripts/compilar_instalador1.php` desde `version.json` (implementado localmente; no verificado en GitHub Actions ni hosting).
- [ ] Entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` con `dirname(__DIR__, 3)`, lectura/validación del mapa `CRM_INSTALL_HOME_V2` y `routes.public_root`; el despliegue versionado no depende de `<raíz pública>/instalador2/index.php`.
- [ ] Servidor: permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `releases/<versión>/` rigen su propio contrato.
- [ ] Empaquetado alineado para generar la disposición pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` y las entradas/recursos públicos versionados de CRM.
- [ ] `preflight.php` y `security.php` usando rutas del mapa en lugar de `$root/current`, `$root/.config` y `$root/shared/storage`.
- [ ] Laravel: entradas públicas leen el mapa y definen constantes; `bootstrap/app.php` usa constantes para `.env`, storage y public path; sin heurísticas `dirname`/`basename`.
- [ ] Laravel CLI/artisan y demás puntos de entrada cargan el mismo mapa; fallo controlado si falta.
- [ ] Documentar y verificar estructura de `storage_dir` y manejo de caché de configuración.

### Despliegue e integración CRM
- [ ] Despliegue seguro de `crm.zip` con validación SHA-256 y protección de sobrescritura.
- [ ] Alinear el empaquetado: `instalador.zip` con el contenido de `WWW/instalador2/releases/<versión>/` en la raíz y `crm.zip` con el layout versionado, sin `node_modules/` ni la copia duplicada `HOME/crm/current/`.
- [ ] Generar `checksums.txt` (SHA-256) y publicar por tag/Release (hoy solo hay artifacts manuales con `workflow_dispatch`).
- [x] Workflows `ci.yml` y `empaquetar-crm.yml` presentes en el repositorio (el empaquetado sigue sin layout versionado).
- [ ] Conservación de descargas y archivos existentes.
- [ ] Verificación de versión pública/privada y `version.json`.
- [ ] Ajuste de `WWW/crm/index.php` como redirección versionada (hoy es un portal estático con enlaces).
- [ ] Conciliación de rutas de `bootstrap/app.php` y `preflight.php` con la estructura objetivo.
- [ ] Completar en el mapa `storage_dir`, `releases` y `active_release` de forma atómica.
- [ ] Prueba de arranque real de Laravel y login.

### Preservación, cierre y permisos
- [ ] Ninguna operación destructiva ni cambio SQL sin autorización.
- [ ] Idempotencia, reanudación y bloqueo tras cierre.
- [ ] Retiro verificado de `o+w` y permisos finales mínimos.
- [ ] Registro de auditoría/errores sin secretos.
- [ ] Evidencia de pruebas T-01 a T-22 (o subconjunto aplicable aprobado).

## 12. Conflictos y puntos que requieren conciliación

| Tema | Evidencia / conflicto | Tratamiento |
| --- | --- | --- |
| Paso 2 de verificación | `estado_configuracion_instalador1.md` dice definido y pendiente; `README.md` línea 47 dice implementado localmente el gate/clave/handoff/cierre; el código revisado no muestra el Paso 2 completo. | Verificar en código y resolver en cuestionario. |
| Responsabilidad de `.env`, `.crypto` y base de datos | README indica que instalador1 ya los implementa localmente; `02_env.md`, `03_crypto.md`, `04_base_de_datos.md` y `manual_instalacion.md` los listan como pasos de instalador2. | Definir alcance exacto de instalador2 (verificar vs editar). |
| Lista/orden de módulos | README: «Módulos: [LISTAR; si no, proponerlos y esperar mi aprobación]». | Aprobar lista final antes de implementar. |
| Nombres de sucursal | `GLO_DIVISIONS`/`GLO_BRANCHES` vs referencias históricas; `BCH_CRM`/`BCH_HQ` vs `DIVISION_ID`/`BCH_HQ`. | Verificar esquema instalado; no asumir. |
| Recaudación de códigos de recuperación | AGENTS.md 8.3.4: conjunto de 10 códigos; skill `crm-installer`: 10 códigos por cada `GLOBAL_ADMIN`. | Resolver cantidad/alcance en cuestionario. |
| Desarrollos de recuperación | `security.php` lee `$root.'/desarrollo.json'`; AGENTS.md 5.4 menciona `home/crm/desarrollo.json` fuera del repositorio; lista de operaciones difiere entre ambos. | Definir ruta exacta y catálogo final. |
| `version.json` de `current` | **Resuelto el 2026-12-26** (commit `d705467`): `HOME/crm/current/version.json` ya tiene `desarrollo: true`; las cuatro copias coinciden. Sigue pendiente que `scripts/increment_version.ps1` preserve `desarrollo`. | Unificado. |
| Rutas Laravel | `bootstrap/app.php` usa `dirname($homePath).'/public_html/crm'` y `basename(...) === 'releases'`; `preflight.php` espera `.config/.env` y `shared/storage` bajo `$root`. | Resuelto en diseño (2026-12-24; Opción A versionada 2026-12-25): mapa único `home_dir.php` (§5.4), entrada versionada `releases/<versión>/instalador2/installer.php` con `dirname(__DIR__, 3)` y constantes en Laravel; implementación de instalador2/Laravel pendiente. |
| Mapa de instalación y raíz pública | No existía contrato único; instalador2 y Laravel recorrían/inferían directorios. | Aprobado mapa único `CRM_INSTALL_HOME_V2` en `<raíz pública>/.config/home_dir.php`; entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` con `dirname(__DIR__, 3)` (Opción A), bloqueo HTTP de archivos internos de `releases/<versión>/instalador2/` y constantes en Laravel; ver §5.4 y `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` §F. Instalador1 lo implementa localmente; instalador2/Laravel/empaquetado pendientes. |
| Permisos finales | Instalador1 deja `.config`, `.config/install` y `<instalador1>/.config` con `0777` temporal; falta definir modo final exacto por SO/usuario y cómo verificar `o-w` en Windows. | Definir política de permisos en cuestionario. |
| Persistencia de estado | El paso 0 ya define reingreso mediante nueva clave tras 15 min de inactividad; sigue sin definirse dónde/durante cuánto se guarda el progreso de los módulos del wizard. | Definir en cuestionario. |
| Autorización del paso 0 | Implementada localmente en instalador2 con clave privada, sesión propia y bloqueo persistente; `installer1_handoff` retirado de la fase 2. | Conservar; falta prueba funcional en HTTPS/hosting. |
| Cierre de fase 1 vs `db_reviewed.json` | Instalador1 ya no crea ni exige `db_reviewed.json`; instalador2 tampoco lo exige para emitir la clave. La ayuda de base de datos se traslada a instalador2. | Resuelto (P-27 resuelta, implementado localmente). |
| Archivo de control de intentos | Resuelto en P-26: `<HOME>/.config/install/installer2_throttle.json`, formato `CRM_INSTALL2_THROTTLE_V1`, `0600`, escritura atómica y limpieza al vencer. | Implementar según §5.2. |
| `archivos_crm` | Ruta exacta, ubicación preferida y transición desde ubicaciones anteriores no definidas. | Definir en cuestionario. |
| `WWW/crm/index.php` | Mecanismo común de selección de versión principal «por definir»; el archivo actual no redirige al ingreso versionado. | Definir en cuestionario. |
| Publicación en GitHub | Paso 0 y documentación publicados en `7ca0f6c`; mapa `V2` de instalador1 y enlace versionado en `107f25f`; dependencias, dump, CI, ejemplos y manuales de empaquetado en commits posteriores hasta `8e1755f` (punta verificada de `main` al 2026-12-25). `temp/` excluido; `temp/env_hjl` fuera de los commits. | Mantener seguimiento en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`. |
| Empaquetado de los ZIP | `instalador.zip` contiene todo `WWW/instalador2/` (sin `installer.php` en la raíz esperada) y `crm.zip` incluye `node_modules/` y la copia duplicada `HOME/crm/current/`; no hay `checksums.txt` ni tag/Release. | Alinear el workflow; ver `dev_state/manuals/empaquetado_github_actions_2026-12-25.md` §4-§5. |
| Documentos temporales desfasados | Los snapshots de `temp/` citan `1bdb88f` como punta y describen el repositorio como público, y el cuestionario §G cita `7ca0f6c` como último registro; el estado verificado al 2026-12-25 es `8e1755f` y repositorio privado con ruleset activo. | Reemplazarlos por un snapshot actual o marcarlos como históricos (fuera del alcance de este documento). |
| Fuente citada ausente | `temp/rutas_sin_adivinanza_brainstorm.md` no existe en el repositorio. | Retirar la cita o localizar el documento antes de usarla. |

Las preguntas concretas, agrupadas para revisión conjunta, están en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`.
