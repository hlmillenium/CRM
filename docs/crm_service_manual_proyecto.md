# Manual de proyecto de CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente — 2026-11-17:** Este manual describe CRM Servicio. La arquitectura objetivo también comprende CRM Ventas y Administración Central; las etapas de implementación se autorizan individualmente. La identidad inicial de Ventas y Service es común, con acceso dirigido por roles y reautenticación al cambiar de módulo. Las sesiones son independientes. Las reglas compartidas se documentan en manual_configuracion_comun.md.

## Estado de implementación 2026-11-10

El desarrollo activo continúa en Laravel 13 con Livewire 4 dentro de `src/laravel/`. La base inicial de autenticación, cambio obligatorio de contraseña, selección de sucursal, contexto de sesión, usuarios, grupos, permisos y auditoría básica está preparada como base de desarrollo. La pantalla de acceso y la validación funcional completa se implementarán en la próxima sesión sobre una copia de desarrollo. No se ejecutaron migraciones ni cambios SQL sobre la base conservada.

## Estado histórico de acceso y sesión — 2026-11-12

El flujo de acceso y sesión está en implementación parcial y aún no cumple el criterio de cierre. Las pruebas focalizadas registradas aprobaron 20 pruebas y 167 aserciones; la prueba de logout autenticado aprobó 1 prueba y 12 aserciones por separado. La prueba Livewire del cambio obligatorio de contraseña todavía no demuestra la redirección esperada. El detalle y el siguiente paso están en `specs/spec_pruebas_crm_servicio.md` y `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_12a.md`.

Las decisiones aprobadas para el flujo son: `00001` para credenciales inválidas; `0002` para ausencia de sucursales; Argon2id para hashes nuevos de Laravel y `password_verify()` para hashes existentes; pausa de `GLOBAL_ADMIN` y `BRANCH_ADMIN` ante reautenticación fallida tras cambio de IP hasta revisión manual; tarea de seguridad y avisos email PENDING a `GLOBAL_ADMIN` habilitados con correo válido. El estado PENDING no confirma entrega SMTP. El flujo de recuperación sin sucursales corresponde a `GLOBAL_ADMIN` con alcance global; `BACKUP_OPERATOR` mantiene su acceso global de backup separado.

No se ejecutaron cambios SQL. Quedan pendientes las pruebas de los nuevos casos, la resolución de la redirección Livewire, el procedimiento exacto de desbloqueo y el catálogo del resto de códigos.

## Estado histórico de acceso y sesión — 2026-11-13

El cambio obligatorio de contraseña quedó validado mediante la ruta Livewire real. El middleware restringe el update al componente `PasswordChange`, su ruta original y cero o una llamada `save`.

Se añadieron pruebas E2E para login válido e inválido, permisos, sucursal autorizada/no autorizada, vista consolidada, cambio de IP, reautenticación privilegiada, pausa de `GLOBAL_ADMIN` y `BRANCH_ADMIN`, auditoría y tareas/emails `PENDING`. La suite pertinente pasó con 35 pruebas y 417 assertions; readiness de integración no se ejecutó porque requiere `CRM_INTEGRATION_DATABASE=1` explícito. `PENDING` no confirma entrega SMTP.

El flujo de recuperación administrativa sin sucursales activas aún no cuenta con pantalla para crear o rehabilitar sucursales. Faltan decisiones sobre datos, controles y confirmaciones. La matriz por módulo/tabla, `SYS_DISABLED_BEHAVIOR`, CAPTCHA, historial de contraseñas, desbloqueo administrativo y sesiones simultáneas continúan pendientes. El sistema no se considera listo para producción.

## Backups globales y limpieza anual

Desde el 1 de marzo, cada login administrativo recuerda la limpieza anual pendiente hasta que se complete. El uso normal del sistema continúa. Las operaciones de backup y purga son globales y no aceptan segmentación por sucursal. `GLOBAL_ADMIN` puede ejecutarlas manualmente desde el menú; no existe ejecución ni programación automática.

