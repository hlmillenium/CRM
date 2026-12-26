# Empaquetado de ZIP, Laravel y GitHub Actions

- **Fecha:** 2026-12-25
- **Repositorio:** `hlmillenium/CRM` — rama: `main`
- **Origen:** transcripción del PDF `dev_state/empaquetado_github_actions_20261225.pdf` (generado 2026-12-25 16:29 mediante Chrome headless a partir de una consulta asistida).
- **Estado:** registro documental de una consulta técnica. La sección *Vigencia verificada (2026-12-25)* corrige las afirmaciones que ya quedaron superadas por el estado actual del repositorio.
- **Alcance:** no modifica código, workflows, SQL ni `version.json`.

> Las marcas `[desactualizado → ver §4]` señalan afirmaciones del texto original que hoy ya no son ciertas.

---

## 1. Transcripción (texto original)

### Pregunta 1

> dime como le pido a git que genere los zip necesarios para instalar y que incluya laravel y todo lo necesario, ademas para tests como funciona github actions tiene laravel ?

### Respuesta 1

#### 1.1 Quién genera los ZIP

Git por sí solo no genera ZIP de instalación. Los genera el workflow de GitHub Actions:
`.github/workflows/empaquetar-crm.yml` — nombre: `Empaquetar Instalador CRM`.

Hoy solo se ejecuta manualmente (`workflow_dispatch`).

**Cómo dispararlo desde GitHub**

1. Entra al repositorio en GitHub.
2. Pestaña **Actions**.
3. Selecciona **Empaquetar Instalador CRM**.
4. **Run workflow** → rama `main` → **Run workflow**.
5. Al terminar, abre la ejecución y descarga el artifact `paquete-crm-listo`.
6. Ese artifact contiene `paquete_crm.zip`, que a su vez incluye:
   - `instalador.php`
   - `instalador.zip`
   - `crm.zip`

**Por API o con gh (si lo instalas)**

```bash
gh workflow run empaquetar-crm.yml --ref main
gh run list --workflow empaquetar-crm.yml
gh run download <run-id>
```

O por API:

```bash
curl -X POST \
  -H "Authorization: Bearer $GH_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/hlmillenium/CRM/actions/workflows/empaquetar-crm.yml/dispatches
  -d '{"ref":"main"}'
```

#### 1.2 Qué contiene hoy cada ZIP

| Archivo | Contenido actual | Observación |
|---|---|---|
| `instalador.php` | Instalador1 compilado con `scripts/compilar_instalador1.php` | Correcto |
| `instalador.zip` | Todo `WWW/instalador2/`: `index.php`, `releases/0.0.2/...`, `source/...` | No coincide con la Opción A: al extraerlo en `releases/<versión>/instalador2/` no queda `installer.php` en la raíz esperada |
| `crm.zip` | Todo `HOME/` + `WWW/crm/` | Incluye Laravel (`HOME/crm/app`, `HOME/crm/current`) con `vendor/`, pero también `node_modules/` y la copia duplicada `current`; no usa el layout versionado privado/público |

En resumen: Laravel sí queda incluido porque `vendor/` está rastreado dentro de `HOME/crm/app` y `HOME/crm/current`, pero el paquete actual no está alineado con el contrato de instalación versionada y además es más pesado de lo necesario.

#### 1.3 Qué falta para que el ZIP sea realmente instalable

1. Ajustar el workflow para que:
   - `instalador.zip` contenga el contenido de `WWW/instalador2/releases/<versión>/` en la raíz (`installer.php`, `preflight.php`, `security.php`, `version.json`).
   - `crm.zip` siga el layout acordado: release privada + entradas/recursos públicos versionados.
   - excluya `node_modules/` y la copia duplicada `current`, conservando `vendor/`, `artisan`, `app`, `bootstrap`, `config`, `routes`, `resources`, `WWW/crm/` y demás assets necesarios.
2. Generar `checksums.txt` con SHA-256.
3. Publicar por tag/Release para no depender solo de artifacts manuales.
4. Completar la adaptación de instalador2/Laravel al mapa `CRM_INSTALL_HOME_V2` (sigue pendiente en código).

**Equivalente local sin GitHub Actions**

