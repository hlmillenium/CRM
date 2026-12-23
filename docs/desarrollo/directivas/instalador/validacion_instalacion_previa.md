# Validación de instalación previa en instalador1

**Alcance:** control inicial de sobrescritura antes de transferir el flujo a instalador2. `WWW/instalador1/instalador.php` es autónomo y no carga helpers PHP externos.

## Detección

1. Resolver dinámicamente `BASE_URL` desde la solicitud y la configuración confiable del servidor. Construir la URL con la ruta pública acordada de instalador1 o instalador2; el dominio y el subdirectorio no se fijan en código.
2. Usar `__DIR__` para las rutas físicas del código. Cuando estén disponibles, usar `DOCUMENT_ROOT` y la configuración confiable del servidor para resolver su correspondencia pública.
3. Las referencias `WWW/instalador1/` y `WWW/instalador2/` indican ubicaciones de archivos del repositorio, no URL. No compararlas con `REQUEST_URI` o `SCRIPT_NAME` ni bloquear por diferencias causadas por alias, subdirectorios, reescrituras o proxy. Los encabezados reenviados solo se aceptan desde proxies declarados como confiables.
4. Revisar `__DIR__ . '/.config/'`, junto al archivo de instalador1. Comprobar si existe `home_dir.php` y si hay cualquier otra entrada. La detección inicial comprueba únicamente existencia/nombres.
5. Si no existe estado en `__DIR__/.config/`, no solicitar clave ni confirmación. Iniciar directamente el flujo normal de instalación limpia, empezando por las comprobaciones 1a de entorno y paquetes.
6. Si existe, detener el avance y exigir la clave previa. Para ubicarla se permite leer, usando el formato establecido y validado, solo el valor de HOME de `home_dir.php`; no cargar ni mostrar otras configuraciones antes de autorizar.

## Clave de confirmación

- Si existe `__DIR__/.config/home_dir.php`, obtener de allí la ruta física de HOME usando su formato establecido. Leer únicamente ese valor para localizar la clave; no cargar ni mostrar el resto de la configuración antes de autorizar.
- Si `.config` tiene otras entradas pero no contiene `home_dir.php`, no inferir HOME desde variables de entorno, nombres de usuario ni rutas vecinas. Detenerse con un mensaje seguro porque no se puede ubicar la clave sin una ruta confiable.
- Guardar las claves en `<HOME ingresado>/.config/install/`, fuera del DocumentRoot. El HOME registrado en `home_dir.php` es directamente la raíz privada del CRM; no se agrega otro subdirectorio `crm`. Crear los directorios que falten con permisos privados y rechazar enlaces simbólicos o destinos dentro del DocumentRoot.
- Usar archivos `confirm_YYYYMMDD_HHMMSS_<sufijo aleatorio>.key`, una clave aleatoria de 32 bytes codificada en hexadecimal y permisos `0600`.
- Mostrar la ubicación lógica `HOME/.config/install/`, nunca el contenido de la clave. El usuario lee el archivo en el sistema y la ingresa en el formulario.
- Verificar la clave con comparación de tiempo constante. La autorización exige HTTPS, sesión segura, CSRF y limitación de intentos. Al validar, consumir el archivo y regenerar el ID de sesión.
- No registrar ni mostrar la clave. El patrón `*.key` queda excluido del control de versiones en el directorio de almacenamiento.

## Handoff y clave con configuración existente

- `$_SESSION['installer1_handoff']` es una marca temporal de sesión (`mode`, `created_at`), no una clave ni un archivo persistente. Instalador1 la acepta hasta 30 minutos; instalador2 exige ese estado y lo limita a 15 minutos.
- Si existe configuración previa, la pantalla de estado debe mostrar la tabla completa de comprobaciones y exigir la clave de confirmación también cuando el `handoff` siga vigente.
- La pantalla de estado muestra `OK`, `FALTA` o `PENDIENTE` sin checkbox ni controles interactivos; los elementos pendientes indican qué configuración falta y la siguiente pantalla.
- Cuando todos los artefactos de configuración creados por el instalador están completos (excluidos los archivos de claves de acceso), se habilita el Paso 2: mostrar nombre y contenido exactos, pedir al usuario crear el archivo en `<HOME>/.config/install/`, validarlo con un solo uso, vencimiento de 15 minutos y consumo; luego mostrar OK y continuar a instalador2.
- La emisión y validación de la clave existen localmente; la exigencia unificada con `handoff` vigente y el Paso 2 están pendientes de implementación. Véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md).

## Transferencia a instalador2

- Instalador1 deja en sesión un estado corto que identifica instalación limpia o previa autorizada y redirige a `BASE_URL . '/instalador2/'`.
- Instalador2 y su entrada de release rechazan el acceso directo sin ese estado de sesión.
- Las releases se ubican bajo `WWW/instalador2/releases/<versión>/`; la entrada selecciona una release con `version.json` válido.

## Estado

Implementados el gate de instalación previa, la emisión y validación de clave, la pantalla de estado con tabla completa sin controles interactivos y la transferencia de sesión. El wizard completo de instalador2 sigue pendiente; su release actual ejecuta únicamente un diagnóstico de solo lectura. La exigencia unificada de la clave con `handoff` vigente y el Paso 2 de verificación están definidos y pendientes de implementar; véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md). La verificación funcional en hosting, HTTPS/proxy y permisos efectivos no está acreditada por el código local.
