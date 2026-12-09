# Especificación de identificadores visuales corporativos

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


Fecha: 2026-11-03  
Alcance: CRM Servicio

## Objetivo

Los identificadores visuales de la plantilla corporativa deben resolver su contenido desde la sesión, la configuración, los módulos o las traducciones. Su apariencia debe utilizar roles semánticos de la paleta activa y no códigos de color escritos dentro de cada componente.

La paleta global se obtiene mediante `SYS_CONFIG.CONFIG_ID = 'PALETTE_DEFAULT'`. La paleta predeterminada es `PALETTE_BLUE`; también están aprobadas `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE`, `PALETTE_ORANGE_MODERN` y `PALETTE_HIGH_CONTRAST`. Una paleta válida se aplica inmediatamente después de guardarse. `SYS_CONFIG.CONFIG_ID = 'PALETTE_USER_CHANGE'` controla si los usuarios pueden seleccionar una preferencia individual: `0` lo prohíbe y `1` habilita `SYS_USERS.PALETTE_ACTIVE`. `SYS_USERS.PALETTE_USER_CHANGE` existe en el dump, pero no tiene una semántica aprobada y no se utilizará por ahora.

### PALETTE_HIGH_CONTRAST aprobada

La variante seleccionada es la de `temp/alto6.html`. Sus roles visuales aprobados son:

- `primary`: `#073B2A`, verde oscuro.
- `secondary`: `#0E6245`, verde profundo secundario.
- `accent`: `#F4D35E`, amarillo de resaltado.
- `background`: `#DCEFE5`, verde muy claro de fondo general.
- `surface`: `#FBFFFC`, superficie clara.
- `surface-soft`: `#BFE0CC`, superficie secundaria.
- `text`: `#10231B`, texto oscuro.
- `text-inverse`: `#E9D5FF`, violeta claro para texto sobre verde oscuro.
- `muted`: `#29463A`, texto secundario.
- `border`: `#073B2A`, bordes de alto contraste.
- `focus`: `#FFD166`, foco visible.

Los estados `success`, `warning` y `error` conservan roles diferenciados y siempre deben acompañarse con texto, iconos o etiquetas. La paleta se ofrece como opción global o individual, sin modificar logo, imagen, permisos, sucursal ni datos.

## Roles semánticos de color

Todos los componentes utilizarán estos roles, resueltos por la paleta activa:

- `primary`: encabezados principales, navegación activa y acciones principales.
- `secondary`: navegación secundaria y acciones complementarias.
- `accent`: resaltados y elementos destacados.
- `background`: fondo general de la página.
- `surface`: fondo de tarjetas, paneles y superficies de contenido.
- `text`: texto principal. La regla vigente utiliza `#000000` sobre fondos claros.
- `muted`: texto secundario y metadatos.
- `border`: bordes y separadores.
- `success`: estados correctos o backup al día.
- `warning`: advertencias no bloqueantes.
- `error`: errores y estados fallidos.
- `info`: información contextual.
- `disabled`: controles o estados no disponibles.

La implementación debe calcular contraste suficiente para cada combinación. Los roles claros, como `accent`, deben utilizar texto negro cuando corresponda; no se debe imponer texto blanco por defecto.

## Identificadores aprobados