```bash
mkdir -p dist_maestro
php scripts/compilar_instalador1.php dist_maestro/instalador.php
(cd WWW/instalador2 && zip -r ../../dist_maestro/instalador.zip .)
zip -r dist_maestro/crm.zip HOME/ WWW/crm/
(cd dist_maestro && zip -r ../paquete_crm.zip instalador.php instalador.zip crm.zip)
```

#### 1.4 ¿GitHub Actions tiene Laravel para los tests?

No trae Laravel preinstalado. GitHub Actions lanza una máquina virtual limpia (`ubuntu-latest`); no "tiene Laravel" como servicio. Laravel es el código del repositorio y sus dependencias:

- En este repo `vendor/` está rastreado, así que `actions/checkout` ya descarga `vendor/` y Laravel.
- Aun así, para CI conviene configurar explícitamente PHP y extensiones con `shivammathur/setup-php@v2`: 8.4 (o `>=8.3`), `pdo_mysql`, `zip`, `mbstring`, `openssl`, `json`, `curl`.
- Opcionalmente `composer validate` o `composer install` si luego dejas de versionar `vendor/`.

**Problema específico de las pruebas actuales** — las pruebas de este CRM no son independientes de la base:

- `phpunit.xml` apunta a MySQL `127.0.0.1`, base `crm_service_test`.
- `tests/TestCase.php` exige MySQL/MariaDB, base `crm_service_test` y tablas como `SYS_USERS`, `SYS_USER_GROUPS`, `GLO_BRANCHES`, etc.
- Las pruebas usan transacción + rollback; no crean tablas.
- `tests/integration/database_readiness_test.php` se omite salvo `CRM_INTEGRATION_DATABASE=1`.

Por lo tanto, GitHub Actions necesita un workflow de CI que:

1. Haga checkout.
2. Instale PHP y extensiones.
3. Levante un servicio MySQL/MariaDB efímero (contenedor del job) o cargue el esquema en una base aislada.
4. Cree la base `crm_service_test` e importe el esquema (por ejemplo desde `database/computacioncom_crm.sql` o una copia de esquema autorizada; en CI es un contenedor desechable, no la base real).
5. Defina variables no sensibles (`APP_ENV=testing`, `APP_KEY` de prueba, `DB_HOST=127.0.0.1`, `DB_DATABASE=crm_service_test`, etc.).
6. Ejecute `php artisan test` o `composer test`.
7. Publique los reportes como artifact del workflow, no como commit.

Eso no existe todavía en el repositorio; hay que crear `.github/workflows/ci.yml` y decidir cómo cargar el esquema de prueba en CI (dump completo o esquema reducido autorizado). No se modificaron archivos en ese turno. `[desactualizado → ver §4]`

### Pregunta 2

> muy explicativo pero mi pregunta era mas concreta, no como sino donde en que directorio o forma de bajarlo

### Respuesta 2

Concretamente, el ZIP no queda en ningún directorio del repositorio; GitHub lo guarda como artifact de la ejecución del workflow. Se baja así:

**Desde la web de GitHub**

1. https://github.com/hlmillenium/CRM/actions
2. Abrís la ejecución de **Empaquetar Instalador CRM** que hayas lanzado.
3. Al final de la página de esa ejecución está la sección **Artifacts**.
4. Ahí aparece el archivo `paquete-crm-listo.zip` → clic para descargarlo.
5. Ese ZIP contiene `paquete_crm.zip`, y dentro están `instalador.php`, `instalador.zip` y `crm.zip`.

**Dónde cae en tu equipo** — en la carpeta de descargas del navegador:

