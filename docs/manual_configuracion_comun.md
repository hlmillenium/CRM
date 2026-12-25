# Manual de configuración común de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> Directiva vigente — 2026-11-17: el objetivo común abarca CRM Ventas y CRM Servicio; Administración Central conserva acceso propio. Ventas y Service comparten identidad inicial, con selección por roles, reautenticación entre módulos y sesiones independientes. El alcance de cada implementación requiere aprobación.

## Alcance

Este manual reúne las capacidades compartidas por `CRM Servicio` y `CRM Ventas`. Cada producto debe agregar en su manual propio las diferencias de negocio, tablas, permisos y menús.

## Estado técnico 2026-10-27

La integración Laravel se encuentra aislada en `src/laravel/` y reutilizará las tablas existentes. No se agregaron tablas paralelas de usuarios, roles o sucursales. `SYS_SESSIONS` es la tabla definitiva de sesiones Laravel y `SYS_SESSIONS.user_id` es compatible con `SYS_USERS.USERS_ID`.

## Menú `CONFIGURACIÓN`

Las opciones comunes previstas son:

- usuarios, roles y privilegios;
- sucursales y entidad asociada;
- configuración general;
- SMTP y notificaciones;
- cifrado global compartido;
- backup global y verificación;
- limpieza anual y resolución de problemas;
- instalación y validación del entorno.

La visibilidad y ejecución de cada opción siempre debe validarse en el servidor mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. Toda tabla o acción no declarada queda denegada por defecto.

## Sucursales y entidades

`GLO_BRANCHES.BCH_CRM` separa los productos:

- `1`: `CRM Ventas`.
- `2`: `CRM Servicio`.

La HQ de CRM Service se identifica exclusivamente por `BCH_CRM = 2` y `BCH_HQ = 1`. No se debe asumir `BRANCH_ID = 1`.

No se eliminan físicamente sucursales. Una sucursal se deshabilita con `BCH_DISABLED = 1` y, desde ese momento, solo admite consultas y listados.

`SYS_CONFIG` contiene valores globales. `GLO_BRANCH_CONFIG` contiene valores por sucursal y utiliza la clave compuesta `CONFIG_ID + BRANCH_ID`. Los valores de uso del sistema se registran en `GLO_TABLES` o `GLO_BRANCH_TABLES` según su alcance; `CONTENT_TYPE` se valida desde el backend.

La clave AES-256 y el IV son globales y compartidos. La configuración SMTP también es global, excepto `MAIL_FROM_EMAIL` y `MAIL_FROM_NAME`, que son por sucursal.

`BRANCH_ID = 0` representa únicamente la vista consolidada en sesión. No debe persistirse en columnas que referencien una sucursal real.

## Usuarios y autorización

`SYS_USERS.BRANCH_ID` conserva la sucursal predeterminada del usuario. La autorización de sucursales se determina con `SYS_USER_BRANCHES` y los alcances de `SYS_GROUP_PERMISSIONS`; la sucursal elegida para trabajar se guarda en `$_SESSION['BRANCH_ID']`.

El campo legado `USER_BRANCHS` debe migrarse mediante PHP a `SYS_USER_BRANCHES` y solo podrá eliminarse después de verificar los accesos.

### Reglas de usuarios y sesiones

`SYS_USERS.USER_DISABLED` controla el estado de la cuenta. Los usuarios deshabilitados no pueden iniciar sesión y no se eliminan físicamente. Antes de deshabilitar una cuenta con sesión activa se muestra una advertencia roja y el administrador decide si cancela o confirma la operación.

No puede deshabilitarse el propio administrador. Deben permanecer siempre al menos dos usuarios habilitados con `ROLE = GLOBAL_ADMIN` y `SCOPE = GLOBAL`; esta condición se verifica también al cambiar privilegios, roles, alcances o contraseñas.

Los cambios de seguridad incrementan `SESSION_VERSION` de forma atómica e invalidan las sesiones anteriores. `REQUIERES_PSW_CHANGE` obliga a cambiar una contraseña temporal durante el próximo login. Las contraseñas se almacenan solo mediante `password_hash()`.

La información sensible requiere solicitud explícita, confirmación, reingreso de la contraseña del administrador y auditoría. Nunca se muestran contraseñas, claves, tokens ni credenciales.

## Configuración regional

La zona horaria global se guarda en la configuración general. Cada sucursal debe conservar su propia zona horaria IANA en `GLO_BRANCHES.BCH_TIMEZONE`, una vez autorizada la modificación del esquema. Los informes de una sucursal utilizan su zona horaria; la vista global utiliza la zona horaria global.

## Restricciones

Este manual no autoriza cambios SQL ni implementación de CRM Ventas. Las decisiones pendientes deben registrarse en `dev_state/questions/`. El dump `database/computacioncom_crm.sql` permanece protegido.