El backup de purga se genera en SQL plano antes de eliminar registros, se verifica y se conserva cinco días. La purga se ejecuta dentro de una transacción; si el backup o su verificación falla, se hace rollback inmediato. Todos los errores se registran en `SYS_ERRORLOG`.

Los backups grandes se dividirán en partes para prevenir `timeout` de PHP. El tamaño predeterminado será `256 MiB` por parte, con configuración entre `64 MiB` y `512 MiB` en hosting compartido o hasta `1 GiB` en servidores dedicados. La generación será por streaming, reanudable y con verificación independiente de cada parte.

Al iniciar sesión, los administradores globales, administradores no globales y gerentes de cualquier tipo recibirán un aviso si falta el `GLOBAL_BACKUP` del último día laborable anterior, según los días laborables definidos durante la instalación. El aviso será informativo y no bloqueará el sistema. Se consultará al usuario si está informado y se registrará en `SYS_ERRORLOG` el suceso junto con la respuesta `CONTINUAMOS SIN AVISAR` o `YA SOLUCIONADO`.

La actualización se realiza con una consulta preparada y registra la fecha en la zona horaria oficial `America/Argentina/Buenos_Aires`. Enero y febrero son meses de gracia y no generan bloqueo.

## SMTP de notificaciones

CRM utiliza un servidor SMTP principal y otro alternativo en configuración global. `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` se almacenan por sucursal. El instalador solicita usuario, servidor saliente, puerto `465`, seguridad `SSL/TLS` y contraseña para cada servidor. Las contraseñas se cifran con la clave y el IV globales.

El envío intenta primero el servidor principal. Un fallo genera `MAIL-SMTP-003`, registra la información técnica segura en `SYS_ERRORLOG` y activa el alternativo mediante `MAIL-SMTP-004`. Si ambos fallan, se genera `MAIL-SMTP-005`, se registra el incidente completo y se informa al usuario que el email no pudo enviarse.

## Control de acceso RBAC

