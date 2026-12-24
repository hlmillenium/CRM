# Directivas del instalador CRM

Secuencia solicitada el 2026-12-10. Los pasos describen objetivos; su documentación no acredita implementación o pruebas. Se conservan nombres históricos de archivos para no romper enlaces.

1. [Bootstrap, localización y preparación de directorios](01_localizacion_privada.md) — subpasos 1a, 1b y 1c; gate, comprobaciones básicas de 1a, captura de HOME de 1b y creación manual/verificación del directorio implementados localmente; selección de paquetes, descargas, revisión completa de rutas y verificación en hosting pendientes.
2. [Acceso al instalador](01_acceso.md) — transferencia de sesión protegida implementada localmente; wizard e integración completa pendientes.
3. [Archivo .env y APP_KEY](02_env.md) — implementado localmente en instalador1 con pantalla dividida, diseño Minimalista, desplegables, `APP_KEY` protegida, `APP_URL` dinámica, `DB_PASSWORD` con repetición y `SESSION_TABLE` fijo; entrada general versionada y pruebas en hosting pendientes.
4. [Claves propias y .crypto](03_crypto.md) — implementado localmente en instalador1 con formato JSON `CRM_CRYPTO_V1` en `<HOME>/.config/.crypto`, `key_id` aleatorio, botón **Crear Crypto y Guardar** y estado Ok en verde; límites, rotación, custodia y validación en hosting pendientes.
5. [Base de datos](04_base_de_datos.md) — paso informativo previo a `.env` implementado localmente en instalador1; confirmación manual persistente en `<HOME>/.config/db_reviewed.json`; sin conexión a MariaDB desde instalador1.
6. [División y sucursal](05_division_y_sucursal.md).
7. [Configuración general](07_configuracion_general.md).
8. [Usuarios y permisos](08_usuarios_y_permisos.md).
9. [Notificaciones y respaldo](09_notificaciones_y_respaldo.md).
10. [Verificación final y cierre](10_verificacion_y_cierre.md).

El paso 1a es un único `instalador.php` PHP nativo, independiente de Laravel y de una conexión inicial a MariaDB. Las comprobaciones de acceso y preparación de rutas se completan antes de descargar o extraer paquetes. La pantalla «Revisar y aprobar» repite las comprobaciones reales de PHP; solo permite continuar cuando todas pasan. El directorio base de descargas es `<HOME>/descargas/`; el subdirectorio `<HOME>/descargas/<fecha_hora>/` se crea al subir los archivos. Conservar configuraciones y claves; no exponer secretos. Los pasos describen objetivos y no acreditan implementación o pruebas. Las referencias antiguas de numeración se entienden como antecedentes.

**Flujo implementado localmente en instalador1 (2026-12-23):** HOME/rutas/permisos → `<HOME>/descargas/` → Base de datos (confirmación manual) → `.env` → `.crypto` (**Crear Crypto y Guardar**) → menú de Revisión de configuración pantalla por pantalla → **Cerrar fase 1 y pasar a fase 2** (redirige a `instalador2/`).

## Convenciones de rutas y HOME

- `HOME` y `WWW` son marcadores lógicos / abreviaturas de uso documental del HOME físico de la cuenta (directorio privado) y del árbol público real/DocumentRoot; no son nombres literales que deban asumirse en el servidor. La ruta real puede ser Windows, Linux, FreeBSD, macOS u otro sistema; no se asume un sistema operativo ni una ruta concreta. En GitHub, `HOME/` y `WWW/` son carpetas de referencia o ejemplo de esa separación; el instalador resuelve `WWW/` como `__DIR__` y guarda la ruta física del `HOME` real en `home_dir.php`.
- Las expresiones `WWW/instalador1/` y `WWW/instalador2/` nombran ubicaciones de archivos en el árbol del repositorio que se procesan y guardan en GitHub. No son URL ni valores para comparar con la solicitud HTTP.
- Las URL sí usan las rutas públicas acordadas para cada fase: `BASE_URL . '/instalador1/instalador.php'` y `BASE_URL . '/instalador2/'`. `BASE_URL` se resuelve dinámicamente para el dominio y subdirectorio efectivo del sitio; no se fija en código.
- `__DIR__` es la ruta física del directorio que contiene el PHP actualmente ejecutado. Para instalador1, `__DIR__/.config/` queda junto a `WWW/instalador1/instalador.php`.
- El punto **1a** comprueba el entorno y selecciona paquetes; no pide HOME.
- El punto **1b** solicita la ruta física absoluta del directorio HOME privado del CRM, sin prellenar con el home del usuario. Luego muestra instrucciones para que el usuario cree manualmente la carpeta y asigne permisos `777` temporales (terminal Linux o cPanel) y, al pulsar «Comprobar home y crear archivo de configuración del mismo», valida el directorio y lo registra en `__DIR__/.config/home_dir.php`. El archivo incluye `home`, `remote_ip`, `created_at` y `routes`, además de la marca `CRM_INSTALL_HOME_V1`.
- En una instalación previa, instalador1 obtiene de ese archivo la ruta física de HOME. Antes de autorizar solo utiliza esa ruta para localizar el archivo de confirmación; no carga ni muestra el resto de la configuración.

