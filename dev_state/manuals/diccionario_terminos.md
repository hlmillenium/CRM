# Diccionario de términos de CRM

<!--
LISTADO DE TERMINOS

Identidad del proyecto:
- CRM
- CRM Servicio
- CRM Ventas
- Identificador
- Clave
- Nombre del sistema
- Código del sistema

Organización del código:
- AGENTS.md
- Directiva
- Skill
- Módulo
- sales
- service
- sys

Sucursales y sesión:
- Branch / sucursal
- BRANCH_ID
- BCH_ID
- BCH_CRM
- BCH_HQ
- BCH_DISABLED
- SYS_CONFIG
- GLO_BRANCH_CONFIG
- GLO_TABLES
- GLO_BRANCH_TABLES
- CONTENT_TYPE
- Vista consolidada
- BASE_URL

Versionado y estado técnico:
- Versión
- version.json
- patch
- Snapshot de Contexto Técnico
- Pregunta pendiente
- Mejora o sugerencia

Base de datos y seguridad:
- SYS_
- SERVICE_
- SALES_
- ROLE
- SCOPE
- BRANCH_IDS
- TABLES
- SYS_USER_BRANCHES
- SYS_GROUPS
- GROUP_ID
- GROUP_CODE
- SYS_USER_SESSION_POLICY
- GLOBAL_ADMIN
- BACKUP_OPERATOR
- USER_BRANCHS
- Estado de implementación
- RBAC
- CSRF
- XSS
- AES-256-CBC
- Laravel
- Livewire
- `src/laravel/`
- `composer.lock`
- `SYS_SESSIONS`
- `SYS_DRAFTS`
-->

Manual contextual del proyecto CRM. Este documento reúne términos usados en la arquitectura, la documentación, el código y las instrucciones de desarrollo.

## Actualización 2026-10-27

Se incorporan los términos de la plataforma Laravel aislada y de sus dependencias bloqueadas. Su inclusión documenta el estado técnico; no autoriza migraciones ni cambios de base de datos.

### Laravel

Framework PHP objetivo de CRM Servicio. Se utiliza en un espacio aislado bajo `src/laravel/` y no reemplaza todavía la aplicación PHP heredada.

### Livewire

Biblioteca de componentes reactivos integrada con Laravel. En CRM se utilizará junto con Blade y Alpine.js, con validaciones de autorización siempre en el servidor.

### `src/laravel/`

Directorio aislado que contiene la nueva aplicación Laravel de CRM Servicio. No forma parte de la URL pública y no debe exponerse como segmento web.

### `composer.lock`

Archivo que fija las versiones exactas de las dependencias PHP de la aplicación Laravel para reproducir el paquete de despliegue.

### `SYS_SESSIONS`

Tabla definitiva para el controlador de sesiones de base de datos de Laravel. Su definición es compatible con `SYS_USERS.USERS_ID` mediante `SYS_SESSIONS.user_id`.

### `SYS_DRAFTS`

Tabla propuesta para conservar formularios o tareas incompletas de forma durable. Su creación y uso quedan pendientes de revisión; no reemplaza la sesión ni autoriza guardar datos sin una especificación funcional.

## Identidad del proyecto

### CRM

Sigla de *Customer Relationship Management*. En este proyecto identifica el sistema integral de gestión comercial y de servicios, no solamente la gestión de clientes.

### CRM Servicio

Nombre del módulo de servicios y del producto que se está desarrollando activamente. Incluye órdenes, clientes, stock, configuración, sucursales, usuarios, seguridad, auditoría y backups. `CRM Ventas` es un módulo previsto y separado; su lógica está pausada.

### CRM Ventas

Módulo previsto para ventas y procesos comerciales. Comparte componentes comunes con `CRM Servicio`, pero sus reglas de negocio son independientes. No recibe desarrollo activo hasta nueva autorización.

### Identificador

Dato que permite distinguir un elemento de otro dentro del sistema. Puede identificar un proyecto, registro, usuario, sucursal, tabla o recurso técnico.