Los roles se almacenan en `SYS_USERS.ROLE` y los permisos se normalizan en `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. El sistema contempla administradores centrales y de sucursal, usuarios globales y de sucursal, gerentes, supervisores, operadores de backup y cajeros.

Durante el login se validan las sucursales autorizadas y se guarda la elegida en `$_SESSION['BRANCH_ID']`. Los usuarios con acceso a varias sucursales deben seleccionar una antes de continuar. La tabla y acción no declaradas en `SYS_GROUP_PERMISSIONS` quedan denegadas.

Todos los usuarios seleccionan una sucursal inmediatamente después del login, salvo que solo tengan una autorizada. Los usuarios globales reciben como primera opción `Información Consolidada de todas las sucursales`, representada por `BRANCH_ID = 0` en sesión. La sucursal o vista global seleccionada queda fija durante la sesión y no puede modificarse desde los filtros de los informes. En esa vista se permiten listados y modificaciones, pero no altas, eliminaciones ni deshabilitaciones.

Para cambiar de sucursal o pasar de la vista global a una sucursal, el usuario deberá cerrar sesión e iniciar sesión nuevamente.

CRM mantiene separados los datos de CRM Ventas y CRM Servicio mediante GLO_BRANCHES.BCH_CRM: 1 corresponde a Ventas y 2 a Service. El login inicial de ambos comparte identidad y determina el acceso por roles: entra directamente al único módulo autorizado, ofrece selector si hay más de uno y deniega si no hay permisos. Al cambiar de módulo se requiere autenticación nueva y cada módulo conserva una sesión independiente. Administración Central usa login y sesión separados. Para vistas globales, el contexto debe identificar el CRM y no mezclar entidades.

La sucursal principal de CRM Service es la fila con `BCH_CRM = 2` y `BCH_HQ = 1`. Solo puede existir una HQ por CRM. Las sucursales no se eliminan físicamente: se deshabilitan con `BCH_DISABLED = 1` y solo admiten `READ` y `LIST`.

Al crear o editar una sucursal, el usuario debe elegir el proyecto mediante las opciones visibles `CRM Ventas` o `CRM Servicio`. CRM guardará respectivamente `GLO_BRANCHES.BCH_CRM = 1` o `GLO_BRANCHES.BCH_CRM = 2`; no se solicitará el número directamente.

La entidad de una sucursal podrá modificarse posteriormente mediante una opción administrativa separada de la edición normal de la sucursal. La pantalla deberá advertir que mover la sucursal cambia el CRM asociado y su función dentro de la organización, y deberá exigir confirmación explícita. Los informes deberán utilizar la entidad vigente de la sucursal y nunca mezclar datos de ambos proyectos.

Los privilegios se comprueban siempre al iniciar sesión, revalidar la sesión, seleccionar el contexto inicial, abrir módulos y ejecutar acciones. La sesión no es una autorización permanente.

## Inventario y movimientos de stock

`GLO_STK_ITEMS_MAIN.STK_QUANTITY` utiliza `DECIMAL(28,8) NULL DEFAULT NULL`. `NULL` significa cantidad inicial pendiente de determinar. En el primer ingreso se interpreta como cero, se registra el movimiento y se guarda el saldo numérico resultante.

Las compras, ventas, devoluciones, ajustes, reparaciones y transferencias se registran en `GLO_STK_ITEMS_MOV`. `QUANTITY` siempre es positiva; `IN_OUT` determina si suma o resta. Las transferencias generan `TRANSFER_OUT` en la sucursal origen y `TRANSFER_IN` en la sucursal destino dentro de la misma transacción y con el mismo `TRANSFER_ID`.

Los movimientos confirmados son inmutables. Las correcciones se registran mediante movimientos compensatorios. Cada operación utiliza un `MOV_REQUEST_ID` UUID v4 único, correlacionado con `SYS_AUDIT_LOGS.AUDIT_REQUEST_ID`. El saldo y el movimiento se actualizan con bloqueo de fila y transacción atómica.

Si un egreso supera el stock y `STK_NEGATIVE_ENABLED` no es `'1'`, se rechaza sin modificar datos. Se muestra el código `VALIDATION-STOCK-001` junto con stock disponible y cantidad solicitada, y el rechazo se registra exclusivamente en `SYS_AUDIT_LOGS`.

## Ciclo de vida y seguridad de usuarios

Los usuarios se deshabilitan mediante `SYS_USERS.USER_DISABLED` y nunca se eliminan físicamente. Antes de deshabilitar una cuenta con sesión activa se muestra una advertencia roja; el administrador decide cancelar o confirmar. Un administrador no puede deshabilitarse a sí mismo.

Siempre deben existir al menos dos `GLOBAL_ADMIN` habilitados con `SCOPE = GLOBAL`. La regla se verifica al deshabilitar usuarios y al cambiar contraseñas, privilegios, roles o alcances.

`SESSION_VERSION` se incrementa mediante SQL atómico ante cambios de seguridad. La sesión compara su versión con la base; si difieren, se invalida y se solicita un nuevo login.

El contador utiliza un valor `BIGINT UNSIGNED` y tiene un reinicio preventivo para evitar que alcance su límite máximo. Cuando llega o supera el 90% de ese máximo, CRM lo reinicia a `1` durante un login válido y actualiza el valor almacenado en la base de datos. Esta operación es transparente para el usuario: no cambia sus permisos ni sus datos, pero permite que el control de invalidación de sesiones continúe funcionando sin llegar al límite numérico. El valor `0` no se utiliza.

Las contraseñas temporales y definitivas se almacenan únicamente mediante `password_hash()`. `REQUIERES_PSW_CHANGE = '1'` obliga a cambiar una contraseña temporal en el próximo login y se limpia solo después de un cambio correcto.

La recuperación de emergencia utiliza conjuntos de 10 códigos de un solo uso almacenados únicamente como hashes. La regeneración normal requiere confirmación de ambos `GLOBAL_ADMIN` y la invalidación del conjunto anterior.

## Integridad referencial de entidades

Los `BRANCH_ID` persistidos en las tablas de sistema y servicio deben referenciar `GLO_BRANCHES.BRANCH_ID`. Las relaciones de entidades vigentes son:

- `SERVICE_STK_STMO.STK_ID` → `SERVICE_STK_ITEMS.STK_ID`.
- `SERVICE_SVC_PARTS.ORDER_ID` → `SERVICE_SVC_ORDERS.ORDER_ID`.
- `SERVICE_SVC_TEXTS.ORDER_ID` → `SERVICE_SVC_ORDERS.ORDER_ID`.

La aplicación debe validar tipos compatibles, índices y ausencia de registros huérfanos al instalar o migrar. `BRANCH_ID = 0` no es una sucursal real y solo puede existir en la sesión para la vista consolidada.

## Identidad y autenticación

`USERS_ID` identifica internamente la cuenta. `LOGIN_ID` identifica el acceso del usuario y debe ser único globalmente. Un mismo usuario puede operar en varias sucursales mediante `SYS_USER_BRANCHES`, sin duplicar su cuenta ni su login.

El campo legado `USER_BRANCHS` no se utilizará para autorizar operaciones. Sus datos deben migrarse a `SYS_USER_BRANCHES` mediante PHP, validando los identificadores contra `GLO_BRANCHES` y verificando el resultado antes de eliminar el campo.

El sistema debe aplicar mensajes genéricos de autenticación, limitación de intentos y registro seguro de fallos para impedir enumeración de usuarios y ataques de fuerza bruta.

## Ciclo de instalación

> **Vigencia 2026-12-25:** El flujo vigente se rige por `docs/manual_instalacion.md` y `docs/desarrollo/directivas/instalador/README.md`. El CRM se instala bajo una única `<raíz pública>` con `<raíz pública>/instalador.php` (archivo único), la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` y el mapa único `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`). La URL pública se confirma en instalador1 en Rutas y permisos (HTTPS, por ejemplo `https://<sitio>/crm/` o `https://<sitio>/sistema/crm/`); instalador1 se compila con la versión de `version.json` (`scripts/compilar_instalador1.php`) y enlaza a esa URL versionada. Instalador1 no realiza operaciones de base de datos; instalador2 lee el mapa localmente adaptado a `V2` y Laravel recibe `config_dir`, `storage_dir` y public path como constantes (integración Laravel pendiente). Las referencias históricas a `src/installer.php`, `BASE_URL . '/installer.php'` y `$_SESSION['BASE_URL']` describen el despliegue PHP antiguo y no el flujo nativo vigente.