[Estado de directorios](../../../estructura_directorios_crm.md) · [Estado de configuración y verificación de instalador1](estado_configuracion_instalador1.md) · [Dudas pendientes](../../../../dev_state/questions/2026-12-10-instalador-rutas.md).

[Validación de instalación previa](validacion_instalacion_previa.md).

## Nomenclatura y ubicación aprobadas — 2026-12-21

- **instalador1** es la fase primaria, ubicada en `WWW/instalador1/`. Contiene un solo archivo público llamado `instalador.php`, PHP nativo y autónomo, sin archivos PHP auxiliares.
- **instalador2** es la fase posterior, ubicada en `WWW/instalador2/`. Puede tener varios archivos, todos en PHP nativo; no es Laravel.
- `WWW` designa el árbol público. El paso 1 debe mostrar las rutas relativas al DocumentRoot y las rutas físicas resueltas para ambos instaladores, sin asumir el mapeo del hosting.
- Esta decisión reemplaza las descripciones anteriores de la fase 2 como Laravel y de lógica PHP privada del instalador dentro de `HOME/crm/` o de una release. El código privado de CRM permanece en `HOME/crm/` y su código público en `WWW/crm/`; no se autoriza publicar configuración, claves, dependencias o almacenamiento privados.
- El código ejecutable dentro del árbol público requiere controles de acceso, HTTPS, CSRF, protección contra repetición y prevención de exposición de secretos. El diseño detallado y sus pruebas siguen pendientes.
- Los nombres identifican fases, no versiones. El gate de instalador1 y la entrada versionada de instalador2 están implementados localmente; la instalación completa y la validación de ambas fases en hosting siguen pendientes.

## Validación de instalación previa

La señal acordada es la existencia de `__DIR__/.config/home_dir.php` o de cualquier entrada dentro de `__DIR__/.config/`. La detección inicial solo comprueba entradas; cuando hay una instalación previa, se lee de forma validada únicamente el valor HOME de `home_dir.php` para ubicar la clave. Si no hay estado, se continúa sin autorización previa; si hay estado y HOME no puede resolverse con seguridad, el proceso se detiene sin inferir una ruta. La clave se guarda en `<HOME ingresado>/.config/install/` (el HOME registrado es directamente la raíz privada del CRM; no se agrega `crm`) y debe validarse antes de permitir el acceso a instalador2. Véase [validacion_instalacion_previa.md](validacion_instalacion_previa.md).

**Estado local:** el gate, la pantalla de estado con tabla completa, la emisión y validación de la clave, la exigencia unificada de la clave con `handoff` vigente, los pasos Base de datos/.env/.crypto, el menú de revisión y el cierre de fase 1 hacia `instalador2/` están implementados. El Paso 2 de verificación, el wizard completo de instalador2 y la validación en hosting siguen pendientes. Véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md).


## detectar instalación previa

1. DETECTAR LA CARPETA DEL CRM
- Resolver `BASE_URL` dinámicamente según la solicitud y la configuración confiable del servidor; agregar la ruta pública acordada de la fase correspondiente.
- Obtener la ubicación física del instalador desde `__DIR__`.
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
- Resolver HOME leyendo de forma validada únicamente su valor en `home_dir.php`;
  no cargar ni mostrar otras configuraciones. Luego generar 32 bytes aleatorios,
  guardarlos como hexadecimal en un archivo exclusivo bajo
  `<HOME ingresado>/.config/install/confirm_YYYYMMDD_HHMMSS_<sufijo>.key` y pedir
  al usuario que ingrese el contenido leído desde ese archivo privado. El HOME
  registrado es directamente la raíz privada del CRM; no se agrega otro `crm`.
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
