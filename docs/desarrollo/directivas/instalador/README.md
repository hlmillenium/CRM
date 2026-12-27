# Directivas del instalador CRM

Secuencia solicitada el 2026-12-10. Los pasos describen objetivos; su documentación no acredita implementación o pruebas. Se conservan nombres históricos de archivos para no romper enlaces.

> **Redefinición de pasos en curso (2026-12-27).** Definidos hasta ahora para instalador2: **paso 1 = Acceso** (clave propia `crm_install2_issue_key()`); **paso 2 = Localizar/leer `home_dir.php` + verificación** (pantalla dividida Fase 1/Fase 2). La lista siguiente conserva la **numeración anterior** como antecedente; los pasos 3+ quedan pendientes de redefinición.

1. [Bootstrap, localización y preparación de directorios](01_localizacion_privada.md) — subpasos 1a, 1b y 1c; gate, comprobaciones básicas de 1a, captura de HOME de 1b y creación manual/verificación del directorio implementados localmente; selección de paquetes, descargas, revisión completa de rutas y verificación en hosting pendientes.
2. [Acceso al instalador](01_acceso.md) — autorización independiente con clave privada en archivo y sesión propia `__Host-Installer2SessionID` implementada localmente en instalador2; wizard e integración completa pendientes.
3. [Archivo .env y APP_KEY](02_env.md) — implementado localmente en instalador1 con pantalla dividida, diseño Minimalista, desplegables, `APP_KEY` protegida, `APP_URL` dinámica, `DB_PASSWORD` con repetición y `SESSION_TABLE` fijo; entrada general versionada y pruebas en hosting pendientes.
4. [Claves propias y .crypto](03_crypto.md) — implementado localmente en instalador1 con formato JSON `CRM_CRYPTO_V1` en `<HOME>/.config/.crypto`, `key_id` aleatorio, botón **Crear Crypto y Guardar** y estado Ok en verde; límites, rotación, custodia y validación en hosting pendientes.
5. [Base de datos](04_base_de_datos.md) — paso y confirmación manual retirados de instalador1 el 2026-12-24; la ayuda de creación manual y el flujo de base de datos se trasladan a instalador2, pendientes de definición. Instalador1 no realiza operaciones de base de datos.
6. [División y sucursal](05_division_y_sucursal.md).
7. [Configuración general](07_configuracion_general.md).
8. [Usuarios y permisos](08_usuarios_y_permisos.md).
9. [Notificaciones y respaldo](09_notificaciones_y_respaldo.md).
10. [Verificación final y cierre](10_verificacion_y_cierre.md).

El paso 1a es un único `instalador.php` PHP nativo, independiente de Laravel y de una conexión inicial a MariaDB. Las comprobaciones de acceso y preparación de rutas se completan antes de descargar o extraer paquetes. La pantalla «Revisar y aprobar» repite las comprobaciones reales de PHP; solo permite continuar cuando todas pasan. El directorio base de descargas es `<HOME>/descargas/`; el subdirectorio `<HOME>/descargas/<fecha_hora>/` se crea al subir los archivos. Conservar configuraciones y claves; no exponer secretos. Los pasos describen objetivos y no acreditan implementación o pruebas. Las referencias antiguas de numeración se entienden como antecedentes.

**Flujo implementado localmente en instalador1 (actualizado al 2026-12-25):** HOME/rutas/permisos → `<HOME>/descargas/` → `.env` → `.crypto` (**Crear Crypto y Guardar**) → menú de Revisión de configuración pantalla por pantalla → **Cerrar fase 1 y pasar a fase 2** (redirige a la URL versionada `releases/<versión>/instalador2/installer.php` sin `installer1_handoff`). La validación de base de datos y `db_reviewed.json` fueron retirados de instalador1.

## Convenciones de rutas y HOME