Nota de línea base heredada: los párrafos siguientes sobre src/index.php, src/installer.php y la copia a una raíz pública describen el despliegue PHP antiguo. No son el diseño objetivo de Laravel. En el despliegue objetivo, la aplicación y dependencias permanecen privadas y solo la entrada web aprobada y recursos HTTP se ubican en `<raíz pública>`; el plan físico está pendiente de aprobación.

La URL pública del instalador se construye como `https://<sitio><routes.public_url_path>instalador.php`, según el camino confirmado en el mapa. El valor se normaliza sin barra final para construir enlaces y evitar dobles barras.

La instalación se considera completa únicamente cuando se validan servidor, base de datos, sucursal principal, cifrado, administrador, SMTP y backup. El instalador debe ser idempotente, no eliminar datos ante un error y quedar bloqueado después del cierre exitoso.

La retención anual se administra desde CRM. Desde el 1 de marzo, la limpieza queda pendiente y se recuerda en cada login administrativo, sin bloquear el uso normal. El backup de purga y la purga solo pueden ejecutarse con el rol global vigente; la operación registra el año para impedir una segunda ejecución.

La primera instalación se realiza mediante un wizard HTML secuencial. La clave AES y el IV se configuran en una de las primeras pantallas, inmediatamente después de la base y la sucursal principal. En esa única pantalla inicial pueden mostrarse temporalmente en campos editables, con advertencia de generación aleatoria; se aceptan formatos hexadecimal o Base64, PHP valida automáticamente su longitud y guarda ambos valores normalizados en Base64. Después de guardarlos no vuelven a exponerse. Después del cierre, los mismos bloques se administran individualmente desde un menú protegido. Cada pantalla mantiene explicación, ejemplos, validación, reintento y control de dependencias.

## Configuración regional de informes

