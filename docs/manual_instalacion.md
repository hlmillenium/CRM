# Manual de instalación de CRM

> **Estado documental:** este manual refleja el diseño acordado del instalador, actualizado el 2026-12-25 con el contrato de raíz pública versionada, mapa de instalación y enlace versionado de instalador2. El bootstrap autónomo, el wizard completo del segundo instalador, el empaquetado y las pruebas integrales siguen pendientes. La documentación no acredita que el proceso esté implementado ni que las rutas o permisos estén disponibles en un hosting.

## 1. Modelo de instalación vigente

La instalación se realiza en dos niveles, conforme a las [directivas del instalador](desarrollo/directivas/instalador/README.md):

1. **Paso 1 — bootstrap PHP nativo:** el usuario coloca un único `instalador.php` en la ubicación pública elegida. El archivo es autónomo, compatible con PHP 8.0 o superior y no carga Laravel ni llama inicialmente a `preflight.php` u otros archivos PHP. Comprueba los requisitos iniciales, selecciona paquetes, determina las rutas y prepara los directorios.
2. **Pasos 2 a 10 — segundo instalador:** luego de validar y extraer `instalador.zip` en la release privada, el bootstrap transfiere el control al instalador incluido allí. Este distribuye `crm.zip` y guía la configuración posterior.

El paso 1 no requiere conexión inicial a MariaDB y no crea bases, modifica usuarios ni altera esquemas. Cualquier operación SQL queda sujeta a autorización SQL específica y a las reglas de preservación de datos. No se debe ejecutar `migrate:fresh`, `DROP`, `TRUNCATE` ni reemplazos masivos sobre una base existente.

### 1.1 Contrato de raíz pública y componentes

> **Requisito de instalación (actualizado 2026-12-25):** el CRM se instala completo bajo una única **`<raíz pública>`** contenida en el DocumentRoot, sin mover ni renombrar componentes individualmente a otra ubicación pública. La entrada pública de instalador2 es versionada: `<raíz pública>/releases/<versión>/instalador2/installer.php`. Este contrato debe validarse y confirmarse durante la instalación; no se deben inferir rutas recorriendo componentes de la URL ni buscar archivos en directorios superiores de forma iterativa.

Layout mínimo esperado:

```text
<raíz pública>/
├── instalador.php                  Archivo único de instalador1 (__DIR__ = <raíz pública>)
├── releases/<versión>/
│   ├── instalador2/installer.php   Entrada pública versionada de instalador2
│   ├── app/...                     Entradas y recursos públicos de CRM de la versión
│   └── ...
├── .config/home_dir.php            Mapa de instalación (0600, 404 directo)
└── ...                             Entrada general y recursos públicos de CRM
```

> **Estado de la distribución versionada:** esta disposición es el contrato objetivo. En el repositorio, `WWW/crm/` y `WWW/instalador2/` y el empaquetado actual todavía no la producen; la alineación está pendiente. Instalador1 ya compila su enlace final hacia la URL versionada.

Ejemplos:

| Caso | `DocumentRoot` | `<raíz pública>` | `public_url_path` | URL pública del CRM |
| --- | --- | --- | --- | --- |
| Instalación en `/crm` | `/var/www/html` | `/var/www/html/crm` | `/crm/` | `https://<sitio>/crm/` |
| URL con dos componentes | `/var/www/html` | `/var/www/html/sistema/crm` | `/sistema/crm/` | `https://<sitio>/sistema/crm/` |

La `<raíz pública>` se obtiene de la relación física entre `realpath(__DIR__)` de `instalador.php` y `realpath(DOCUMENT_ROOT)`, y el usuario la confirma en el paso **Rutas y permisos**. Si la raíz no está contenida en el DocumentRoot, el instalador se detiene y muestra el problema; no inventa una URL.

### 1.2 Mapa de instalación (`home_dir.php`) y resolución de rutas

`<raíz pública>/.config/home_dir.php` es la **única fuente de verdad** para ubicar configuración, release y rutas públicas. Formato objetivo `CRM_INSTALL_HOME_V2`, archivo regular, legible, sin enlace simbólico y permisos `0600`; el acceso HTTP directo responde 404 y el servidor web debe denegar `.config/`. No contiene contraseñas, claves ni tokens.

Campos principales:

| Campo | Uso |
| --- | --- |
| `format` | `CRM_INSTALL_HOME_V2`. |
| `home` | Raíz privada del CRM ingresada por el usuario. |
| `config_dir` | `<home>/.config`, con `.env`, `.crypto` e `install/`. |
| `storage_dir` | Almacenamiento efectivo de Laravel (registrado al desplegar; su valor concreto se define en el despliegue). |
| `routes.document_root` | `realpath` del DocumentRoot. |
| `routes.public_root` | `realpath` de `<raíz pública>`; debe coincidir con la raíz calculada por cada entrada. |
| `routes.public_url_path` | Camino público confirmado, con barra inicial y final (`/crm/` o `/sistema/crm/`). |
| `releases` / `active_release` | Mapa de versiones desplegadas (ruta privada y pública de cada una) y versión principal. |

