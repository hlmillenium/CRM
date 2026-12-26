# Manual de mantenimiento de crm_service

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente:** El mantenimiento descrito corresponde a `CRM Servicio`. Los backups y purgas son globales por diseño, pero sus flujos completos aún requieren implementación y validación; no se ejecutan desde esta tarea.

## Estado técnico 2026-10-27

La aplicación Laravel aislada arranca y sus rutas base fueron verificadas. El flujo inicial de autenticación, usuarios, grupos, permisos, sucursal y auditoría básica está documentado como base de desarrollo, pero todavía no debe conectarse a producción: faltan las pruebas contra una copia de desarrollo, la pantalla de acceso final, sesiones de base de datos, auditoría integral, manejo de errores Laravel, instalador y backups.

## Propósito

Este manual documentará la resolución de errores mostrados al usuario mediante códigos como `CFG-PRIV-001`, `CFG-KEY-001` y `BRN-001`.

## Procedimiento general

1. Solicitar al usuario el código exacto mostrado en pantalla.
2. Buscar el código en `SYS_ERRORLOG`.
3. Revisar `ER_MESSAGE`, `ER_INFO`, `ER_DT`, `ER_USER`, `ER_TABLE` y `ER_REQUEST_ID`.
4. Corregir la configuración desde otra sesión administrativa si la sesión afectada no puede continuar.
5. Probar nuevamente la operación.
6. Marcar el registro como resuelto, guardando `ER_RESOLVED_DT` y `ER_RESOLVED_BY`.

## Reglas de seguridad

Nunca solicitar ni publicar contraseñas, claves AES, IV, tokens, contraseñas SMTP ni consultas SQL con datos sensibles.

## Integridad referencial de la base

Las tablas de sistema y servicio utilizan `BRANCH_ID` para identificar la sucursal real. Ese valor debe existir en `GLO_BRANCHES.BRANCH_ID`; no se debe insertar `BRANCH_ID = 0` en tablas con clave foránea, porque `0` representa únicamente la vista consolidada de la sesión.

La sucursal principal de `CRM Servicio` se identifica por `BCH_CRM = 2` y `BCH_HQ = 1`; no debe inferirse por `BRANCH_ID = 1`. No se permite la eliminación física de sucursales: se deben marcar con `BCH_DISABLED = 1` y una sucursal deshabilitada solo admite consultas y listados. `BCH_ID` es obligatorio y único.

Las relaciones de entidades que deben conservarse son:

- `SERVICE_STK_STMO.STK_ID` con `SERVICE_STK_ITEMS.STK_ID`;
- `SERVICE_SVC_PARTS.ORDER_ID` con `SERVICE_SVC_ORDERS.ORDER_ID`;
- `SERVICE_SVC_TEXTS.ORDER_ID` con `SERVICE_SVC_ORDERS.ORDER_ID`.

Ante un error `errno: 150` de MariaDB, comprobar primero el tipo, tamaño y signo de ambas columnas, los índices, el motor InnoDB y la existencia de registros huérfanos. No desactivar `FOREIGN_KEY_CHECKS` para ocultar el problema. No deben existir dos claves foráneas para la misma relación.

## Resolución de problemas

La opción `Resolución de problemas` se encuentra en `CONFIGURACIÓN`. La administración de usuarios se encuentra en `CONFIGURACIÓN > ABML Users`. ABML significa **Alta, Baja, Modificación y Listados**. Los administradores verán los errores pendientes según su rol y alcance.

## Errores aún no definidos

Los códigos concretos se agregarán aquí junto con causa, impacto, pasos de corrección y prueba de verificación durante la implementación.

## Backups globales y limpieza anual

Desde el 1 de marzo, la limpieza anual queda pendiente y se recuerda en cada login administrativo, pero el sistema continúa funcionando. Los backups y purgas son globales y no se filtran por sucursal. `GLOBAL_ADMIN` puede ejecutar manualmente ambos tipos desde el menú; `BACKUP_OPERATOR` es global, omite la selección de sucursal y solo puede ejecutar manualmente el `Backup Global Completo` de toda la base. Su interfaz no mostrará ningún otro menú u opción. La restricción también debe validarse en el servidor para impedir acceso directo por URL.

