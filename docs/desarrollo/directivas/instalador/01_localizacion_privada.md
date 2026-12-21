# Paso 1 · Bootstrap, localización y preparación de directorios

**Estado: gate de instalación previa implementado; bootstrap y flujo 1a–1c completos y su verificación de hosting pendientes.** El paso 1 se divide en 1a, 1b y 1c. El usuario sube un solo `instalador.php` a `WWW/instalador1/`; es autónomo en PHP nativo y sus comprobaciones iniciales no llaman a `preflight.php` ni a otros archivos PHP. Después de completar este paso, el control pasa a **instalador2**, ubicado exclusivamente en `WWW/instalador2/`, que puede contener varios archivos PHP nativos.

Antes de iniciar el flujo normal, instalador1 revisa `__DIR__/.config/`, junto a `instalador.php`; considera cualquier entrada como estado previo. Si no hay estado, inicia el flujo limpio sin clave ni confirmación. Si lo hay, obtiene HOME desde `home_dir.php`, usa solo esa ruta para localizar la clave en `<HOME>/crm/.config/install/` y exige su validación mediante HTTPS, CSRF y sesión segura; véase [validacion_instalacion_previa.md](validacion_instalacion_previa.md).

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
- `REQUEST_URI`: ruta solicitada al servidor, obtenida con `$_SERVER['REQUEST_URI']`, sin query string.
- `DOCROOT`: raíz web del sitio, deducida comparando el tramo público de `REQUEST_URI` con el final de `INSTALL_DIR`.
- `HOME`: HOME físico de la cuenta del CRM. No asumir `/home/<usuario>` ni otro patrón fijo. En una instalación nueva, 1b intenta deducirlo de las rutas efectivas y solicita la ruta absoluta completa si no puede resolverla; en instalaciones posteriores se obtiene de `__DIR__/.config/home_dir.php`.
- `HOME_CRM`: raíz privada de trabajo del CRM, prevista como `<HOME>/crm/`.
- `VERSION`: versión seleccionada del Release. Si el bootstrap se ejecuta desde una ruta ya versionada, se comprueba que esa ruta coincida con el Release.

### Flujo

1. Obtener `INSTALL_DIR` y `REQUEST_URI`; quitar query string y normalizar la ruta pública.
2. Intentar resolver `HOME` sin asumir nombres de usuario o prefijos de sistema. En una instalación nueva, si no puede deducirse, solicitar el HOME absoluto completo, inicialmente vacío y con un ejemplo. En una instalación previa, obtener de `__DIR__/.config/home_dir.php` la ruta física guardada, usando su formato validado; si falta o no es válida, detenerse sin inferir HOME desde otra fuente.
3. Deducir y mostrar `DOCROOT` y la ubicación pública base del CRM. Si el sufijo de `INSTALL_DIR` no coincide con la ruta de `REQUEST_URI`, detener y mostrar un error corregible; no inferir una ruta alternativa.
4. Mostrar HOME, `DOCROOT` y los destinos calculados para revisión. Guardar la ruta física de HOME y la correspondencia de rutas en `__DIR__/.config/home_dir.php`, con formato validado y sin secretos.
5. Tomar `VERSION` del Release seleccionado. Si la URL identifica una versión concreta, exigir que coincida. Validar `VERSION` con `^\d+\.\d+\.\d+$` antes de incorporarla a una ruta.
6. Mostrar la versión y los destinos calculados para revisión.

### Correspondencia de directorios

Para una versión `0.0.2`, la estructura objetivo es:

- release privada: `<HOME>/crm/releases/0.0.2/`;
- entrada y recursos públicos: `<DOCROOT>/crm/0.0.2/`;
- descargas conservadas de una ejecución: `<HOME>/crm/descargas/<fecha_hora>/`.

La ruta privada y la pública comparten la versión, pero no la raíz ni el propósito. `CRM_BASE` es `<HOME>/crm/releases/<VERSION>`; no se obtiene concatenando `HOME` y la ruta pública.

## 1c · Preparar directorios y comprobar permisos

1. Calcular las rutas que necesita el bootstrap y la versión seleccionada: carpeta de descargas, release privada y directorio público versionado.
2. Intentar crear las carpetas que falten y comprobar mediante operaciones reales que el proceso PHP puede atravesarlas, leerlas y escribir donde la instalación lo necesita.
3. No asumir que el usuario PHP es el propietario de la cuenta CRM. No usar el nombre del propietario del script como prueba de identidad efectiva y no intentar cambiar propietario o permisos desde el bootstrap.
4. Si todas las rutas están accesibles, preparar una carpeta única por ejecución, por ejemplo `<HOME>/crm/descargas/2026-12-20_14-30-00/`. Si el nombre ya existe, elegir otro nombre único sin sobrescribir su contenido.
5. Si una o más rutas no se pueden preparar, detener el flujo y mostrar una pantalla que enumere cada ruta fallida, la operación que no pudo realizarse y una instrucción Linux específica para crear la carpeta y conceder el acceso necesario. Los comandos no deben suponer un grupo inexistente ni recurrir a `0777`; si el hosting no permite determinar el usuario o grupo adecuados, indicar que debe configurarlo el proveedor.
6. El botón **«Revisar y aprobar»** vuelve a ejecutar las comprobaciones contra el sistema de archivos. No representa aprobación por sí solo. Solo se continúa cuando todas las comprobaciones pasan; de lo contrario, se conserva la pantalla con los fallos restantes.
7. Una vez aprobadas las rutas, descargar `instalador.zip`, `crm.zip` y `checksums.txt` en la carpeta de descargas. En modo manual, detectar los tres archivos junto a `instalador.php` y moverlos a esa carpeta. Validar los hashes SHA-256 antes de extraer cualquier ZIP.
8. Extraer el código de instalador2 exclusivamente en `WWW/instalador2/` y transferirle el control. Instalador2 despliega `crm.zip` en las ubicaciones acordadas de CRM y ejecuta los pasos posteriores. No extraer ni copiar código PHP de esta fase dentro de `HOME/crm/` ni de una release privada.

### Conservación, errores y seguridad

- No borrar automáticamente `instalador.zip`, `crm.zip` ni `checksums.txt`, tanto si la instalación termina bien como si falla. Informar su ruta e indicar que el usuario puede eliminarlos manualmente cuando necesite liberar espacio.
- Ante errores de descarga, hash o permisos, mostrar el motivo sin exponer el token, rutas de credenciales ni trazas sensibles. No extraer un ZIP cuyo hash no coincida.
- Proteger el bootstrap frente a ejecuciones repetidas y autoeliminarlo al concluir el proceso si PHP puede borrar el archivo. Si no tiene permiso, mostrar la instrucción manual y mantener el control de repetición.
- El bootstrap no ejecuta comandos del sistema recibidos del usuario y no modifica la base de datos.

## Estado y límites

El diseño de subpasos 1a–1c está acordado. La ubicación exacta del DocumentRoot y las rutas físicas de `WWW/instalador1/`, `WWW/instalador2/`, `HOME/crm/` y `WWW/crm/` se deben detectar y mostrar en hosting. No se acredita que el bootstrap, el mecanismo de acceso, GitHub Actions, las descargas, las comprobaciones de permisos, instalador2 ni el despliegue estén implementados o probados. La identidad efectiva de PHP, el mapeo de hosting, las ACL/grupos disponibles y las rutas privadas persistentes de `.env`, `.crypto` y `storage` deben verificarse en el entorno.