- `HOME` y `WWW` son marcadores lógicos / abreviaturas de uso documental del directorio privado y del árbol público/DocumentRoot; no son nombres literales que deban asumirse en el servidor. En el repositorio, `HOME/` y `WWW/` son etiquetas de referencia o ejemplo.
- **Contrato de despliegue vigente (actualizado 2026-12-25):** todos los componentes públicos del CRM se instalan bajo una única **`<raíz pública>`** contenida en el DocumentRoot, sin mover componentes: `<raíz pública>/instalador.php` (archivo único de instalador1), `<raíz pública>/releases/<versión>/instalador2/installer.php` (entrada pública versionada de fase 2) y las entradas y recursos públicos de CRM dentro de la misma raíz en `releases/<versión>/`. El archivo `instalador.php` tiene `__DIR__ = <raíz pública>`. Las rutas `WWW/instalador1/`, `WWW/instalador2/` y `WWW/crm/` del repositorio son ubicaciones de origen/empaquetado; no son el contrato de despliegue ni URL. Su alineación con la distribución versionada está pendiente.
- La `<raíz pública>` se obtiene con `realpath(__DIR__)` de `instalador.php` y se contrasta con `realpath(DOCUMENT_ROOT)`. El camino público `routes.public_url_path` (por ejemplo `/crm/` o `/sistema/crm/`) se calcula como sufijo relativo; si la raíz no está contenida en DocumentRoot, el instalador se detiene. En el paso **Rutas y permisos** se muestra y pide confirmar la URL pública del CRM con HTTPS (`https://<sitio>/<camino>/`).
- **Mapa único:** `<raíz pública>/.config/home_dir.php` (equivale a `__DIR__/.config/home_dir.php`) es la fuente de verdad de rutas. Formato objetivo `CRM_INSTALL_HOME_V2`; incluye `home` (raíz privada), `config_dir`, `routes.public_root`, `routes.document_root`, `routes.public_url_path`, `routes.installer_directory`, `remote_ip`, `created_at`; instalador2 agrega `storage_dir`, `releases` y `active_release`. Es archivo regular, sin enlace simbólico, `0600`, con respuesta 404 a acceso directo y `.config/` denegado por el servidor. Véase [contrato en el manual](../../../manual_instalacion.md) y [localización privada](01_localizacion_privada.md).
- **Resolución por componente:** la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni `REQUEST_URI`/`SCRIPT_NAME`; lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2`, valida que `routes.public_root` coincida con la raíz derivada y continúa con su lógica de fase 2. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos. Laravel lee el mapa desde la entrada pública fija, valida `routes.public_root`, resuelve la release y define constantes (`CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`, etc.) antes de cargar `vendor/autoload.php` y `bootstrap/app.php`; el bootstrap usa `useEnvironmentPath`, `useStoragePath` y `usePublicPath` con esas constantes, sin heurísticas `dirname`/`basename`. `artisan` y demás puntos de entrada cargan el mismo mapa. **Estado actual (2026-12-26):** `WWW/instalador2/releases/0.0.2/` implementa localmente la lectura/validación de `CRM_INSTALL_HOME_V2`, el completado atómico de `storage_dir`/`releases`/`active_release` y el diagnóstico/seguridad por mapa; la integración Laravel, el bloqueo HTTP y la verificación en hosting están pendientes.
- Las URL usan la ruta pública confirmada: la entrada versionada de instalador2 es `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`. Instalador1 se compila con `scripts/compilar_instalador1.php`, que inyecta la versión de `version.json` en `CRM_INSTALL1_VERSION`. `BASE_URL` se resuelve dinámicamente para dominio y subdirectorio; no se fija en código.
- El punto **1a** comprueba el entorno y selecciona paquetes; no pide HOME.
- El punto **1b** solicita la ruta física absoluta del directorio HOME privado del CRM, sin prellenar con el home del usuario. Luego muestra instrucciones para que el usuario cree manualmente la carpeta y asigne permisos `777` temporales (terminal Linux o cPanel) y, al pulsar «Comprobar home y crear archivo de configuración del mismo», valida el directorio y lo registra en `__DIR__/.config/home_dir.php` junto con las rutas confirmadas. El archivo incluye `home`, `remote_ip`, `created_at` y `routes`, además de la marca `CRM_INSTALL_HOME_V2`.
- En una instalación previa, instalador1 obtiene de ese archivo la ruta física de HOME. Antes de autorizar solo utiliza esa ruta para localizar el archivo de confirmación; no carga ni muestra el resto de la configuración. Un `home_dir.php` anterior o incompleto no se completa por inferencia ni se sobrescribe automáticamente.

[Estado de directorios](../../../estructura_directorios_crm.md) · [Estado de configuración y verificación de instalador1](estado_configuracion_instalador1.md) · [Dudas pendientes](../../../../dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md).

[Validación de instalación previa](validacion_instalacion_previa.md).

## Nomenclatura y ubicación aprobadas — 2026-12-21

- **instalador1** es la fase primaria: un solo archivo público llamado `instalador.php`, PHP nativo y autónomo, sin archivos PHP auxiliares. En despliegue reside en `<raíz pública>/instalador.php`; en el repositorio se ubica bajo `WWW/instalador1/` como origen/empaquetado.
- **instalador2** es la fase posterior en PHP nativo, no Laravel; puede tener varios archivos. En despliegue, su entrada pública versionada es `<raíz pública>/releases/<versión>/instalador2/installer.php`; en el repositorio, `WWW/instalador2/` es el origen/empaquetado (conserva `index.php` como selector de releases y `releases/<versión>/`). La lectura/validación del mapa `CRM_INSTALL_HOME_V2` está implementada localmente en la release 0.0.2; la alineación del empaquetado y la verificación en hosting están pendientes.
- `WWW` designa el árbol público/DocumentRoot en el ejemplo. El paso 1 debe mostrar las rutas relativas al DocumentRoot y las rutas físicas resueltas para ambos instaladores, sin asumir el mapeo del hosting, y confirmar la raíz pública.
- Esta decisión reemplaza las descripciones anteriores de la fase 2 como Laravel y de lógica PHP privada del instalador dentro de `HOME/crm/` o de una release. El código privado de CRM permanece en `HOME/crm/` y su código público en `WWW/crm/`; no se autoriza publicar configuración, claves, dependencias o almacenamiento privados.
- El código ejecutable dentro del árbol público requiere controles de acceso, HTTPS, CSRF, protección contra repetición y prevención de exposición de secretos. El diseño detallado y sus pruebas siguen pendientes.
- Los nombres identifican fases, no versiones. El gate de instalador1 y la entrada versionada de instalador2 están implementados localmente; la instalación completa y la validación de ambas fases en hosting siguen pendientes.

## Validación de instalación previa

La señal acordada es la existencia de `__DIR__/.config/home_dir.php` o de cualquier entrada dentro de `__DIR__/.config/`. La detección inicial solo comprueba entradas; cuando hay una instalación previa, se lee de forma validada únicamente el valor HOME de `home_dir.php` para ubicar la clave. Si no hay estado, se continúa sin autorización previa; si hay estado y HOME no puede resolverse con seguridad, el proceso se detiene sin inferir una ruta. La clave se guarda en `<HOME ingresado>/.config/install/` (el HOME registrado es directamente la raíz privada del CRM; no se agrega `crm`) y debe validarse antes de permitir el acceso a instalador2. Véase [validacion_instalacion_previa.md](validacion_instalacion_previa.md).

**Estado local:** el gate, la pantalla de estado con tabla completa, la emisión y validación de la clave, la exigencia unificada de la clave con `handoff` vigente, los pasos Base de datos/.env/.crypto, el menú de revisión, el mapa `CRM_INSTALL_HOME_V2` y el cierre de fase 1 hacia la URL versionada `releases/<versión>/instalador2/installer.php` están implementados. El Paso 2 de verificación, el wizard completo de instalador2, la integración Laravel, el bloqueo HTTP y la validación en hosting siguen pendientes; la lectura/validación del mapa en instalador2 está implementada localmente. Véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md).


## detectar instalación previa

1. DETECTAR LA CARPETA DEL CRM
- Resolver la URL pública desde la raíz pública confirmada (`routes.public_url_path` del mapa) y la configuración confiable del servidor; agregar la ruta pública acordada de la fase correspondiente. No fijar dominio ni subdirectorio en código.
- Obtener la ubicación física del instalador desde `__DIR__`; en instalador1, `realpath(__DIR__)` es `<raíz pública>`. Contrastar con `realpath(DOCUMENT_ROOT)` para derivar el camino público completo; si no está contenida, detenerse.
- Las referencias `WWW/...` identifican archivos del repositorio, no URL. No comparar `REQUEST_URI` ni `SCRIPT_NAME` con esas ubicaciones físicas ni bloquear por diferencias causadas por alias, subdirectorios, reescrituras o proxy. Los encabezados reenviados solo se aceptan desde proxies declarados confiables.

2. BUSCAR UNA INSTALACIÓN PREVIA
- La detección de instalación previa se hace únicamente en `__DIR__/.config/`, nunca buscando `.config` en HOME ni en otros directorios públicos.
- Archivo a buscar primero: `__DIR__ . '/.config/home_dir.php'`, junto a
  `instalador.php`.
- No usar $_SERVER['HOME'], getenv('HOME') ni "~" para esta detección, y no
  tomar la .config del home como señal de que el CRM ya está instalado.
- Si no existe ningún estado en `__DIR__/.config/`, seguir con la instalación normal.
- Si existe algo, puede estar incompleto: no sobrescribir ni borrar.

3. AUTORIZACIÓN
- Resolver HOME leyendo de forma validada únicamente su valor `home` en el mapa `home_dir.php`;
  no cargar ni mostrar otras configuraciones. Luego generar 32 bytes aleatorios,
  guardarlos como hexadecimal en un archivo exclusivo bajo
  `<HOME ingresado>/.config/install/confirm_YYYYMMDD_HHMMSS_<sufijo>.key` y pedir
  al usuario que ingrese el contenido leído desde ese archivo privado. El HOME
  registrado es directamente la raíz privada del CRM; no se agrega otro `crm`.
- El mapa debe validar `format = CRM_INSTALL_HOME_V2`, `routes.public_root` coincidente con `<raíz pública>` y los campos obligatorios; un archivo anterior o incompleto se rechaza sin sobrescribir.
- Si hay estado en `__DIR__/.config/` pero falta `home_dir.php` o su valor no es
  válido, detenerse de forma segura; no adivinar HOME ni emitir una clave en otra ruta.
- El formulario no muestra la clave. Se valida mediante comparación de tiempo
  constante, requiere HTTPS, CSRF y sesión segura, y limita intentos.
- Una clave validada se consume y no se conserva en la sesión ni en logs.
- Si es correcta, continuar hasta instalador2 preservando los datos existentes.

4. PASO A INSTALADOR2
- Pasar la autorización por sesión o POST, nunca en la URL.
- instalador2 la vuelve a comprobar y rechaza el acceso directo sin ella.

5. INSTALADOR2 (por módulos)
- Revisar qué está completo, incompleto o ausente en cada módulo.
- Si falta algo, mostrar un resumen de la instalación (sin contraseñas ni
  claves) y pedir solo lo que falta, un módulo por paso.
- Guardar cada módulo al terminarlo, para poder retomar.
- Módulos: [LISTAR; si no, proponerlos y esperar mi aprobación].

La implementación local del gate y su estado se describen en [validacion_instalacion_previa.md](validacion_instalacion_previa.md).