La recuperación completa desde cero en otro equipo nuevo se dividirá en dos conjuntos separados: `Conjunto 1 - Datos`, que contiene la base de datos completa con estructura, datos, índices, claves, vistas, procedimientos almacenados, funciones y triggers; y `Conjunto 2 - Código`, que contiene código fuente, `vendor`, configuraciones y recursos necesarios. Una única operación `GLOBAL_BACKUP` generará ambos conjuntos cifrados. La recuperación permitirá elegir Datos, Código o ambos. `PURGE_BACKUP` será la excepción y podrá conservarse en SQL plano sin cifrado. Cada conjunto debe conservarse con sus restricciones independientes e instrucciones de restauración sin exponer secretos.

`GLOBAL_ADMIN` y `BACKUP_OPERATOR` pueden generar y descargar ambos conjuntos. Esta autorización no concede automáticamente permisos para restaurarlos o eliminarlos.

`GLOBAL_ADMIN` puede restaurar o instalar el conjunto de Datos, el conjunto de Código o ambos en otro equipo, y puede eliminar ambos conjuntos. `BACKUP_OPERATOR` no puede restaurar, instalar ni eliminar conjuntos.

La opción `Descargar Backup global` (`GLOBAL_BACKUP_DOWNLOAD`) se encuentra en `CONFIGURACIÓN` y solo es visible para `GLOBAL_ADMIN` y `BACKUP_OPERATOR`. La descarga de `GLOBAL_BACKUP` se realiza directamente por partes desde una pantalla protegida, usando HTTPS y validación de permisos en cada solicitud. No se exponen enlaces públicos.

La opción `Descargar Backup de purga` (`PURGE_BACKUP_DOWNLOAD`) se encuentra en `CONFIGURACIÓN` y solo es visible para `GLOBAL_ADMIN`. La descarga se realiza desde una pantalla protegida, usando HTTPS y validación de permisos en cada solicitud.

Todos los archivos de `GLOBAL_BACKUP` estarán cifrados, incluidos `.htaccess` y los secretos necesarios para una recuperación catastrófica. `PURGE_BACKUP` será la excepción y podrá conservarse en SQL plano sin cifrado. La clave de `GLOBAL_BACKUP` se solicitará durante la instalación, podrá cambiarse y se guardará cifrada en `SYS_CONFIG`. La recuperación utilizará tres mecanismos: ingreso manual de la clave, copia externa bajo custodia de `GLOBAL_ADMIN` y protección adicional mediante una clave maestra independiente. La clave maestra debe conservarse fuera del servidor y fuera del backup.

La purga cubre las tablas críticas definidas en la política activa. Antes de eliminar, se genera un backup SQL plano en `archivos_crm`, se verifica y se solicita confirmación. La transacción sigue: iniciar, exportar, verificar, eliminar y confirmar. Ante un fallo se revierte con rollback, no se eliminan datos y se registra en `SYS_ERRORLOG`. Cada rollback debe registrarse después de completarse, mediante una transacción o conexión independiente si la transacción original quedó revertida, y notificarse al usuario con HTML seguro. El administrador puede reintentar o cancelar y dejar pendiente. El archivo se elimina automáticamente cuando supera el período de retención configurado.

La retención predeterminada es de 5 días para todos los backups. La cantidad de días puede configurarse desde `CONFIGURACIÓN`; los archivos vencidos se eliminarán automáticamente y la operación quedará registrada en `SYS_ERRORLOG`.

El `GLOBAL_BACKUP` debe ejecutarse diariamente de forma manual desde el menú por `GLOBAL_ADMIN` o `BACKUP_OPERATOR`. CRM no ejecutará ni programará este backup automáticamente.

