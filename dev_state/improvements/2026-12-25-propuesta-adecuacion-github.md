# Propuesta de adecuación de GitHub al estándar profesional

Fecha: 2026-12-25
Estado: propuesta documental; pendiente de autorización para aplicar cambios.
Alcance: repositorio `CRM_WORK` y configuración de GitHub. No incluye cambios de código funcional, SQL, `version.json` ni publicación remota.

## 0. Cambio de contexto: `CRM_PRIVATE`

El usuario movió `LEGACY/` y `zbaul/` fuera del repositorio, a `../CRM_PRIVATE/`:

```text
0_PGM_PHP/
├── CRM_WORK/                 Repositorio y workspace de agentes
└── CRM_PRIVATE/              Espacio privado fuera de Git y del workspace
    ├── LEGACY/               Material histórico (antes LEGACY/)
    └── zbaul/                Material temporal/backup (antes zbaul/)
```

Consecuencias verificadas al 2026-12-25:

- `LEGACY/` (69 MiB, 8.225 archivos rastreados) y `zbaul/` (1,5 MiB, 37 archivos rastreados) ya no existen en el árbol de trabajo.
- `git status` muestra 8.262 borrados (`D`) pendientes de confirmar; corresponde al movimiento ya realizado, no a una pérdida de archivos.
- `CRM_PRIVATE/` queda fuera de Git y fuera del workspace de agentes; conserva el material local.
- `temp/` sigue dentro del repo (ignorado en `.gitignore`) y aún tiene archivos rastreados (`temp/.gitkeep`, `temp/env_hjl`).

El estándar propuesto separa tres zonas:

| Zona | Ubicación | ¿Se versiona? | Uso |
|---|---|---|---|
| Código y documentación vigente | `CRM_WORK/` | Sí | Aplicación, directivas, docs, scripts, pruebas |
| Material privado/histórico y resultados de pruebas | `../CRM_PRIVATE/` | No | `LEGACY/`, `zbaul/`, resultados JUnit/TestDox, datos y cachés de prueba |
| Temporal efímero | `CRM_WORK/temp/` | No | Archivos de trabajo descartables; nunca secretos ni resultados definitivos |

## 1. Diagnóstico actualizado

| Área | Estado real | Impacto |
|---|---|---|
| Workflow de empaquetado | `.github/workflows/empaquetar-crm.yml:` termina en `:` | GitHub Actions no lo reconoce como workflow |
| Historial y secretos | `zbaul/conexion_mysql_remota.ini` (ya en `CRM_PRIVATE`) y `temp/env_hjl` siguen rastreados en commits anteriores | Riesgo alto de filtración; hay que dejar de versionarlos y evaluar rotación |
| `LEGACY`/`zbaul` | Ya movidos a `CRM_PRIVATE`; 8.262 borrados pendientes en Git | Falta confirmar la eliminación del índice y evitar reincorporarlos |
| Resultados de pruebas | `HOME/crm/shared/storage/testing/results/` y `phpunit-cache/` rastreados (7 archivos) | Agentes y clones ven resultados; deben ir a `CRM_PRIVATE/testing/` |
| Dependencias y duplicados | `HOME/crm/app/node_modules` (904), `HOME/crm/current/node_modules` (904), `HOME/crm/app/vendor` (8.170), `HOME/crm/current/vendor` (8.338) rastreados | Repo inflado; dos copias de la app que ya divergen (`current/version.json` sin `desarrollo`) |
| Versionado | Sin tags ni GitHub Releases; copias manuales de `version.json`; `increment_version.ps1` borra `desarrollo` | Riesgo de versiones incoherentes |
| Empaquetado vs contrato | El workflow comprime `WWW/instalador2/` completo y `HOME/ + WWW/crm/`; no genera `releases/<versión>/instalador2/installer.php` ni `checksums.txt` | No cumple el contrato de despliegue versionado documentado |
| Estado Git | `main` = `origin/main` = `7ca0f6c`; cambios locales sin commit (35 M, 6 nuevos, 8.262 D por el movimiento) | El remoto no refleja el estado actual |
| Documentación/directivas | `AGENTS.md` §§2.3 y 2.4 aún describen `zbaul/` y `LEGACY/` dentro del repo y no contemplan `CRM_PRIVATE/` | Directivas desalineadas con la nueva ubicación |
| Documentación raíz | `README.md` describe `home/releases/` y `public/` que no coinciden con el checkout actual | Confusión para colaboradores |
| CI/calidad | Sin workflow de lint/pruebas funcional | Errores de sintaxis, JSON o versión pasan inadvertidos |
| Estándar GitHub | Sin `SECURITY.md`, `CONTRIBUTING.md`, plantillas, `.gitattributes`, `.editorconfig`, CODEOWNERS ni Dependabot | Estándar profesional incompleto |

