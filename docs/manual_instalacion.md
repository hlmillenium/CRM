# Manual de instalación de crm_service

> **Directiva vigente 2026-12-19:** Se entregan dos ZIP. El usuario descomprime el ZIP PHP autónomo del instalador; luego carga el ZIP de la aplicación y el instalador lo descomprime. El paso 1 muestra el directorio público relativo al DocumentRoot y su ruta física, solicita HOME físico, pide permisos temporales `o+w`, crea directorios y registra las ubicaciones en `<directorio público CRM>/.config/home_dir.php`. Pasos 2 y 3: `.env` y `.crypto`; paso 4: base de datos. Al cierre se aplica `o-w` en los directorios del CRM, salvo los necesarios para logs, sesiones, caché y almacenamiento. Esta es la secuencia acordada; las secciones históricas siguientes requieren alineación y no acreditan implementación.


> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Actualización 2026-12-09:** El código privado está en `home/crm/releases/0.0.2/installer/`; la entrada pública lo carga desde `home/crm/current/installer/`. La copia `current` y la release deben coincidir. Traslado en GitHub; pendiente de verificar en el servidor.

> **Antecedente 2026-11-30:** `home/public_html/crm/installer.php` ofrece diagnóstico preliminar de solo lectura (HTTP 200/503). Lógica privada en `home/crm/installer/`. No acredita conexión MariaDB ni instalación completa. Nivel Laravel y recuperación pendientes. version.json maestro se sincroniza con release; desarrollo.json privado nunca se distribuye.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente:** Este manual documenta el objetivo de instalación de `CRM Servicio`. El código actual implementa verificaciones parciales; la instalación completa, las migraciones y los cambios de esquema permanecen pendientes.

La base técnica Laravel fue preparada el 2026-10-27 en `src/laravel/`. Las dependencias PHP están instaladas y bloqueadas en `composer.lock`; Vite/npm están autorizados para generar assets preempaquetados, aunque su configuración y validación final siguen pendientes. El usuario final recibirá el paquete preempaquetado y no ejecutará comandos de Composer ni npm.

## Rutina de instalación

La instalación de CRM debe ejecutarse como un asistente controlado y en el orden indicado. No se debe saltar una fase porque cada etapa valida los requisitos de la siguiente.

### Ubicación pública del instalador

La ruta `home/crm/legacy/src/installer.php` describe el instalador PHP heredado y no el destino de la aplicación Laravel. La estructura local ubica el código y sus dependencias fuera de la raíz web, bajo `home/crm/legacy/` y `home/crm/releases/`, y reserva `home/public_html/crm/` para el front controller y los recursos HTTP de CRM. No copiar `home/crm/legacy/src/` completo a la raíz pública.

La URL se obtiene siempre desde `BASE_URL`:

- `https://www.computacion.com.ar/crm/installer.php` cuando `BASE_URL` es `https://www.computacion.com.ar/crm/`.
- `https://www.computacion.com.ar/sistema/crm/installer.php` cuando `BASE_URL` es `https://www.computacion.com.ar/sistema/crm/`.
- `https://www.computacion.com.ar/installer.php` cuando `BASE_URL` es `https://www.computacion.com.ar/`.

No se debe fijar el dominio, el subdirectorio ni `/src` en PHP, HTML, CSS o reglas de navegación. Internamente, `$_SESSION['BASE_URL']` se conserva sin barra final y las rutas se concatenan como `BASE_URL . '/installer.php'`.

### Primera ejecución: wizard

La primera ejecución abre un wizard HTML secuencial. Cada pantalla explica qué se configura, por qué es necesario y muestra ejemplos de los datos solicitados. El usuario no puede continuar si una dependencia previa no está completa.

Orden de bloques:

1. Prevuelo del entorno.
2. Dependencias PHP.
3. Base de datos y migraciones.
4. Sucursal principal.
5. Clave AES e IV, como una de las primeras pantallas funcionales.
6. Configuración general.
7. Usuario administrador.
8. Email SMTP principal y alternativo.
9. Backup global, backup de purga y prueba de restauración.
10. Pruebas finales y cierre.

