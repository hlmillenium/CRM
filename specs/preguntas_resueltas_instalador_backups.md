# Decisiones confirmadas sobre instalación, backups y purgas

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado vigente:** Estas decisiones están aprobadas como requisitos de diseño para `CRM Servicio`; no implican que todas estén implementadas. Las preguntas nuevas se registran en `dev_state/questions/`. **Actualización 2026-12-24:** las rutas del instalador nativo y la configuración privada se rigen por `docs/manual_instalacion.md` y `docs/desarrollo/directivas/instalador/` (mapa `<raíz pública>/.config/home_dir.php`, `CRM_INSTALL_HOME_V2`); las referencias históricas a `src/laravel/`, `BASE_URL` o `.htaccess` no acreditan implementación del flujo nativo.

Documento de trabajo generado durante la ronda de preguntas. Conserva las decisiones confirmadas por el usuario; no reemplaza `AGENTS.md` ni autoriza cambios SQL.

> Actualización 2026-10-27: las decisiones documentadas aquí siguen vigentes. La aplicación Laravel está preparada en `src/laravel/`, pero todavía no se aplicaron migraciones ni se ejecutó el instalador sobre la base conservada.

## Decisión arquitectónica Laravel

- CRM Servicio se implementará directamente como una aplicación nueva sobre Laravel 13, PHP 8.3+, Blade, Livewire 4, Alpine.js y Vite.
- No se migrará código PHP anterior porque CRM no está en producción.
- Se conservará la base existente y todos sus datos de prueba, notas, códigos postales, usuarios, sucursales e identificadores.
- Composer y npm se utilizarán solo durante desarrollo y empaquetado. El usuario final recibirá las dependencias y assets compilados.
- El RBAC seguirá basado exclusivamente en `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`, con `SESSION_VERSION`, `REQUIERES_PSW_CHANGE` y `BRANCH_ID` según las directivas de CRM.

## Decisiones confirmadas

### SMTP

- El administrador podrá elegir puerto y seguridad SMTP.
- Valores predeterminados: puerto `465` y seguridad `SSL/TLS`.
- Se permitirán combinaciones válidas como `587/TLS`.
- Se utilizarán servidores principal y alternativo por sucursal.

### Roles e identidad

- Se autorizan los roles adicionales definidos en `spec_roles_rbac.md`: gerentes, supervisores, cajeros y `BACKUP_OPERATOR`.
- `LOGIN_ID` será el identificador visible y único de acceso.
- `USERS_ID` quedará como identificador interno.

### SQL y migraciones

- Antes de aplicar cambios SQL se mostrará el código SQL completo.
- La aplicación requerirá la autorización exacta `ACTUALIZAR SQL`.

### Configuración inicial de MySQL

- Durante la instalación, los datos MySQL se solicitarán mediante una pantalla HTML.
- El instalador generará el contenido de `.htaccess`.
- Se indicará que el archivo debe conservar el punto inicial y colocarse en el mismo directorio que `index.php`.
- Durante el uso normal, `credenciales_mysql.php` leerá las variables de entorno.

### Menú de configuración

- Las pantallas de configuración se integrarán en el menú del sistema.
- El menú principal mostrará únicamente `Configuración`.
- Las pantallas concretas estarán disponibles mediante submenús internos con acceso controlado.

### Limpieza anual

- Desde el 1 de marzo, la limpieza anual queda pendiente hasta ejecutarse correctamente.
- El sistema seguirá funcionando normalmente; no se bloqueará el dashboard.
- Se mostrará un aviso a los administradores.
- El aviso se repetirá en cada login administrativo hasta completar la limpieza.
- La limpieza afectará registros con más de un año en `SYS_ERRORLOG` y `SYS_AUDIT_LOGS`.
- La operación será única por año y quedará registrada.

### Backup previo a la purga

- Antes de la limpieza se permitirá generar un backup adicional en SQL plano.
- No se cifrará ni requerirá clave.
- El backup se conservará durante 5 días y luego CRM lo eliminará automáticamente.
- La retención predeterminada de 5 días se aplicará a `GLOBAL_BACKUP` y `PURGE_BACKUP`; durante la instalación se preguntará la cantidad de días y, si falta, se solicitará desde `CONFIGURACIÓN`.
- La eliminación del archivo se registrará en `SYS_ERRORLOG`.
- Si no puede eliminarse, se informará al administrador y se registrará el incidente.