## 2. Prioridades

### Prioridad 0 — Seguridad e higiene inmediata

1. **Confirmar el movimiento de `LEGACY/` y `zbaul/` en Git** sin tocar `CRM_PRIVATE/`:
   - stagear únicamente los borrados de esas dos rutas (`git add -A -- LEGACY zbaul`) y confirmarlos en un commit cuando el usuario lo autorice;
   - los archivos locales ya están en `../CRM_PRIVATE/` y no se modifican ni eliminan.
2. **Retirar `temp/env_hjl` del índice de Git** conservando el archivo local:
   - moverlo a `CRM_PRIVATE/` si contiene credenciales o configuración sensible;
   - `git rm --cached temp/env_hjl temp/.gitkeep` para que `temp/` quede realmente fuera de Git;
   - si contiene credenciales reales, rotarlas; la limpieza del historial se trata como tarea aparte con autorización explícita (implica reescritura y `--force`).
3. **Renombrar el workflow** `.github/workflows/empaquetar-crm.yml:` a `.github/workflows/empaquetar-crm.yml`.
4. **Ampliar `.gitignore`** al menos con:
   - `/temp/`, `/LEGACY/`, `/zbaul/` (prevención; las dos últimas ya no existen en el repo);
   - `HOME/crm/shared/storage/testing/results/` y `HOME/crm/shared/storage/testing/phpunit-cache/`;
   - `node_modules/`, `vendor/`, `*.log`, `.env`, `.env_prod`, `.crypto`, `*.key`, `*.pem`, artefactos (`dist*/`, `*.zip`, `*.tar.gz`) y archivos de IDE/SO.
5. **Sacar los resultados de pruebas de Git** conservando lo necesario:
   - agregar los patrones del punto 4 y ejecutar `git rm --cached -r` sobre `HOME/crm/shared/storage/testing/results` y `phpunit-cache` (sin borrar archivos locales);
   - redirigir `test:report` y `phpunit.xml` hacia `../CRM_PRIVATE/testing/results` mediante variable de entorno (por ejemplo `CRM_TEST_RESULTS_DIR`), con fallback local fuera de Git;
   - en CI, publicar resultados como artifacts del workflow con retención limitada, nunca como commit.
6. **Decidir dependencias versionadas y duplicado de app**:
   - recomendación: no versionar `vendor/` ni `node_modules/`; generarlos en el empaquetado/CI. El requisito de que el usuario final reciba `vendor/` y assets compilados se cumple igual entregándolos dentro del ZIP de release;
   - definir una única fuente de verdad entre `HOME/crm/app` y `HOME/crm/current` (hoy duplicados y con `version.json` distinto), y sincronizar las copias derivadas de versión. **Resuelto el 2026-12-26:** la fuente única es `HOME/crm/app/`; se sincronizó `current/` ← `app/` (commit `d705467`, publicado en `main`), ambos árboles quedaron idénticos (excluyendo `node_modules/`, `vendor/` y `storage/`) y `current/version.json` recibió `"desarrollo": true`.
7. **Definir `CRM_PRIVATE/`**:
   - mantenerlo fuera de `CRM_WORK`, con permisos restrictivos (`chmod 700`);
   - nunca copiarlo ni enlazarlo dentro del repo;
   - agregar una sección de exclusión en `AGENTS.md` (requiere `CAMBIAR DIRECTIVAS`) y una nota en `README.md`/`SECURITY.md`.

### Prioridad 1 — Versionado y release profesional

