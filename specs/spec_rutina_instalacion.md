# Especificación de la rutina de instalación de CRM

> **Nota de vigencia 2026-12-25:** La distribución y los pasos vigentes del instalador se rigen por `AGENTS.md`, `docs/manual_instalacion.md` y `docs/desarrollo/directivas/instalador/`. El CRM se instala bajo una única `<raíz pública>` con `<raíz pública>/instalador.php`, la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` y `<raíz pública>/.config/home_dir.php` como mapa único (`CRM_INSTALL_HOME_V2`). Instalador1 se compila con la versión de `version.json` (`scripts/compilar_instalador1.php`, constante `CRM_INSTALL1_VERSION`), confirma raíz pública y `routes.public_url_path`, y enlaza a la URL versionada de instalador2. Instalador2 (adaptación a `V2` pendiente; hoy lee `V1`) y Laravel leen el mapa, y Laravel recibe `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR` y `CRM_PUBLIC_ROOT` como constantes. Instalador1 no realiza operaciones de base de datos. El contenido histórico de esta especificación que contradiga esas directivas queda subordinado; no demuestra implementación ni autoriza cambios de código, esquema o datos. Las referencias a un wizard Laravel, `src/installer.php`, `credenciales_mysql.php`, `BASE_URL . '/installer.php'` y `$_SESSION['BASE_URL']` describen el diseño PHP legado y no el instalador nativo vigente.

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Precedencia 2026-11-30:** AGENTS.md establece instalador nativo y nivel Laravel protegido. Las referencias a wizard exclusivamente Laravel son históricas. Prevuelo parcial implementado; conexión real, arranque Laravel, autenticación y recuperación pendientes de integración y validación.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Referencia histórica subordinada a la precedencia del 30/11:** El nivel funcional pertenece a Laravel 13; la entrada nativa independiente es el nivel 1. No se migrará código PHP anterior porque CRM no está en producción. No deben modificarse `database/computacioncom_crm.sql` ni ejecutarse cambios sobre la base real sin la autorización SQL correspondiente.

La organización documental general se consulta en `docs/manual_proyecto.md`. Las reglas compartidas de configuración se mantienen en `docs/manual_configuracion_comun.md`; la documentación futura de `CRM Ventas` no autoriza desarrollar su instalación.

## Objetivo

Definir una instalación repetible, segura e idempotente de `CRM`, con configuración por sucursal, cifrado, SMTP redundante y cierre controlado del instalador.

## Base Laravel y preservación de datos

- La instalación utilizará el esquema existente y conservará todos sus datos: códigos postales, notas, datos de prueba, usuarios, sucursales e identificadores.
- El despliegue incluirá las dependencias Composer y los assets Vite ya compilados. El usuario final no ejecutará `composer require`, `composer install`, `npm install` ni compilaciones.
- El instalador no creará las tablas estándar de usuarios, roles o sesiones de un starter kit si no son necesarias para CRM.
- El proveedor de autenticación utilizará `SYS_USERS`; la autorización utilizará `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; la selección de sucursal utilizará `BRANCH_ID` en sesión.
- Toda ampliación de esquema deberá ser aditiva, reversible y probada sobre una copia restaurada desde `database/computacioncom_crm.sql`.

## Modalidades de uso

### Configuración de proxy inverso durante la instalación

Durante el wizard, el instalador debe preguntar si CRM funciona detrás de un proxy inverso. Las respuestas se conservarán como configuración operativa del entorno y se validarán antes de permitir continuar.

El cuestionario obligatorio será:

1. ¿CRM funciona detrás de un proxy inverso? Si la respuesta es negativa, `CRM_PROXY_ENABLED` permanecerá deshabilitado y CRM ignorará `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For`.
2. Si la respuesta es afirmativa, ¿cuál es la topología real: Cloudflare, Nginx, balanceador u otra? También debe informarse si existe más de un proxy encadenado.
3. ¿Cuáles son las direcciones IP o rangos CIDR confiables del proxy, incluyendo IPv4 e IPv6 cuando corresponda?
4. ¿Se utilizarán únicamente `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For`, o también el encabezado estándar `Forwarded`?
5. ¿Qué hosts públicos están autorizados? El instalador debe permitir definir una lista de hosts válida para evitar aceptar un `Host` falsificado.
6. Cuando falte un encabezado, tenga formato inválido o la IP de origen no pertenezca a la lista confiable, ¿se debe rechazar la solicitud o ignorar los encabezados reenviados y continuar? La política segura predeterminada será ignorarlos y no confiar en ellos.
7. ¿La configuración será editable solo durante el instalador y luego únicamente por `GLOBAL_ADMIN`? La respuesta queda fijada en **sí**.