Las claves de `SYS_CONFIG` se generan inmediatamente después de la sucursal principal y antes de configurar SMTP, privilegios o cualquier dato protegido, porque se necesitan para cifrar esos datos durante la misma instalación.

### Ejemplos visibles

Los campos deben mostrar ejemplos sin utilizar credenciales reales:

- Username SMTP: `usuario@empresa.com.ar`.
- Outgoing Server: `mail.computacion.com.ar`.
- SMTP Port: `465`.
- Zona horaria: `America/Argentina/Buenos_Aires`.
- Nombre de sucursal: `Casa Central`.

### Perfil regional de informes

Durante el bloque de configuración general, el instalador solicitará el perfil regional que definirá los formatos de fecha, hora y números utilizados por los informes. Se ofrecerán perfiles predefinidos como `es-ar`, `es-es` y `en-us`; el valor predeterminado será `es-ar`.

En la misma configuración, el instalador deberá solicitar la zona horaria predeterminada/global que utilizarán los informes, las auditorías y los nombres de archivos exportados cuando no corresponda una sucursal concreta. Esta zona horaria se guardará en la configuración general de CRM. Debe validarse como un identificador admitido por PHP antes de permitir continuar.

Cada sucursal deberá conservar su propia zona horaria en `GLO_BRANCHES`. Al crear o editar una sucursal, el instalador o la configuración deberá inicializar o validar ese valor utilizando la zona horaria predeterminada/global cuando corresponda. Los informes con `BRANCH_ID > 0` utilizarán la zona horaria almacenada en el registro de la sucursal; los informes con `BRANCH_ID = 0` utilizarán la zona horaria predeterminada/global.

Cada sucursal deberá conservar también su CRM en `GLO_BRANCHES.BCH_CRM`: `1` para `CRM Ventas` y `2` para `CRM Servicio`. Los proyectos se mantienen separados. En la vista global (`BRANCH_ID = 0`), el usuario deberá elegir el CRM antes de listar; la instalación y los informes no deben mezclar sucursales de CRM diferentes.

Al crear o editar una sucursal, el formulario deberá preguntar a qué proyecto pertenece mediante nombres visibles: `CRM Ventas` o `CRM Servicio`. El sistema guardará internamente `1` para `CRM Ventas` y `2` para `CRM Servicio`; el usuario no deberá ingresar el valor numérico manualmente.

El CRM de una sucursal podrá modificarse posteriormente desde una opción administrativa separada de la edición normal de la sucursal. La opción deberá advertir que mover la sucursal cambia el CRM asociado y su función dentro de la organización, y exigirá confirmación explícita antes de aplicar `BCH_CRM = 1` o `BCH_CRM = 2`. El cambio deberá actualizar el contexto utilizado por los informes y conservar la separación entre `CRM Ventas` y `CRM Servicio`.

El perfil seleccionado se aplicará globalmente a los informes. Después de completar la instalación, el perfil regional y la zona horaria podrán modificarse desde `CONFIGURACIÓN`. Ningún cambio afectará la sesión actual y comenzará a aplicarse desde el próximo inicio de sesión.

### Acceso posterior por menú

El wizard legado descrito en esta sección está en `home/crm/legacy/src/installer.php` y solo podrá ejecutarse una vez. Al finalizar, quedará bloqueado. El menú principal mostrará `Configuración` y sus fases estarán disponibles mediante submenús protegidos según el rol.

La abreviatura `ABML` significa **Alta, Baja, Modificación y Listados**. Se utiliza en las opciones de mantenimiento de entidades, por ejemplo `ABML Users`.

Desde ese menú se accederá individualmente a los bloques de entorno, dependencias, base de datos, sucursal, criptografía, administradores globales, configuración general, SMTP, backup, purga y verificación final. La opción `Administradores globales` debe crear y verificar exactamente dos cuentas `GLOBAL_ADMIN`, distintas entre sí. Cada bloque vuelve a validar sus dependencias y ofrece una verificación posterior sin borrar la configuración anterior automáticamente.