Para prevenir `timeout` de PHP, los backups grandes se generarán por streaming y se dividirán en partes de una misma operación lógica. El tamaño predeterminado será `256 MiB` por parte, configurable entre `64 MiB` y `512 MiB` en hosting compartido o hasta `1 GiB` en servidores dedicados. Cada parte se cifrará, tendrá su checksum y podrá verificarse o reanudarse sin repetir todo el backup.

Al ingresar un administrador global, un administrador no global o cualquier tipo de gerente, CRM consultará los días laborables definidos durante la instalación y verificará si existe el `GLOBAL_BACKUP` del último día laborable anterior. `LAST_BACKUP_DATE` es una configuración global y la consulta no debe filtrarse por sucursal. Si falta, mostrará un aviso informativo y permitirá continuar sin bloquear el sistema.

El sistema preguntará al usuario si está informado y registrará en `SYS_ERRORLOG` el suceso y únicamente una de estas respuestas:

- `CONTINUAMOS SIN AVISAR`.
- `YA SOLUCIONADO`.

## Fallos de envío SMTP

CRM intenta primero el servidor SMTP principal. Si falla, registra `MAIL-SMTP-003` en `SYS_ERRORLOG`, conserva la información técnica segura y cambia al servidor alternativo. Si el segundo servidor funciona, el email se envía y el cambio queda auditado.

Si ambos servidores fallan, se registra `MAIL-SMTP-005` y se muestra al usuario un aviso indicando que el email no pudo enviarse. El administrador debe revisar ambos registros usando el `ER_REQUEST_ID` común, comprobar la conectividad, host, puerto `465`, seguridad SSL/TLS y estado de las credenciales sin exponerlas.

No deben registrarse contraseñas, claves, tokens, contenido de emails ni trazas sin sanitizar.

## Fallos durante la instalación

El instalador debe detenerse con un código y un `request ID` cuando una fase no pueda completarse. Revisar primero la fase indicada: entorno, base de datos, sucursal, cifrado, usuario, SMTP o cierre. No borrar la base ni repetir migraciones manualmente sin verificar antes el estado de cada tabla.

### Mantenimiento de rutas y configuración del instalador — 2026-12-25

- El mapa único es `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`): `home` privado, `config_dir`, `storage_dir`, `routes.public_root`, `routes.public_url_path`, `releases` y `active_release`. Debe ser regular, sin enlace simbólico y `0600`; el acceso directo debe responder 404 y `.config/` debe estar denegado por el servidor. No contiene secretos.
- Si instalador1 informa que `<raíz pública>` no está contenida en `DOCUMENT_ROOT`, corregir la ubicación del archivo único `instalador.php` o la configuración del hosting; no editar el mapa a mano ni inventar `routes.public_url_path`.
- Si instalador2 informa `FALTA`/`NO VÁLIDO` en `home_dir.php`, `.env` o `.crypto`, verificar la ruta exacta mostrada en pantalla. Los archivos `home_dir.php` de formato anterior o incompletos no se completan por inferencia ni se sobrescriben automáticamente.
- La entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni `REQUEST_URI`/`SCRIPT_NAME`; lee el mapa `CRM_INSTALL_HOME_V2` y valida `routes.public_root`. El despliegue versionado no depende de `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar los archivos internos; las entradas y recursos públicos de CRM bajo `releases/<versión>/` se rigen por su contrato público. **Estado actual (2026-12-26):** `WWW/instalador2/releases/0.0.2/` implementa localmente la lectura/validación del mapa `V2` y el diagnóstico/seguridad por mapa; el bloqueo HTTP de archivos internos, el empaquetado alineado y la verificación en hosting están pendientes.
- Instalador1 se compila con `scripts/compilar_instalador1.php <archivo_salida>`: toma la versión de `version.json`, exige que exista `WWW/instalador2/releases/<versión>/installer.php` y sustituye `CRM_INSTALL1_VERSION` en `WWW/instalador1/instalador.php`. El enlace final se construye con `routes.public_url_path` confirmado y esa versión: `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`.
- Laravel debe cargar `config_dir/.env`, `storage_dir` y el public path de la release mediante las constantes del mapa (`CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`). Si existe `bootstrap/cache/config.php`, Laravel no relee `.env`: limpiar y regenerar la caché tras cambiar `.env`, rutas o storage. Verificar que `storage_dir` contenga `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles.
- Un fallo de lectura de `.env`, `.crypto` o del mapa no autoriza regenerar claves ni sobrescribir archivos existentes. El paso de base de datos y `db_reviewed.json` fueron retirados de instalador1; la ayuda de creación manual se trasladará a instalador2 (pendiente de definición).