## Paletas corporativas 2026-10-28

## Actualización aprobada 2026-10-30

La configuración de proxy se edita durante el instalador y después únicamente por `GLOBAL_ADMIN`. Las claves foráneas usan `RESTRICT` en eliminación y actualización; no se permiten cascadas o `SET NULL` para datos operativos e históricos. La fecha de cambio de contraseña se persiste como `SYS_USERS.PASSWORD_CHANGED_AT` en UTC, pendiente de validación del esquema y autorización SQL.

Toda salida HTML utiliza la imagen corporativa, salvo páginas específicas de impresión. `PALETTE_BLUE` es la paleta predeterminada. Las paletas alternativas se almacenan globalmente en `SYS_CONFIG`; `PALETTE_USER_CHANGE = 0` reserva el cambio de política a `GLOBAL_ADMIN`. El logo y la imagen del servicio se leen desde `COMPANY_________LOGO` y `SERVICE________IMAGE`. Una paleta válida se aplica inmediatamente después de guardarse.

Los identificadores de la plantilla corporativa se documentan en `specs/spec_ui_identificadores_corporativos.md`. Sus componentes deben utilizar roles semánticos de la paleta activa (`primary`, `secondary`, `accent`, `background`, `surface`, `text`, `muted`, `border`, `success`, `warning`, `error`, `info` y `disabled`) y no colores fijos por pantalla.

La distribución visual aprobada de la plantilla está documentada en `specs/spec_plantilla_corporativa.md`. La referencia temporal `temp/index4.html` no forma parte del estado vigente de implementación.

La preferencia individual, cuando `SYS_CONFIG.PALETTE_USER_CHANGE = 1`, se almacena en `SYS_USERS.PALETTE_ACTIVE`. El campo `SYS_USERS.PALETTE_USER_CHANGE` existe en el esquema revisado, pero no se utiliza hasta definir formalmente su semántica. Una preferencia individual inválida o ausente utiliza `PALETTE_DEFAULT` como respaldo.

Las imágenes existentes en src/images/ pertenecen a la línea base del repositorio. Para el despliegue objetivo, cada recurso debe clasificarse como privado o accesible por HTTP: solo los recursos públicos aprobados van en home/public_html; el código, vendor, configuración y secretos permanecen fuera. La ubicación final depende del plan de reorganización pendiente. Se conservan validación de archivo, fallback seguro, autorización y auditoría descritos en esta sección.

Durante la instalación puede autorizar el reemplazo el instalador autenticado. Después, solo `GLOBAL_ADMIN` puede hacerlo, con reautenticación y auditoría; `BRANCH_ADMIN` y los usuarios comunes no tienen permiso.

## Configuración privada y rutas — 2026-12-24

La configuración privada `.env` y `.crypto` vive en `config_dir` (`<HOME físico del CRM>/.config/`), registrada en el mapa `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`). El mapa guarda `home`, `config_dir`, `storage_dir`, `routes.public_root`, `routes.public_url_path`, `releases` y `active_release`; no contiene secretos y debe ser regular, sin enlace simbólico, `0600`, con 404 directo y `.config/` denegado por el servidor. Laravel recibe `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR` y `CRM_PUBLIC_ROOT` desde la entrada pública y no usa `dirname`/`basename` para adivinar esas rutas. Véase `docs/manual_instalacion.md`. Esta actualización no autoriza cambios de código ni SQL.

## Actualización de configuración común — 2026-11-12

- La plantilla corporativa solo aplica con sesión autenticada y autorizada.
- Las pantallas públicas y de error requieren nombre e imagen de CRM Servicio, sin datos de sesión.
- `SYS_DISABLED_BEHAVIOR` se documenta como metadato de comportamiento; no sustituye permisos ni autoriza cambios SQL automáticos.

## Ubicaciones físicas históricas — 2026-11-18

Al 2026-11-18, Laravel estaba en `home/crm/releases/0.0.1/`; la configuración privada y almacenamiento común en `home/crm/shared/`, y el código heredado en `home/crm/legacy/src/`. Estas rutas privadas debían permanecer fuera de `home/public_html/`; `home/crm/current` aún no se había creado.


## Estado local verificado — 2026-11-24

El release activo de Laravel es `home/crm/releases/0.0.2/`, accesible mediante la junction Windows `home/crm/current/`. Los datos y configuración siguen en `home/crm/shared/`; el código y secretos quedan fuera de `home/public_html/`. No se modificó configuración del hosting.

## Roles de acceso y responsabilidades — 2026-11-27

El diseño distingue acceso y responsabilidad por tareas. Los permisos se definen una sola vez y las tareas los referencian; las tareas globales corresponden a roles globales competentes y las de cada HQ a los roles de su área. La representación física y la transición de los campos de sucursal siguen pendientes. Ver `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`.