En `CONFIGURACIÓN > Sucursales` se dispondrá de la opción `Cambiar CRM de la sucursal`, exclusiva para `GLOBAL_ADMIN`. Esta opción será independiente de la edición normal de los datos de la sucursal.

En una instalación nueva todavía no existe un administrador global; por eso el bootstrap inicial debe estar protegido por un mecanismo temporal y controlado, que se bloqueará al crear el primer `GLOBAL_ADMIN` y completar la instalación.

### Bootstrap inicial de base de datos

Al ejecutar `home/crm/legacy/src/installer.php`, el primer formulario solicitará:

- MySQL Host. Ejemplo: `localhost`.
- MySQL Port. Ejemplo: `3306`.
- MySQL Username. Ejemplo: `crm_installer`.
- MySQL Password. Se solicita temporalmente y no se muestra nuevamente.
- Database Name. Ejemplo: `crm_empresa_2026`.

El instalador se conectará al servidor MySQL sin seleccionar la base y verificará mediante `INFORMATION_SCHEMA.SCHEMATA` si el nombre existe. Si ya existe, la instalación se detendrá sin modificarla. Si no existe, mostrará la confirmación para continuar y creará la base con PDO antes de aplicar el esquema. Después generará el contenido de `.htaccess` para que el usuario lo guarde con el punto inicial en el mismo directorio que `index.php`.

El nombre de la base no debe estar fijo en el código y puede ser diferente en cada instalación. La contraseña introducida en este bootstrap no se guardará en archivos, sesiones persistentes ni logs.

### 1. Prevuelo

Comprobar HTTPS, PHP, PDO MySQL, OpenSSL, JSON, mbstring, zona horaria `America/Argentina/Buenos_Aires`, permisos de directorios y variables de entorno de base de datos. Las credenciales se leen desde el entorno configurado por `.htaccess`; no se escriben en este manual.

### 2. Dependencias y base

Desde la raíz del proyecto, si PHPMailer aún no está instalado:

```bash
composer install --no-dev --optimize-autoloader
```

Luego pulsar `Volver a verificar` en el instalador. PHP debe comprobar que exista `vendor/autoload.php` y que pueda cargar `PHPMailer\PHPMailer\PHPMailer`. Si la validación falla, la pantalla debe mostrar la fase, el código, el diagnóstico seguro y la acción recomendada.

La verificación PHP reutiliza `home/crm/legacy/src/libs/installer_verification.php`. Cada resultado se muestra como `OK` o `ERROR`, con código, fase y acción recomendada. El botón `Volver a verificar` permite comprobar nuevamente el resultado después de corregirlo.

El esquema y las migraciones deben aplicarse desde PHP mediante PDO y consultas preparadas. `SYS_CONFIG` contiene configuración global y `GLO_BRANCH_CONFIG` contiene configuración por sucursal mediante `CONFIG_ID + BRANCH_ID`.

La instalación debe verificar también la integridad referencial del esquema. Todo `BRANCH_ID` persistido en tablas SYS o SERVICE debe corresponder a `GLO_BRANCHES.BRANCH_ID`. Además, `SERVICE_STK_STMO.STK_ID` debe corresponder a `SERVICE_STK_ITEMS.STK_ID`, y `SERVICE_SVC_PARTS.ORDER_ID` y `SERVICE_SVC_TEXTS.ORDER_ID` deben corresponder a `SERVICE_SVC_ORDERS.ORDER_ID`. Antes de crear cada relación se deben comprobar tipos compatibles, índices y ausencia de registros huérfanos. `BRANCH_ID = 0` solo se utiliza en sesión para la vista consolidada.

El esquema vigente no contiene un campo administrativo legado separado. Antes de cualquier ampliación o corrección del esquema se debe verificar que todos los usuarios tengan `SYS_USERS.ROLE`, asignaciones activas en `SYS_USER_GROUPS` y permisos válidos en `SYS_GROUP_PERMISSIONS`, además de obtener la autorización SQL correspondiente.

### 3. Sucursal, cifrado y administradores centrales