| Identificador | Contenido | Origen | Aplicación de paleta |
|---|---|---|---|
| `crm.brand.logo` | Logo corporativo | `SYS_CONFIG` / `COMPANY_________LOGO` | Contenedor `surface`; el archivo no se recolorea |
| `crm.brand.name` | `Computación por Servicios` | `SYS_CONFIG` / `COMPANY_________NAME`; fallback aprobado | Texto `surface` sobre encabezado `primary` |
| `crm.session.user` | Usuario conectado | Sesión y `SYS_USERS.NAME`, con `LOGIN_ID` como fallback | Texto `surface` sobre encabezado `primary` |
| `crm.session.branch` | Sucursal o vista consolidada | `$_SESSION['BRANCH_ID']` y `GLO_BRANCHES` | Texto `surface` sobre encabezado `primary`; estados de advertencia usan `warning` |
| `crm.session.logout` | Cierre de sesión | Acción del sistema | Control sobre encabezado `primary`, con contraste accesible |
| `crm.header.title` | `CRM SERVICIOS` | `SYS_CONFIG` / `SERVICE________NAME`; fallback aprobado | Texto `primary` sobre `surface` |
| `crm.header.service_image` | Imagen de CRM Servicio | `SYS_CONFIG` / `SERVICE________IMAGE` | Contenedor `surface` o `primary`; el archivo no se recolorea |
| `crm.version.number` | Versión instalada | `version.json` | Texto `primary`; etiqueta `muted` |
| `crm.datetime.local` | Fecha y hora actuales | UTC convertido a la zona horaria activa | Texto `primary`; etiqueta `muted` |
| `crm.datetime.timezone` | Zona horaria activa | `GLO_BRANCHES.BCH_TIMEZONE` o configuración global | Texto `primary`; etiqueta `muted` |
| `crm.tasks.label` | Etiqueta traducida de tareas | Clave `ui.tasks.pending` y perfil regional | Texto `primary` |
| `crm.tasks.pending_count` | Cantidad de tareas | `SYS_USER_TASKS`, según alcance autorizado | Número en `accent` con contraste calculado |
| `crm.backup.status` | Estado del backup | `GLOBAL_BACKUP` y `LAST_BACKUP_DATE` | Solo `GLOBAL_ADMIN`; `success`, `warning` o `error` según estado |
| `crm.menu.orders` | Menú de órdenes | `SYS_GROUP_PERMISSIONS` y clave `ui.menu.orders` | Normal `surface`/`text`; activo `primary`/`surface`; foco `accent` |
| `crm.menu.clients` | Menú de clientes | `SYS_GROUP_PERMISSIONS` y clave `ui.menu.clients` | Normal `surface`/`text`; activo `primary`/`surface`; foco `accent` |
| `crm.menu.stock` | Menú de stock | `SYS_GROUP_PERMISSIONS` y clave `ui.menu.stock` | Normal `surface`/`text`; activo `primary`/`surface`; foco `accent` |
| `crm.menu.reports` | Menú de reportes | `SYS_GROUP_PERMISSIONS` y clave `ui.menu.reports` | Normal `surface`/`text`; activo `primary`/`surface`; foco `accent` |
| `crm.menu.settings` | Menú de configuración | `SYS_GROUP_PERMISSIONS` y clave `ui.menu.settings` | Normal `surface`/`text`; activo `primary`/`surface`; foco `accent` |
| `crm.content.eyebrow` | Etiqueta contextual | Módulo activo y traducciones | Texto `secondary` o `primary`, según la paleta |
| `crm.content.title` | Título de pantalla | Módulo activo y traducciones | Texto `primary` sobre `surface` |
| `crm.content.description` | Descripción de pantalla | Módulo activo y traducciones | Texto `muted` sobre `surface` |

## Reglas de resolución

1. El backend resuelve el identificador y entrega el valor seguro a Blade/Livewire.
2. La vista aplica tokens de la paleta activa; no define colores hexadecimales por identificador.
3. La paleta es global y no se duplica por sucursal.
4. La imagen corporativa y la imagen del servicio se validan mediante las reglas de recursos visuales aprobadas; no se alteran sus píxeles para adaptar colores.
5. Los textos se traducen según `BCH_LANGUAGE` y `BCH_COUNTRY` cuando corresponda; el perfil global es el fallback.
6. Los permisos controlan la visibilidad y las acciones, pero nunca se usan como fuente para conceder autorización implícita.
7. La accesibilidad debe conservar contraste, foco visible, etiquetas semánticas y estados distinguibles sin depender únicamente del color.

## Preferencia individual

Cuando la política global lo permita, `SYS_USERS.PALETTE_ACTIVE` tendrá precedencia únicamente para la presentación del usuario actual. Si es `NULL`, inválida o no está habilitada la política individual, se utilizará `PALETTE_DEFAULT`. La preferencia individual no cambia permisos, sucursal, datos, logo ni imagen de servicio.

## Persistencia de paletas

Cada paleta se almacena globalmente como JSON validado en `SYS_CONFIG.CONTENT`, usando su identificador como `CONFIG_ID`. `PALETTE_DEFAULT` guarda el identificador de la paleta global activa. El JSON debe contener los roles semánticos obligatorios, valores de color válidos y contraste suficiente; no puede contener HTML, JavaScript, CSS ejecutable ni URLs. Si la definición falta o falla la validación, CRM utiliza `PALETTE_BLUE`.


## Actualización de contexto — 2026-11-12

- Los identificadores corporativos persistentes se muestran únicamente con sesión autenticada y autorizada.
- Login, logout, errores y pantallas sin sesión válida deben mostrar `CRM SERVICIOS` e imagen del CRM en una interfaz moderna independiente.
- Los códigos numéricos visibles no reemplazan los identificadores descriptivos internos de auditoría.
