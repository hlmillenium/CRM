# Paso 1 · Bootstrap, localización y preparación de directorios

**Estado: gate, comprobaciones básicas de 1a, captura de HOME de 1b, creación manual/verificación del directorio, clave unificada con `handoff` vigente, pantalla de estado con tabla completa y preparación de `<HOME>/descargas/` implementados localmente; selección/descarga de paquetes, Paso 2 y verificación en hosting pendientes.** El paso 1 se divide en 1a, 1b y 1c. El usuario sube un solo `instalador.php` a `WWW/instalador1/`; es autónomo en PHP nativo y sus comprobaciones iniciales no llaman a `preflight.php` ni a otros archivos PHP. Tras completar el paso 1, el control pasa a **instalador2**, ubicado exclusivamente en `WWW/instalador2/`, que puede contener varios archivos PHP nativos. Las reglas de estado, inventario de configuración y verificación se documentan en [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md).

Antes de iniciar el flujo normal, instalador1 revisa `__DIR__/.config/`, junto a `instalador.php`; considera cualquier entrada como estado previo. Si no hay estado, inicia el flujo limpio sin clave ni confirmación. Si lo hay, obtiene HOME desde `home_dir.php`, usa solo esa ruta para localizar la clave en `<HOME ingresado>/.config/install/` y exige su validación mediante HTTPS, CSRF y sesión segura; véase [validacion_instalacion_previa.md](validacion_instalacion_previa.md). La pantalla de estado muestra todos los requisitos, directorios y archivos con resultado `OK`, `FALTA` o `PENDIENTE`; no usa checkbox ni controles interactivos. El `handoff` de sesión vigente no reemplaza la clave de confirmación cuando existe configuración previa. Véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md).

## 1a · Comprobaciones iniciales y selección de paquetes

1. Comprobar la versión de PHP requerida por el bootstrap, `ZipArchive`, el mecanismo HTTP disponible (`cURL` o `allow_url_fopen`) y los requisitos básicos de espacio.
2. Comprobar que existe conectividad saliente a GitHub y consultar el Release seleccionado. Se admite una versión fijada o `latest`; se usa la API de GitHub para el repositorio privado.
3. El bootstrap puede contener un fine-grained token con acceso de lectura al repositorio, según la decisión del usuario. No mostrarlo en pantalla ni incluirlo en mensajes o registros. No guardar su valor en documentación.
4. Los paquetes requeridos son `instalador.zip`, `crm.zip` y `checksums.txt`. La selección y validación de versión deben ser coherentes entre los tres assets.
5. Si las descargas desde PHP no están disponibles, ofrecer modo manual para que el usuario suba esos tres archivos junto al bootstrap. La ruta de destino sigue siendo el directorio de descargas privado creado en 1c.

Las descargas se inician cuando 1b haya resuelto las rutas y 1c haya comprobado o preparado los directorios. El modo manual no evita las comprobaciones de permisos de escritura.

## 1b · Localización y correspondencia de versión

### Definiciones

- `INSTALL_DIR`: directorio de `instalador.php`, obtenido con `__DIR__`.
- `BASE_URL`: origen y subdirectorio público efectivos, resueltos dinámicamente según la solicitud y la configuración confiable del servidor. Se combina con la ruta pública acordada de cada fase.
- `SCRIPT_NAME` y `REQUEST_URI`: datos de ejecución que pueden ayudar a resolver el contexto público. No se comparan con ubicaciones físicas `WWW/...` ni se usan para bloquear por una ruta esperada.
- `DOCROOT`: raíz web obtenida de la configuración efectiva del servidor (`DOCUMENT_ROOT` cuando sea confiable) y contrastada con `INSTALL_DIR` mediante el mapeo disponible; los alias y reescrituras no son por sí mismos un error.
- `HOME`: marcador lógico del HOME físico de la cuenta del CRM. No asumir `/home/<usuario>` ni otro patrón fijo. El bootstrap implementado no lo usa para prellenar el formulario.
- `HOME_CRM`: raíz privada de trabajo del CRM. En el bootstrap implementado, la ruta que el usuario ingresa y se guarda como `home` en `home_dir.php` es directamente esta raíz privada literal (no se agrega otro subdirectorio `crm`).
- `VERSION`: versión seleccionada del Release. Si el bootstrap se ejecuta desde una ruta ya versionada, se comprueba que esa ruta coincida con el Release.