Crear o verificar la sucursal principal de CRM Service en `GLO_BRANCHES` mediante `BCH_CRM = 2` y `BCH_HQ = 1`. No se permitirá una segunda HQ para el mismo CRM ni la eliminación física de sucursales. Las sucursales se deshabilitarán con `BCH_DISABLED = 1`; una sucursal deshabilitada solo admitirá consultas y listados. `BCH_ID` será obligatorio y único. Luego generar la clave AES-256 y el IV globales. En esta pantalla inicial, los valores se mostrarán temporalmente en campos editables con la leyenda `Generado aleatoriamente en este momento`. El usuario podrá aceptarlos o reemplazarlos por valores válidos en formato hexadecimal o Base64. PHP detectará automáticamente el formato, validará 32 bytes para AES y 16 bytes para IV, normalizará ambos valores a Base64 y rechazará valores inválidos.

El wizard también mostrará comandos opcionales para generar valores externamente:

PowerShell:

```powershell
$aes = New-Object byte[] 32; [System.Security.Cryptography.RandomNumberGenerator]::Fill($aes); [Convert]::ToBase64String($aes)
$iv = New-Object byte[] 16; [System.Security.Cryptography.RandomNumberGenerator]::Fill($iv); [Convert]::ToBase64String($iv)
```

Bash/Linux:

```bash
openssl rand -base64 32
openssl rand -base64 16
```

Los resultados copiados se vuelven a validar antes de guardarse.

Después de guardar la configuración criptográfica, los valores no se vuelven a mostrar. No se registran en logs ni mensajes de error. Luego crear exactamente dos usuarios con identificadores distintos, sin utilizar `ADMIN`, `ADM` ni variantes genéricas, y sin utilizar el nombre propio del instalador.

El rol se guarda en `SYS_USERS.ROLE` y las acciones se asignan mediante `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`:

```json
{
  "ROLE": "GLOBAL_ADMIN",
  "SCOPE": "GLOBAL",
  "BRANCH_IDS": [],
  "TABLES": {"*": ["*"]}
}
```

Las contraseñas se almacenan mediante `password_hash()`. El sistema reconocerá el rol global únicamente cuando el JSON contenga `ROLE = GLOBAL_ADMIN` y `SCOPE = GLOBAL`.

## Seguridad inicial de usuarios y recuperación

Durante la instalación, `SYS_USERS.USER_DISABLED` se inicializa en `'0'`, `SYS_USERS.SESSION_VERSION` en `1` y `SYS_USERS.REQUIERES_PSW_CHANGE` en `'0'`. Deben permanecer al menos dos `GLOBAL_ADMIN` habilitados en todo momento.

La instalación generará un conjunto de 10 códigos de recuperación de emergencia. Los códigos se mostrarán una sola vez, se custodiarán fuera del servidor y se almacenarán únicamente como hashes. Cada código será de un solo uso y un conjunto nuevo invalidará el anterior. La regeneración normal requerirá confirmación de ambos `GLOBAL_ADMIN`.

Las contraseñas nuevas y temporales deberán cumplir el criterio estricto de seguridad definido por CRM. Una contraseña temporal asignada por un administrador se almacenará únicamente como hash y activará `REQUIERES_PSW_CHANGE = '1'`.

## Identificador de acceso

El wizard solicitará un `LOGIN_ID` separado del identificador interno `USERS_ID`. `LOGIN_ID` será único globalmente, tendrá entre 8 y 32 caracteres alfanuméricos y no podrá utilizar nombres genéricos como `ADMIN` o `ADM`.

Ejemplo válido:

```text
USERS_ID: 17
LOGIN_ID: jperez83x
```

El acceso a varias sucursales se resolverá mediante `SYS_USER_BRANCHES`, no creando un login duplicado por sucursal.

### Migración de sucursales de usuarios

Antes de eliminar `USER_BRANCHS`, el instalador o una herramienta PHP de mantenimiento debe tomar la sucursal principal de `BRANCH_ID` y las adicionales de `USER_BRANCHS`, validarlas contra `GLO_BRANCHES`, unirlas sin duplicados y guardarlas en `SYS_USER_BRANCHES`.