La configuración debe conservar correctamente el protocolo HTTPS externo, host, puerto y subdirectorio público para construir `BASE_URL`. Solo se aceptarán encabezados reenviados cuando `REMOTE_ADDR` pertenezca a un proxy declarado como confiable. La configuración será editable durante el wizard y posteriormente solo desde la administración autorizada de `GLOBAL_ADMIN`.

La selección negativa indica que la instalación no usa proxy y se espera HTTPS directo; no confirma la topología real del hosting. La respuesta afirmativa no autoriza por sí sola encabezados reenviados: el instalador debe exigir rangos confiables y verificar consistencia antes de guardar. La topología debe comprobarse en el entorno de despliegue.

### Integridad referencial del esquema

La fase de base de datos debe verificar que las columnas persistidas `BRANCH_ID` de las tablas SYS y SERVICE referencien `GLO_BRANCHES.BRANCH_ID`. También debe verificar `SERVICE_STK_STMO.STK_ID` contra `SERVICE_STK_ITEMS.STK_ID`, y `SERVICE_SVC_PARTS.ORDER_ID` y `SERVICE_SVC_TEXTS.ORDER_ID` contra `SERVICE_SVC_ORDERS.ORDER_ID`.

Antes de aplicar o verificar una relación se deben comprobar tipos compatibles, índices y ausencia de registros huérfanos. No se aceptan restricciones duplicadas. `BRANCH_ID = 0` se reserva para la sesión consolidada y no se persiste en columnas con referencia a `GLO_BRANCHES`.

### Mapeo entre fuente y URL pública

El wizard Laravel se expondrá mediante una ruta protegida de la aplicación, sin publicar `src/` ni rutas internas del repositorio. La URL pública se construirá desde `BASE_URL` y nunca incluirá `/src/`.

Son válidos, entre otros, estos despliegues:

- `BASE_URL = https://www.computacion.com.ar/crm/` → `https://www.computacion.com.ar/crm/installer.php`.
- `BASE_URL = https://www.computacion.com.ar/sistema/crm/` → `https://www.computacion.com.ar/sistema/crm/installer.php`.
- `BASE_URL = https://www.computacion.com.ar/` → `https://www.computacion.com.ar/installer.php`.

El instalador no debe fijar dominio, subdirectorio ni ruta física del repositorio en enlaces públicos. La ruta física se resolverá mediante `__DIR__` y las rutas web mediante `$_SESSION['BASE_URL']`. El valor de sesión se almacenará sin barra final y las rutas se construirán agregando el segmento con una barra inicial.

La rutina inicial de instalación, ejecutada una sola vez, tendrá una interfaz libre e independiente del Front End corporativo. Una vez finalizada, las fases individuales disponibles desde `CONFIGURACIÓN` utilizarán el Front End corporativo.

### Primera ejecución: wizard secuencial

La primera ejecución debe abrir un asistente web en HTML. El usuario avanzará paso a paso y no podrá abrir una fase posterior hasta completar correctamente sus dependencias.

Cada pantalla debe incluir:

- explicación clara del objetivo;
- motivo por el que se solicita el dato;
- ejemplo visible del formato esperado;
- campos con validación y mensajes comprensibles;
- estado de la fase;
- botón para continuar y botón para volver a verificar;
- código de error seguro si la fase falla.

### Después de la instalación: menú por fases

Una vez completado el wizard, un administrador global (`GLOBAL_ADMIN`) podrá acceder desde `Configuración` a cada fase individual. El acceso individual no debe permitir saltar controles de seguridad ni modificar una dependencia sin advertir el impacto.

El wizard completo estará implementado como ruta y componentes Laravel separados. Solo podrá ejecutarse durante el arranque inicial y quedará bloqueado mediante una marca persistente de instalación completa. Después del cierre, el menú no volverá a ejecutar el wizard completo: abrirá únicamente las pantallas individuales de cada fase.