### Clave

Término que debe interpretarse según el contexto. Puede significar una clave criptográfica, una clave primaria de base de datos, una contraseña o un valor de configuración. No debe confundirse automáticamente con un identificador funcional.

### Nombre del sistema

Denominación legible utilizada para referirse al producto o aplicación. En este proyecto, el nombre descriptivo es `CRM Servicio`.

### Código del sistema

Identificador técnico o abreviado utilizado por herramientas, repositorios, bases de datos o configuraciones. `c8220_crm` es el identificador técnico de la base de datos.

## Organización del código

### AGENTS.md

Archivo de directivas permanentes del proyecto. Define reglas de arquitectura, seguridad, nomenclatura, documentación y operación que deben respetarse al trabajar sobre CRM.

### Directiva

Regla obligatoria que establece cómo debe realizarse una tarea o cómo debe organizarse el proyecto.

### Skill

Conjunto reutilizable de instrucciones y recursos para realizar una clase específica de tarea. Una skill describe capacidades de trabajo; `AGENTS.md` contiene las reglas permanentes del proyecto.

### Módulo

Unidad funcional independiente del sistema, organizada dentro de `src/modules/`. Los módulos se separan por sistema: `sales`, `service` y `sys`.

### `sales`

Área del sistema destinada a ventas, clientes, inventario y procesos comerciales.

### `service`

Área del sistema destinada a servicios, órdenes, repuestos, textos, estados y operaciones relacionadas.

### `sys`

Área de componentes comunes del sistema, como usuarios, sucursales, configuración, sesiones, auditoría, errores y seguridad.

## Sucursales y sesión

### Branch / sucursal

Unidad real de operación de la organización. En CRM se administra mediante `GLO_BRANCHS` y se identifica con `BRANCH_ID`.

### `BRANCH_ID`

Identificador de la sucursal operativa. Una sucursal real debe corresponder a `GLO_BRANCHS.BRANCH_ID`. El valor `0` se reserva exclusivamente para la vista consolidada en sesión y no representa una sucursal real.

### `BCH_ID`

Identificador funcional de la sucursal. Es obligatorio y único dentro de `GLO_BRANCHS`; no reemplaza a `BRANCH_ID` como identificador interno.

### `BCH_CRM`

Entidad o producto al que pertenece la sucursal. `2` corresponde a `CRM Servicio` y `1` a `CRM Ventas` en el diseño vigente.

### `BCH_HQ`

Indicador de CRM asociado a la sucursal. El valor `1` corresponde a `CRM Ventas` y el valor `2` a `CRM Servicio`. Para `CRM Servicio`, la HQ se identifica por `BCH_CRM = 2` y `BCH_HQ = 1`; solo puede existir una por CRM.

### `BCH_DISABLED`

Indicador de baja lógica de una sucursal. Cuando vale `1`, la sucursal no admite nuevas operaciones de escritura y solo permite consultas y listados.

### `SYS_CONFIG`

Tabla de configuración global, sin dependencia de sucursal. Incluye, entre otros, la clave AES, el IV, el transporte SMTP y `LAST_BACKUP_DATE`.

### `GLO_BRANCH_CONFIG`

Tabla de configuración dependiente de sucursal. Su registro es único por la combinación `CONFIG_ID` y `BRANCH_ID`; actualmente contiene, entre otros, los remitentes SMTP.

### `GLO_TABLES`

Catálogo de valores de uso global. Sus registros se identifican por `TABLE_ID` y `TABLE_NAME`.

### `GLO_BRANCH_TABLES`

Catálogo de valores de uso por sucursal. Sus registros se identifican por `TABLE_ID`, `TABLE_NAME` y `BRANCH_ID`.

### `CONTENT_TYPE`

Indica el tipo de contenido almacenado, por ejemplo texto o JSON. Es obligatorio en `GLO_TABLES` y `GLO_BRANCH_TABLES`; el backend valida que el contenido corresponda al tipo declarado.

