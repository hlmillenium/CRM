# Diccionario de términos de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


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
- DIVISION_ID
- GLO_DIVISIONS
- el nombre anterior de la tabla de sucursales / GLO_BRANCHES
- BCH_HQ
- BCH_DISABLED
- BCH_DEF_CONTACTS
- BCH_DEF_CONTACTS_MODE
- Clientes compartidos por sucursal
- SYS_CONFIG
- GLO_BRANCH_CONFIG
- GLO_TABLES
- GLO_BRANCH_TABLES
- CONTENT_TYPE
- Vista consolidada
- BASE_URL

Inventario y Stock:
- HQ / sucursal principal
- Depósito y ubicación
- STKBR_AVAILABLE
- STKBR_TOTAL
- STKBR_ALLOCATED_STOCK
- STKBR_ON_ORDER_STOCK
- SCRAP y stock vencido
- Lote y número de serie
- FEFO / FIFO
- Lista de precios y precio base
- STKBR_AUTO_ORDER
- STKBR_COST_WAVG_FREE_TAX
- STK___NEGATIVE_STOCK / STK_NEGATIVE_ENABLED
- Agrupamientos de producto

Instaladores:
- instalador1
- instalador2
- raíz pública
- mapa de instalación / home_dir.php
- CRM_INSTALL_HOME_V2
- CRM_INSTALL_MAP
- paso 0 / paso 1 / paso 2 (instalador2)
- Fase 1 / Fase 2 (verificación)
- throttle de intentos
- __Host-Installer2SessionID
- out_of_scope_crm
- tools/duplicadas.php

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
- PASSWORD_CHANGED_AT
- ON DELETE RESTRICT / ON UPDATE RESTRICT
- PHPMailer
- Vite/npm
- Proxy confiable
- USER_DISABLED
- SESSION_VERSION
- REQUIERES_PSW_CHANGE
- MOV_REQUEST_ID
- GLO_STK_ITEMS_MOV
- PALETTE_BLUE
- PALETTE_HIGH_CONTRAST
- PALETTE_ACTIVE
- PALETTE_USER_CHANGE
- BRANCH_ID = 0
- SYS_GROUP_PERMISSIONS
- CRM_INTEGRATION_DATABASE
- JUnit
- TestDox
- SYS_DISABLED_BEHAVIOR
- Código numérico seguro
- 00001 / 0002
- Argon2id en CRM Servicio Laravel
- Plantilla corporativa persistente
-->

Manual contextual del proyecto CRM. Este documento reúne términos usados en la arquitectura, la documentación, el código y las instrucciones de desarrollo. Actualizado el 2026-12-27: se agregan los términos del instalador (raíz pública, mapa `home_dir.php`, fases) y se corrigen `AES-256-GCM` y `PHPMailer`; se conservan las distinciones históricas de divisiones y Stock (2026-11-20).

## Actualización 2026-10-27

Se incorporan los términos de la plataforma Laravel aislada y de sus dependencias bloqueadas. Su inclusión documenta el estado técnico; no autoriza migraciones ni cambios de base de datos.

### Laravel

Framework PHP de la aplicación objetivo de CRM. El release activo de Service es `home/crm/releases/0.0.2/`, accesible mediante la junction local `home/crm/current/`; el código heredado se conserva en `home/crm/legacy/src/`. Ventas, Service y Administración Central se implementan por etapas.

### Livewire

Biblioteca de componentes reactivos integrada con Laravel. En CRM se utilizará junto con Blade y Alpine.js, con validaciones de autorización siempre en el servidor.

### `src/laravel/`

Ubicación histórica de la aplicación Laravel. Tras la reorganización local, el release activo es `home/crm/releases/0.0.2/`, accesible mediante `home/crm/current/`; ninguna de estas rutas privadas debe exponerse en la URL pública.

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

Unidad funcional del sistema. La arquitectura objetivo contempla Ventas, Service y Administración Central con servicios compartidos. El árbol de módulos del PHP legado se encuentra en `home/crm/legacy/src/modules/`; Laravel sigue sus convenciones nativas.