Durante la instalación, CRM solicitará un perfil regional para definir los formatos generales de fecha, hora y números utilizados por los informes. Se ofrecerán perfiles predefinidos como `es-ar`, `es-es` y `en-us`; el perfil predeterminado será `es-ar`. También solicitará una zona horaria predeterminada/global, que se guardará en la configuración general de CRM. Cada sucursal tendrá su propia zona horaria guardada en `GLO_BRANCHES` y los informes de una sucursal utilizarán ese valor.

El perfil regional y la zona horaria predeterminada podrán modificarse posteriormente desde `CONFIGURACIÓN`. La zona horaria de cada sucursal se administrará en su registro de `GLO_BRANCHES`. Los informes con `BRANCH_ID > 0` utilizarán la zona horaria de la sucursal; los informes globales con `BRANCH_ID = 0` utilizarán la zona horaria predeterminada/global. Ningún cambio afectará la sesión actual y comenzará a aplicarse desde el próximo inicio de sesión.

CRM deberá mostrar siempre mediante HTML la zona horaria activa utilizada por la sesión. La ubicación exacta del indicador en la interfaz se definirá posteriormente.

El menú principal mostrará `Configuración` y sus fases estarán disponibles mediante submenús protegidos. El wizard inicial estará separado en `src/installer.php`; una vez completado, no podrá ejecutarse nuevamente como flujo completo.

Dentro de `CONFIGURACIÓN > Sucursales` existirá la opción `Cambiar CRM de la sucursal`, disponible únicamente para `GLOBAL_ADMIN`. Esta opción estará separada de la edición normal de la sucursal y exigirá advertencia y confirmación explícita.

La instalación inicial exige dos cuentas `GLOBAL_ADMIN` distintas. La identificación se realiza validando `SYS_USERS.ROLE = GLOBAL_ADMIN` junto con permisos globales activos en `SYS_GROUP_PERMISSIONS`. No existe un campo alternativo que conceda el rol global.

## Seguridad

La confirmación requiere el token CSRF de la sesión. Los datos se escapan antes de mostrarse y los errores técnicos no se revelan al usuario.

## Trabajo con varias computadoras, pestañas y ventanas

CRM identifica la sesión mediante una cookie segura del navegador, no mediante la IP pública.

### Computadoras distintas con la misma IP pública

Cada computadora y navegador mantiene su propia cookie de sesión. Por eso varias personas pueden utilizar CRM simultáneamente desde la misma red pública sin mezclar usuarios, sucursales ni tareas.

### Dos pestañas o ventanas del mismo perfil

Las pestañas y ventanas del mismo perfil del navegador comparten la cookie de sesión. No deben utilizarse para iniciar sesiones independientes con usuarios diferentes ni para ejecutar tareas que requieran contextos separados.

Si una ventana inicia sesión con otro usuario, cambia la sucursal o mantiene un formulario pendiente, esos cambios pueden afectar a las demás ventanas del mismo perfil. La sesión compartida puede provocar pérdida o mezcla del contexto de trabajo.

### Cómo trabajar de forma independiente

Para que dos personas o dos trabajos sean independientes en la misma computadora, utilice una de estas opciones:

- perfiles separados del navegador;
- navegadores diferentes;
- una ventana privada independiente, cuando el navegador conserve un contenedor de cookies separado.

Cada contexto debe iniciar sesión por separado y verificar la sucursal seleccionada antes de comenzar una operación.

### Resumen de escenarios

| Situación | Sesión separada | Riesgo de mezclar el estado |
|---|---:|---:|
| Computadoras distintas con la misma IP pública | Sí | No |
| Navegadores distintos en la misma computadora | Sí | No |
| Perfiles distintos del mismo navegador | Sí | No |
| Dos ventanas del mismo perfil | No | Sí |
| Dos pestañas del mismo perfil | No | Sí |

### Conclusión para el usuario

La IP pública compartida no mezcla las sesiones. Lo que determina la separación es el contexto de cookies del navegador. Las pestañas y ventanas del mismo perfil comparten la sesión de CRM; para trabajar independientemente deben utilizarse perfiles, navegadores o contenedores privados separados.

