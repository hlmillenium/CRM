# CRM — Instrucciones y decisiones del instalador (consolidado)

**Estado:** documento vigente de instrucciones, procesos y decisiones **aplicables** de instalador1 e instalador2.
**Fecha de consolidación:** 2026-12-26.
**Regla de uso:** aquí va **solo lo actual y necesario**; lo obsoleto se referencia en `temp/LISTADO_ARCHIVOS_A_BORRAR.md`.

**Fuentes consolidadas (subordinadas a este documento):**

- `docs/desarrollo/directivas/instalador/README.md` y `01_…` a `10_…`
- `docs/manual_instalacion.md`, `docs/estructura_directorios_crm.md`
- `AGENTS.md` §4.2.1, §4.4, §5, §5.1, §5.3, §5.4, §5.5, §7.1.4
- `temp/instalador2_requerimientos.md` (su cuestionario `temp/instalador2_preguntas.md` fue consolidado y retirado el 2026-12-26)
- `dev_state/improvements/2026-12-10-instalador-rutas.md`, `dev_state/improvements/2026-12-12-instalador.md`
- `temp/instalador markdowns/implementar instalador.md` (plantilla centralizada; retirada el 2026-12-26)

**Advertencia:** describe objetivos y decisiones; su documentación **no acredita implementación ni pruebas**. No autoriza cambios de código, SQL ni despliegues. No registrar secretos.

---

## 1. Arquitectura de instalación

- **Instalación en 2 fases.** `instalador1` es la fase primaria (PHP nativo, un único archivo, sin Laravel/Composer/Livewire). `instalador2` es la fase posterior (PHP nativo, puede tener varios archivos).
- **instalador1:** se despliega como `<raíz pública>/instalador.php` (`__DIR__ = <raíz pública>`); en el repositorio reside bajo `WWW/instalador1/` (origen/empaquetado).
- **instalador2:** entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php`; en el repositorio `WWW/instalador2/` (conserva `index.php` como selector de releases y `releases/<versión>/`).
- **Contrato de raíz pública:** todos los componentes públicos se instalan bajo **una única `<raíz pública>`** contenida en el `DocumentRoot`, sin mover componentes. Incluye `instalador.php`, `releases/<versión>/instalador2/installer.php`, las entradas/recursos públicos de CRM en `releases/<versión>/` y `.config/home_dir.php`.
- **Nombre de archivos:** se conservan nombres históricos para no romper enlaces; `WWW/instalador1/`, `WWW/instalador2/`, `WWW/crm/` son ubicaciones de origen/empaquetado, no URL ni contrato de despliegue.
- **Compatibilidad mínima:** PHP 8.0 para el instalador nativo; CRM en PHP 8.4. Requiere `PDO`, `pdo_mysql`, `OpenSSL`, `JSON`, `mbstring`.
- **Sesiones independientes:** instalador1 e instalador2 usan sesiones propias. instalador2 usa `__Host-Installer2SessionID` (`Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/`, sin `Domain`) y regenera el ID tras validar la clave.
- **Independencia entre fases:** instalador1 e instalador2 son procesos **independientes**. Cada uno tiene su **propio** mecanismo de clave privada en archivo: instalador1 usa `crm_install1_issue_confirmation()` (`confirm_*.key`); instalador2 usa `crm_install2_issue_key()` (`installer2_*.key`). Ninguno reutiliza ni depende del código del otro.

---

## 2. Mapa único de instalación (`CRM_INSTALL_HOME_V2`)

- **Fuente única de verdad:** `<raíz pública>/.config/home_dir.php` (`= __DIR__/.config/home_dir.php`). No se busca `home_dir.php` en ancestros ni se deduce la raíz desde `REQUEST_URI`/`SCRIPT_NAME`.
- **Detección y confirmación:** instalador1 toma `realpath(__DIR__)` (que es `<raíz pública>`), lo contrasta con `realpath(DOCUMENT_ROOT)` y deriva `routes.public_url_path` (p. ej. `/crm/`, `/sistema/crm/`). Si la raíz no está contenida en el `DocumentRoot`, se detiene. En **Rutas y permisos** muestra y pide confirmar la URL pública con HTTPS.
- **Campos mínimos:** `format`, `home` (raíz privada), `config_dir` (`<home>/.config`), `storage_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `routes.installer_directory`, `remote_ip`, `created_at`. instalador2 agrega `releases` (versión → `private`/`public`) y `active_release`. **No contiene secretos.**
- **Representación (2026-12-26):** archivo PHP que **retorna el array**, precedido por el guard `if (!defined('CRM_INSTALL_MAP')) { http_response_code(404); exit; }`; el lector define `CRM_INSTALL_MAP` y hace `require` (no `require_once`). Sin Base64 ni parseo de comentarios.
- **Protección:** archivo regular, legible, sin enlace simbólico, permisos `0600`, respuesta 404 a acceso directo y `.config/` denegado por el servidor.
- **Escritura:** instalador1 crea los campos base; instalador2 completa `storage_dir`, `releases` y `active_release` con actualización atómica, validación previa y conservación de campos existentes.
- **Un `home_dir.php` anterior o incompleto** no se completa por inferencia ni se sobrescribe automáticamente.