1. **Fuente única de versión:** `version.json` raíz es maestro; las copias (`WWW/instalador2/releases/<versión>/version.json`, release privada y `HOME/crm/current`) se generan/sincronizan en el empaquetado y se validan.
2. **Corregir `scripts/increment_version.ps1`:** preservar `desarrollo` y campos desconocidos; no dejar copias derivadas desactualizadas.
3. **Convención de tags y GitHub Releases (propuesta):**
   - tag SemVer `vX.Y.Z` sobre el commit de la versión;
   - GitHub Release con `instalador.zip`, `crm.zip`, `checksums.txt` (SHA-256) y notas;
   - el workflow de release valida que `version.json` coincida con el tag antes de publicar.
4. **Alinear el empaquetado con la Opción A:**
   - `instalador.zip` debe extraerse en `<raíz pública>/releases/<versión>/instalador2/` con `installer.php`, `preflight.php`, `security.php` y `version.json` bloqueados por HTTP salvo `installer.php`;
   - `crm.zip` con release privada y recursos/entradas públicas versionadas;
   - `instalador.php` compilado con `scripts/compilar_instalador1.php` y `checksums.txt`;
   - conservar `WWW/instalador2/index.php` como selector del repositorio sin depender de él en el despliegue versionado.
5. **Disparo del workflow:** por `workflow_dispatch` y/o tag `vX.Y.Z`; permisos mínimos (`contents: read` por defecto, `contents: write` solo en el job de release).

### Prioridad 2 — Documentación y estándar de colaboración

1. **Actualizar `README.md`** a la estructura real (`HOME/`, `WWW/`, `scripts/`, `docs/`, `CRM_PRIVATE/`), requisitos, pruebas, versionado y empaquetado.
2. **Añadir archivos estándar:** `SECURITY.md` (sin secretos en issues; cómo reportar), `CONTRIBUTING.md`, `.github/PULL_REQUEST_TEMPLATE.md`, plantillas de issues, `CODEOWNERS`, `.editorconfig`, `.gitattributes`.
3. **Actualizar referencias a `LEGACY/` y `zbaul/`** en `AGENTS.md` y documentación afectada para reflejar su nueva ubicación `CRM_PRIVATE/` (requiere autorización de directivas).
4. **Revisar `ramas_git`:** conservarlo o documentarlo; si se mueve a `scripts/`, hacerlo en un cambio separado y autorizado.

### Prioridad 3 — CI, calidad y configuración de GitHub

1. **CI (`ci.yml`):** `php -l` de PHP rastreado, validación JSON (`version.json` y releases), `composer validate`, enlaces Markdown y pruebas unitarias aplicables; integración/BD en job separado con base aislada autorizada.
2. **Protección de `main`:** PR obligatorio, checks requeridos, sin force push, revisión según corresponda; permisos de Actions restrictivos.
3. **Seguridad GitHub:** secret scanning + push protection, Dependabot para Actions/Composer/npm si aplica, descripción y topics del repo.
4. **Pinear acciones** por SHA cuando los workflows se estabilicen.

## 3. Dependencias y conflictos con directivas

- **Ramas/worktrees:** `AGENTS.md` §1.1 prohíbe crearlas sin autorización explícita; el flujo con rama + Pull Request queda condicionado a esa autorización. Mientras tanto, todo va sobre `main`.
- **`AGENTS.md`:** incorporar `CRM_PRIVATE/`, actualizar §§2.3/2.4 y documentar tags/Releases exige `CAMBIAR DIRECTIVAS`.
- **`version.json`:** no se modifica sin `AUTORIZO VERSION NUEVA`; la propuesta no cambia el número `0.0.2`.
- **Historial con secretos:** `git rm --cached` no purga commits antiguos; cualquier reescritura de historial y `--force` requiere autorización explícita y justificada.
- **`LEGACY/` y `zbaul/`:** ya movidos a `CRM_PRIVATE/`; esta propuesta no los modifica ni los elimina.
- **Publicación:** cualquier `git push` requiere indicar antes rama (`main`) y commits; sin `--force`.

## 4. Secuencia recomendada

1. Autorizar y aplicar Prioridad 0 (commit de borrados de `LEGACY/`/`zbaul/`, `temp/env_hjl`, rename del workflow, `.gitignore`, resultados de pruebas y decisión sobre `vendor/`/`node_modules`).
2. Corregir `increment_version.ps1` y alinear empaquetado con la Opción A.
3. Publicar el commit en `main` mostrando antes rama y commits.
4. Añadir CI, Release por tag y plantillas estándar.
5. Configurar protección de `main`, secret scanning y Dependabot en GitHub (manual/API, fuera del repo).