### Validación del backup

- CRM verificará el backup antes de borrar datos.
- Ante un fallo, informará al usuario y registrará el incidente en `SYS_ERRORLOG`.
- Permitirá reintentar el backup.
- Si el backup o su verificación falla, se hará rollback y no se permitirá borrar datos.
- Permitirá reintentar o cancelar, liberar la sesión y dejar la limpieza pendiente.

### Directorio privado de archivos

- Durante la instalación se solicitará crear un directorio privado llamado `archivos_crm`.
- El instalador explicará su ubicación y permisos para Linux y Windows.
- No será necesario conocer el nombre de la cuenta del servidor.
- PHP comprobará directamente si puede crear, escribir, leer y eliminar un archivo de prueba.
- Se preferirá una ubicación fuera del acceso público web.
- No se concederán permisos generales de lectura y escritura si pueden evitarse.

### Proxy inverso

- Durante la instalación, el sistema preguntará si CRM funciona detrás de un proxy inverso.
- Si la respuesta es afirmativa, solicitará tipo de proxy e IP o rangos confiables.
- Los encabezados `X-Forwarded-*` solo se aceptarán desde esos proxies.
- Sin configuración confiable, se ignorarán esos encabezados.

### Selección de sucursal

- Inmediatamente después del login se preguntará con qué sucursal desea trabajar cada usuario.
- Si solo tiene una sucursal autorizada, se seleccionará automáticamente.
- Los usuarios globales tendrán como primera opción `Información Consolidada de todas las sucursales`.
- En sesión se usará `BRANCH_ID = 0` como identificador reservado para la vista consolidada.
- `BRANCH_ID = 0` no representará una sucursal real ni se guardará en tablas que requieran una sucursal válida.
- En vista consolidada se permitirá listar y modificar desde los menús correspondientes.
- En vista consolidada se bloquearán altas, eliminaciones, deshabilitaciones y operaciones que requieran una sucursal específica.

### Sucursal deshabilitada durante una sesión

- CRM mostrará un mensaje HTML simple, concreto e inequívoco.
- Registrará el evento en `SYS_ERRORLOG`.
- Bloqueará las operaciones sobre esa sucursal.
- Luego cerrará la sesión de forma segura.

### Política global de backups y purgas

- Todos los backups y operaciones de purga son globales.
- `GLOBAL_ADMIN` podrá ejecutar manualmente `GLOBAL_BACKUP` y `PURGE_BACKUP` desde el menú; no existirá ejecución ni programación automática.
- `GLOBAL_BACKUP` será diario y se ejecutará manualmente desde el menú por `GLOBAL_ADMIN` o `BACKUP_OPERATOR`; no habrá ejecución ni programación automática.
- `BACKUP_OPERATOR` solo podrá ejecutar el `Backup Global Completo`; no podrá ejecutar el `Backup de Purga`.
- `BACKUP_OPERATOR` solo verá la opción `Backup Global Completo`; no verá ningún otro menú, submenú u opción y el servidor validará la restricción aunque intente acceder por URL.
- `BACKUP_OPERATOR` es global, omitirá la selección de sucursal y ejecutará el `Backup Global Completo` de toda la base de datos.
- La recuperación completa se dividirá en dos conjuntos separados: `Conjunto 1 - Datos`, con la base de datos completa, y `Conjunto 2 - Código`, con código fuente, `vendor`, configuraciones y recursos. Ambos serán totales dentro de su alcance y tendrán restricciones independientes.
- El backup tendrá una única opción `GLOBAL_BACKUP` que generará ambos conjuntos. La recuperación permitirá elegir Datos, Código o ambos.
- `GLOBAL_ADMIN` y `BACKUP_OPERATOR` podrán generar y descargar ambos conjuntos; esto no autoriza automáticamente su restauración o eliminación.
- `GLOBAL_ADMIN` podrá restaurar o instalar Datos, Código o ambos en otro equipo y podrá eliminar ambos conjuntos. `BACKUP_OPERATOR` no podrá restaurar, instalar ni eliminar conjuntos.
- `GLOBAL_BACKUP` se descargará directamente por partes desde una pantalla protegida, con HTTPS y validación de permisos en cada solicitud; no se expondrán enlaces públicos.
 - Se agregará en `CONFIGURACIÓN` la opción `Descargar Backup global` (`GLOBAL_BACKUP_DOWNLOAD`), visible únicamente para `GLOBAL_ADMIN` y `BACKUP_OPERATOR`.
 - `GLOBAL_ADMIN` podrá descargar `PURGE_BACKUP` mediante `PURGE_BACKUP_DOWNLOAD`; `BACKUP_OPERATOR` no tendrá acceso.