La herramienta debe generar un informe HTML con usuarios migrados, valores inválidos y sucursales inexistentes. No se debe eliminar `USER_BRANCHS` si algún usuario no pudo migrarse o si la verificación de accesos no fue satisfactoria.

## Roles iniciales y sucursal de login

El wizard debe permitir configurar `SYS_USERS.ROLE` y las asignaciones de grupos/permisos para los roles `GLOBAL_ADMIN`, `BRANCH_ADMIN`, `GLOBAL_USER`, `BRANCH_USER`, `GENERAL_MANAGER`, `BRANCH_MANAGER`, `BRANCH_SUPERVISOR` (General), `BRANCH_SUPERVISOR_CASH` (Cajas), `BACKUP_OPERATOR`, `BRANCH_CASHIER_MANAGER` y `BRANCH_CASHIER`.

Los permisos concretos se declaran por tabla y acción. En el login, los usuarios con más de una sucursal autorizada deben elegir la sucursal operativa. La selección se valida y se guarda en `$_SESSION['BRANCH_ID']`.

Después del login, todos los usuarios seleccionan la sucursal operativa. Si solo tienen una autorizada, se selecciona automáticamente. En el login actual de CRM Servicio solo se muestran sucursales activas con `BCH_CRM = 2`. Los usuarios globales disponen como primera opción de `Información Consolidada de CRM Servicio`, representada en sesión por `BRANCH_ID = 0`, además de las sucursales activas de ese mismo CRM. En esa vista se permiten listados y modificaciones desde los menús correspondientes, pero no altas, eliminaciones ni deshabilitaciones. Para cambiar la sucursal o la vista consolidada se debe cerrar sesión e iniciar sesión nuevamente.

Después de guardar la configuración criptográfica, los valores no se vuelven a mostrar. No se registran en logs ni mensajes de error. Luego crear el administrador inicial con una contraseña protegida mediante `password_hash()`.

### 4. SMTP y prueba

Configurar servidor principal y alternativo, permitiendo que el administrador elija puerto y seguridad. Los valores predeterminados son `465` y `SSL/TLS`. Guardar sus contraseñas cifradas y ejecutar el email de prueba. Si falla el principal, se registra `MAIL-SMTP-003`, se registra el cambio con `MAIL-SMTP-004` y se prueba el alternativo. Si ambos fallan, se registra `MAIL-SMTP-005` y la instalación no debe marcar el correo como habilitado.

Durante la instalación se preguntará si puede crearse una base temporal para una restauración de prueba, su nombre y si utilizará credenciales iguales o diferentes. Las credenciales de prueba se almacenarán cifradas en `SYS_CONFIG` y nunca se mostrarán ni registrarán.

### 5. Verificación posterior y cierre

Después de cada fase, el instalador debe permitir volver a verificar sin repetir ni duplicar operaciones. Verificar login, sesión, CSRF, sucursal, cifrado, SMTP y `SYS_ERRORLOG`. Registrar el resultado sin secretos y bloquear el instalador después de una instalación exitosa.

Los errores se muestran en HTML con código, fase, descripción segura, acción recomendada y botón de reintento. Nunca se muestran contraseñas, claves, IV, tokens, SQL ni rutas internas.

## Configuración de backups y purgas

1. Aplicar las migraciones de `database/migrations/` sobre la base `c8220_crm`.
2. Verificar que exista la configuración global `SYS_CONFIG.CONFIG_ID = 'LAST_BACKUP_DATE'`, sin duplicarla por sucursal.
3. Confirmar que PHP tenga PDO MySQL y la zona horaria configurada correctamente.
4. Configurar el directorio privado `archivos_crm` y verificar desde PHP que puede crear, leer, escribir y eliminar un archivo de prueba.
5. Preguntar si existe un proxy inverso y, si corresponde, registrar sus IP o rangos confiables.
6. Configurar el backup global completo y el backup de purga. No se aceptarán filtros de sucursal.
7. Verificar el backup de purga antes de cualquier eliminación y conservarlo cinco días.

## Proxy inverso y HTTPS

CRM puede instalarse directamente detrás de HTTPS o detrás de un proxy inverso.

### HTTPS directo (opción de topología, no verificada)