## 5. Validaciones previstas al aplicar

- `git status --short` coherente (sin borrados accidentales ni archivos de `CRM_PRIVATE` dentro del repo).
- `git diff --check`, `php -l` de los PHP modificados, validación JSON de `version.json` y manifiestos.
- `grep` de referencias a `LEGACY/` y `zbaul/` para actualizar documentación/directivas.
- Comprobación de que no se modifican SQL, dump, archivos protegidos, `version.json` (salvo autorización de versión) ni snapshots de `temp/`.

Propuesta pendiente de aprobación; no constituye implementación ni autorización de cambios.

## Anexo A — Conceptos y decisiones Git acordadas en la conversación

### A.1 Cómo guarda Git las versiones

- Git **no guarda** "original de versión 1" y "original de versión 2" como archivos separados por versión. Cada **commit** es una instantánea completa del árbol del repositorio en ese momento.
- El contenido de cada archivo se guarda como un objeto (blob) identificado por hash. Si un archivo no cambia entre commits, Git reutiliza el mismo blob.
- Ejemplo con `foo.php`:
  - commit `A`: `foo.php` versión 1 → blob `h1`;
  - commit `B`: `foo.php` versión 2 → blob `h2`;
  - ambos commits siguen existiendo y apuntan a su blob.
- La versión anterior se consulta en GitHub mediante **History** del archivo o abriendo el archivo en un commit concreto:
  `github.com/usuario/repo/blob/<commit-A>/ruta/foo.php`
- Las **ramas** son punteros móviles a commits; no son carpetas ni un almacén de versiones. Los **tags** son punteros fijos (por ejemplo `v0.0.2`) y una **GitHub Release** es un tag más archivos adjuntos.
- Las carpetas `releases/0.0.2/`, `releases/0.0.3/`, etc. son una **convención del proyecto** para tener varias versiones disponibles simultáneamente en el empaquetado/despliegue; no son una función de Git. Git las versiona como rutas normales dentro del mismo commit.
- Una versión solo desaparece si se reescribe el historial (`push --force`/purga) o si se eliminan tags/ramas y los commits quedan sin referencia.

### A.2 Modelo de generación de versiones

- `version.json` de la raíz es la fuente maestra de la versión (`0.0.2`, `desarrollo: true`) y solo se modifica con autorización `AUTORIZO VERSION NUEVA`, mediante `scripts/increment_version.ps1`.
- La carpeta versionada de origen de instalador2 es `WWW/instalador2/releases/<versión>/` con `installer.php`, `preflight.php`, `security.php` y `version.json`.
- `scripts/compilar_instalador1.php` toma la versión de `version.json`, exige que exista `WWW/instalador2/releases/<versión>/installer.php` y sustituye `CRM_INSTALL1_VERSION` en `WWW/instalador1/instalador.php`.
- El empaquetado debe generar `instalador.php` compilado, `instalador.zip`, `crm.zip` y `checksums.txt` (SHA-256), alineados con la versión.
- Propuesta de control en GitHub: tag SemVer `v<versión>` sobre el commit de la versión y GitHub Release con los artefactos y notas; el workflow debe validar que `version.json` coincida con el tag.
- Despliegue: `instalador.php` en `<raíz pública>/instalador.php`, mapa `.config/home_dir.php` (`CRM_INSTALL_HOME_V2`) y entrada versionada `<raíz pública>/releases/<versión>/instalador2/installer.php`. Instalador2 deriva la raíz con `dirname(__DIR__, 3)` y bloquea por HTTP los archivos internos (`preflight.php`, `security.php`, `version.json`), no todo `releases/`.
- **"Fijo" en la Opción A** significa que la profundidad de la ruta es fija; **no** significa una sola versión. Pueden convivir varias carpetas `releases/<versión>/`; cada `instalador.php` compilado apunta a la carpeta de su versión y el mapa `releases`/`active_release` resuelve la versión activa.
- `WWW/instalador2/index.php` es un selector de releases del repositorio; el despliegue versionado no depende de `<raíz pública>/instalador2/index.php`.

### A.3 Política de ramas, tags, commits y publicación