- Todos los archivos de `GLOBAL_BACKUP`, incluidos `.htaccess` y secretos, se cifrarán. `PURGE_BACKUP` será la excepción y podrá permanecer en SQL plano sin cifrado. La clave de `GLOBAL_BACKUP` se solicitará durante la instalación, podrá cambiarse y se guardará cifrada en `SYS_CONFIG`. La recuperación utilizará las tres opciones: ingreso manual de la clave, copia externa de `GLOBAL_ADMIN` y protección mediante una clave maestra independiente. La clave maestra no se guardará únicamente en el servidor ni dentro del mismo backup.
- No se permitirá segmentar backups por sucursal u otra subdivisión.
- Existirán dos modalidades: `Backup Global Completo` y `Backup de Purga`.
- El backup de purga será obligatorio antes de eliminar registros de las tablas críticas definidas en la política vigente.
- Las funciones de backup y purga no aceptarán parámetros de sucursal ni filtros equivalentes.
- La purga seguirá: iniciar transacción, exportar, verificar, eliminar y confirmar.
- Si el backup falla, se ejecutará rollback inmediato.
- Esta política reemplaza la decisión anterior que permitía continuar borrando pese a un backup fallido.
- Todo error del proceso se registrará en `SYS_ERRORLOG`, incluyendo autorización, conexión, exportación, verificación, eliminación, rollback y commit.
- El usuario recibirá un mensaje HTML seguro con el código de error, sin credenciales, rutas internas, claves ni trazas sensibles.

### Pruebas de restauración

- Durante la instalación se preguntará si puede crearse una base temporal para pruebas.
- Se solicitará el nombre de la base temporal.
- Se preguntará si se utilizarán las mismas credenciales MySQL o credenciales diferentes.
- Las credenciales de prueba se guardarán cifradas en `SYS_CONFIG` y nunca se mostrarán ni registrarán en logs.
- Si `GLOBAL_ADMIN` decide no ejecutar la prueba de restauración, se registrará como decisión informativa con `ER_TYPE = USER_CHOICE`, `ER_CODE = CHOICE-BACKUP-001` y severidad `1`; no se reutilizará ningún código de error.

### Sucursal principal durante la instalación

- La sucursal principal de CRM Servicio debe identificarse en `GLO_BRANCHES` mediante `BCH_CRM = 2` y `BCH_HQ = 1`. No se debe asumir un `BRANCH_ID` fijo; el identificador se obtiene de la fila encontrada.
- Si la verificación falla, el instalador mostrará la causa, instrucciones y la opción de volver a verificar sin interrumpir abruptamente el wizard.
- También preguntará si el usuario desea vaciar completamente los registros de `GLO_BRANCHES` para comenzar nuevamente.
- La pantalla explicará que “drop” significa vaciado total de la tabla de sucursales, no eliminación de la tabla, y exigirá confirmación explícita antes de una acción destructiva.

## Pendientes deliberados

## Actualización aprobada 2026-10-30

- La configuración de proxy se define durante el instalador y después solo puede editarla `GLOBAL_ADMIN`.
- Las claves foráneas utilizan `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, o `NO ACTION` equivalente; no se permiten `CASCADE` ni `SET NULL` sin aprobación específica.
- La fecha de cambio de contraseña se propone en `SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL`, almacenada en UTC.
- Vite/npm queda autorizado para generar assets preempaquetados y PHPMailer debe incluirse con versión exacta en `composer.lock`.
- `database/cambios7.sql` contiene las verificaciones SQL preparatorias y no autoriza su ejecución.

- `GLOBAL_ADMIN` es el único nombre válido para el rol global; el nombre anterior queda descartado.
- Definir el comportamiento exacto de la restauración de prueba en la base temporal.
- Continuar la ronda de preguntas cuando el usuario lo solicite.

## Actualización de contexto — 2026-11-12

- La interfaz de instalación, login, logout y errores previos a una sesión válida será moderna e independiente de la plantilla corporativa.
- La ausencia de sucursales activas utilizará el código visible `0002` y el mensaje aprobado por la sesión.