### `sales`

Área del sistema destinada a ventas, clientes, inventario y procesos comerciales.

### `service`

Área del sistema destinada a servicios, órdenes, repuestos, textos, estados y operaciones relacionadas.

### `sys`

Área de componentes comunes del sistema, como usuarios, sucursales, configuración, sesiones, auditoría, errores y seguridad.

## Sucursales y sesión

### Branch / sucursal

Unidad real de operación de la organización. En CRM se administra mediante `GLO_BRANCHES` y se identifica con `BRANCH_ID`.

### `BRANCH_ID`

Identificador de la sucursal operativa. Una sucursal real debe corresponder a `GLO_BRANCHES.BRANCH_ID`. El valor `0` se reserva exclusivamente para la vista consolidada en sesión y no representa una sucursal real.

### `BCH_ID`

Identificador funcional de la sucursal. Es obligatorio y único dentro de `GLO_BRANCHES`; no reemplaza a `BRANCH_ID` como identificador interno.

### `BCH_CRM`

Campo histórico que identificaba el CRM de una sucursal. El dump revisado utiliza `DIVISION_ID`; las referencias anteriores a `BCH_CRM` requieren actualización según el esquema efectivamente instalado.

### `BCH_HQ`

Indicador de sucursal principal: `BCH_HQ = 1` identifica la HQ dentro de su división. El catálogo de artículos de esa división se define primero en su HQ.

### `BCH_DISABLED`

Indicador de baja lógica de una sucursal. Cuando vale `1`, la sucursal no admite nuevas operaciones de escritura y solo permite consultas y listados.

### `BCH_DEF_CONTACTS`

Campo propuesto en `GLO_BRANCHES` para guardar el `BRANCH_ID` de la sucursal dueña de la lista de clientes compartida. Si está vacío o la sucursal usa modo propio, la sucursal trabaja solo con sus propios clientes. Diseño en [diseno_clientes_por_sucursal.md](diseno_clientes_por_sucursal.md).

### `BCH_DEF_CONTACTS_MODE`

Modo propuesto de la lista de clientes de una sucursal: `0` = usar solo los clientes propios; `1` = usar la lista de la sucursal referenciada en `BCH_DEF_CONTACTS`. No implementado en el dump ni en el código.

### Clientes compartidos por sucursal

Forma de trabajo en la que varias sucursales consultan una misma lista de clientes conservando en cada cliente la sucursal que lo creó. Se controla mediante `BCH_DEF_CONTACTS` y `BCH_DEF_CONTACTS_MODE`, sin duplicar clientes entre sucursales.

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

## Divisiones e inventario — continuidad 2026-11-20

La reingeniería de Stock es una propuesta para una etapa futura; la existencia de nombres propuestos no demuestra que estén implementados. Los pendientes se conservan en `dev_state/questions/2026-11-20-pendientes-stock.md`.

### `DIVISION_ID`
Identificador de la división de negocio de la sucursal. Se utiliza para separar los CRM y elegir el contexto al iniciar sesión.

### `GLO_DIVISIONS`
Tabla maestra de divisiones de negocio, como Ventas y Service.

### el nombre anterior de la tabla de sucursales / `GLO_BRANCHES`
El dump revisado contiene el nombre anterior de la tabla de sucursales. `GLO_BRANCHES` es el nombre objetivo en inglés; el estado del renombrado y sus referencias debe verificarse antes de asumirlo aplicado.

### HQ / sucursal principal
Sucursal con `BCH_HQ = 1` dentro de una división. Allí se define primero el catálogo de artículos y se administran centralmente los costos de la división.

### Depósito y ubicación
Una sucursal puede tener varios depósitos; cada depósito puede contener zonas, sectores o estantes. Un artículo puede tener existencias en varias ubicaciones.

### `STKBR_AVAILABLE`
Cantidad disponible para operar en los depósitos de la sucursal; excluye la cantidad reservada, el stock vencido y el SCRAP.