### Vista consolidada

Vista global de información de todas las sucursales. Se representa únicamente en sesión mediante `BRANCH_ID = 0` y tiene restricciones especiales para operaciones de escritura.

### `BASE_URL`

URL base pública detectada dinámicamente por CRM y almacenada en `$_SESSION['BASE_URL']`. Se utiliza para construir enlaces y recursos públicos sin fijar dominios o subdirectorios en el código.

## Versionado y estado técnico

### Versión

Identificador ordenado que indica la evolución del sistema. CRM utiliza el formato `MAJOR.MINOR.PATCH`.

### `version.json`

Archivo fuente oficial de la versión de CRM. No debe editarse manualmente; debe actualizarse mediante los scripts de versionado autorizados.

### `patch`

Último componente de la versión. Se incrementa para correcciones o cambios compatibles, por ejemplo, `0.0.1` a `0.0.2`.

### Snapshot de Contexto Técnico

Resumen guardado del estado de trabajo de CRM. Incluye decisiones, archivos afectados, validaciones, problemas, pendientes y próximo paso para poder retomar el trabajo.

### Pregunta pendiente

Pregunta de diseño, negocio, seguridad o implementación cuya respuesta todavía es necesaria para continuar o cerrar una decisión. Se guarda en `dev_state\\questions\\`.

### Mejora o sugerencia

Idea propuesta para optimizar, ampliar o corregir CRM que aún no forma parte necesariamente de una implementación aprobada. Se guarda en `dev_state\\improvements\\`.

## Base de datos y seguridad

### `PASSWORD_CHANGED_AT`

Campo persistente propuesto en `SYS_USERS` para registrar en UTC la fecha del último cambio de contraseña. Un valor `NULL` en usuarios existentes indica fecha desconocida y obliga a cambiar la contraseña después de validar la actual. El vencimiento se calcula a 365 días.

### `ON DELETE RESTRICT` / `ON UPDATE RESTRICT`

Regla referencial aprobada para CRM Servicio. Impide eliminar o modificar identificadores referenciados de sucursales, usuarios, artículos, movimientos, órdenes y detalles. `NO ACTION` puede utilizarse como equivalente portable; no se permiten `CASCADE` ni `SET NULL` sin aprobación específica.

### `PHPMailer`

Dependencia PHP para SMTP externo. Debe quedar incluida en el paquete final con versión exacta fijada en `composer.lock`, dentro del rango `^6.9`.

### Vite/npm

Herramientas de desarrollo y empaquetado para generar los assets de producción. El usuario final recibe los assets compilados y no ejecuta npm ni Vite.

### Proxy confiable

Proxy inverso cuya IP o CIDR está declarado durante la instalación. CRM solo acepta encabezados reenviados desde esos proxies; después de la instalación la configuración solo puede editarla `GLOBAL_ADMIN`.

### `SYS_`

Prefijo de tablas correspondientes a componentes comunes del sistema.

### `SERVICE_`

Prefijo de tablas correspondientes al área de servicios de CRM.

### `SALES_`

Prefijo de tablas correspondientes al área de ventas de CRM.

### `SYS_USER_BRANCHES`

Relación normalizada que define las sucursales autorizadas de un usuario con alcance `BRANCH`. Cada `BRANCH_ID` debe validarse contra `GLO_BRANCHS.BRANCH_ID`.

### `SYS_GROUPS`

Catálogo de grupos de autorización. `GROUP_ID` es la clave técnica; `GROUP_CODE` es el identificador administrable y único; `GROUP_NAME` es descriptivo.

### `GROUP_ID`

Identificador técnico autoincremental e inmutable de `SYS_GROUPS`. Se utiliza como referencia desde `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS` y nunca se renombra con `DEL-`.

### `GROUP_CODE`

Identificador funcional obligatorio y único sin distinguir mayúsculas/minúsculas. Al deshabilitar un grupo se antepone `DEL-`; al rehabilitar se retira y se vuelve a validar su unicidad.