Durante el bootstrap, si `INFORMATION_SCHEMA.SCHEMATA` informa que la base indicada ya existe, el comportamiento correcto es detener la instalación. No se debe eliminar, vaciar ni reutilizar automáticamente una base existente.

El esquema vigente no contiene un campo administrativo legado separado. La autorización debe validarse exclusivamente desde `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; antes de cualquier cambio de esquema se debe verificar la estructura real y obtener la autorización SQL correspondiente.

## Mantenimiento de roles y sucursales

Los cambios de rol deben realizarse mediante los registros normalizados de `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. No se deben crear permisos implícitos fuera de esos registros. Después de cambiar el rol, grupos, permisos o sucursales, invalidar las sesiones activas afectadas antes de permitir nuevas operaciones.

Los cambios de `LOGIN_ID` deben comprobar unicidad global, registrar la modificación y conservar el identificador anterior durante el período de auditoría. No se debe modificar `USERS_ID` para resolver cambios de nombre de acceso.

## Migración de `USER_BRANCHS`

La migración debe ejecutarse desde PHP para trasladar `USER_BRANCHS` a `SYS_USER_BRANCHES`. Se debe conservar `BRANCH_ID` como sucursal principal, validar todas las sucursales contra `GLO_BRANCHES` y generar un informe de resultado. El campo solo podrá eliminarse después de comprobar que cada usuario conserva sus accesos.

Si la instalación quedó incompleta, corregir la causa y reanudar la fase idempotente correspondiente. Si falló una operación SMTP externa, revisar `SYS_ERRORLOG`; una transacción de base revertida no revierte un email ya enviado.

## Usuarios, sesiones y recuperación administrativa

Los usuarios se deshabilitan con `SYS_USERS.USER_DISABLED` y no se eliminan. Un usuario deshabilitado no puede iniciar sesión. Antes de confirmar la deshabilitación de una cuenta con sesión activa, CRM muestra una advertencia roja y permite al administrador cancelar o continuar. No se permite deshabilitar la propia cuenta.

CRM debe conservar al menos dos `GLOBAL_ADMIN` habilitados con permisos globales activos. La validación se aplica también a cambios de contraseña, grupos, permisos, rol, alcance y estado.

Los cambios de seguridad incrementan `SESSION_VERSION` mediante SQL atómico. Una discrepancia entre la versión de la sesión y la versión de `SYS_USERS` invalida la sesión y muestra un mensaje seguro solicitando un nuevo login. El reinicio preventivo al 90% del máximo se realiza transparentemente durante el login.

Cuando un administrador cambia la contraseña de otro usuario, se genera una contraseña temporal validada, se guarda solo su hash y se activa `REQUIERES_PSW_CHANGE = '1'`. El usuario debe elegir una contraseña distinta en su próximo login.

La recuperación de emergencia utiliza 10 códigos de un solo uso almacenados como hashes. La generación normal de un nuevo conjunto requiere la confirmación de ambos `GLOBAL_ADMIN`; al crear el conjunto nuevo se invalida el anterior.

## Rechazo de egresos por stock insuficiente

Si un egreso supera el stock disponible y `STK_NEGATIVE_ENABLED` no es `'1'`, la operación se revierte sin insertar movimiento ni modificar el saldo. CRM muestra en HTML el stock disponible, la cantidad solicitada y `VALIDATION-STOCK-001`. Este caso se audita exclusivamente en `SYS_AUDIT_LOGS`, no en `SYS_ERRORLOG`.