### `STKBR_TOTAL`
Stock físico total de los depósitos de la sucursal según la regla acordada: incluye lo disponible y lo asignado; excluye vencidos y SCRAP.

### `STKBR_ALLOCATED_STOCK`
Cantidad reservada para pedidos confirmados aún no entregados. Una entrega parcial consume solo la parte entregada y conserva la reserva restante.

### `STKBR_ON_ORDER_STOCK`
Cantidad en camino por compras o transferencias abiertas, calculada desde los documentos correspondientes cuando ese flujo se implemente.

### SCRAP y stock vencido
SCRAP identifica stock roto o defectuoso y se definió como definitivo para descarte. El stock vencido se mantiene separado y no disponible. Sigue pendiente reconciliar cómo tratar un artículo en SCRAP que vence.

### Lote y número de serie
Identificadores de trazabilidad configurables por artículo. Cuando se requieran, deben conservarse en movimientos, ubicaciones, reservas y entregas.

### FEFO / FIFO
FEFO selecciona primero el lote con vencimiento más cercano. Para lotes sin vencimiento se eligió FIFO, primero el recibido más antiguo; la combinación de ambos casos queda pendiente de precisar.

### Lista de precios y precio base
El precio base se define por sucursal. Hay listas comunes por división y listas locales; cada artículo de lista puede usar precio fijo o descuento. Las promociones especiales quedan para una etapa futura.

### `STKBR_AUTO_ORDER`
Valor por artículo y sucursal: `0` indica pedido manual; un valor mayor habilita agregarlo a sugerencias de reposición. El objetivo se configura como mínimo, óptimo o máximo. Debe cotejarse con el campo histórico `STKBR_AUTO_BUY`.

### `STKBR_COST_WAVG_FREE_TAX`
Costo promedio ponderado sin impuestos administrado centralmente en el HQ de la división. El cálculo ante diferencias entre remito y factura requiere definición adicional.

### `STK___NEGATIVE_STOCK` / `STK_NEGATIVE_ENABLED`
Para permitir stock negativo deben estar activos ambos: la configuración global por sucursal y el indicador del artículo.

### Agrupamientos de producto
Información descriptiva en JSON, como caja o palé. No realiza conversiones de cantidades; el artículo utiliza una unidad fija.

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

Dependencia PHP para SMTP externo. Debe quedar incluida en el paquete final con versión exacta fijada en `composer.lock`, dentro del rango `^7.4` (`>=7.4 <8.0`); sustituye al rango `^6.9` por los avisos de seguridad de esa rama (2026-12-26).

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

Relación normalizada que define las sucursales autorizadas de un usuario con alcance `BRANCH`. Cada `BRANCH_ID` debe validarse contra `GLO_BRANCHES.BRANCH_ID`.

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

Término histórico para una lista de sucursales autorizadas. En el modelo vigente la relación se almacena en `SYS_USER_BRANCHES`; cada `BRANCH_ID` debe validarse contra `GLO_BRANCHES.BRANCH_ID`.

### `TABLES`

Permisos normalizados de `SYS_GROUP_PERMISSIONS` por recurso y acción. Las acciones son `CREATE`, `READ`, `UPDATE`, `DELETE`, `LIST` y `DISABLE`; lo no declarado queda denegado.

### `GLOBAL_ADMIN`

Rol de administración global sujeto a los permisos normalizados y restricciones aprobadas, incluida la conservación de al menos dos administradores globales habilitados. Sus acciones se auditan y `BRANCH_ID = 0` nunca representa una sucursal persistente.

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

### AES-256-GCM (antes AES-256-CBC)

Algoritmo vigente de cifrado simétrico para datos nuevos propios del CRM: **AES-256-GCM** con clave de 32 bytes, guardado en el mismo campo como `v1:` + Base64; se prohíben los IV fijos. La clave es **global y compartida** por todas las sucursales y se custodia en el directorio privado. El término `AES-256-CBC` corresponde a una referencia histórica.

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

### `BRANCH_ID = 0`

Valor reservado exclusivamente para la vista consolidada en sesión. No representa una sucursal real y no se persiste en columnas que referencien `GLO_BRANCHES`.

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