### `SYS_USER_SESSION_POLICY`

Tabla futura, pendiente de autorización SQL, para configurar por usuario las sesiones simultáneas y la notificación a administradores.

### `ROLE`

Campo `SYS_USERS.ROLE` que identifica el rol autorizado de la cuenta. Los roles permitidos están documentados en `roles.md` y deben validarse junto con grupos y permisos.

### `SCOPE`

Alcance normalizado de autorización. `GLOBAL` habilita todas las sucursales según los permisos de grupo; `BRANCH` limita el acceso a las sucursales autorizadas en `SYS_USER_BRANCHES`.

### `BRANCH_IDS`

Término histórico para una lista de sucursales autorizadas. En el modelo vigente la relación se almacena en `SYS_USER_BRANCHES`; cada `BRANCH_ID` debe validarse contra `GLO_BRANCHS.BRANCH_ID`.

### `TABLES`

Permisos normalizados de `SYS_GROUP_PERMISSIONS` por recurso y acción. Las acciones son `CREATE`, `READ`, `UPDATE`, `DELETE`, `LIST` y `DISABLE`; lo no declarado queda denegado.

### `GLOBAL_ADMIN`

Rol global sin restricciones funcionales dentro de CRM, destinado a administración, pruebas y resolución de problemas. Sus acciones deben seguir registrándose y no puede convertir `BRANCH_ID = 0` en una sucursal persistente.

### `BACKUP_OPERATOR`

Rol global dedicado exclusivamente a `GLOBAL_BACKUP` y su descarga. No puede ejecutar `PURGE_BACKUP`, restaurar, instalar ni eliminar conjuntos de backup, y su interfaz debe ocultar las demás opciones.

### `USER_BRANCHS`

Campo legado de `SYS_USERS`. No es fuente de autorización. Sus valores deben migrarse mediante PHP a `SYS_USER_BRANCHES` antes de eliminarlo mediante una migración autorizada.

### Estado de implementación

Distinción entre una regla aprobada y una funcionalidad disponible en código. Las especificaciones y manuales pueden describir el diseño objetivo aunque el flujo todavía esté pendiente de implementación.

### RBAC