- Estado actual: única rama `main` y `origin/main`, sin tags locales ni remotos, sin GitHub Releases; remoto `origin git@github.com:hlmillenium/CRM.git`; último commit publicado `7ca0f6c`.
- `AGENTS.md` §1.1: prohibido crear, renombrar, publicar o borrar ramas/worktrees sin autorización explícita; trabajar sobre la rama activa; no usar `--force` sin autorización explícita y justificada.
- `ramas_git` es un script local que exige árbol limpio, cambia a `main`, hace `pull --ff-only`, `fetch`, crea un tag de respaldo `respaldo-YYYYMMDD-HHMMSS`, integra ramas no fusionadas en `main`, publica `main` y borra ramas locales/remotas ya integradas. No se ejecutó en esta tarea; crear tags, fusionar o borrar ramas requiere autorización.
- Antes de publicar: indicar rama de destino (`main`) y commits que se subirán. Sin `--force` salvo autorización explícita y justificada.
- La configuración web/API de GitHub (protección de `main`, secret scanning, push protection, Dependabot, descripción y topics) no se cambia desde archivos del repositorio; requiere permisos/credenciales de GitHub o la interfaz web.

### A.4 Resultados y datos de prueba fuera de agentes y de Git

- `.gitignore` solo evita que Git agregue archivos nuevos no rastreados; no saca de Git lo ya rastreado y no impide que un agente lea un archivo dentro del workspace.
- `git rm --cached` quita del índice conservando el archivo local, pero no borra el historial; purgar el historial exige reescritura y `--force` con autorización.
- Zonas acordadas:
  - `CRM_WORK/`: código/documentación vigente versionado;
  - `../CRM_PRIVATE/`: privado fuera del repo y del workspace (`LEGACY/`, `zbaul/`, `testing/results`, `testing/cache`, `testing/data`), permisos restrictivos (`chmod 700`);
  - `CRM_WORK/temp/`: temporal efímero, ignorado y sin archivos rastreados; no usar para secretos ni resultados definitivos.
- Resultados (JUnit, TestDox, logs, caché PHPUnit) no se versionan y se redirigen a `CRM_PRIVATE/testing/` mediante variable de entorno; en CI se publican como artifacts con retención limitada.
- Datos de prueba sensibles/grandes van a `CRM_PRIVATE/testing/data/`; los fixtures mínimos saneados necesarios para pruebas pueden permanecer en `tests/fixtures/` dentro del repo.
- Hoy están rastreados `HOME/crm/shared/storage/testing/results/` (6 archivos) y `HOME/crm/shared/storage/testing/phpunit-cache/test-results` (1 archivo); también `temp/.gitkeep` y `temp/env_hjl`. Aunque `temp/env_hjl` quedó fuera del commit `7ca0f6c`, sigue en el índice/historial y debe retirarse.
- `zbaul/conexion_mysql_remota.ini` ya está en `CRM_PRIVATE/`, pero sigue en el historial de Git; si contiene credenciales reales deben rotarse. `temp/env_hjl` también debe revisarse sin mostrar su contenido.

### A.5 Estado del repositorio verificado (2026-12-25)

- `main` = `origin/main` = `7ca0f6c`; cambios locales sin commit: 35 modificados (`M`), 6 nuevos sin rastrear (`??`) y 8.262 borrados (`D`) por el movimiento de `LEGACY/` (8.225) y `zbaul/` (37) a `../CRM_PRIVATE/`; más el archivo de esta propuesta.
- Rastreados y pesados: `HOME/crm/app/vendor` (8.170), `HOME/crm/current/vendor` (8.338), `HOME/crm/app/node_modules` (904), `HOME/crm/current/node_modules` (904).
- Copias de versión divergentes: raíz `0.0.2` + `desarrollo: true`; `WWW/instalador2/releases/0.0.2/version.json` y `HOME/crm/app/version.json` con `0.0.2` + `desarrollo: true`; `HOME/crm/current/version.json` con `0.0.2` sin `desarrollo`. `scripts/increment_version.ps1` reescribe `version.json` solo con `version` y por tanto elimina `desarrollo`. **Actualizado el 2026-12-26:** tras la sincronización del commit `d705467`, `HOME/crm/current/version.json` quedó con `0.0.2` + `desarrollo: true`, por lo que las cuatro copias coinciden; sigue pendiente corregir `scripts/increment_version.ps1` para que preserve `desarrollo` y campos desconocidos.
- `.github/workflows/empaquetar-crm.yml:` termina en `:`; el empaquetado actual comprime `WWW/instalador2/` completo (con `index.php` y `releases/0.0.2/`) y `HOME/ + WWW/crm/`, sin generar la disposición pública `releases/<versión>/instalador2/installer.php`.
- `HOME/crm/releases/` no existe en este checkout; `HOME/crm/app`, `HOME/crm/current` y `HOME/crm/shared` son directorios separados.