## Limpieza anual

La limpieza se ejecuta desde `Configuración` durante marzo. El sistema debe mostrar el período afectado, generar el respaldo previo, solicitar confirmación y registrar el año ejecutado para impedir duplicados. Todos los errores de autorización, exportación, verificación, eliminación, rollback o commit se registran en `SYS_ERRORLOG`.

Si una sucursal seleccionada es deshabilitada durante una sesión, CRM informa la situación en HTML, registra el evento, bloquea las operaciones y cierra la sesión de forma segura.

## Revisión posterior de comandos externos

El único comando externo previsto es `composer install --no-dev --optimize-autoloader`. Después de ejecutarlo, no se debe asumir que fue exitoso: abrir nuevamente el instalador y ejecutar `Volver a verificar`. PHP debe comprobar el autoloader y la clase PHPMailer. Si falla, usar el código y la acción mostrados en HTML, sin registrar la salida completa del comando si contiene rutas o información sensible.
## Mantenimiento de paletas 2026-10-28

## Actualización aprobada 2026-10-30

El mantenimiento debe verificar `PASSWORD_CHANGED_AT`, las acciones referenciales `ON DELETE RESTRICT` / `ON UPDATE RESTRICT`, y la presencia de PHPMailer y assets Vite en el paquete. Las correcciones de esquema se preparan en `database/cambios7.sql` pero no se ejecutan sin autorización SQL.

Las paletas y recursos visuales son configuración global y deben incluirse en backups y restauraciones. El cambio de política de usuario se realiza mediante `PALETTE_USER_CHANGE`; el valor inicial `0` impide cambios de paleta por usuarios comunes.

## Índices y borradores Laravel

Las propuestas de índices de autenticación, sucursales y recuperación deben revisarse contra una copia de desarrollo antes de cualquier aplicación. Se debe comprobar la existencia de índices equivalentes, el orden de columnas y la collation case-insensitive de `LOGIN_ID`. No se debe usar `IF NOT EXISTS` como sustituto de la comparación del esquema. Toda creación debe registrar el nombre del índice y su reversión condicionada.

`SYS_SESSIONS` conserva únicamente el estado técnico del driver de sesión. `SYS_DRAFTS` conserva formularios o tareas incompletas como JSON validado; `DRAFT_VERSION` controla concurrencia optimista, `BRANCH_ID = 0` nunca se persiste y `BRANCH_ID NULL` solo se admite para borradores explícitamente globales. La confirmación del borrador y la operación definitiva deben ejecutarse dentro de una transacción. La limpieza de borradores vencidos es separada de la purga global y debe ser auditable.

## Revisión de claves foráneas

`database/cambios7.sql` y `database/cambios8.sql` son propuestas de diagnóstico y normalización condicionada. Antes de aplicarlas se deben consultar las relaciones actuales en `INFORMATION_SCHEMA`, confirmar tipos, signo, tamaño, nulabilidad, índices, huérfanos y nombres exactos de restricciones, y ejecutar la verificación posterior.

La política vigente requiere `ON DELETE RESTRICT` y `ON UPDATE RESTRICT` —o `NO ACTION` equivalente— y rechaza `CASCADE` y `SET NULL`. En MySQL/MariaDB, cada `ALTER TABLE` debe tratarse como una operación con posible commit implícito; se debe revisar cada resultado antes de continuar y conservar un procedimiento de recuperación.

## Estado de mantenimiento 2026-11-04

- El flujo Laravel de identidad requiere pruebas contra una copia de desarrollo antes de cualquier diagnóstico sobre la base real.
- Los cambios de usuarios, grupos, permisos y sucursales deben conservar auditoría y no deben ejecutarse con `migrate:fresh`, `DROP`, `TRUNCATE` ni reemplazos masivos.
- Si una sesión deja de coincidir con `SESSION_VERSION`, se debe cerrar de forma segura y solicitar nuevo login.
- Las preguntas pendientes por pantalla están en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Estado de mantenimiento 2026-11-11

