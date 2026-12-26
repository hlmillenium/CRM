# Notas internas de desarrollo de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


## Aclaración de continuidad — 2026-11-17
El CRM Service Laravel y su login inicial ya existen y son la base técnica. La arquitectura objetivo aprobada comprende Ventas, Service y Administración Central; el trabajo futuro se organizará en etapas con aprobación individual. Ventas no queda excluido permanentemente.

El acceso objetivo usa identidad común para Ventas y Service, entra directamente si hay un único módulo permitido y consulta al usuario si tiene varios. Cambiar de módulo requiere autenticarse nuevamente; las sesiones son independientes. Administración Central mantiene su autenticación y sesión separadas.

El desarrollo local puede operar sin proxy. La topología real de hosting y producción no está verificada; no asumir dominio, HTTPS directo ni presencia/ausencia de proxy. Aplicar docs/requisitos_proxy.md después de verificar el entorno.


## Actualización consolidada 2026-10-30

- Las relaciones referenciales aprobadas utilizan `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`; `NO ACTION` es equivalente portable y no se permiten cascadas o `SET NULL` para datos operativos e históricos.
- `SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL` es la propuesta aprobada para la fecha de cambio de contraseña; su aplicación SQL sigue pendiente de validación.
- El wizard debe preguntar la configuración completa de proxy. Luego solo `GLOBAL_ADMIN` puede editarla.
- Vite/npm está autorizado para compilar assets. PHPMailer debe quedar incluido en el paquete final y fijado en `composer.lock`.

Estado: documento interno de trabajo.

## Alcance vigente