La primera ejecución tendrá un bootstrap controlado dentro de Laravel. Antes de iniciar el wizard, solicitará temporalmente los datos de conexión MySQL/MariaDB: host, puerto, usuario, contraseña y nombre de la base. El nombre de la base puede cambiar entre instalaciones.

El bootstrap se conectará al servidor MySQL sin seleccionar la base indicada y ejecutará una consulta preparada contra `INFORMATION_SCHEMA.SCHEMATA`. Si la base ya existe, el wizard se detendrá y no ejecutará ninguna fase. Si no existe, podrá continuar con la creación y la instalación inicial. La contraseña solo permanecerá en memoria durante la solicitud y nunca se guardará ni se mostrará nuevamente.

Al completar la configuración inicial, el instalador generará el contenido de `.htaccess` y explicará que debe guardarse conservando el punto inicial en el mismo directorio que `index.php`. Durante el uso normal, `credenciales_mysql.php` leerá las variables de entorno.

Las operaciones sensibles deben solicitar confirmación, registrar auditoría y conservar la configuración anterior hasta validar la nueva.

## Menú posterior

Dentro de `Configuración`, se mostrarán las fases individuales únicamente cuando el usuario tenga el rol `GLOBAL_ADMIN`: entorno, dependencias, base de datos, sucursal, criptografía, administradores globales, configuración general, SMTP, backup y verificación final. La fase de administradores globales debe crear y verificar exactamente dos cuentas `GLOBAL_ADMIN` distintas.

En la interfaz final el menú principal mostrará `Configuración`; las fases estarán disponibles mediante submenús protegidos según el rol.

## Orden lógico de pantallas y dependencias

1. **Prevuelo y entorno:** HTTPS, PHP, extensiones, zona horaria y variables de conexión.
2. **Dependencias PHP:** verificación de Composer, `vendor/autoload.php` y PHPMailer.
3. **Base de datos:** conexión, esquema, tablas y migraciones.
4. **Sucursal principal:** creación o verificación de la fila `BCH_CRM = 2` y `BCH_HQ = 1` en `GLO_BRANCHES`.
5. **Claves criptográficas iniciales:** generación y almacenamiento de clave AES e IV en `SYS_CONFIG`. Esta debe ser una de las primeras pantallas funcionales.
6. **Configuración general:** valores base que dependan de las claves criptográficas.
7. **Usuarios administradores iniciales:** exactamente dos cuentas distintas con contraseña hash, email y privilegios `GLOBAL_ADMIN` de alcance `GLOBAL`.
8. **SMTP:** bloque completo con servidor principal, alternativo, credenciales cifradas, remitente y prueba.
9. **Backup:** creación de `LAST_BACKUP_DATE` y validación de la política anual.
10. **Verificación final y cierre:** pruebas integrales, resumen sin secretos y bloqueo del wizard.