Resolución por componente:

- **Instalador1:** no busca el mapa; crea `<raíz pública>/.config/home_dir.php` (equivale a `__DIR__/.config/home_dir.php`) con `home`, `config_dir` y los campos de rutas confirmados. En una instalación previa lo lee de forma validada. Se compila en el empaquetado con `scripts/compilar_instalador1.php`, que inyecta la versión de `version.json` en `CRM_INSTALL1_VERSION`, y construye el enlace a instalador2 como `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`.
- **Instalador2:** la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni `REQUEST_URI`/`SCRIPT_NAME`; lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2`, valida que `routes.public_root` coincida con la raíz derivada y continúa con su lógica de fase 2. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar los archivos internos (`security.php`, `preflight.php`, `version.json`, claves); las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por su propio contrato público. **Estado actual (actualizado el 2026-12-26):** `WWW/instalador2/releases/0.0.2/installer.php` lee y valida localmente `CRM_INSTALL_HOME_V2` desde `<raíz pública>/.config/home_dir.php` (guard `CRM_INSTALL_MAP`, `require`, archivo regular `0600` sin enlace y `routes.public_root` coincidente con la raíz derivada), usa `config_dir` para `.env`/`.crypto`/claves e incorpora el completado atómico de `storage_dir`, `releases` y `active_release`; `preflight.php` y `security.php` consumen el mapa sin inferir `current/`, `shared/storage` ni `.config/.env`. El bloqueo HTTP de archivos internos, el wizard completo, el empaquetado alineado y las pruebas en hosting siguen pendientes de implementar y verificar.
- **Laravel (web):** la entrada pública lee `<raíz pública>/.config/home_dir.php` desde una ruta relativa fija a su ubicación, valida `routes.public_root`, resuelve la release con `releases`/`active_release` y define las constantes `CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH` antes de cargar `vendor/autoload.php` y `bootstrap/app.php`. El bootstrap usa esas constantes con `useEnvironmentPath`, `loadEnvironmentFrom('.env')`, `useStoragePath` y `usePublicPath`; no usa `dirname`/`basename` para adivinar el layout. Los archivos `config/*.php` de Laravel permanecen en la release.
- **Laravel (CLI):** `artisan`, colas y pruebas cargan el mismo mapa mediante el layout fijo de la release privada y definen las mismas constantes; si el mapa falta o no coincide, el proceso falla de forma controlada.
- **Caché de configuración:** si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; después de cambiar `.env`, rutas o almacenamiento hay que limpiar y regenerar la caché. El `storage_dir` y su estructura (`framework/views`, `framework/sessions`, `framework/cache`, `logs`) deben existir y ser escribibles. El `public path` debe corresponder al directorio de la release que contiene los assets compilados.

## 2. Paso 1: bootstrap, localización y preparación

La descripción detallada está en [Paso 1 · Bootstrap, localización y preparación de directorios](desarrollo/directivas/instalador/01_localizacion_privada.md).

### 1a. Comprobaciones y paquetes

El bootstrap comprueba PHP (mínimo previsto 8.0), `ZipArchive`, transporte HTTP mediante cURL o `allow_url_fopen`, espacio y conectividad saliente a GitHub. Consulta un Release fijado o `latest` en el repositorio privado y verifica que `instalador.zip`, `crm.zip` y `checksums.txt` pertenezcan a la misma versión. Si PHP no puede descargar los archivos, ofrece recibirlos manualmente junto a `installer.php`.

El diseño permite un fine-grained token con acceso de lectura al repositorio. Su valor nunca debe aparecer en pantalla, documentación, logs o mensajes.

### 1b. Rutas y versión

- `INSTALL_DIR` (`<raíz pública>`) se obtiene con `realpath(__DIR__)` del archivo único `instalador.php`, colocado en la raíz pública elegida.
- `DOCROOT` se obtiene con `realpath($_SERVER['DOCUMENT_ROOT'])` cuando es confiable.
- `routes.public_url_path` se calcula como el sufijo relativo de `<raíz pública>` respecto de `DOCROOT` (por ejemplo `/crm/` o `/sistema/crm/`). Si `<raíz pública>` no está contenida en `DOCROOT`, el proceso se detiene con un error corregible; no se deduce desde `REQUEST_URI` ni se inventa una ruta.
- En el paso **Rutas y permisos**, instalador1 muestra `<raíz pública>`, `DOCROOT`, el camino público detectado y la URL pública del CRM con HTTPS (`https://<sitio>/<camino>/`), y pide confirmación explícita antes de guardar el mapa.
- `HOME` es la raíz privada del CRM que el usuario ingresa; no se deduce de `INSTALL_DIR` ni del home del usuario. Se valida que quede fuera de `DOCROOT`.
- `VERSION` proviene del Release seleccionado. Si la URL identifica una versión, debe coincidir; el formato permitido es `MAJOR.MINOR.PATCH`.

Para la versión de ejemplo `0.0.2`, el mapeo objetivo es:

| Uso | Ruta objetivo |
| --- | --- |
| Release privada | Ruta registrada en el mapa (`releases.0.0.2.private`; ejemplo: `/home/usuario/crm_private/releases/0.0.2/`) |
| Entrada y recursos públicos | `<raíz pública>/releases/0.0.2/` (ejemplo: `<DOCROOT>/crm/releases/0.0.2/`) |
| Descargas de esta ejecución | `<home>/descargas/<fecha_hora>/` |

`HOME` (raíz privada) no se calcula a partir de `DOCROOT`, `INSTALL_DIR` ni `REQUEST_URI`: se solicita al usuario y se valida que quede fuera del DocumentRoot. El mapa registra la relación entre la raíz pública y la raíz privada; la configuración del hosting debe confirmar cómo se relacionan el DocumentRoot y la URL pública.

### 1c. Directorios, permisos y traspaso

El bootstrap intenta crear las rutas requeridas y realiza operaciones reales de lectura, escritura y acceso con el usuario efectivo de PHP. No supone que este sea el propietario de la cuenta CRM. Si falla, enumera cada ruta y operación afectada e indica una instrucción Linux segura; no ejecuta `chown` o `chmod`, no usa `0777` y deriva al proveedor si no puede determinar el usuario, grupo o ACL adecuados. «Revisar y aprobar» vuelve a ejecutar los chequeos y solo permite continuar cuando todos pasan.

Después de validar directorios y confirmar la raíz pública, coloca los tres assets en el directorio privado de descargas, comprueba sus SHA-256 con `checksums.txt`, extrae `instalador.zip` en `<raíz pública>/releases/<versión>/instalador2/` y transfiere el control a la entrada versionada `installer.php`. Conserva los tres archivos tanto en éxito como en error e informa su ubicación para que el usuario pueda borrarlos manualmente. Protege el flujo contra ejecuciones repetidas y se autoelimina al concluir si PHP tiene permiso; de lo contrario muestra la acción manual.

La estructura por versión es un objetivo aprobado, no una configuración verificada en hosting. La identidad efectiva de PHP, las ACL y el acceso a `HOME` deben comprobarse en el entorno.

## 3. Pasos del segundo instalador

> **Redefinición de pasos en curso — 2026-12-27.** Los pasos de instalador2 se están definiendo de nuevo. Numeración vigente **definida hasta ahora**:

| Paso | Fase |
| --- | --- |
| 1 | **Acceso al instalador** — mecanismo **propio** de instalador2 (`crm_install2_issue_key()`): crea `installer2_*.key`, muestra la ruta lógica y pide ingresarlo; sesión `__Host-Installer2SessionID`, vigencia 15 min y throttle 3/30 min. **Independiente** de instalador1. |
| 2 | **Localizar/leer `home_dir.php` + verificación.** Deriva `<raíz pública>` con `dirname(__DIR__, 3)`, lee y valida `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`). Pantalla dividida con el mismo esquema de colores y formato de instalador1: arriba-izquierda, botones **`Fase 1`** y **`Fase 2`** (por defecto `Fase 2`); al pulsar `Fase 1` se invierte el estado. Con el mapa leído: bajo **`Fase 1`** se muestra la **lista de verificación de instalador1**; bajo **`Fase 2`** el **primer renglón es `home_dir`** con estado **«Leído ok»**. |
| 3+ | **Pendiente de redefinición.** |

**Antecedente (numeración anterior, se conserva como referencia):**

| Paso | Fase | Referencia |
| --- | --- | --- |
| 2 | Acceso al instalador | [01_acceso.md](desarrollo/directivas/instalador/01_acceso.md) |
| 3 | Archivo `.env` y `APP_KEY` | [02_env.md](desarrollo/directivas/instalador/02_env.md) |
| 4 | Claves propias y `.crypto` | [03_crypto.md](desarrollo/directivas/instalador/03_crypto.md) |
| 5 | Base de datos | [04_base_de_datos.md](desarrollo/directivas/instalador/04_base_de_datos.md) |
| 6 | División y sucursal | [05_division_y_sucursal.md](desarrollo/directivas/instalador/05_division_y_sucursal.md) |
| 7 | Configuración general | [07_configuracion_general.md](desarrollo/directivas/instalador/07_configuracion_general.md) |
| 8 | Usuarios y permisos | [08_usuarios_y_permisos.md](desarrollo/directivas/instalador/08_usuarios_y_permisos.md) |
| 9 | Notificaciones y respaldo | [09_notificaciones_y_respaldo.md](desarrollo/directivas/instalador/09_notificaciones_y_respaldo.md) |
| 10 | Verificación final y cierre | [10_verificacion_y_cierre.md](desarrollo/directivas/instalador/10_verificacion_y_cierre.md) |

El paso de base de datos debe conservar los datos existentes. El instalador no recrea una base ni aplica cambios de esquema sin la autorización correspondiente. Las claves y configuraciones existentes se conservan: un fallo de lectura no autoriza reemplazarlas ni regenerarlas.

La ubicación privada prevista para `.env`, `.crypto` y `storage` debe conciliarse con las directivas vigentes y verificarse antes de considerarla implementada. No se deben inferir rutas finales en el servidor a partir de este diseño.

## 4. URL pública y ubicación privada

La URL pública se construye con `routes.public_url_path` confirmado en instalador1 (por ejemplo `https://<sitio>/sistema/crm/`). El ingreso versionado es `https://<sitio><routes.public_url_path>releases/<versión>/`, y la entrada pública versionada de instalador2 es `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`; la entrada general `index.php` puede dirigir a una versión seleccionada mediante un mecanismo común aún por definir. Las versiones públicas versionadas deben corresponder a releases privadas con la misma versión.

Nunca se publica `vendor/`, `.env`, `.crypto`, `storage/` ni el código privado. No se generan URL que incluyan `/src/`. La estructura objetivo y el estado implementado deben verificarse por separado; en particular, el mapeo del hosting, el DocumentRoot, las reglas de reescritura y los permisos no se dan por confirmados.

## 5. Seguridad y preservación

- Las operaciones sensibles requieren HTTPS, autorización y protección CSRF.
- No mostrar secretos, contraseñas, claves, IV, tokens, credenciales ni trazas sensibles.
- No ejecutar comandos arbitrarios ni SQL recibido del usuario.
- No sobrescribir configuraciones privadas ni regenerar secretos existentes ante errores de lectura.
- No modificar el dump protegido ni ejecutar cambios SQL sin autorización específica.
- Distinguir siempre el diseño documentado de la implementación y de los resultados efectivamente verificados.

## 6. Estado conocido

Al 2026-12-20, el bootstrap autónomo, las descargas desde GitHub, la validación SHA-256, el modo manual, el segundo instalador, GitHub Actions y las pruebas del flujo completo siguen pendientes. Tampoco están verificados en hosting el usuario/grupo efectivo de PHP, su acceso a `HOME`, las ACL ni la configuración de cPanel.

**Actualización local 2026-12-26:** `WWW/instalador1/instalador.php` implementa localmente el mapa `CRM_INSTALL_HOME_V2`, la confirmación de rutas, `.env`, `.crypto`, la revisión y el enlace versionado de fase 2 (`CRM_INSTALL1_VERSION` inyectada por `scripts/compilar_instalador1.php`). `WWW/instalador2/releases/0.0.2/` implementa localmente la lectura/validación del mapa `V2`, el completado atómico de `storage_dir`/`releases`/`active_release`, y `preflight.php`/`security.php` migrados al mapa; las entradas públicas/Laravel, la alineación del empaquetado, el bloqueo HTTP de archivos internos, el wizard y las pruebas en hosting siguen pendientes.

**Actualización local 2026-12-27:** instalador2 implementa además la verificación de acceso a base de datos posterior al paso 2 (`?paso=base-datos`): lectura de `DB_*` desde `<HOME>/.config/.env`, conexión PDO sin seleccionar base, existencia con consulta preparada de solo lectura y decisión sobre base existente sin modificar datos. La validación de estructura y el resto de Fase 2 siguen pendientes; no se probó en hosting/HTTPS/MariaDB real ni se ejecutó SQL.

**Actualización local 2026-12-30:** instalador2 valida su ruta física (`<raíz pública>/releases/<versión>/instalador2/`), extrae el ZIP de datos en `data/`, lee `database_manifest.json` y compara la versión del paquete con `SYS_DATABASE_VERSIONS` (solo lectura); instalador1 aplica `chmod 0777` temporal sobre directorios existentes y creados —incluido `<HOME>` en descargas—, tras guardar `.env` muestra solo «Continuar a .crypto» y en la revisión muestra las instrucciones de destino para instalador2. **Pendiente de decisión:** el ZIP que genera `WWW/newdata/export_blank_keep_data_cmd.php` usa `blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip`, mientras instalador2 solo reconoce `blank_data_export_YYYYMMDD_HHMMSS.zip`. No se ejecutaron pruebas en servidor ni cambios SQL en esta actualización documental.