- El código Laravel actualmente existente corresponde principalmente a CRM Servicio.
- CRM Ventas forma parte de la arquitectura objetivo; su implementación se organizará por etapa aprobada.
- Los servicios comunes se diseñan para los tres módulos y se implementan según la etapa autorizada.
- Los cambios SQL están pausados; las relaciones o migraciones pendientes se registran como preguntas en `dev_state/questions/`.
- La autorización se basa en `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.

## Arquitectura objetivo

- CRM Servicio se implementará directamente como aplicación nueva sobre Laravel 13, PHP 8.3+, Blade, Livewire 4, Alpine.js y Vite.
- No se migrará código PHP anterior porque CRM no está en producción; sí se conservarán el esquema y los datos existentes.
- El frontend será personalizado y los componentes internos se identificarán como `crm_ui`.
- El login podrá utilizar una interfaz propia, optimizada para escritorio y Android. Después de la autenticación y selección de contexto, el resto del sistema utilizará el Front End corporativo.
- Laravel reutilizará `SYS_USERS`, `GLO_BRANCHES`, `SYS_AUDIT_LOGS`, `SYS_ERRORLOG` y las tablas de recuperación existentes.
- `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS` son las fuentes únicas de autorización. Laravel no podrá conceder permisos mediante indicadores administrativos legados, roles implícitos ni tablas paralelas.
- Composer y npm solo se utilizarán durante desarrollo y compilación. El usuario final recibirá dependencias y assets preempaquetados.
- Las migraciones serán aditivas, reversibles y probadas sobre una copia de desarrollo. No se perderán códigos postales, notas, datos de prueba ni identificadores existentes.

## Organización documental por producto

- El índice documental general es `docs/manual_proyecto.md`.
- El manual específico activo es `docs/crm_service_manual_proyecto.md`.
- El manual de CRM Ventas es docs/crm_ventas_manual_proyecto.md; las reglas comunes de arquitectura se definen en la documentación general.
- Las capacidades compartidas, especialmente el menú `CONFIGURACIÓN`, se documentan una sola vez en `docs/manual_configuracion_comun.md`.
- No duplicar reglas comunes en los manuales de producto; documentar allí únicamente las diferencias de negocio, tablas, permisos y procesos.

## Índice

- [Proxy inverso y posibles fallas HTTPS](#proxy-inverso-y-posibles-fallas-https)
- [Decisiones de instalación](#decisiones-de-instalación)
- [Validaciones pendientes](#validaciones-pendientes)

## Contexto de la sesión

### Despliegue público de `src/`

La aplicación Laravel se despliega desde su raíz pública configurada por el servidor. Las rutas públicas se construyen desde `BASE_URL` y nunca exponen `src/`, `vendor/`, archivos de configuración ni rutas físicas del repositorio.

La URL pública del instalador siempre se forma como `BASE_URL . '/installer.php'` y puede ser, por ejemplo, `/crm/installer.php`, `/sistema/crm/installer.php` o `/installer.php`. El valor de `$_SESSION['BASE_URL']` se normaliza sin barra final. Esta decisión debe respetarse al implementar la detección de `BASE_URL`, los formularios y las redirecciones.

## MODO DE TRABAJO CON DISTINTAS PESTAÑAS O VENTANAS DEL MISMO NAVEGADOR

### Pregunta: varias personas con computadoras distintas y la misma IP pública

CRM utiliza sesiones asociadas a una cookie del navegador, no a la IP pública.

Cada computadora normalmente tiene su propio navegador y su propia cookie `__Host-SessionID`. Por lo tanto, cada usuario obtiene un identificador de sesión diferente y conserva su propio usuario autenticado, rol, grupos, permisos, `BRANCH_ID`, token CSRF, tiempo de actividad y tarea pendiente. Compartir la misma IP pública no mezcla las sesiones.

Si una persona cierra sesión, solo se cierra su sesión. La validación de cambio de IP no debe utilizarse para distinguir usuarios, porque todos pueden aparecer con la misma IP pública; solo sirve para detectar que una misma sesión cambió de origen de red.

### Pregunta: una misma persona abre dos instancias del mismo navegador

#### Dos ventanas o pestañas del mismo perfil

Comparten la misma cookie `__Host-SessionID` y representan la misma sesión CRM.

Si ambas ventanas pertenecen al mismo usuario, comparten el estado de sesión. Si se inicia sesión con otro usuario en una ventana, la sesión puede cambiar también en la otra. Si una ventana cambia `BRANCH_ID`, la otra verá ese cambio. Si una ventana inicia una selección de sucursal, la otra puede sobrescribir o completar ese estado. Si ambas ejecutan operaciones simultáneas, los datos guardados en `$_SESSION` pueden actualizarse entre sí.

Ejemplo:

1. La ventana A inicia sesión como `jperez`.
2. La ventana B inicia sesión como `mgarcia`.
3. Ambas utilizan la misma cookie de sesión.
4. La sesión del navegador termina representando al último usuario autenticado.
5. La ventana A deja de ser una sesión independiente de `jperez`.

En este caso puede perderse el hilo y mezclarse el contexto.

#### Perfiles independientes, navegación privada o navegadores diferentes

Si se utilizan perfiles distintos, ventanas privadas independientes o navegadores diferentes, cada contexto posee cookies diferentes. Cada instancia tiene su propia sesión, usuario, sucursal y tarea. El comportamiento equivale al de dos computadoras distintas.

### Resumen de escenarios

| Situación | ¿Sesión separada? | ¿Se mezcla el estado? |
|---|---:|---:|
| Computadoras distintas con la misma IP pública | Sí | No |
| Navegadores distintos en la misma computadora | Sí | No |
| Perfiles distintos del mismo navegador | Sí | No |
| Dos ventanas del mismo perfil | No | Sí, potencialmente |
| Dos pestañas del mismo perfil | No | Sí, potencialmente |

### Relación con `LOCK_RECORD`

El mecanismo `LOCK_RECORD` protege registros compartidos en la base de datos, pero no crea sesiones separadas.

Dos sesiones independientes editando el mismo registro pueden ser detectadas por `SYS__LOCK`. Dos ventanas del mismo perfil comparten la sesión, por lo que el bloqueo puede identificar ambas como el mismo contexto de sesión o usuario. El bloqueo evita ciertas colisiones de edición, pero no evita que una ventana cambie los datos de sesión utilizados por otra.

### Complejidad de hacer independientes todas las pestañas y ventanas

Sería bastante complejo porque el navegador comparte las cookies entre pestañas y ventanas del mismo perfil. Una cookie PHP tradicional no puede distinguir automáticamente entre pestaña A, pestaña B, ventana A y ventana B.

CRM tendría que utilizar dos niveles de sesión:

1. Una cookie general del navegador.
2. Un identificador único por pestaña o ventana, guardado en `sessionStorage`.

El servidor tendría que identificar cada petición mediante una combinación equivalente a:

```text
sesión_del_navegador + contexto_de_pestaña
```

Cada pestaña tendría su propio usuario, `BRANCH_ID`, rol, grupos, permisos, token CSRF, formulario pendiente, tarea actual y estado del login.

El identificador tendría que viajar en todas las peticiones: enlaces, formularios POST, redirecciones, llamadas AJAX, descargas, logout, pantallas de módulos, acciones de backup y validaciones CSRF.

No sería seguro enviarlo en la URL porque podría filtrarse en el historial, logs, referers o capturas. Debería enviarse mediante un encabezado HTTP o un mecanismo equivalente. Sin embargo, las navegaciones normales y los formularios HTML no permiten agregar fácilmente encabezados personalizados sin interceptarlos con JavaScript.

Por ese motivo habría que transformar buena parte de la navegación actual en una arquitectura controlada por JavaScript, o agregar un envoltorio que intercepte todos los enlaces y formularios.

### Impacto arquitectónico para CRM

No sería un ajuste pequeño. Habría que revisar la inicialización de sesión, autenticación, CSRF, `BASE_URL`, redirecciones, formularios, enlaces, módulos, descargas, logout, validación de permisos, bloqueo de registros, recuperación de sesión y las pruebas de apertura, duplicación y recarga de pestañas.

Además, una ventana nueva puede heredar inicialmente datos de la ventana que la abrió, según el navegador y la forma de apertura. Por eso no existe una garantía absolutamente uniforme utilizando solamente `sessionStorage`.

### Garantías posibles

Se puede implementar un sistema de contexto por pestaña bastante sólido si cada pestaña genera un identificador aleatorio independiente, el identificador nunca contiene permisos ni credenciales, el servidor mantiene el estado real, todas las peticiones validan ese contexto, se impide reutilizarlo desde otra pestaña y se agregan expiración, CSRF, regeneración y pruebas con Chrome, Edge, Firefox, pestañas duplicadas, ventanas nuevas y navegación privada.

### Decisión operativa recomendada

Para CRM se recomienda no intentar que dos pestañas normales del mismo perfil funcionen como sesiones totalmente independientes. Es más seguro y mantenible exigir perfiles distintos del navegador, una ventana privada independiente o navegadores distintos.

Si el requisito “cada pestaña debe ser completamente independiente sin importar qué haga el usuario” se vuelve obligatorio, deberá planificarse un proyecto específico de sesión por pestaña antes de continuar con los módulos. No sería compatible directamente con la sesión PHP tradicional actual.

### Conclusión

Las personas que utilizan computadoras distintas pueden trabajar al mismo tiempo aunque compartan la misma IP pública, porque cada navegador mantiene su propia cookie y sesión. En cambio, dos pestañas o ventanas del mismo perfil del navegador comparten la sesión de CRM y pueden modificar el mismo usuario, sucursal, token CSRF o tarea pendiente. Para mantener trabajos independientes en una misma computadora se deben utilizar perfiles separados, una ventana privada independiente o navegadores distintos.

Esta nota conserva decisiones tomadas durante la sesión de desarrollo para la implementación Laravel y la preservación del esquema y datos existentes de CRM.

## Estado de la preparación Laravel al 2026-11-10

- Se creó el espacio aislado `src/laravel/` sin migrar ni eliminar el código PHP existente.
- Se instalaron Laravel `13.39.0`, Livewire `4.4.8` y las dependencias bloqueadas en `composer.lock`.
- El arranque de Laravel, el descubrimiento de paquetes, las rutas base y la sintaxis PHP fueron validados.
- La pantalla de acceso se implementará en la próxima sesión. La base Laravel no debe considerarse lista para autenticación real hasta validar cifrado global, sucursales, auditoría, sesiones, cambios obligatorios de contraseña y base de desarrollo.
- La futura entrega incluirá `vendor/` y assets compilados. El usuario final no deberá instalar dependencias.

## Estado de relaciones referenciales del esquema

Se revisó el SQL actualizado y se ejecutó sin errores el código de prueba de relaciones. Quedaron documentadas y aplicadas las referencias de `BRANCH_ID` hacia `GLO_BRANCHES.BRANCH_ID` para las tablas de sistema y servicios definidas en `AGENTS.md`.

También quedaron aplicadas:

- `SERVICE_STK_STMO.STK_ID` → `SERVICE_STK_ITEMS.STK_ID`;
- `SERVICE_SVC_PARTS.ORDER_ID` → `SERVICE_SVC_ORDERS.ORDER_ID`;
- `SERVICE_SVC_TEXTS.ORDER_ID` → `SERVICE_SVC_ORDERS.ORDER_ID`.

La relación duplicada de `SERVICE_SVC_TEXTS.ORDER_ID` fue eliminada, conservando `FK_TEXTS_ORDERS`. `BRANCH_ID = 0` no se persiste: se utiliza exclusivamente para la vista consolidada en sesión.

Se cargaron las directivas de `AGENTS.md`, los manuales de instalación, mantenimiento, proyecto, proxy y operación de backups, las especificaciones del instalador, RBAC, SMTP, backups y verificación, además del esquema SQL existente.

El instalador Laravel debe conservar el orden de dependencias: prevuelo, runtime y assets preempaquetados, conexión y verificación de base de datos, sucursal principal, criptografía, configuración general, administradores iniciales, SMTP, backups, verificación y cierre.

La prueba de restauración durante la instalación quedó definida como automática: el instalador restaurará el `Conjunto 1 - Datos` en una base temporal, verificará el resultado y aplicará la limpieza definida para esa prueba. Las credenciales de prueba deberán permanecer cifradas y nunca exponerse en pantalla, logs ni errores.

## Proxy inverso y posibles fallas HTTPS

### Configuración por entorno

La topología del hosting no está verificada. El desarrollo local puede ejecutarse sin proxy. El diagnóstico debe registrar si el despliegue usa HTTPS directo o un proxy inverso.

URL ilustrativa no verificada: https://dominio.example/subdirectorio/index.php.

Cuando el diagnóstico confirme HTTPS directo:

- Si se verifica que el despliegue es directo, CRM_PROXY_ENABLED permanece deshabilitado.
- En modo directo, ignorar X-Forwarded-Proto, X-Forwarded-Host y X-Forwarded-For; detrás de proxy solo aceptarlos desde proxies confiables configurados.
- `BASE_URL` debe detectarse a partir de la solicitud HTTPS real y del directorio público del script.
- La URL base debe determinarse con el hosting y el subdirectorio reales; no fijar el dominio del ejemplo.
- La URL detectada debe guardarse una sola vez en `$_SESSION['BASE_URL']` después de iniciar la sesión.

### Soporte futuro para proxy

El diseño debe permitir activar posteriormente un proxy inverso sin modificar el código fuente ni fijar un dominio en duro. La configuración futura se declarará mediante el instalador y podrá materializarse en variables de entorno del `.htaccess`:

- `CRM_PROXY_ENABLED=1` para habilitar el modo proxy.
- `CRM_TRUSTED_PROXY_CIDRS` para declarar IP o rangos confiables separados por comas.

Solo se aceptarán encabezados reenviados cuando `REMOTE_ADDR` pertenezca a uno de los rangos confiables. El proxy deberá conservar correctamente el protocolo HTTPS, el host, el puerto y el subdirectorio público.

Si el proxy no está habilitado, si no existe una lista confiable o si la IP de origen no pertenece a ella, los encabezados reenviados se ignoran.

### Posibles fallas HTTPS

1. **La aplicación detecta `http` en lugar de `https`.**
   - Revisar que el acceso directo use HTTPS.
   - En modo proxy, verificar que el proxy envíe `X-Forwarded-Proto: https` y que su IP esté declarada como confiable.
   - Confirmar que la cookie `__Host-SessionID` conserve `Secure`.

2. **`BASE_URL` usa un dominio o subdirectorio incorrecto.**
   - Verificar `SCRIPT_NAME`, el host público y el encabezado reenviado autorizado.
   - Confirmar que los enlaces, CSS, imágenes y redirecciones usen la URL detectada.
   - No introducir el dominio o `/crm` directamente en PHP.

3. **El navegador informa que la sesión no se conserva.**
   - Confirmar HTTPS válido y la cookie `__Host-SessionID` con `Path=/`, `Secure`, `HttpOnly` y `SameSite=Strict`.
   - No configurar `Domain` para una cookie con prefijo `__Host-`.

4. **Se acepta un host enviado por un cliente.**
   - Verificar que el modo proxy esté deshabilitado o que `REMOTE_ADDR` no esté siendo considerado confiable incorrectamente.
   - Mantener la validación estricta del host antes de construir `BASE_URL`.

5. **La validación de cambio de IP cierra sesiones legítimas.**
   - Revisar que `X-Forwarded-For` solo se procese desde proxies declarados.
   - Confirmar la topología real antes de ampliar los rangos confiables.

6. **El proxy termina HTTPS pero comunica HTTP internamente.**
   - La comunicación interna debe estar documentada.
   - La aplicación solo debe considerar HTTPS externo cuando el encabezado reenviado provenga de un proxy confiable.

### Verificaciones obligatorias

Antes de habilitar el sistema en producción, probar ambos escenarios de forma separada:

- HTTPS directo sin encabezados reenviados.
- HTTPS detrás de un proxy cuya IP esté declarada.
- Encabezados reenviados desde una IP no declarada, que deben ignorarse.
- Login, enlaces internos, CSS, imágenes y redirecciones.
- Regeneración de sesión, cookie `__Host-SessionID` y detección de cambio de IP.
- Subdirectorio `/crm` conservado en todas las rutas públicas.

## Decisiones de instalación

- La rutina inicial será un wizard Blade/Livewire secuencial e idempotente, servido por una ruta Laravel protegida.
- La sucursal principal de CRM Service se identifica en `GLO_BRANCHES` mediante `BCH_CRM = 2` y `BCH_HQ = 1`; no debe asumirse `BRANCH_ID = 1`.
- No se eliminan físicamente sucursales: se usa `BCH_DISABLED = 1` y solo se permiten consultas y listados sobre una sucursal deshabilitada.
- `SYS_CONFIG` contiene únicamente configuración global. La configuración por sucursal se guarda en `GLO_BRANCH_CONFIG` con clave única `CONFIG_ID + BRANCH_ID`.
- La clave AES-256 y el IV son únicos y globales para CRM. Toda la configuración SMTP es global salvo `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME`, que son por sucursal.
- Los valores de uso global se almacenan en `GLO_TABLES` y los valores de uso por sucursal en `GLO_BRANCH_TABLES`; cada registro de esta última tabla se identifica por `TABLE_ID + TABLE_NAME + BRANCH_ID`.
- Todo `ROLLBACK` debe registrarse en `SYS_ERRORLOG` después de revertir la transacción mediante una operación independiente y notificarse al usuario mediante HTML seguro.
- Las claves AES y el IV se mostrarán únicamente durante la pantalla inicial autorizada y después nunca volverán a exponerse.
- El acceso se autorizará mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.
- `GLOBAL_ADMIN` será el único rol global de administración.
- `BACKUP_OPERATOR` tendrá una interfaz exclusiva para `GLOBAL_BACKUP`.
- Los usuarios se deshabilitan mediante `SYS_USERS.USER_DISABLED`; no se eliminan físicamente. Los usuarios deshabilitados no pueden iniciar sesión.
- Deben existir siempre al menos dos `GLOBAL_ADMIN` habilitados con `SCOPE = GLOBAL`. La validación se aplica también a cambios de privilegios, rol, alcance y estado.
- `SYS_USERS.SESSION_VERSION` se incrementa de forma atómica ante cambios de contraseña, privilegios, rol, alcance o estado. El umbral `16602069666353396454` se normaliza a `1` durante el login mediante compare-and-set; los cambios de seguridad usan `CASE` para pasar a `2` sin overflow y nunca utilizan `0`.
- Las contraseñas nuevas, temporales y definitivas deben tener entre 12 y 128 caracteres, incluir mayúscula, minúscula, número y carácter especial, y no coincidir con datos del usuario ni listas de contraseñas comunes o comprometidas. Se almacenan únicamente con `password_hash()`.
- Las contraseñas vencen a los 365 días; el login debe forzar el cambio. El campo que persista la fecha del último cambio aún debe definirse mediante una modificación SQL aditiva y autorizada.
- Después de 5 intentos fallidos consecutivos se bloquea la autenticación durante 15 minutos. Una nueva serie de 5 fallos produce un bloqueo de 30 minutos y luego bloqueo administrativo sin reinicio automático. El contador solo se reinicia por login exitoso o desbloqueo administrativo aprobado y auditado.
- `GLOBAL_ADMIN` puede cambiar claves de usuarios comunes; `BRANCH_ADMIN` puede recuperar usuarios comunes de sus sucursales autorizadas. Un `GLOBAL_ADMIN` no puede cambiar la clave de otro `GLOBAL_ADMIN`. Los cambios administrativos usan contraseña temporal, `REQUIERES_PSW_CHANGE = '1'` y aumento atómico de `SESSION_VERSION`.
- El inventario utiliza `GLO_STK_ITEMS_MAIN.STK_QUANTITY` nullable y `GLO_STK_ITEMS_MOV` como historial inmutable. Las operaciones se ejecutan con `SELECT ... FOR UPDATE`, `MOV_REQUEST_ID` UUID único y transacción atómica.
- Un egreso se rechaza si no hay stock suficiente y `STK_NEGATIVE_ENABLED <> '1'`. El rechazo se audita exclusivamente en `SYS_AUDIT_LOGS` con `VALIDATION-STOCK-001`.
- Las claves de recuperación existen únicamente para `GLOBAL_ADMIN`, en conjuntos de 10 códigos de un solo uso almacenados únicamente como hashes. Los usuarios comunes son recuperados mediante un `GLOBAL_ADMIN` o `BRANCH_ADMIN` autorizado. La regeneración normal requiere confirmación de ambos `GLOBAL_ADMIN`.
- No se modificarán archivos protegidos ni el SQL sin las autorizaciones definidas en `AGENTS.md`.

## Validaciones pendientes

- Integrar la selección de modo directo o proxy en la pantalla del instalador.
- Validar y generar de forma segura las variables del `.htaccess`.
- Probar la detección de `BASE_URL` con un subdirectorio real.
- Definir y verificar la limpieza de la base temporal después de la restauración automática.
- Revisar el esquema existente de `SYS_CONFIG`, `GLO_BRANCH_CONFIG`, `GLO_TABLES`, `GLO_BRANCH_TABLES`, `USER_BRANCHS` y los usuarios sembrados del SQL antes de aplicar cualquier migración Laravel autorizada.
- Actualizar el flujo de instalación, configuración y creación de sucursales para aplicar `BCH_CRM`, `BCH_HQ`, `BCH_ID`, `BCH_DISABLED`, `CONTENT_TYPE` y los registros de configuración correspondientes.
## Actualización de imagen corporativa 2026-10-28

La plantilla corporativa se aplica a toda salida HTML de CRM Servicio, incluidos listados, formularios y errores. Las páginas de impresión y los PDF se diseñan caso por caso. El logo y la imagen del servicio se obtienen de `SYS_CONFIG` mediante `COMPANY_________LOGO` y `SERVICE________IMAGE`.

La paleta predeterminada es `PALETTE_BLUE`. Las paletas alternativas aprobadas son `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE`, `PALETTE_ORANGE_MODERN` y `PALETTE_HIGH_CONTRAST`. Esta última utiliza la variante seleccionada de `temp/alto6.html`, con verde oscuro y texto violeta claro sobre las áreas verdes. `PALETTE_USER_CHANGE = 0` impide cambios por usuarios comunes; solo `GLOBAL_ADMIN` puede modificar esa configuración. El texto principal y sobre fondo claro es negro.

## Estado operativo aprobado 2026-10-30

- La paleta válida se aplica inmediatamente después de guardarse.
- Los recursos manuales son `src/images/company_logo.png` y `src/images/service_image.jpg`.
- Los fallbacks son `src/images/company_logo_seguro.jpg` y `src/images/service_image_seguro.jpg`.
- Durante la instalación puede reemplazar los recursos el instalador autenticado; posteriormente solo `GLOBAL_ADMIN`, con reautenticación y auditoría.
- `BRANCH_ADMIN` y usuarios comunes no pueden reemplazar recursos visuales.
- No se validan automáticamente las imágenes en cada inicio de CRM.
- La pantalla de acceso visual, carga de imágenes y fallback permanecen pendientes en `src/` y requieren tareas de código separadas. La auditoría inicial está conectada, pero requiere validación integral.

## Actualización de sesión 2026-11-10

- El flujo activo de desarrollo continúa exclusivamente en `src/laravel/`.
- El login ya no debe descifrar `SYS_USERS.PRIVILEGES`; la fuente es el RBAC normalizado.
- La selección de sucursal se valida contra `GLO_BRANCHES.BCH_CRM = 2`, `BCH_DISABLED` y el alcance de `SYS_USER_BRANCHES`.
- La administración inicial de usuarios y grupos está implementada en Livewire, pero requiere pruebas contra una copia de desarrollo. La pantalla de acceso visual y el flujo funcional completo quedan planificados para la próxima sesión.
- `src/template.php` y `src/temp_clear_session.php` fueron eliminados con autorización. No se deben eliminar otros archivos heredados sin una nueva revisión de referencias y reversión.
- El detalle de preguntas por pantalla se encuentra en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Actualización de sesión 2026-11-11

- La primera batería Laravel de CRM Servicio quedó validada contra `crm_service_test` sin modificar el esquema.
- La suite general pasó 8 pruebas con 79 assertions; la prueba de integración se omite en ejecución normal salvo que se defina `CRM_INTEGRATION_DATABASE=1`.
- La suite de integración pasó 1 prueba con 7 assertions mediante `artisan_test.ps1`.
- Los reportes técnicos y humanos se conservan en `src/laravel/storage/testing/results/`.
- El siguiente incremento de código es el flujo completo de login, cambio obligatorio de contraseña y selección de sucursal, seguido de pruebas Feature, Security e Integration.
- No se modificaron archivos protegidos, el dump SQL ni el código funcional en esta actualización documental.

## Actualización de sesión 2026-11-12

- Se cerró una ronda de decisiones funcionales sobre login, contraseña, sucursal, vista consolidada, auditoría, errores, menú y plantilla corporativa.
- La plantilla corporativa solo corresponde a sesiones autenticadas y válidas; login, logout y errores utilizan una interfaz moderna independiente con nombre e imagen de CRM Servicio.
- Se aprobó el modelo documentado de `SYS_DISABLED_BEHAVIOR` con 18 filas iniciales en el dump actualizado. La aplicación aún no lo consume.
- Se creó el listado de preguntas pendientes por pantalla en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Actualización de sesión 2026-11-13

- El cambio obligatorio de contraseña se validó por la ruta Livewire real. El middleware permite el componente `PasswordChange` en su ruta original y cero o una llamada `save`.
- Se agregó cobertura E2E para login, permisos, sucursales, vista consolidada, cambio de IP, reautenticación, pausas privilegiadas y tareas/emails `PENDING`.
- La suite pertinente pasó con 35 tests y 417 assertions; readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1` explícito.
- No se modificó SQL ni dependencias en esta actualización. El modo de recuperación sin sucursales activas sigue pendiente de decisiones de pantalla/confirmación.
- El snapshot de cierre es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md`.

## Reorganización física histórica — 2026-11-18

- PHP legado: `home/crm/legacy/src/`; al 2026-11-18, Laravel estaba en `home/crm/releases/0.0.1/` y `home/crm/current` aún no se había creado.
- Recursos de entorno y almacenamiento compartido: `home/crm/shared/`; recursos HTTP de CRM: `home/public_html/crm/`.
- Las rutas `src/`, `src/laravel/` y `src/images/` de esta nota corresponden al estado histórico anterior al 2026-11-18.
- El estado actual de `home/crm/current` se registra en la actualización del 2026-11-24 al final de este archivo.


## Estado técnico vigente — 2026-11-24

El login de CRM Servicio está listo para pruebas manuales; la suite focalizada de autenticación y acceso Livewire pasó con 14 tests/214 assertions. El release activo es `0.0.2` mediante `home/crm/current`. La configuración del hosting y la aceptación manual siguen pendientes. Snapshot: `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`.

## Continuidad del instalador y rutas — 2026-12-25

- Instalador1 (un solo archivo PHP nativo) reside en `<raíz pública>/instalador.php`; la entrada pública versionada de instalador2 es `<raíz pública>/releases/<versión>/instalador2/installer.php`. Todos los componentes públicos se instalan bajo la misma `<raíz pública>`, sin mover piezas individuales; el despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`.
- `<raíz pública>/.config/home_dir.php` es el mapa único de la instalación (formato objetivo `CRM_INSTALL_HOME_V2`). Incluye `home` (raíz privada), `config_dir`, `storage_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `releases` y `active_release`. Debe ser regular, sin enlace simbólico, `0600`, con 404 directo y `.config/` denegado por el servidor.
- Instalador1 confirma en Rutas y permisos `routes.public_root` y `routes.public_url_path` comparando `realpath(__DIR__)` con `realpath(DOCUMENT_ROOT)`; si la raíz pública no está contenida en DocumentRoot, se detiene. Se compila con `scripts/compilar_instalador1.php`, que inyecta la versión de `version.json` en `CRM_INSTALL1_VERSION`, y enlaza a `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`.
- La entrada versionada de instalador2 deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni uso de `REQUEST_URI`/`SCRIPT_NAME`; lee el mapa `V2` y valida que `routes.public_root` coincida. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `releases/<versión>/` se rigen por su contrato público.
- Laravel no debe adivinar rutas: la entrada pública lee el mapa, valida `routes.public_root`, resuelve la release y define constantes (`CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`, `CRM_PUBLIC_URL_PATH`) antes de `bootstrap/app.php`. El bootstrap aplica `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`; `artisan` y demás entradas cargan el mismo mapa.
- Caché de Laravel: si existe `bootstrap/cache/config.php`, no se relee `.env`; se debe limpiar y regenerar tras cambiar `.env`, rutas o storage. `storage_dir` debe contener `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles.
- Estado local: instalador1 ya no tiene paso de base de datos ni `db_reviewed.json`; no emite `installer1_handoff` al cerrar fase 1 e implementa localmente el mapa `V2`, la confirmación de rutas y el enlace versionado. Instalador2 implementa localmente el paso 0 con clave privada, sesión propia y bloqueo persistente; la adaptación de instalador2 al mapa `V2` (hoy exige `V1`), las entradas públicas/Laravel, el empaquetado y las constantes de Laravel siguen pendientes de implementación. La prueba del mecanismo de rutas de Laravel 13.48.0 se hizo aislada; falta integración HTTP/CLI en hosting. Los cambios locales están sin commit.
- Referencias: `docs/manual_instalacion.md`, `docs/estructura_directorios_crm.md`, `docs/desarrollo/directivas/instalador/README.md`, `AGENTS.md` §5.5, `temp/rutas_sin_adivinanza_brainstorm.md`, `temp/instalador2_requerimientos.md` y `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`.