Control de acceso basado en roles (*Role-Based Access Control*). En CRM se expresa mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS`, `SYS_GROUP_PERMISSIONS`, alcance, sucursales y acciones.

### CSRF

Ataque de falsificación de solicitudes entre sitios (*Cross-Site Request Forgery*). CRM lo previene mediante tokens criptográficamente seguros en formularios que modifican el estado.

### XSS

Ataque de inyección de contenido ejecutable en páginas web (*Cross-Site Scripting*). CRM debe escapar los datos antes de mostrarlos en HTML.

### AES-256-CBC

Modo de cifrado simétrico utilizado por CRM para determinados datos protegidos. La clave AES-256 y el IV se resuelven globalmente y se comparten entre las sucursales conforme a la regla vigente.

### `USER_DISABLED`

Campo de `SYS_USERS` que indica si la cuenta está habilitada (`0`) o deshabilitada (`1`). Una cuenta deshabilitada no puede iniciar sesión y no se elimina físicamente.

### `SESSION_VERSION`

Contador de seguridad de `SYS_USERS` que se compara con el valor guardado en la sesión. Cambia ante modificaciones de contraseña, grupos, permisos, rol, alcance o estado y permite invalidar sesiones anteriores. El reinicio preventivo al 90% del máximo se realiza durante el login.

### `REQUIERES_PSW_CHANGE`

Indicador de `SYS_USERS` que obliga a completar un cambio de contraseña en el próximo login (`1`). Se limpia únicamente después de un cambio exitoso.

### `MOV_REQUEST_ID`

UUID v4 único generado por el servidor para identificar una operación de inventario e impedir duplicados por reintentos. Se correlaciona con `SYS_AUDIT_LOGS.AUDIT_REQUEST_ID`.

### `GLO_STK_ITEMS_MOV`

Tabla inmutable de movimientos de inventario. Registra compras, ventas, devoluciones, ajustes, reparaciones y transferencias, con dirección `IN_OUT`, cantidad positiva, sucursal y usuario responsable.
### PALETTE_BLUE

Paleta corporativa predeterminada de CRM Servicio.

### PALETTE_HIGH_CONTRAST

Paleta aprobada independiente de `PALETTE_GRAPHITE`, basada en la variante seleccionada de `temp/alto6.html`: verde oscuro, texto violeta claro sobre áreas verdes, superficies claras, amarillo de resaltado y foco visible.

### PALETTE_ACTIVE

Campo de `SYS_USERS` que guarda el identificador de la paleta individual elegida por el usuario cuando `SYS_CONFIG.PALETTE_USER_CHANGE = 1`. No modifica permisos, sucursal ni datos.

### PALETTE_USER_CHANGE

Configuración global de `SYS_CONFIG` que determina si los usuarios comunes pueden cambiar la paleta. `0` restringe el cambio a `GLOBAL_ADMIN`; `1` habilita la preferencia individual persistida en `SYS_USERS.PALETTE_ACTIVE`.

### `SESSION_VERSION`

Versión numérica de autorización de `SYS_USERS`. Se incrementa ante cambios de contraseña, grupos, permisos, alcance o estado; la sesión se invalida cuando su valor almacenado no coincide.

### `BRANCH_ID = 0`

Valor reservado exclusivamente para la vista consolidada en sesión. No representa una sucursal real y no se persiste en columnas que referencien `GLO_BRANCHS`.

### `SYS_GROUP_PERMISSIONS`

Tabla normalizada de permisos por grupo, recurso, acción, efecto y alcance. `ALLOW` concede, `DENY` prevalece y lo no declarado queda denegado.

### `CRM_INTEGRATION_DATABASE`

Variable de entorno que habilita explícitamente las pruebas de readiness de integración contra la copia MySQL/MariaDB de desarrollo. No debe definirse al ejecutar pruebas contra una base real.

### JUnit

Formato XML técnico de resultados de pruebas, destinado a herramientas de integración continua y análisis automatizado.

### TestDox

Formato de PHPUnit que presenta los nombres de las pruebas en lenguaje legible. CRM lo conserva en HTML y texto para revisión humana.

### `SYS_DISABLED_BEHAVIOR`

Tabla de configuración que identifica tablas y columnas con comportamiento de estado `DISABLED`. El estado `0` usa autorización normal, `1` bloquea a todos y `2` permite intervención exclusiva de `GLOBAL_ADMIN`, con confirmación y auditoría. Su existencia en el dump no implica implementación funcional.

### Código numérico seguro

Código seguro mostrado al usuario ante errores. No revela módulo, tabla ni causa técnica. En CRM Servicio, `00001` identifica credenciales inválidas y `0002` es una excepción aprobada para ausencia de sucursales; los códigos restantes requieren aprobación en el catálogo antes de implementarse. El detalle interno se conserva en auditoría o logs seguros.

### `00001`

Código seguro para credenciales inválidas durante el login. No distingue entre usuario inexistente, contraseña incorrecta u otra causa interna.

### `0002`

Código y texto aprobados para ausencia de sucursales: “Error 0002, indique este error al administrador del sistema”. Es una excepción al formato numérico general.

### Argon2id en CRM Servicio Laravel

Algoritmo para crear hashes de contraseñas nuevas en la aplicación Laravel de CRM Servicio. La autenticación verifica tanto esos hashes como hashes existentes mediante `password_verify()`; el código PHP legado conserva `PASSWORD_DEFAULT` mientras no se autorice su migración.

### Plantilla corporativa persistente

Interfaz visible únicamente después de autenticación, autorización y selección válida de contexto. Login, logout y errores utilizan una interfaz moderna independiente.