Solo si el administrador confirma que el servidor termina HTTPS directamente, se debe seleccionar No utiliza proxy inverso. La topología del hosting actual no está verificada; no asumir HTTPS directo, proxy, dominio ni subdirectorio.

En este modo no se deben configurar encabezados `X-Forwarded-*`. La aplicación los ignorará para evitar que un cliente pueda falsificar el host, el protocolo o la IP de origen.

### Instalación detrás de un proxy

Si existe Cloudflare, Nginx, un balanceador u otro proxy delante del servidor, se debe seleccionar **Utiliza proxy inverso** e informar:

- tipo de proxy;
- direcciones IP o rangos confiables desde los que el proxy se conecta con CRM;
- confirmación de que el proxy conserva el host público, el puerto, HTTPS y el subdirectorio de instalación.

CRM solo aceptará `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For` cuando la conexión provenga de una IP o rango declarado como confiable. Los encabezados enviados por cualquier otra dirección serán ignorados.

### Verificación requerida

Después de configurar el acceso, se debe comprobar el login, la cookie de sesión segura, la URL base, los enlaces internos, las hojas de estilo, las imágenes y las redirecciones. Si el navegador muestra `http` en lugar de `https`, la URL contiene un dominio incorrecto o la sesión no se conserva, se debe revisar la configuración del proxy y volver a verificarla. No se deben solucionar estos problemas fijando el dominio o el subdirectorio directamente en el código.

La confirmación del sistema representa el resultado exitoso del proceso de backup. La ejecución física de la copia debe estar integrada o completarse antes de pulsar el botón. Todo error se registra en `SYS_ERRORLOG`.

Durante la instalación se solicitará la cantidad de días de retención para los backups. El valor predeterminado será 5 días y se aplicará tanto al `GLOBAL_BACKUP` como al `PURGE_BACKUP`. Si no se configura durante la instalación, se solicitará desde `CONFIGURACIÓN` antes de habilitar la generación de backups.

También se solicitará el tamaño máximo por parte para prevenir `timeout` de PHP. El valor predeterminado será `256 MiB`; se permitirá configurar entre `64 MiB` y `512 MiB` en hosting compartido y hasta `1 GiB` en servidores dedicados. El instalador deberá validar que exista espacio suficiente y que el proceso pueda reanudarse.

La instalación solicitará también la clave de cifrado de `GLOBAL_BACKUP`. Sus archivos, incluidos `.htaccess` y secretos necesarios para la recuperación, se cifrarán. `PURGE_BACKUP` será la excepción y podrá permanecer en SQL plano sin cifrado. La clave podrá cambiarse posteriormente y se almacenará cifrada en `SYS_CONFIG`. Para recuperación catastrófica se implementarán tres mecanismos simultáneos: ingreso manual de la clave por `GLOBAL_ADMIN`, copia externa bajo custodia de `GLOBAL_ADMIN` y protección de la clave almacenada mediante una clave maestra independiente. La clave maestra no debe conservarse únicamente en el equipo respaldado ni dentro del mismo backup.

Durante la instalación también se definirán los días laborables. Esa configuración se utilizará para comprobar, al iniciar sesión, si falta el `GLOBAL_BACKUP` correspondiente al último día laborable anterior.

## Configuración SMTP

Antes de habilitar los envíos, instalar las dependencias PHP desde la raíz del proyecto:

```bash
composer install --no-dev --optimize-autoloader
```

Durante la instalación se deben configurar dos servidores SMTP globales: uno principal y uno alternativo. Para cada servidor, el instalador solicitará:

- Username. Ejemplo: `usuario@empresa.com.ar`.
- Outgoing Server. Ejemplo: `mail.computacion.com.ar`.
- SMTP Port. Valor predeterminado: `465`.
- Seguridad cifrada: `SSL/TLS`.
- Contraseña SMTP.

Las credenciales se guardarán en `SYS_CONFIG` sin `BRANCH_ID`. Las contraseñas deben cifrarse con la clave y el IV globales. `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME` se guardarán en `GLO_BRANCH_CONFIG` por sucursal y nunca aparecerán completos en pantalla, logs ni mensajes de error.