### A.6 Permisos y decisiones externas a esta propuesta

- **Directivas:** actualizar `AGENTS.md` para reflejar `CRM_PRIVATE/`, retirar las referencias a `LEGACY/`/`zbaul/` dentro del repo y documentar tags/Releases requiere la frase exacta `CAMBIAR DIRECTIVAS`.
- **Versión:** cualquier cambio de número en `version.json` requiere `AUTORIZO VERSION NUEVA`.
- **Decisiones pendientes:** retirar `vendor/`/`node_modules/` del índice, mover `temp/env_hjl` a `CRM_PRIVATE`, purgar el historial con secretos, adoptar ramas/PR y configurar protecciones de GitHub.
- **Archivos protegidos:** no se modifican SQL, dump, credenciales/archivos protegidos, ni snapshots de `temp/`.

## Estado de aplicación (2026-12-25)

Aplicado y publicado en `main` (commits `107f25f`, `6f14c13`, `4194221`, `f30b4e9`):

- Renombrado `.github/workflows/empaquetar-crm.yml:` a `.github/workflows/empaquetar-crm.yml` y actualizada la referencia documental.
- Ampliado `.gitignore` (temporal, `LEGACY/`, `zbaul/`, resultados/caché de pruebas, dependencias/artefactos, secretos, IDE/SO).
- Retirados del índice de Git, conservando copias locales, `LEGACY/`, `zbaul/`, `temp/.gitkeep`, `temp/env_hjl` y los reportes/caché de `HOME/crm/shared/storage/testing/`.
- Publicados el trabajo pendiente de instalador1/documentación y esta propuesta con su anexo Git.
- Archivos locales preservados: `../CRM_PRIVATE/LEGACY`, `../CRM_PRIVATE/zbaul`, `temp/env_hjl` y los reportes en `HOME/crm/shared/storage/testing/` (estos dos últimos aún fuera de `CRM_PRIVATE`).

Pendiente de permisos o decisiones explícitas:

- `CAMBIAR DIRECTIVAS` aplicado: `AGENTS.md` §§2.3–2.5 actualizados con `CRM_PRIVATE/` y las referencias documentales de `docs/estructura_directorios_crm.md` y `skills/crm-installer/SKILL.md` alineadas.
- Congelamiento registrado en `AGENTS.md` §3.1.1: sin incremento de versión, tags, Releases ni cambios en el contenido de los ZIP mientras la primera versión esté en desarrollo.
- Decidir si se retiran del índice `vendor/` y `node_modules/` rastreados y el tratamiento del duplicado `HOME/crm/app`/`HOME/crm/current`. **Actualizado el 2026-12-26:** el contenido de ambos árboles ya es idéntico (commit `d705467`, `current/` ← `app/`); queda pendiente solo su tratamiento en el empaquetado (evitar la copia duplicada y `node_modules/` en `crm.zip`) y la retirada de `vendor/`/`node_modules/` del índice.
- Decidir el traslado de `temp/env_hjl` a `CRM_PRIVATE` y la rotación/purga del historial de secretos (reescritura + `--force` requieren autorización explícita).
- Configurar en GitHub protección de `main`, secret scanning y metadatos: requiere permisos/credenciales de GitHub (`gh` no está instalado en el entorno). Dependabot se configura desde `.github/dependabot.yml`.

Completado el 2026-12-25:

- `SECURITY.md`, `CONTRIBUTING.md`, plantillas de PR/issues, `CODEOWNERS`, `.editorconfig`, `.gitattributes` y `.github/dependabot.yml`.
- Workflow de CI `.github/workflows/ci.yml` con MariaDB efímero, importación del dump en base de prueba, `php artisan test` y publicación de reportes como artifact.
- `README.md` actualizado a la estructura real del repositorio.
- Workflow de empaquetado sin cambios de contenido en los ZIP.