---

## 3. Resolución de rutas por componente

- **Entrada versionada de instalador2:** deriva `<raíz pública>` con **desplazamiento fijo de tres niveles** `dirname(__DIR__, 3)`; lee el mapa `V2` y valida que `routes.public_root` coincida con la raíz derivada. No depende de una entrada puente `<raíz pública>/instalador2/index.php`.
- **Laravel web:** la entrada pública lee el mapa desde una ruta relativa fija a su ubicación, valida `routes.public_root`, resuelve la release con `releases`/`active_release` y define `CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`, `CRM_PUBLIC_URL_PATH` **antes** de cargar `vendor/autoload.php` y `bootstrap/app.php`.
- **Bootstrap de Laravel:** usa `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)`, `usePublicPath(CRM_PUBLIC_ROOT)`. **No** usa `dirname`/`basename`, ni `public_html/crm`, ni `shared/storage` como inferencias. Los `config/*.php` permanecen en la release.
- **Laravel CLI y otros puntos de entrada** (`artisan`, colas, pruebas): cargan el mismo mapa, definen las mismas constantes antes de `bootstrap/app.php` y fallan de forma controlada si el mapa falta o no coincide.
- **Caché y storage:** si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras cambiar `.env`, rutas o storage, se limpia y regenera. `storage_dir` debe contener `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles.
- **Ubicación privada:** `.env` → `<HOME físico del CRM>/.config/.env`; `.crypto` → `<HOME físico del CRM>/.config/.crypto`. `shared/.env` es ubicación de transición y no se mueve ni sobrescribe automáticamente.

---

## 4. Flujo implementado localmente en instalador1 (actualizado 2026-12-26)

HOME/rutas/permisos → `<HOME>/descargas/` → `.env` → `.crypto` (**Crear Crypto y Guardar**) → menú de **Revisión de configuración** pantalla por pantalla → **Cerrar fase 1 y pasar a fase 2** (redirige a la URL versionada `releases/<versión>/instalador2/installer.php`).

- El **paso 1b** solicita la ruta física absoluta del HOME privado sin prellenar con el home del usuario; luego guía a crear la carpeta con permisos `777` temporales y valida al pulsar «Comprobar home y crear archivo de configuración del mismo».
- **Paso 1a** es un único `instalador.php` que comprueba entorno y selecciona paquetes; **no** pide HOME ni conecta a MariaDB. La pantalla «Revisar y aprobar» repite las comprobaciones reales de PHP.
- **`.env`:** pantalla dividida, diseño Minimalista, desplegables; `APP_KEY` protegida (existente mostrable en campo no editable con botón Generar inactivo), `APP_URL` dinámica, `DB_PASSWORD` con repetición, `SESSION_TABLE` fijo.
- **`.crypto`:** formato JSON `CRM_CRYPTO_V1` en `<HOME>/.config/.crypto`, AES-256-GCM 32 bytes generados con `random_bytes`, `key_id` aleatorio (8 hex), botón **Crear Crypto y Guardar**, estado Ok en verde; la clave **nunca** se muestra fuera de esa pantalla.
- **Base de datos:** paso y confirmación **retirados** de instalador1 (2026-12-24); `db_reviewed.json` eliminado de ambos instaladores. La ayuda de creación de base y su flujo se trasladan a instalador2 (pendiente de definición). Instalador1 **no** realiza operaciones de base de datos.

---

## 5. Pasos 1 y 2 de instalador2 (redefinición 2026-12-27)

- **Paso 1 — acceso (mecanismo propio e independiente).** instalador2 usa su **propio** código, **independiente** de instalador1: `crm_install2_issue_key()` crea `<HOME>/.config/install/installer2_YYYYMMDD_HHMMSS_<8hex>.key`, muestra la ruta lógica y **pide ingresarlo**; valida con comparación de tiempo constante (`hash_equals`), vigencia de 15 minutos y throttle persistente (3 fallos → 30 minutos), con sesión propia `__Host-Installer2SessionID`. **No** reutiliza ni depende del código de instalador1.
- **Paso 2 — localizar/leer `home_dir.php` + verificación (pantalla dividida).** Deriva `<raíz pública>` con `dirname(__DIR__, 3)` y lee/valida `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`). Pantalla dividida con el **mismo esquema de colores y formato de instalador1**: arriba-izquierda, botones **`Fase 1`** y **`Fase 2`** (por defecto `Fase 2`); al pulsar `Fase 1` se invierte el estado. Con el mapa leído: bajo **`Fase 1`** se muestra la **lista de verificación de instalador1**; bajo **`Fase 2`** el **primer renglón es `home_dir`** con estado **«Leído ok»**. Si el mapa falta o es inválido, no se muestran listas y se detiene de forma segura.
- **Numeración:** los pasos 3+ quedan pendientes de redefinición. Correcciones aplicadas en `docs/manual_instalacion.md` §3 y `docs/desarrollo/directivas/instalador/README.md`.
- **D-01.** instalador2 genera su propia clave privada en archivo bajo `<HOME>/.config/install/`.
- **D-02/§F.** Resolución de raíz por `dirname(__DIR__, 3)` y validación de `routes.public_root`.
- **D-03.** Exige `home_dir.php` válido, `.env` válido y `.crypto` válido. **No** exige `db_reviewed.json`. Si falta alguno, muestra estado y no emite clave.
- **D-04.** Validación estructural completa, sin mostrar contenido: archivos regulares, legibles, sin enlaces simbólicos. `.env`: `APP_KEY` base64 de 32 bytes sin duplicados en conflicto. `.crypto`: JSON `CRM_CRYPTO_V1`, `aes-256-gcm`, `active_key_id` de 8 hex y clave activa de 32 bytes.
- **D-05/D-06.** Emisión automática al abrir instalador2; archivo `<HOME>/.config/install/installer2_YYYYMMDD_HHMMSS_<8hex>.key`, 32 bytes hex (64 caracteres), `0600`, sin enlaces simbólicos.
- **D-07/D-08.** Vigencia 15 minutos; se intenta eliminar al vencer; se eliminan claves previas antes de emitir una nueva.
- **D-09.** Tres intentos fallidos invalidan la clave y bloquean 30 minutos de forma persistente mediante `<HOME>/.config/install/installer2_throttle.json` (`CRM_INSTALL2_THROTTLE_V1`, `blocked_until` UTC, `failed_at`, `0600`, escritura atómica).
- **D-10/D-11/D-12.** Consumo y aviso seguro si falla el borrado; sesión propia `__Host-Installer2SessionID`; caducidad 15 minutos de inactividad renovable.
- **D-13.** `installer1_handoff` deja de emitirse/leerse; instalador1 conserva su marca interna y la clave de confirmación para reinstalaciones.
- **Formulario:** no muestra la clave; validación por comparación de tiempo constante; HTTPS, CSRF, sesión segura y límite de intentos. Una clave validada se consume y no se conserva en sesión ni en logs.

---

## 6. Base de datos en instalador2 (parcial, aprobado 2026-12-24)

- **E-01.** Tras validar la clave, pasa al paso de base de datos: primero conectividad, luego existencia de la base.
- **E-02.** Acceso **exclusivamente** por PDO y consultas preparadas; sin concatenación SQL, sin SQL libre, sin escritura en esta etapa.
- **E-03.** Conectividad con `DB_CONNECTION`, `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD` de `<HOME>/.config/.env`; sin seleccionar base. Si falla, error seguro sin credenciales/trazas y reintento.
- **E-04.** Existencia de base con consulta preparada de solo lectura a `information_schema.SCHEMATA` contra `DB_DATABASE`; si no existe, informar e instruir creación manual.
- **E-06.** Base existente: preguntar si se conserva; si no, no modificar/borrar nada y mostrar instrucciones; si sí, continuar a validación de estructura (paso posterior, fuera de alcance).
- **E-07.** Pantalla dividida: tabla de estado + formulario/acciones.
- **Estado local (2026-12-30):** implementadas localmente E-01 a E-04, E-06 (decisión conservar/no conservar sin modificar datos) y E-07 en `WWW/instalador2/releases/0.0.2/installer.php`, además de la extracción del ZIP de datos en `data/`, la lectura de `database_manifest.json` y la comparación de solo lectura de versión contra `SYS_DATABASE_VERSIONS`; la validación de estructura posterior sigue fuera de alcance. **Pendiente de decisión:** el generador local produce `blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip` y instalador2 solo acepta `blank_data_export_YYYYMMDD_HHMMSS.zip`. No probado en hosting/HTTPS/MariaDB real; sin cambios SQL. Véase `docs/desarrollo/modulos/instalador/funciones/instalador2_base_datos.md`.

---

## 7. Localización privada, autorización y flujo de cierre

- **Señal de instalación previa:** existencia de `__DIR__/.config/home_dir.php` o de cualquier entrada en `__DIR__/.config/`. No se usa `$_SERVER['HOME']`, `getenv('HOME')` ni `~`.
- **Autorización:** se resuelve HOME leyendo solo su valor `home` del mapa; se generan 32 bytes aleatorios en `<HOME ingresado>/.config/install/confirm_…_.key` y se pide al usuario el contenido. El HOME registrado es la raíz privada del CRM (no se agrega `crm`).
- **Si hay estado pero `home_dir.php` falta o es inválido:** detenerse de forma segura; no adivinar HOME.
- **Paso a instalador2:** la autorización se pasa por sesión o POST, **nunca** por URL; instalador2 la recompone y rechaza acceso directo sin ella.

---

## 8. Configuración privada y secretos

- **`.env`/`.env_prod`/`.crypto`** en `<HOME físico del CRM>/.config/`; fuera del área pública y de las releases.
- **Clave AES-256-GCM global** (32 bytes) para todo el sistema; no hay claves por sucursal; se guarda en el directorio privado definido por el instalador. Formatos: `CRM_CRYPTO_V1` (JSON). Cifrar dos veces el mismo dato debe dar resultados distintos (sin IV fijo).
- **Nunca** se muestran claves, IV, tokens, credenciales ni trazas en pantalla, logs, emails o auditorías (excepción: la clave de instalación solo en su pantalla autorizada).
- **No se regeneran** claves por fallos de lectura.
- **`.config/`** denegado por el servidor; `home_dir.php` responde 404 a acceso directo.

---

## 9. Máquina de estados de `version.json` y modo desarrollo

- `version.json` de la raíz del repositorio es maestro; el empaquetado sincroniza su contenido con el release; en ejecución se consulta el `version.json` del release activo.
- Indicador booleano `desarrollo` en `version.json` sin incrementar la versión: **solo** `true` habilita la posibilidad de recuperación.
- Modo desarrollo requiere además `desarrollo.json` privado válido (fuera de `public_html` y del repositorio), con permisos restrictivos, habilitación explícita, hash Argon2id de la clave y lista de operaciones permitidas. **Nunca** guardar la clave en texto plano.
- En producción se ignora `desarrollo.json` y se excluyen código/rutas de recuperación del paquete; verificar con pruebas negativas.

---

## 10. Empaquetado y despliegue

- Todos los componentes públicos bajo **una única `<raíz pública>`**; no publicar código, `vendor/`, `.env`, `.crypto`, `storage/` ni configuración privada.
- **Releases simultáneas:** cada versión pública reside en `<raíz pública>/releases/<versión>/` e incluye sus entradas y recursos; la base compartida mantiene compatibilidad hacia atrás.
- **URLs:** instalador1 `https://<sitio><routes.public_url_path>instalador.php`; instalador2 versionado `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`. Nunca generar una URL con `/src/`.
- **Compilación de instalador1:** `scripts/compilar_instalador1.php` inyecta la versión de `version.json` en `CRM_INSTALL1_VERSION` y exige que exista `WWW/instalador2/releases/<versión>/installer.php`.
- **Entregables:** dos ZIP; el usuario descomprime manualmente el ZIP del instalador; instalador2 descompone el ZIP de la aplicación. `vendor/` y assets compilados van preempaquetados; el usuario final no ejecuta Composer/npm/Vite.

---

## 11. Seguridad transversal

- Solo HTTPS. Protección CSRF, límite de intentos, sesiones de recuperación breves.
- No SQL arbitrario, no comandos libres, no exposición de secretos. Ante fallos de validación, **denegar por defecto**.
- Preservar datos y configuraciones existentes; sin `DROP`/`TRUNCATE`/`migrate:fresh`.
- La entrada pública general `<raíz pública>/index.php` redirige al CRM de la versión principal seleccionada.
- El servidor debe permitir HTTP **únicamente** a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos.

---

## 12. Estado local vs pendiente (referencia)

- **Implementado local (2026-12-26):** mapa `V2`, confirmación de rutas/URL y enlace versionado en instalador1; lectura/validación `V2` y completado atómico en instalador2 `releases/0.0.2/`; paso 0 completo; `.env` y `.crypto` en instalador1.
- **Pendiente:** ver `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` (secciones A–E). No declarar implementada ni probada la integración hasta prueba HTTP/CLI en hosting.

---

**FIN DEL DOCUMENTO** — Consolidado de instrucciones del instalador.