La política de uso del servidor alternativo cuando falle el principal debe definirse antes de implementar el envío de notificaciones.

## Estado técnico 2026-11-04

El instalador descrito en este manual aún no está implementado como wizard Laravel funcional. La autenticación y administración de identidad existentes deben considerarse dependencias parciales, no evidencia de instalación completa. Antes de probar el instalador se requiere una copia de desarrollo, verificación de esquema y autorización separada para cualquier cambio SQL.
## Recursos visuales y paleta inicial 2026-10-28

## Actualización aprobada 2026-10-30

El pre-vuelo debe validar PHP `>= 8.3`, Laravel 13, Livewire 4, PHPMailer `^7.4`, PHPUnit 12 para desarrollo, `PDO`, `pdo_mysql`, `OpenSSL`, `JSON`, `mbstring`, `vendor/autoload.php`, las versiones exactas de `composer.lock` y los assets Vite compilados. Alpine.js no debe cargarse dos veces. La directiva del 2026-12-18 sustituye el requisito previo `^6.9` debido a avisos de seguridad de PHPMailer 6.x.

La fecha de cambio de contraseña se propone como `SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL`, almacenada en UTC. Los valores `NULL` existentes exigirán cambio tras verificar la contraseña actual; no se inferirá una fecha desde logs.

Las claves foráneas utilizarán `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, o `NO ACTION` equivalente, sin `CASCADE` ni `SET NULL`. Las verificaciones preparatorias están en `database/cambios7.sql`.

El instalador solicitará el logo corporativo y la imagen del servicio, validará su contenido y los guardará en `SYS_CONFIG`. La paleta inicial será `PALETTE_BLUE`, junto con las paletas alternativas aprobadas, incluida `PALETTE_HIGH_CONTRAST` basada en la variante visual seleccionada de `temp/alto6.html`. `PALETTE_USER_CHANGE` se inicializará en `0` y solo `GLOBAL_ADMIN` podrá cambiarlo. Cuando se habilite la preferencia individual, se utilizará `SYS_USERS.PALETTE_ACTIVE`.

## Actualización de instalación — 2026-11-12

- Login, logout, errores y ausencia de sucursales activas usarán una interfaz moderna independiente con nombre e imagen de CRM Servicio.
- La plantilla corporativa se habilita únicamente después de autenticación y contexto válido.
- La tabla `SYS_DISABLED_BEHAVIOR` debe verificarse en la base de desarrollo sin inferir que ya existe integración funcional.

## Ubicaciones físicas históricas — 2026-11-18

Al 2026-11-18, Laravel se encontraba en `home/crm/releases/0.0.1/`; `.env`, `.env_prod` y almacenamiento estaban en `home/crm/shared/`. La raíz HTTP era `home/public_html/` y la entrada de CRM `home/public_html/crm/`; no se configuraba redirección desde `/`. El PHP heredado se conservaba en `home/crm/legacy/src/`. `home/crm/current` aún no existía en el checkout Windows.

## Requisito del servidor web para CRM bajo `/crm/` — 2026-11-18

- El servidor web objetivo para el despliegue se define como Apache o LiteSpeed.
- El contenido público de CRM se ubicará dentro de `home/public_html/crm/`; `home/public_html/` puede alojar otros sitios o aplicaciones y no se agregará una redirección automática desde `/` hacia `/crm/`.
- Apache/LiteSpeed deberá ejecutar PHP y resolver las rutas de Laravel bajo la subcarpeta `/crm/`. Se verificará si el hosting permite y requiere reglas `.htaccess` para enviar las rutas no físicas al front controller de CRM.
- Esta decisión define el requisito de despliegue, pero no confirma la configuración del hosting actual; DocumentRoot, reglas de reescritura, permisos y soporte de symlink siguen pendientes de verificación.


## Estado local verificado — 2026-11-24

El release activo es `home/crm/releases/0.0.2/`, enlazado localmente desde `home/crm/current/`. Laravel publica assets desde `home/public_html/crm/`. El symlink de producción, DocumentRoot, reglas de reescritura y permisos aún requieren verificación en el hosting.