- Ejecutar `php artisan test --testdox` para la suite general.
- Ejecutar `artisan_test.ps1` únicamente con las variables de conexión de la copia MySQL/MariaDB de desarrollo definidas en el proceso.
- Revisar `src/laravel/storage/testing/results/junit.xml` para integración técnica y `testdox.html` o `testdox.txt` para lectura humana.
- No ejecutar estas pruebas apuntando a la base real ni utilizar `DROP`, `TRUNCATE` o `migrate:fresh`.
- Si falla la conexión TLS de Composer, resolver el certificado CA sin desactivar la verificación SSL.

## Estado de mantenimiento 2026-11-12

- Verificar la presencia de `SYS_DISABLED_BEHAVIOR` y sus 18 filas en copias de desarrollo antes de probar comportamiento.
- No confundir la existencia de tablas adelantadas en el dump con módulos implementados en Laravel.
- Mantener sin cambios `src/`, `vendor/` y dependencias hasta que exista una tarea de implementación autorizada.
- La matriz de preguntas pendientes por pantalla vigente es `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.
- Login: credenciales inválidas se muestran con `00001`; ausencia de sucursales usa el mensaje aprobado `Error 0002, indique este error al administrador del sistema`.
- Si falla la reautenticación tras cambio de IP de un `GLOBAL_ADMIN` o `BRANCH_ADMIN`, la cuenta queda pausada hasta revisión manual. El sistema encola una tarea de seguridad y avisos en estado PENDING para los `GLOBAL_ADMIN` habilitados con email válido; PENDING no significa que el correo fue enviado.
- El procedimiento exacto de revisión y desbloqueo aún está pendiente. No reactivar la cuenta mediante un procedimiento supuesto; consultar la decisión pendiente en la matriz de preguntas.
- CRM Servicio Laravel genera hashes nuevos con Argon2id y autentica hashes existentes con `password_verify()`.

## Estado histórico de identidad y sesión — 2026-11-13

- La suite pertinente de acceso y sesión pasó 35 tests y 417 assertions en la copia MySQL/MariaDB de desarrollo. Readiness de integración requiere `CRM_INTEGRATION_DATABASE=1` explícito y no se ejecutó en esta validación.
- Las pruebas cubren autenticación, permisos, sucursales, vista consolidada, cambio de IP, reautenticación privilegiada, auditoría y tareas/emails pendientes. `PENDING` no representa entrega SMTP.
- No modificar la base real ni ejecutar migraciones, `DROP`, `TRUNCATE` o `migrate:fresh`. El dump SQL protegido no se modificó.
- La recuperación cuando no hay sucursales activas requiere resolver las preguntas de pantalla antes de implementar alta/rehabilitación de sucursales.
- El estado y restricciones están en `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md` y las preguntas en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Ubicación de reportes después de la reorganización — 2026-11-18

Los reportes JUnit/TestDox y la caché de PHPUnit se conservan en `home/crm/shared/storage/testing/`, fuera de la raíz web y compartidos entre releases.


## Estado técnico de acceso verificado — 2026-11-24

La suite focalizada de autenticación y flujos Livewire pasó con 14 tests y 214 assertions contra `crm_service_test`. La prueba manual del navegador, la suite integral y la readiness de integración siguen pendientes. No se ejecutaron SMTP, migraciones ni operaciones de producción.
## Cierre documental 2026-11-30
CRM está exclusivamente en desarrollo. Para auxiliares SQLite consultar dev_state/sqlite/OPERACION.md y agents/coordinador_sqlite.md; no confundir sus respaldos con backups operativos MariaDB. No crear procedimientos almacenados ni triggers. Las referencias históricas a BCH_CRM no acreditan el esquema vigente. Preservar datos y solicitar autorización separada para código, SQL y operaciones de hosting.