### Flujo

1. Obtener `INSTALL_DIR` con `__DIR__` y resolver dinámicamente `BASE_URL` con los datos de la solicitud y la configuración confiable del servidor. Construir la URL de cada fase con su ruta pública acordada, sin fijar dominio ni subdirectorio.
2. En una instalación nueva, mostrar un formulario que solicite la ruta física absoluta del directorio HOME privado del CRM (no el home del usuario) sin prellenarlo con `HOME` del proceso. Validar que la ruta sea absoluta, no sea enlace simbólico, su directorio padre exista y quede fuera de `DocumentRoot`. No crear el directorio automáticamente.
3. Tras recibir la ruta, solicitar al usuario que cree manualmente el directorio HOME privado del CRM y le asigne permisos `777` temporales. Mostrar dos opciones desplegables tipo enlace: comandos para terminal Linux (`mkdir -p` y `chmod 777`) e instrucciones para cPanel para crear la carpeta y aplicar `777` temporalmente. Aclarar que no se trata del home del usuario y que el permiso se retirará al finalizar la instalación.
4. Mostrar el botón **«Comprobar home y crear archivo de configuración del mismo»**. Al pulsarlo, comprobar que el directorio existe, es un directorio real fuera de `DocumentRoot` y que PHP puede escribir (`is_writable`). Preparar `.config` y `.config/install`, y crear de forma exclusiva `__DIR__/.config/home_dir.php` con permisos `0600`. El instalador no intenta reaplicar `chmod` sobre el HOME ingresado; si la comprobación de escritura falla, mantener las instrucciones y mostrar el error.
5. En una instalación previa, obtener de `__DIR__/.config/home_dir.php` la ruta física guardada, usando su formato validado. Si falta o no es válida, detenerse sin inferir HOME desde otra fuente.
6. Resolver y mostrar `DOCROOT` y la ubicación pública base del CRM desde el mapeo efectivo del servidor. No comparar literalmente `INSTALL_DIR` con `SCRIPT_NAME` o `REQUEST_URI`, ni tratar la ruta física `WWW/...` como URL. Si los datos no alcanzan para resolver una URL con seguridad, pedir la configuración necesaria sin inventar un valor.
7. Tomar `VERSION` del Release seleccionado. Si la URL identifica una versión concreta, exigir que coincida. Validar `VERSION` con `^\d+\.\d+\.\d+$` antes de incorporarla a una ruta.
8. Mostrar HOME, `DOCROOT`, la versión y los destinos calculados para revisión.

El formato local de `home_dir.php` comienza con una respuesta 404 y la nota `NO MODIFICAR ESTE COMENTARIO`, seguida de la marca `CRM_INSTALL_HOME_V1` y un JSON codificado en Base64. El JSON guarda `format`, `home`, `remote_ip` (tomado solo de `REMOTE_ADDR` y validado como IP; `null` si no es válido), `created_at` (fecha y hora UTC en formato ISO 8601) y `routes` con DocumentRoot, directorio del instalador, ruta pública efectiva y base pública. La lectura inspecciona el contenido sin ejecutar el PHP; el archivo responde 404 a solicitudes HTTP directas. El archivo y su directorio se crean de forma exclusiva y con permisos privados cuando PHP puede aplicarlos.

### Correspondencia de directorios

Para una versión `0.0.2`, la estructura objetivo es:

- release privada: `<HOME>/crm/releases/0.0.2/`;
- entrada y recursos públicos: `<DOCROOT>/crm/0.0.2/`;
- descargas conservadas de una ejecución: `<HOME>/crm/descargas/<fecha_hora>/`.

La ruta privada y la pública comparten la versión, pero no la raíz ni el propósito. `CRM_BASE` es `<HOME>/crm/releases/<VERSION>`; no se obtiene concatenando `HOME` y la ruta pública.