### Junction `home/crm/current`

En Windows, acceso al release activo mediante una junction local; actualmente apunta a `home/crm/releases/0.0.2/`. En producción se utilizará el symlink compatible con el hosting, pendiente de verificación.

## Instaladores — 2026-12-27

Términos del instalador en dos fases (instalador1 e instalador2), del contrato del mapa y de la verificación por fases.

### instalador1

Fase primaria de la instalación. Es un **único archivo** PHP nativo (`<raíz pública>/instalador.php`), autónomo de Laravel y Composer. Realiza las comprobaciones, captura el HOME privado, prepara directorios, crea `.env` y `.crypto`, y cierra la fase 1. En el repositorio reside en `WWW/instalador1/`.

### instalador2

Fase posterior, PHP nativo y multiarchivo. Su entrada pública **versionada** es `<raíz pública>/releases/<versión>/instalador2/installer.php`. Implementa el acceso (paso 1), la lectura del mapa y la verificación por fases (paso 2). En el repositorio reside en `WWW/instalador2/`.

### raíz pública

Directorio público **único**, contenido en el `DocumentRoot`, donde se instalan todos los componentes públicos del CRM (`instalador.php`, `releases/<versión>/instalador2/installer.php`, las entradas/recursos de CRM y `.config/home_dir.php`). Se obtiene con `realpath(__DIR__)` y se contrasta con `realpath(DOCUMENT_ROOT)`.

### mapa de instalación / `home_dir.php`

Archivo `<raíz pública>/.config/home_dir.php`, **única fuente de verdad** de rutas. Formato objetivo `CRM_INSTALL_HOME_V2`. Archivo regular, `0600`, sin enlace simbólico; responde 404 a acceso directo y `.config/` está denegado por el servidor. No contiene secretos.

### `CRM_INSTALL_HOME_V2`

Formato objetivo del mapa de instalación. Campos: `format`, `home`, `config_dir`, `storage_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `routes.installer_directory`, `releases`, `active_release`, `remote_ip`, `created_at`.

### `CRM_INSTALL_MAP`

Constante guard del mapa: el archivo del mapa responde 404 si la constante no está definida. El lector la define y hace `require` (nunca `require_once`).

### paso 0 / paso 1 / paso 2 (instalador2)

- **paso 0:** referencia histórica del acceso de instalador2 (hoy **paso 1**).
- **paso 1 — acceso:** mecanismo propio de instalador2 (`crm_install2_issue_key()`): crea `installer2_*.key`, muestra la ruta y pide ingresarlo; valida con `hash_equals`, vigencia de 15 minutos y throttle. Independiente de instalador1.
- **paso 2 — verificación:** localiza/lee `home_dir.php` (con `dirname(__DIR__, 3)`) y muestra la **pantalla dividida** con el selector **Fase 1 / Fase 2**.

### Fase 1 / Fase 2 (verificación)

En la pantalla del paso 2: **Fase 1** = lista de verificación de instalador1 (requisitos PHP, directorios, `home_dir.php`, `.env`, `.crypto`); **Fase 2** = módulos de instalador2, con el primer renglón `home_dir` = «Leído ok».

### throttle de intentos

Control persistente de intentos fallidos de acceso de instalador2 (`installer2_throttle.json`, `CRM_INSTALL2_THROTTLE_V1`): al tercer fallo se bloquea 30 minutos.

### `__Host-Installer2SessionID`

Nombre de la cookie/sesión propia de instalador2 (`Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/`, sin `Domain`).

### `out_of_scope_crm`

Directorio excluido del estado vigente de CRM (`AGENTS.md §2.2`): sus archivos y subdirectorios no forman parte del estado vigente y deben conservarse sin modificar ni eliminar.

### herramientas de duplicadas (`tools/duplicadas.php`)

Script que detecta funciones PHP con el mismo cuerpo y distinto nombre. Se ejecuta en el hook `pre-commit` (`core.hooksPath=.githooks`); `AGENTS.md §14.00` prohíbe `git commit --no-verify`.