## Interfaz corporativa

Todos los usuarios, excepto `BACKUP_OPERATOR` y la rutina inicial de instalación de ejecución única, utilizarán el Front End corporativo completo con cabecera, navegación y área de contenido unificada. `BACKUP_OPERATOR` tendrá únicamente la interfaz exclusiva de `Backup Global Completo`. La rutina inicial de instalación tendrá una interfaz libre; las fases posteriores desde `CONFIGURACIÓN` utilizarán el Front End corporativo.


## Imagen corporativa 2026-10-28

## Estado consolidado 2026-10-30

Decisiones de diseño de CRM Servicio: claves foráneas RESTRICT, PASSWORD_CHANGED_AT pendiente de SQL, gestión de proxy editable posteriormente solo por GLOBAL_ADMIN y empaquetado con PHPMailer y assets Vite compilados. CRM Ventas forma parte de la arquitectura objetivo; sus cambios requieren etapa y autorización propias.

CRM Servicio utilizará la plantilla corporativa en todas sus páginas HTML, incluidos listados, formularios y errores. Las excepciones son páginas específicamente preparadas para impresión y PDF con diseño propio. `PALETTE_BLUE` será la paleta inicial y `PALETTE_HIGH_CONTRAST` estará disponible como paleta aprobada independiente de `PALETTE_GRAPHITE`. La plantilla y sus identificadores están documentados en `specs/spec_plantilla_corporativa.md` y `specs/spec_ui_identificadores_corporativos.md`.

## Estado operativo 2026-11-10

La aplicación Laravel contiene el flujo inicial de autenticación, cambio obligatorio de contraseña, RBAC normalizado, usuarios, grupos, permisos, selección de sucursal y auditoría básica. El 2026-11-24 se validaron los flujos focalizados de autenticación y Livewire contra `crm_service_test`; esto no representa aprobación de producción.

El PHP legado se conserva como material de transición. Se eliminaron únicamente `src/template.php` y `src/temp_clear_session.php` después de revisar sus referencias y recibir autorización explícita.

## Estado operativo 2026-11-11

La base Laravel de desarrollo dispone de una batería inicial ejecutable contra una copia MySQL/MariaDB. La suite general pasó 8 pruebas y omitió únicamente la prueba de readiness cuando no se activa la bandera de integración. La suite de integración pasó al ejecutarse con `CRM_INTEGRATION_DATABASE=1`. Los informes se encuentran en `src/laravel/storage/testing/results/`.

Esta validación no habilita el uso productivo. Aún deben implementarse y probarse el flujo visual de login, cambio obligatorio de contraseña, selección de sucursal, auditoría integral, sesiones simultáneas, instalación y recuperación.

## Estado operativo 2026-11-12

- La plantilla corporativa persistente se aplica únicamente a sesiones autenticadas y autorizadas.
- Login, logout y errores utilizan una interfaz moderna independiente con nombre e imagen de CRM Servicio.
- Se aceptó el modelo de estados documentado en `SYS_DISABLED_BEHAVIOR`; la tabla existe en el dump actualizado, pero el código todavía no lo aplica.
- La vista consolidada requiere una matriz específica por tabla y módulo antes de implementar sus listados o actualizaciones.

## Ubicaciones físicas históricas — 2026-11-18

Al 2026-11-18, Laravel estaba en `home/crm/releases/0.0.1/`; entorno y almacenamiento compartido estaban en `home/crm/shared/`; el front controller y recursos HTTP de CRM en `home/public_html/crm/`. La raíz `home/public_html/` no redirigía a CRM. El PHP heredado permanecía en `home/crm/legacy/src/`. La topología del hosting no estaba verificada y `home/crm/current` aún no existía.


## Estado operativo — 2026-11-24

El primer flujo de login de Service está implementado en Laravel y pasa las pruebas focalizadas de autenticación y acceso Livewire: 14 tests y 214 assertions. La ruta pública de assets fue corregida para `home/public_html/crm/`. Aún falta probar la interfaz manualmente y ejecutar las demás suites aplicables. La topología del hosting permanece sin verificar.