Los campos administrativos legados no serán utilizados por Laravel. La autorización se resolverá exclusivamente desde `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.

Las claves criptográficas deben configurarse inmediatamente después de disponer de la base y la sucursal principal, y antes de cualquier pantalla que necesite cifrar contraseñas SMTP u otros valores protegidos. Los roles y permisos no se almacenan en un JSON cifrado: se administran mediante las tablas RBAC normalizadas.

## Alta de los administradores centrales

El wizard debe solicitar exactamente dos usuarios iniciales. Sus identificadores deben ser distintos y no pueden ser `ADMIN`, `ADM` ni variantes genéricas. Tampoco deben usar el nombre propio del instalador; ese nombre se reservará para un usuario operativo posterior.

Cada cuenta se identificará mediante `SYS_USERS.ROLE`, sus asignaciones activas en `SYS_USER_GROUPS` y permisos globales en `SYS_GROUP_PERMISSIONS`:

```text
SYS_USERS.ROLE = GLOBAL_ADMIN
SYS_USER_GROUPS.ACTIVE = 1
SYS_GROUP_PERMISSIONS.SCOPE = GLOBAL
```

La autorización de administrador global requiere validar simultáneamente `SYS_USERS.ROLE = GLOBAL_ADMIN` y permisos globales activos en `SYS_GROUP_PERMISSIONS`.

## Política de ejecución

La instalación se ejecutará mediante rutas, servicios y componentes Laravel siempre que sea técnicamente seguro. No se deben ejecutar comandos del sistema operativo desde una petición web para crear bases, modificar permisos, borrar datos o instalar paquetes.

Los comandos de Composer quedan reservados para el entorno de desarrollo o empaquetado. El usuario final no debe ejecutarlos:

```bash
composer install --no-dev --optimize-autoloader
```

Durante el desarrollo o la generación del paquete, debe ejecutarse desde la raíz del proyecto cuando PHPMailer no esté disponible. El paquete final debe incluir `vendor/autoload.php` y la clase `PHPMailer\PHPMailer\PHPMailer`; el instalador no debe solicitar al usuario instalar dependencias.

## Fases obligatorias

### 1. Prevuelo

El instalador debe validar:

- PHP y extensiones requeridas: PDO MySQL, OpenSSL, JSON, mbstring y PHPMailer.
- HTTPS operativo.
- Permisos de lectura de configuración y escritura únicamente en directorios previstos.
- Variables `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS` y `DB_PORT` disponibles desde el entorno del servidor.
- Zona horaria oficial: `America/Argentina/Buenos_Aires`.
- Que el instalador no esté bloqueado por una instalación previa.

Si una validación falla, se detiene la instalación y se muestra una pantalla HTML con fase, código, resultado, causa segura, acción recomendada y botón `Volver a verificar`. Los detalles técnicos se registran sin contraseñas ni secretos.

### 2. Dependencias

El proceso de empaquetado debe comprobar antes del despliegue:

- existencia y legibilidad de `vendor/autoload.php`;
- carga de la clase PHPMailer;
- versión mínima compatible de PHP;
- extensiones PDO MySQL, OpenSSL, JSON y mbstring.

El usuario no debe avanzar hasta que todas las comprobaciones sean correctas.

### 3. Base de datos

1. Abrir conexión PDO con consultas preparadas.
2. Verificar que la base configurada sea la esperada.
3. Aplicar el esquema inicial.
4. Verificar el esquema existente y aplicar únicamente migraciones Laravel aditivas, reversibles y previamente probadas, incluida la separación entre `SYS_CONFIG` global y `GLO_BRANCH_CONFIG` por `CONFIG_ID` y `BRANCH_ID`.
5. Verificar la existencia de `GLO_BRANCHES`, `SYS_CONFIG`, `SYS_USERS`, `SYS_AUDIT_LOGS` y `SYS_ERRORLOG`.

Cada fase debe poder ejecutarse nuevamente sin duplicar registros ni perder datos.

### 4. Sucursal principal

Crear o verificar en `GLO_BRANCHES` la sucursal principal de CRM Service mediante `BCH_CRM = 2` y `BCH_HQ = 1`. La instalación debe impedir crear una segunda HQ para el mismo CRM. No se deben eliminar físicamente sucursales ni vaciar `GLO_BRANCHES`; una sucursal se deshabilita mediante `BCH_DISABLED = 1` y luego solo admite `READ` y `LIST`. `BCH_ID` y `BCH_CRM` deben informarse explícitamente y `BCH_ID` debe ser único y no nulo.

### 5. Criptografía

Para cada sucursal:

- generar una clave AES-256 de 32 bytes con `random_bytes(32)`;
- generar un IV de 16 bytes con `random_bytes(16)`;
- guardar ambos valores en `SYS_CONFIG` como configuración global, sin `BRANCH_ID`;
- verificar que puedan ser recuperados y usados para cifrar y descifrar un valor de prueba sin conservar ese valor de prueba.

Durante la pantalla inicial de instalación se hará una excepción controlada: los valores generados se mostrarán temporalmente en campos HTML editables, indicando que son aleatorios y fueron generados en ese momento. El usuario podrá aceptarlos o reemplazarlos. También se podrá mostrar un comando de shell opcional para generar valores alternativos.

Comandos opcionales mostrados por el wizard:

```powershell
$aes = New-Object byte[] 32; [System.Security.Cryptography.RandomNumberGenerator]::Fill($aes); [Convert]::ToBase64String($aes)
$iv = New-Object byte[] 16; [System.Security.Cryptography.RandomNumberGenerator]::Fill($iv); [Convert]::ToBase64String($iv)
```

```bash
openssl rand -base64 32
openssl rand -base64 16
```

El resultado copiado por el usuario se vuelve a validar y normalizar en PHP antes de guardarlo.

Antes de guardar, PHP debe detectar y validar automáticamente formato hexadecimal o Base64, longitud binaria de 32 bytes para AES y 16 bytes para IV, y entropía mínima. Luego debe normalizar ambos valores y almacenarlos siempre en Base64. Después de guardar, los valores no volverán a mostrarse por las pantallas individuales ni aparecerán en logs, emails, errores o auditorías.

### 6. Usuario administrador inicial

Solicitar usuario, nombre, email y contraseña. En la aplicación nueva CRM Servicio Laravel la contraseña inicial se guarda mediante `password_hash()` con `PASSWORD_ARGON2ID` y se verifica con `password_verify()`. Los hashes preexistentes siguen siendo verificables. El código PHP legado conserva `PASSWORD_DEFAULT` hasta que su migración se autorice. El administrador inicial debe tener privilegios explícitos y alcance compatible con la operación de la sucursal principal.

La contraseña inicial debe cumplir la política de 12 a 128 caracteres, mayúscula, minúscula, número y carácter especial, sin datos identificables del usuario ni contraseñas comunes o comprometidas. La instalación debe verificar que el esquema disponga de una forma confiable de registrar la fecha del último cambio para aplicar la vigencia anual; si no existe, debe dejar la dependencia documentada y no inventar una fecha desde logs.

### Recuperación de administradores globales

- La instalación generará un conjunto independiente de 10 códigos aleatorios de recuperación para cada `GLOBAL_ADMIN`. Estos códigos son exclusivos de los administradores globales y se utilizan únicamente como mecanismo de emergencia.
- Los códigos se mostrarán una sola vez para custodia externa y se almacenarán únicamente como hashes.
- Cada código será de un solo uso. Al generar un conjunto nuevo se invalidará el conjunto anterior.
- La regeneración normal requerirá confirmación de ambos `GLOBAL_ADMIN`, reingreso de sus contraseñas y auditoría en `SYS_AUDIT_LOGS`.
- La recuperación deberá forzar una nueva contraseña, incrementar `SESSION_VERSION`, invalidar sesiones previas y conservar dos `GLOBAL_ADMIN` habilitados. Los usuarios comunes no reciben códigos: un `GLOBAL_ADMIN` o `BRANCH_ADMIN` autorizado les asigna una contraseña temporal que se guarda en `SYS_USERS` mediante hash y obliga al cambio siguiente.

### 7. SMTP

Solicitar un servidor SMTP principal y uno alternativo de alcance global:

- servidor principal;
- servidor alternativo;
- username;
- outgoing server;
- puerto predeterminado `465`;
- seguridad `SSL/TLS`;
- contraseña;
- email y nombre del remitente;
- destinatario de prueba.

Guardar la configuración SMTP global en `SYS_CONFIG`; guardar únicamente `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` en `GLO_BRANCH_CONFIG`. Cifrar ambas contraseñas con la clave y el IV globales. Enviar un email de prueba antes de marcar `MAIL_ENABLED = 1`.

La prueba debe intentar el servidor principal y aplicar el failover documentado si corresponde. Cada fallo se registra en `SYS_ERRORLOG`. PHP debe ofrecer un botón para repetir la prueba después de corregir los datos.

### 8. Configuración inicial de backup

Crear la configuración global `LAST_BACKUP_DATE` con contenido vacío, sin duplicarla por sucursal. Desde el 1 de marzo, el sistema recordará la limpieza anual pendiente en cada login administrativo, pero permitirá continuar usando el dashboard normalmente.

La política vigente reemplaza el bloqueo del dashboard: desde el 1 de marzo se recordará la limpieza anual pendiente en cada login administrativo, pero se permitirá continuar usando el sistema. Los backups y purgas serán globales, sin filtros de sucursal, y `GLOBAL_ADMIN` podrá ejecutarlos manualmente desde el menú. No existirá ejecución ni programación automática.

Durante la instalación se preguntará si puede crearse una base temporal para pruebas de restauración, su nombre y si usará credenciales iguales o diferentes. Las credenciales se guardarán cifradas en `SYS_CONFIG`.

### 9. Verificación posterior

Después de cada fase, PHP ejecutará una comprobación específica y mostrará un estado `OK` o `ERROR`. Como mínimo debe verificar:

- dependencias instaladas;
- conexión PDO;
- tablas requeridas;
- migraciones aplicadas;
- sucursal principal;
- clave e IV válidos sin mostrarlos;
- administrador creado;
- configuración SMTP completa;
- email de prueba;
- `LAST_BACKUP_DATE`;
- bloqueo del instalador.

La verificación debe ser idempotente y no modificar secretos durante una simple comprobación.

La implementación PHP heredada reutilizable está en `home/crm/legacy/src/libs/installer_verification.php`. `crm_installer_verify_all()` devuelve resultados estructurados y `crm_installer_results_html()` los renderiza escapados para la pantalla del instalador.

### 10. Cierre

Antes de finalizar:

- ejecutar verificaciones de lectura de configuración;
- probar login, sesión, CSRF, conexión a base y SMTP;
- guardar un resumen sin secretos;
- registrar la instalación exitosa;
- bloquear el instalador mediante una marca de instalación completa;
- impedir que el instalador vuelva a ejecutarse sin una operación administrativa explícita de mantenimiento.

## Fallo y recuperación

Si una fase falla, el instalador debe conservar el código de error y el request ID. No debe hacer `DROP DATABASE` ni eliminar datos automáticamente. Las transacciones se deben revertir cuando sea posible; las operaciones externas, como el envío de emails, deben marcarse para revisión manual.

## Datos prohibidos en pantalla o logs

Nunca mostrar ni registrar contraseñas, claves AES, IV, tokens CSRF, credenciales SMTP, cadenas completas de conexión, trazas SQL o rutas internas del servidor.
## Actualización de imagen corporativa 2026-10-28

La instalación debe solicitar el logo corporativo y la imagen de CRM Servicio, almacenándolos globalmente con `COMPANY_________LOGO` y `SERVICE________IMAGE`. Debe registrar `PALETTE_BLUE` como paleta inicial, las paletas aprobadas alternativas y `PALETTE_USER_CHANGE = 0`.

## Actualización aprobada 2026-10-30

El preempaquetado debe validar PHP `>= 8.3`, Laravel 13, Livewire 4, PHPMailer `^7.4`, PHPUnit 12 para desarrollo, `PDO`, `pdo_mysql`, `OpenSSL`, `JSON`, `mbstring`, `vendor/autoload.php`, las versiones exactas de `composer.lock` y los assets Vite compilados. Alpine.js no se carga dos veces. La directiva del 2026-12-18 sustituye el requisito previo `^6.9` debido a avisos de seguridad de PHPMailer 6.x.

La propuesta persistente para vencimiento de contraseñas es `SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL`, almacenada en UTC. Los valores existentes `NULL` fuerzan cambio tras verificar la contraseña actual; no se usan logs como fuente histórica.

## Estado aprobado de imagen corporativa 2026-10-30

El instalador solicitará los recursos visuales mediante los nombres `company_logo.png` y `service_image.jpg`. Validará formato, MIME, extensión, tamaño, dimensiones, relación de aspecto y contenido antes del reemplazo. Si la validación falla, conservará el recurso anterior y explicará el motivo.

Los fallbacks son `company_logo_seguro.jpg` y `service_image_seguro.jpg`. Durante la instalación puede reemplazar los recursos el instalador autenticado; después solo `GLOBAL_ADMIN`, con reautenticación y auditoría. No se comprobarán automáticamente las imágenes en cada inicio.

## Estado de dependencia 2026-11-04

El login, el RBAC, los usuarios, los grupos, los permisos y la selección de sucursal ya tienen una base Laravel aislada. El wizard de instalación todavía debe implementarse y no se debe inferir que las tablas existentes fueron migradas o verificadas por la aplicación.

## Actualización de decisiones de interfaz — 2026-11-12

- El instalador, login, logout y errores previos a una sesión válida utilizan una interfaz moderna independiente con nombre e imagen de CRM Servicio.
- La plantilla corporativa se reserva para fases posteriores con usuario autenticado, autorización efectiva y contexto válido.
- La ausencia de sucursales activas utiliza el mensaje `Error 0002, indique este error al administrador del sistema`.
- La selección de sucursal se realiza después del login y no se cambia dentro de la misma sesión.