- Windows: `C:\Users\phhector\Downloads\`
- Linux: `~/Descargas/` (o `~/Downloads/`)

Ahí lo descomprimís donde quieras; no se guarda automáticamente en `CRM_WORK/`.

**Con gh (si lo tenés instalado)**

```bash
gh run download -n paquete-crm-listo -D /home/hjl/Documentos/0_PGM_PHP/CRM_PRIVATE/descargas
```

Eso lo descarga y extrae directamente en ese directorio (podés poner cualquier ruta).

**Si preferís un archivo único por URL**

Hoy no existe porque el workflow no publica Releases. Si después se genera un GitHub Release por tag, los archivos quedan como assets en:
https://github.com/hlmillenium/CRM/releases

y se bajan directo con:

```bash
curl -L -O https://github.com/hlmillenium/CRM/releases/download/<tag>/paquete_crm.zip
```

**Local, sin GitHub** — si lo generás en tu máquina, el comando del workflow deja el resultado en:

```text
CRM_WORK/dist_maestro/paquete_crm.zip
```

(relativo a la raíz del repo; `dist_maestro/` no está versionado).

---

## 2. Aporte de este documento

Esta es la parte que **no estaba en otros `.md`** y que justifica conservar el PDF:

1. Procedimiento de descarga del artifact paso a paso (Actions → ejecución → *Artifacts* → `paquete-crm-listo.zip`).
2. Comandos `gh workflow run` / `gh run list` / `gh run download -n paquete-crm-listo -D <ruta>`.
3. Disparo por API con `curl` (`.../actions/workflows/empaquetar-crm.yml/dispatches`).
4. Dónde cae la descarga y el equivalente local (`CRM_WORK/dist_maestro/paquete_crm.zip`).
5. Diagnóstico del contenido actual de `instalador.zip` / `crm.zip` frente al contrato de instalación versionada, y pendientes (`checksums.txt` SHA-256 y publicación por tag/Release).

## 3. Verificación de secretos

El texto del PDF **no contiene secretos**: solo el marcador `$GH_TOKEN` en un ejemplo y rutas locales. Es apto para versionar.

## 4. Vigencia verificada (2026-12-25)

Comprobado contra el repositorio el mismo día; corrige lo marcado como desactualizado en §1.

| Afirmación del texto original | Estado real verificado |
|---|---|
| "hay que crear `.github/workflows/ci.yml`" y "eso no existe todavía" | **Falso hoy:** `.github/workflows/ci.yml` existe. Dispara en `push`/`pull_request` a `main` y `workflow_dispatch`; levanta un servicio `mariadb:10.6`, usa `shivammathur/setup-php@v2` con PHP 8.4 y extensiones `pdo_mysql, mbstring, openssl, json, zip, curl, xml`, e importa `database/computacioncom_crm.sql` en `crm_service_test` |
| Workflow de empaquetado manual con artifact `paquete-crm-listo` | **Correcto:** `.github/workflows/empaquetar-crm.yml` (`workflow_dispatch`) genera `dist_maestro/` y sube el artifact `paquete-crm-listo` con `paquete_crm.zip` |
| Laravel incluido vía `vendor/` rastreado | **Correcto** para el estado actual del repositorio |
| `instalador.zip` contiene `WWW/instalador2/` completo, incluido `source/...` | **Corregido el 2026-12-25:** `WWW/instalador2/source/` era duplicado de la release `0.0.2` (`security.php` byte-idéntico; `preflight.php` idéntico salvo un comentario) y fue retirado, por lo que el próximo `instalador.zip` ya no lo incluirá. Sigue pendiente que `instalador.zip` ponga el contenido de `releases/<versión>/` en la raíz. |

**Afirmación desactualizada en otro documento:** `dev_state/improvements/2026-12-25-propuesta-adecuacion-github.md` (§1 y §187) sostiene que `.github/workflows/empaquetar-crm.yml` "termina en `:`" y que GitHub Actions no lo reconoce como workflow. Hoy es **falso**: el archivo cierra correctamente con `actions/upload-artifact@v7`. Queda pendiente su corrección, con autorización aparte.

## 5. Pendientes reales (siguen vigentes)

1. `instalador.zip`: extraer el contenido de `WWW/instalador2/releases/<versión>/` en la raíz, de modo que `installer.php` quede donde el contrato lo espera.
2. `crm.zip`: alinear al layout versionado privado/público y excluir `node_modules/` y la copia duplicada `current`.
3. Generar `checksums.txt` con SHA-256.
4. Publicar por tag/Release (hoy solo hay artifacts manuales; sin Releases, la descarga por URL única no existe).
5. Adaptar instalador2 y Laravel al mapa `CRM_INSTALL_HOME_V2`.

## 6. Referencias

- `.github/workflows/empaquetar-crm.yml` — empaquetado manual.
- `.github/workflows/ci.yml` — pruebas con MariaDB efímero.
- `scripts/compilar_instalador1.php` y `docs/desarrollo/modulos/instalador/procesos/compilacion_instalador1.md`.
- `README.md` (§ *Empaquetado e instalación*).
- `docs/manual_instalacion.md` — contrato de instalación versionada.
- `dev_state/empaquetado_github_actions_20261225.pdf` — fuente original de la transcripción.