## 1c · Preparar directorios y comprobar permisos

1. Calcular las rutas que necesita el bootstrap y la versión seleccionada: HOME privado del CRM, `.config` y `.config/install`, carpeta de descargas, release privada y directorio público versionado.
2. El usuario crea manualmente el HOME privado del CRM y le asigna permisos `777` temporales con las instrucciones del paso 1b. El botón de comprobación verifica que el directorio existe y que PHP puede escribir; luego el bootstrap crea `.config` y `.config/install` y comprueba mediante operaciones reales que el proceso PHP puede atravesar, leer y escribir donde la instalación lo necesita.
3. No asumir que el usuario PHP es el propietario de la cuenta CRM. No usar el nombre del propietario del script como prueba de identidad efectiva y no intentar cambiar propietario o permisos desde el bootstrap.
4. Si todas las rutas están accesibles, preparar una carpeta única por ejecución, por ejemplo `<HOME>/crm/descargas/2026-12-20_14-30-00/`. Si el nombre ya existe, elegir otro nombre único sin sobrescribir su contenido.
5. Si una o más rutas no se pueden preparar, detener el flujo y mostrar una pantalla que enumere cada ruta fallida, la operación que no pudo realizarse y una instrucción Linux específica para crear la carpeta y conceder el acceso necesario. Para el HOME privado del CRM se permiten `mkdir -p` y `chmod 777` temporal según el flujo aprobado; si el hosting no permite determinar el usuario o grupo adecuados, indicar que debe configurarlo el proveedor. El permiso `777` es temporal y debe retirarse al finalizar la instalación completa.
6. El botón **«Comprobar home y crear archivo de configuración del mismo»** vuelve a ejecutar las comprobaciones de existencia y escritura del HOME contra el sistema de archivos y crea `home_dir.php`. La revisión posterior de descargas mantiene el botón **«Revisar y aprobar»**, que no representa aprobación por sí solo. Solo se continúa cuando todas las comprobaciones pasan; de lo contrario, se conserva la pantalla con los fallos restantes.
7. Una vez aprobadas las rutas, descargar `instalador.zip`, `crm.zip` y `checksums.txt` en la carpeta de descargas. En modo manual, detectar los tres archivos junto a `instalador.php` y moverlos a esa carpeta. Validar los hashes SHA-256 antes de extraer cualquier ZIP.
8. Extraer el código de instalador2 exclusivamente en `WWW/instalador2/` y transferirle el control. Instalador2 despliega `crm.zip` en las ubicaciones acordadas de CRM y ejecuta los pasos posteriores. No extraer ni copiar código PHP de esta fase dentro de `HOME/crm/` ni de una release privada.

### Conservación, errores y seguridad

- No borrar automáticamente `instalador.zip`, `crm.zip` ni `checksums.txt`, tanto si la instalación termina bien como si falla. Informar su ruta e indicar que el usuario puede eliminarlos manualmente cuando necesite liberar espacio.
- Ante errores de descarga, hash o permisos, mostrar el motivo sin exponer el token, rutas de credenciales ni trazas sensibles. No extraer un ZIP cuyo hash no coincida.
- Proteger el bootstrap frente a ejecuciones repetidas y autoeliminarlo al concluir el proceso si PHP puede borrar el archivo. Si no tiene permiso, mostrar la instrucción manual y mantener el control de repetición.
- El bootstrap no ejecuta comandos del sistema recibidos del usuario y no modifica la base de datos.

## Estado y límites

El diseño de subpasos 1a–1c está acordado. La ubicación exacta del DocumentRoot y las rutas físicas de `WWW/instalador1/`, `WWW/instalador2/`, `HOME/crm/` y `WWW/crm/` se deben detectar y mostrar en hosting. No se acredita que el bootstrap, el mecanismo de acceso, GitHub Actions, las descargas, las comprobaciones de permisos, instalador2 ni el despliegue estén implementados o probados. La identidad efectiva de PHP, el mapeo de hosting, las ACL/grupos disponibles y las rutas privadas persistentes de `.env`, `.crypto` y `storage` deben verificarse en el entorno.
